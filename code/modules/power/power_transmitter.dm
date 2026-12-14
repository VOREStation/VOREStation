GLOBAL_LIST_EMPTY(powertransmitters)

/// Ender Cables 2.0 ! USE THE PRESETS! Uses a fuckload of Multiiz deck relay code 'cuz it works
/obj/machinery/power/power_transmitter
	name = "Power Transmitter"
	desc = "A curious device utilizing bluespace and quantum entanglement to transfer electrical power great distances wirelessly. Do not lick while in operation."
	icon = 'icons/obj/machines/power/structures/endertransmitter.dmi'
	icon_state = "transmitter_unsecured"
	anchored = FALSE
	density = TRUE
	unacidable = TRUE
	/// prevent regular nerds from turning it off
	req_access = list(ACCESS_ENGINE_EQUIP)
	/// ID requirements to link powernets
	var/id = null
	/// We're obviously a powernet user
	use_power = USE_POWER_OFF
	///Is the machine active?
	var/active = FALSE
	/// Circuit board path
	circuit = /obj/item/circuitboard/power_transmitter
	///did someone in Engineering do their job?
	var/locked = FALSE
	///Physical health remaining. Fragile equipment!
	var/integrity = 40
	/// Connection partner
	var/obj/machinery/power/power_transmitter/connection_buddy
	/// Current level to prevent infinite range mischief
	var/ranging_level = 0

/obj/machinery/power/power_transmitter/preset
	anchored = TRUE

/obj/machinery/power/power_transmitter/preset/poi
	anchored = TRUE
	active = TRUE
	locked = TRUE

///Groundbase power sat (Roguestar)
/obj/machinery/power/power_transmitter/preset/engine
	id = "EngineToStation"

/obj/machinery/power/power_transmitter/preset/solar
	id = "SolarTransfer"

/obj/machinery/power/power_transmitter/preset/mining
	id = "MiningTransfer"

/obj/machinery/power/power_transmitter/Initialize(mapload)
	. = ..()
	GLOB.powertransmitters += src
	//Set the ranging_level if there's none.
	if(!ranging_level)
		//Defaults to our Z level!
		var/turf/position = get_turf(src)
		ranging_level = position.z

	component_parts = list()
	component_parts += new	/obj/item/stock_parts/subspace/ansible(src)
	component_parts += new	/obj/item/smes_coil/super_io(src)
	component_parts += new	/obj/item/stock_parts/capacitor(src)
	component_parts += new	/obj/item/stock_parts/capacitor(src)
	component_parts += new	/obj/item/stock_parts/capacitor(src)
	component_parts += new	/obj/item/stock_parts/capacitor(src)
	component_parts += new	/obj/item/stock_parts/capacitor(src)
	component_parts += new	/obj/item/stock_parts/console_screen(src)
	component_parts += new	/obj/item/stack/cable_coil(src, 10)

	addtimer(CALLBACK(src, PROC_REF(find_buddy)), 3 SECONDS) //Wait a bit so we can find a valid partner, then get powering

/obj/machinery/power/power_transmitter/Destroy()
	message_admins("Power Transmitter deleted at [AREACOORD(src)] - [ADMIN_VERBOSEJMP(loc)]",0,1)
	log_game("Power Transmitter deleted at [AREACOORD(src)].")
	investigate_log("<font color='red'>deleted</font> at [AREACOORD(src)]","powernet")
	drop_link()
	GLOB.powertransmitters -= src
	return ..()

/obj/machinery/power/power_transmitter/forceMove(var/newloc)
	. = ..(newloc)
	if(z)
		ranging_level = z

/obj/machinery/power/power_transmitter/attack_hand(mob/user as mob)
	add_fingerprint(user)
	activate(user)

/obj/machinery/power/power_transmitter/proc/activate(mob/user as mob)
	if(anchored)
		if(!powernet)
			to_chat(user, "\The [src] isn't connected to a wire.")
			return FALSE
		if(!locked)
			active = !active
			if(!active)
				to_chat(user, "You turn off [src].")
				message_admins("Power Transmitter turned off by [key_name(user, user.client)], [ADMIN_QUE(user)], [ADMIN_VERBOSEJMP(src)]",0,1)
				log_game("Power Transmitter [AREACOORD(src)] OFF by [key_name(user)]")
				investigate_log("turned <font color='red'>off</font> by [user.key] At [AREACOORD(src)]", "powernet")
				drop_link()
			else
				to_chat(user, "You turn on [src].")
				message_admins("Power Transmitter turned on by [key_name(user, user.client)], [ADMIN_QUE(user)], [ADMIN_VERBOSEJMP(src)]",0,1)
				log_game("Power Transmitter [AREACOORD(src)] ON by [key_name(user)]")
				investigate_log("turned <font color='green'>on</font> by [user.key] At [AREACOORD(src)]", "powernet")
				find_buddy()
			refresh()
		else
			to_chat(user, span_warning("The controls are locked!"))
	else
		to_chat(user, span_warning("\The [src] needs to be firmly secured to the floor first."))
		return FALSE

/obj/machinery/power/power_transmitter/process()
	if(stat & (BROKEN))
		icon_state = "transmitter_broken"
		return

	if(!anchored)
		active = FALSE
		icon_state = "transmitter_unsecured"
		if(connection_buddy)
			connection_buddy.connection_buddy = null
			connection_buddy = null
		return

	if(anchored)
		icon_state = "transmitter_secured"

	refresh()
	if(active)
		if(powernet && (powernet.avail <= 0))
			icon_state = "transmitter_error"
		else if(connection_buddy && connection_buddy.active && powernet && (powernet.avail > 0))
			icon_state = "transmitter_connected"

	if(active && (!connection_buddy || QDELETED(connection_buddy) || !connection_buddy.active))
		icon_state = "transmitter_error"

