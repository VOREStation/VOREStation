// BUILDABLE SMES(Superconducting Magnetic Energy Storage) UNIT
//
// Last Change 2.8.2018 by Neerti. Also signing this is still dumb.
//
// This is subtype of SMES that should be normally used. It can be constructed, deconstructed and hacked.
// It also supports RCON System which allows you to operate it remotely, if properly set.

/// Fraction of a SMES's capacity that one metal rod bleeds off through a tesla bolt while the containment field is failing
#define SMES_ROD_BLEED 0.1
/// Power of the bolt a rod discharge throws, see tesla_zap()
#define SMES_ROD_ZAP_POWER 25 KILOWATTS
/// Below this percentage of charge a failing SMES's containment field stabilises
#define SMES_CONTAINMENT_SAFE 25

//MAGNETIC COILS - These things actually store and transmit power within the SMES. Different types have different
/obj/item/smes_coil
	name = "superconductive magnetic coil"
	desc = "The standard superconductive magnetic coil, with average capacity and I/O rating."
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "smes_coil"			// Just few icons patched together. If someone wants to make better icon, feel free to do so!
	w_class = ITEMSIZE_LARGE 			// It's LARGE (backpack size)
	var/ChargeCapacity = 6 MEGAWATTS	// 100 kWh
	var/IOCapacity = 250 KILOWATTS		// 250 kW

// 20% Charge Capacity, 60% I/O Capacity. Used for substation/outpost SMESs.
/obj/item/smes_coil/weak
	name = "basic superconductive magnetic coil"
	desc = "A cheaper model of superconductive magnetic coil. Its capacity and I/O rating are considerably lower."
	icon_state = "smes_coil_weak"
	ChargeCapacity = 1.2 MEGAWATTS		// 20 kWh
	IOCapacity = 150 KILOWATTS			// 150 kW

// Capacity Coils: High Capacity, Low Flow
/obj/item/smes_coil/super_capacity
	name = "superconductive capacitance coil"
	desc = "A specialised type of superconductive magnetic coil with a significantly stronger containment field, allowing for larger power storage. Its IO rating is much lower, however."
	icon_state = "smes_coil_capacitance"
	ChargeCapacity = 60 MEGAWATTS	// 1000 kWh
	IOCapacity = 50 KILOWATTS		// 50 kW

/obj/item/smes_coil/super_capacity/ultra
	name = "ultraconductive capacitance coil"
	desc = "A specialised type of superconductive magnetic coil with a significantly stronger containment field, allowing for larger power storage. Its IO rating is much lower, however."
	icon_state = "smes_coil_capacitance_ultra"
	ChargeCapacity = 120 MEGAWATTS			// 2000 kWh
	IOCapacity = 100 KILOWATTS				// 100 kW

/obj/item/smes_coil/super_capacity/hyper
	name = "hyperconductive capacitance coil"
	desc = "A specialised type of superconductive magnetic coil with a significantly stronger containment field, allowing for larger power storage. Its IO rating is much lower, however."
	icon_state = "smes_coil_capacitance_hyper"
	ChargeCapacity = 360 MEGAWATTS		// 6000 kWh
	IOCapacity = 200 KILOWATTS			// 200 kW

// Flow Coils: Low Capacity, High Flow
/obj/item/smes_coil/super_io
	name = "superconductive transmission coil"
	desc = "A specialised type of superconductive magnetic coil with reduced storage capabilites but vastly improved power transmission capabilities, making it useful in systems which require large throughput."
	icon_state = "smes_coil_transmission"
	ChargeCapacity = 600 KILOWATTS		// 10 kWh
	IOCapacity = 1 MEGAWATTS			// 1000 kW

/obj/item/smes_coil/super_io/ultra
	name = "ultraconductive transmission coil"
	desc = "A specialised type of superconductive magnetic coil with reduced storage capabilites but vastly improved power transmission capabilities, making it useful in systems which require large throughput."
	icon_state = "smes_coil_transmission_ultra"
	ChargeCapacity = 1.2 MEGAWATTS		// 20 kWh
	IOCapacity = 2 MEGAWATTS			// 2000 kW

