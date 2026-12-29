/datum/species
	/// If TRUE, species checks (`is_species()`, `ishumanbasic()`) on mobs of this species also match the identity
	/// resolved from their DNA. See `/datum/species_preset`.
	var/uses_heritage = FALSE
	/// The legacy species this instance's preset stands in for, if any. Set by `resolve_from_dna()`.
	var/datum/species/heritage_legacy_type
	/// Every species type that species checks should treat this instance as. Set by `resolve_from_dna()`.
	var/list/heritage_identity_types

/**
 * Returns the `/datum/species_preset` matching this DNA's heritage, or null if it has none.
 * A frame locked preset (Teshari, Vox Primalis) only counts while all six of its limbs are in the plan.
 */
/datum/dna/proc/get_heritage()
	RETURN_TYPE(/datum/species_preset)
	var/preset_id = features[FEATURE_HERITAGE]
	if(!preset_id)
		return null
	var/datum/species_preset/preset = GLOB.species_presets[preset_id]
	if(preset?.frame_locked && !preset.frame_intact_in_dna(src))
		return null
	return preset

/// Returns the legacy species type that species checks should treat this DNA as, or null if none applies.
/datum/dna/proc/get_heritage_species_type()
	if(!species?.uses_heritage)
		return null
	return species.heritage_legacy_type

/**
 * Returns TRUE if this DNA's heritage counts as the given species type (or a subtype of it).
 * Mirrors `istype(dna.species, species_type)` for species checks.
 */
/datum/dna/proc/heritage_is_species(datum/species/species_type)
	if(!species?.uses_heritage)
		return FALSE
	for(var/identity_type in species.heritage_identity_types)
		if(ispath(identity_type, species_type))
			return TRUE
	return FALSE

/// The species type that type-based lookups should use for this DNA: the heritage's if it has one.
/datum/dna/proc/get_effective_species_type()
	return get_heritage_species_type() || species?.type

/// Returns the prototypes of the heritage quirks stored in this DNA.
/datum/dna/proc/get_heritage_quirks()
	RETURN_TYPE(/list)
	return heritage_quirks_from_feature(features[FEATURE_HERITAGE_QUIRKS])

/// Adds or removes a heritage quirk from this DNA. Returns TRUE if anything changed.
/datum/dna/proc/set_heritage_quirk(quirk_type, has_quirk)
	var/list/quirk_types = list()
	for(var/datum/quirk/heritage/heritage as anything in get_heritage_quirks())
		quirk_types += heritage.type
	if(has_quirk == (quirk_type in quirk_types))
		return FALSE
	if(has_quirk)
		quirk_types += quirk_type
	else
		quirk_types -= quirk_type
	features[FEATURE_HERITAGE_QUIRKS] = jointext(quirk_types, ";")
	return TRUE

/// Parses the flat `FEATURE_HERITAGE_QUIRKS` text into heritage quirk prototypes. Cached, because species changes are frequent.
/proc/heritage_quirks_from_feature(feature_text)
	RETURN_TYPE(/list)
	var/static/list/parsed_features = list()
	if(!feature_text)
		return list()
	var/list/quirks = parsed_features[feature_text]
	if(isnull(quirks))
		quirks = list()
		var/list/prototypes = get_heritage_quirk_prototypes()
		for(var/quirk_text in splittext(feature_text, ";"))
			var/datum/quirk/heritage/heritage = prototypes[text2path(quirk_text)]
			if(heritage)
				quirks += heritage
		parsed_features[feature_text] = quirks
	return quirks

/// Returns the preset this character's identity comes from, or null. Mirrors `/datum/dna/proc/get_heritage()`.
/datum/preferences/proc/get_active_preset()
	RETURN_TYPE(/datum/species_preset)
	if(read_preference(/datum/preference/choiced/species) != /datum/species/custom)
		return null
	var/datum/species_preset/preset = GLOB.species_presets[read_preference(/datum/preference/choiced/species_preset)]
	if(!preset?.frame_locked)
		return preset
	var/list/frame_styles = preset.get_limb_styles()
	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		if(read_preference(limb_pref_type) != frame_styles[initial(limb_pref_type.body_zone)])
			return null
	return preset

/// The species prototype whose identity (languages, restrictions) applies to this character.
/datum/preferences/proc/get_identity_species()
	RETURN_TYPE(/datum/species)
	var/datum/species_preset/preset = get_active_preset()
	if(preset)
		return GLOB.species_prototypes[preset.legacy_species_type]
	return GLOB.species_prototypes[read_preference(/datum/preference/choiced/species)]

/datum/preferences/proc/get_species_identity_id()
	var/datum/species/identity = get_identity_species()
	return identity.id

/// The tongue type this character will spawn with: a tongue augment, then a heritage that replaces it (a diet, or biology like a hemophage's), then their species'.
/datum/preferences/proc/get_planned_tongue()
	var/datum/augment_item/organ/tongue_augment = astype(GLOB.augment_items[augments?[AUGMENT_SLOT_TONGUE]], /datum/augment_item/organ)
	if(tongue_augment)
		return tongue_augment.get_organ_path(src)
	var/datum/species/species = GLOB.species_prototypes[read_preference(/datum/preference/choiced/species)]
	if(species.uses_heritage)
		var/list/prototypes = get_heritage_quirk_prototypes()
		for(var/quirk_name in all_quirks)
			var/datum/quirk/heritage/heritage = prototypes[SSquirks.quirks[quirk_name]]
			if(heritage && (ORGAN_SLOT_TONGUE in heritage.organ_slots))
				var/datum/species/source = GLOB.species_prototypes[heritage.source_species]
				return source.get_mutant_organ_type_for_slot(ORGAN_SLOT_TONGUE)
	return species.get_mutant_organ_type_for_slot(ORGAN_SLOT_TONGUE)

/// Returns FALSE if this character's species or heritage can't use food preferences.
/datum/preferences/proc/allows_food_preferences()
	var/datum/species/species = GLOB.species_prototypes[read_preference(/datum/preference/choiced/species)]
	if(!species.allows_food_preferences())
		return FALSE
	if(!species.uses_heritage)
		return TRUE
	var/list/prototypes = get_heritage_quirk_prototypes()
	for(var/quirk_name in all_quirks)
		var/datum/quirk/heritage/heritage = prototypes[SSquirks.quirks[quirk_name]]
		if(heritage?.blocks_food_preferences)
			return FALSE
	return TRUE

/// Whether this mob's species gives them nitrogen lungs. Reads the species rather than the organ, so it also works on previews.
/mob/living/carbon/human/proc/species_breathes_nitrogen()
	return ispath(dna?.species?.mutantlungs, /obj/item/organ/lungs/nitrogen)

/// Updates a preference like `update_preference()`, without redrawing the preview. For changing many at once.
/datum/preferences/proc/update_preference_quietly(datum/preference/preference, preference_value)
	var/new_value = preference.deserialize(preference_value, src)
	if(!preference.write(null, new_value, src))
		return FALSE
	recently_updated_keys |= preference.type
	value_cache[preference.type] = new_value
	return TRUE
