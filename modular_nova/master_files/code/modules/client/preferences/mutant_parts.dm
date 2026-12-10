/datum/config_entry/flag/disable_mismatched_parts
	default = FALSE

/datum/preference/toggle/allow_mismatched_parts
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "allow_mismatched_parts_toggle"
	default_value = FALSE

/datum/preference/toggle/allow_mismatched_parts/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return // we dont actually want this to do anything

/datum/preference/toggle/allow_mismatched_parts/is_accessible(datum/preferences/preferences)
	if(CONFIG_GET(flag/disable_mismatched_parts))
		return FALSE
	return ..()

/datum/preference/toggle/allow_mismatched_parts/deserialize(input)
	if(CONFIG_GET(flag/disable_mismatched_parts))
		return FALSE
	return ..()

/datum/preference/toggle/allow_mismatched_hair_color
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "allow_mismatched_hair_color_toggle"
	default_value = TRUE

/datum/preference/toggle/allow_mismatched_hair_color/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return // applied in apply_supplementary_body_changes()

/datum/preference/toggle/allow_mismatched_hair_color/is_accessible(datum/preferences/preferences)
	var/datum/species/species = preferences.read_preference(/datum/preference/choiced/species)
	if(!ispath(species, /datum/species/jelly)) // only slimes can see this pref
		return FALSE
	return ..()

/datum/preference/toggle/allow_emissives
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "allow_emissives_toggle" // no 'e' so it goes right after allow_mismatched_parts, not before
	default_value = FALSE

/datum/preference/toggle/allow_emissives/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return TRUE // we dont actually want this to do anything

/datum/preference/toggle/skin_tone_toggle
	priority = PREFERENCE_PRIORITY_BODYPARTS // we override species trait thus we go after species
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "skin_tone_toggle"
	can_randomize = FALSE
	relevant_inherent_trait = TRAIT_USES_SKINTONES

/datum/preference/toggle/skin_tone_toggle/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	// Custom species keep the limbs they picked. Saved in DNA so that copies of this body keep the same coloring.
	if(target.dna.species.uses_heritage)
		target.dna.features[FEATURE_CUSTOM_MUTANT_SKIN] = !value
		if(!value)
			REMOVE_TRAIT(target, TRAIT_USES_SKINTONES, SPECIES_TRAIT)
			ADD_TRAIT(target, TRAIT_MUTANT_COLORS, SPECIES_TRAIT)
		return TRUE
	if (is_accessible(preferences) && !value)
		REMOVE_TRAIT(target, TRAIT_USES_SKINTONES, SPECIES_TRAIT)
		ADD_TRAIT(target, TRAIT_MUTANT_COLORS, SPECIES_TRAIT)
		for(var/obj/item/bodypart/bodypart_to_change as anything in target.bodyparts)
			bodypart_to_change.change_appearance(icon = BODYPART_ICON_HUMANOID, id = SPECIES_HUMANOID, greyscale = TRUE)
	return TRUE

/datum/preference/choiced/skin_tone/is_accessible(datum/preferences/preferences)
	if (!..(preferences))
		return
	return preferences.read_preference(/datum/preference/toggle/skin_tone_toggle)

/datum/preference/tri_color/mutant_colors
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "mutant_colors_color"
	check_mode = TRICOLOR_NO_CHECK

/datum/preference/tri_color/mutant_colors/apply_to_human(mob/living/carbon/human/target, value)
	target.dna.features[FEATURE_MUTANT_COLOR] = value[1]
	target.dna.features[FEATURE_MUTANT_COLOR_TWO] = value[2]
	target.dna.features[FEATURE_MUTANT_COLOR_THREE] = value[3]

/datum/preference/toggle/eye_emissives
	savefile_key = "eye_emissives"
	savefile_identifier = PREFERENCE_CHARACTER
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	relevant_head_flag = HEAD_EYECOLOR

/datum/preference/toggle/eye_emissives/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	value = value && preferences && is_allowed(preferences)

	var/obj/item/organ/eyes/eyes_organ = target.get_organ_by_type(/obj/item/organ/eyes)
	target.emissive_eyes = value
	if (istype(eyes_organ))
		eyes_organ.is_emissive = value

/datum/preference/toggle/eye_emissives/create_default_value()
	return FALSE

/datum/preference/toggle/eye_emissives/is_accessible(datum/preferences/preferences)
	var/passed_initial_check = ..(preferences)
	var/allowed = is_allowed(preferences)
	return passed_initial_check && allowed

/**
 * If eye emissives are actually on.
 */
/datum/preference/toggle/eye_emissives/proc/is_allowed(datum/preferences/preferences)
	return preferences.read_preference(/datum/preference/toggle/allow_emissives)

// Body Markings - This isn't used anymore and thus I'm making it not do anything.

/datum/preference/toggle/mutant_toggle/body_markings
	savefile_key = "body_markings_toggle"
	relevant_mutant_bodypart = "body_markings"

