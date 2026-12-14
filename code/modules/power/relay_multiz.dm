///This bridges powernets betwen Z levels
/obj/machinery/power/deck_relay
	name = "Multi-deck Power Relay"
	desc = "A huge bundle of double insulated cabling which seems to run up into the ceiling and the floor."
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
	addtimer(CALLBACK(src, PROC_REF(find_and_connect)), 3 SECONDS)	//Wait a bit so we can find the one below, then get powering
	if(level==1)
		var/turf/T = loc
		hide(!T.is_plating())

/obj/machinery/power/deck_relay/hide(i)
	if(isturf(loc))
		invisibility = i ? INVISIBILITY_ABSTRACT : INVISIBILITY_NONE
	update_icon()

/obj/machinery/power/deck_relay/Destroy()
	investigate_log(span_red("deleted") + " at [COORD(src)]","powernet")
	drop_links()
	return ..()

/obj/machinery/power/deck_relay/process()
	if(!anchored || (stat & BROKEN))
		drop_links()
		disconnect_from_network()
		icon_state = (stat & BROKEN) ? "cablerelay-broken" : "cablerelay-off[patched ? "-patched" : ""]"
		return
	refresh() //Sometimes the powernets get lost, so we need to keep checking.
	icon_state = "cablerelay-[powernet?.avail > 0 ? "on" : "off"][patched ? "-patched" : ""]"

//we need to make sure powernets are broken up properly and regenerated with the relay itself is broken
/obj/machinery/power/deck_relay/proc/drop_links()
	//not connected, whatever
	if(!connectionup && !connectiondown)
		return
	//merge_powernets can't be undone, so propagate from our cable instead. Skipped while powernets are being rebuilt anyway
	if(!SSmachines.powernet_is_defered())
		var/turf/T = get_turf(src)
		var/obj/structure/cable/C = T?.get_cable_node()
		if(C)
			propagate_network(C, new /datum/powernet)
		//with decks both above and below, those two were only joined through the relay
		if(connectionup && connectiondown)
			T = get_turf(connectionup)
			C = T?.get_cable_node()
			if(C)
				propagate_network(C, new /datum/powernet)
	//clear our associations
	if(connectionup)
		connectionup.connectiondown = null
		connectionup = null
	if(connectiondown)
		connectiondown.connectionup = null
		connectiondown = null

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
	if(!anchored || (stat & BROKEN))
		//don't even bother, we're broken after all.
		return FALSE

	if(!powernet)
		connect_to_network()

	//now try to find connection routes
	for(var/direction in list(DOWN, UP))
		var/turf/TD = get_zstep(src, direction)
		if(!TD)
			continue
		var/obj/machinery/power/deck_relay/matchingrelay = locate(/obj/machinery/power/deck_relay, TD)
		if(!matchingrelay || !matchingrelay.anchored || (matchingrelay.stat & BROKEN))
			continue
		if(direction == DOWN && (src.z in using_map.below_blocked_levels))
			continue
		if(direction == UP && (matchingrelay.z in using_map.below_blocked_levels))
			continue
		if(direction == UP)
			connectionup = matchingrelay
			matchingrelay.connectiondown = src
		if(direction == DOWN)
			connectiondown = matchingrelay
			matchingrelay.connectionup = src
	return TRUE

/obj/machinery/power/deck_relay/examine(mob/user)
	. = ..()
	var/good = span_green("Connected")
	var/bad = span_red("Disconnected")
	. += span_notice("[connectionup ? good : bad] relay UP.")
	. += span_notice("[connectiondown ? good : bad] relay DOWN.")
	. += span_notice("Alt Click to initiate a power cycle and reconnect grids between decks.")

/obj/machinery/power/deck_relay/click_alt(mob/living/user)	//Ctrl click is pull and it was annoying me
	if(TIMER_COOLDOWN_RUNNING(src, COOLDOWN_POWERSYSTEM_SCAN))
		to_chat(user, span_warning("\The [src] is still recalibrating."))
		return
	TIMER_COOLDOWN_START(src, COOLDOWN_POWERSYSTEM_SCAN, 10 SECONDS)
	to_chat(user, span_notice("You push the reset button."))
	find_and_connect()

/obj/machinery/power/deck_relay/atom_deconstruct(disassembled = TRUE)
	new /obj/item/stack/cable_coil/random(drop_location(), CABLE_CONSTRUCTIONS_COSTS)

/obj/machinery/power/deck_relay/attackby(obj/item/O, mob/user)
	if(default_unfasten_wrench(user, O, 40))
		if(anchored)
			find_and_connect()
		process()	//calling this updates the sprite as well as makes the powernet go brr. too many conditionals to update_icon()
		return TRUE

	if(O.has_tool_quality(TOOL_WIRECUTTER))
		if(stat & BROKEN)
			user.visible_message(span_warning("[user] is cutting out \the [src]!"), span_notice("You start to cut \the [src] completely out."))
			playsound(src, O.usesound, 50, 1)
			if(do_after(user, 2 SECONDS * O.toolspeed, target = src))
				user.visible_message(span_warning("[user] removes \the [src]."), span_notice("You finish removing \the [src] entirely."))
				message_admins("Deck Relay destroyed by [key_name(user, user.client)], [ADMIN_QUE(user)], [ADMIN_VERBOSEJMP(src)]",0,1)
				log_game("Deck Relay [AREACOORD(src)] destroyed by [key_name(user)]")
				investigate_log(span_red("destroyed") + " by [user.key] At [AREACOORD(src)]", "powernet")
				deconstruct()
			return
		else
			user.visible_message(span_warning("[user] is cutting up \the [src]!"), span_notice("You start to cut \the [src]."))
			playsound(src, O.usesound, 50, 1)
			if(do_after(user, 2 SECONDS * O.toolspeed, target = src))
				user.visible_message(span_notice("[user] mangles the wiring in \the [src]."), span_notice("You mangle the wires of \the [src]."))
				message_admins("Deck Relay damaged by [key_name(user, user.client)], [ADMIN_QUE(user)], [ADMIN_VERBOSEJMP(src)]",0,1)
				log_game("Deck Relay [AREACOORD(src)] damaged by [key_name(user)]")
				investigate_log(span_red("damaged") + " by [user.key] At [AREACOORD(src)]", "powernet")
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
		else
			to_chat(user, span_notice("This relay isn't damaged."))
			return
	. = ..()
