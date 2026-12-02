/// A picked typing bubble shows over the body's own, and "Automatic" leaves the body's.
/datum/unit_test/typing_bubble_preference

/datum/unit_test/typing_bubble_preference/Run()
	var/mob/living/carbon/human/consistent/dummy = allocate(/mob/living/carbon/human/consistent)
	var/datum/preference/choiced/typing_bubble/bubble_pref = GLOB.preference_entries[/datum/preference/choiced/typing_bubble]
	TEST_ASSERT_EQUAL(dummy.bubble_icon, "default", "A plain human doesn't have the default typing bubble.")

	bubble_pref.apply_to_human(dummy, "Robot")
	TEST_ASSERT_EQUAL(dummy.bubble_icon, "robot", "Picking the robot typing bubble didn't show it.")

	// An organ with its own bubble loses to the picked one, and comes back with "Automatic"
	var/obj/item/organ/tongue/aquatic/fish_tongue = allocate(/obj/item/organ/tongue/aquatic)
	fish_tongue.Insert(dummy, special = TRUE)
	TEST_ASSERT_EQUAL(dummy.bubble_icon, "robot", "An aquatic tongue's bubble replaced the picked one.")
	bubble_pref.apply_to_human(dummy, "Default")
	TEST_ASSERT_EQUAL(dummy.bubble_icon, "default", "Picking the default bubble didn't hide the aquatic tongue's.")
	bubble_pref.apply_to_human(dummy, "Automatic")
	TEST_ASSERT_EQUAL(dummy.bubble_icon, "fish", "With \"Automatic\", the aquatic tongue's bubble didn't come back.")

	fish_tongue.Remove(dummy, special = TRUE)
	TEST_ASSERT_EQUAL(dummy.bubble_icon, "default", "Removing the aquatic tongue left its bubble.")

	// Typing, question, exclamation and thinking, for every bubble that can be picked
	for(var/bubble_name, bubble_icon in GLOB.selectable_typing_bubbles)
		var/icon_file = get_bubble_icon_file(bubble_icon)
		for(var/state_number in 0 to 3)
			TEST_ASSERT(icon_exists(icon_file, "[bubble_icon][state_number]"), "The [bubble_name] typing bubble has no \"[bubble_icon][state_number]\" state in [icon_file].")
