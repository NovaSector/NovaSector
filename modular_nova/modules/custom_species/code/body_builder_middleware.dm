/// Backs the Body Builder tab. Limb choices go through the normal `set_preference` action.
/datum/preference_middleware/body_builder
	action_delegations = list(
		"body_builder_set_preset" = PROC_REF(set_preset),
		"body_builder_toggle_custom_food" = PROC_REF(toggle_custom_food),
	)

/datum/preference_middleware/body_builder/get_constant_data()
	var/list/zones = list()
	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		var/datum/preference/choiced/custom_limb/limb_pref = GLOB.preference_entries[limb_pref_type]
		var/list/styles = list()
		var/list/style_names = limb_pref.get_choices()
		for(var/style_name in sort_list(style_names.Copy()))
			var/obj/item/bodypart/limb_type = get_custom_limb_type(limb_pref.body_zone, style_name)
			styles += list(list(
				"name" = style_name,
				"brute" = initial(limb_type.brute_modifier),
				"burn" = initial(limb_type.burn_modifier),
				"supports_digi" = !ispath(limb_type, /obj/item/bodypart/leg) || !isnull(get_limb_style_digitigrade(limb_type)),
			))
		zones += list(list(
			"zone" = limb_pref.body_zone,
			"name" = limb_pref.zone_name,
			"savefile_key" = limb_pref.savefile_key,
			"styles" = styles,
		))

	var/list/presets = list()
	for(var/preset_id in GLOB.species_presets)
		var/datum/species_preset/preset = GLOB.species_presets[preset_id]
		if(!preset.is_available())
			continue
		presets += list(list(
			"id" = preset.id,
			"name" = preset.name,
			"frame_locked" = preset.frame_locked,
		))
	sortTim(presets, GLOBAL_PROC_REF(cmp_body_builder_preset_name))

	var/list/heritage = list()
	for(var/datum/quirk/heritage/heritage_type as anything in get_heritage_quirk_prototypes())
		var/heritage_name = initial(heritage_type.name)
		heritage += list(list(
			"name" = heritage_name,
			"key" = sanitize_css_class_name(heritage_name),
			"category" = ispath(heritage_type, /datum/quirk/heritage/diet) ? "Diet" : "Biology",
		))
	sortTim(heritage, GLOBAL_PROC_REF(cmp_body_builder_preset_name))

	return list(
		"zones" = zones,
		"presets" = presets,
		"heritage" = heritage,
		"species_limb_augments" = get_species_limb_augments(),
	)

/proc/cmp_body_builder_preset_name(list/a, list/b)
	return sorttext(b["name"], a["name"])

/// Augments+ limbs that the limb pickers already offer. The Body Builder leaves them out of its augment dropdowns.
/datum/preference_middleware/body_builder/proc/get_species_limb_augments()
	var/list/species_limb_augments = list()
	var/list/all_styles = get_selectable_limb_styles()
	for(var/augment_path, augment_instance in GLOB.augment_items)
		var/datum/augment_item/limb/limb_augment = astype(augment_instance, /datum/augment_item/limb)
		if(isnull(limb_augment?.path))
			continue
		var/obj/item/bodypart/limb_type = limb_augment.path
		if(find_limb_style(all_styles[initial(limb_type.body_zone)], limb_type))
			species_limb_augments += "[augment_path]"
	return species_limb_augments

