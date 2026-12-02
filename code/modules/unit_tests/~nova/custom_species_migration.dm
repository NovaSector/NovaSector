/// Moving characters from an old species onto the custom species keeps them the same, and happens only once.
/datum/unit_test/custom_species_migration
	var/old_config
	/// Species this test enabled, to disable again afterwards.
	var/list/added_races = list()

/datum/unit_test/custom_species_migration/Run()
	old_config = CONFIG_GET(flag/custom_species_enabled)
	CONFIG_SET(flag/custom_species_enabled, TRUE)

	// CI doesn't load the config that enables these species
	for(var/legacy_id in get_species_presets_by_legacy_id())
		if(legacy_id in CONFIG_GET(keyed_list/roundstart_races))
			continue
		CONFIG_SET(keyed_list/roundstart_races, legacy_id)
		added_races += legacy_id

	for(var/preset_id, preset_instance in GLOB.species_presets)
		var/datum/species_preset/preset = preset_instance
		TEST_ASSERT(preset.is_available(), "The [preset.name] preset isn't available with its species enabled.")
		check_preset(preset)
	check_skin_tone_off()
	check_augment_conversion()
	check_frame_lock_keeps_augment()
	check_ignored_choices()
	check_keeps_masquerade()
	check_built_body()
	check_not_migrated()

/datum/unit_test/custom_species_migration/Destroy()
	CONFIG_SET(flag/custom_species_enabled, old_config)
	var/list/roundstart_races = CONFIG_GET(keyed_list/roundstart_races)
	roundstart_races -= added_races
	return ..()

/// Fresh preferences for a character of this species, with save data to match.
/datum/unit_test/custom_species_migration/proc/make_character(datum/species/species_type, list/save_data)
	var/datum/preferences/preferences = new(new /datum/client_interface)
	preferences.value_cache[/datum/preference/choiced/species] = species_type
	preferences.value_cache[/datum/preference/toggle/skin_tone_toggle] = TRUE
	preferences.value_cache[/datum/preference/choiced/digitigrade_legs] = NORMAL_LEGS
	preferences.augments = list()
	preferences.all_quirks = list()
	save_data["species"] = initial(species_type.id)
	return preferences

/datum/unit_test/custom_species_migration/proc/check_preset(datum/species_preset/preset)
	var/list/save_data = list()
	var/datum/species/legacy = GLOB.species_prototypes[preset.legacy_species_type]
	var/datum/preferences/preferences = make_character(preset.legacy_species_type, save_data)

	TEST_ASSERT(preferences.migrate_to_custom_species(save_data), "A [legacy.id] character wasn't migrated.")
	TEST_ASSERT_EQUAL(preferences.read_preference(/datum/preference/choiced/species), /datum/species/custom, "A migrated [legacy.id] isn't the custom species.")
	TEST_ASSERT_EQUAL(save_data["species"], SPECIES_CUSTOM, "A migrated [legacy.id]'s species wasn't written to its save data.")
	TEST_ASSERT_EQUAL(preferences.read_preference(/datum/preference/choiced/species_preset), preset.id, "A migrated [legacy.id] didn't get its preset.")
	TEST_ASSERT(save_data["custom_species_migrated"], "A migrated [legacy.id] wasn't marked as migrated.")
	var/list/legacy_values = save_data["custom_species_legacy"]
	TEST_ASSERT_EQUAL(legacy_values?["species"], legacy.id, "A migrated [legacy.id] didn't keep its old species id.")

	var/list/styles = preset.get_limb_styles()
	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		var/zone = initial(limb_pref_type.body_zone)
		TEST_ASSERT_EQUAL(preferences.read_preference(limb_pref_type), styles[zone], "A migrated [legacy.id] has the wrong [zone].")

	var/expected_skin_tone = (TRAIT_USES_SKINTONES in legacy.inherent_traits)
	TEST_ASSERT_EQUAL(!!preferences.read_preference(/datum/preference/toggle/skin_tone_toggle), expected_skin_tone, "A migrated [legacy.id] has the wrong skin mode.")
	if(legacy.digitigrade_customization == DIGITIGRADE_FORCED)
		TEST_ASSERT_EQUAL(preferences.read_preference(/datum/preference/choiced/digitigrade_legs), DIGITIGRADE_LEGS, "A migrated [legacy.id] lost its digitigrade legs.")

	for(var/index in 1 to length(preset.heritage_quirks))
		var/datum/quirk/heritage_type = preset.heritage_quirks[index]
		TEST_ASSERT_EQUAL(preferences.all_quirks[index], initial(heritage_type.name), "A migrated [legacy.id] doesn't have [initial(heritage_type.name)] first in its quirks.")

	for(var/quirk_type in SSquirks.quirk_prototypes)
		var/datum/quirk/quirk = SSquirks.quirk_prototypes[quirk_type]
		if(quirk.is_species_appropriate(legacy.type) && !quirk.can_be_taken_by(preferences, /datum/species/custom))
			TEST_FAIL("A [legacy.id] could take [quirk.name], but a migrated one can't.")

	var/before = json_encode(save_data)
	TEST_ASSERT(!preferences.migrate_to_custom_species(save_data), "A [legacy.id] character was migrated twice.")
	TEST_ASSERT_EQUAL(json_encode(save_data), before, "Migrating a [legacy.id] character a second time changed it.")