/datum/preference/toggle/mutant_toggle/body_markings/is_accessible(datum/preferences/preferences)
	. = ..() // Got to do this because of linters.
	return FALSE

/datum/preference/toggle/mutant_toggle/body_markings/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/choiced/mutant_choice/body_markings
	savefile_key = "feature_body_markings"
	relevant_mutant_bodypart = "body_markings"
	type_to_check = /datum/preference/toggle/mutant_toggle/body_markings
	default_accessory_type = /datum/sprite_accessory/lizard_markings/none

/datum/preference/choiced/mutant_choice/body_markings/is_accessible(datum/preferences/preferences)
	. = ..() // Got to do this because of linters.
	return FALSE

/datum/preference/choiced/mutant_choice/body_markings/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/tri_color/body_markings
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "body_markings_color"
	relevant_mutant_bodypart = "body_markings"
	type_to_check = /datum/preference/toggle/mutant_toggle/body_markings

/datum/preference/tri_color/body_markings/is_accessible(datum/preferences/preferences)
	. = ..() // Got to do this because of linters.
	return FALSE

/datum/preference/tri_color/body_markings/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/tri_bool/body_markings
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "body_markings_emissive"
	relevant_mutant_bodypart = "body_markings"
	type_to_check = /datum/preference/toggle/mutant_toggle/body_markings

/datum/preference/tri_bool/body_markings/is_accessible(datum/preferences/preferences)
	. = ..() // Got to do this because of linters.
	return FALSE

/datum/preference/tri_bool/body_markings/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/// Tails

/datum/preference/toggle/mutant_toggle/tail
	savefile_key = "tail_toggle"
	relevant_mutant_bodypart = FEATURE_TAIL

/datum/preference/choiced/mutant_choice/tail
	savefile_key = "feature_tail"
	relevant_mutant_bodypart = FEATURE_TAIL
	type_to_check = /datum/preference/toggle/mutant_toggle/tail
	default_accessory_type = /datum/sprite_accessory/tails/none

/datum/preference/tri_color/tail
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "tail_color"
	relevant_mutant_bodypart = FEATURE_TAIL
	type_to_check = /datum/preference/toggle/mutant_toggle/tail

/datum/preference/tri_bool/tail
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "tail_emissive"
	relevant_mutant_bodypart = FEATURE_TAIL
	type_to_check = /datum/preference/toggle/mutant_toggle/tail

/datum/preference/toggle/mutant_toggle/tail/is_accessible(datum/preferences/preferences)
	return ..() && !preferences.has_taur_tail() && preferences.species_grows_legs()

/datum/preference/choiced/mutant_choice/tail/is_part_enabled(datum/preferences/preferences)
	return ..() && !preferences.has_taur_tail() && preferences.species_grows_legs()

/datum/preference/tri_color/tail/is_accessible(datum/preferences/preferences)
	return ..() && !preferences.has_taur_tail() && preferences.species_grows_legs()

/datum/preference/tri_bool/tail/is_accessible(datum/preferences/preferences)
	return ..() && !preferences.has_taur_tail() && preferences.species_grows_legs()

/// Snouts

/datum/preference/toggle/mutant_toggle/snout
	savefile_key = "snout_toggle"
	relevant_mutant_bodypart = FEATURE_SNOUT

/datum/preference/choiced/mutant_choice/snout
	savefile_key = "feature_snout"
	relevant_mutant_bodypart = FEATURE_SNOUT
	type_to_check = /datum/preference/toggle/mutant_toggle/snout
	default_accessory_type = /datum/sprite_accessory/snouts/none

/datum/preference/choiced/mutant_choice/snout/apply_to_human(mob/living/carbon/human/target, value)
	. = ..()

	var/obj/item/bodypart/head/our_head = target.get_bodypart(BODY_ZONE_HEAD)
	if(isnull(our_head)) // dullahans.
		return

	if(.)
		our_head.bodyshape |= BODYSHAPE_SNOUTED
	else
		our_head.bodyshape &= ~BODYSHAPE_SNOUTED
	target.synchronize_bodytypes()
	target.synchronize_bodyshapes()

/datum/preference/tri_color/snout
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "snout_color"
	relevant_mutant_bodypart = FEATURE_SNOUT
	type_to_check = /datum/preference/toggle/mutant_toggle/snout

/datum/preference/tri_bool/snout
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "snout_emissive"
	relevant_mutant_bodypart = FEATURE_SNOUT
	type_to_check = /datum/preference/toggle/mutant_toggle/snout

/// Horns

/datum/preference/toggle/mutant_toggle/horns
	savefile_key = "horns_toggle"
	relevant_mutant_bodypart = FEATURE_HORNS

/datum/preference/choiced/mutant_choice/horns
	savefile_key = "feature_horns"
	relevant_mutant_bodypart = FEATURE_HORNS
	type_to_check = /datum/preference/toggle/mutant_toggle/horns
	default_accessory_type = /datum/sprite_accessory/horns/none

/datum/preference/tri_color/horns
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "horns_color"
	relevant_mutant_bodypart = FEATURE_HORNS
	type_to_check = /datum/preference/toggle/mutant_toggle/horns

