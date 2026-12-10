/datum/quirk/heritage/biology
	abstract_type = /datum/quirk/heritage/biology
	counts_as_species = TRUE

/datum/quirk/heritage/biology/water_breathing
	name = "Gills"
	desc = "You can breathe water, and stay wet for longer."
	icon = FA_ICON_BOTTLE_DROPLET
	source_species = /datum/species/aquatic
	counts_as_species = FALSE
	granted_traits = list(TRAIT_WATER_BREATHING, TRAIT_WET_FOR_LONGER)
	conflicts_with = list(/datum/quirk/hydrophobia)

/datum/quirk/heritage/biology/akula
	name = "Akula Biology"
	desc = "You have an Akula's carp-derived organs. You can breathe water, and your skin turns slippery while wet, but you'll feel miserable if you dry out."
	icon = FA_ICON_FROG
	source_species = /datum/species/akula
	organ_slots = list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_HEART, ORGAN_SLOT_LUNGS, ORGAN_SLOT_TONGUE, ORGAN_SLOT_EYES, ORGAN_SLOT_FANGS)
	granted_traits = list(TRAIT_WATER_BREATHING, TRAIT_WET_FOR_LONGER, TRAIT_SLICK_SKIN)
	conflicts_with = list(/datum/quirk/hydrophobia)

/datum/quirk/heritage/biology/akula/on_heritage_gain(mob/living/carbon/human/holder, pref_load)
	var/datum/species/akula/akula = GLOB.species_prototypes[source_species]
	akula.RegisterSignal(holder, COMSIG_MOB_TRIGGER_WET_SKIN, TYPE_PROC_REF(/datum/species/akula, wetted), override = TRUE)
	holder.set_wet_stacks(5, remove_fire_stacks = FALSE)

/datum/quirk/heritage/biology/akula/on_heritage_loss(mob/living/carbon/human/holder)
	var/datum/species/akula/akula = GLOB.species_prototypes[source_species]
	akula.UnregisterSignal(holder, COMSIG_MOB_TRIGGER_WET_SKIN)

/datum/quirk/heritage/biology/akula/heritage_pre_equip(datum/job/job, mob/living/carbon/human/equipping, datum/species/species, visuals_only)
	if(job?.akula_outfit)
		equipping.equipOutfit(job.akula_outfit, visuals_only)

/datum/quirk/heritage/biology/dwarf
	name = "Dwarven Build"
	desc = "You're short, stout, and a snob about the finer things."
	icon = FA_ICON_MEDAL
	source_species = /datum/species/dwarf
	granted_traits = list(TRAIT_DWARF, TRAIT_SNOB)

/datum/quirk/heritage/biology/human
	name = "Indomitable Human Spirit"
	desc = "You have a human's brain. When you're wounded, your adrenaline lasts longer than other species'."
	icon = FA_ICON_PERSON_BURST
	source_species = /datum/species/human
	counts_as_species = FALSE
	organ_slots = list(ORGAN_SLOT_BRAIN)

/datum/quirk/heritage/biology/tajaran_instincts
	name = "Tajaran Instincts"
	desc = "You have a Tajaran's sharp fangs and cat instincts. You hate getting wet, and dogs hate you."
	icon = FA_ICON_FEATHER_POINTED
	source_species = /datum/species/tajaran
	counts_as_species = FALSE
	organ_slots = list(ORGAN_SLOT_FANGS)
	granted_traits = list(TRAIT_HATED_BY_DOGS, TRAIT_CATLIKE_INSTINCT, TRAIT_WATER_HATER)

/datum/quirk/heritage/biology/felinid
	name = "Felinid Biology"
	desc = "You have a felinid's brain, eyes and fangs. Dogs can't stand you."
	icon = FA_ICON_BREAD_SLICE
	source_species = /datum/species/human/felinid
	organ_slots = list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_EYES, ORGAN_SLOT_FANGS)
	granted_traits = list(TRAIT_HATED_BY_DOGS)

