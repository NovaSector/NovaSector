/**
 * Runs the custom species engine through every path that can rebuild a body, on throwaway mobs.
 * Used by the "Custom Species: Check Body" admin verb and the `custom_species_hooks` unit test.
 */
/proc/run_custom_species_hook_checks(list/limb_plan)
	var/datum/custom_species_hook_checks/checks = new(limb_plan)
	var/list/results = checks.run_all()
	qdel(checks)
	return results

/datum/custom_species_hook_checks
	/// The plan being tested, BODY_ZONE_X => style name.
	var/list/limb_plan
	/// A plan differing from `limb_plan` wherever possible, to test going from one custom body to another.
	var/list/other_plan
	var/list/test_mobs = list()
	var/list/results = list()

/datum/custom_species_hook_checks/New(list/limb_plan)
	src.limb_plan = limb_plan
	other_plan = list()
	var/list/all_styles = get_selectable_limb_styles()
	for(var/zone, style in limb_plan)
		var/list/alternatives = assoc_to_keys(all_styles[zone]) - style
		other_plan[zone] = length(alternatives) ? alternatives[1] : style

/datum/custom_species_hook_checks/Destroy()
	QDEL_LIST(test_mobs)
	return ..()

/datum/custom_species_hook_checks/proc/run_all()
	run_check("Body plan applies", PROC_REF(check_plan_applies))
	run_check("Custom to custom DNA copy", PROC_REF(check_dna_copy))
	run_check("Limb regrowth", PROC_REF(check_regrowth))
	run_check("Species round trip", PROC_REF(check_round_trip))
	run_check("Digitigrade legs", PROC_REF(check_digitigrade))
	return results

/datum/custom_species_hook_checks/proc/run_check(check_name, check_proc)
	var/failure
	try
		failure = call(src, check_proc)()
	catch(var/exception/error)
		failure = "Runtime: [error.name]"
	QDEL_LIST(test_mobs)
	results += list(list(
		"name" = check_name,
		"passed" = isnull(failure),
		"detail" = failure,
	))

/datum/custom_species_hook_checks/proc/make_test_mob(list/plan, legs = NORMAL_LEGS)
	var/mob/living/carbon/human/dummy/consistent/test_mob = new
	test_mobs += test_mob
	for(var/zone, style in plan)
		test_mob.dna.features[FEATURE_CUSTOM_LIMB(zone)] = style
	test_mob.dna.features[FEATURE_LEGS] = legs
	test_mob.set_species(/datum/species/custom, icon_update = FALSE)
	return test_mob

/// Returns a description of the first limb that doesn't match the plan, or null if they all do.
/datum/custom_species_hook_checks/proc/find_limb_mismatch(mob/living/carbon/human/test_mob, list/plan, legs = NORMAL_LEGS)
	for(var/zone, style in plan)
		var/expected = get_custom_limb_type(zone, style, legs == DIGITIGRADE_LEGS)
		var/obj/item/bodypart/limb = test_mob.get_bodypart(zone)
		if(isnull(limb))
			return "[zone] is missing, expected [expected]."
		if(limb.type != expected)
			return "[zone] is [limb.type], expected [expected]."
	return null

/datum/custom_species_hook_checks/proc/check_plan_applies()
	return find_limb_mismatch(make_test_mob(limb_plan), limb_plan)

/datum/custom_species_hook_checks/proc/check_dna_copy()
	var/mob/living/carbon/human/source = make_test_mob(limb_plan)
	var/mob/living/carbon/human/target = make_test_mob(other_plan)
	var/obj/item/bodypart/old_chest = target.get_bodypart(BODY_ZONE_CHEST)
	old_chest.set_initial_damage(7, 3)

	source.dna.copy_dna(target.dna, COPY_DNA_SE|COPY_DNA_SPECIES)

	var/mismatch = find_limb_mismatch(target, limb_plan)
	if(mismatch)
		return mismatch
	var/obj/item/bodypart/new_chest = target.get_bodypart(BODY_ZONE_CHEST)
	if(new_chest.brute_dam != 7 || new_chest.burn_dam != 3)
		return "Chest damage wasn't kept: [new_chest.brute_dam] brute, [new_chest.burn_dam] burn."
	return null

/datum/custom_species_hook_checks/proc/check_regrowth()
	var/mob/living/carbon/human/test_mob = make_test_mob(limb_plan)
	for(var/zone in GLOB.limb_zones)
		var/obj/item/bodypart/limb = test_mob.get_bodypart(zone)
		limb.drop_limb(special = TRUE)
		qdel(limb)
		test_mob.regenerate_limb(zone)
	return find_limb_mismatch(test_mob, limb_plan)

