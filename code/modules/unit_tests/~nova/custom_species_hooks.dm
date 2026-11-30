/// Makes sure custom species bodies survive every path that rebuilds them, and that no leg can be lost or lose its stats.
/datum/unit_test/custom_species_hooks
	var/old_config

/datum/unit_test/custom_species_hooks/Run()
	old_config = CONFIG_GET(flag/custom_species_enabled)

	var/list/mixed_plan = list(
		BODY_ZONE_HEAD = "Lizard",
		BODY_ZONE_CHEST = "Human",
		BODY_ZONE_L_ARM = "Skrell",
		BODY_ZONE_R_ARM = "Moth",
		BODY_ZONE_L_LEG = "Vox",
		BODY_ZONE_R_LEG = "Akula",
	)
	check_plan(mixed_plan)

	var/list/all_styles = get_selectable_limb_styles()
	for(var/style_name in all_styles[BODY_ZONE_L_LEG])
		if(!(style_name in all_styles[BODY_ZONE_R_LEG]))
			continue
		var/list/leg_plan = mixed_plan.Copy()
		leg_plan[BODY_ZONE_L_LEG] = style_name
		leg_plan[BODY_ZONE_R_LEG] = style_name
		check_plan(leg_plan)

	CONFIG_SET(flag/custom_species_enabled, TRUE)
	check_preferences_flow(mixed_plan)

/datum/unit_test/custom_species_hooks/Destroy()
	CONFIG_SET(flag/custom_species_enabled, old_config)
	return ..()

/datum/unit_test/custom_species_hooks/proc/check_plan(list/limb_plan)
	for(var/list/result as anything in run_custom_species_hook_checks(limb_plan))
		if(!result["passed"])
			TEST_FAIL("[result["name"]] failed for [json_encode(limb_plan)]: [result["detail"]]")

/// Follows what the Body Builder tab does: real preferences applied repeatedly to one reused preview dummy.
/datum/unit_test/custom_species_hooks/proc/check_preferences_flow(list/mixed_plan)
	var/datum/preferences/preferences = new(new /datum/client_interface)
	var/mob/living/carbon/human/dummy/consistent/preview = allocate(/mob/living/carbon/human/dummy/consistent)
	var/datum/custom_species_hook_checks/checker = new(mixed_plan)

	preferences.value_cache[/datum/preference/choiced/species] = /datum/species/custom
	set_plan(preferences, mixed_plan)
	preferences.apply_prefs_to(preview, visuals_only = TRUE)
	check_mismatch(checker.find_limb_mismatch(preview, mixed_plan), "first apply")

	set_plan(preferences, checker.other_plan)
	preview.wipe_state()
	preferences.apply_prefs_to(preview, visuals_only = TRUE)
	check_mismatch(checker.find_limb_mismatch(preview, checker.other_plan), "changing limbs")

	set_plan(preferences, mixed_plan)
	preferences.value_cache[/datum/preference/choiced/digitigrade_legs] = DIGITIGRADE_LEGS
	preview.wipe_state()
	preferences.apply_prefs_to(preview, visuals_only = TRUE)
	check_mismatch(checker.find_limb_mismatch(preview, mixed_plan, DIGITIGRADE_LEGS), "digitigrade on")

	preferences.value_cache[/datum/preference/choiced/digitigrade_legs] = NORMAL_LEGS
	preview.wipe_state()
	preferences.apply_prefs_to(preview, visuals_only = TRUE)
	check_mismatch(checker.find_limb_mismatch(preview, mixed_plan), "digitigrade off")

	// Mutant colors must not replace the chosen limbs.
	preferences.value_cache[/datum/preference/toggle/skin_tone_toggle] = FALSE
	preview.wipe_state()
	preferences.apply_prefs_to(preview, visuals_only = TRUE)
	check_mismatch(checker.find_limb_mismatch(preview, mixed_plan), "mutant colors")
	TEST_ASSERT(!HAS_TRAIT(preview, TRAIT_USES_SKINTONES), "Turning off skin tones left the skin tone trait on.")
	TEST_ASSERT(HAS_TRAIT(preview, TRAIT_MUTANT_COLORS), "Turning off skin tones didn't enable mutant colors.")
	TEST_ASSERT(preview.dna.features[FEATURE_CUSTOM_MUTANT_SKIN], "The color mode wasn't saved to DNA.")
	var/obj/item/bodypart/head/head = preview.get_bodypart(BODY_ZONE_HEAD)
	TEST_ASSERT_NOTEQUAL(head.limb_id, SPECIES_HUMANOID, "Mutant colors replaced the chosen head with a humanoid one.")

	var/datum/preference_middleware/body_builder/middleware = locate() in preferences.middleware
	TEST_ASSERT(!isnull(middleware), "The Body Builder middleware wasn't created.")
	var/list/constant_data = middleware.get_constant_data()
	TEST_ASSERT(length(constant_data["zones"]), "The Body Builder has no body zones.")
	var/list/ui_data = middleware.get_ui_data(null)
	TEST_ASSERT(ui_data["body_builder"]["enabled"], "The Body Builder wasn't enabled by its config flag.")
	TEST_ASSERT(ui_data["body_builder"]["is_custom"], "The Body Builder didn't detect the custom species.")
	var/list/prefs_plan = preferences.get_custom_limb_plan()
	TEST_ASSERT(length(prefs_plan), "The character's limb plan is empty.")
	var/list/dna_plan = preview.dna.get_custom_limb_plan()
	for(var/zone, style in prefs_plan)
		TEST_ASSERT_EQUAL(dna_plan[zone], style, "The built body's DNA plans a different [zone] than its preferences.")

	qdel(checker)

/datum/unit_test/custom_species_hooks/proc/set_plan(datum/preferences/preferences, list/plan)
	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		preferences.value_cache[limb_pref_type] = plan[initial(limb_pref_type.body_zone)]

/datum/unit_test/custom_species_hooks/proc/check_mismatch(mismatch, step)
	if(mismatch)
		TEST_FAIL("Preferences flow, [step]: [mismatch]")
