/// Examine Panel headshot
#define EXAMINE_DNA_HEADSHOT "headshot"
/// Examine Panel flavor text
#define EXAMINE_DNA_FLAVOR_TEXT "flavor_text"
/// Examine Panel NSFW flavor text—requires you to click a tab to see
#define EXAMINE_DNA_FLAVOR_TEXT_NSFW "flavor_text_nsfw"
/// Examine Panel OOC notes
#define EXAMINE_DNA_OOC_NOTES "ooc_notes"
/// Examine Panel NSFW ooc notes—requires you to click a tab to see
#define EXAMINE_DNA_OOC_NOTES_NSFW "ooc_notes_nsfw"

/// Examine text when a person has low arousal
#define ERP_FLAVOR_DNA_LOW_AROUSAL "erp_low_arousal_text"
/// Examine text when a person has medium arousal
#define ERP_FLAVOR_DNA_MEDIUM_AROUSAL "erp_medium_arousal_text"
/// Examine text when a person has high arousal
#define ERP_FLAVOR_DNA_HIGH_AROUSAL "erp_high_arousal_text"
/// Flavor text when licking someone
#define ERP_FLAVOR_DNA_TASTE "erp_taste"
/// Flavor text when smelling someone
#define ERP_FLAVOR_DNA_SCENT "erp_scent"

//We start from 30 to not interfere with TG species defines, should they add more
/// We're using all three mutcolor features for our skin coloration
#define MUTCOLOR_MATRIXED	30
#define MUTCOLORS2			31
#define MUTCOLORS3			32
// Defines for whether an accessory should have one or three colors to choose for
#define USE_ONE_COLOR		31
#define USE_MATRIXED_COLORS	32

//Defines for processing reagents, for synths, IPC's and Vox
#define PROCESS_ORGANIC 1		//Only processes reagents with "ORGANIC" or "ORGANIC | SYNTHETIC"
#define PROCESS_SYNTHETIC 2		//Only processes reagents with "SYNTHETIC" or "ORGANIC | SYNTHETIC"

#define REAGENT_ORGANIC 1
#define REAGENT_SYNTHETIC 2

//Some defines for sprite accessories
// Which color source we're using when the accessory is added
#define DEFAULT_PRIMARY		1
#define DEFAULT_SECONDARY	2
#define DEFAULT_TERTIARY	3
#define DEFAULT_MATRIXED	4 //uses all three colors for a matrix
#define DEFAULT_SKIN_OR_PRIMARY	5 //Uses skin tone color if the character uses one, otherwise primary

// Defines for extra bits of accessories
#define COLOR_SRC_PRIMARY	1
#define COLOR_SRC_SECONDARY	2
#define COLOR_SRC_TERTIARY	3
#define COLOR_SRC_MATRIXED	4

// Defines for markings indexes
#define MARKING_INDEX_COLOR 1
#define MARKING_INDEX_EMISSIVE 2

//The color list that is passed to color matrixed things when a person is husked
#define HUSK_COLOR_LIST list(list(0.64, 0.64, 0.64, 0), list(0.64, 0.64, 0.64, 0), list(0.64, 0.64, 0.64, 0), list(0, 0, 0, 1))

/// Organ slot external
#define ORGAN_SLOT_EXTERNAL_CAP "cap"
#define ORGAN_SLOT_EXTERNAL_EARS "ears_external"
#define ORGAN_SLOT_EXTERNAL_FLUFF "fluff"
#define ORGAN_SLOT_EXTERNAL_HEAD_ACCESSORY "head_accessory"
#define ORGAN_SLOT_EXTERNAL_MOTH_MARKINGS FEATURE_MOTH_MARKINGS
#define ORGAN_SLOT_EXTERNAL_NECK_ACCESSORY "neck_accessory"
#define ORGAN_SLOT_EXTERNAL_SKRELL_HAIR FEATURE_SKRELL_HAIR
#define ORGAN_SLOT_EXTERNAL_SYNTH_ANTENNA "synth_antenna"
#define ORGAN_SLOT_EXTERNAL_SYNTH_SCREEN "synth_screen"
#define ORGAN_SLOT_EXTERNAL_TAUR FEATURE_TAUR
#define ORGAN_SLOT_EXTERNAL_XENODORSAL FEATURE_XENODORSAL
#define ORGAN_SLOT_EXTERNAL_XENOHEAD FEATURE_XENOHEAD

