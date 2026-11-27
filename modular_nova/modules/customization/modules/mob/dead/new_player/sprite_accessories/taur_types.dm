/**
 * Get a human's taur mode in a standardized way.
 *
 * Returns BODYSHAPE_TAUR_* or NONE.
 */
/mob/living/carbon/proc/get_taur_mode()
	var/datum/mutant_bodypart/taur_mutant_bodypart = dna.mutant_bodyparts[FEATURE_TAUR]
	if(!taur_mutant_bodypart)
		return NONE

	var/datum/sprite_accessory/taur/taur = SSaccessories.sprite_accessories[FEATURE_TAUR][taur_mutant_bodypart.name]
	if(!taur)
		return NONE

	return taur.taur_mode

/datum/sprite_accessory/taur
	icon = 'modular_nova/master_files/icons/mob/sprite_accessory/taur.dmi'
	key = FEATURE_TAUR
	color_src = USE_MATRIXED_COLORS
	dimension_x = 64
	center = TRUE
	organ_type = /obj/item/organ/taur_body/horselike // horselike by default, dont forget to override if you make another bodytype
	flags_for_organ = SPRITE_ACCESSORY_HIDE_SHOES
	flags_custom_mod_icon = MOD_ACCESSORY_CHESTPLATE
	/// Must be a single specific tauric suit variation bitflag. Don't do FLAG_1|FLAG_2
	var/taur_mode = NONE
	taur_mode = BODYSHAPE_TAUR_GENERIC /// So that every taur would crop clothes
	/// Must be a single specific tauric suit variation bitflag. Don't do FLAG_1|FLAG_2
	var/alt_taur_mode = NONE
	/// Whether the body has a tail. It grows a tail organ, which takes the tail slot and hides the tail preferences.
	var/has_tail = FALSE
	/// If we can lay down. For types with no loaf sprite this should be set to FALSE.
	var/can_lay_down = FALSE
	/// The offset we get from laying down. Negative values move us down
	var/laydown_offset = 0

/datum/sprite_accessory/taur/is_hidden(mob/living/carbon/human/target, datum/bodypart_overlay/mutant/bodypart_overlay)
	. = ..()
	if(.)
		return

	var/obj/item/organ/taur_body/taur_body = target.get_organ_slot(ORGAN_SLOT_EXTERNAL_TAUR)
	if (taur_body?.hide_self)
		return TRUE

	var/obj/item/clothing/suit/worn_suit = target.wear_suit
	if (istype(worn_suit))
		if((worn_suit.flags_inv & HIDETAIL_NOVA) && !worn_suit.gets_cropped_on_taurs)
			return TRUE

		if (worn_suit.flags_inv & HIDETAUR)
			switch (taur_mode)
				if (BODYSHAPE_TAUR_SNAKE)
					if (worn_suit.worn_icon_taur_snake)
						return TRUE
				if (BODYSHAPE_TAUR_PAW)
					if (worn_suit.worn_icon_taur_paw)
						return TRUE
				if (BODYSHAPE_TAUR_HOOF)
					if (worn_suit.worn_icon_taur_hoof)
						return TRUE

	var/obj/item/clothing/under/worn_uniform = target.w_uniform
	if (istype(worn_uniform))
		if (worn_uniform.flags_inv & HIDETAUR)
			switch (taur_mode)
				if (BODYSHAPE_TAUR_SNAKE)
					if (worn_uniform.worn_icon_taur_snake)
						return TRUE
				if (BODYSHAPE_TAUR_PAW)
					if (worn_uniform.worn_icon_taur_paw)
						return TRUE
				if (BODYSHAPE_TAUR_HOOF)
					if (worn_uniform.worn_icon_taur_hoof)
						return TRUE

	if(target.owned_turf)
		if(target.owned_turf.name == "tail")
			return TRUE

	return FALSE

/datum/sprite_accessory/taur/none
	name = SPRITE_ACCESSORY_NONE
	dimension_x = 32
	center = FALSE
	factual = FALSE
	natural_spawn = FALSE
	color_src = null
	flags_for_organ = NONE

