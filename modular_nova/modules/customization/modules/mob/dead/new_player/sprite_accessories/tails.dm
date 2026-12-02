/datum/sprite_accessory/tails
	key = FEATURE_TAIL
	organ_type = /obj/item/organ/tail
	icon = 'modular_nova/master_files/icons/mob/sprite_accessory/tails.dmi'
	flags_custom_mod_icon = MOD_ACCESSORY_CHESTPLATE
	/// Can we use this tail for the fluffy tail turf emote?
	var/fluffy = FALSE

/datum/sprite_accessory/tails/is_hidden(mob/living/carbon/human/wearer, datum/bodypart_overlay/mutant/bodypart_overlay)
	. = ..()
	if(.)
		return

	// Emote exception
	if(wearer.owned_turf?.name == "tail")
		return TRUE

	if(wearer.obscured_slots & HIDETAIL_NOVA)
		return TRUE

/datum/sprite_accessory/tails/none
	name = SPRITE_ACCESSORY_NONE
	icon_state = "none"
	recommended_species = list(
		SPECIES_SYNTH = 1,
		SPECIES_MAMMAL = 1,
		SPECIES_HUMAN = 1,
		SPECIES_HUMANOID = 1,
		SPECIES_GHOUL = 1,
	)
	color_src = null
	factual = FALSE
	natural_spawn = FALSE

/datum/sprite_accessory/tails/lizard
	icon = 'modular_nova/master_files/icons/mob/sprite_accessory/tails.dmi'
	recommended_species = list(
		SPECIES_LIZARD = 1,
		SPECIES_LIZARD_ASH = 1,
		SPECIES_MAMMAL = 1,
		SPECIES_UNATHI = 1,
		SPECIES_LIZARD_SILVER = 1,
		SPECIES_KOBOLD = 1,
		SPECIES_LIZARD = 1,
	)
	organ_type = /obj/item/organ/tail/lizard

/datum/sprite_accessory/tails/lizard/short/twotone
	name = "Short (Two-Tone)"
	icon_state = "short2tone"
	color_src = USE_MATRIXED_COLORS

/datum/sprite_accessory/tails/human
	recommended_species = list(
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_FELINE = 1,
		SPECIES_MAMMAL = 1,
		SPECIES_GHOUL = 1,
	)
	organ_type = /obj/item/organ/tail/cat

/datum/sprite_accessory/tails/felinid/cat
	icon = 'modular_nova/master_files/icons/mob/sprite_accessory/tails.dmi'
	icon_state = "cat"
	color_src = USE_ONE_COLOR
	recommended_species = list(
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_FELINE = 1,
		SPECIES_MAMMAL = 1,
		SPECIES_GHOUL = 1,
	)
	organ_type = /obj/item/organ/tail/cat

/datum/sprite_accessory/tails/human/monkey_colorable
	name = "Monkey Colorable"
	icon = 'modular_nova/master_files/icons/mob/sprite_accessory/tails.dmi'
	icon_state = "monkey_colorable"
	recommended_species = list(
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_FELINE = 1,
		SPECIES_MAMMAL = 1,
		SPECIES_MONKEY = 1,
		SPECIES_GHOUL = 1,
	)
	color_src = USE_ONE_COLOR
	organ_type = /obj/item/organ/tail/monkey

/datum/sprite_accessory/tails/monkey/default
	icon = 'modular_nova/master_files/icons/mob/sprite_accessory/tails.dmi'
	icon_state = "monkey"
	recommended_species = list(
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_FELINE = 1,
		SPECIES_MAMMAL = 1,
		SPECIES_MONKEY = 1,
		SPECIES_GHOUL = 1,
	)
	organ_type = /obj/item/organ/tail/monkey

/datum/sprite_accessory/tails/mammal
	icon_state = "none"
	recommended_species = list(
		SPECIES_MAMMAL = 1,
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_HUMANOID = 1,
		SPECIES_GHOUL = 1,
	)
	organ_type = /obj/item/organ/tail/fluffy/no_wag
	color_src = USE_MATRIXED_COLORS

/datum/sprite_accessory/tails/mammal/wagging
	organ_type = /obj/item/organ/tail/fluffy
	flags_for_organ = SPRITE_ACCESSORY_WAG_ABLE

