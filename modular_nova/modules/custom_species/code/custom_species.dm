/// Enables the custom species and the Body Builder tab in character preferences.
/datum/config_entry/flag/custom_species_enabled
	default = FALSE

/// Species that character setup can load. Custom stays in even when disabled, so saved characters don't become human.
/proc/get_character_setup_species()
	RETURN_TYPE(/list)
	return (get_selectable_species() + get_customizable_races()) | list(SPECIES_CUSTOM)

/// The limb style used when a custom species mob has none set, or its style no longer exists.
#define CUSTOM_LIMB_DEFAULT_STYLE "Human"

/// Called by `set_species()` before `on_species_gain()`, once the DNA features are final.
/datum/species/proc/resolve_from_dna(datum/dna/dna)
	return

/// Puts this species' limb list back to what it should be, after something temporarily changed it.
/datum/species/proc/reset_bodypart_overrides(mob/living/carbon/target)
	bodypart_overrides = GLOB.species_prototypes[type].bodypart_overrides.Copy()

/// Species with limbs chosen through DNA features.
/datum/species/custom
	name = "Custom"
	id = SPECIES_CUSTOM
	inherent_traits = list(
		TRAIT_ADVANCEDTOOLUSER,
		TRAIT_CAN_STRIP,
		TRAIT_LITERATE,
		TRAIT_MUTANT_COLORS,
		TRAIT_USES_SKINTONES,
	)
	inherent_biotypes = MOB_ORGANIC|MOB_HUMANOID
	changesource_flags = MIRROR_BADMIN
	payday_modifier = 1.0
	examine_limb_id = SPECIES_HUMAN
	uses_heritage = TRUE
	/// The prototypes of the heritage quirks this instance was built with.
	var/list/resolved_heritage = list()

/datum/species/custom/check_roundstart_eligible()
	return CONFIG_GET(flag/custom_species_enabled)

/// Every mutant part any preset can use. The rarer ones are features, so they don't get added to every character by default.
/datum/species/custom/get_default_mutant_bodyparts()
	return list(
		FEATURE_TAIL = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE),
		FEATURE_SNOUT = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE),
		FEATURE_EARS = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE),
		FEATURE_LEGS = MUTPART_BLUEPRINT(NORMAL_LEGS, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_WINGS = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE),
		FEATURE_TAUR = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE),
		FEATURE_HORNS = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE),
		FEATURE_FRILLS = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_SPINES = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_FLUFF = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_HEAD_ACCESSORY = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_NECK_ACCESSORY = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_MARKING_GENERIC = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_MOTH_ANTENNAE = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_MOTH_MARKINGS = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_POD_HAIR = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_SKRELL_HAIR = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_XENODORSAL = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
		FEATURE_XENOHEAD = MUTPART_BLUEPRINT(SPRITE_ACCESSORY_NONE, is_randomizable = FALSE, is_feature = TRUE),
	)

/// Instances take on their heritage's name, so the feature list always comes from the prototype.
/datum/species/custom/get_features()
	var/datum/species/custom/prototype = GLOB.species_prototypes[type]
	if(src != prototype)
		return prototype.get_features()
	return ..()

/datum/species/custom/get_species_description()
	return "Build your character part by part, choosing each limb and the traits of your heritage."

/datum/species/custom/get_species_lore()
	return list("Make sure you fill out your own custom species lore!")

/datum/species/custom/resolve_from_dna(datum/dna/dna)
	// sync_bodypart_overrides() handles digitigrade legs
	digitigrade_customization = DIGITIGRADE_NEVER
	sync_bodypart_overrides(dna)

	var/datum/species_preset/preset = dna.get_heritage()
	preset?.apply_identity(src)
	var/list/heritage_quirks = dna.get_heritage_quirks()
	resolved_heritage = heritage_quirks.Copy()
	for(var/datum/quirk/heritage/heritage as anything in resolved_heritage)
		heritage.apply_to_species(src, dna)

	if(dna.features[FEATURE_CUSTOM_MUTANT_SKIN])
		inherent_traits = inherent_traits - TRAIT_USES_SKINTONES

/datum/species/custom/reset_bodypart_overrides(mob/living/carbon/target)
	sync_bodypart_overrides(target.dna)

/datum/species/custom/on_species_gain(mob/living/carbon/human/human_who_gained_species, datum/species/old_species, pref_load, regenerate_icons = TRUE, replace_missing = TRUE)
	// replace_body() doesn't run when the species type is the same
	if(old_species.type == type)
		reconcile_limbs(human_who_gained_species)
	swap_inert_mutation(human_who_gained_species)
	. = ..()
	var/datum/species_preset/preset = human_who_gained_species.dna.get_heritage()
	preset?.on_species_gain(human_who_gained_species)
	for(var/datum/quirk/heritage/heritage as anything in resolved_heritage)
		heritage.on_heritage_gain(human_who_gained_species, pref_load)