/// A human with skin tone turned off was drawn with humanoid limbs in mutant colors.
/datum/unit_test/custom_species_migration/proc/check_skin_tone_off()
	var/list/save_data = list()
	var/datum/preferences/preferences = make_character(/datum/species/human, save_data)
	preferences.value_cache[/datum/preference/toggle/skin_tone_toggle] = FALSE
	preferences.migrate_to_custom_species(save_data)

	var/datum/species_preset/humanoid = GLOB.species_presets[SPECIES_HUMANOID]
	var/list/humanoid_styles = humanoid.get_limb_styles()
	TEST_ASSERT_EQUAL(preferences.read_preference(/datum/preference/choiced/custom_limb/l_arm), humanoid_styles[BODY_ZONE_L_ARM], "A human with skin tone off didn't get humanoid limbs.")
	TEST_ASSERT(!preferences.read_preference(/datum/preference/toggle/skin_tone_toggle), "A human with skin tone off had it turned on.")

/// Organic limbs picked on Augments+ become limb choices. Robotic ones stay augments.
/datum/unit_test/custom_species_migration/proc/check_augment_conversion()
	var/list/save_data = list()
	var/datum/preferences/preferences = make_character(/datum/species/human, save_data)
	preferences.augments[AUGMENT_SLOT_L_ARM] = /datum/augment_item/limb/l_arm/species/mutant
	preferences.augments[AUGMENT_SLOT_R_LEG] = /datum/augment_item/limb/r_leg/prosthetic
	preferences.migrate_to_custom_species(save_data)

	TEST_ASSERT_EQUAL(preferences.read_preference(/datum/preference/choiced/custom_limb/l_arm), "Anthromorph", "An anthromorph arm augment didn't become the left arm choice.")
	TEST_ASSERT(!(AUGMENT_SLOT_L_ARM in preferences.augments), "An anthromorph arm augment was left in Augments+ after it became the left arm choice.")
	TEST_ASSERT_EQUAL(preferences.augments[AUGMENT_SLOT_R_LEG], /datum/augment_item/limb/r_leg/prosthetic, "A prosthetic leg augment was removed.")
	var/list/legacy_values = save_data["custom_species_legacy"]
	var/list/legacy_augments = legacy_values?["augments"]
	TEST_ASSERT_EQUAL(legacy_augments?[AUGMENT_SLOT_L_ARM], /datum/augment_item/limb/l_arm/species/mutant, "The old augments weren't kept for undoing the migration.")