/datum/sprite_accessory/tails/mammal/wagging/akula
	recommended_species = list(
		SPECIES_MAMMAL = 1,
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_AKULA = 1,
		SPECIES_AQUATIC = 1,
		SPECIES_HUMANOID = 1,
		SPECIES_GHOUL = 1,
	)

/datum/sprite_accessory/tails/mammal/wagging/tajaran
	recommended_species = list(
		SPECIES_MAMMAL = 1,
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_TAJARAN = 1,
		SPECIES_HUMANOID = 1,
		SPECIES_GHOUL = 1,
	)

/datum/sprite_accessory/tails/mammal/teshari
	recommended_species = list(SPECIES_TESHARI = 1)

/datum/sprite_accessory/tails/mammal/wagging/vulpkanin
	recommended_species = list(
		SPECIES_MAMMAL = 1,
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_VULP = 1,
		SPECIES_HUMANOID = 1,
		SPECIES_GHOUL = 1,
	)

/datum/sprite_accessory/tails/mammal/wagging/big
	icon = 'modular_nova/master_files/icons/mob/sprite_accessory/tails_big.dmi'
	dimension_x = 64
	center = TRUE

/datum/sprite_accessory/tails/mammal/wagging/avian
	name = "Avian"
	icon_state = "avian1"

/datum/sprite_accessory/tails/mammal/wagging/avian/alt
	name = "Avian (Alt)"
	icon_state = "avian2"

/datum/sprite_accessory/tails/mammal/wagging/axolotl
	name = "Axolotl"
	icon_state = "axolotl"

/datum/sprite_accessory/tails/mammal/wagging/bat_long
	name = "Bat (Long)"
	icon_state = "batl"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/bat_short
	name = "Bat (Short)"
	icon_state = "bats"

/datum/sprite_accessory/tails/mammal/wagging/cable
	name = "Cable"
	icon_state = "cable"

/datum/sprite_accessory/tails/mammal/wagging/bee
	name = "Bee"
	icon_state = "bee"

/datum/sprite_accessory/tails/mammal/wagging/queenbee
	name = "Queen Bee"
	icon_state = "queenbee"

/datum/sprite_accessory/tails/mammal/wagging/tajaran/cat_big
	name = "Cat (Big)"
	icon_state = "catbig"
	color_src = USE_ONE_COLOR

/datum/sprite_accessory/tails/mammal/wagging/cat_double
	name = "Cat (Double)"
	icon_state = "twocat"

/datum/sprite_accessory/tails/mammal/wagging/cat_triple
	name = "Cat (Triple)"
	icon_state = "threecat"

/datum/sprite_accessory/tails/mammal/wagging/corvid
	name = "Corvid"
	icon_state = "crow"

/datum/sprite_accessory/tails/mammal/wagging/cow
	name = "Cow"
	icon_state = "cow"

/datum/sprite_accessory/tails/mammal/wagging/data_shark
	name = "Data shark"
	icon_state = "datashark"

/datum/sprite_accessory/tails/mammal/deer
	name = "Deer"
	icon_state = "deer"

/datum/sprite_accessory/tails/mammal/wagging/deer_two
	name = "Deer II"
	icon_state = "deer_two"
	color_src = USE_ONE_COLOR

/datum/sprite_accessory/tails/mammal/wagging/eevee
	name = "Eevee"
	icon_state = "eevee"

/datum/sprite_accessory/tails/mammal/wagging/fennec
	name = "Fennec"
	icon_state = "fennec"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/vulpkanin/fox
	name = "Fox"
	icon_state = "fox"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/vulpkanin/fox/alt_1
	name = "Fox (Alt 1)"
	icon_state = "fox2"

/datum/sprite_accessory/tails/mammal/wagging/vulpkanin/fox/alt_2
	name = "Fox (Alt 2)"
	icon_state = "fox3"

/datum/sprite_accessory/tails/mammal/wagging/vulpkanin/fox/ann
	name = "Fox (Alt 3)"
	icon_state = "foxann"

/datum/sprite_accessory/tails/mammal/wagging/guilmon
	name = "Guilmon"
	icon_state = "guilmon"

/datum/sprite_accessory/tails/mammal/wagging/hawk
	name = "Hawk"
	icon_state = "hawk"