/obj/item/smes_coil/super_io/hyper
	name = "hyperconductive transmission coil"
	desc = "A specialised type of superconductive magnetic coil with reduced storage capabilites but vastly improved power transmission capabilities, making it useful in systems which require large throughput."
	icon_state = "smes_coil_transmission_hyper"
	ChargeCapacity = 2.4 MEGAWATTS		// 40 kWh
	IOCapacity = 6 MEGAWATTS			// 6000 kW

// SMES SUBTYPES - THESE ARE MAPPED IN AND CONTAIN DIFFERENT TYPES OF COILS

// These are used on individual outposts as backup should power line be cut, or engineering outpost lost power.
// 1M Charge, 150K I/O
/obj/machinery/power/smes/buildable/outpost_substation/Initialize(mapload)
	. = ..()
	component_parts += new /obj/item/smes_coil/weak(src)
	recalc_coils()

// This one is pre-installed on engineering shuttle. Allows rapid charging/discharging for easier transport of power to outpost
// 11M Charge, 2.5M I/O
/obj/machinery/power/smes/buildable/power_shuttle/Initialize(mapload)
	. = ..()
	component_parts += new /obj/item/smes_coil/super_io(src)
	component_parts += new /obj/item/smes_coil/super_io(src)
	component_parts += new /obj/item/smes_coil(src)
	recalc_coils()

// Pre-installed and pre-charged SMES hidden from the station, for use in submaps.
/obj/machinery/power/smes/buildable/point_of_interest/Initialize(mapload)
	. = ..()
	charge = capacity // Should be enough for an individual POI.
	RCon = FALSE
	input_level = input_level_max
	output_level = output_level_max
	input_attempt = TRUE



// END SMES SUBTYPES

// SMES itself
/obj/machinery/power/smes/buildable
	/// 30M capacity, 1.5MW input/output when fully upgraded /w default coils
	var/max_coils = 6
	/// Current amount of installed coils
	var/cur_coils = 1
	/// If FALSE modifications can be done without discharging the SMES, at risk of critical failure.
	var/safeties_enabled = TRUE
	/// If TRUE a critical failure has occured and SMES explosion is imminent.
	var/failing = FALSE
	/// Cut to quickly discharge, at cost of "minor" electrical issues in output powernet.
	var/grounding = TRUE
	/// Cut to disable AI and remote control.
	var/RCon = TRUE
	/// RCON tag, change to show it on SMES Remote control console.
	var/RCon_tag = "NO_TAG"
	/// ID of our impending explosion, so we can interrupt it via fixing
	var/failure_timer
	charge = 0
	should_be_mapped = TRUE

/obj/machinery/power/smes/buildable/Destroy()
	deltimer(failure_timer)
	qdel(wires)
	wires = null
	for(var/datum/tgui_module/rcon/R in world)
		R.FindDevices()
	return ..()

// Proc: process()
// Parameters: None
// Description: Uses parent process, but if grounding wire is cut causes sparks to fly around.
// This also causes the SMES to quickly discharge, and has small chance of breaking lights connected to APCs in the powernet.
/obj/machinery/power/smes/buildable/process()
	if(!grounding && (Percentage() > 5))
		var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
		s.set_up(5, 1, src)
		s.start()
		charge -= (output_level_max * SMESRATE)
		if(prob(1)) // Small chance of overload occuring since grounding is disabled.
			apcs_overload(0,10)

	..()

// Proc: attack_ai()
// Parameters: None
// Description: AI requires the RCON wire to be intact to operate the SMES.
/obj/machinery/power/smes/buildable/attack_ai(mob/user)
	if(RCon)
		..()
	else // RCON wire cut
		to_chat(user, span_warning("Connection error: Destination Unreachable."))

	// Cyborgs standing next to the SMES can play with the wiring.
	if(isrobot(user) && Adjacent(user) && panel_open)
		wires.Interact(user)

// Proc: New()
// Parameters: None
// Description: Adds standard components for this SMES, and forces recalculation of properties.
/obj/machinery/power/smes/buildable/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/stack/cable_coil(src,30)
	set_wires(new /datum/wires/smes(src))

	// Allows for mapped-in SMESs with larger capacity/IO
	if(mapload)
		for(var/i = 1, i <= cur_coils, i++)
			component_parts += new /obj/item/smes_coil(src)
		recalc_coils()

