/datum/id_trim/solfed
	trim_icon = 'modular_nova/master_files/icons/obj/card.dmi'
	assignment = "SolFed"
	trim_state = "trim_solfed"
	department_color = COLOR_SOLFED_GOLD
	subdepartment_color = COLOR_SOLFED_GOLD
	sechud_icon_state = SECHUD_SOLFED
	threat_modifier = -5 // Solfed Count as a police force

/// Lets be real if the ERT variant of these guys are coming, ya'll are cooked
/datum/id_trim/solfed/espatier
	assignment = "SolFed Espatier"
	threat_modifier = -10 // This counts as military intervention

/datum/id_trim/solfed/espatier/New()
	. = ..()
	access = SSid_access.get_region_access_list(list(REGION_CENTCOM, REGION_ALL_STATION))

// Per-role titles for SolFed ERTs. Their outfits wear the first honorific (force_trim_honorific()), so the name shows as "Rifleman Smith"
/datum/id_trim/solfed/espatier/rifleman
	honorifics = list("Rifleman")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/espatier/engineer
	honorifics = list("Engineer")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/espatier/corpsman
	honorifics = list("Corpsman")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/espatier/squad_leader
	honorifics = list("Squad Leader")
	honorific_positions = HONORIFIC_POSITION_LAST

/// This is the Soft ERT variant of the solfed Officials
/datum/id_trim/solfed/official
	assignment = "SolFed Official"
	sechud_icon_state = SECHUD_SOLFED_LIASON

/datum/id_trim/solfed/official/New()
	. = ..()
	access = SSid_access.get_region_access_list(list(REGION_CENTCOM, REGION_ALL_STATION))

/datum/id_trim/solfed/official/lead_auditor
	honorifics = list("Lead Auditor")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/official/auditor
	honorifics = list("Auditor")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/official/civil
	honorifics = list("Civil Services Worker")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/official/social
	honorifics = list("Social Worker")
	honorific_positions = HONORIFIC_POSITION_LAST

// 911 responders. Atmos and EMT have their own trims below; these three shared the base SolFed trim
/datum/id_trim/solfed/marshal
	honorifics = list("Marshal")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/swat
	honorifics = list("S.W.A.T. Officer")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/private
	honorifics = list("Private")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/atmos
	honorifics = list("Adv. Atmospherics Technician")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/atmos/New()
	. = ..()
	access = list(
		ACCESS_ATMOSPHERICS,
		ACCESS_ATMOS_EQUIP,
		ACCESS_AUX_BASE,
		ACCESS_BRIG_ENTRANCE,
		ACCESS_COMMAND,
		ACCESS_CONSTRUCTION,
		ACCESS_ENGINEERING,
		ACCESS_ENGINE_EQUIP,
		ACCESS_EVA,
		ACCESS_EXTERNAL_AIRLOCKS,
		ACCESS_MAINT_TUNNELS,
		ACCESS_MECH_ENGINE,
		ACCESS_MINERAL_STOREROOM,
		ACCESS_MINISAT,
		ACCESS_RC_ANNOUNCE,
		ACCESS_TCOMMS,
		ACCESS_TECH_STORAGE,
		ACCESS_TELEPORTER,
		)

/datum/id_trim/solfed/med
	honorifics = list("EMT")
	honorific_positions = HONORIFIC_POSITION_LAST

/datum/id_trim/solfed/med/New()
	. = ..()
	access = list(
		ACCESS_BIT_DEN,
		ACCESS_CARGO,
		ACCESS_CONSTRUCTION,
		ACCESS_HYDROPONICS,
		ACCESS_MAINT_TUNNELS,
		ACCESS_MECH_MEDICAL,
		ACCESS_MEDICAL,
		ACCESS_PHARMACY,
		ACCESS_MINERAL_STOREROOM,
		ACCESS_MINING,
		ACCESS_MINING_STATION,
		ACCESS_MORGUE,
		ACCESS_SCIENCE,
		ACCESS_SERVICE,
		ACCESS_SURGERY,
		ACCESS_VIROLOGY,
		ACCESS_PLUMBING,
		ACCESS_COMMAND,
		ACCESS_EVA,
	)

/datum/id_trim/solgov/New()
	. = ..()
	access = SSid_access.get_region_access_list(list(REGION_CENTCOM, REGION_ALL_STATION))

/datum/id_trim/solfed/liasion
	assignment = "SolFed Liasion"
	sechud_icon_state = SECHUD_SOLFED_LIASON

/datum/id_trim/space_police // Overrides the normal /tg/ ERTSEC Icon, these guys aren't NT!
	trim_icon = 'modular_nova/master_files/icons/obj/card.dmi'
	trim_state = "trim_spacepolice"
	department_color = COLOR_CENTCOM_BLUE // why did these guys get this but the other modular id trims didn't. what
	subdepartment_color = COLOR_SECURITY_RED
	sechud_icon_state = SECHUD_SPACE_POLICE
