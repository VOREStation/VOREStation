// the SMES
// stores power

GLOBAL_LIST_EMPTY(smeses)

//# define SMESMAXCHARGELEVEL 250 KILOWATTS Unused
//# define SMESMAXOUTPUT 250 KILOWATTS Unused

/obj/machinery/power/smes
	name = "power storage unit"
	desc = "A high-capacity superconducting magnetic energy storage (SMES) unit."
	icon_state = "smes"
	density = TRUE
	anchored = TRUE
	unacidable = TRUE
	use_power = USE_POWER_OFF
	circuit = /obj/item/circuitboard/smes
	clicksound = "switch"
	/// maximum charge
	var/capacity = 5 MEGAWATTS
	/// actual charge
	var/charge = 1 MEGAWATTS

	/// TRUE = attempting to charge, FALSE = not attempting to charge
	var/input_attempt = FALSE
	/// TRUE = actually inputting, FALSE = not inputting
	var/inputting = FALSE
	/// amount of power the SMES attempts to charge by
	var/input_level = 50 KILOWATTS
	/// cap on input_level
	var/input_level_max = 200 KILOWATTS
	/// amount of charge available from input last tick
	var/input_available = 0
	/// TRUE = attempting to output, FALSE = not attempting to output
	var/output_attempt = TRUE
	/// TRUE = actually outputting, FALSE = not outputting
	var/outputting = FALSE
	/// amount of power the SMES attempts to output
	var/output_level = 50 KILOWATTS
	/// cap on output_level
	var/output_level_max = 200 KILOWATTS
	/// amount of power actually outputted. may be less than output_level if the powernet returns excess power
	var/output_used = 0

	//Holders for powerout event.
	var/last_output_attempt	= 0
	var/last_input_attempt	= 0
	var/last_charge			= 0

	//For icon overlay updates
	var/last_disp
	var/last_chrg
	var/last_onln

	///accumulated damage
	var/damage = 0
	///death cap
	var/maxdamage = 500

	var/input_cut = FALSE
	var/input_pulsed = FALSE
	var/output_cut = FALSE
	var/output_pulsed = FALSE
	var/target_load = 0

	var/name_tag = null
	///Suggestions about how to avoid clickspam building several terminals accepted!
	var/building_terminal = FALSE
	var/list/terminals = list()
	/// If this is set to 0 it will send out warning on New()
	var/should_be_mapped = FALSE
	/// If true, suspends all I/O.
	var/grid_check = FALSE
	/// are we really special (disable manipulating SMES iconstate)
	var/snowflaked = FALSE
	/// are we legacy or not? only for the most curmudged of engineering
	var/legacy = FALSE

/obj/machinery/power/smes/drain_power(drain_check, surge, amount = 0)

	if(drain_check)
		return TRUE

	var/smes_amt = min((amount * SMESRATE), charge)
	charge -= smes_amt
	return smes_amt / SMESRATE

/obj/machinery/power/smes/Initialize(mapload)
	. = ..()
	GLOB.smeses += src
	add_nearby_terminals()
	if(!check_terminals())
		stat |= BROKEN
		return
	update_icon()
	if(!powernet)
		connect_to_network()
	if(!should_be_mapped)
		WARNING("Non-buildable or Non-magical SMES at [AREACOORD(src)]")
	if(mapload)
		return INITIALIZE_HINT_LATELOAD

/obj/machinery/power/smes/LateInitialize()
	apply_mapped_upgrades()
	apply_mapped_settings()

// Only the buildable smes type checks for mapped updates
/obj/machinery/power/smes/buildable/apply_mapped_upgrades()
	// Detect new coils placed by mappers
	var/list/parts_found = list()
	for(var/i = 1, i <= loc.contents.len, i++)
		var/obj/item/W = loc.contents[i]
		if(istype(W, /obj/item/smes_coil))
			parts_found.Add(W)
	// If any coils are on us, clear base coils and rebuild using these ones
	if(parts_found.len == 0)
		return
	while(TRUE)
		var/obj/item/smes_coil/C = locate(/obj/item/smes_coil) in component_parts
		if(isnull(C))
			break
		component_parts.Remove(C)
		qdel(C)
		cur_coils--
	// Rebuild from mapper's coils
	for(var/i = 1, i <= parts_found.len, i++)
		if (cur_coils < max_coils)
			var/obj/item/W = parts_found[i]
			cur_coils++
			component_parts.Add(W)
			W.forceMove(src)
	RefreshParts()