/obj/machinery/power/power_transmitter/click_alt(mob/user)
	if(!anchored)
		to_chat(user, span_warning("\The [src] needs to be firmly secured to the floor first."))
		return
	if(TIMER_COOLDOWN_RUNNING(src, COOLDOWN_POWERSYSTEM_SCAN))
		to_chat(user, span_warning("\The [src] is still recalibrating."))
		return
	//let's make sure it isn't too spammy
	TIMER_COOLDOWN_START(src, COOLDOWN_POWERSYSTEM_SCAN, 10 SECONDS)
	to_chat(user, span_notice("You push the reset button."))
	// log it, but we won't annoy admins outright
	log_game("Power Transmitter [AREACOORD(src)] reset by [key_name(user)]")
	investigate_log("reset by [user.key] At [AREACOORD(src)]", "powernet")
	// clear connections
	drop_link()
	// then try to find new ones
	find_buddy()
	// and refresh the handling
	refresh()
	// lastly, user feedback
	visible_message(connection_buddy ? span_notice("\The [src] connection light turns on.") : span_warning("\The [src] error light blinks."))

///Handles re-acquiring + merging powernets found by find_buddy()
/obj/machinery/power/power_transmitter/proc/refresh()
	if(!active || !connection_buddy || !connection_buddy.active)
		return

	if(connection_buddy.z != z && !(connection_buddy.z in using_map.get_map_levels(z, TRUE, 1)))
		//out of range, shuttle mischief
		visible_message(span_warning("\The [src] error light blinks as the link drops."))
		drop_link()

	if(!powernet)
		connect_to_network()
	merge_powernets(powernet, connection_buddy.powernet)

///Breaks the wireless link and splits the merged powernets back apart to avoid persistant connections without a connection
/obj/machinery/power/power_transmitter/proc/drop_link()
	if(!connection_buddy)
		return
	if(powernet && powernet == connection_buddy.powernet && !SSmachines.powernet_is_defered())
		var/turf/T = get_turf(src)
		var/obj/structure/cable/C = T?.get_cable_node()
		if(C)
			propagate_network(C, new /datum/powernet)
	connection_buddy.connection_buddy = null
	connection_buddy = null

/obj/machinery/power/power_transmitter/proc/find_buddy()
	//no id and not plugged in
	if(!id || !anchored)
		return FALSE

	//connected already, we don't need to find a new buddy
	if(connection_buddy && !QDELETED(connection_buddy))
		return TRUE

	if(!powernet)
		connect_to_network()

	//unlike deck relays, we're magic machines
	//but not so magical that we connect to ourselves!
	var/list/range_connect = using_map.get_map_levels(ranging_level, TRUE, 1)
	for(var/obj/machinery/power/power_transmitter/PT as anything in GLOB.powertransmitters)
		if(PT == src || !PT.anchored || PT.id != id || PT.connection_buddy)
			continue
		if(!(PT.z in range_connect))
			continue
		connection_buddy = PT
		PT.connection_buddy = src
		return TRUE
	return FALSE

/obj/machinery/power/power_transmitter/examine(mob/user)
	. = ..()
	if(id)
		. += span_notice("It is registered to the id tag of: [id].")
	. += span_notice("Use a multitool to set a new ID tag. The sender and reciever must be identical!")
	. += span_notice("Alt Click to initiate a power cycle and reconnect power networks.")

/obj/machinery/power/power_transmitter/attackby(obj/item/W, mob/user)
	. = ..()
	if(default_unfasten_wrench(user, W, 40))
		return

	if(default_deconstruction_screwdriver(user, W))
		if(panel_open)
			add_overlay("transmitter_panel")
		else
			cut_overlays()
		return

	if(default_deconstruction_crowbar(user, W))
		return

	if(W.has_tool_quality(TOOL_MULTITOOL))
		if (!panel_open)
			to_chat(user, span_warning("You need to open access hatch on [src] first!"))
			return FALSE
		if(!locked)
			var/new_ident = tgui_input_text(user, "Enter a new ident tag. Machines only work in pairs!", "Power Transmitter", id, MAX_NAME_LEN)
			new_ident = sanitize(new_ident,MAX_NAME_LEN)
			if(new_ident && user.Adjacent(src))
				drop_link()
				id = new_ident
				to_chat(user, span_notice("The id is now set to [id]"))
			return
		else
			to_chat(user, span_warning("Access denied."))
		return


	if(istype(W, /obj/item/card/id) || istype(W, /obj/item/pda))
		if(allowed(user))
			locked = !locked
			to_chat(user, span_notice("The controls are now [locked ? "locked." : "unlocked."]"))
		else
			to_chat(user, span_warning("Access denied."))
		return

/obj/item/circuitboard/power_transmitter
	name = T_BOARD("remote energy transmission")
	build_path = /obj/machinery/power/power_transmitter
	board_type = new /datum/frame/frame_types/machine
	req_components = list(
		/obj/item/stock_parts/subspace/ansible = 1,
		/obj/item/smes_coil = 1,
		/obj/item/stock_parts/capacitor = 5,
		/obj/item/stock_parts/console_screen = 1,
		/obj/item/stack/cable_coil = 10
		)

/datum/design_techweb/board/power_transmitter
	name = "Power Transmitter"
	desc = "Allows for the construction of circuit boards used to build an 'Ender' power transmission tap."
	id = "power_transmitter"
	build_path = /obj/item/circuitboard/power_transmitter
	category = list(
		RND_CATEGORY_MACHINE + RND_SUBCATEGORY_MACHINE_ENGINEERING
	)
	departmental_flags = DEPARTMENT_BITFLAG_ENGINEERING | DEPARTMENT_BITFLAG_SCIENCE
