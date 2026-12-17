/datum/quirk
	/// Is this a heritage quirk?
	var/heritage_quirk = FALSE

/// Whether this character could take this quirk as the given species. Override it for quirks that need something heritage can give.
/datum/quirk/proc/can_be_taken_by(datum/preferences/preferences, datum/species/mob_species)
	return is_species_appropriate(mob_species)

/**
 * A piece of a species' biology that any custom species character can pick. Declare what it takes from `source_species`,
 * and the values are read from that species when the body is built, so changes to the species carry over automatically.
 * Applied from DNA by `resolve_from_dna()`. The quirk datum only keeps the DNA list updated.
 *
 * Two heritage quirks conflict if they claim the same organ slot or species var. See `generate_heritage_conflicts()`.
 */
/datum/quirk/heritage
	abstract_type = /datum/quirk/heritage
	value = 0
	heritage_quirk = TRUE
	icon = FA_ICON_DNA
	quirk_flags = QUIRK_HUMAN_ONLY|QUIRK_NO_RECORD
	/// The species this biology is read from.
	var/datum/species/source_species
	/// ORGAN_SLOT_X of each organ taken from the source species. An organ it doesn't have is removed.
	var/list/organ_slots
	/// Traits granted while this heritage is active.
	var/list/granted_traits
	/// Biotypes granted while this heritage is active.
	var/granted_biotypes = NONE
	/// Extra organs with no slot of their own to add to the species.
	var/list/granted_organs
	/// Names of the vars copied from the source species, such as "coldmod".
	var/list/species_vars
	/// Other quirks this one can't be taken with, on top of the automatic conflicts.
	var/list/conflicts_with
	/// If TRUE, having this quirk makes species checks like `islizard()` pass. For biology those checks actually depend on.
	var/counts_as_species = FALSE
	/// If TRUE, this biology can't use food preferences.
	var/blocks_food_preferences = FALSE

/datum/quirk/heritage/is_species_appropriate(datum/species/mob_species)
	return ispath(mob_species, /datum/species/custom)

/datum/quirk/heritage/add(client/client_source)
	refresh_holder(TRUE)

/datum/quirk/heritage/remove()
	refresh_holder(FALSE)

/// Keeps the DNA list in step with this quirk, rebuilding the body if that changed anything.
/datum/quirk/heritage/proc/refresh_holder(has_quirk)
	PRIVATE_PROC(TRUE)
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(QDELING(human_holder) || !human_holder.dna?.species?.uses_heritage)
		return
	if(human_holder.dna.set_heritage_quirk(type, has_quirk))
		human_holder.set_species(human_holder.dna.species.type)

/// Returns TRUE if this heritage gives its own blood type, like a lizard's.
/datum/quirk/heritage/proc/gives_blood_type()
	return ("exotic_bloodtype" in species_vars) && !isnull(initial(source_species.exotic_bloodtype))

/// Writes this heritage's biology onto a species instance, before it's gained.
/datum/quirk/heritage/proc/apply_to_species(datum/species/target, datum/dna/dna)
	var/datum/species/source = GLOB.species_prototypes[source_species]
	for(var/slot in organ_slots)
		target.set_mutant_organ_type_for_slot(slot, source.get_mutant_organ_type_for_slot(slot))
	if(length(granted_organs))
		target.mutant_organs = target.mutant_organs | granted_organs
	if(length(granted_traits))
		target.inherent_traits = target.inherent_traits | granted_traits
	target.inherent_biotypes |= granted_biotypes
	for(var/var_name in species_vars)
		var/value = source.vars[var_name]
		if(islist(value))
			var/list/list_value = value
			value = list_value.Copy()
		target.vars[var_name] = value
	if(counts_as_species)
		LAZYOR(target.heritage_identity_types, source_species)

/// Called after the holder has gained a species with this heritage. Undo it in `on_heritage_loss()`.
/datum/quirk/heritage/proc/on_heritage_gain(mob/living/carbon/human/holder, pref_load)
	return

/datum/quirk/heritage/proc/on_heritage_loss(mob/living/carbon/human/holder)
	return

/datum/quirk/heritage/proc/heritage_pre_equip(datum/job/job, mob/living/carbon/human/equipping, datum/species/species, visuals_only)
	return

/datum/quirk/heritage/proc/heritage_supplementary_changes(mob/living/carbon/human/target, datum/preferences/preferences, visuals_only)
	return

