//Removing the questionable stuff modularly.

/obj/item/toy/crayon/Initialize(mapload)
	. = ..()

	graffiti -= list(
		"prolizard", 
		"antilizard",
	)
	
	graffiti_large_h -= list(
		"furrypride", 
		"yiffhell",
	)

/// Paints a robotic limb with one of Nova's robotic styles. Returns FALSE if none fit.
/obj/item/toy/crayon/spraycan/proc/color_limb_nova(obj/item/bodypart/limb, mob/living/user)
	var/digi_suffix = (limb.bodyshape & BODYSHAPE_DIGITIGRADE) ? "_[ICON_KEY_DIGI]" : ""
	var/list/skins = list()
	var/list/style_looks = list()
	for(var/style_name, style_entry in GLOB.robotic_styles_list)
		var/datum/robotic_style/style = style_entry
		if(!(style.supported_slots & limb.body_part))
			continue
		var/new_limb_id = style.limb_id_override || initial(limb.limb_id)
		var/new_dimorphic = LAZYACCESS(style.dimorphic_overrides, limb.body_zone)
		if(isnull(new_dimorphic))
			new_dimorphic = initial(limb.is_dimorphic)
		var/limb_state = "[new_limb_id]_[limb.body_zone][new_dimorphic ? "_[limb.limb_gender]" : ""][digi_suffix]"
		if(!icon_exists(style.icon, limb_state))
			continue
		var/image/part_image = image(icon = style.icon, icon_state = limb_state)
		if(limb.aux_zone) //Hands
			part_image.overlays += image(icon = style.icon, icon_state = "[new_limb_id]_[limb.aux_zone]")
		skins[style_name] = part_image
		style_looks[style_name] = list(style.icon, new_limb_id, new_dimorphic)

	if(!length(skins))
		return FALSE

	var/choice = show_radial_menu(user, src, skins, radius = 48, require_near = TRUE)
	if(choice && use_charges(user, 5, requires_full = FALSE))
		playsound(user.loc, 'sound/effects/spray.ogg', 5, TRUE, 5)
		var/list/look = style_looks[choice]
		limb.current_style = choice // Before change_appearance(), as it is part of the icon cache key
		limb.change_appearance(look[1], look[2], limb.should_draw_greyscale, look[3])
	return TRUE