/datum/preference/tri_bool/horns
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "horns_emissive"
	relevant_mutant_bodypart = FEATURE_HORNS
	type_to_check = /datum/preference/toggle/mutant_toggle/horns

/// Ears

/datum/preference/toggle/mutant_toggle/ears
	savefile_key = "ears_toggle"
	relevant_mutant_bodypart = FEATURE_EARS

/datum/preference/choiced/mutant_choice/ears
	savefile_key = "feature_ears"
	relevant_mutant_bodypart = FEATURE_EARS
	type_to_check = /datum/preference/toggle/mutant_toggle/ears
	default_accessory_type = /datum/sprite_accessory/ears/external/none

/datum/preference/tri_color/ears
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "ears_color"
	relevant_mutant_bodypart = FEATURE_EARS
	type_to_check = /datum/preference/toggle/mutant_toggle/ears

/datum/preference/tri_bool/ears
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "ears_emissive"
	relevant_mutant_bodypart = FEATURE_EARS
	type_to_check = /datum/preference/toggle/mutant_toggle/ears

/// Wings

/datum/preference/toggle/mutant_toggle/wings
	savefile_key = "wings_toggle"
	relevant_mutant_bodypart = FEATURE_WINGS

/datum/preference/choiced/mutant_choice/wings
	savefile_key = "feature_wings"
	relevant_mutant_bodypart = FEATURE_WINGS
	type_to_check = /datum/preference/toggle/mutant_toggle/wings
	default_accessory_type = /datum/sprite_accessory/wings/none

/datum/preference/tri_color/wings
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "wings_color"
	relevant_mutant_bodypart = FEATURE_WINGS
	type_to_check = /datum/preference/toggle/mutant_toggle/wings

/datum/preference/tri_bool/wings
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "wings_emissive"
	relevant_mutant_bodypart = FEATURE_WINGS
	type_to_check = /datum/preference/toggle/mutant_toggle/wings

/// Frills

/datum/preference/toggle/mutant_toggle/frills
	savefile_key = "frills_toggle"
	relevant_mutant_bodypart = FEATURE_FRILLS

/datum/preference/choiced/mutant_choice/frills
	savefile_key = "feature_frills"
	relevant_mutant_bodypart = FEATURE_FRILLS
	type_to_check = /datum/preference/toggle/mutant_toggle/frills
	default_accessory_type = /datum/sprite_accessory/frills/none

/datum/preference/tri_color/frills
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "frills_color"
	relevant_mutant_bodypart = FEATURE_FRILLS
	type_to_check = /datum/preference/toggle/mutant_toggle/frills

/datum/preference/tri_bool/frills
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "frills_emissive"
	relevant_mutant_bodypart = FEATURE_FRILLS
	type_to_check = /datum/preference/toggle/mutant_toggle/frills

/// Spines

/datum/preference/toggle/mutant_toggle/spines
	savefile_key = "spines_toggle"
	relevant_mutant_bodypart = FEATURE_SPINES

/datum/preference/choiced/mutant_choice/spines
	savefile_key = "feature_spines"
	relevant_mutant_bodypart = FEATURE_SPINES
	type_to_check = /datum/preference/toggle/mutant_toggle/spines
	default_accessory_type = /datum/sprite_accessory/spines/none

/datum/preference/tri_color/spines
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "spines_color"
	relevant_mutant_bodypart = FEATURE_SPINES
	type_to_check = /datum/preference/toggle/mutant_toggle/spines

/datum/preference/tri_bool/spines
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "spines_emissive"
	relevant_mutant_bodypart = FEATURE_SPINES
	type_to_check = /datum/preference/toggle/mutant_toggle/spines

/// Caps

/datum/preference/toggle/mutant_toggle/caps
	savefile_key = "caps_toggle"
	relevant_mutant_bodypart = FEATURE_MUSH_CAP

/datum/preference/choiced/mutant_choice/caps
	savefile_key = "feature_caps"
	relevant_mutant_bodypart = FEATURE_MUSH_CAP
	type_to_check = /datum/preference/toggle/mutant_toggle/caps
	default_accessory_type = /datum/sprite_accessory/caps/none

/datum/preference/tri_color/caps
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "caps_color"
	relevant_mutant_bodypart = FEATURE_MUSH_CAP
	type_to_check = /datum/preference/toggle/mutant_toggle/caps

/datum/preference/tri_bool/caps
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "caps_emissive"
	relevant_mutant_bodypart = FEATURE_MUSH_CAP
	type_to_check = /datum/preference/toggle/mutant_toggle/caps

/// Moth Antennae

/datum/preference/toggle/mutant_toggle/moth_antennae
	savefile_key = "moth_antennae_toggle"
	relevant_mutant_bodypart = FEATURE_MOTH_ANTENNAE