// Allows subtypes to configue the smes for different input/output rates, and level of starting charge
/obj/machinery/power/smes/proc/apply_mapped_settings()
	return

/obj/machinery/power/smes/Destroy()
	for(var/obj/machinery/power/terminal/T in terminals)
		T.master = null
	terminals = null
	GLOB.smeses -= src
	return ..()

/obj/machinery/power/smes/proc/add_nearby_terminals()
	for(var/d in GLOB.cardinal)
		var/turf/T = get_step(src, d)
		for(var/obj/machinery/power/terminal/term in T)
			if(term && term.dir == turn(d, 180) && !term.master)
				terminals |= term
				term.master = src
				term.connect_to_network()

/obj/machinery/power/smes/proc/check_terminals()
	if(!terminals.len)
		return FALSE
	return TRUE

/obj/machinery/power/smes/add_avail(amount)
	if(..(amount))
		powernet.smes_newavail += amount
		return TRUE
	return FALSE

/obj/machinery/power/smes/disconnect_terminal(obj/machinery/power/terminal/term)
	terminals -= term
	term.master = null

/obj/machinery/power/smes/update_icon()
	cut_overlays()
	icon_state = "[initial(icon_state)]"	//more sanity than anything else.
	var/paintjob = legacy ? "legacy" : ""

	if(stat & BROKEN)
		icon_state = "[icon_state]-off[paintjob]"	//for the "hybrid"/fancy SMES units mostly since they have a working screen animation
		return
	if(panel_open)
		icon_state = "[icon_state]-o[paintjob]"
		return	//effectively off, but visually update.

	add_overlay("[icon_state]-op[outputting][paintjob]")

	if(inputting == 2)
		add_overlay("[icon_state]-oc2[paintjob]")
	else if (inputting == 1)
		add_overlay("[icon_state]-oc1[paintjob]")
	else
		if(input_attempt)
			add_overlay("[icon_state]-oc0[paintjob]")

	var/clevel = chargedisplay()
	if(clevel>0)
		add_overlay("[icon_state]-og[clevel][paintjob]")
	return

/obj/machinery/power/smes/proc/chargedisplay()
	return round(5.5*charge/(capacity ? capacity : 5 MEGAWATTS))

/obj/machinery/power/smes/proc/input_power(percentage, obj/machinery/power/terminal/term)
	var/to_input = target_load * (percentage/100)
	to_input = between(0, to_input, target_load)
	if(percentage == 100)
		inputting = 2
	else if(percentage)
		inputting = 1
	// else inputting = 0, as set in process()

	var/inputted = term.powernet.draw_power(min(to_input, input_level - input_available))
	add_charge(inputted)
	input_available += inputted
	return inputted

// Mostly in place due to child types that may store power in other way (PSUs)
/obj/machinery/power/smes/proc/add_charge(amount)
	charge += amount*SMESRATE

/obj/machinery/power/smes/proc/remove_charge(amount)
	charge -= amount*SMESRATE

