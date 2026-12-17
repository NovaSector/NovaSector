#define DIG_UNDEFINED 1
#define DIG_DELETE 2
#define DIG_ROCK 3

#define BRUSH_DELETE 1
#define BRUSH_UNCOVER 2
#define BRUSH_NONE 3
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Large finds - (Potentially) active alien machinery from the dawn of time
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// TO DO LIST:
// * More effects!!!
// * More artifact types!!!
//

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Boulders - sometimes turn up after excavating turf - excavate further to try and find large xenoarch finds

/obj/structure/boulder
	name = "rocky debris"
	desc = "Leftover rock from an excavation, it's been partially dug out already but there's still a lot to go."
	icon = 'modular_nova/modules/xenoarchartifacts/icons/mining.dmi'
	icon_state = "boulder1"
	density = TRUE
	opacity = 1
	anchored = TRUE
	/// If TRUE - shows dug depth in description
	var/measured = FALSE
	/// If TRUE - shows approximate_excavation_level in description
	var/holomark = FALSE
	/// If TRUE - shows target_excavation_level in description
	var/holomark_adv = FALSE
	/// Is our boulder stabilized and ready to be uncovered
	var/stabilised = FALSE
	/// Currently dug depth
	var/excavation_level = 0
	/// How much do we need to dig
	var/target_excavation_level = 0
	/// Used to show target_excavation_level +- 15 cm
	var/approximate_excavation_level = 0
	/// Loot drop from boulder
	var/artifact_find_type
	/// Fluff text
	var/artifact_id
	/// What type of stabilization field we need to use
	var/artifact_stabilizing_field
	/// Fluff text
	var/artifact_age

/obj/structure/boulder/examine(mob/user)
	. = ..()
	. += span_notice("[holomark ? "This boulder has been scanned. Target Depth: [approximate_excavation_level] +- 15 cm." : "This boulder has not been scanned."]")
	if(holomark_adv)
		. += span_notice("The item depth is [target_excavation_level] cm.")
	. += span_notice("[measured ? "This boulder has been measured. Dug Depth: [excavation_level]." : "This boulder has not been measured."]")
	var/datum/component/gps/our_gps = GetComponent(/datum/component/gps)
	if(our_gps)
		. += span_notice("A holotag's been attached, projecting \"<b>[artifact_id]</b>\".")
	else
		. += span_notice("It looks like you could probably scan and tag it with a <b>mining scanner</b> of some kind.")

/obj/structure/boulder/Initialize(mapload)
	. = ..()
	artifact_age = rand(1000,9000000000)
	icon_state = "boulder[rand(1, 4)]"
	target_excavation_level = rand(25, 200)
	approximate_excavation_level = target_excavation_level - (rand(-15,15))
	artifact_find_type = pick_weight(list(
		/obj/machinery/power/supermatter_crystal/shard = 5,
		/obj/effect/spawner/random/artifact_exosuit = 50,
		/obj/structure/constructshell = 75,
		/obj/machinery/artifact/bluespace_crystal = 100,
		/obj/machinery/power/crystal = 100,
		/obj/machinery/auto_cloner = 100,
		/obj/machinery/replicator = 100,
		/obj/machinery/artifact = 1000,
	))
	artifact_stabilizing_field = pick(list(
		"Diffracted carbon dioxide laser",
		"Nitrogen tracer field",
		"Potassium refrigerant cloud",
		"Mercury dispersion wave",
		"Iron wafer conduction field",
		"Calcium binary deoxidizer",
		"Chlorine diffusion emissions",
		"Phoron saturated field",
	))
	artifact_id = "[pick("Kappa","Sigma","Antaeres","Beta","Omicron","Iota","Epsilon","Omega","Gamma","Delta","Tau","Alpha","Fluffy","Zeta")]-[rand(0,9999)]"

/**
 * Spawns artifact and check for it's stabilization status.
 * If it is not - destroys/harms it with 50/50 chance
 */
/obj/structure/boulder/proc/spawn_artifact()
	var/obj/machinery/artifact/new_artifact = new artifact_find_type(get_turf(src))
	if (!stabilised)
		if (prob(50))
			new_artifact.update_integrity(10) // It is on the edge of destruction
		else
			qdel(new_artifact)

/obj/structure/boulder/Destroy() // spawns and destroys artifact immediately
	if (!stabilised)
		var/obj/machinery/artifact/new_artifact = new artifact_find_type(get_turf(src))
		qdel(new_artifact)
	return ..()