/datum/sprite_accessory/taur/cow
	name = "Cow"
	icon_state = "cow"
	taur_mode = BODYSHAPE_TAUR_HOOF
	alt_taur_mode = BODYSHAPE_TAUR_PAW
	color_src = USE_ONE_COLOR
	can_lay_down = TRUE
	laydown_offset = -3
	has_tail = TRUE

/datum/sprite_accessory/taur/cow/spotted
	name = "Cow (Spotted)"
	icon_state = "cow_spotted"
	color_src = USE_MATRIXED_COLORS
	can_lay_down = FALSE

/datum/sprite_accessory/taur/deer
	name = "Deer"
	icon_state = "deer"
	taur_mode = BODYSHAPE_TAUR_HOOF
	alt_taur_mode = BODYSHAPE_TAUR_PAW
	organ_type = /obj/item/organ/taur_body/horselike/deer
	can_lay_down = TRUE
	laydown_offset = -4
	has_tail = TRUE

/datum/sprite_accessory/taur/drake
	name = "Drake"
	icon_state = "drake"
	taur_mode = BODYSHAPE_TAUR_PAW
	can_lay_down = TRUE
	laydown_offset = -3
	has_tail = TRUE

/datum/sprite_accessory/taur/drake/old
	name = "Drake (Old)"
	icon_state = "drake_old"
	can_lay_down = FALSE

/datum/sprite_accessory/taur/tarantula
	name = "Tarantula"
	icon_state = "tarantula"
	organ_type = /obj/item/organ/taur_body/spider
	can_lay_down = TRUE
	laydown_offset = -3

/datum/sprite_accessory/taur/drider
	name = "Drider"
	icon_state = "drider"
	organ_type = /obj/item/organ/taur_body/spider

/datum/sprite_accessory/taur/eevee
	name = "Eevee"
	icon_state = "eevee"
	taur_mode = BODYSHAPE_TAUR_PAW
	has_tail = TRUE

/datum/sprite_accessory/taur/horse
	name = "Horse"
	icon_state = "horse"
	taur_mode = BODYSHAPE_TAUR_HOOF
	alt_taur_mode = BODYSHAPE_TAUR_PAW
	can_lay_down = TRUE
	laydown_offset = -3
	has_tail = TRUE

/datum/sprite_accessory/taur/fishlike
	name = "Mermaid"
	icon_state = "mermaid"
	organ_type = /obj/item/organ/taur_body/fishlike
	taur_mode = BODYSHAPE_TAUR_SNAKE
	color_src = USE_ONE_COLOR
	has_tail = TRUE

/datum/sprite_accessory/taur/fishlike/mermaid_alt
	name = "Mermaid (Koi Fish)"
	icon_state = "mermaid_alt"
	color_src = USE_MATRIXED_COLORS

/datum/sprite_accessory/taur/fishlike/orca
	name = "Orca"
	icon_state = "orca"
	color_src = null

/datum/sprite_accessory/taur/naga
	name = "Naga"
	icon_state = "naga"
	taur_mode = BODYSHAPE_TAUR_SNAKE
	organ_type = /obj/item/organ/taur_body/serpentine
	has_tail = TRUE

/datum/sprite_accessory/taur/naga/fat
	name = "Naga, Fat"
	icon_state = "nagafat"
	taur_mode = BODYSHAPE_TAUR_SNAKE

/datum/sprite_accessory/taur/naga/striped
	name = "Naga, Striped"
	icon_state = "nagastriped"
	taur_mode = BODYSHAPE_TAUR_SNAKE

/datum/sprite_accessory/taur/naga/rattle
	name = "Naga, Rattle"
	icon_state = "nagarattle"
	taur_mode = BODYSHAPE_TAUR_SNAKE

/datum/sprite_accessory/taur/otie
	name = "Otie"
	icon_state = "otie"
	taur_mode = BODYSHAPE_TAUR_PAW
	can_lay_down = TRUE
	laydown_offset = -4
	has_tail = TRUE

