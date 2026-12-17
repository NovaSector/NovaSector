/datum/augment_item/organ
	abstract_type = /datum/augment_item/organ
	category = AUGMENT_CATEGORY_INTERNAL_IMPLANTS
	/// Whether this organ augment is visible from outside or not
	var/is_visible
	/// Any icon to display (for internal implant categories)
	var/icon

/datum/augment_item/organ/New()
	// Figure out if we should visually apply or not

	// Cyberimp overlays - yes!
	if(ispath(path, /obj/item/organ/cyberimp))
		var/obj/item/organ/cyberimp/cybernetic_path = path
		is_visible = !isnull(cybernetic_path::aug_overlay)
		return ..()

	// otherwise go by the organ's visual var
	var/obj/item/organ/organ_path = path
	is_visible = organ_path::visual
	return ..()

/datum/augment_item/organ/apply(mob/living/carbon/human/human_holder, character_setup = FALSE, datum/preferences/prefs)
	if(character_setup && !is_visible)
		return

	var/obj/item/organ/organ_path = get_organ_path(prefs) // cast this to an organ so we can get the slot from it using initial()
	var/obj/item/organ/new_organ = new organ_path()
	new_organ.copy_traits_from(human_holder.get_organ_slot(initial(organ_path.slot)))
	new_organ.Insert(human_holder, special = TRUE, movement_flags = DELETE_IF_REPLACED)

/// Returns the organ type this augment gives to a character with these preferences.
/datum/augment_item/organ/proc/get_organ_path(datum/preferences/prefs)
	return path

//BRAINS
/datum/augment_item/organ/brain
	abstract_type = /datum/augment_item/organ/brain
	slot = AUGMENT_SLOT_BRAIN
	icon = FA_ICON_BRAIN
	species_blacklist = list(SPECIES_PROTEAN = 1)

/datum/augment_item/organ/brain/apply(mob/living/carbon/human/human_holder, character_setup = FALSE, datum/preferences/prefs)
	if(character_setup)
		return

	if(slot == AUGMENT_SLOT_BRAIN)
		var/obj/item/organ/brain/old_brain = human_holder.get_organ_slot(ORGAN_SLOT_BRAIN)
		var/obj/item/organ/brain/new_brain = new path

		var/datum/mind/holder_mind = human_holder.mind

		new_brain.modular_persistence = old_brain.modular_persistence
		old_brain.modular_persistence = null
		new_brain.modular_persistence?.owner_brain = WEAKREF(new_brain)

		new_brain.copy_traits_from(old_brain)
		new_brain.Insert(human_holder, special = TRUE)
		old_brain.moveToNullspace()  //for some reason it doesn't want to be deleted. So I'm using this hack method until it can be figured out why. But, it works!
		STOP_PROCESSING(SSobj, old_brain)

		if(!holder_mind)
			return

		holder_mind.transfer_to(human_holder, TRUE)

/datum/augment_item/organ/brain/cortical
	name = "Cortically-Augmented Brain"
	slot = AUGMENT_SLOT_BRAIN
	path = /obj/item/organ/brain/cybernetic/cortical

//HEARTS
/datum/augment_item/organ/heart
	abstract_type = /datum/augment_item/organ/heart
	slot = AUGMENT_SLOT_HEART
	icon = "tg-znova-heart-organ"
	species_blacklist = list(SPECIES_HEMOPHAGE = 1)

/datum/augment_item/organ/heart/normal
	name = "Organic heart"
	path = /obj/item/organ/heart

/datum/augment_item/organ/heart/cybernetic
	name = "Cybernetic heart"
	path = /obj/item/organ/heart/cybernetic

/datum/augment_item/organ/heart/synth
	name = "Hydraulic pump engine"
	path =/obj/item/organ/heart/synth

//LUNGS
/datum/augment_item/organ/lungs
	abstract_type = /datum/augment_item/organ/lungs
	slot = AUGMENT_SLOT_LUNGS
	icon = FA_ICON_LUNGS
	species_blacklist = list(
		SPECIES_VOX = 1,
		SPECIES_VOX_PRIMALIS = 1,
		SPECIES_PLASMA = 1,
	)

/datum/augment_item/organ/lungs/normal
	name = "Organic lungs"
	path = /obj/item/organ/lungs

/datum/augment_item/organ/lungs/cybernetic
	name = "Cybernetic lungs"
	path = /obj/item/organ/lungs/cybernetic

//LIVERS
/datum/augment_item/organ/liver
	abstract_type = /datum/augment_item/organ/liver
	slot = AUGMENT_SLOT_LIVER
	icon = "tg-znova-liver"

/datum/augment_item/organ/liver/normal
	name = "Organic Liver"
	path = /obj/item/organ/liver

/datum/augment_item/organ/liver/cybernetic
	name = "Cybernetic liver"
	path = /obj/item/organ/liver/cybernetic

/datum/augment_item/organ/liver/synth
	name = "Reagent processing unit"
	path = /obj/item/organ/liver/synth

//STOMACHES
/datum/augment_item/organ/stomach
	abstract_type = /datum/augment_item/organ/stomach
	slot = AUGMENT_SLOT_STOMACH
	icon = "tg-znova-stomach"

