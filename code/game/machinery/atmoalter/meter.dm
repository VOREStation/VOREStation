/obj/machinery/meter
	name = "digital gas meter"
	desc = "This device attaches to a pipe, and provide a readout of the contents pressure and temperature."
	icon = 'icons/obj/meter.dmi'
	icon_state = "meterX"
	var/obj/machinery/atmospherics/pipe/target = null
	var/list/pipes_on_turf = list()
	anchored = TRUE
	power_channel = ENVIRON
	var/frequency = 0
	var/id
	var/open = FALSE
	use_power = USE_POWER_IDLE
	idle_power_usage = 15

/obj/machinery/meter/Initialize(mapload, pipe_layer_selected)
	. = ..()
	if (!target)
		target = select_target()
		align_to_target()

/obj/machinery/meter/Destroy()
	pipes_on_turf.Cut()
	target = null
	return ..()

/obj/machinery/meter/proc/select_target()
	var/obj/machinery/atmospherics/pipe/P
	for(P in loc)
		if(!P.hides_under_flooring())
			break
	if(!P)
		P = locate(/obj/machinery/atmospherics/pipe) in loc
	return P

/obj/machinery/meter/process()
	if(!target)
		icon_state = "meterX"
		return 0

	if(stat & (BROKEN|NOPOWER))
		icon_state = "meter0"
		return 0

	var/datum/gas_mixture/environment = target.return_air()
	if(!environment)
		icon_state = "meterX"
		return 0

	var/env_pressure = environment.return_pressure()
	if(env_pressure <= 0.15*ONE_ATMOSPHERE)
		icon_state = "meter0"
	else if(env_pressure <= 1.8*ONE_ATMOSPHERE)
		var/val = round(env_pressure/(ONE_ATMOSPHERE*0.3) + 0.5)
		icon_state = "meter1_[val]"
	else if(env_pressure <= 30*ONE_ATMOSPHERE)
		var/val = round(env_pressure/(ONE_ATMOSPHERE*5)-0.35) + 1
		icon_state = "meter2_[val]"
	else if(env_pressure <= 59*ONE_ATMOSPHERE)
		var/val = round(env_pressure/(ONE_ATMOSPHERE*5) - 6) + 1
		icon_state = "meter3_[val]"
	else
		icon_state = "meter4"

	if(frequency)
		var/datum/radio_frequency/radio_connection = SSradio.return_frequency(frequency)

		if(!radio_connection) return
		var/datum/signal/signal = new
		signal.source = src
		signal.transmission_method = TRANSMISSION_RADIO
		signal.data = list(
			"tag" = id,
			"device" = "AM",
			"pressure" = round(env_pressure, 0.01),
			"temperature" = round(environment.temperature, 0.01),
			"sigtype" = "status"
		)
		radio_connection.post_signal(src, signal)

/obj/machinery/meter/examine(mob/user)
	. = ..()

	if(get_dist(user, src) > 6 && !(isAI(user) || isobserver(user)))
		. += span_warning("You are too far away to read it.")

	else if(stat & (NOPOWER|BROKEN))
		. += span_warning("The display is off.")

	else if(target)
		var/datum/gas_mixture/environment = target.return_air()
		if(environment)
			. += span_notice("The pressure gauge reads [round(environment.return_pressure(), 0.01)] kPa; [round(environment.temperature,0.01)]K ([round(environment.temperature-T0C,0.01)]&deg;C)")
		else
			. += span_notice("The sensor error light is blinking.")
	else
		. += span_notice("The connect error light is blinking.")

/obj/machinery/meter/Click()

	if(ishuman(usr) || isAI(usr)) // ghosts can call ..() for examine
		var/mob/living/L = usr
		if(!L.get_active_hand() || !L.Adjacent(src))
			usr.examinate(src)
			return 1

	return ..()

