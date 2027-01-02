//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/obj/machinery/implantchair
	name = "loyalty implanter"
	desc = "Used to implant occupants with loyalty implants."
	icon = 'icons/obj/machines/implantchair.dmi'
	icon_state = "implantchair"
	density = TRUE
	opacity = 0
	anchored = TRUE
	flags = REMOTEVIEW_ON_ENTER

	var/tmp/ready = TRUE
	var/malfunction = FALSE
	var/tmp/list/obj/item/implant/loyalty/implant_list = list()
	var/max_implants = 5
	var/injection_cooldown = 1 MINUTE
	var/replenish_cooldown = 10 MINUTES
	var/tmp/replenishing = FALSE
	var/tmp/mob/living/carbon/occupant = null
	var/tmp/injecting = FALSE

/obj/machinery/implantchair/Initialize(mapload)
	. = ..()
	add_implants()

/obj/machinery/implantchair/attack_hand(mob/user)
	tgui_interact(user)

/obj/machinery/implantchair/tgui_interact(mob/user, datum/tgui/ui, datum/tgui/parent_ui, custom_state)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Implantchair", name)
		ui.open()

/obj/machinery/implantchair/tgui_data(mob/user, datum/tgui/ui, datum/tgui_state/state)
	var/list/data = list(
		"name" = occupant?.name,
		"health" = occupant?.health,
		"ready" = ready,
		"implants" = implant_list.len,
		"replenishing" = replenishing
	)
	return data

/obj/machinery/implantchair/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return

	add_fingerprint(ui.user)
	switch(action)
		if("implant")
			if(!occupant || !ready || replenishing)
				return FALSE
			injecting = TRUE
			ready = FALSE
			go_out(ui.user)
			VARSET_IN(src, ready, TRUE, injection_cooldown)
			return TRUE

		if("replenish")
			if(implant_list.len || replenishing)
				return FALSE
			replenishing = TRUE
			addtimer(CALLBACK(src, PROC_REF(add_implants)), replenish_cooldown)
			return TRUE

/obj/machinery/implantchair/attackby(obj/item/G, mob/user)
	if(istype(G, /obj/item/grab))
		var/obj/item/grab/grab = G
		if(!ismob(grab.affecting))
			return
		if(grab.affecting.has_buckled_mobs())
			to_chat(user, span_warning("\The [grab.affecting] has other entities attached to them. Remove them first."))
			return
		var/mob/M = grab.affecting
		if(put_mob(M, user))
			qdel(G)

/obj/machinery/implantchair/proc/go_out(mob/M)
	if(!(occupant))
		return
	if(M == occupant) // so that the guy inside can't eject himself -Agouri
		return
	occupant.forceMove(get_turf(src))
	if(injecting)
		implant(occupant)
		injecting = FALSE
	occupant = null
	icon_state = "implantchair"

/obj/machinery/implantchair/proc/put_mob(mob/living/carbon/M, mob/user)
	if(!iscarbon(M))
		to_chat(user, span_warning("\The [src] cannot hold this!"))
		return
	if(occupant)
		to_chat(user, span_warning("\The [src] is already occupied!"))
		return
	M.stop_pulling()
	M.forceMove(src)
	occupant = M
	add_fingerprint(user)
	icon_state = "implantchair_on"
	return 1

/obj/machinery/implantchair/proc/implant(mob/M)
	if (!istype(M, /mob/living/carbon))
		return
	if(!implant_list.len)
		return
	for(var/obj/item/implant/loyalty/imp in implant_list)
		if(!imp)
			continue
		if(istype(imp, /obj/item/implant/loyalty))
			for (var/mob/O in viewers(M, null))
				O.show_message(span_warning("\The [M] has been implanted by \the [src]."), 1)

			if(imp.handle_implant(M, BP_TORSO))
				imp.post_implant(M)

			implant_list -= imp
			break

/obj/machinery/implantchair/proc/add_implants()
	for(var/i = 0, i< max_implants, i++)
		var/obj/item/implant/loyalty/I = new /obj/item/implant/loyalty(src)
		implant_list += I
	replenishing = FALSE

/obj/machinery/implantchair/verb/get_out()
	set name = "Eject occupant"
	set category = "Object"
	set src in oview(1)
	if(usr.stat != 0)
		return
	go_out(usr)
	add_fingerprint(usr)

/obj/machinery/implantchair/verb/move_inside()
	set name = "Move Inside"
	set category = "Object"
	set src in oview(1)
	if(usr.stat != 0 || stat & (NOPOWER|BROKEN))
		return
	put_mob(usr, usr)