/datum/preference/choiced/mutant_choice/moth_antennae
	savefile_key = "feature_moth_antennae"
	relevant_mutant_bodypart = FEATURE_MOTH_ANTENNAE
	type_to_check = /datum/preference/toggle/mutant_toggle/moth_antennae
	default_accessory_type = /datum/sprite_accessory/moth_antennae/none

/datum/preference/tri_color/moth_antennae
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "moth_antennae_color"
	relevant_mutant_bodypart = FEATURE_MOTH_ANTENNAE
	type_to_check = /datum/preference/toggle/mutant_toggle/moth_antennae

/datum/preference/tri_bool/moth_antennae
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "moth_antennae_emissive"
	relevant_mutant_bodypart = FEATURE_MOTH_ANTENNAE
	type_to_check = /datum/preference/toggle/mutant_toggle/moth_antennae

/// Moth Markings - They don't work, and we use regular markings for those anyway, so we're going to disable them.

/datum/preference/toggle/mutant_toggle/moth_markings
	savefile_key = "moth_markings_toggle"
	relevant_mutant_bodypart = FEATURE_MOTH_MARKINGS

/datum/preference/toggle/mutant_toggle/moth_markings/is_accessible(datum/preferences/preferences)
	. = ..() // Got to do this because of linters.
	return FALSE

/datum/preference/choiced/mutant_choice/moth_markings
	savefile_key = "feature_moth_markings"
	relevant_mutant_bodypart = FEATURE_MOTH_MARKINGS
	type_to_check = /datum/preference/toggle/mutant_toggle/moth_markings
	default_accessory_type = /datum/sprite_accessory/moth_markings/none

/datum/preference/choiced/mutant_choice/moth_markings/is_accessible(datum/preferences/preferences)
	. = ..() // Got to do this because of linters.
	return FALSE

/datum/preference/choiced/mutant_choice/moth_markings/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/tri_color/moth_markings
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "moth_markings_color"
	relevant_mutant_bodypart = FEATURE_MOTH_MARKINGS
	type_to_check = /datum/preference/toggle/mutant_toggle/moth_markings

/datum/preference/tri_color/moth_markings/is_accessible(datum/preferences/preferences)
	. = ..() // Got to do this because of linters.
	return FALSE

/datum/preference/tri_color/moth_markings/apply_to_human(mob/living/carbon/human/target, value)
	return FALSE

/datum/preference/tri_bool/moth_markings
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "moth_markings_emissive"
	relevant_mutant_bodypart = FEATURE_MOTH_MARKINGS
	type_to_check = /datum/preference/toggle/mutant_toggle/moth_markings

/datum/preference/tri_bool/moth_markings/is_accessible(datum/preferences/preferences)
	. = ..() // Got to do this because of linters.
	return FALSE

/datum/preference/tri_bool/moth_markings/apply_to_human(mob/living/carbon/human/target, value)
	return FALSE

/// Fluff

/datum/preference/toggle/mutant_toggle/fluff
	savefile_key = "fluff_toggle"
	relevant_mutant_bodypart = FEATURE_FLUFF

/datum/preference/choiced/mutant_choice/fluff
	savefile_key = "feature_fluff"
	relevant_mutant_bodypart = FEATURE_FLUFF
	type_to_check = /datum/preference/toggle/mutant_toggle/fluff
	default_accessory_type = /datum/sprite_accessory/fluff/moth/none

/datum/preference/tri_color/fluff
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "fluff_color"
	relevant_mutant_bodypart = FEATURE_FLUFF
	type_to_check = /datum/preference/toggle/mutant_toggle/fluff

/datum/preference/tri_bool/fluff
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "fluff_emissive"
	relevant_mutant_bodypart = FEATURE_FLUFF
	type_to_check = /datum/preference/toggle/mutant_toggle/fluff

/// IPC Screens

/datum/preference/choiced/mutant_choice/ipc_screen
	savefile_key = "feature_ipc_screen"
	main_feature_name = "IPC Screen"
	category = PREFERENCE_CATEGORY_FEATURES
	relevant_mutant_bodypart = FEATURE_SYNTH_SCREEN
	default_accessory_type = /datum/sprite_accessory/screen/none
	should_generate_icons = TRUE
	generate_icons = TRUE
	crop_area = list(11, 22, 21, 32) // We want just the head.
	greyscale_color = DEFAULT_SYNTH_SCREEN_COLOR
	flexible_mismatch = FALSE

/datum/preference/choiced/mutant_choice/ipc_screen/is_part_enabled(datum/preferences/preferences)
	return TRUE

/datum/preference/choiced/mutant_choice/ipc_screen/generate_icon_state(datum/sprite_accessory/sprite_accessory, original_icon_state)
	return "m_ipc_screen_[original_icon_state]_FRONT_UNDER"

/datum/preference/choiced/mutant_choice/ipc_screen/compile_constant_data()
	var/list/data = ..()

	data[SUPPLEMENTAL_FEATURE_KEY] = "ipc_screen_color"

	return data

/datum/preference/choiced/mutant_choice/ipc_screen/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	var/species_path = preferences?.read_preference(/datum/preference/choiced/species)
	if(!ispath(species_path, /datum/species/synthetic)) // This is what we do so it doesn't show up on non-synthetics.
		return

	return ..()