/obj/structure/boulder/Bumped(who_moved)
	. = ..()
	if(ishuman(who_moved))
		var/mob/living/carbon/human/human_mob = who_moved
		var/obj/item/offered_item = human_mob.get_active_held_item()
		if(istype(offered_item, /obj/item/xenoarch/hammer))
			item_interaction(human_mob, offered_item)

	else if(iscyborg(who_moved))
		var/mob/living/silicon/robot/robot_mob = who_moved
		var/obj/item/active_module = robot_mob.get_active_held_item()
		if(istype(active_module, /obj/item/xenoarch/hammer))
			item_interaction(robot_mob, active_module)

/**
 * Adds holomark to the boulder
 *
 * Arguments:
 * * advanced - will our tool give advanced holomark
 */
/obj/structure/boulder/proc/get_scanned(advanced)
	if (advanced)
		holomark_adv = TRUE
	holomark = TRUE
	return TRUE

/**
 * Stabilizes boulder
 */
/obj/structure/boulder/proc/get_stabilised()
	if (stabilised)
		return FALSE
	else
		stabilised = TRUE
		return TRUE

/**
 * Adds measurement holomark to the boulder
 */
/obj/structure/boulder/proc/get_measured()
	if (measured)
		return FALSE
	else
		measured = TRUE
		return TRUE

/**
 * Tries to dig boulder by certain amount
 *
 * Arguments:
 * * dig_amount - how much to dig
 */
/obj/structure/boulder/proc/try_dig(dig_amount)
	if(!dig_amount)
		return DIG_UNDEFINED
	excavation_level += dig_amount
	if(excavation_level > target_excavation_level)
		qdel(src)
		return DIG_DELETE
	return DIG_ROCK

/**
 * Trying to delete boulder and spawn artifact.
 * Fails if dug too deep and adds 1 cm
 */
/obj/structure/boulder/proc/try_uncover()
	if(excavation_level > target_excavation_level)
		qdel(src)
		return BRUSH_DELETE
	if(excavation_level == target_excavation_level)
		spawn_artifact()
		qdel(src)
		return BRUSH_UNCOVER
	try_dig(1)
	return BRUSH_NONE

/// Tag the debris, giving it a GPS identifier.
/obj/structure/boulder/proc/gps_tag(mob/user)
	var/datum/component/gps/our_gps = GetComponent(/datum/component/gps)
	if(our_gps)
		to_chat(user, span_warning("[src] already has a holotag attached!"))
		return
	to_chat(user, span_notice("You affix a holotag to [src]."))
	playsound(src, 'sound/machines/beep/twobeep.ogg', 100)
	AddComponent(/datum/component/gps, "\[[artifact_id]\] Xenoarch Debris")

