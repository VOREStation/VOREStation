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

/datum/controller/subsystem/weather/fire(resumed = 0)
	if(!resumed)
		phase = PHASE_PREPARING
		currentrun.Cut()
		planetsetup = SSplanets.planets.Copy()

	if(phase == PHASE_PREPARING)
		while(length(planetsetup))
			var/datum/planet/planet = planetsetup[length(planetsetup)]
			planetsetup.len--

			var/datum/weather/weather = planet.weather_holder?.current_weather
			if(!weather)
				continue

			weather.show_message = FALSE
			if(weather.effect_message)	// Only bother with the code below if we actually need to display something
				if(world.time >= weather.last_message + weather.message_delay)
					weather.last_message = world.time	// Reset the timer
					weather.show_message = TRUE			// Tell the rest of the process that we need to make a message
			weather.handle_lightning()

			if(weather.effect_flags & HAS_PLANET_EFFECT)
				var/datum/weakref/weather_ref = WEAKREF(weather)
				var/list/mob_list = list()
				// Yes, doing these are seperate loops is actually faster, because the typecheck is done internally in byond instead of DM parsing.
				if(weather.effect_flags & EFFECT_ALL_MOBS)
					for(var/mob/M as anything in GLOB.mob_list)
						if(isobserver(M)) // AI eye is in mob_list
							continue
						if(M.is_incorporeal() && !(weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						mob_list += WEAKREF(M)
				if(weather.effect_flags & EFFECT_ONLY_LIVING)
					for(var/mob/living/L in GLOB.living_mob_list)
						if(L.is_incorporeal() && !(weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						mob_list += WEAKREF(L)
				if(weather.effect_flags & EFFECT_ONLY_HUMANS)
					for(var/mob/living/carbon/H as anything in GLOB.human_mob_list)
						if(H.is_incorporeal() && !(weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						mob_list += WEAKREF(H)
				if(weather.effect_flags & EFFECT_ONLY_ROBOTS)
					for(var/mob/living/silicon/R as anything in GLOB.silicon_mob_list)
						if(R.is_incorporeal() && !(weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						mob_list += WEAKREF(R)
				currentrun += list(list(weather_ref, mob_list))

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
