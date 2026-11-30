/// The value of the species preset preference when no preset is chosen.
#define SPECIES_PRESET_NONE "none"

/// Replaces an old species with a set of limbs, mutant parts and heritage quirks, mostly read from `legacy_species_type`.
/datum/species_preset
	abstract_type = /datum/species_preset
	/// Unique id. Defaults to the id of the species this preset replaces, so restriction lists and savefile migration keep working.
	var/id
	var/name
	/// The species type this preset replaces. Species checks on custom-species mobs with this heritage treat them as this type.
	var/datum/species/legacy_species_type
	/// The `/datum/quirk/heritage` types this preset hands out.
	var/list/heritage_quirks
	/// If TRUE, this identity is tied to the body's shape, so it only applies with all six of the preset's limbs.
	var/frame_locked = FALSE
	/// If TRUE, the old species put its own limbs back after any change, so its legs were never swapped for digitigrade ones.
	/// Only read by the migration, see `migrate_to_custom_species()`.
	var/legacy_kept_own_limbs = FALSE
	/// Traits that come with the identity itself, rather than from a quirk.
	var/list/identity_traits
	/// BODY_ZONE_X => limb style name, built on first use.
	VAR_PRIVATE/list/limb_styles

/datum/species_preset/New()
	. = ..()
	id ||= initial(legacy_species_type.id)

/// Whether this preset can be picked, which follows whether the species it replaces is enabled on this server.
/datum/species_preset/proc/is_available()
	var/datum/species/legacy = GLOB.species_prototypes[legacy_species_type]
	return legacy.check_roundstart_eligible()

/// Returns BODY_ZONE_X => limb style name for this preset's body.
/datum/species_preset/proc/get_limb_styles()
	RETURN_TYPE(/list)
	if(limb_styles)
		return limb_styles
	limb_styles = list()
	var/datum/species/legacy = GLOB.species_prototypes[legacy_species_type]
	var/list/all_styles = get_selectable_limb_styles()
	for(var/zone, limb_type in legacy.bodypart_overrides)
		limb_styles[zone] = find_limb_style(all_styles[zone], limb_type)
	return limb_styles

/// Whether the limbs planned in this DNA are all this preset's.
/datum/species_preset/proc/frame_intact_in_dna(datum/dna/dna)
	var/list/styles = get_limb_styles()
	for(var/zone in styles)
		if(dna.features[FEATURE_CUSTOM_LIMB(zone)] != styles[zone])
			return FALSE
	return TRUE

/// Copies who this character is onto their species instance. Biology comes from heritage quirks instead.
/datum/species_preset/proc/apply_identity(datum/species/target)
	var/static/list/identity_vars = list(
		"body_size_restricted",
		"can_have_genitals",
		"examine_limb_id",
		"family_heirlooms",
		"id",
		"inert_mutation",
		"language_prefs_whitelist",
		"lore_protected",
		"meat",
		"name",
		"no_gender_shaping",
		"offset_features",
		"payday_modifier",
		"plural_form",
		"skinned_type",
		"species_cookie",
		"species_language_holder",
	)
	var/datum/species/legacy = GLOB.species_prototypes[legacy_species_type]
	for(var/var_name in identity_vars)
		var/value = legacy.vars[var_name]
		if(islist(value))
			var/list/list_value = value
			value = list_value.Copy()
		target.vars[var_name] = value
	target.heritage_legacy_type = legacy_species_type
	LAZYOR(target.heritage_identity_types, legacy_species_type)
	if(length(identity_traits))
		target.inherent_traits = target.inherent_traits | identity_traits

/datum/species_preset/proc/on_species_gain(mob/living/carbon/human/target)
	return

/**
 * Fills in a character's preferences from this preset: species, limbs, legs, skin mode, mutant parts, heritage and languages.
 * Colors and non-heritage quirks are left alone.
 */
/datum/species_preset/proc/apply_to_preferences(datum/preferences/preferences)
	var/datum/species/legacy = GLOB.species_prototypes[legacy_species_type]
	var/list/default_parts = GLOB.default_mutant_bodyparts[legacy.name]

	preferences.update_preference_quietly(GLOB.preference_entries[/datum/preference/choiced/species], SPECIES_CUSTOM)
	preferences.update_preference_quietly(GLOB.preference_entries[/datum/preference/choiced/species_preset], id)

	var/list/styles = get_limb_styles()
	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		preferences.update_preference_quietly(GLOB.preference_entries[limb_pref_type], styles[initial(limb_pref_type.body_zone)])

	var/datum/mutant_bodypart/species_blueprint/legs = default_parts?[FEATURE_LEGS]
	preferences.update_preference_quietly(GLOB.preference_entries[/datum/preference/choiced/digitigrade_legs], legs?.name || NORMAL_LEGS)
	preferences.update_preference_quietly(GLOB.preference_entries[/datum/preference/toggle/skin_tone_toggle], (TRAIT_USES_SKINTONES in legacy.inherent_traits) ? TRUE : FALSE)

	apply_mutant_parts_to_preferences(preferences, default_parts)
	apply_quirks_to_preferences(preferences)

	preferences.languages = list()
	var/datum/language_holder/language_holder = GLOB.prototype_language_holders[legacy.species_language_holder]
	for(var/language in language_holder.spoken_languages)
		preferences.languages[language] = LANGUAGE_SPOKEN

