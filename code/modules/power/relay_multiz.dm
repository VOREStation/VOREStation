///This bridges powernets betwen Z levels
/obj/machinery/power/deck_relay
	name = "Multi-deck power adapter"
	desc = "A huge bundle of double insulated cabling which seems to run up into the ceiling. There is no way to seperate power channels!"
	icon = 'icons/obj/machines/power/structures/deck_relay.dmi'
	icon_state = "cablerelay-off"
	level = 1
	plane = PLATING_PLANE
	layer = ABOVE_UTILITY
	var/obj/machinery/power/deck_relay/connectionup
	var/obj/machinery/power/deck_relay/connectiondown
	anchored = TRUE
	density = FALSE
	var/patched = FALSE

/obj/machinery/power/deck_relay/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(find_and_connect)), 3 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(refresh)), 5 SECONDS) //Wait a bit so we can find the one below, then get powering
	if(level==1)
		var/turf/T = loc
		hide(!T.is_plating())

/obj/machinery/power/deck_relay/hide(i)
	if(isturf(loc))
		invisibility = i ? INVISIBILITY_ABSTRACT : INVISIBILITY_NONE
	update_icon()

/obj/machinery/power/deck_relay/Destroy()
	investigate_log("<font color='red'>deleted</font> at [COORD(src)]","powernet")
	if(connectionup) //Lose connections
		connectionup.connectiondown = null
	if(connectiondown)
		connectiondown.connectionup = null
	return ..()

/obj/machinery/power/deck_relay/process()
	if(!anchored)
		if(stat & BROKEN)
			icon_state = "cablerelay-broken"
		else
			icon_state = "cablerelay-off"
			if(patched)
				icon_state = "cablerelay-off-patched"
		if(connectionup) //Lose connections
			connectionup.connectiondown = null
			connectiondown = null
		if(connectiondown)
			connectiondown.connectionup = null
			connectionup = null
		if(powernet)
			powernet = null
		return
	if(stat & BROKEN)
		if(connectionup) //Lose connections here too
			connectionup.connectiondown = null
			connectiondown = null
		if(connectiondown)
			connectiondown.connectionup = null
			connectionup = null
		if(powernet)
			powernet = null
		icon_state = "cablerelay-broken"
		return
	refresh() //Sometimes the powernets get lost, so we need to keep checking.
	if(powernet && (powernet.avail <= 0))		// is it powered?
		icon_state = "cablerelay-off"
		if(patched)
			icon_state = "cablerelay-off-patched"

	else if(powernet && (powernet.avail > 0))
		icon_state = "cablerelay-on"
		if(patched)
			icon_state = "cablerelay-on-patched"

/obj/machinery/power/deck_relay/hides_under_flooring()	//Some routing is just painful
	return TRUE

///Handles re-acquiring + merging powernets found by find_and_connect()
/obj/machinery/power/deck_relay/proc/refresh()
	if(!powernet)
		connect_to_network()
	connectiondown?.merge(src)
	connectionup?.merge(src)

/obj/machinery/power/deck_relay/proc/merge(obj/machinery/power/deck_relay/MZ)
	if(!MZ || !powernet || powernet == MZ.powernet)
		return
	//bridge the powernets
	merge_powernets(powernet, MZ.powernet)

///Locates relays that are above and below this object
/obj/machinery/power/deck_relay/proc/find_and_connect()
	if(stat & BROKEN)
		//don't even bother, we're broken after all.
		return

	var/turf/T = get_turf(src)
	if(!T || !istype(T))
		return FALSE
	connectiondown = null //in case we're re-establishing
	connectionup = null
	var/obj/structure/cable/C = T.get_cable_node() //check if we have a node cable on the machine turf, the first found is picked
	if(C && C.powernet)
		C.powernet.add_machine(src) //Nice we're in.
		powernet = C.powernet

	for(var/direction in list(DOWN, UP))
		var/turf/TD = get_zstep(src, direction)
		if(!TD)
			continue
		var/obj/machinery/power/deck_relay/MZ = locate(/obj/machinery/power/deck_relay, TD)
		if(!MZ)
			continue
		if(direction == DOWN && (src.z in using_map.below_blocked_levels))
			continue
		if(direction == UP && (MZ.z in using_map.below_blocked_levels))
			continue
		if(direction == UP)
			connectionup = MZ
		if(direction == DOWN)
			connectiondown = MZ
	return TRUE