/obj/structure/boulder/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/mining_scanner) || istype(tool, /obj/item/t_scanner/adv_mining_scanner))
		gps_tag(user)
		return ITEM_INTERACT_SUCCESS
	if(istype(tool, /obj/item/pickaxe))
		user.visible_message(
			span_notice("[user] begins smashing the [src]..."),
			span_notice("You begin smashing the [src]...."),
		)
		if(!do_after(user, 2.5 SECONDS, target = src))
			user.visible_message(
				span_warning("[user] slips and smashes the boulder with extra force!"),
				span_warning("You slip and smash the boulder with extra force!"),
				blind_message = span_hear("You hear a smash!"),
			)
			excavation_level += rand(10,50)
			return ITEM_INTERACT_BLOCKING
		switch(try_dig(25))
			if(DIG_DELETE)
				user.visible_message(
					span_warning("The [src] crumbles, leaving nothing behind."),
					blind_message = span_hear("You hear rocks crumbling."),
				)
				return ITEM_INTERACT_SUCCESS
			if(DIG_ROCK)
				user.visible_message(
					span_notice("[user] successfully digs the [src]. The item inside seems to be still intact."),
					span_notice("You successfully dig the [src]. The item inside seems to be still intact."),
					blind_message = span_hear("You hear rocks crumbling."),
				)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/xenoarch/hammer))
		var/obj/item/xenoarch/hammer/hammer = tool
		user.visible_message(
			span_notice("[user] begins carefully using their hammer..."),
			span_notice("You begin carefully using your hammer..."),
			blind_message = span_hear("You hear rhythmic knocking."),
		)
		if(!do_after(user, hammer.dig_speed, target = src))
			to_chat(user, span_warning("You interrupt your careful planning, damaging the boulder in the process!"))
			excavation_level += rand(1,5)
			return ITEM_INTERACT_BLOCKING
		switch(try_dig(hammer.dig_amount))
			if(DIG_UNDEFINED)
				CRASH("[hammer] tried to call try_dig() with an invalid dig_amount! Must have a positive value.")
			if(DIG_DELETE)
				user.visible_message(
					span_warning("The boulder crumbles, leaving nothing behind."),
					blind_message = span_hear("You hear rock crumbling."),
				)
				return ITEM_INTERACT_SUCCESS
			if(DIG_ROCK)
				to_chat(user, span_notice("You successfully dig around the item."))
		return ITEM_INTERACT_SUCCESS

	if (istype(tool, /obj/item/xenoarch/handheld_scanner))
		var/obj/item/xenoarch/handheld_scanner/scanner = tool
		if (holomark_adv || (holomark && !istype(scanner, /obj/item/xenoarch/handheld_scanner/advanced)))
			to_chat(user, span_notice("The boulder was already scanned. You can even see the holomark attached to it."))
			return ITEM_INTERACT_BLOCKING
		user.visible_message(
			span_notice("[user] begins to scan [src] using [scanner]."),
			span_notice("You begin to scan [src] using [scanner]."),
			blind_message = span_hear("You hear some kind of machine silently winding up."),
		)
		if(!do_after(user, scanner.scanning_speed, target = src))
			to_chat(user, span_warning("You interrupt your scanning, damaging the boulder in the process!"))
			excavation_level += rand(1,5)
			return ITEM_INTERACT_BLOCKING
		if(get_scanned(scanner.scan_advanced))
			to_chat(user, (span_notice("You successfully scanned the boulder, attaching the holomark to it with some info!")))
			if(scanner.scan_advanced)
				to_chat(user, span_notice("Thanks to the advanced scanner the holomark now also displays the exact depth needed!"))
		return ITEM_INTERACT_SUCCESS

	if(tool.type == /obj/item/xenoarch)
		if (measured)
			to_chat(user, span_notice("The boulder was already measured."))
			return ITEM_INTERACT_BLOCKING
		user.visible_message(
			span_notice("[user] begins measuring the [src]."),
			span_notice("You begin carefully using your measuring tape."),
			blind_message = span_hear("You hear the sound of a tape measure unwinding."),
		)
		if(!do_after(user, 4 SECONDS, target = src))
			to_chat(user, span_warning("You interrupt your careful planning, damaging the boulder in the process!"))
			excavation_level += rand(1,5)
			return ITEM_INTERACT_BLOCKING
		if(get_measured())
			to_chat(user, span_notice("You successfully attach a holo measuring tape to the boulder. The boulder will now report its dug depth always!"))
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/xenoarch/brush))
		var/obj/item/xenoarch/brush/brush = tool
		user.visible_message(
			span_notice("[user] carefully brushes [src]."),
			span_notice("You begin carefully using your brush."),
			blind_message = span_hear("You hear rustling."),
		)
		if(!do_after(user, brush.dig_speed, target = src))
			to_chat(user, span_warning("You interrupt your careful planning, damaging the boulder in the process!"))
			excavation_level += rand(1,5)
			return ITEM_INTERACT_BLOCKING
		switch(try_uncover())
			if(BRUSH_DELETE)
				user.visible_message(
					span_warning("The boulder crumbles, leaving nothing behind."),
					blind_message = span_hear("You hear rock crumbling."),
				)
				return ITEM_INTERACT_SUCCESS
			if(BRUSH_UNCOVER)
				to_chat(user, span_notice("You successfully brush around the item, fully revealing the item!"))
				return ITEM_INTERACT_SUCCESS
			if(BRUSH_NONE)
				to_chat(user, span_notice("You brush around the item, but it wasn't revealed... hammer some more."))
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/xenoarch/handheld_radar))
		to_chat(user, span_warning("The boulder must be stabilized using a different tool."))
		return ITEM_INTERACT_BLOCKING

	if(istype(tool, /obj/item/xenoarch/core_sampler))
		var/obj/item/xenoarch/core_sampler/sampler = tool
		if(sampler.used)
			balloon_alert(user, "sampler already used!")
			return ITEM_INTERACT_BLOCKING
		sampler.sample = src
		sampler.used = TRUE
		sampler.icon_state = "sampler"
		user.visible_message(
			span_notice("[user] takes sample of [src]."),
			span_notice("You successfully took a sample of [src]. Now take it to the radiocarbon spectrometer."),
			blind_message = span_hear("You hear a snap."),
		)
		return ITEM_INTERACT_SUCCESS

	return ..()

#undef BRUSH_DELETE
#undef BRUSH_UNCOVER
#undef BRUSH_NONE

#undef DIG_UNDEFINED
#undef DIG_DELETE
#undef DIG_ROCK
