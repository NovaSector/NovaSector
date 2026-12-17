/**
 * Makes sure every preset builds the same character as the species it replaces.
 *
 * If this fails after an upstream change, the species gained something no heritage quirk claims.
 * Add it to the matching quirk in `modular_nova/modules/custom_species/code/heritage_quirks/`.
 */
/datum/unit_test/species_preset_parity
	var/old_config
	/// Traits every custom species has, or that come from the color mode instead of heritage.
	var/static/list/ignored_traits = list(
		TRAIT_ADVANCEDTOOLUSER,
		TRAIT_CAN_STRIP,
		TRAIT_LITERATE,
		TRAIT_MUTANT_COLORS,
		TRAIT_USES_SKINTONES,
	)
	var/static/list/compared_vars = list(
		"body_size_restricted",
		"bodytemp_cold_damage_limit",
		"bodytemp_heat_damage_limit",
		"bodytemp_normal",
		"coldmod",
		"exotic_bloodtype",
		"gib_anim",
		"heatmod",
		"id",
		"inert_mutation",
		"inherent_biotypes",
		"meat",
		"no_gender_shaping",
		"outfit_important_for_life",
		"payday_modifier",
		"siemens_coeff",
		"skinned_type",
		"species_language_holder",
		"stunmod",
	)
	var/static/list/compared_list_vars = list(
		"inherent_factions",
		"offset_features",
		"survival_box_overrides",
	)

/datum/unit_test/species_preset_parity/Run()
	old_config = CONFIG_GET(flag/custom_species_enabled)
	TEST_ASSERT(length(GLOB.species_presets), "No species presets were found!")
	var/mob/living/carbon/human/consistent/dummy = allocate(/mob/living/carbon/human/consistent)
	var/datum/species/custom/custom_prototype = GLOB.species_prototypes[/datum/species/custom]
	var/list/custom_parts = GLOB.default_mutant_bodyparts[custom_prototype.name]

	for(var/preset_id in GLOB.species_presets)
		var/datum/species_preset/preset = GLOB.species_presets[preset_id]
		var/datum/species/legacy = GLOB.species_prototypes[preset.legacy_species_type]

		// Every limb needs a style, and the body plan has to come out the same.
		var/list/styles = preset.get_limb_styles()
		for(var/zone in legacy.bodypart_overrides)
			if(isnull(styles[zone]))
				TEST_FAIL("[preset_id]: [legacy.bodypart_overrides[zone]] has no limb style.")
			dummy.dna.features[FEATURE_CUSTOM_LIMB(zone)] = styles[zone]
		dummy.dna.features[FEATURE_LEGS] = NORMAL_LEGS
		dummy.dna.features[FEATURE_HERITAGE] = preset.id
		dummy.dna.features[FEATURE_HERITAGE_QUIRKS] = jointext(preset.heritage_quirks || list(), ";")

		var/datum/species/custom/resolved = new
		resolved.resolve_from_dna(dummy.dna)
		compare_species(preset_id, legacy, resolved)

		// Actually become it and leave again, to run every heritage's gain and loss code.
		dummy.set_species(/datum/species/custom)
		TEST_ASSERT(is_species(dummy, preset.legacy_species_type), "[preset_id]: the built character didn't count as [preset.legacy_species_type].")
		TEST_ASSERT_EQUAL(dummy.dna.species.id, legacy.id, "[preset_id]: the built character has the wrong species id.")
		for(var/zone in legacy.bodypart_overrides)
			var/obj/item/bodypart/limb = dummy.get_bodypart(zone)
			TEST_ASSERT_EQUAL(limb?.type, legacy.bodypart_overrides[zone], "[preset_id]: the built character has the wrong limb in [zone].")
		dummy.set_species(/datum/species/human)

		// The character creator has to be able to offer all of the preset's mutant parts.
		for(var/part_key in GLOB.default_mutant_bodyparts[legacy.name])
			if(part_key != FEATURE_GHOUL_COLOR && !(part_key in custom_parts))
				TEST_FAIL("[preset_id]: the custom species doesn't offer the mutant part [part_key].")

		// A preset's own quirks must never conflict with each other.
		var/list/quirk_names = list()
		for(var/datum/quirk/quirk_type as anything in preset.heritage_quirks)
			quirk_names += initial(quirk_type.name)
		var/list/filtered = SSquirks.filter_invalid_quirks(quirk_names.Copy(), list())
		TEST_ASSERT_EQUAL(length(filtered), length(quirk_names), "[preset_id]: its heritage quirks conflict with each other.")

		qdel(resolved)

	check_frame_lock(dummy)
	check_job_restrictions()
	check_preference_flow()

/datum/unit_test/species_preset_parity/Destroy()
	CONFIG_SET(flag/custom_species_enabled, old_config)
	return ..()