/datum/preference_middleware/body_builder/get_ui_data(mob/user)
	if(!CONFIG_GET(flag/custom_species_enabled))
		return list("body_builder" = list("enabled" = FALSE))

	var/list/limb_styles = list()
	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		limb_styles[initial(limb_pref_type.savefile_key)] = preferences.read_preference(limb_pref_type)

	var/list/heritage_names = list()
	var/list/prototypes = get_heritage_quirk_prototypes()
	for(var/quirk_name in preferences.all_quirks)
		if(prototypes[SSquirks.quirks[quirk_name]])
			heritage_names += quirk_name

	var/preset_id = preferences.read_preference(/datum/preference/choiced/species_preset)
	var/datum/species_preset/active_preset = preferences.get_active_preset()
	var/datum/species_preset/chosen_preset = GLOB.species_presets[preset_id]

	return list("body_builder" = list(
		"enabled" = TRUE,
		"is_custom" = preferences.read_preference(/datum/preference/choiced/species) == /datum/species/custom,
		"custom_species_id" = SPECIES_CUSTOM,
		"limb_styles" = limb_styles,
		"digitigrade" = preferences.read_preference(/datum/preference/choiced/digitigrade_legs) == DIGITIGRADE_LEGS,
		"uses_skin_tone" = preferences.read_preference(/datum/preference/toggle/skin_tone_toggle),
		"preset" = preset_id,
		"frame_broken" = !isnull(chosen_preset) && isnull(active_preset),
		"heritage_quirks" = heritage_names,
		"custom_food" = !!preferences.food_preferences?["enabled"],
		"food_allowed" = preferences.allows_food_preferences(),
		"food_tastes" = get_food_tastes(),
	))

/// Food tastes shown in the UI. Keep in sync with `/datum/preference_middleware/food/apply_to_human()`.
/datum/preference_middleware/body_builder/proc/get_food_tastes()
	var/list/tastes = list("liked" = list(), "disliked" = list(), "toxic" = list())
	if(preferences.food_preferences?["enabled"] && preferences.allows_food_preferences())
		var/fail_reason = GLOB.food_prefs_menu.is_food_invalid(GLOB.food_prefs_menu.count_valid_prefs(preferences))
		if(!fail_reason)
			for(var/food_entry in GLOB.food_defaults)
				switch(preferences.food_preferences[food_entry] || GLOB.food_defaults[food_entry])
					if(FOOD_PREFERENCE_LIKED)
						tastes["liked"] += food_entry
					if(FOOD_PREFERENCE_DISLIKED)
						tastes["disliked"] += food_entry
					if(FOOD_PREFERENCE_TOXIC)
						tastes["toxic"] += food_entry
			tastes["source"] = "your custom food preferences"
			return tastes
		tastes["warning"] = "Your custom food preferences have [fail_reason], so your tongue's tastes are used instead."

	var/obj/item/organ/tongue/tongue = preferences.get_planned_tongue()
	if(!ispath(tongue, /obj/item/organ/tongue))
		tastes["source"] = "no tongue"
		return tastes
	for(var/food_name, food_flag in GLOB.food_ic_flag_to_bitflag)
		if(initial(tongue.liked_foodtypes) & food_flag)
			tastes["liked"] += food_name
		if(initial(tongue.disliked_foodtypes) & food_flag)
			tastes["disliked"] += food_name
		if(initial(tongue.toxic_foodtypes) & food_flag)
			tastes["toxic"] += food_name
	tastes["source"] = "your [initial(tongue.name)]"
	return tastes

/// Turns custom food preferences on or off. They're edited in their own window, opened with the `open_food` action.
/datum/preference_middleware/body_builder/proc/toggle_custom_food(list/params, mob/user)
	if(!CONFIG_GET(flag/custom_species_enabled) || !preferences.allows_food_preferences())
		return FALSE
	preferences.food_preferences["enabled"] = !preferences.food_preferences["enabled"]
	return TRUE

/// Fills in the character from a preset, or just clears their identity if given "none".
/datum/preference_middleware/body_builder/proc/set_preset(list/params, mob/user)
	if(!CONFIG_GET(flag/custom_species_enabled))
		return FALSE
	var/preset_id = params["preset"]
	var/datum/preference/choiced/species_preset/preset_pref = GLOB.preference_entries[/datum/preference/choiced/species_preset]
	if(!(preset_id in preset_pref.get_choices()))
		return FALSE

	var/datum/species_preset/preset = GLOB.species_presets[preset_id]
	if(isnull(preset))
		preferences.update_preference(preset_pref, preset_id)
		return TRUE
	if(!preset.is_available())
		return FALSE

	preset.apply_to_preferences(preferences)
	preferences.validate_quirks()
	var/datum/preference_middleware/quirks/quirks_middleware = locate() in preferences.middleware
	if(quirks_middleware)
		quirks_middleware.tainted = TRUE
	preferences.character_preview_view?.update_body()
	preferences.update_static_data(user)
	return TRUE