/datum/preference/color/mutant/ipc_screen_color
	category = PREFERENCE_CATEGORY_SUPPLEMENTAL_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "ipc_screen_color"
	relevant_mutant_bodypart = FEATURE_SYNTH_SCREEN
	priority = PREFERENCE_PRIORITY_PRE_SPECIES // This needs to run AFTER the choiced so it can apply before insertion, but before species.

/datum/preference/toggle/emissive/ipc_screen_emissive
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "ipc_screen_emissive"
	relevant_mutant_bodypart = FEATURE_SYNTH_SCREEN
	check_mode = TRICOLOR_CHECK_ACCESSORY
	type_to_check = /datum/preference/choiced/mutant_choice/ipc_screen

/datum/preference/toggle/emissive/ipc_screen_emissive/is_accessible(datum/preferences/preferences)
	if (!..(preferences))
		return FALSE
	if(preferences.read_preference(type_to_check))
		var/datum/preference/choiced/mutant_choice/ipc_screen/ipc_screen_pref = GLOB.preference_entries[type_to_check]
		return ipc_screen_pref.is_accessible(preferences) // check if the associated type is even accessible

/// IPC Antennas

/datum/preference/toggle/mutant_toggle/synth_antenna
	savefile_key = "ipc_antenna_toggle"
	relevant_mutant_bodypart = FEATURE_SYNTH_ANTENNA

/datum/preference/choiced/mutant_choice/synth_antenna
	savefile_key = "feature_ipc_antenna"
	relevant_mutant_bodypart = FEATURE_SYNTH_ANTENNA
	default_accessory_type = /datum/sprite_accessory/antenna/none
	type_to_check = /datum/preference/toggle/mutant_toggle/synth_antenna

/datum/preference/tri_color/synth_antenna
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "ipc_antenna_color"
	relevant_mutant_bodypart = FEATURE_SYNTH_ANTENNA
	type_to_check = /datum/preference/toggle/mutant_toggle/synth_antenna

/datum/preference/tri_bool/synth_antenna_emissive
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "ipc_antenna_emissive"
	relevant_mutant_bodypart = FEATURE_SYNTH_ANTENNA
	type_to_check = /datum/preference/toggle/mutant_toggle/synth_antenna

/// IPC Chassis

/datum/preference/choiced/mutant_choice/synth_chassis
	savefile_key = "feature_ipc_chassis"
	main_feature_name = "Chassis Appearance"
	category = PREFERENCE_CATEGORY_FEATURES
	relevant_mutant_bodypart = FEATURE_SYNTH_CHASSIS
	default_accessory_type = /datum/sprite_accessory/synth_chassis
	should_generate_icons = TRUE
	generate_icons = TRUE
	crop_area = list(8, 8, 24, 24) // We want just the body.
	greyscale_color = DEFAULT_SYNTH_PART_COLOR
	flexible_mismatch = FALSE

/datum/preference/choiced/mutant_choice/synth_chassis/generate_icon_state(datum/sprite_accessory/sprite_accessory, original_icon_state)
	// If this isn't the right type, we have much bigger problems.
	var/datum/sprite_accessory/synth_chassis/chassis = sprite_accessory
	return "[original_icon_state]_chest[chassis.dimorphic ? "_m" : ""]"

/datum/preference/choiced/mutant_choice/synth_chassis/is_part_enabled(datum/preferences/preferences)
	return TRUE

/datum/preference/choiced/mutant_choice/synth_chassis/compile_constant_data()
	var/list/data = ..()

	data[SUPPLEMENTAL_FEATURE_KEY] = "ipc_chassis_color"

	return data

/datum/preference/color/mutant/synth_chassis
	category = PREFERENCE_CATEGORY_SUPPLEMENTAL_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "ipc_chassis_color"
	relevant_mutant_bodypart = FEATURE_SYNTH_CHASSIS
	priority = PREFERENCE_PRIORITY_PRE_SPECIES // This needs to run AFTER the choiced so it can apply before insertion, but before species.

/// IPC Head

/datum/preference/choiced/mutant_choice/synth_head
	savefile_key = "feature_ipc_head"
	main_feature_name = "Head Appearance"
	category = PREFERENCE_CATEGORY_FEATURES
	relevant_mutant_bodypart = FEATURE_SYNTH_HEAD
	default_accessory_type = /datum/sprite_accessory/synth_head
	should_generate_icons = TRUE
	generate_icons = TRUE
	crop_area = list(11, 22, 21, 32) // We want just the head.
	greyscale_color = DEFAULT_SYNTH_PART_COLOR
	flexible_mismatch = FALSE

/datum/preference/choiced/mutant_choice/synth_head/generate_icon_state(datum/sprite_accessory/sprite_accessory, original_icon_state)
	// If this isn't the right type, we have much bigger problems.
	var/datum/sprite_accessory/synth_head/head = sprite_accessory
	return "[original_icon_state]_head[head.dimorphic ? "_m" : ""]"