/datum/unit_test/species_preset_parity/proc/compare_species(preset_id, datum/species/legacy, datum/species/custom/resolved)
	for(var/zone in legacy.bodypart_overrides)
		if(resolved.bodypart_overrides[zone] != legacy.bodypart_overrides[zone])
			TEST_FAIL("[preset_id]: [zone] is [resolved.bodypart_overrides[zone]], expected [legacy.bodypart_overrides[zone]].")

	for(var/slot in get_all_slots())
		var/expected = legacy.get_mutant_organ_type_for_slot(slot)
		var/actual = resolved.get_mutant_organ_type_for_slot(slot)
		if(expected != actual)
			TEST_FAIL("[preset_id]: organ slot [slot] is [actual || "empty"], expected [expected || "empty"].")

	var/list/expected_organs = assoc_to_keys(legacy.mutant_organs)
	var/list/actual_organs = assoc_to_keys(resolved.mutant_organs)
	if(length(expected_organs - actual_organs) || length(actual_organs - expected_organs))
		TEST_FAIL("[preset_id]: extra organs are [json_encode(actual_organs)], expected [json_encode(expected_organs)].")

	var/list/expected_traits = legacy.inherent_traits - ignored_traits
	var/list/actual_traits = resolved.inherent_traits - ignored_traits
	for(var/trait in expected_traits - actual_traits)
		TEST_FAIL("[preset_id]: is missing the trait [trait].")
	for(var/trait in actual_traits - expected_traits)
		TEST_FAIL("[preset_id]: has the extra trait [trait].")

	for(var/var_name in compared_vars)
		if(legacy.vars[var_name] != resolved.vars[var_name])
			TEST_FAIL("[preset_id]: [var_name] is [resolved.vars[var_name]], expected [legacy.vars[var_name]].")

	for(var/var_name in compared_list_vars)
		if(json_encode(legacy.vars[var_name] || list()) != json_encode(resolved.vars[var_name] || list()))
			TEST_FAIL("[preset_id]: [var_name] is [json_encode(resolved.vars[var_name])], expected [json_encode(legacy.vars[var_name])].")

/// Teshari identity needs the whole Teshari body.
/datum/unit_test/species_preset_parity/proc/check_frame_lock(mob/living/carbon/human/dummy)
	var/datum/species_preset/teshari = GLOB.species_presets[SPECIES_TESHARI]
	var/list/styles = teshari.get_limb_styles()
	for(var/zone in styles)
		dummy.dna.features[FEATURE_CUSTOM_LIMB(zone)] = styles[zone]
	dummy.dna.features[FEATURE_HERITAGE] = SPECIES_TESHARI
	dummy.dna.features[FEATURE_HERITAGE_QUIRKS] = null
	dummy.set_species(/datum/species/custom)
	TEST_ASSERT(isteshari(dummy), "A full Teshari body didn't count as a Teshari.")
	TEST_ASSERT(HAS_TRAIT(dummy, TRAIT_PASSTABLE), "A full Teshari body didn't get its identity traits.")

	dummy.dna.features[FEATURE_CUSTOM_LIMB(BODY_ZONE_L_ARM)] = "Human"
	dummy.set_species(/datum/species/custom)
	TEST_ASSERT(!isteshari(dummy), "A partial Teshari body still counted as a Teshari.")
	TEST_ASSERT(!HAS_TRAIT(dummy, TRAIT_PASSTABLE), "A partial Teshari body kept its identity traits.")
	TEST_ASSERT_EQUAL(dummy.dna.species.id, SPECIES_CUSTOM, "A partial Teshari body kept the Teshari species id.")

/// Job restrictions have to follow heritage, including the ones that moved to quirks.
/datum/unit_test/species_preset_parity/proc/check_job_restrictions()
	var/datum/preferences/preferences = new(new /datum/client_interface)
	var/datum/job/security_officer/job = new
	preferences.value_cache[/datum/preference/choiced/species] = /datum/species/custom
	preferences.value_cache[/datum/preference/choiced/species_preset] = SPECIES_ABDUCTORWEAK
	TEST_ASSERT(job.has_banned_species(preferences), "A Rogue preset wasn't banned from Security.")

	preferences.value_cache[/datum/preference/choiced/species_preset] = SPECIES_HUMAN
	TEST_ASSERT(!job.has_banned_species(preferences), "A human preset was banned from Security.")

	preferences.all_quirks = list(/datum/quirk/heritage/biology/rogue::name)
	TEST_ASSERT(job.has_banned_quirk(preferences), "Rogue Biology on another preset wasn't banned from Security.")
	qdel(job)

/// Picking a preset fills in the preferences, and those preferences build the right body.
/datum/unit_test/species_preset_parity/proc/check_preference_flow()
	CONFIG_SET(flag/custom_species_enabled, TRUE)

	var/datum/preferences/preferences = new(new /datum/client_interface)
	var/mob/living/carbon/human/dummy/consistent/preview = allocate(/mob/living/carbon/human/dummy/consistent)
	var/datum/species_preset/vox = GLOB.species_presets[SPECIES_VOX]
	vox.apply_to_preferences(preferences)
	preferences.apply_prefs_to(preview, visuals_only = TRUE)

	TEST_ASSERT(isvox(preview), "A character built from the Vox preset wasn't a Vox.")
	TEST_ASSERT_EQUAL(preview.dna.species.type, /datum/species/custom, "The Vox preset didn't use the custom species.")
	TEST_ASSERT(preview.species_breathes_nitrogen(), "The Vox preset didn't give nitrogen lungs.")
	TEST_ASSERT(/datum/quirk/heritage/biology/vox_respiration::name in preferences.all_quirks, "The Vox preset didn't add its heritage quirks.")
	TEST_ASSERT(preferences.languages[/datum/language/vox], "The Vox preset didn't add its language.")

	// Another preset replaces the heritage rather than piling on top of it.
	var/datum/species_preset/human = GLOB.species_presets[SPECIES_HUMAN]
	human.apply_to_preferences(preferences)
	preview.wipe_state()
	preferences.apply_prefs_to(preview, visuals_only = TRUE)
	TEST_ASSERT(!isvox(preview), "Switching presets left the Vox identity behind.")
	TEST_ASSERT(!preview.species_breathes_nitrogen(), "Switching presets left the Vox lungs behind.")
	TEST_ASSERT(!(/datum/quirk/heritage/biology/vox_respiration::name in preferences.all_quirks), "Switching presets left the Vox quirks behind.")