/// A Teshari with another species' arm was still a Teshari, so the arm stays an augment rather than breaking the frame.
/datum/unit_test/custom_species_migration/proc/check_frame_lock_keeps_augment()
	var/datum/species_preset/teshari = GLOB.species_presets[SPECIES_TESHARI]
	if(!teshari?.is_available())
		return
	var/list/save_data = list()
	var/datum/preferences/preferences = make_character(/datum/species/teshari, save_data)
	preferences.augments[AUGMENT_SLOT_L_ARM] = /datum/augment_item/limb/l_arm/species/mutant
	preferences.migrate_to_custom_species(save_data)

	TEST_ASSERT_EQUAL(preferences.read_preference(/datum/preference/choiced/custom_limb/l_arm), teshari.get_limb_styles()[BODY_ZONE_L_ARM], "A Teshari's other-species arm broke their frame.")
	TEST_ASSERT_EQUAL(preferences.augments[AUGMENT_SLOT_L_ARM], /datum/augment_item/limb/l_arm/species/mutant, "A Teshari's other-species arm augment was removed.")

/// Choices still saved from another species, which the old species ignored, stay ignored.
/datum/unit_test/custom_species_migration/proc/check_ignored_choices()
	var/datum/species/human = GLOB.species_prototypes[/datum/species/human]
	if(!(/datum/preference/choiced/mutant_choice/taur::savefile_key in human.get_features()))
		var/list/save_data = list()
		var/datum/preferences/preferences = make_character(/datum/species/human, save_data)
		preferences.value_cache[/datum/preference/toggle/allow_mismatched_parts] = FALSE
		preferences.value_cache[/datum/preference/toggle/mutant_toggle/taur] = TRUE
		preferences.migrate_to_custom_species(save_data)
		TEST_ASSERT(!preferences.read_preference(/datum/preference/toggle/mutant_toggle/taur), "A human's hidden taur body was switched on by the migration.")

	var/list/save_data = list()
	var/datum/preferences/preferences = make_character(/datum/species/mammal, save_data)
	preferences.value_cache[/datum/preference/toggle/genital_skin_color/penis] = TRUE
	preferences.migrate_to_custom_species(save_data)
	TEST_ASSERT(preferences.read_preference(/datum/preference/toggle/genital_skin_color/penis), "A mammal's genital skin color choice was cleared by the migration. It's kept on purpose, so their genitals match their body.")

	var/datum/species/dwarf = GLOB.species_prototypes[/datum/species/dwarf]
	var/datum/species_preset/dwarf_preset = get_species_presets_by_legacy_id()[dwarf.id]
	if(dwarf_preset?.is_available() && !(/datum/preference/choiced/digitigrade_legs::savefile_key in dwarf.get_features()))
		save_data = list()
		preferences = make_character(/datum/species/dwarf, save_data)
		preferences.value_cache[/datum/preference/choiced/digitigrade_legs] = DIGITIGRADE_LEGS
		preferences.migrate_to_custom_species(save_data)
		TEST_ASSERT_EQUAL(preferences.read_preference(/datum/preference/choiced/digitigrade_legs), NORMAL_LEGS, "A dwarf, who couldn't pick digitigrade legs, got them from the migration.")

	// A moth can't pick its legs, but a saved digitigrade choice still made Augments+ skip a leg that isn't digitigrade
	var/datum/species/moth = GLOB.species_prototypes[/datum/species/moth]
	var/datum/species_preset/moth_preset = get_species_presets_by_legacy_id()[moth.id]
	if(moth_preset?.is_available() && !(/datum/preference/choiced/digitigrade_legs::savefile_key in moth.get_features()))
		save_data = list()
		preferences = make_character(/datum/species/moth, save_data)
		preferences.value_cache[/datum/preference/choiced/digitigrade_legs] = DIGITIGRADE_LEGS
		preferences.augments[AUGMENT_SLOT_L_LEG] = /datum/augment_item/limb/l_leg/species/akula
		preferences.migrate_to_custom_species(save_data)
		TEST_ASSERT_EQUAL(preferences.read_preference(/datum/preference/choiced/custom_limb/l_leg), moth_preset.get_limb_styles()[BODY_ZONE_L_LEG], "A moth's skipped leg augment became their left leg.")
		TEST_ASSERT(!(AUGMENT_SLOT_L_LEG in preferences.augments), "A moth's skipped leg augment was left in, where it would start applying.")