//Defines for an accessory to be randomed
#define ACC_RANDOM		"random"

#define MAXIMUM_MARKINGS_PER_LIMB 3

#define BODY_SIZE_NORMAL 1.00
#define BODY_SIZE_MAX 1.5
#define BODY_SIZE_MIN 0.8

//In inches
#define PENIS_MIN_GIRTH PENIS_MIN_LENGTH
#define PENIS_MAX_GIRTH 35
/// for non oversized mobs with a 'normal' body size
#define PENIS_MAX_GIRTH_NORMAL_SIZED 15
#define PENIS_DEFAULT_GIRTH 5 // a lil big but not by much
#define PENIS_MIN_LENGTH 1
#define PENIS_MAX_LENGTH 86
#define PENIS_DEFAULT_LENGTH 6 //still a lil long but not insane

#define TESTICLES_MIN_SIZE 0
#define TESTICLES_MAX_SIZE 8

/// Used for making species blueprint singletons for GLOB.default_mutant_bodyparts
#define MUTPART_BLUEPRINT new /datum/mutant_bodypart/species_blueprint

#define FEATURE_MUTANT_COLOR_TWO "mcolor2"
#define FEATURE_MUTANT_COLOR_THREE "mcolor3"
#define FEATURE_MARKING_GENERIC "body_markings"
#define FEATURE_TAIL "tail"
#define FEATURE_TAUR "taur"
#define FEATURE_SKIN_COLOR "skin_color"
#define FEATURE_XENODORSAL "xenodorsal"
#define FEATURE_XENOHEAD "xenohead"
#define FEATURE_SKRELL_HAIR "skrell_hair"
#define FEATURE_FLUFF "fluff"
#define FEATURE_HEAD_ACCESSORY "head_acc"
#define FEATURE_NECK_ACCESSORY "neck_acc"
#define FEATURE_GHOUL_COLOR "ghoulcolor"
#define FEATURE_WINGS_FUNCTIONAL "wings_functional"
/// The id of the `/datum/species_preset` this mob's heritage is. Only meaningful for species with `uses_heritage`.
#define FEATURE_HERITAGE "heritage"
/// The heritage quirk typepaths of a custom species mob, as text separated by semicolons. Text because `copy_dna()` only shallow copies features.
#define FEATURE_HERITAGE_QUIRKS "heritage_quirks"
/// The limb style a custom species mob has in the given body zone. One flat key per zone, because `copy_dna()` only shallow copies features.
#define FEATURE_CUSTOM_LIMB(zone) "custom_limb_[zone]"
/// TRUE if a custom species mob colors its skin with mutant colors instead of a skin tone.
#define FEATURE_CUSTOM_MUTANT_SKIN "custom_mutant_skin"

// Synth parts
#define FEATURE_SYNTH_ANTENNA "ipc_antenna"
#define FEATURE_SYNTH_SCREEN "ipc_screen"
#define FEATURE_SYNTH_CHASSIS "synth_chassis"
#define FEATURE_SYNTH_HEAD "synth_head"
#define FEATURE_SYNTH_HAIR "synth_hair"

// Genitals
#define FEATURE_PENIS "penis"
#define FEATURE_SHEATH "sheath"
#define FEATURE_WOMB "womb"
#define FEATURE_VAGINA "vagina"
#define FEATURE_TESTICLES "testicles"
#define FEATURE_BREASTS "breasts"
#define FEATURE_ANUS "anus"
#define FEATURE_BUTT "butt"


