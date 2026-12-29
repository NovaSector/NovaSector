/// Save data key, set on a character slot once it has been moved onto the custom species.
#define CUSTOM_SPECIES_MIGRATED_KEY "custom_species_migrated"
/// Save data key holding what a migrated character was before, so the move can be undone: species id, augments, quirks and body toggles.
#define CUSTOM_SPECIES_LEGACY_KEY "custom_species_legacy"

/// Legacy species id => the preset that replaces that species.
/proc/get_species_presets_by_legacy_id()
	RETURN_TYPE(/list)
	var/static/list/presets_by_legacy_id
	if(isnull(presets_by_legacy_id))
		presets_by_legacy_id = list()
		for(var/preset_id, preset_instance in GLOB.species_presets)
			var/datum/species_preset/preset = preset_instance
			var/datum/species/legacy = GLOB.species_prototypes[preset.legacy_species_type]
			presets_by_legacy_id[legacy.id] = preset
	return presets_by_legacy_id

/// Moves a character onto the custom species if theirs is now a preset. Runs once per slot. Returns TRUE if moved.
/datum/preferences/proc/migrate_to_custom_species(list/save_data)
	if(!CONFIG_GET(flag/custom_species_enabled) || !length(save_data) || save_data[CUSTOM_SPECIES_MIGRATED_KEY])
		return FALSE
	// The raw id, because a species that is no longer selectable reads back as human
	var/legacy_id = save_data["species"]
	var/datum/species_preset/preset = get_species_presets_by_legacy_id()[legacy_id]
	if(isnull(preset) || !preset.is_available())
		return FALSE
	var/datum/species/legacy = GLOB.species_prototypes[preset.legacy_species_type]
	var/had_skin_tone_toggle = !!read_preference(/datum/preference/toggle/skin_tone_toggle)
	var/list/legacy_values = list(
		"species" = legacy_id,
		"augments" = LAZYLISTDUPLICATE(augments),
		"all_quirks" = LAZYLISTDUPLICATE(all_quirks),
		"skin_tone_toggle" = had_skin_tone_toggle,
		"digitigrade_legs" = read_preference(/datum/preference/choiced/digitigrade_legs),
	)
	// Work out which augments were applied before the species changes
	var/datum/preference_middleware/limbs_and_markings/augment_checker = locate() in middleware
	var/list/applied_augments = list()
	for(var/slot, augment_path in augments)
		if(augment_checker?.is_aug_valid_for_prefs(GLOB.augment_items[augment_path], slot, parent?.mob, src))
			applied_augments[slot] = TRUE

	if(!write_migrated_preference(save_data, /datum/preference/choiced/species, /datum/species/custom))
		return FALSE
	save_data[CUSTOM_SPECIES_LEGACY_KEY] = legacy_values
	save_data[CUSTOM_SPECIES_MIGRATED_KEY] = TRUE
	write_migrated_preference(save_data, /datum/preference/choiced/species_preset, preset.id)

	// Turning this off used humanoid limbs with mutant colors
	var/uses_skin_tone = (TRAIT_USES_SKINTONES in legacy.inherent_traits) && had_skin_tone_toggle
	write_migrated_preference(save_data, /datum/preference/toggle/skin_tone_toggle, uses_skin_tone)

	var/list/all_styles = get_selectable_limb_styles()
	var/list/limb_styles = preset.get_limb_styles().Copy()
	if((TRAIT_USES_SKINTONES in legacy.inherent_traits) && !uses_skin_tone)
		var/datum/species/humanoid = GLOB.species_prototypes[/datum/species/humanoid]
		for(var/zone in limb_styles)
			limb_styles[zone] = find_limb_style(all_styles[zone], humanoid.bodypart_overrides[zone]) || limb_styles[zone]

	// Don't enable leg choices the old species ignored
	var/list/legacy_features = legacy.get_features()
	var/datum/preference/choiced/digitigrade_legs/legs_preference = GLOB.preference_entries[/datum/preference/choiced/digitigrade_legs]
	var/legs_were_usable = legacy.digitigrade_customization == DIGITIGRADE_OPTIONAL && (legs_preference.savefile_key in legacy_features)
	var/had_digitigrade = legacy.digitigrade_customization == DIGITIGRADE_FORCED || (legs_were_usable && read_preference(/datum/preference/choiced/digitigrade_legs) == DIGITIGRADE_LEGS)

	// Organic limbs picked on Augments+ become limb choices
	var/list/converted_augments = list()
	var/list/converted_zones = list()
	for(var/slot, augment_path in augments)
		var/datum/augment_item/limb/limb_augment = astype(GLOB.augment_items[augment_path], /datum/augment_item/limb)
		var/obj/item/bodypart/limb_type = limb_augment?.path
		if(isnull(limb_type) || !applied_augments[slot])
			continue
		var/zone = initial(limb_type.body_zone)
		var/style_name = find_limb_style(all_styles[zone], limb_type)
		if(isnull(style_name) || !(zone in limb_styles))
			continue
		// Teshari/Vox Primalis need all their own limbs
		if(preset.frame_locked && style_name != limb_styles[zone])
			continue
		limb_styles[zone] = style_name
		converted_augments += slot
		converted_zones += zone
	if(length(converted_augments))
		augments -= converted_augments
		save_data["augments"] = augments

	// Some legs change stats when digitigrade, so pick the style with the matching leg
	if(had_digitigrade && !preset.frame_locked && !preset.legacy_kept_own_limbs)
		for(var/zone in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
			var/obj/item/bodypart/leg/style_leg = all_styles[zone]?[limb_styles[zone]]
			if(isnull(style_leg) || (zone in converted_zones) || get_limb_style_digitigrade(style_leg))
				continue
			var/obj/item/bodypart/leg/legacy_leg = initial(style_leg.digitigrade_type)
			if(isnull(legacy_leg))
				continue
			for(var/style_name, style_type in all_styles[zone])
				if(get_limb_style_digitigrade(style_type) == legacy_leg)
					limb_styles[zone] = style_name
					break

	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		var/style_name = limb_styles[initial(limb_pref_type.body_zone)]
		if(style_name)
			write_migrated_preference(save_data, limb_pref_type, style_name)

	// Legs the old species decided for the player, or that it didn't let them choose
	if(legacy.digitigrade_customization == DIGITIGRADE_FORCED)
		write_migrated_preference(save_data, /datum/preference/choiced/digitigrade_legs, DIGITIGRADE_LEGS)
	else if(!legs_were_usable)
		write_migrated_preference(save_data, /datum/preference/choiced/digitigrade_legs, NORMAL_LEGS)

	// Keep parts the old species didn't have hidden
	if(!read_preference(/datum/preference/toggle/allow_mismatched_parts))
		var/list/shown_toggles = list()
		var/list/hidden_toggles = list()
		for(var/choice_type in subtypesof(/datum/preference/choiced/mutant_choice))
			var/datum/preference/choiced/mutant_choice/choice = GLOB.preference_entries[choice_type]
			if(!ispath(choice?.type_to_check, /datum/preference/toggle))
				continue
			if(choice.savefile_key in legacy_features)
				shown_toggles[choice.type_to_check] = TRUE
			else
				hidden_toggles[choice.type_to_check] = TRUE
		for(var/toggle_type in hidden_toggles - shown_toggles)
			if(read_preference(toggle_type))
				write_migrated_preference(save_data, toggle_type, FALSE)
		// Genitals have no toggle
		for(var/genital_type in subtypesof(/datum/preference/choiced/genital))
			var/datum/preference/choiced/genital/genital = GLOB.preference_entries[genital_type]
			if(isnull(genital) || (genital.savefile_key in legacy_features))
				continue
			var/no_genital = genital.create_default_value()
			if(read_preference(genital_type) != no_genital)
				write_migrated_preference(save_data, genital_type, no_genital)

	preset.apply_quirks_to_preferences(src)
	save_data["all_quirks"] = all_quirks

	// Don't enable augments the old species skipped
	var/list/skipped_augments = list()
	for(var/slot, augment_path in augments)
		if(!applied_augments[slot] && augment_checker?.is_aug_valid_for_prefs(GLOB.augment_items[augment_path], slot, parent?.mob, src))
			skipped_augments += slot
	if(length(skipped_augments))
		augments -= skipped_augments
		save_data["augments"] = augments

	if(istype(parent))
		to_chat(parent, span_notice("Your character [read_preference(/datum/preference/name/real_name)] is now built with the Custom species, from the [preset.name] preset. Check the Body Builder tab to see how they turned out."))
	return TRUE

/// Writes a value into the save data and the preference cache. Returns FALSE if the value isn't valid.
/datum/preferences/proc/write_migrated_preference(list/save_data, preference_type, value)
	PRIVATE_PROC(TRUE)
	var/datum/preference/preference = GLOB.preference_entries[preference_type]
	if(!preference.write(save_data, value, src))
		stack_trace("Custom species migration couldn't set [preference_type] to [value].")
		return FALSE
	value_cache[preference_type] = value
	return TRUE

#undef CUSTOM_SPECIES_MIGRATED_KEY
#undef CUSTOM_SPECIES_LEGACY_KEY
