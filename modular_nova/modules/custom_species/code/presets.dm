// One preset per species folded into the custom species. Limbs, mutant parts and identity come from `legacy_species_type`.
// To fold another species, add a preset here and give it heritage quirks for whatever makes it different.

/datum/species_preset/human
	name = "Human"
	legacy_species_type = /datum/species/human
	heritage_quirks = list(/datum/quirk/heritage/biology/human)

/datum/species_preset/humanoid
	name = "Humanoid"
	legacy_species_type = /datum/species/humanoid

/datum/species_preset/mammal
	name = "Anthromorph"
	legacy_species_type = /datum/species/mammal
	heritage_quirks = list(/datum/quirk/heritage/diet/mammal)

/datum/species_preset/unathi
	name = "Unathi"
	legacy_species_type = /datum/species/unathi
	heritage_quirks = list(/datum/quirk/heritage/diet/unathi)

/datum/species_preset/vulpkanin
	name = "Vulpkanin"
	legacy_species_type = /datum/species/vulpkanin
	heritage_quirks = list(/datum/quirk/heritage/diet/vulpkanin)

/datum/species_preset/insect
	name = "Anthromorphic Insect"
	legacy_species_type = /datum/species/insect
	heritage_quirks = list(
		/datum/quirk/heritage/diet/insect,
		/datum/quirk/heritage/biology/insect,
	)

/datum/species_preset/aquatic
	name = "Akula (Generic)"
	legacy_species_type = /datum/species/aquatic
	heritage_quirks = list(
		/datum/quirk/heritage/diet/aquatic,
		/datum/quirk/heritage/biology/water_breathing,
	)

/datum/species_preset/dwarf
	name = "Dwarf"
	legacy_species_type = /datum/species/dwarf
	heritage_quirks = list(
		/datum/quirk/heritage/diet/dwarf,
		/datum/quirk/heritage/biology/dwarf,
	)

/datum/species_preset/tajaran
	name = "Tajaran"
	legacy_species_type = /datum/species/tajaran
	heritage_quirks = list(
		/datum/quirk/heritage/diet/tajaran,
		/datum/quirk/heritage/biology/tajaran_instincts,
	)

/datum/species_preset/felinid
	name = "Felinid"
	legacy_species_type = /datum/species/human/felinid
	heritage_quirks = list(
		/datum/quirk/heritage/diet/felinid,
		/datum/quirk/heritage/biology/felinid,
	)

/datum/species_preset/fly
	name = "Flyperson"
	legacy_species_type = /datum/species/fly
	heritage_quirks = list(/datum/quirk/heritage/biology/fly)

/datum/species_preset/moth
	name = "Mothman"
	legacy_species_type = /datum/species/moth
	heritage_quirks = list(
		/datum/quirk/heritage/diet/moth,
		/datum/quirk/heritage/biology/moth,
	)

/datum/species_preset/insectoid
	name = "Insectoid"
	legacy_species_type = /datum/species/insectoid
	heritage_quirks = list(/datum/quirk/heritage/biology/insectoid)

/datum/species_preset/lizard
	name = "Lizardperson"
	legacy_species_type = /datum/species/lizard
	heritage_quirks = list(
		/datum/quirk/heritage/diet/lizard,
		/datum/quirk/heritage/biology/lizard,
	)

/datum/species_preset/podweak
	name = "Podperson"
	legacy_species_type = /datum/species/pod/podweak
	heritage_quirks = list(/datum/quirk/heritage/biology/pod)

/datum/species_preset/skrell
	name = "Skrell"
	legacy_species_type = /datum/species/skrell
	heritage_quirks = list(
		/datum/quirk/heritage/diet/skrell,
		/datum/quirk/heritage/biology/skrell,
	)

/datum/species_preset/akula
	name = "Akula"
	legacy_species_type = /datum/species/akula
	heritage_quirks = list(/datum/quirk/heritage/biology/akula)

/datum/species_preset/xeno
	name = "Xenomorph Hybrid"
	legacy_species_type = /datum/species/xeno
	heritage_quirks = list(/datum/quirk/heritage/biology/xeno)

/datum/species_preset/ghoul
	name = "Ghoul"
	legacy_species_type = /datum/species/ghoul
	legacy_kept_own_limbs = TRUE
	heritage_quirks = list(/datum/quirk/heritage/biology/ghoul)

/datum/species_preset/shadekin
	name = "Shadekin"
	legacy_species_type = /datum/species/shadekin
	heritage_quirks = list(/datum/quirk/heritage/biology/shadekin)

/datum/species_preset/abductorweak
	name = "Rogue"
	legacy_species_type = /datum/species/abductor/abductorweak
	heritage_quirks = list(/datum/quirk/heritage/biology/rogue)

/datum/species_preset/hemophage
	name = "Hemophage"
	legacy_species_type = /datum/species/hemophage
	heritage_quirks = list(/datum/quirk/heritage/biology/hemophage)

/datum/species_preset/vox
	name = "Vox"
	legacy_species_type = /datum/species/vox
	heritage_quirks = list(
		/datum/quirk/heritage/diet/vox,
		/datum/quirk/heritage/biology/vox_respiration,
		/datum/quirk/heritage/biology/vox_physiology,
	)

/datum/species_preset/vox_primalis
	name = "Vox Primalis"
	legacy_species_type = /datum/species/vox_primalis
	frame_locked = TRUE
	heritage_quirks = list(
		/datum/quirk/heritage/diet/vox,
		/datum/quirk/heritage/biology/vox_respiration,
		/datum/quirk/heritage/biology/vox_physiology,
	)

/datum/species_preset/vox_primalis/on_species_gain(mob/living/carbon/human/target)
	var/vox_color = target.dna.features["vox_bodycolor"]
	if(!vox_color || vox_color == "default")
		return
	for(var/obj/item/bodypart/limb as anything in target.bodyparts)
		limb.limb_id = "[SPECIES_VOX_PRIMALIS]_[vox_color]"
	target.update_body()

/datum/species_preset/teshari
	name = "Teshari"
	legacy_species_type = /datum/species/teshari
	frame_locked = TRUE
	identity_traits = list(TRAIT_PASSTABLE)
	heritage_quirks = list(
		/datum/quirk/heritage/diet/teshari,
		/datum/quirk/heritage/biology/teshari,
	)
