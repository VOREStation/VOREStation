#define PHASE_PREPARING 0
#define PHASE_PROCESSING 1

SUBSYSTEM_DEF(weather)
	name = "Weather"
	priority = FIRE_PRIORITY_WEATHER
	wait = 2 SECONDS
	flags = SS_BACKGROUND
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	dependencies = list(
		/datum/controller/subsystem/planets
	)

	var/phase = PHASE_PREPARING
	var/static/list/planetsetup = list()
	var/static/list/currentrun = list()

	var/list/loading_all_mobs
	var/list/loading_human_mobs
	var/list/loading_living_mobs
	var/list/loading_silicon_mobs
	var/list/mob_setup_list

/datum/controller/subsystem/weather/stat_entry(msg)
	var/total_mobs = 0
	for(var/list/mob_list in currentrun)
		total_mobs += length(mob_list)
	msg = "W: [length(currentrun)] | P: [total_mobs]"
	return ..()

/datum/controller/subsystem/weather/fire(resumed = 0)
	if(!resumed)
		phase = PHASE_PREPARING
		currentrun.Cut()
		loading_all_mobs = null
		loading_human_mobs = null
		loading_living_mobs = null
		loading_silicon_mobs = null
		mob_setup_list = list()
		planetsetup = SSplanets.planets.Copy()

	if(phase == PHASE_PREPARING)
		while(length(planetsetup))
			var/datum/planet/planet = planetsetup[length(planetsetup)]
			var/datum/weather/weather = planet.weather_holder?.current_weather
			if(!weather)
				planetsetup.len--
				continue

			if(weather.effect_flags & HAS_PLANET_EFFECT)
				var/datum/weakref/weather_ref = WEAKREF(weather)
				if(weather.effect_flags & EFFECT_ALL_MOBS)
					if(isnull(loading_all_mobs))
						loading_all_mobs = GLOB.mob_list.Copy()
					while(length(loading_all_mobs))
						if (MC_TICK_CHECK)
							return
						var/mob/M = loading_all_mobs[loading_all_mobs.len]
						loading_all_mobs.len--
						if(isobserver(M)) // AI eye is in mob_list
							continue
						if(M.is_incorporeal() && !(weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						mob_setup_list += WEAKREF(M)
				if(weather.effect_flags & EFFECT_ONLY_LIVING)
					if(isnull(loading_living_mobs))
						loading_living_mobs = GLOB.living_mob_list.Copy()
					while(length(loading_living_mobs))
						if (MC_TICK_CHECK)
							return
						var/mob/living/L = loading_living_mobs[loading_living_mobs.len]
						loading_living_mobs.len--
						if(L.is_incorporeal() && !(weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						mob_setup_list += WEAKREF(L)
				if(weather.effect_flags & EFFECT_ONLY_HUMANS)
					if(isnull(loading_human_mobs))
						loading_human_mobs = GLOB.human_mob_list.Copy()
					while(length(loading_human_mobs))
						if (MC_TICK_CHECK)
							return
						var/mob/living/carbon/H = loading_human_mobs[loading_human_mobs.len]
						loading_human_mobs.len--
						if(H.is_incorporeal() && !(weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						mob_setup_list += WEAKREF(H)
				if(weather.effect_flags & EFFECT_ONLY_ROBOTS)
					if(isnull(loading_silicon_mobs))
						loading_silicon_mobs = GLOB.silicon_mob_list.Copy()
					while(length(loading_silicon_mobs))
						if (MC_TICK_CHECK)
							return
						var/mob/living/silicon/R = loading_silicon_mobs[loading_silicon_mobs.len]
						loading_silicon_mobs.len--
						if(R.is_incorporeal() && !(weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						mob_setup_list += WEAKREF(R)
				currentrun += list(list(weather_ref, mob_setup_list.Copy()))

			// Finalize for the actual weather loops
			weather.show_message = FALSE
			if(weather.effect_message)	// Only bother with the code below if we actually need to display something
				if(world.time >= weather.last_message + weather.message_delay)
					weather.last_message = world.time	// Reset the timer
					weather.show_message = TRUE			// Tell the rest of the process that we need to make a message
			weather.handle_lightning()

			// Next planet!
			loading_all_mobs = null
			loading_human_mobs = null
			loading_living_mobs = null
			loading_silicon_mobs = null
			mob_setup_list = list()
			planetsetup.len--

			if (MC_TICK_CHECK)
				return

		phase = PHASE_PREPARING
		if (MC_TICK_CHECK)
			return

	while(length(currentrun))
		var/list/entry = currentrun[length(currentrun)]
		var/datum/weakref/weather_ref = entry[1]
		var/datum/weather/weather = weather_ref?.resolve()
		if(QDELETED(weather))
			currentrun.len--
			continue

		var/list/mob_list = entry[2]
		while(length(mob_list))
			var/datum/weakref/mob_ref = mob_list[length(mob_list)]
			mob_list.len--

			var/mob/get_mob = mob_ref?.resolve()
			if(QDELETED(get_mob))
				continue
			weather.planet_effect(get_mob)

			if (MC_TICK_CHECK)
				return

		currentrun.len--
		if (MC_TICK_CHECK)
			return

/// For the love of god do not use on live
/datum/controller/subsystem/weather/proc/weatherDisco()
	var/count = 100000
	while(count > 0)
		count--
		for(var/datum/planet/P as anything in SSplanets.planets)
			if(P.weather_holder)
				P.weather_holder.change_weather(pick(P.weather_holder.allowed_weather_types))
		sleep(3)

#undef PHASE_PREPARING
#undef PHASE_PROCESSING