#define MANDATORY_FEATURE_LIST list(\
	FEATURE_MUTANT_COLOR = "#FFFFBB",\
	FEATURE_MUTANT_COLOR_TWO = "#FFFFBB",\
	FEATURE_MUTANT_COLOR_THREE = "#FFFFBB",\
	FEATURE_SKIN_COLOR = "#FFEEDD",\
	EXAMINE_DNA_FLAVOR_TEXT = "",\
	"breasts_size" = 1,\
	"breasts_lactation" = FALSE,\
	"penis_size" = 13,\
	"penis_girth" = 9,\
	"penis_taur_mode" = TRUE,\
	"penis_sheath" = SPRITE_ACCESSORY_NONE,\
	"balls_size" = 1,\
	"body_size" = BODY_SIZE_NORMAL,\
	"custom_species" = null,\
	"penis_uses_skintones" = TRUE,\
	"penis_uses_skincolor" = TRUE,\
	"testicles_uses_skintones" = TRUE,\
	"testicles_uses_skincolor" = TRUE,\
	"vagina_uses_skintones" = TRUE,\
	"vagina_uses_skincolor" = TRUE,\
	"breasts_uses_skintones" = TRUE,\
	"breasts_uses_skincolor" = TRUE,\
	"butt_size" = 1,\
	"butt_uses_skintones" = TRUE,\
	"butt_uses_skincolor" = TRUE,\
)

#define AROUSAL_CANT 0
#define AROUSAL_NONE 1
#define AROUSAL_PARTIAL 2
#define AROUSAL_FULL 3

//Species IDs. If you wanna look at tg's species ID defines, go look in the *other* DNA.dm file
#define SPECIES_AKULA "akula"
#define SPECIES_AQUATIC "aquatic"
#define SPECIES_CUSTOM "custom"
#define SPECIES_DWARF "dwarf"
#define SPECIES_HUMANOID "humanoid"
#define SPECIES_INSECT "insect"
#define SPECIES_MAMMAL "mammal"
#define SPECIES_PODPERSON_WEAK "podweak"
#define SPECIES_SYNTH "synth"
#define SPECIES_SLIMESTART "slimeperson"	//There's already SPECIES_SLIMEPERSON in tg
#define SPECIES_SKRELL "skrell"
#define SPECIES_TAJARAN "tajaran"
#define SPECIES_UNATHI "unathi"
#define SPECIES_VOX "vox"
#define SPECIES_VOX_PRIMALIS "vox_primalis"
#define SPECIES_VULP "vulpkanin"
#define SPECIES_XENO "xeno"
#define SPECIES_GHOUL "ghoul"
#define SPECIES_TESHARI "teshari"
#define SPECIES_HEMOPHAGE "hemophage"
#define SPECIES_FELINE_PRIMITIVE "primitive_felinid"
#define SPECIES_ABDUCTORWEAK "abductorweak"
#define SPECIES_GOLEMWEAK "golemweak"
#define SPECIES_KOBOLD "kobold"
#define SPECIES_KOBOLD_PRIMITIVE "lizard_monkey"
#define SPECIES_RAMATAE "ramatan"
#define SPECIES_SHADEKIN "shadekin"
#define SPECIES_INSECTOID "insectoid"
#define SPECIES_HOLOSYNTH "holosynth"

#define SPECIES_MUTANT "mutant"
#define SPECIES_MUTANT_INFECTIOUS "infectious_mutant"
#define SPECIES_MUTANT_SLOW "slow_mutant"
#define SPECIES_MUTANT_FAST "fast_mutant"

// Leaving this here because it's used for bodyparts, like SPECIES_X are, but since taurs aren't a species... Named it LIMBS instead.
#define LIMBS_TAUR "taur"
#define LIMBS_HARPY "harpy"
