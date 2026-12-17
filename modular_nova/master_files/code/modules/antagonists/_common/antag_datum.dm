/datum/antagonist
	/// Should this antagonist be allowed to view exploitable information?
	var/view_exploitables = FALSE
	/// the list of recipes that an antag will learn/unlearn on gain/loss
	var/list/antag_recipes = list()

/datum/antagonist/on_gain()
	. = ..()
	for(var/recipe_datum in antag_recipes)
		owner.teach_crafting_recipe(recipe_datum)

/datum/antagonist/on_removal()
	. = ..()
	for(var/recipe_datum in antag_recipes)
		owner.forget_crafting_recipe(recipe_datum)

// Admin antag reassignment picks a random player, so it must respect the same opt-out and ban as dynamic's is_valid_candidate()
/datum/antagonist/is_valid_reassign_target(mob/living/player)
	if(!player.client?.prefs.read_preference(/datum/preference/toggle/be_antag))
		return FALSE
	if(is_banned_from(player.ckey, BAN_ANTAGONIST))
		return FALSE
	return ..()

/datum/antagonist/ashwalker
	antag_recipes = list(
		/datum/crafting_recipe/bonesword,
		/datum/crafting_recipe/ash_recipe/macahuitl,
		/datum/crafting_recipe/boneaxe,
		/datum/crafting_recipe/bonespear,
		/datum/crafting_recipe/bonedagger,
		/datum/crafting_recipe/ash_recipe/ash_headdress,
		/datum/crafting_recipe/ash_recipe/ash_headdress/winged,
		/datum/crafting_recipe/ash_recipe/ash_robes,
		/datum/crafting_recipe/ash_recipe/ash_plates,
		/datum/crafting_recipe/ash_recipe/ash_plates/decorated,
	)

/datum/antagonist/heretic
	view_exploitables = TRUE

/datum/antagonist/changeling
	view_exploitables = TRUE

/datum/antagonist/obsessed
	view_exploitables = TRUE

/datum/antagonist/ninja
	view_exploitables = TRUE

/datum/antagonist/wizard
	view_exploitables = TRUE

/datum/antagonist/brother
	view_exploitables = TRUE

/datum/antagonist/malf_ai
	view_exploitables = TRUE

/datum/antagonist/revenant
	view_exploitables = TRUE

/datum/antagonist/traitor
	view_exploitables = TRUE
	give_objectives = FALSE

/datum/antagonist/nightmare
	view_exploitables = TRUE

/datum/antagonist/pirate
	view_exploitables = TRUE // pirates are flexible antags, not strictly bound by their objective. i could see this working

/datum/antagonist/rev/head
	view_exploitables = TRUE // heads only. while all revs having exploitables would be fine, i feel this would complement the "leaders leading the masses" stuff rev naturally makes

/*/datum/antagonist/cortical_borer // come back to borer when it's not as new
	view_exploitables = TRUE */

/datum/antagonist/cult // cult is adminbus only... im not sure about this but im doing it anyway
	view_exploitables = TRUE

/*/datum/antagonist/abductor // maybe?
	view_exploitables = TRUE */