/datum/custom_species_hook_checks/proc/check_round_trip()
	var/mob/living/carbon/human/test_mob = make_test_mob(limb_plan)
	test_mob.set_species(/datum/species/golem, icon_update = FALSE)
	test_mob.set_species(/datum/species/custom, icon_update = FALSE)
	return find_limb_mismatch(test_mob, limb_plan)

/datum/custom_species_hook_checks/proc/check_digitigrade()
	var/mob/living/carbon/human/test_mob = make_test_mob(limb_plan, DIGITIGRADE_LEGS)
	var/mismatch = find_limb_mismatch(test_mob, limb_plan, DIGITIGRADE_LEGS)
	if(mismatch)
		return mismatch
	for(var/zone in GLOB.leg_zones)
		var/obj/item/bodypart/planned = get_custom_limb_type(zone, limb_plan[zone])
		var/obj/item/bodypart/leg = test_mob.get_bodypart(zone)
		if(leg.brute_modifier != initial(planned.brute_modifier) || leg.burn_modifier != initial(planned.burn_modifier))
			return "[zone] lost its stats going digitigrade."
	return null

/// This character's planned limbs, BODY_ZONE_X => limb style name, as the Body Builder has them.
/datum/preferences/proc/get_custom_limb_plan()
	RETURN_TYPE(/list)
	var/list/limb_plan = list()
	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		limb_plan[initial(limb_pref_type.body_zone)] = read_preference(limb_pref_type)
	return limb_plan

/// The limbs this DNA plans for a custom species body, BODY_ZONE_X => limb style name.
/datum/dna/proc/get_custom_limb_plan()
	RETURN_TYPE(/list)
	var/list/limb_plan = list()
	for(var/datum/preference/choiced/custom_limb/limb_pref_type as anything in subtypesof(/datum/preference/choiced/custom_limb))
		var/datum/preference/choiced/custom_limb/limb_pref = GLOB.preference_entries[limb_pref_type]
		limb_plan[limb_pref.body_zone] = features[FEATURE_CUSTOM_LIMB(limb_pref.body_zone)] || limb_pref.create_default_value()
	return limb_plan

#define HOOK_CHECK_SOURCE_PREFS "My current character"
#define HOOK_CHECK_SOURCE_MOB "A custom species mob"

ADMIN_VERB(custom_species_hook_checks, R_DEBUG, "Custom Species: Check Body", "Runs a custom species body through DNA copies, limb regrowth, species changes and digitigrade legs, on throwaway mobs. Saves nothing.", ADMIN_CATEGORY_DEBUG)
	var/source = tgui_alert(user, "Which body should be checked?", "Custom Species: Check Body", list(HOOK_CHECK_SOURCE_PREFS, HOOK_CHECK_SOURCE_MOB))
	var/list/limb_plan
	var/checked_name
	switch(source)
		if(HOOK_CHECK_SOURCE_PREFS)
			limb_plan = user.prefs.get_custom_limb_plan()
			checked_name = user.prefs.read_preference(/datum/preference/name/real_name)
		if(HOOK_CHECK_SOURCE_MOB)
			var/list/targets = list()
			for(var/mob/living/carbon/human/human as anything in GLOB.human_list)
				if(istype(human.dna?.species, /datum/species/custom))
					targets["[human.real_name][human.ckey ? " ([human.ckey])" : ""] [REF(human)]"] = human
			if(!length(targets))
				to_chat(user, span_warning("There are no custom species mobs to check."))
				return
			var/choice = tgui_input_list(user, "Which mob?", "Custom Species: Check Body", sort_list(targets))
			var/mob/living/carbon/human/target = targets[choice]
			if(QDELETED(target) || !istype(target.dna?.species, /datum/species/custom))
				return
			limb_plan = target.dna.get_custom_limb_plan()
			checked_name = target.real_name
		else
			return

	var/list/lines = list("<b>Custom species body checks: [checked_name]</b>")
	for(var/zone, style in limb_plan)
		lines += "[zone]: [style]"
	for(var/list/result as anything in run_custom_species_hook_checks(limb_plan))
		lines += "[result["passed"] ? span_green("PASS") : span_red("FAIL")] [result["name"]][result["detail"] ? ": [result["detail"]]" : ""]"
	to_chat(user, boxed_message(jointext(lines, "<br>")))
	BLACKBOX_LOG_ADMIN_VERB("Custom Species: Check Body")

#undef HOOK_CHECK_SOURCE_PREFS
#undef HOOK_CHECK_SOURCE_MOB
