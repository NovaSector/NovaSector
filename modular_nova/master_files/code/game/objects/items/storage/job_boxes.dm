/// Swaps the default tank for the given one. Leaves tanks from species overrides alone.
/obj/item/storage/box/survival/proc/replace_default_tank(obj/item/tank/new_tank)
	if(locate(new_tank) in src)
		return
	if(internal_type)
		var/obj/item/default_tank = locate(internal_type) in src
		QDEL_NULL(default_tank)
	new new_tank(src)

// Ghost roles get their quirks before their box. Crew get their box first, so the quirk handles that itself.
/obj/item/storage/box/survival/apply_overrides()
	. = ..()
	if(!ishuman(loc) || QDELING(src))
		return
	var/mob/living/carbon/human/owner = loc
	var/datum/quirk/item_quirk/breather/breather_quirk = locate() in owner.quirks
	if(breather_quirk?.survival_box_tank)
		replace_default_tank(breather_quirk.survival_box_tank)

// Interdyne survival box
/obj/item/storage/box/survival/interdyne
	name = "operation-ready survival box"
	desc = "A box with the essentials of your operation. This one is labelled to contain an extended-capacity tank."
	icon_state = "syndiebox"
	illustration = "extendedtank"
	mask_type = /obj/item/clothing/mask/neck_gaiter
	internal_type = /obj/item/tank/internals/emergency_oxygen/engi

/obj/item/storage/box/survival/interdyne/PopulateContents()
	..()
	new /obj/item/crowbar/red(src)
	new /obj/item/screwdriver/red(src)
	new /obj/item/weldingtool/mini(src)