/obj/machinery/power/smes/process()
	if(stat & BROKEN)	return

	// only update icon if state changed
	if(last_disp != chargedisplay() || last_chrg != inputting || last_onln != outputting)
		update_icon()
	//store machine state to see if we need to update the icon overlays
	last_disp = chargedisplay()
	last_chrg = inputting
	last_onln = outputting
	input_available = 0

	//inputting
	if(input_attempt && (!input_pulsed && !input_cut) && !grid_check)
		target_load = CLAMP((capacity-charge)/SMESRATE, 0, input_level)	// Amount we will request from the powernet.
		var/input_available = FALSE
		for(var/obj/machinery/power/terminal/term in terminals)
			if(!term.powernet)
				continue
			input_available = TRUE
			term.powernet.smes_demand += target_load
			term.powernet.inputting.Add(term)
		if(!input_available)
			target_load = 0 // We won't input any power without powernet connection.
		inputting = 0

	output_used = 0
	//outputting
	if(output_attempt && (!output_pulsed && !output_cut) && powernet && charge && !grid_check)
		output_used = min( charge/SMESRATE, output_level)		//limit output to that stored
		remove_charge(output_used)			// reduce the storage (may be recovered in /restore() if excessive)
		add_avail(output_used)				// add output to powernet (smes side)
		outputting = 2
	else if(!powernet || !charge)
		outputting = 1
	else
		output_used = 0

// called after all power processes are finished
// restores charge level to smes if there was excess this ptick
/obj/machinery/power/smes/proc/restore(percent_load)
	if(stat & BROKEN)
		return

	if(!outputting)
		output_used = 0
		return

	var/total_restore = output_used * (percent_load / 100) // First calculate amount of power used from our output
	total_restore = between(0, total_restore, output_used) // Now clamp the value between 0 and actual output, just for clarity.
	total_restore = output_used - total_restore			   // And, at last, subtract used power from outputted power, to get amount of power we will give back to the SMES.

	// now recharge this amount
	var/clev = chargedisplay()

	add_charge(total_restore)				// restore unused power
	powernet.netexcess -= total_restore		// remove the excess from the powernet, so later SMESes don't try to use it

	output_used -= total_restore

	if(clev != chargedisplay() ) //if needed updates the icons overlay
		update_icon()
	return

//Will return TRUE on failure
/obj/machinery/power/smes/proc/make_terminal(const/mob/user, obj/item/stack/cable_coil/coil)
	if (user.loc == loc)
		to_chat(user, span_filter_notice(span_warning("You must not be on the same tile as the [src].")))
		return TRUE

	//Direction the terminal will face to
	var/tempDir = get_dir(user, src)
	switch(tempDir)
		if (NORTHEAST, SOUTHEAST)
			tempDir = EAST
		if (NORTHWEST, SOUTHWEST)
			tempDir = WEST
	var/turf/tempLoc = get_step(src, reverse_direction(tempDir))
	if (istype(tempLoc, /turf/space))
		to_chat(user, span_filter_notice(span_warning("You can't build a terminal on space.")))
		return TRUE
	else if (istype(tempLoc))
		if(!tempLoc.is_plating())
			to_chat(user, span_filter_notice(span_warning("You must remove the floor plating first.")))
			return TRUE
	if(check_terminal_exists(tempLoc, user, tempDir))
		return TRUE
	to_chat(user, span_filter_notice(span_notice("You start adding cable to the [src].")))
	if(do_after(user, 5 SECONDS, target = src))
		if(check_terminal_exists(tempLoc, user, tempDir))
			return TRUE
		// The cable is only spent once we know the terminal is really going down
		if(QDELETED(coil) || !coil.apply_wiring(CABLE_CONSTRUCTIONS_COSTS))
			to_chat(user, span_filter_notice(span_warning("You need more cables.")))
			return TRUE
		var/obj/machinery/power/terminal/term = new/obj/machinery/power/terminal(tempLoc)
		term.set_dir(tempDir)
		term.master = src
		term.connect_to_network()
		terminals |= term
		return FALSE
	return TRUE

/obj/machinery/power/smes/proc/check_terminal_exists(turf/location, mob/user, direction)
	for(var/obj/machinery/power/terminal/term in location)
		if(term.dir == direction)
			to_chat(user, span_filter_notice(span_notice("There is already a terminal here.")))
			return TRUE
	return FALSE

/obj/machinery/power/smes/draw_power(amount)
	var/drained = 0
	for(var/obj/machinery/power/terminal/term in terminals)
		if(!term.powernet)
			continue
		if((amount - drained) <= 0)
			return FALSE
		drained += term.powernet.draw_power(amount - drained)
	return drained