/datum/preference/choiced/mutant_choice/synth_head/is_part_enabled(datum/preferences/preferences)
	return TRUE

/datum/preference/choiced/mutant_choice/synth_head/compile_constant_data()
	var/list/data = ..()

	data[SUPPLEMENTAL_FEATURE_KEY] = "ipc_head_color"

	return data

/datum/preference/color/mutant/synth_head
	category = PREFERENCE_CATEGORY_SUPPLEMENTAL_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "ipc_head_color"
	relevant_mutant_bodypart = FEATURE_SYNTH_HEAD
	priority = PREFERENCE_PRIORITY_PRE_SPECIES // This needs to run AFTER the choiced so it can apply before insertion, but before species.

// Synth Hair Opacity

/datum/preference/toggle/mutant_toggle/hair_opacity
	savefile_key = "feature_hair_opacity_toggle"
	relevant_mutant_bodypart = FEATURE_SYNTH_HAIR

/datum/preference/numeric/hair_opacity
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "feature_hair_opacity"
	relevant_mutant_bodypart = FEATURE_SYNTH_HAIR
	maximum = 255
	minimum = 40 // Any lower, and hair's borderline invisible on lighter colours.

/datum/preference/numeric/hair_opacity/create_default_value()
	return maximum

/datum/preference/numeric/hair_opacity/is_accessible(datum/preferences/preferences)
	var/passed_initial_check = ..(preferences)
	var/allowed = preferences.read_preference(/datum/preference/toggle/allow_mismatched_parts) && preferences.read_preference(/datum/preference/toggle/mutant_toggle/hair_opacity)
	return passed_initial_check || allowed

/**
 * Actually applied. Slimmed down version of the logic in is_available() that actually works when spawning or drawing the character.
 *
 * Returns TRUE if feature is visible.
 *
 * Arguments:
 * * target - The character this is being applied to.
 * * preferences - The relevant character preferences.
 */
/datum/preference/numeric/hair_opacity/proc/is_visible(mob/living/carbon/human/target, datum/preferences/preferences)
	if(!preferences.read_preference(/datum/preference/toggle/mutant_toggle/hair_opacity))
		return FALSE

	if(preferences.read_preference(/datum/preference/toggle/allow_mismatched_parts))
		return TRUE

	var/species_type = preferences.read_preference(/datum/preference/choiced/species)
	var/datum/species/species = GLOB.species_prototypes[species_type]

	return (savefile_key in species.get_features())

/datum/preference/numeric/hair_opacity/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	if(!preferences || !is_visible(target, preferences))
		return FALSE

	target.hair_alpha = value
	return TRUE

/// Skrell Hair

/datum/preference/toggle/mutant_toggle/skrell_hair
	savefile_key = "skrell_hair_toggle"
	relevant_mutant_bodypart = FEATURE_SKRELL_HAIR

/datum/preference/choiced/mutant_choice/skrell_hair
	savefile_key = "feature_skrell_hair"
	relevant_mutant_bodypart = FEATURE_SKRELL_HAIR
	type_to_check = /datum/preference/toggle/mutant_toggle/skrell_hair
	default_accessory_type = /datum/sprite_accessory/skrell_hair/none

/datum/preference/tri_color/skrell_hair
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "skrell_hair_color"
	relevant_mutant_bodypart = FEATURE_SKRELL_HAIR
	type_to_check = /datum/preference/toggle/mutant_toggle/skrell_hair

/datum/preference/tri_bool/skrell_hair
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "skrell_hair_emissive"
	relevant_mutant_bodypart = FEATURE_SKRELL_HAIR
	type_to_check = /datum/preference/toggle/mutant_toggle/skrell_hair

/// Taur

/datum/preference/toggle/mutant_toggle/taur
	savefile_key = "taur_toggle"
	relevant_mutant_bodypart = FEATURE_TAUR

/datum/preference/choiced/mutant_choice/taur
	savefile_key = "feature_taur"
	relevant_mutant_bodypart = FEATURE_TAUR
	type_to_check = /datum/preference/toggle/mutant_toggle/taur
	default_accessory_type = /datum/sprite_accessory/taur/none

/datum/preference/tri_color/taur
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "taur_color"
	relevant_mutant_bodypart = FEATURE_TAUR
	type_to_check = /datum/preference/toggle/mutant_toggle/taur

/datum/preference/tri_bool/taur
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "taur_emissive"
	relevant_mutant_bodypart = FEATURE_TAUR
	type_to_check = /datum/preference/toggle/mutant_toggle/taur

/datum/preference/toggle/mutant_toggle/taur/is_accessible(datum/preferences/preferences)
	return ..() && preferences.species_grows_legs()

/datum/preference/choiced/mutant_choice/taur/is_part_enabled(datum/preferences/preferences)
	return ..() && preferences.species_grows_legs()

/datum/preference/tri_color/taur/is_accessible(datum/preferences/preferences)
	return ..() && preferences.species_grows_legs()