// Proc: attack_hand()
// Parameters: None
// Description: Opens the UI as usual, and if cover is removed opens the wiring panel.
/obj/machinery/power/smes/buildable/attack_hand(mob/user)
	..()
	if(panel_open)
		wires.Interact(user)

/obj/machinery/power/smes/buildable/RefreshParts()
	recalc_coils()

// Proc: recalc_coils()
// Parameters: None
// Description: Updates properties (IO, capacity, etc.) of this SMES by checking internal components.
/obj/machinery/power/smes/buildable/proc/recalc_coils()
	if ((cur_coils <= max_coils) && (cur_coils >= 1))
		capacity = 0
		input_level_max = 0
		output_level_max = 0
		for(var/obj/item/smes_coil/C in component_parts)
			capacity += C.ChargeCapacity
			input_level_max += C.IOCapacity
			output_level_max += C.IOCapacity
		charge = between(0, charge, capacity)
		return 1
	return 0

	/* Proc: total_system_failure()
		Parameters: 2 (intensity - how strong the failure is, user - person which caused the failure)
		Description: SMESs store very large amount of power. If someone screws up (ie: Disables safeties and attempts to modify the SMES) very bad things happen.
		Bad things are based on charge percentage:
		-----------------
		up to 15  - Sparks, weak burn. Insulated gloves usually stop it.
		16 to 35  - More sparks, worse burn, weak EMP.
		36 to 60  - Strong shock (gloves only turn it into a burn), strong EMP, lights overload and the odd APC breaks.
		61 and up - Near-lethal shock, huge EMP, more broken APCs, and an even chance that the containment field starts to fail.
		-----------------
		A failing SMES keeps its charge and explodes when the countdown ends, unless it is stabilised first. See stabilise_containment().

		You could be a hero, pry up the floor tiles and get you some steel rods. What's the worse that could happen?
	*/