/datum/sprite_accessory/taur/pede
	name = "Scolipede"
	icon_state = "pede"
	taur_mode = BODYSHAPE_TAUR_PAW
	has_tail = TRUE

/datum/sprite_accessory/taur/centipede
	name = "Centipede"
	icon_state = "centipede"
	taur_mode = BODYSHAPE_TAUR_SNAKE
	organ_type = /obj/item/organ/taur_body/centipede
	has_tail = TRUE

/datum/sprite_accessory/taur/centipede/synth
	name = "Centipede (Synth)"
	organ_type = /obj/item/organ/taur_body/centipede/synth

/datum/sprite_accessory/taur/tentacle
	name = "Tentacle"
	icon_state = "tentacle"
	taur_mode = BODYSHAPE_TAUR_SNAKE
	color_src = USE_ONE_COLOR
	organ_type = /obj/item/organ/taur_body/tentacle

/datum/sprite_accessory/taur/tentacle/alt
	name = "Tentacle, Alt"
	icon_state = "tentaclealt"
	taur_mode = BODYSHAPE_TAUR_SNAKE
	color_src = USE_ONE_COLOR

/datum/sprite_accessory/taur/canine
	name = "Canine"
	icon_state = "canine"
	taur_mode = BODYSHAPE_TAUR_PAW
	can_lay_down = TRUE
	laydown_offset = -3
	has_tail = TRUE

/datum/sprite_accessory/taur/feline
	name = "Feline"
	icon_state = "feline"
	taur_mode = BODYSHAPE_TAUR_PAW
	can_lay_down = TRUE
	laydown_offset = -4
	has_tail = TRUE

/datum/sprite_accessory/taur/goop
	name = "Goop"
	icon_state = "goop"
	taur_mode = BODYSHAPE_TAUR_SNAKE
	color_src = USE_ONE_COLOR
	organ_type = /obj/item/organ/taur_body/blob

/datum/sprite_accessory/taur/slime
	name = "Slime"
	icon_state = "slime"
	taur_mode = BODYSHAPE_TAUR_SNAKE
	color_src = USE_ONE_COLOR
	organ_type = /obj/item/organ/taur_body/blob

/datum/sprite_accessory/taur/biglegs
	name = "Big Legs"
	icon_state = "biglegs"
	taur_mode = BODYSHAPE_TAUR_BIG_LEGS
	organ_type = /obj/item/organ/taur_body/anthro

/datum/sprite_accessory/taur/biglegs/stanced
	name = "Big Legs, Stanced"
	icon_state = "biglegs_stanced"
	taur_mode = BODYSHAPE_TAUR_BIG_LEGS_STANCED

/datum/sprite_accessory/taur/biglegs/bird
	name = "Big Legs, Bird"
	icon_state = "biglegs_bird"

/datum/sprite_accessory/taur/biglegs/stanced/bird
	name = "Big Legs, Stanced Bird"
	icon_state = "biglegs_bird_stanced"

/datum/sprite_accessory/taur/biglegs/peg
	name = "Big Legs, Pegs"
	icon_state = "biglegs_peg"

/datum/sprite_accessory/taur/biglegs/stanced/peg
	name = "Big Legs, Stanced Pegs"
	icon_state = "biglegs_peg_stanced"

/datum/sprite_accessory/taur/kitsune
	name = "Kitsune"
	icon_state = "kitsune"
	taur_mode = BODYSHAPE_TAUR_PAW
	can_lay_down = TRUE
	laydown_offset = -3
	has_tail = TRUE

/datum/sprite_accessory/taur/kitsune/alt
	name = "Kitsune (alt)"
	icon_state = "kitsunealt"

/datum/sprite_accessory/taur/chemlight
	name = "Chemtaur"
	icon_state = "chemtaur"
	taur_mode = BODYSHAPE_TAUR_PAW
	can_lay_down = TRUE
	laydown_offset = -6
	has_tail = TRUE

/datum/sprite_accessory/taur/chemlight/alt
	name = "Striped Canine"
	icon_state = "chemtaur_alt"