/datum/sprite_accessory/tails/mammal/wagging/horse
	name = "Horse"
	icon_state = "horse"
	color_src = USE_ONE_COLOR
	default_color = DEFAULT_PRIMARY

/datum/sprite_accessory/tails/mammal/wagging/husky
	name = "Husky"
	icon_state = "husky"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/insect
	name = "Insect"
	icon_state = "insect"

/datum/sprite_accessory/tails/mammal/wagging/queeninsect
	name = "Queen Insect"
	icon_state = "queeninsect"

/datum/sprite_accessory/tails/mammal/insectoid
	name = "Insectoid"
	icon_state = "insectoid"
	color_src = USE_ONE_COLOR
	default_color = DEFAULT_PRIMARY

/datum/sprite_accessory/tails/mammal/wagging/kangaroo
	name = "Kangaroo"
	icon_state = "kangaroo"

/*
*	KITSUNE
*/

/datum/sprite_accessory/tails/mammal/wagging/kitsune
	name = "Kitsune"
	icon_state = "kitsune"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/lunasune
	name = "Kitsune (Lunasune)"
	icon_state = "lunasune"
	color_src = USE_ONE_COLOR

/datum/sprite_accessory/tails/mammal/wagging/kitsune/sabresune
	name = "Kitsune (Sabresune)"
	icon_state = "sabresune"

/datum/sprite_accessory/tails/mammal/wagging/kitsune/septuple
	name = "Kitsune (Septuple)"
	icon_state = "sevenkitsune"

/datum/sprite_accessory/tails/mammal/wagging/kitsune/tamamo
	name = "Kitsune (Tamamo)"
	icon_state = "9sune"

/datum/sprite_accessory/tails/mammal/wagging/kitsune/ann
	name = "Kitsune (Ann)"
	icon_state = "kitsuann"

/datum/sprite_accessory/tails/mammal/wagging/lab
	name = "Labrador"
	icon_state = "lab"

/datum/sprite_accessory/tails/mammal/wagging/leopard
	name = "Leopard"
	icon_state = "leopard"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/murid
	name = "Murid"
	icon_state = "murid"

/datum/sprite_accessory/tails/mammal/wagging/murid_two
	name = "Murid II"
	icon_state = "murid_two"

/datum/sprite_accessory/tails/mammal/wagging/orca
	name = "Orca"
	icon_state = "orca"

/datum/sprite_accessory/tails/mammal/wagging/otie
	name = "Otusian"
	icon_state = "otie"

/datum/sprite_accessory/tails/mammal/wagging/otter
	name = "Otter"
	icon_state = "otter"

/datum/sprite_accessory/tails/mammal/plug
	name = "Plug"
	icon_state = "plugtail"

/datum/sprite_accessory/tails/mammal/plug/scorpion
	name = "Scorpion Plug"
	icon_state = "scorptail"

/datum/sprite_accessory/tails/mammal/wagging/rabbit
	name = "Rabbit"
	icon_state = "rabbit"

/datum/sprite_accessory/tails/mammal/wagging/rabbit/alt
	name = "Rabbit (Alt)"
	icon_state = "rabbit_alt"

/datum/sprite_accessory/tails/mammal/raptor
	name = "Raptor"
	icon_state = "raptor"

/datum/sprite_accessory/tails/mammal/wagging/red_panda
	name = "Red Panda"
	icon_state = "wah"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/pede
	name = "Scolipede"
	icon_state = "pede"

/datum/sprite_accessory/tails/mammal/wagging/segmented
	name = "Segmented"
	icon_state = "segmentedtail"

/datum/sprite_accessory/tails/mammal/wagging/sergal
	name = "Sergal"
	icon_state = "sergal"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/servelyn
	name = "Servelyn"
	icon_state = "tiger2"

/datum/sprite_accessory/tails/mammal/wagging/big/shade
	name = "Shade"
	icon_state = "shadekin_large"
	color_src = USE_MATRIXED_COLORS
	recommended_species = list(
		SPECIES_SHADEKIN = 1,
		SPECIES_MAMMAL = 1,
		SPECIES_HUMAN = 1,
		SPECIES_SYNTH = 1,
		SPECIES_HUMANOID = 1,
		SPECIES_GHOUL = 1,
	)

