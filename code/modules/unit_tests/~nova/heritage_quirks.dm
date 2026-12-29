/// Makes sure heritage quirks only apply to the custom species, follow the body, and don't interfere with each other.
/datum/unit_test/heritage_quirk_biology

/datum/unit_test/heritage_quirk_biology/Run()
	var/mob/living/carbon/human/consistent/dummy = allocate(/mob/living/carbon/human/consistent)
	var/datum/blood_type/original_blood = dummy.get_bloodtype()

	// A species without heritage ignores the quirk.
	dummy.add_quirk(/datum/quirk/heritage/biology/rogue)
	TEST_ASSERT(!HAS_TRAIT(dummy, TRAIT_NOBREATH), "Heritage traits were applied to a species that doesn't use heritage.")
	TEST_ASSERT(!isnull(dummy.get_organ_slot(ORGAN_SLOT_LUNGS)), "Heritage organs were applied to a species that doesn't use heritage.")
	dummy.remove_quirk(/datum/quirk/heritage/biology/rogue)

	// On the custom species it applies, including removing organs the source species doesn't have.
	dummy.set_species(/datum/species/custom)
	dummy.add_quirk(/datum/quirk/heritage/biology/rogue)
	check_rogue_applied(dummy, "after adding the quirk")

	// Two heritages sharing a trait keep it until both are gone.
	dummy.remove_quirk(/datum/quirk/heritage/biology/rogue)
	dummy.add_quirk(/datum/quirk/heritage/biology/water_breathing)
	dummy.add_quirk(/datum/quirk/heritage/biology/shadekin)
	TEST_ASSERT(HAS_TRAIT(dummy, TRAIT_WATER_BREATHING), "Heritage didn't grant its trait.")
	dummy.remove_quirk(/datum/quirk/heritage/biology/shadekin)
	TEST_ASSERT(HAS_TRAIT(dummy, TRAIT_WATER_BREATHING), "Removing a heritage took away a trait another heritage also grants.")
	TEST_ASSERT(!HAS_TRAIT(dummy, TRAIT_NIGHT_VISION), "A removed heritage left its trait behind.")
	dummy.remove_quirk(/datum/quirk/heritage/biology/water_breathing)
	TEST_ASSERT(!HAS_TRAIT(dummy, TRAIT_WATER_BREATHING), "A shared heritage trait stayed after both quirks were removed.")

	// Leaving for a species without heritage takes everything away, and coming back restores it.
	dummy.add_quirk(/datum/quirk/heritage/biology/rogue)
	dummy.set_species(/datum/species/human)
	TEST_ASSERT(!HAS_TRAIT(dummy, TRAIT_NOBREATH), "Heritage traits stayed after changing to a species without heritage.")
	TEST_ASSERT(!isnull(dummy.get_organ_slot(ORGAN_SLOT_LUNGS)), "Lungs weren't restored after changing to a species without heritage.")
	dummy.set_species(/datum/species/custom)
	check_rogue_applied(dummy, "after changing back to the custom species")

	var/mob/living/carbon/human/consistent/copy = allocate(/mob/living/carbon/human/consistent)
	copy.set_species(/datum/species/custom)
	dummy.dna.copy_dna(copy.dna, COPY_DNA_SE|COPY_DNA_SPECIES)
	check_rogue_applied(copy, "after a DNA copy")

	dummy.remove_quirk(/datum/quirk/heritage/biology/rogue)
	TEST_ASSERT(!HAS_TRAIT(dummy, TRAIT_NOBREATH), "Heritage traits stayed after the quirk was removed.")
	TEST_ASSERT(!isnull(dummy.get_organ_slot(ORGAN_SLOT_LUNGS)), "Lungs weren't restored after the quirk was removed.")
	TEST_ASSERT_EQUAL(dummy.get_bloodtype(), original_blood, "Blood changed after the quirk was removed.")

	dummy.add_quirk(/datum/quirk/heritage/biology/lizard)
	var/datum/blood_type/lizard_blood = dummy.get_bloodtype()
	TEST_ASSERT_EQUAL(lizard_blood?.type, /datum/blood_type/lizard, "Heritage blood wasn't applied.")

/datum/unit_test/heritage_quirk_biology/proc/check_rogue_applied(mob/living/carbon/human/target, when)
	TEST_ASSERT(HAS_TRAIT(target, TRAIT_NOBREATH), "Heritage traits weren't applied [when].")
	TEST_ASSERT(isnull(target.get_organ_slot(ORGAN_SLOT_LUNGS)), "An organ the source species lacks wasn't removed [when].")
	TEST_ASSERT(isrogue(target), "Heritage didn't count as its species [when].")