/datum/preference/tri_bool/taur/is_accessible(datum/preferences/preferences)
	return ..() && preferences.species_grows_legs()

/**
 * Returns whether these preferences give the character a taur body that brings its own tail.
 *
 * That tail fills the tail slot, so the tail preferences step aside while it is chosen. Their saved
 * values are kept for when the character goes back to a taur without one.
 *
 * Returns:
 * - TRUE: The taur choice will be applied and its body has a tail, drawn separately or baked in.
 * - FALSE: No taur will be applied, or its body has no tail.
 */
/datum/preferences/proc/has_taur_tail()
	var/datum/preference/choiced/mutant_choice/taur/taur_preference = GLOB.preference_entries[/datum/preference/choiced/mutant_choice/taur]
	if(!taur_preference.is_visible(preferences = src))
		return FALSE
	var/datum/sprite_accessory/taur/taur = SSaccessories.sprite_accessories[FEATURE_TAUR][read_preference(/datum/preference/choiced/mutant_choice/taur)]
	return taur?.has_tail

/**
 * Returns whether the chosen species grows legs of its own.
 *
 * A taur body replaces the legs, and a legless species' own tail fills the tail slot, so neither the
 * taur nor the tail preferences apply to one. Their saved values are kept for other species.
 */
/datum/preferences/proc/species_grows_legs()
	var/datum/species/species = GLOB.species_prototypes[read_preference(/datum/preference/choiced/species)]
	return species.grows_legs()

/// Xenodorsal

/datum/preference/toggle/mutant_toggle/xenodorsal
	savefile_key = "xenodorsal_toggle"
	relevant_mutant_bodypart = FEATURE_XENODORSAL

/datum/preference/choiced/mutant_choice/xenodorsal
	savefile_key = "feature_xenodorsal"
	relevant_mutant_bodypart = FEATURE_XENODORSAL
	type_to_check = /datum/preference/toggle/mutant_toggle/xenodorsal
	default_accessory_type = /datum/sprite_accessory/xenodorsal/none

/datum/preference/tri_color/xenodorsal
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "xenodorsal_color"
	relevant_mutant_bodypart = FEATURE_XENODORSAL
	type_to_check = /datum/preference/toggle/mutant_toggle/xenodorsal

/datum/preference/tri_bool/xenodorsal
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "xenodorsal_emissive"
	relevant_mutant_bodypart = FEATURE_XENODORSAL
	type_to_check = /datum/preference/toggle/mutant_toggle/xenodorsal

/// Xeno heads

/datum/preference/toggle/mutant_toggle/xenohead
	savefile_key = "xenohead_toggle"
	relevant_mutant_bodypart = FEATURE_XENOHEAD

/datum/preference/choiced/mutant_choice/xenohead
	savefile_key = "feature_xenohead"
	relevant_mutant_bodypart = FEATURE_XENOHEAD
	type_to_check = /datum/preference/toggle/mutant_toggle/xenohead
	default_accessory_type = /datum/sprite_accessory/xenohead/none

/datum/preference/tri_color/xenohead
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "xenohead_color"
	relevant_mutant_bodypart = FEATURE_XENOHEAD
	type_to_check = /datum/preference/toggle/mutant_toggle/xenohead

/datum/preference/tri_bool/xenohead
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "xenohead_emissive"
	relevant_mutant_bodypart = FEATURE_XENOHEAD
	type_to_check = /datum/preference/toggle/mutant_toggle/xenohead


/// Head Accessories - Unless more get added, this is only able to be applied for one person, a donator only thing

/datum/preference/toggle/mutant_toggle/head_acc
	savefile_key = "head_acc_toggle"
	relevant_mutant_bodypart = FEATURE_HEAD_ACCESSORY

/datum/preference/choiced/mutant_choice/head_acc
	savefile_key = "feature_head_acc"
	relevant_mutant_bodypart = FEATURE_HEAD_ACCESSORY
	type_to_check = /datum/preference/toggle/mutant_toggle/head_acc
	default_accessory_type = /datum/sprite_accessory/head_accessory/none

/datum/preference/tri_color/head_acc
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "head_acc_color"
	relevant_mutant_bodypart = FEATURE_HEAD_ACCESSORY
	type_to_check = /datum/preference/toggle/mutant_toggle/head_acc

/datum/preference/tri_bool/head_acc
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "head_acc_emissive"
	relevant_mutant_bodypart = FEATURE_HEAD_ACCESSORY
	type_to_check = /datum/preference/toggle/mutant_toggle/head_acc

/// Neck Accessories - Same as head_acc

/datum/preference/toggle/mutant_toggle/neck_acc
	savefile_key = "neck_acc_toggle"
	relevant_mutant_bodypart = FEATURE_NECK_ACCESSORY

/datum/preference/choiced/mutant_choice/neck_acc
	savefile_key = "feature_neck_acc"
	relevant_mutant_bodypart = FEATURE_NECK_ACCESSORY
	type_to_check = /datum/preference/toggle/mutant_toggle/neck_acc
	default_accessory_type = /datum/sprite_accessory/neck_accessory/none