/datum/quirk/heritage/biology/fly
	name = "Fly Biology"
	desc = "Your organs are a fly's, in every unsettling way that implies."
	icon = FA_ICON_MOSQUITO
	source_species = /datum/species/fly
	organ_slots = list(ORGAN_SLOT_EYES, ORGAN_SLOT_TONGUE, ORGAN_SLOT_HEART, ORGAN_SLOT_LUNGS, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH, ORGAN_SLOT_APPENDIX)
	granted_organs = list(/obj/item/organ/fly, /obj/item/organ/fly/groin)
	granted_biotypes = MOB_BUG
	blocks_food_preferences = TRUE

/datum/quirk/heritage/biology/moth
	name = "Moth Biology"
	desc = "You have a moth's light-sensitive eyes and cloth-digesting stomach."
	icon = FA_ICON_LOCUST
	source_species = /datum/species/moth
	organ_slots = list(ORGAN_SLOT_EYES, ORGAN_SLOT_STOMACH)
	granted_biotypes = MOB_BUG

/datum/quirk/heritage/biology/insectoid
	name = "Insectoid Biology"
	desc = "You have an insectoid's hardy organs and chlorocruorin blood, and can weave and walk on webs."
	icon = FA_ICON_BUGS
	source_species = /datum/species/insectoid
	organ_slots = list(ORGAN_SLOT_EYES, ORGAN_SLOT_STOMACH, ORGAN_SLOT_LIVER, ORGAN_SLOT_APPENDIX)
	granted_traits = list(TRAIT_WEB_WEAVER, TRAIT_WEB_SURFER)
	granted_biotypes = MOB_BUG
	species_vars = list("exotic_bloodtype")

/datum/quirk/heritage/biology/insect
	name = "Exoskeleton"
	desc = "Your body counts as an insect's, for better (nothing) or worse (pesticide)."
	icon = FA_ICON_SHIELD_VIRUS
	source_species = /datum/species/insect
	counts_as_species = FALSE
	granted_biotypes = MOB_BUG

/datum/quirk/heritage/biology/lizard
	name = "Lizard Biology"
	desc = "You're cold-blooded, with a lizard's organs, fangs and blood. You handle heat well, but the cold hits you hard."
	icon = FA_ICON_SUN
	source_species = /datum/species/lizard
	organ_slots = list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_EYES, ORGAN_SLOT_LIVER, ORGAN_SLOT_FANGS)
	granted_traits = list(TRAIT_COLD_BLOODED)
	granted_biotypes = MOB_REPTILE
	species_vars = list("coldmod", "heatmod", "bodytemp_heat_damage_limit", "bodytemp_cold_damage_limit", "exotic_bloodtype")

/datum/quirk/heritage/biology/pod
	name = "Plant Biology"
	desc = "You're a plant. You feed and heal in the light, wither in the dark, and burn easily."
	icon = FA_ICON_LEAF
	source_species = /datum/species/pod/podweak
	organ_slots = list(ORGAN_SLOT_APPENDIX, ORGAN_SLOT_BRAIN, ORGAN_SLOT_EARS, ORGAN_SLOT_EYES, ORGAN_SLOT_HEART, ORGAN_SLOT_LIVER, ORGAN_SLOT_LUNGS, ORGAN_SLOT_STOMACH, ORGAN_SLOT_TONGUE)
	granted_biotypes = MOB_PLANT
	species_vars = list("heatmod", "exotic_bloodtype", "inherent_factions")

/datum/quirk/heritage/biology/pod/on_heritage_gain(mob/living/carbon/human/holder, pref_load)
	var/datum/species/pod/podweak/pod = GLOB.species_prototypes[source_species]
	pod.RegisterSignal(holder, COMSIG_LIVING_LIFE, TYPE_PROC_REF(/datum/species/pod/podweak, on_life), override = TRUE)

/datum/quirk/heritage/biology/pod/on_heritage_loss(mob/living/carbon/human/holder)
	var/datum/species/pod/podweak/pod = GLOB.species_prototypes[source_species]
	pod.UnregisterSignal(holder, COMSIG_LIVING_LIFE)