/obj/machinery/power/smes/attack_ai(mob/user)
	add_hiddenprint(user)
	tgui_interact(user)

/obj/machinery/power/smes/attack_hand(mob/user)
	add_fingerprint(user)
	tgui_interact(user)


/obj/machinery/power/smes/attackby(obj/item/W as obj, mob/user as mob)
	if(default_deconstruction_screwdriver(user, W))
		return FALSE

	if (!panel_open)
		//because I know people will get upset if they can't customize it back. They always do.
		if(W.has_tool_quality(TOOL_MULTITOOL) && !snowflaked)
			var/confirmation = tgui_alert(user, "Change the appearance of this SMES unit?", "Confirmation", list("Yes", "No"))
			if(confirmation == "Yes")
				legacy = !legacy
				visible_message(\
				span_filter_notice(span_notice("[user.name] shifts the [src] to the [legacy ? "legacy" : "modern"] look.")),\
				span_filter_notice(span_notice("You change the look of the the [src]."))
				)
				update_icon()
			return FALSE
		else
			to_chat(user, span_filter_notice(span_warning("You need to open access hatch on [src] first!")))
			return FALSE

	if(istype(W, /obj/item/fusion_coil))
		var/obj/item/fusion_coil/FC = W
		if(!(FC.coil_charged || FC.coil_charge))
			to_chat(user, span_filter_notice("\The [FC] has no charge remaining."))
			return FALSE
		else if(charge + FC.coil_charge > capacity)
			to_chat(user, span_filter_notice("\The [FC] has too much charge stored to safely recharge \the [src]."))
			return FALSE
		else
			playsound(src, 'sound/effects/lightning_chargeup.ogg', 75, 0, 1)
			if(do_after(user, 10 SECONDS, target = src))
				to_chat(user, span_filter_notice("You successfully recharge \the [src] with \the [FC]. It is now depleted."))
				charge += FC.coil_charge
				FC.coil_charge = 0
				FC.coil_charged = FALSE
				FC.name = "depleted [FC.name]"
				FC.update_icon()
				return FALSE

	else if(W.has_tool_quality(TOOL_WELDER))
		var/obj/item/weldingtool/WT = W.get_welder()
		if(!WT.isOn())
			to_chat(user, span_filter_notice("Turn on \the [WT] first!"))
			return FALSE
		if(!damage)
			to_chat(user, span_filter_notice("\The [src] is already fully repaired."))
			return FALSE
		if(WT.remove_fuel(0,user) && do_after(user, damage, target = src))
			to_chat(user, span_filter_notice("You repair all structural damage to \the [src]"))
			damage = 0
		return FALSE

	else if((W.has_tool_quality(TOOL_CABLE_COIL)) && !building_terminal)
		building_terminal = TRUE
		var/obj/item/stack/cable_coil/CC = W
		if(CC.get_amount() < CABLE_CONSTRUCTIONS_COSTS) // early nag, so we don't start a 5s do_after for nothing
			to_chat(user, span_filter_notice(span_warning("You need more cables.")))
			building_terminal = FALSE
			return FALSE
		if(make_terminal(user, CC))
			building_terminal = FALSE
			return FALSE
		building_terminal = FALSE
		user.visible_message(\
				span_filter_notice(span_notice("[user.name] has added cables to the [src].")),\
				span_filter_notice(span_notice("You added cables to the [src].")))
		stat = 0
		if(!powernet)
			connect_to_network()
		return FALSE

	else if(W.has_tool_quality(TOOL_WIRECUTTER) && !building_terminal)
		building_terminal = TRUE
		var/obj/machinery/power/terminal/term
		for(var/obj/machinery/power/terminal/T in get_turf(user))
			if(T.master == src)
				term = T
				break
		if(!term)
			to_chat(user, span_filter_notice(span_warning("There is no terminal on this tile.")))
			building_terminal = FALSE
			return FALSE
		var/turf/tempTDir = get_turf(term)
		if (istype(tempTDir))
			if(!tempTDir.is_plating())
				to_chat(user, span_filter_notice(span_warning("You must remove the floor plating first.")))
			else
				to_chat(user, span_filter_notice(span_notice("You begin to cut the cables...")))
				playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
				if(do_after(user, 5 SECONDS * W.toolspeed, target = src))
					if (prob(50) && electrocute_mob(user, term.powernet, term))
						var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
						s.set_up(5, 1, src)
						s.start()
						building_terminal = FALSE
						if(user.stunned)
							return FALSE
					new /obj/item/stack/cable_coil(loc, CABLE_CONSTRUCTIONS_COSTS)
					user.visible_message(\
						span_filter_notice(span_notice("[user.name] cut the cables and dismantled the power terminal.")),\
						span_filter_notice(span_notice("You cut the cables and dismantle the power terminal.")))
					terminals -= term
					qdel(term)
		building_terminal = FALSE
		return FALSE
	return TRUE