/datum/preference/tri_color/neck_acc
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "neck_acc_color"
	relevant_mutant_bodypart = FEATURE_NECK_ACCESSORY
	type_to_check = /datum/preference/toggle/mutant_toggle/neck_acc

/datum/preference/tri_bool/neck_acc
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "neck_acc_emissive"
	relevant_mutant_bodypart = FEATURE_NECK_ACCESSORY
	type_to_check = /datum/preference/toggle/mutant_toggle/neck_acc

/datum/preference/choiced/mutant_choice/pod_hair
	savefile_key = "feature_pod_hair"
	main_feature_name = "Hairstyle"
	category = PREFERENCE_CATEGORY_FEATURES
	relevant_mutant_bodypart = FEATURE_POD_HAIR
	default_accessory_type = /datum/sprite_accessory/pod_hair/ivy
	should_generate_icons = TRUE
	generate_icons = TRUE
	flexible_mismatch = FALSE

/datum/preference/choiced/mutant_choice/pod_hair/init_possible_values()
	return assoc_to_keys_features(SSaccessories.sprite_accessories[FEATURE_POD_HAIR])

/datum/preference/choiced/mutant_choice/pod_hair/icon_for(value)
	var/static/datum/universal_icon/pod_head
	if(isnull(pod_head))
		pod_head = uni_icon('icons/mob/human/bodyparts_greyscale.dmi', "pod_head_m")
		pod_head.blend_color(COLOR_GREEN, ICON_MULTIPLY)
	var/datum/sprite_accessory/pod_hair/pod_hair = SSaccessories.feature_list[FEATURE_POD_HAIR][value]
	var/datum/universal_icon/icon_with_hair = pod_head.copy()
	var/datum/universal_icon/icon_front_hair = uni_icon(pod_hair.icon, "m_pod_hair_[pod_hair.icon_state]_FRONT_OVER_HAIR")
	var/datum/universal_icon/icon_front = uni_icon(pod_hair.icon, "m_pod_hair_[pod_hair.icon_state]_FRONT_OVER")
	icon_front.blend_color(COLOR_MAGENTA, ICON_MULTIPLY)
	icon_front_hair.blend_color(COLOR_VIBRANT_LIME, ICON_MULTIPLY)
	icon_front_hair.blend_icon(icon_front, ICON_OVERLAY)
	icon_with_hair.blend_icon(icon_front_hair, ICON_OVERLAY)
	icon_with_hair.crop(10, 19, 22, 31)
	icon_with_hair.scale(32, 32)
	return icon_with_hair

// Non-podders don't need pod hair.
/datum/preference/choiced/mutant_choice/pod_hair/is_part_enabled(datum/preferences/preferences)
	return istype(preferences.get_identity_species(), /datum/species/pod)

/datum/preference/choiced/mutant_choice/pod_hair/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	var/datum/species/identity = preferences?.get_identity_species()
	if(!istype(identity, /datum/species/pod))
		return

	return ..()

/datum/preference/choiced/mutant_choice/pod_hair/compile_constant_data()
	var/list/data = ..()

	data[SUPPLEMENTAL_FEATURE_KEY] = "pod_hair_color"

	return data

/datum/preference/tri_color/pod_hair_color
	category = PREFERENCE_CATEGORY_SUPPLEMENTAL_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pod_hair_color"
	relevant_mutant_bodypart = FEATURE_POD_HAIR
	type_to_check = /datum/preference/choiced/mutant_choice/pod_hair

/datum/preference/toggle/emissive/pod_hair_emissive
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pod_hair_emissive"
	relevant_mutant_bodypart = FEATURE_POD_HAIR
	// This makes it so that it appears only when we have pod hair or allow mismatched parts.
	check_mode = TRICOLOR_CHECK_ACCESSORY
	type_to_check = /datum/preference/choiced/mutant_choice/pod_hair

// Holosynth color preference
/datum/preference/color/mutant/holosynth_color
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "holo_color"
	relevant_inherent_trait = TRAIT_HOLOSYNTH

/datum/preference/color/mutant/holosynth_color/create_default_value()
	return COLOR_WHITE

/datum/preference/color/mutant/holosynth_color/apply_to_human(mob/living/carbon/human/target, value)
	// default case, nothing to do here either, so skip processing
	if(value == COLOR_WHITE)
		target.dna.features["holo_color"] = value
		return

	// Nudge near-black choices up to the darkest legible hologram instead of snapping to white,
	// preserving the picked hue. Pure black has no hue to preserve → settle on dark gray.
	var/list/rgb_list = rgb2num(value)
	var/brightest = max(rgb_list[1], rgb_list[2], rgb_list[3])
	if(brightest < 80)
		if(brightest == 0)
			value = rgb(80, 80, 80)
		else
			var/scale = 80 / brightest
			value = rgb(rgb_list[1] * scale, rgb_list[2] * scale, rgb_list[3] * scale)
	target.dna.features["holo_color"] = value

