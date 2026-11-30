/// The typing bubble choice that leaves it to the body, such as a synth brain's robot bubble.
#define TYPING_BUBBLE_AUTOMATIC "Automatic"
/// Beats bubbles from organs, but not ones from worn clothing like the lawyer's badge. See `code/__DEFINES/say.dm`.
#define BUBBLE_ICON_PRIORITY_PREFERENCE 1.5

/// Icon state prefixes starting with this are Nova's own bubbles, in NOVA_TYPING_BUBBLE_ICON instead of tg's talk.dmi.
#define NOVA_TYPING_BUBBLE_PREFIX "nova_"
/**
 * Nova's typing bubbles. Each needs the same four states as tg's: "[bubble]0" typing, "[bubble]1" after a question,
 * "[bubble]2" after an exclamation, and "[bubble]3" thinking. They're 64x64, with the bubble above the middle.
 */
#define NOVA_TYPING_BUBBLE_ICON 'modular_nova/modules/custom_species/icons/typing_bubbles.dmi'

/**
 * Typing bubbles a character can pick, by name => icon state prefix.
 * Role and antag bubbles are left out so they can't be faked.
 */
GLOBAL_LIST_INIT(selectable_typing_bubbles, list(
	"Default" = "default",
	"Fish" = "fish",
	"Alien" = "alien",
	"Robot" = "robot",
	"Machine" = "machine",
	"Hologram" = "holo",
	"Slime" = "slime",
	"Pink" = "nova_pink",
	"Red" = "nova_red",
	"Orange" = "nova_orange",
	"Yellow" = "nova_yellow",
	"Green" = "nova_green",
	"Teal" = "nova_teal",
	"Blue" = "nova_blue",
	"Purple" = "nova_purple",
	"Heart" = "nova_heart",
	"Star" = "nova_star",
))

/// The icon file holding a typing bubble's states: Nova's for "nova_" bubbles, otherwise tg's.
/proc/get_bubble_icon_file(bubble_icon)
	if(findtext(bubble_icon, NOVA_TYPING_BUBBLE_PREFIX) == 1)
		return NOVA_TYPING_BUBBLE_ICON
	return 'icons/mob/effects/talk.dmi'

/// The bubble shown over a character while they type. Drawn by the Body Builder's Heritage tab.
/datum/preference/choiced/typing_bubble
	category = PREFERENCE_CATEGORY_MANUALLY_RENDERED
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "typing_bubble"
	should_generate_icons = TRUE
	can_randomize = FALSE

/datum/preference/choiced/typing_bubble/init_possible_values()
	return list(TYPING_BUBBLE_AUTOMATIC) + assoc_to_keys(GLOB.selectable_typing_bubbles)

/datum/preference/choiced/typing_bubble/create_default_value()
	return TYPING_BUBBLE_AUTOMATIC

/datum/preference/choiced/typing_bubble/icon_for(value)
	// The bubbles are 12-20 pixels across, above the middle of a 64x64 frame. Crop around them and double the size,
	// which puts them in the "preferences48x48" spritesheet.
	var/bubble_icon = GLOB.selectable_typing_bubbles[value] || "default"
	var/datum/universal_icon/bubble = uni_icon(get_bubble_icon_file(bubble_icon), "[bubble_icon]0")
	bubble.crop(16, 16, 39, 39)
	bubble.scale(48, 48)
	return bubble

/datum/preference/choiced/typing_bubble/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	var/datum/component/typing_bubble_preference/picked = target.GetComponent(/datum/component/typing_bubble_preference)
	var/bubble_icon = GLOB.selectable_typing_bubbles[value]
	if(isnull(bubble_icon))
		qdel(picked)
	else if(picked)
		picked.set_bubble_icon(bubble_icon)
	else
		target.AddComponent(/datum/component/typing_bubble_preference, bubble_icon)

/// Like `/datum/component/bubble_icon_override`, but for the player's chosen bubble.
/datum/component/typing_bubble_preference
	/// Icon state prefix.
	var/bubble_icon

/datum/component/typing_bubble_preference/Initialize(bubble_icon)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	src.bubble_icon = bubble_icon

/datum/component/typing_bubble_preference/RegisterWithParent()
	RegisterSignal(parent, COMSIG_GET_BUBBLE_ICON, PROC_REF(return_bubble_icon))
	refresh_bubble_icon()

/datum/component/typing_bubble_preference/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_GET_BUBBLE_ICON)
	refresh_bubble_icon()

/datum/component/typing_bubble_preference/proc/set_bubble_icon(new_bubble_icon)
	bubble_icon = new_bubble_icon
	refresh_bubble_icon()

/// Asks every bubble source on the mob again, like `/datum/component/bubble_icon_override/proc/get_bubble_icon()`.
/datum/component/typing_bubble_preference/proc/refresh_bubble_icon()
	var/mob/living/living_parent = parent
	if(QDELETED(living_parent))
		return
	var/list/holder = list(null)
	SEND_SIGNAL(living_parent, COMSIG_GET_BUBBLE_ICON, holder)
	living_parent.bubble_icon = holder[1] || initial(living_parent.bubble_icon)

/datum/component/typing_bubble_preference/proc/return_bubble_icon(datum/source, list/holder)
	SIGNAL_HANDLER
	var/enemy_priority = holder[holder[1]]
	if(enemy_priority < BUBBLE_ICON_PRIORITY_PREFERENCE)
		holder[1] = bubble_icon
		holder[bubble_icon] = BUBBLE_ICON_PRIORITY_PREFERENCE

#undef TYPING_BUBBLE_AUTOMATIC
#undef BUBBLE_ICON_PRIORITY_PREFERENCE
#undef NOVA_TYPING_BUBBLE_PREFIX
#undef NOVA_TYPING_BUBBLE_ICON
