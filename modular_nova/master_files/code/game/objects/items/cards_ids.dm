// GENERIC
/obj/item/card/id/advanced/silver/generic
	name = "generic silver identification card"
	icon = 'modular_nova/master_files/icons/obj/card.dmi'
	icon_state = "card_silvergen"
	assigned_icon_state = null

/obj/item/card/id/advanced/gold/generic
	name = "generic gold identification card"
	icon = 'modular_nova/master_files/icons/obj/card.dmi'
	icon_state = "card_goldgen"
	assigned_icon_state = null

// Interdyne (Deck Officer's)
/obj/item/card/id/advanced/chameleon/elite/black/silver
	name = "silver identification card"
	desc = "A silver card which shows honour and dedication."
	icon_state = "card_silver"
	inhand_icon_state = "silver_id"
	assigned_icon_state = "assigned_silver"

// DS2
/obj/item/card/id/advanced/prisoner/ds2
	name = "syndicate prisoner card"
	icon = 'modular_nova/master_files/icons/obj/card.dmi'
	icon_state = "card_ds2prisoner"

// SOLFED
/obj/item/card/id/advanced/solfed
	name = "solfed identification card"
	icon = 'modular_nova/master_files/icons/obj/card.dmi'
	icon_state = "card_solfed"
	assigned_icon_state = "assigned_solfed"

// Station CC
/obj/item/card/id/advanced/centcom/station
	wildcard_slots = WILDCARD_LIMIT_SILVER

/// Wears the trim's first honorific, the same way /datum/outfit/centcom/post_equip() does for CentCom outfits.
/// For ERT outfits that aren't CentCom ones. Call update_label() afterwards.
/obj/item/card/id/proc/force_trim_honorific()
	if(!LAZYLEN(trim?.honorifics))
		return
	chosen_honorific = LAZYACCESS(trim.honorifics, 1)
	honorific_position = (trim.honorific_positions & HONORIFIC_POSITION_FIRST_FULL) || (trim.honorific_positions & HONORIFIC_POSITION_LAST)

/obj/item/card/id/examine_more(mob/user)
	. = ..()

	if(ACCESS_WEAPONS in GetAccess())
		. += span_info("This ID authorizes the bearer to carry bulky firearms and automatic weapons.")
	else
		. += span_info("This ID does not authorize the bearer to carry bulky firearms or automatic weapons.")