/datum/quirk/heritage/biology/skrell
	name = "Skrell Biology"
	desc = "You have a Skrell's organs and run warm. Heat is no trouble, but you can't stand the cold."
	icon = FA_ICON_TEMPERATURE_HIGH
	source_species = /datum/species/skrell
	organ_slots = list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_EYES, ORGAN_SLOT_LUNGS, ORGAN_SLOT_HEART, ORGAN_SLOT_LIVER)
	species_vars = list("bodytemp_normal", "bodytemp_heat_damage_limit", "bodytemp_cold_damage_limit")

/datum/quirk/heritage/biology/xeno
	name = "Xenomorph Biology"
	desc = "You're part xenomorph, with a plasma vessel, resin spinner and acidic blood. Fire is extremely dangerous to you."
	icon = FA_ICON_BIOHAZARD
	source_species = /datum/species/xeno
	organ_slots = list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_TONGUE, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH, ORGAN_SLOT_XENO_PLASMAVESSEL, ORGAN_SLOT_XENO_RESINSPINNER)
	species_vars = list("exotic_bloodtype", "heatmod", "gib_anim")

/datum/quirk/heritage/biology/ghoul
	name = "Ghoul Biology"
	desc = "You're a radiation-proof ghoul. Your limbs come off easily, but you can pull them off yourself and replace them with raw meat."
	icon = FA_ICON_VIRUS
	source_species = /datum/species/ghoul
	organ_slots = list(ORGAN_SLOT_TONGUE)
	granted_traits = list(TRAIT_RADIMMUNE, TRAIT_EASYDISMEMBER, TRAIT_EASILY_WOUNDED, TRAIT_FIXED_MUTANT_COLORS)
	species_vars = list("stunmod", "bodytemp_normal")

/datum/quirk/heritage/biology/ghoul/apply_to_species(datum/species/target, datum/dna/dna)
	. = ..()
	proof_ghoul_features(dna.features)
	target.fixed_mut_color = dna.features[FEATURE_GHOUL_COLOR]

/datum/quirk/heritage/biology/ghoul/on_heritage_gain(mob/living/carbon/human/holder, pref_load)
	var/datum/species/ghoul/ghoul = GLOB.species_prototypes[source_species]
	ghoul.RegisterSignal(holder, COMSIG_ATOM_ATTACKBY, TYPE_PROC_REF(/datum/species/ghoul, attach_meat), override = TRUE)

/datum/quirk/heritage/biology/ghoul/on_heritage_loss(mob/living/carbon/human/holder)
	var/datum/species/ghoul/ghoul = GLOB.species_prototypes[source_species]
	ghoul.UnregisterSignal(holder, COMSIG_ATOM_ATTACKBY)

/datum/quirk/heritage/biology/ghoul/overrides_disarm()
	return TRUE

/datum/quirk/heritage/biology/ghoul/heritage_disarm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	var/datum/species/ghoul/ghoul = GLOB.species_prototypes[source_species]
	return ghoul.disarm(user, target, attacker_style)

/datum/quirk/heritage/biology/shadekin
	name = "Shadekin Biology"
	desc = "You're a creature of the dark. You don't need to breathe and can see at night, but your colors are always dim."
	icon = FA_ICON_USER_NINJA
	source_species = /datum/species/shadekin
	organ_slots = list(ORGAN_SLOT_TONGUE, ORGAN_SLOT_EARS, ORGAN_SLOT_BRAIN, ORGAN_SLOT_EYES)
	granted_traits = list(TRAIT_WATER_BREATHING, TRAIT_SLICK_SKIN, TRAIT_NIGHT_VISION, TRAIT_NOBREATH)

/datum/quirk/heritage/biology/shadekin/on_heritage_gain(mob/living/carbon/human/holder, pref_load)
	if(pref_load)
		return
	var/datum/species/shadekin/shadekin = GLOB.species_prototypes[source_species]
	shadekin.clamp_primary_colors(holder)

/datum/quirk/heritage/biology/shadekin/heritage_supplementary_changes(mob/living/carbon/human/target, datum/preferences/preferences, visuals_only)
	var/datum/species/shadekin/shadekin = GLOB.species_prototypes[source_species]
	shadekin.clamp_primary_colors(target)

