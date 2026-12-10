/datum/unit_test/augment_items

/datum/unit_test/augment_items/Run()
	var/list/slot_to_display = list(
		BODY_ZONE_L_ARM          = AUGMENT_SLOT_L_ARM,
		BODY_ZONE_PRECISE_L_HAND = AUGMENT_SLOT_L_HAND,
		BODY_ZONE_L_LEG          = AUGMENT_SLOT_L_LEG,
		BODY_ZONE_R_ARM          = AUGMENT_SLOT_R_ARM,
		BODY_ZONE_PRECISE_R_HAND = AUGMENT_SLOT_R_HAND,
		BODY_ZONE_R_LEG          = AUGMENT_SLOT_R_LEG,
		BODY_ZONE_HEAD           = AUGMENT_SLOT_HEAD,
		BODY_ZONE_CHEST          = AUGMENT_SLOT_CHEST,
	)
	var/list/flag_to_display = alist(
		ARM_LEFT   = AUGMENT_SLOT_L_ARM,
		ARM_RIGHT = AUGMENT_SLOT_R_ARM,
		LEG_LEFT   = AUGMENT_SLOT_L_LEG,
		LEG_RIGHT  = AUGMENT_SLOT_R_LEG,
		HEAD       = AUGMENT_SLOT_HEAD,
		CHEST      = AUGMENT_SLOT_CHEST,
		HAND_LEFT  = AUGMENT_SLOT_L_HAND,
		HAND_RIGHT = AUGMENT_SLOT_R_HAND,
	)

	for(var/datum/augment_item/limb/augment_path, augment_instance in GLOB.augment_items)
		var/datum/augment_item/limb/aug = augment_instance

		var/slot = aug.slot
		if(isnull(aug.slot))
			TEST_FAIL("[augment_path] does not have a slot set!")
			continue

		// Limb augment-specific
		var/datum/augment_item/limb/limb_aug = aug
		if(istype(limb_aug))
			var/slot_flag = limb_aug.slot_flag
			if(isnull(flag_to_display[slot_flag]))
				TEST_FAIL("[augment_path] has an invalid slot_flag value of [slot_flag]! valid values include: CHEST, LEG_LEFT, NONE")
				continue
			var/body_zone = aug.body_zone
			if(isnull(body_zone))
				TEST_FAIL("[augment_path] does not have a body_zone set!")
				continue

			var/expected_slot = slot_to_display[body_zone]
			TEST_ASSERT_EQUAL(slot, expected_slot, "augment_item ([augment_path]) has slot '[aug.slot]' but expected '[expected_slot]' from body_zone '[body_zone]'")

			var/expected_flag = flag_to_display[slot_flag]
			TEST_ASSERT_EQUAL(slot_flag, expected_flag, "augment_item ([augment_path]) has slot_flag '[aug.slot_flag]' but expected '[expected_flag]' for slot '[aug.slot]'")

			var/obj/item/bodypart/bodypart_path = aug.path
			var/expected_digitigrade = !!(bodypart_path::bodyshape & BODYSHAPE_DIGITIGRADE)
			TEST_ASSERT_EQUAL(aug.supports_digitigrade, expected_digitigrade, "augment_item ([augment_path]) should have supports_digitigrade = [expected_digitigrade])")

/// Augments+ has to check the slot names and choices the client sends, rather than trusting them.
/datum/unit_test/augment_pref_validation
	var/old_points_enabled
	var/old_default_quirk_points

/datum/unit_test/augment_pref_validation/Run()
	old_points_enabled = SSquirks.points_enabled
	old_default_quirk_points = SSquirks.default_quirk_points

	var/datum/preferences/preferences = new(new /datum/client_interface)
	var/datum/preference_middleware/limbs_and_markings/middleware = locate() in preferences.middleware
	TEST_ASSERT_NOTNULL(middleware, "Preferences have no limbs_and_markings middleware")
	var/datum/augment_item/implant = GLOB.augment_items[/datum/augment_item/implant/l_arm/charging_implant]
	var/datum/augment_item/limb/stump = GLOB.augment_items[/datum/augment_item/limb/l_arm/stump]
	var/implant_key = "[AUGMENT_SLOT_L_ARM] implant"

	TEST_ASSERT(middleware.is_aug_valid_for_prefs(implant, implant_key, null, preferences), "An arm implant was refused under its own key")
	TEST_ASSERT(!middleware.is_aug_valid_for_prefs(implant, AUGMENT_SLOT_L_ARM, null, preferences), "An arm implant was accepted under its limb's key")
	middleware.set_internal_implant_aug(list("internal_implant_slot" = "stacked", "augment_path" = "[implant.type]"), null)
	TEST_ASSERT(!("stacked" in preferences.augments), "A made-up slot name was saved, which lets augments stack")

	middleware.set_internal_implant_aug(list("internal_implant_slot" = implant_key, "augment_path" = "[implant.type]"), null)
	TEST_ASSERT_EQUAL(preferences.augments[implant_key], implant.type, "Could not give an arm implant")
	middleware.set_bodypart_aug(list("slot" = AUGMENT_SLOT_L_ARM, "augment_path" = "[stump.type]"), null)
	TEST_ASSERT_EQUAL(preferences.augments[AUGMENT_SLOT_L_ARM], stump.type, "Could not pick [stump.name]")
	TEST_ASSERT(!(implant_key in preferences.augments), "The arm implant stayed after picking [stump.name], which takes no implants")
	TEST_ASSERT(!middleware.is_aug_valid_for_prefs(implant, implant_key, null, preferences), "An arm implant was accepted in [stump.name], which takes no implants")

	// Removing an augment that brings the balance to exactly 0
	SSquirks.points_enabled = TRUE
	SSquirks.default_quirk_points = 0
	middleware.set_bodypart_aug(list("slot" = AUGMENT_SLOT_L_ARM, "augment_path" = null), null)
	TEST_ASSERT(!(AUGMENT_SLOT_L_ARM in preferences.augments), "Could not remove [stump.name] when that leaves exactly 0 points")

	// Lithovore must not change the shared augment when an oversized character takes it
	var/datum/augment_item/organ/stomach/lithovore/lithovore = GLOB.augment_items[/datum/augment_item/organ/stomach/lithovore]
	preferences.all_quirks = list("Oversized")
	TEST_ASSERT_EQUAL(lithovore.get_organ_path(preferences), /obj/item/organ/stomach/lithovore/oversized, "Oversized characters don't get the oversized lithovore stomach")
	TEST_ASSERT_EQUAL(lithovore.path, /obj/item/organ/stomach/lithovore, "The lithovore augment's path was changed for everyone")

/datum/unit_test/augment_pref_validation/Destroy()
	SSquirks.points_enabled = old_points_enabled
	SSquirks.default_quirk_points = old_default_quirk_points
	return ..()
