/**
 * The limb style picked for one body zone. Applied before the species, so `resolve_from_dna()` can read it.
 * Shown on the Body Builder tab through its middleware, rather than in the generic feature lists.
 */
/datum/preference/choiced/custom_limb
	abstract_type = /datum/preference/choiced/custom_limb
	category = "body_builder"
	savefile_identifier = PREFERENCE_CHARACTER
	priority = PREFERENCE_PRIORITY_PRE_SPECIES
	can_randomize = FALSE
	/// The BODY_ZONE_X this preference picks a limb for.
	var/body_zone
	/// Name of the body zone in the UI.
	var/zone_name

/datum/preference/choiced/custom_limb/init_possible_values()
	var/list/all_styles = get_selectable_limb_styles()
	return assoc_to_keys(all_styles[body_zone])

/datum/preference/choiced/custom_limb/create_default_value()
	return "Human"

/datum/preference/choiced/custom_limb/is_accessible(datum/preferences/preferences)
	..()
	return FALSE

/datum/preference/choiced/custom_limb/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	if(preferences?.read_preference(/datum/preference/choiced/species) != /datum/species/custom)
		return
	target.dna.features[FEATURE_CUSTOM_LIMB(body_zone)] = value

/datum/preference/choiced/custom_limb/head
	savefile_key = "custom_limb_head"
	body_zone = BODY_ZONE_HEAD
	zone_name = "Head"

/datum/preference/choiced/custom_limb/chest
	savefile_key = "custom_limb_chest"
	body_zone = BODY_ZONE_CHEST
	zone_name = "Chest"

/datum/preference/choiced/custom_limb/l_arm
	savefile_key = "custom_limb_l_arm"
	body_zone = BODY_ZONE_L_ARM
	zone_name = "Left Arm"

/datum/preference/choiced/custom_limb/r_arm
	savefile_key = "custom_limb_r_arm"
	body_zone = BODY_ZONE_R_ARM
	zone_name = "Right Arm"

/datum/preference/choiced/custom_limb/l_leg
	savefile_key = "custom_limb_l_leg"
	body_zone = BODY_ZONE_L_LEG
	zone_name = "Left Leg"

/datum/preference/choiced/custom_limb/r_leg
	savefile_key = "custom_limb_r_leg"
	body_zone = BODY_ZONE_R_LEG
	zone_name = "Right Leg"