/datum/sprite_accessory/tails/mammal/wagging/big/shade/long
	name = "Shadekin (Long)"
	icon_state = "shadekinlong_large"

/datum/sprite_accessory/tails/mammal/wagging/big/shade/striped
	name = "Shadekin (Striped)"
	icon_state = "shadekinlongstriped_large"

/datum/sprite_accessory/tails/mammal/wagging/big/shade/fluffy
	name = "Shadekin (Fluffy)"
	icon_state = "bigandfluffy"
	color_src = USE_MATRIXED_COLORS

/datum/sprite_accessory/tails/mammal/wagging/shadekin
	name = "Shadekin"
	icon_state = "shadekin"

/datum/sprite_accessory/tails/mammal/wagging/shadekin/shadekinshort
	name = "Shadekin Short"
	icon_state = "shadekinshort"

/datum/sprite_accessory/tails/mammal/wagging/big/ringtail
	name = "Ring Tail (Long)"
	icon_state = "bigring_large"
	color_src = USE_MATRIXED_COLORS

/datum/sprite_accessory/tails/mammal/wagging/akula/akula
	name = "Akula"
	icon_state = "akula"

/datum/sprite_accessory/tails/mammal/wagging/akula/shark
	name = "Shark"
	icon_state = "shark"

/datum/sprite_accessory/tails/mammal/wagging/akula/shark_no_fin
	name = "Shark (No Fin)"
	icon_state = "sharknofin"

/datum/sprite_accessory/tails/mammal/wagging/akula/fish
	name = "Fish"
	icon_state = "fish"

/datum/sprite_accessory/tails/mammal/wagging/shepherd
	name = "Shepherd"
	icon_state = "shepherd"

/datum/sprite_accessory/tails/mammal/wagging/skunk
	name = "Skunk"
	icon_state = "skunk"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/snake
	name = "Snake"
	icon_state = "snaketail"
	color_src = USE_ONE_COLOR

/datum/sprite_accessory/tails/mammal/wagging/snake_dual
	name = "Snake (Dual)"
	icon_state = "snakedual"

/datum/sprite_accessory/tails/mammal/wagging/snake_stripe
	name = "Snake (Stripe)"
	icon_state = "snakestripe"

/datum/sprite_accessory/tails/mammal/wagging/snake_stripe_alt
	name = "Snake (Stripe Alt)"
	icon_state = "snakestripealt"

/datum/sprite_accessory/tails/mammal/wagging/snake_under
	name = "Snake (Undertail color)"
	icon_state = "snakeunder"

/datum/sprite_accessory/tails/mammal/wagging/squirrel
	name = "Squirrel"
	icon_state = "squirrel"
	color_src = USE_ONE_COLOR
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/stripe
	name = "Stripe"
	icon_state = "stripe"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/straight
	name = "Straight Tail"
	icon_state = "straighttail"

/datum/sprite_accessory/tails/mammal/wagging/spade
	name = "Succubus Spade Tail"
	icon_state = "spade"

/datum/sprite_accessory/tails/mammal/wagging/tailmaw
	name = "Tailmaw"
	icon_state = "tailmaw"
	color_src = USE_ONE_COLOR

/datum/sprite_accessory/tails/mammal/wagging/tailmaw/wag
	name = "Tailmaw (Wag)"
	icon_state = "tailmawwag"

/datum/sprite_accessory/tails/mammal/wagging/tailmaw/stripedhead
	name = "Tailmaw (Striped, Coloured Head)"
	icon_state = "tailmawwag_stripedhead"
	color_src = USE_MATRIXED_COLORS

/datum/sprite_accessory/tails/mammal/wagging/tentacle
	name = "Tentacle"
	icon_state = "tentacle"

/datum/sprite_accessory/tails/mammal/acrador
	name = "Acrador (Narrow)"
	icon_state = "acrador_1"

/datum/sprite_accessory/tails/mammal/acrador/normal
	name = "Acrador (Medium)"
	icon_state = "acrador_2"

/datum/sprite_accessory/tails/mammal/acrador/big
	name = "Acrador (Big)"
	icon_state = "acrador_3"

/datum/sprite_accessory/tails/mammal/wagging/acrador
	name = "Acrador (Narrow and Long)"
	icon_state = "acrador_4"