/obj/machinery/power/smes/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Smes", name)
		ui.open()

/obj/machinery/power/smes/tgui_data()
	var/list/data = list(
		"capacity" = capacity,
		"capacityPercent" = round(100*charge/capacity, 0.1),
		"charge" = charge,
		"inputAttempt" = input_attempt,
		"inputting" = inputting,
		"inputLevel" = input_level,
		"inputLevel_text" = DisplayPower(input_level),
		"inputLevelMax" = input_level_max,
		"inputAvailable" = input_available,
		"outputAttempt" = output_attempt,
		"outputting" = outputting,
		"outputLevel" = output_level,
		"outputLevel_text" = DisplayPower(output_level),
		"outputLevelMax" = output_level_max,
		"outputUsed" = output_used,
	)
	return data

/obj/machinery/power/smes/proc/Percentage()
	if(!capacity)
		return 0
	return round(100.0*charge/capacity, 0.1)

/obj/machinery/power/smes/tgui_act(action, params)
	if(..())
		return TRUE
	switch(action)
		if("tryinput")
			inputting(!input_attempt)
			update_icon()
			. = TRUE
		if("tryoutput")
			outputting(!output_attempt)
			if(output_attempt)
				playsound(loc, 'sound/effects/contactor_on.ogg', 50, FALSE)
			else
				playsound(loc, 'sound/effects/contactor_off.ogg', 50, FALSE)
			update_icon()
			. = TRUE
		if("input")
			tgui_set_io(SMES_TGUI_INPUT, params["target"], text2num(params["adjust"]))
		if("output")
			tgui_set_io(SMES_TGUI_OUTPUT, params["target"], text2num(params["adjust"]))

/obj/machinery/power/smes/proc/tgui_set_io(io, target, adjust)
	if(target == "min")
		target = 0
		. = TRUE
	else if(target == "max")
		switch(io)
			if(SMES_TGUI_INPUT)
				target = input_level_max
			if(SMES_TGUI_OUTPUT)
				target = output_level_max
		. = TRUE
	else if(adjust)
		switch(io)
			if(SMES_TGUI_INPUT)
				target = input_level + adjust
			if(SMES_TGUI_OUTPUT)
				target = output_level + adjust
		. = TRUE
	else if(text2num(target) != null)
		target = text2num(target)
		. = TRUE
	if(.)
		switch(io)
			if(SMES_TGUI_INPUT)
				set_input(target)
			if(SMES_TGUI_OUTPUT)
				set_output(target)


/obj/machinery/power/smes/proc/inputting(do_input)
	input_attempt = do_input
	if(!input_attempt)
		inputting = 0

/obj/machinery/power/smes/proc/outputting(do_output)
	output_attempt = do_output
	if(!output_attempt)
		outputting = 0

/// we'll bang, ok?
/obj/machinery/power/smes/proc/charge_explode()
	var/blast = Percentage() / 100
	explosion(get_turf(src), round(blast), round(2 * blast), max(1, round(4 * blast)), round(8 * blast))
	/*		  D/H/L/F
	76-100% = 1/2/4/8
	41-75%	= 1/2/3/6
	11-40%	= 0/1/2/3
	6-10%	= 0/0/1/1
	0-5%	= 0/0/1/0
	There'll always be a small explosion
	*/
	qdel(src) // we want to ensure the SMES is deleted.

