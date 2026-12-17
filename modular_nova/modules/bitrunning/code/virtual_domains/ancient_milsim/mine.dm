/obj/item/mine/explosive/light/ancient_milsim
	name = "deactivated low-yield stealth landmine"
	desc = "When activated, will arm itself after 1.5 seconds pass, perfect for setting traps in tight corridors."
	arm_time = 1.5 SECONDS
	arm_on_mapload = FALSE
	light_range = 1
	light_power = 0.5
	light_color = COLOR_VIVID_RED

/obj/item/mine/explosive/light/ancient_milsim/now_armed()
	. = ..()
	alpha = 155
	set_light_on(TRUE)