/datum/sprite_accessory/tails/mammal/wagging/acrador/femine_very_long
	name = "Acrador (Narrow and Very Long)"
	icon_state = "acrador_5"

/*
*	TESHARI
*/

/datum/sprite_accessory/tails/mammal/teshari/default
	name = "Teshari (Default)"
	icon_state = "teshari_default"

/datum/sprite_accessory/tails/mammal/teshari/fluffy
	name = "Teshari (Fluffy)"
	icon_state = "teshari_fluffy"
/datum/sprite_accessory/tails/mammal/teshari/thin
	name = "Teshari (Thin)"
	icon_state = "teshari_thin"

/datum/sprite_accessory/tails/mammal/wagging/tiger
	name = "Tiger"
	icon_state = "tiger"

/datum/sprite_accessory/tails/mammal/experiment
	name = "Experiment"
	icon_state = "exptail"
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/wolf
	name = "Wolf"
	icon_state = "wolf"
	color_src = USE_ONE_COLOR
	fluffy = TRUE

/datum/sprite_accessory/tails/mammal/wagging/zorgoia
	name = "Zorgoia tail"
	icon_state = "zorgoia"

/datum/sprite_accessory/tails/mammal/reptileslim
	name = "Slim reptile"
	icon_state = "reptileslim"
	color_src = USE_ONE_COLOR

/datum/sprite_accessory/tails/mammal/wagging/australian_shepherd
	name = "Australian Shepherd"
	icon_state = "australianshepherd"

/datum/sprite_accessory/tails/mammal/wagging/peacock
	name = "Peacock"
	icon_state = "peacock"

/datum/sprite_accessory/tails/mammal/wagging/rattlesnake
	name = "Rattlesnake"
	icon_state = "rattlesnake"

/datum/sprite_accessory/tails/mammal/black_jackal
	name = "Black-backed Jackal"
	icon_state = "blackjackal"

/datum/sprite_accessory/tails/mammal/wagging/gecko
	name = "Gecko"
	icon_state = "gecko"

/datum/sprite_accessory/tails/mammal/wagging/chemlight
	name = "Striped Tail"
	icon_state = "chemlight"

/datum/sprite_accessory/tails/mammal/wagging/chemlight_alt
	name = "Striped Tail (Alt)"
	icon_state = "chemlight_alt"

/datum/sprite_accessory/tails/mammal/insectunder
	name = "Insect (Underbelly)"
	icon_state = "insectunder"

// TG Fish infusion tails
/datum/sprite_accessory/tails/fish
	recommended_species = list(
		SPECIES_AKULA = 1,
		SPECIES_AQUATIC = 1,
	)
	color_src = USE_ONE_COLOR
	feature_key_override = FEATURE_TAIL_FISH

/datum/sprite_accessory/tails/fish/simple
	name = "Simple (Fish Infusion)"

/datum/sprite_accessory/tails/fish/crescent
	name = "Crescent (Fish Infusion)"

/datum/sprite_accessory/tails/fish/long
	name = "Long (Fish Infusion)"

/datum/sprite_accessory/tails/fish/shark
	name = "Shark (Fish Infusion)"

/datum/sprite_accessory/tails/fish/chonky
	name = "Chonky (Fish Infusion)"

/datum/sprite_accessory/tails/fish/cerulean
	// there is a nice and cool (but snowflakey) system for cerulean tails and MODs
	flags_custom_mod_icon = NONE

/datum/sprite_accessory/tails/fish/cerulean/is_hidden(mob/living/carbon/human/owner, datum/bodypart_overlay/mutant/bodypart_overlay)
	SHOULD_CALL_PARENT(FALSE)

	return FALSE // you will always be visible.

// TG Mouse infusion tail
/datum/sprite_accessory/tails/mouse
	feature_key_override = FEATURE_TAIL_MOUSE

/datum/sprite_accessory/tails/mouse/default
	name = "Mouse (Mouse Infusion)"

/datum/sprite_accessory/tails/xeno
	feature_key_override = FEATURE_TAIL_XENO
	recommended_species = list(SPECIES_XENO = 1)

/datum/sprite_accessory/tails/xeno/queen
	locked = TRUE
