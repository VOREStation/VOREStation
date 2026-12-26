
/obj/machinery/artillerycontrol
	var/reload = 180
	name = "bluespace artillery control"
	icon_state = "control_boxp1"
	icon = 'icons/obj/machines/power/particle_accelerator2.dmi'
	density = TRUE
	anchored = TRUE
	var/active_target

/obj/machinery/artillerycontrol/process()
	if(src.reload < /obj/machinery/artillerycontrol::reload)
		src.reload++

/obj/structure/artilleryplaceholder
	name = "artillery"
	icon = 'icons/obj/machines/artillery.dmi'
	anchored = TRUE
	density = TRUE

/obj/structure/artilleryplaceholder/decorative
	density = FALSE

/obj/machinery/artillerycontrol/attack_hand(mob/user)
	tgui_interact(user)

/obj/machinery/artillerycontrol/tgui_interact(mob/user, datum/tgui/ui, datum/tgui/parent_ui, custom_state)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BluespaceArtillery", name)
		ui.open()

/obj/machinery/artillerycontrol/tgui_data(mob/user, datum/tgui/ui, datum/tgui_state/state)
	var/list/possible_targets = list()
	for(var/entry, loc in GLOB.teleportlocs)
		possible_targets += entry

	var/list/data = list(
		"company" = using_map.company_name,
		"teleportlocs" = possible_targets,
		"target" = active_target,
		"reload" = reload,
		"reload_max" = /obj/machinery/artillerycontrol::reload
	)
	return data

/obj/machinery/artillerycontrol/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("fire")
			if(reload < /obj/machinery/artillerycontrol::reload)
				return FALSE
			var/area/thearea = GLOB.teleportlocs[active_target]
			if(!thearea)
				return FALSE
			GLOB.command_announcement.Announce("Bluespace artillery fire detected. Brace for impact.", new_sound = ANNOUNCER_MSG_BSA_FIRED)
			message_admins("[key_name_admin(ui.user)] has launched an artillery strike.")
			var/list/L = list()
			for(var/turf/T in get_area_turfs(thearea.type))
				L += T
			var/loc = pick(L)
			explosion(loc,2,5,11)
			reload = 0
			return TRUE
		if("set_target")
			var/new_target = params["val"]
			if(!GLOB.teleportlocs[new_target])
				active_target = null
				return TRUE
			active_target = new_target
			return TRUE
