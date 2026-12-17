/datum/outfit/ert
	name = "Default ERT outfit"

/datum/outfit/ert/post_equip(mob/living/carbon/human/equipped, visuals_only = FALSE)
	if(visuals_only)
		return
	var/obj/item/card/id/id_card = equipped.wear_id
	if(!istype(id_card))
		return
	id_card.registered_name = equipped.real_name
	id_card.force_trim_honorific()
	id_card.update_label()
	id_card.update_icon()


/datum/outfit/ert/weedkiller
	name = "Fumigator"
	id = /obj/item/card/id/advanced/centcom/ert
	id_trim = /datum/id_trim/centcom/ert/fumigator
	suit = /obj/item/clothing/suit/apron/waders
	glasses = /obj/item/clothing/glasses/biker
	head = /obj/item/clothing/head/soft/red
	mask = /obj/item/clothing/mask/breathmuzzle/speak
	uniform = /obj/item/clothing/under/rank/civilian/hydroponics
	gloves = /obj/item/clothing/gloves/botanic_leather
	ears = /obj/item/radio/headset/headset_cent/alt
	back = /obj/item/storage/backpack/ert/odst
	backpack_contents = list(
		/obj/item/storage/box/survival,\
		/obj/item/hatchet,\
		/obj/item/toy/plush/nova/deer,\
		/obj/item/reagent_containers/cup/bottle/killer/weedkiller,\
		/obj/item/grenade/chem_grenade/antiweed,\
		)

/datum/outfit/ert/weedkiller/leader
	name = "Fumigator Leader"
	id = /obj/item/card/id/advanced/centcom/ert
	id_trim = /datum/id_trim/centcom/ert/fumigator/leader
	suit = /obj/item/clothing/suit/bio_suit/scientist
	glasses = /obj/item/clothing/glasses/biker
	head = /obj/item/clothing/head/bio_hood/scientist
	mask = /obj/item/clothing/mask/breathmuzzle/speak
	uniform = /obj/item/clothing/under/rank/civilian/hydroponics
	gloves = /obj/item/clothing/gloves/botanic_leather
	ears = /obj/item/radio/headset/headset_cent/alt
	back = /obj/item/storage/backpack/ert/odst
	backpack_contents = list(
		/obj/item/storage/box/survival,\
		/obj/item/melee/tomahawk,\
		/obj/item/toy/plush/nova/deer,\
		/obj/item/reagent_containers/cup/bottle/killer/weedkiller,\
		/obj/item/grenade/chem_grenade/antiweed,\
		)

/// Worn by post_equip(), so the title shows as "Exterminator Smith"
/datum/id_trim/centcom/ert/fumigator
	honorifics = list("Exterminator")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/centcom/ert/fumigator/leader
	honorifics = list("Head Exterminator")