/obj/machinery/meter/attackby(obj/item/W, mob/user)
	if(W.has_tool_quality(TOOL_WRENCH))
		playsound(src, W.usesound, 50, 1)
		to_chat(user, span_notice("You begin to unfasten \the [src]..."))
		if(do_after(user, 4 SECONDS * W.toolspeed, target = src))
			user.visible_message( \
				span_infoplain(span_bold("\The [user]") + " unfastens \the [src]."), \
				span_notice("You have unfastened \the [src]."), \
				"You hear ratchet.")
			new /obj/item/pipe_meter(get_turf(src))
			qdel(src)
			return

	if(W.has_tool_quality(TOOL_SCREWDRIVER))
		playsound(src, W.usesound, 50, 1)
		to_chat(user, span_notice("You have [open ? "closed" : "opened"] the maintenance panel for [src]."))
		open = !open
		return

	if(W.has_tool_quality(TOOL_MULTITOOL))
		if(open) // For setting up the meter to be used by other devices over radio.
			id = tgui_input_text(user, "Please insert an ID tag for [src], example 'exhaust_pipe'.", "Set ID Tag", id, MAX_NAME_LEN)
			var/obj/item/multitool/tool = W
			tool.connectable = src
			return

		for(var/obj/machinery/atmospherics/pipe/P in loc)
			pipes_on_turf |= P
		if(!pipes_on_turf.len)
			return
		target = pipes_on_turf[1]
		pipes_on_turf.Remove(target)
		pipes_on_turf.Add(target)
		align_to_target()
		to_chat(user, span_notice("Pipe meter set to moniter \the [target]."))
		return

	return ..()

/obj/machinery/meter/proc/align_to_target()
	// Use offsets instead of custom icons
	switch(target?.piping_layer)
		if(PIPING_LAYER_SUPPLY)
			pixel_x = -4
			pixel_y = -4
		if(PIPING_LAYER_SCRUBBER)
			pixel_x = 4
			pixel_y = 4
		if(PIPING_LAYER_FUEL)
			pixel_x = 8
			pixel_y = 8
		if(PIPING_LAYER_AUX)
			pixel_x = -8
			pixel_y = -8
		else
			pixel_x = 0
			pixel_y = 0

// TURF METER - REPORTS A TILE'S AIR CONTENTS

/obj/machinery/meter/turf/select_target()
	return loc

/obj/machinery/meter/turf/attackby(obj/item/W, mob/user)
	return

///Gas Monitoring Specific Meters
/obj/machinery/meter/preset
	///1444
	frequency = ATMOMETER_FREQ

/obj/machinery/meter/preset/dist_main_meter
	name = "Distribution Meter"
	id = "dist_main_meter"

/obj/machinery/meter/preset/scrub_main_meter
	name = "Waste In Loop Meter"
	id = "scrub_main_meter"

/obj/machinery/meter/preset/mair_main_meter
	name = "Standard Air Mix Tank Meter"
	id = "mair_main_meter"

/obj/machinery/meter/preset/aux_mix_meter
	name = "Gas Mixing Meter"
	id = "aux_mix_meter"

/obj/machinery/meter/preset/n2_tank
	name = "Nitrogen Tank Meter"
	id = "n2_tank"

/obj/machinery/meter/preset/o2_tank
	name = "Oxygen Tank Meter"
	id = "o2_tank"

/obj/machinery/meter/preset/no2_tank
	name = "Nitrous Oxide Tank Meter"
	id = "no2_tank"

/obj/machinery/meter/preset/phoron_tank
	name = "Phoron Tank Meter"
	id = "phoron_tank"

/obj/machinery/meter/preset/co2_tank
	name = "Carbon Dioxide Tank Meter"
	id = "co2_tank"

/obj/machinery/meter/preset/engine_fuel
	name = "Engine Fuel Meter"
	id = "engine_fuel"

/obj/machinery/meter/preset/mining_air
	name = "Mining Airmix Meter"
	id = "mining_air"