/// If this returns TRUE, `heritage_disarm()` replaces the holder's disarm.
/datum/quirk/heritage/proc/overrides_disarm()
	return FALSE

/datum/quirk/heritage/proc/heritage_disarm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	return

/datum/quirk/heritage/proc/get_conflict_keys()
	. = list()
	if(length(organ_slots))
		. += organ_slots
	if(length(species_vars))
		. += species_vars

/// All concrete heritage quirks, typepath => prototype.
/proc/get_heritage_quirk_prototypes()
	RETURN_TYPE(/list)
	var/static/list/prototypes
	if(isnull(prototypes))
		prototypes = list()
		for(var/quirk_type in valid_subtypesof(/datum/quirk/heritage))
			prototypes[quirk_type] = new quirk_type
	return prototypes

/// Returns TRUE if one of these preferences' heritage quirks would give this trait as the given species.
/datum/preferences/proc/has_heritage_trait(trait, datum/species/mob_species)
	if(!GLOB.species_prototypes[mob_species].uses_heritage)
		return FALSE
	var/list/prototypes = get_heritage_quirk_prototypes()
	for(var/quirk_name in all_quirks)
		var/datum/quirk/heritage/heritage = prototypes[SSquirks.quirks[quirk_name]]
		if(heritage && (trait in heritage.granted_traits))
			return TRUE
	return FALSE

/// Returns TRUE if one of these preferences' heritage quirks gives its own blood type, so the blood type choice doesn't apply.
/datum/preferences/proc/has_heritage_blood_type()
	var/list/prototypes = get_heritage_quirk_prototypes()
	for(var/quirk_name in all_quirks)
		var/datum/quirk/heritage/heritage = prototypes[SSquirks.quirks[quirk_name]]
		if(heritage?.gives_blood_type())
			return TRUE
	return FALSE

/// Builds the `GLOB.quirk_blacklist` groups for heritage quirks: one per organ slot or species var claimed by more than one.
/proc/generate_heritage_conflicts()
	var/list/quirks_by_key = list()
	var/list/groups = list()
	var/list/prototypes = get_heritage_quirk_prototypes()
	for(var/quirk_type in prototypes)
		var/datum/quirk/heritage/heritage = prototypes[quirk_type]
		for(var/key in heritage.get_conflict_keys())
			LAZYADD(quirks_by_key[key], quirk_type)
		for(var/other_quirk in heritage.conflicts_with)
			groups += list(list(quirk_type, other_quirk))

	// Anything that changes your lungs also conflicts with the quirks that replace them.
	quirks_by_key[ORGAN_SLOT_LUNGS] += list(
		/datum/quirk/adapted_lungs,
		/datum/quirk/item_quirk/breather/water_breather,
		/datum/quirk/item_quirk/breather/nitrogen_breather,
		/datum/quirk/item_quirk/breather/plasma_breather,
	)

	for(var/key in quirks_by_key)
		var/list/conflicting = quirks_by_key[key]
		if(length(conflicting) > 1)
			groups += list(conflicting)
	return groups

/**
 * Sets the organ type this species gives for the given slot. The counterpart of `get_mutant_organ_type_for_slot()`.
 * Passing null removes the organ from the species.
 */
/datum/species/proc/set_mutant_organ_type_for_slot(slot, obj/item/organ/organ_type)
	switch(slot)
		if(ORGAN_SLOT_BRAIN)
			mutantbrain = organ_type
		if(ORGAN_SLOT_HEART)
			mutantheart = organ_type
		if(ORGAN_SLOT_LUNGS)
			mutantlungs = organ_type
		if(ORGAN_SLOT_APPENDIX)
			mutantappendix = organ_type
		if(ORGAN_SLOT_EYES)
			mutanteyes = organ_type
		if(ORGAN_SLOT_EARS)
			mutantears = organ_type
		if(ORGAN_SLOT_TONGUE)
			mutanttongue = organ_type
		if(ORGAN_SLOT_LIVER)
			mutantliver = organ_type
		if(ORGAN_SLOT_STOMACH)
			mutantstomach = organ_type
		else
			// Non-standard organs. Copy before editing, the list may be shared with the species prototype.
			var/list/new_mutant_organs = LAZYCOPY(mutant_organs)
			for(var/obj/item/organ/extra_organ as anything in new_mutant_organs)
				if(initial(extra_organ.slot) == slot)
					new_mutant_organs -= extra_organ
			if(organ_type)
				new_mutant_organs += organ_type
			mutant_organs = new_mutant_organs