/obj/machinery/power/smes/take_damage(amount)
	amount = max(0, round(amount))
	damage += amount
	if(damage > maxdamage)
		visible_message(span_filter_notice(span_danger("\The [src] explodes in large shower of sparks and smoke!")))
		charge_explode()

/obj/machinery/power/smes/emp_act(severity, recursive)
	. = ..()
	if (. & EMP_PROTECT_SELF)
		return
	inputting(rand(0,1))
	outputting(rand(0,1))
	output_level = rand(0, output_level_max)
	input_level = rand(0, input_level_max)
	charge -= 1 MEGAWATTS/severity
	if (charge < 0)
		charge = 0
	update_icon()

/obj/machinery/power/smes/bullet_act(obj/item/projectile/Proj)
	take_damage(Proj.get_structure_damage())

/obj/machinery/power/smes/ex_act(severity)
	// Two strong explosions will destroy a SMES.
	// Given the SMES creates another explosion on it's destruction it sounds fairly reasonable.
	take_damage(250 / severity)

/obj/machinery/power/smes/examine(mob/user)
	. = ..()
	. += span_notice("The service hatch is [panel_open ? "open" : "closed"].")
	if(!damage)
		return
	var/damage_percentage = round((damage / maxdamage) * 100)
	switch(damage_percentage)
		if(75 to INFINITY)
			. += span_filter_notice(span_danger("It's casing is severely damaged, and sparking circuitry may be seen through the holes!"))
		if(50 to 74)
			. += span_filter_notice(span_notice("It's casing is considerably damaged, and some of the internal circuits appear to be exposed!"))
		if(25 to 49)
			. += span_filter_notice(span_notice("It's casing is quite seriously damaged."))
		if(0 to 24)
			. += span_filter_notice("It's casing has some minor damage.")


// Proc: toggle_input()
// Parameters: None
// Description: Switches the input on/off depending on previous setting
/obj/machinery/power/smes/proc/toggle_input()
	inputting(!input_attempt)
	update_icon()

// Proc: toggle_output()
// Parameters: None
// Description: Switches the output on/off depending on previous setting
/obj/machinery/power/smes/proc/toggle_output()
	outputting(!output_attempt)
	update_icon()

// Proc: set_input()
// Parameters: 1 (new_input - New input value in Watts)
// Description: Sets input setting on this SMES. Trims it if limits are exceeded.
/obj/machinery/power/smes/proc/set_input(new_input = 0)
	input_level = between(0, new_input, input_level_max)
	update_icon()

// Proc: set_output()
// Parameters: 1 (new_output - New output value in Watts)
// Description: Sets output setting on this SMES. Trims it if limits are exceeded.
/obj/machinery/power/smes/proc/set_output(new_output = 0)
	output_level = between(0, new_output, output_level_max)
	update_icon()

/obj/machinery/power/smes/buildable/hybrid
	name = "hybrid power storage unit"
	desc = "A high-capacity superconducting magnetic energy storage (SMES) unit, modified with alien technology to generate small amounts of power from seemingly nowhere."
	icon = 'icons/obj/machines/power/structures/alien_smes.dmi'
	snowflaked = TRUE
	var/recharge_rate = 10 KILOWATTS

/obj/machinery/power/smes/buildable/hybrid/attackby(obj/item/W as obj, mob/user as mob)
	if(W.has_tool_quality(TOOL_SCREWDRIVER) || W.has_tool_quality(TOOL_WIRECUTTER))
		to_chat(user,span_warning("\The [src] full of weird alien technology that's best not messed with."))
		return FALSE

/obj/machinery/power/smes/buildable/hybrid/process()
	//add_charge lets it play nice with the powernet system accounting
	if(!(stat & BROKEN))
		add_charge(between(0, (capacity - charge) / SMESRATE, recharge_rate))
	..()