/// Turns on this preset's mutant parts and turns off the ones it doesn't have.
/datum/species_preset/proc/apply_mutant_parts_to_preferences(datum/preferences/preferences, list/default_parts)
	var/list/custom_parts = GLOB.default_mutant_bodyparts[/datum/species/custom::name]
	for(var/datum/preference/choiced/mutant_choice/choice_type as anything in valid_subtypesof(/datum/preference/choiced/mutant_choice))
		var/datum/preference/choiced/mutant_choice/choice = GLOB.preference_entries[choice_type]
		if(!(choice.relevant_mutant_bodypart in custom_parts) || !ispath(choice.type_to_check, /datum/preference/toggle/mutant_toggle))
			continue
		var/datum/preference/toggle/toggle = GLOB.preference_entries[choice.type_to_check]
		var/datum/mutant_bodypart/species_blueprint/blueprint = default_parts?[choice.relevant_mutant_bodypart]
		if(isnull(blueprint) || blueprint.name == SPRITE_ACCESSORY_NONE || !(blueprint.name in choice.get_choices()))
			preferences.update_preference_quietly(toggle, FALSE)
			continue
		preferences.update_preference_quietly(toggle, TRUE)
		preferences.update_preference_quietly(choice, blueprint.name)

/// Replaces the character's heritage quirks with this preset's. They go first, because the conflict filter keeps the first it sees.
/datum/species_preset/proc/apply_quirks_to_preferences(datum/preferences/preferences)
	var/list/new_quirks = list()
	for(var/datum/quirk/quirk_type as anything in heritage_quirks)
		new_quirks += initial(quirk_type.name)
	for(var/quirk_name in preferences.all_quirks)
		if(!ispath(SSquirks.quirks[quirk_name], /datum/quirk/heritage))
			new_quirks |= quirk_name
	preferences.all_quirks = SSquirks.filter_invalid_quirks(new_quirks, preferences.augments)

/proc/init_species_presets()
	var/list/presets = list()
	for(var/datum/species_preset/preset_type as anything in valid_subtypesof(/datum/species_preset))
		var/datum/species_preset/preset = new preset_type
		if(!preset.id)
			stack_trace("Species preset [preset_type] has no id!")
			continue
		var/datum/species_preset/duplicate = presets[preset.id]
		if(duplicate)
			stack_trace("Species preset [preset_type] has a duplicate id ([preset.id]) with [duplicate.type]!")
			continue
		presets[preset.id] = preset
	return presets

/// All species presets, id => instance.
GLOBAL_LIST_INIT(species_presets, init_species_presets())

/// Which preset a custom species character is built from. Applied before the species, so `resolve_from_dna()` can read it.
/datum/preference/choiced/species_preset
	savefile_key = "species_preset"
	category = "body_builder"
	savefile_identifier = PREFERENCE_CHARACTER
	priority = PREFERENCE_PRIORITY_PRE_SPECIES
	can_randomize = FALSE

/datum/preference/choiced/species_preset/init_possible_values()
	return list(SPECIES_PRESET_NONE) + assoc_to_keys(GLOB.species_presets)

/datum/preference/choiced/species_preset/create_default_value()
	return SPECIES_PRESET_NONE

/datum/preference/choiced/species_preset/is_accessible(datum/preferences/preferences)
	..()
	return FALSE

/datum/preference/choiced/species_preset/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	if(preferences?.read_preference(/datum/preference/choiced/species) != /datum/species/custom)
		return
	target.dna.features[FEATURE_HERITAGE] = (value == SPECIES_PRESET_NONE) ? null : value

	var/list/heritage_types = list()
	var/list/prototypes = get_heritage_quirk_prototypes()
	for(var/quirk_name in preferences.all_quirks)
		var/quirk_type = SSquirks.quirks[quirk_name]
		if(prototypes[quirk_type])
			heritage_types += quirk_type
	target.dna.features[FEATURE_HERITAGE_QUIRKS] = jointext(heritage_types, ";")

#undef SPECIES_PRESET_NONE