/obj/machinery/power/deck_relay/examine(mob/user)
	. = ..()
	. += span_notice("[connectionup ? "Detected" : "Undetected"] hub UP.")
	. += span_notice("[connectiondown ? "Detected" : "Undetected"] hub DOWN.")
	. += span_notice("Alt Click to initiate a power cycle and reconnect grids between decks.")

/obj/machinery/power/deck_relay/click_alt(mob/living/user)	//Ctrl click is pull and it was annoying me
	to_chat(user, span_warning("You push the reset button."))
	addtimer(CALLBACK(src, PROC_REF(find_and_connect)), 3 SECONDS, TIMER_UNIQUE)
	addtimer(CALLBACK(src, PROC_REF(refresh)), 5 SECONDS, TIMER_UNIQUE)

/obj/machinery/power/deck_relay/atom_deconstruct(disassembled = TRUE)
	new /obj/item/stack/cable_coil/random(drop_location(), CABLE_CONSTRUCTIONS_COSTS)

/obj/machinery/power/deck_relay/attackby(obj/item/O, mob/user)
	if(default_unfasten_wrench(user, O, 40))
		if(anchored)
			find_and_connect()
		process()	//calling this updates the sprite as well as makes the powernet go brr. too many conditionals to update_icon()
		return FALSE

	if(O.has_tool_quality(TOOL_WIRECUTTER))
		if(stat & BROKEN)
			user.visible_message(span_warning("[user] is cutting out \the [src]!"), span_notice("You start to cut \the [src] completely out."))
			playsound(src, O.usesound, 50, 1)
			if(do_after(user, 2 SECONDS * O.toolspeed))
				user.visible_message(span_warning("[user] removes \the [src]."), span_notice("You finish removing \the [src] entirely."))
				message_admins("Deck Relay destroyed by [key_name(user, user.client)], [ADMIN_QUE(user)], [ADMIN_VERBOSEJMP(src)]",0,1)
				log_game("Deck Relay [AREACOORD(src)] destroyed by [key_name(user)]")
				investigate_log("destroyed by [user.key] At [AREACOORD(src)]", "powernet")
				deconstruct()
		else
			user.visible_message(span_warning("[user] is cutting up \the [src]!"), span_notice("You start to cut \the [src]."))
			playsound(src, O.usesound, 50, 1)
			if(do_after(user, 2 SECONDS * O.toolspeed))
				user.visible_message(span_notice("[user] mangles the wiring in \the [src]."), span_notice("You mangle the wires of \the [src]."))
				message_admins("Deck Relay damaged by [key_name(user, user.client)], [ADMIN_QUE(user)], [ADMIN_VERBOSEJMP(src)]",0,1)
				log_game("Deck Relay [AREACOORD(src)] damaged by [key_name(user)]")
				investigate_log("damaged by [user.key] At [AREACOORD(src)]", "powernet")
				stat |= BROKEN
				patched = FALSE
				process()
				return

	if(O.has_tool_quality(TOOL_CABLE_COIL))	//the rare heavy cable repair permitted, too.
		var/obj/item/stack/cable_coil/cables = O
		if(stat & BROKEN)
			if(cables.apply_wiring(5))
				stat &= ~BROKEN
				patched = TRUE
				user.visible_message(span_notice("[user.name] has patched the wiring of \the [src]."), span_notice("You patch \the [src] wires."))
				if(anchored)
					find_and_connect()
				process()
				return
			else
				to_chat(user, span_warning("You need at least five lengths of cable to repair this relay."))
				return
	. = ..()