/obj/machinery/power/smes/buildable/proc/total_system_failure(intensity = 0, mob/living/user)
	if(!intensity || !istype(user))
		return

	// Insulated gloves only help against the weaker arcs
	var/protected = FALSE
	var/used_hand = BP_R_HAND
	var/mob/living/carbon/human/h_user = user
	if(istype(h_user))
		used_hand = h_user.hand ? BP_L_HAND : BP_R_HAND
		var/obj/item/clothing/gloves/G = h_user.gloves
		protected = G ? (G.siemens_coefficient == 0) : FALSE

	log_game("SMES FAILURE: <b>[AREACOORD(src)]</b> User: [user.ckey], Intensity: [intensity]/100")
	message_admins("SMES FAILURE: <b>[AREACOORD(src)]</b> User: [user.ckey], Intensity: [intensity]/100 - [ADMIN_COORDJMP(src)]")

	// Prepare our lightshow
	var/arc_size = "small"
	var/burn_text = "sparks and burns your hand as you touch the [src]!"
	var/sparks = 2
	var/glove_save = 0 // % chance insulated gloves stop the arc completely
	var/burn_damage = 0
	var/weaken_time = 0
	var/shock_damage = 0 // only used when the user is not protected, or if it is a meltdown
	var/list/emp_ranges
	var/apc_failure = 0 // % chance per APC
	var/apc_lights = 0 // % chance per APC
	var/apc_warning
	var/meltdown = FALSE

	switch(intensity)
		if(0 to 15) // Small overcharge
			glove_save = 80
			burn_damage = rand(5, 10)
			weaken_time = 2

		if(16 to 35) // Medium overcharge
			arc_size = "medium"
			burn_text = "sparks as you touch the [src], severely burning your hand!"
			sparks = 4
			glove_save = 25
			burn_damage = rand(10, 25)
			weaken_time = 5
			emp_ranges = list(1, 2, 3, 4)

		if(36 to 60) // Strong overcharge
			arc_size = "strong"
			burn_text = "sparks between you and [src], ignoring your gloves and burning your hand!"
			sparks = 7
			burn_damage = rand(25, 60)
			weaken_time = 8
			shock_damage = rand(35, 75)
			emp_ranges = list(6, 8, 12, 16)
			apc_failure = 1
			apc_lights = 10
			apc_warning = "Caution. Output regulator malfunction. Uncontrolled discharge detected."

		else // Massive overcharge. Remember, we have few gigajoules of electricity here.. Turn them into crispy toast.
			sparks = 10
			shock_damage = rand(150, 195)
			emp_ranges = list(32, 64, null, null)
			apc_failure = 5
			apc_lights = 25
			apc_warning = "Caution. Output regulator malfunction. Significant uncontrolled discharge detected."
			meltdown = TRUE

	var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
	s.set_up(sparks, 1, src)
	s.start()

	// What happens to the person who caused it
	if(meltdown)
		to_chat(user, span_danger("A massive electrical arc sparks between you and [src]. The last thing you can think about is \"Oh shit...\""))
		user.electrocute_act(shock_damage, src, def_zone = BP_TORSO)
	else if(protected && prob(glove_save))
		to_chat(user, span_warning("A [arc_size] electrical arc almost burns your hand. Luckily you had your gloves on!"))
	else if(shock_damage && !protected)
		to_chat(user, span_danger("A [arc_size] electrical arc sparks between you and [src], knocking you out for a while!"))
		user.electrocute_act(shock_damage, src, def_zone = BP_TORSO)
	else
		to_chat(user, span_danger("A [arc_size] electrical arc [burn_text]"))
		if(istype(h_user))
			h_user.adjustFireLossByPart(burn_damage, used_hand)
		else
			user.adjustFireLoss(burn_damage)
		user.Weaken(weaken_time)

	// What happens to everyone else
	if(emp_ranges)
		empulse(get_turf(src), emp_ranges[1], emp_ranges[2], emp_ranges[3], emp_ranges[4])
	if(apc_warning)
		apcs_overload(apc_failure, apc_lights)
		ping(apc_warning)

	// Containment failure, a failing SMES keeps its charge so there is something to bleed off, and something to explode
	if(meltdown && prob(50))
		// Added admin-notifications so they can stop it when griffed.
		log_game("SMES explosion imminent.")
		message_admins("SMES explosion imminent.")
		ping("DANGER! Magnetic containment field unstable! Containment field failure imminent! Conductive material can bleed the charge off to a ground.")
		failing = TRUE
		update_icon()
		// 3 to 5 minutes and then BAM! Up from literally a minute so people have a chance
		failure_timer = addtimer(CALLBACK(src, PROC_REF(containment_failure)), rand(180, 300) SECONDS, TIMER_STOPPABLE)
	else
		charge = 0

/// EnJoY tHe cOnSquenCes - no actually fuck you. you can fix this by throwing metal sticks.
/obj/machinery/power/smes/buildable/proc/rod_discharge(obj/item/stack/rods/rod)
	if(!failing || !rod.use(1))
		return FALSE
	charge = max(charge - capacity * SMES_ROD_BLEED, 0)
	visible_message(span_danger("A metal rod vaporises as a bolt of lightning arcs out of \the [src]!"))
	//UNGA BUNGA OH SHIT
	tesla_zap(src, 4, SMES_ROD_ZAP_POWER, FALSE, TRUE, MAXIMUM_TESLA_JUMPS - 1)
	if(Percentage() < SMES_CONTAINMENT_SAFE)
		stabilise_containment()
	return TRUE

/obj/machinery/power/smes/buildable/hitby(atom/movable/source, datum/thrownthing/throwingdatum)
	. = ..()
	if(failing && istype(source, /obj/item/stack/rods))
		rod_discharge(source)

/// The countdown ran out, and nothing stopped it
/obj/machinery/power/smes/buildable/proc/containment_failure()
	failure_timer = null
	if(!failing) // Admin can manually set this var back to 0 to stop overload, for use when griffed.
		update_icon()
		ping("Magnetic containment stabilised.")
		return
	ping("DANGER! Magnetic containment field failure in 3 ... 2 ... 1 ...")
	charge_explode()

/// Call this from anything that fixes an overload, it cancels the countdown
/obj/machinery/power/smes/buildable/proc/stabilise_containment()
	deltimer(failure_timer)
	failure_timer = null
	failing = FALSE
	update_icon()
	ping("Magnetic containment stabilised.")

