/obj/machinery/ai_slipper
	name = "\improper AI Liquid Dispenser"
	icon = 'icons/obj/device.dmi'
	icon_state = "liquid_dispenser"
	anchored = TRUE
	use_power = USE_POWER_IDLE
	idle_power_usage = 10
	var/uses = 20
	var/disabled = TRUE
	var/lethal = FALSE
	var/locked = TRUE
	var/cooldown_time = 0
	var/cooldown_timeleft = 0
	var/cooldown_on = FALSE
	req_access = list(ACCESS_AI_UPLOAD)

/obj/machinery/ai_slipper/Initialize(mapload)
	. = ..()
	update_icon()

/obj/machinery/ai_slipper/power_change()
	..()
	update_icon()

/obj/machinery/ai_slipper/update_icon()
	if(stat & NOPOWER || stat & BROKEN)
		icon_state = "liquid_dispenser"
	else
		icon_state = disabled ? "liquid_dispenser" : "liquid_dispenser_on"

/obj/machinery/ai_slipper/proc/setState(enabled, uses)
	disabled = disabled
	uses = uses
	power_change()

/obj/machinery/ai_slipper/attackby(obj/item/W, mob/user)
	if(stat & (NOPOWER|BROKEN))
		return
	if(istype(user, /mob/living/silicon))
		return attack_hand(user)
	else // trying to unlock the interface
		if(allowed(user))
			locked = !locked
			to_chat(user, "You [ locked ? "lock" : "unlock"] the device.")
		else
			to_chat(user, span_warning("Access denied."))
			return
	return

/obj/machinery/ai_slipper/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/ai_slipper/attack_hand(mob/user)
	if(stat & (NOPOWER|BROKEN))
		return

	tgui_interact(user)

/obj/machinery/ai_slipper/tgui_status(mob/user)
	if(stat & (NOPOWER|BROKEN))
		return STATUS_CLOSE
	return ..()

/obj/machinery/ai_slipper/tgui_interact(mob/user, datum/tgui/ui, datum/tgui/parent_ui, custom_state)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AISlipper", name)
		ui.open()

/obj/machinery/ai_slipper/tgui_data(mob/user, datum/tgui/ui, datum/tgui_state/state)
	var/list/data = list(
		"siliconUser" = siliconaccess(user),
		"locked" = locked,
		"disabled" = disabled,
		"uses" = uses,
		"cooldown" = cooldown_on,
		"cd_left" = cooldown_timeleft,
	)
	return data

/obj/machinery/ai_slipper/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("lock")
			locked = !locked
			return TRUE
		if("toggle")
			if(locked && !siliconaccess(ui.user))
				return FALSE
			disabled = !disabled
			update_icon()
			return TRUE
		if("use")
			if(cooldown_on || disabled || (locked && !siliconaccess(ui.user)))
				return FALSE

			new /obj/effect/effect/foam(src.loc)
			uses--
			cooldown_on = TRUE
			cooldown_time = world.timeofday + 100
			slip_process()
			return TRUE

/obj/machinery/ai_slipper/proc/slip_process()
	if(cooldown_time - world.timeofday > 0)
		var/ticksleft = cooldown_time - world.timeofday

		if(ticksleft > 1e5)
			cooldown_time = world.timeofday + 10	// midnight rollover


		cooldown_timeleft = (ticksleft / 10)
		addtimer(CALLBACK(src, PROC_REF(slip_process)), 0.5 SECONDS)
		return

	if(uses <= 0)
		return
	if(uses >= 0)
		cooldown_on = FALSE
	power_change()