/datum/augment_item/organ/stomach/normal
	name = "Organic stomach"
	path = /obj/item/organ/stomach

/datum/augment_item/organ/stomach/cybernetic
	name = "Cybernetic stomach"
	path = /obj/item/organ/stomach/cybernetic

/datum/augment_item/organ/stomach/lithovore
	name = "Lithovore Stomach"
	path = /obj/item/organ/stomach/lithovore

/datum/augment_item/organ/stomach/lithovore/get_organ_path(datum/preferences/prefs)
	if(prefs && ("Oversized" in prefs.all_quirks))
		return /obj/item/organ/stomach/lithovore/oversized
	return ..()

//EYES
/datum/augment_item/organ/eyes
	abstract_type = /datum/augment_item/organ/eyes
	slot = AUGMENT_SLOT_EYES
	icon = FA_ICON_EYE

/datum/augment_item/organ/eyes/normal
	name = "Organic eyes"
	path = /obj/item/organ/eyes

/datum/augment_item/organ/eyes/cybernetic
	name = "Cybernetic eyes"
	path = /obj/item/organ/eyes/robotic

/datum/augment_item/organ/eyes/cybernetic/moth
	name = "Cybernetic moth eyes"
	path = /obj/item/organ/eyes/robotic/moth

/datum/augment_item/organ/eyes/highlumi
	name = "High-luminosity eyes"
	path = /obj/item/organ/eyes/robotic/glow
	cost = 1

/datum/augment_item/organ/eyes/highlumi/moth
	name = "High Luminosity Moth Eyes"
	path = /obj/item/organ/eyes/robotic/glow/moth
	cost = 1

/datum/augment_item/organ/eyes/binoculars
	name = "Digital Magnification Optics (x3)"
	cost = 4
	path = /obj/item/organ/eyes/robotic/binoculars


//MOUTH IMPLANTS
/datum/augment_item/organ/mouth
	abstract_type = /datum/augment_item/organ/mouth
	slot = AUGMENT_SLOT_MOUTH_IMPLANT
	icon = "tg-znova-lips"

/datum/augment_item/organ/mouth/breathing_tube
	name = "Breathing Tube"
	cost = 2
	path = /obj/item/organ/cyberimp/mouth/breathing_tube

/datum/augment_item/organ/mouth/breathing_tube/hidden
	name = "Integrated Breathing Tube (Hidden)"
	cost = 2
	path = /obj/item/organ/cyberimp/mouth/breathing_tube/hidden

//TONGUES
/datum/augment_item/organ/tongue
	abstract_type = /datum/augment_item/organ/tongue
	slot = AUGMENT_SLOT_TONGUE
	icon = "tg-znova-tongue"

/datum/augment_item/organ/tongue/normal
	name = "Organic tongue"
	path = /obj/item/organ/tongue/human

/datum/augment_item/organ/tongue/robo
	name = "Robotic voicebox"
	path = /obj/item/organ/tongue/robot

/datum/augment_item/organ/tongue/robo/forked
	name = "Robotic lizard voicebox"
	path = /obj/item/organ/tongue/lizard/robot

/datum/augment_item/organ/tongue/cybernetic
	name = "Cybernetic tongue"
	path = /obj/item/organ/tongue/cybernetic

/datum/augment_item/organ/tongue/cybernetic/forked
	name = "Forked cybernetic tongue"
	path = /obj/item/organ/tongue/lizard/cybernetic

/datum/augment_item/organ/tongue/forked
	name = "Forked tongue"
	path = /obj/item/organ/tongue/lizard

/datum/augment_item/organ/tongue/forked/filterless
	name = "Forked tongue (Without TTS Filter)"
	path = /obj/item/organ/tongue/lizard/filterless

//EARS
/datum/augment_item/organ/ears
	abstract_type = /datum/augment_item/organ/ears
	slot = AUGMENT_SLOT_EARS
	icon = "tg-znova-ear"

/datum/augment_item/organ/ears/normal
	name = "Organic ears"
	path = /obj/item/organ/ears

/datum/augment_item/organ/ears/cybernetic
	name = "Cybernetic ears"
	path = /obj/item/organ/ears/cybernetic

/// Cyber cat ears - Cosmetic types for augments only

/obj/item/organ/ears/cat/cybernetic/blue
	icon_state = "ears-c-cat-blue"
	bodypart_overlay = /datum/bodypart_overlay/mutant/cat_ears/cybernetic/blue

/obj/item/organ/ears/cat/cybernetic/green
	icon_state = "ears-c-cat-green"
	bodypart_overlay = /datum/bodypart_overlay/mutant/cat_ears/cybernetic/green

/datum/augment_item/organ/ears/cybernetic/cat
	name = "Cybernetic cat ears"
	path = /obj/item/organ/ears/cat/cybernetic

/datum/augment_item/organ/ears/cybernetic/cat/blue
	name = "Cybernetic cat ears (blue)"
	path = /obj/item/organ/ears/cat/cybernetic/blue

/datum/augment_item/organ/ears/cybernetic/cat/green
	name = "Cybernetic cat ears (green)"
	path = /obj/item/organ/ears/cat/cybernetic/green