/// Masquerade needs a blood drinker, which is heritage on a migrated hemophage.
/datum/unit_test/custom_species_migration/proc/check_keeps_masquerade()
	var/masquerade = /datum/quirk/masquerade_food::name
	var/list/save_data = list()
	var/datum/preferences/preferences = make_character(/datum/species/hemophage, save_data)
	// Nearsighted pays for it
	preferences.all_quirks = list(/datum/quirk/item_quirk/nearsighted::name, masquerade)
	preferences.migrate_to_custom_species(save_data)
	preferences.validate_quirks()
	TEST_ASSERT(masquerade in preferences.all_quirks, "A migrated hemophage lost Masquerade.")

	preferences.all_quirks -= /datum/quirk/heritage/biology/hemophage::name
	preferences.validate_quirks()
	TEST_ASSERT(!(masquerade in preferences.all_quirks), "A custom character who doesn't drink blood kept Masquerade.")

/// Parts of a migrated body that come from preferences other than the species.
/datum/unit_test/custom_species_migration/proc/check_built_body()
	var/list/save_data = list()
	var/datum/preferences/preferences = make_character(/datum/species/lizard, save_data)
	preferences.value_cache[/datum/preference/choiced/blood_type] = /datum/blood_type/human/a_plus::name
	preferences.migrate_to_custom_species(save_data)
	var/mob/living/carbon/human/consistent/body = allocate(/mob/living/carbon/human/consistent)
	preferences.apply_prefs_to(body)
	var/datum/species/lizard = GLOB.species_prototypes[/datum/species/lizard]
	TEST_ASSERT_EQUAL(body.get_bloodtype(), get_blood_type(lizard.exotic_bloodtype), "A migrated lizard got their saved human blood type instead of lizard blood.")

	var/datum/species_preset/pod_preset = get_species_presets_by_legacy_id()[SPECIES_PODPERSON_WEAK]
	if(!pod_preset?.is_available())
		return
	save_data = list()
	preferences = make_character(/datum/species/pod/podweak, save_data)
	preferences.migrate_to_custom_species(save_data)
	body = allocate(/mob/living/carbon/human/consistent)
	preferences.apply_prefs_to(body)
	TEST_ASSERT(locate(/obj/item/organ/pod_hair) in body.organs, "A migrated pod person lost their pod hair.")

/// Species that keep their own bodies are left alone, and nothing moves while the custom species is off.
/datum/unit_test/custom_species_migration/proc/check_not_migrated()
	var/list/save_data = list()
	var/datum/preferences/preferences = make_character(/datum/species/plasmaman, save_data)
	TEST_ASSERT(!preferences.migrate_to_custom_species(save_data), "A plasmaman, which keeps its own body, was migrated.")
	TEST_ASSERT(!save_data["custom_species_migrated"], "A plasmaman was marked as migrated.")

	CONFIG_SET(flag/custom_species_enabled, FALSE)
	save_data = list()
	preferences = make_character(/datum/species/human, save_data)
	TEST_ASSERT(!preferences.migrate_to_custom_species(save_data), "A human was migrated while the custom species is off.")

	// Turning the flag off must not turn characters already migrated into humans.
	var/datum/preference/choiced/species/species_pref = GLOB.preference_entries[/datum/preference/choiced/species]
	TEST_ASSERT_EQUAL(species_pref.deserialize(SPECIES_CUSTOM, preferences), /datum/species/custom, "A custom species character doesn't load as custom while the custom species is off.")
	TEST_ASSERT(SPECIES_CUSTOM in get_character_setup_species(), "The custom species isn't in character setup's species data while the custom species is off.")
	CONFIG_SET(flag/custom_species_enabled, TRUE)