/datum/quirk/heritage/biology/rogue
	name = "Rogue Biology"
	desc = "You're an abductor offshoot. You need neither air nor food, can see other abductors' data, and have trouble with human-sized tools. Bars you from Security and Command."
	icon = FA_ICON_ATOM
	source_species = /datum/species/abductor/abductorweak
	organ_slots = list(ORGAN_SLOT_TONGUE, ORGAN_SLOT_HEART, ORGAN_SLOT_STOMACH, ORGAN_SLOT_LUNGS, ORGAN_SLOT_BRAIN)
	granted_traits = list(TRAIT_CHUNKYFINGERS_IGNORE_BATON, TRAIT_NOBREATH, TRAIT_NOHUNGER)

/datum/quirk/heritage/biology/rogue/on_heritage_gain(mob/living/carbon/human/holder, pref_load)
	var/datum/atom_hud/abductor_hud = GLOB.huds[DATA_HUD_ABDUCTOR]
	abductor_hud.show_to(holder)

/datum/quirk/heritage/biology/rogue/on_heritage_loss(mob/living/carbon/human/holder)
	var/datum/atom_hud/abductor_hud = GLOB.huds[DATA_HUD_ABDUCTOR]
	abductor_hud.hide_from(holder)

/datum/quirk/heritage/biology/hemophage
	name = "Hemophage Biology"
	desc = "A tumor has replaced your heart. You live on blood alone, and don't need to breathe or eat, but you constantly lose blood outside of the dark."
	icon = FA_ICON_SYRINGE
	source_species = /datum/species/hemophage
	organ_slots = list(ORGAN_SLOT_HEART, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH, ORGAN_SLOT_TONGUE)
	granted_traits = list(TRAIT_NOHUNGER, TRAIT_NOBREATH, TRAIT_OXYIMMUNE, TRAIT_VIRUSIMMUNE, TRAIT_DRINKS_BLOOD)
	species_vars = list("exotic_bloodtype")
	blocks_food_preferences = TRUE

/datum/quirk/heritage/biology/hemophage/on_heritage_gain(mob/living/carbon/human/holder, pref_load)
	var/datum/species/hemophage/hemophage = GLOB.species_prototypes[source_species]
	hemophage.grant_hemophage_body(holder)

/datum/quirk/heritage/biology/hemophage/on_heritage_loss(mob/living/carbon/human/holder)
	var/datum/species/hemophage/hemophage = GLOB.species_prototypes[source_species]
	hemophage.remove_hemophage_body(holder)

/datum/quirk/heritage/biology/vox_respiration
	name = "Nitrogen Breather (Vox)"
	desc = "You have a Vox's lungs. You breathe nitrogen, oxygen is poison to you, and you start the shift with the gear to survive."
	icon = FA_ICON_FEATHER
	source_species = /datum/species/vox
	counts_as_species = FALSE
	organ_slots = list(ORGAN_SLOT_LUNGS)
	species_vars = list("outfit_important_for_life", "survival_box_overrides")

/datum/quirk/heritage/biology/vox_respiration/heritage_pre_equip(datum/job/job, mob/living/carbon/human/equipping, datum/species/species, visuals_only)
	if(job?.vox_outfit)
		equipping.equipOutfit(job.vox_outfit, visuals_only)
	else
		species.give_important_for_life(equipping)

/datum/quirk/heritage/biology/vox_physiology
	name = "Vox Physiology"
	desc = "You have a Vox's cortical brain and organs. You shrug off the cold, but overheat more easily."
	icon = FA_ICON_TEMPERATURE_HALF
	source_species = /datum/species/vox
	counts_as_species = FALSE
	organ_slots = list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_HEART, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH, ORGAN_SLOT_EYES, ORGAN_SLOT_EARS)
	species_vars = list("bodytemp_heat_damage_limit", "bodytemp_cold_damage_limit")

/datum/quirk/heritage/biology/teshari
	name = "Teshari Physiology"
	desc = "You have a Teshari's sharp ears and run cool. The cold barely bothers you, but heat hurts."
	icon = FA_ICON_SNOWFLAKE
	source_species = /datum/species/teshari
	counts_as_species = FALSE
	organ_slots = list(ORGAN_SLOT_EARS)
	species_vars = list("coldmod", "heatmod", "bodytemp_normal", "bodytemp_heat_damage_limit", "bodytemp_cold_damage_limit")