/datum/species/custom/on_species_loss(mob/living/carbon/human/human, datum/species/new_species, pref_load)
	for(var/datum/quirk/heritage/heritage as anything in resolved_heritage)
		heritage.on_heritage_loss(human)
	return ..()

/datum/species/custom/pre_equip_species_outfit(datum/job/job, mob/living/carbon/human/equipping, visuals_only = FALSE)
	. = ..()
	for(var/datum/quirk/heritage/heritage as anything in resolved_heritage)
		heritage.heritage_pre_equip(job, equipping, src, visuals_only)

/datum/species/custom/allows_food_preferences()
	for(var/datum/quirk/heritage/heritage as anything in resolved_heritage)
		if(heritage.blocks_food_preferences)
			return FALSE
	return ..()

/datum/species/custom/apply_supplementary_body_changes(mob/living/carbon/human/target, datum/preferences/preferences, visuals_only = FALSE)
	. = ..()
	for(var/datum/quirk/heritage/heritage as anything in resolved_heritage)
		heritage.heritage_supplementary_changes(target, preferences, visuals_only)

/datum/species/custom/disarm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	for(var/datum/quirk/heritage/heritage as anything in resolved_heritage)
		if(heritage.overrides_disarm())
			return heritage.heritage_disarm(user, target, attacker_style)
	return ..()

/// Swaps in the heritage's inert mutation, since the old species' loss already added the default one.
/datum/species/custom/proc/swap_inert_mutation(mob/living/carbon/human/target)
	var/default_mutation = initial(inert_mutation)
	var/datum/dna/dna = target.dna
	if(inert_mutation == default_mutation || !LAZYLEN(dna.mutation_index) || !(default_mutation in dna.mutation_index))
		return
	dna.remove_mutation(default_mutation, MUTATION_SOURCE_ACTIVATED)
	var/location = dna.mutation_index.Find(default_mutation)
	dna.mutation_index[location] = inert_mutation
	dna.default_mutation_genes[location] = dna.mutation_index[location]
	dna.mutation_index[inert_mutation] = create_sequence(inert_mutation)
	dna.default_mutation_genes[inert_mutation] = dna.mutation_index[inert_mutation]

/datum/species/custom/replace_body(mob/living/carbon/target, datum/species/new_species, datum/species/old_species)
	new_species ||= target.dna.species
	// The digitigrade preference calls this before the limb preferences are applied. set_species() sorts it out right after.
	if(old_species == src && isnull(target.dna.features[FEATURE_CUSTOM_LIMB(BODY_ZONE_CHEST)]))
		return
	if(new_species == src)
		sync_bodypart_overrides(target.dna)
	return ..()

/// Writes the limbs chosen in the DNA onto this species instance, which is where all limb code reads them from.
/datum/species/custom/proc/sync_bodypart_overrides(datum/dna/dna)
	var/digitigrade = dna.features[FEATURE_LEGS] == DIGITIGRADE_LEGS
	var/datum/species/prototype = GLOB.species_prototypes[type]
	for(var/zone in prototype.bodypart_overrides)
		var/obj/item/bodypart/limb_type = get_custom_limb_type(zone, dna.features[FEATURE_CUSTOM_LIMB(zone)], digitigrade)
		limb_type ||= get_custom_limb_type(zone, CUSTOM_LIMB_DEFAULT_STYLE, digitigrade)
		bodypart_overrides[zone] = limb_type || prototype.bodypart_overrides[zone]

/// Swaps only the limbs that differ from the plan, keeping their damage. Missing limbs stay missing.
/datum/species/custom/proc/reconcile_limbs(mob/living/carbon/target)
	for(var/obj/item/bodypart/old_part as anything in target.get_bodyparts())
		if((old_part.change_exempt_flags & BP_BLOCK_CHANGE_SPECIES) || (old_part.bodypart_flags & BODYPART_IMPLANTED))
			continue
		var/obj/item/bodypart/new_type = bodypart_overrides[old_part.body_zone]
		if(isnull(new_type) || old_part.type == new_type)
			continue
		var/obj/item/bodypart/new_part = new new_type()
		if(!new_part.replace_limb(target))
			qdel(new_part)
			continue
		new_part.update_limb(is_creating = TRUE)
		new_part.set_initial_damage(old_part.brute_dam, old_part.burn_dam)
		qdel(old_part)

#undef CUSTOM_LIMB_DEFAULT_STYLE