// Proc: apcs_overload()
// Parameters: 2 (failure_chance - chance to actually break the APC, overload_chance - Chance of breaking lights)
// Description: Damages output powernet by power surge. Destroys few APCs and lights, depending on parameters.
/obj/machinery/power/smes/buildable/proc/apcs_overload(failure_chance, overload_chance)
	if (!powernet)
		return

	for(var/obj/machinery/power/terminal/T in powernet.nodes)
		if(istype(T.master, /obj/machinery/power/apc))
			var/obj/machinery/power/apc/A = T.master
			if (prob(overload_chance))
				A.overload_lighting()
			if (prob(failure_chance))
				A.set_broken()

// Proc: update_icon()
// Parameters: None
// Description: Allows us to use special icon overlay for critical SMESs
/obj/machinery/power/smes/buildable/update_icon()
	if (failing)
		cut_overlays()
		var/paintjob = legacy ? "legacy" : ""
		add_overlay("smes-crit[paintjob]")
	else
		..()

// Proc: attackby()
// Parameters: 2 (W - object that was used on this machine, user - person which used the object)
// Description: Handles tool interaction. Allows deconstruction/upgrading/fixing.
/obj/machinery/power/smes/buildable/attackby(obj/item/W, mob/user)
	// No more disassembling of overloaded SMESs. You broke it, now enjoy the consequences. //bad game design is unrecoverable situations. let players play a game my guy
	if (failing)
		if(istype(W, /obj/item/stack/rods) && rod_discharge(W))
			return
		to_chat(user, span_danger("The [src]'s indicator lights are flashing wildly. It seems to be overloaded! Touching it now is probably not a good idea, but something conductive might bleed the charge off..."))
		return
	// If parent returned 1:
	// - Hatch is open, so we can modify the SMES
	// - No action was taken in parent function (terminal de/construction atm).
	if (..())

		// Multitool - change RCON tag
		if(istype(W, /obj/item/multitool))
			var/newtag = tgui_input_text(user, "Enter new RCON tag. Use \"NO_TAG\" to disable RCON or leave empty to cancel.", "SMES RCON system", "", MAX_NAME_LEN)
			if(!newtag)
				return
			for(var/obj/machinery/power/smes/buildable/smes in GLOB.smeses)
				if(smes.RCon_tag == newtag)
					to_chat(user, span_warning("The entered RCON tag [newtag] already exists. Aborting."))
					return
			RCon_tag = newtag
			to_chat(user, span_notice("You changed the RCON tag to: [newtag]"))
			return
		// Charged above 1% and safeties are enabled.
		if((charge > (capacity/100)) && safeties_enabled)
			to_chat(user, span_warning("The safety circuit of [src] is preventing modifications while there is charge stored!"))
			return

		if (output_attempt || input_attempt)
			to_chat(user, span_warning("Turn off the [src] first!"))
			return

		// Probability of failure if safety circuit is disabled (in %)
		var/failure_probability = round((charge / capacity) * 100)

		// If failure probability is below 5% it's usually safe to do modifications
		if (failure_probability < 5)
			failure_probability = 0

		// Crowbar - Disassemble the SMES.
		if(W.has_tool_quality(TOOL_CROWBAR))
			if (terminals.len)
				to_chat(user, span_warning("You have to disassemble the terminal first!"))
				return

			playsound(src, W.usesound, 50, 1)
			to_chat(user, span_warning("You begin to disassemble the [src]!"))
			if (do_after(user, (10 SECONDS * cur_coils) * W.toolspeed, target = src)) // More coils = takes longer to disassemble. It's complex so largest one with 5 coils will take 50s with a normal crowbar

				if (failure_probability && prob(failure_probability))
					total_system_failure(failure_probability, user)
					return

				to_chat(user, span_red("You have disassembled the SMES cell!"))
				dismantle()
				return

		// Superconducting Magnetic Coil - Upgrade the SMES
		else if(istype(W, /obj/item/smes_coil))
			if (cur_coils < max_coils)

				if (failure_probability && prob(failure_probability))
					total_system_failure(failure_probability, user)
					return

				to_chat(user, "You install the coil into the SMES unit!")
				user.drop_item()
				cur_coils ++
				component_parts += W
				W.loc = src
				recalc_coils()
			else
				to_chat(user, span_red("You can't insert more coils into this SMES unit!"))
