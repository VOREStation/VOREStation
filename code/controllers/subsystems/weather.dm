#define PHASE_PLANET_SELECTION 0
#define PHASE_PLANET_EFFECT 1
#define PHASE_MOB_SELECTION 2
#define PHASE_LIVING_SELECTION 3
#define PHASE_HUMAN_SELECTION 4
#define PHASE_ROBOT_SELECTION 5
#define PHASE_SOUND_UPDATE 6
#define PHASE_PRE_PROCESSING 7
#define PHASE_PROCESSING 8

SUBSYSTEM_DEF(weather)
	name = "Weather"
	priority = FIRE_PRIORITY_WEATHER
	wait = 2 SECONDS
	flags = SS_BACKGROUND | SS_NO_INIT
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	dependencies = list(
		/datum/controller/subsystem/planets
	)

	var/phase = PHASE_PLANET_SELECTION
	var/static/list/planets_to_process = list()
	var/static/list/currentrun = list()
	var/datum/weather/current_weather

	var/list/loading_all_mobs
	var/list/loading_human_mobs
	var/list/loading_living_mobs
	var/list/loading_silicon_mobs

	var/list/mobs_processing_sounds

/datum/controller/subsystem/weather/stat_entry(msg)
	msg = "Phase: [phase] | Cr: [length(currentrun)] | M: [length(loading_all_mobs)] | H: [length(loading_human_mobs)] | L: [length(loading_living_mobs)] | R: [length(loading_silicon_mobs)] | S: [length(mobs_processing_sounds)]"
	return ..()

/datum/controller/subsystem/weather/fire(resumed)
	if(!resumed)
		phase = PHASE_PLANET_SELECTION
		src.planets_to_process = SSplanets.planets.Copy()

	var/list/planets_to_process = src.planets_to_process
	var/list/currentrun = src.currentrun
	while(length(planets_to_process))
		if(MC_TICK_CHECK)
			return
		switch(phase)
			if(PHASE_PLANET_SELECTION)
				var/datum/planet/planet = planets_to_process[length(planets_to_process)]
				current_weather = planet.weather_holder?.current_weather
				if(!current_weather)
					planets_to_process.len--
					continue
				phase = PHASE_PLANET_EFFECT
				if(MC_TICK_CHECK)
					return

			if(PHASE_PLANET_EFFECT)
				if(current_weather.effect_flags & HAS_PLANET_EFFECT)
					phase = PHASE_MOB_SELECTION
					continue
				phase = PHASE_SOUND_UPDATE

			if(PHASE_MOB_SELECTION)
				if(current_weather.effect_flags & EFFECT_ALL_MOBS)
					if(isnull(src.loading_all_mobs))
						src.loading_all_mobs = GLOB.mob_list.Copy()
					var/list/loading_all_mobs = src.loading_all_mobs
					while(length(loading_all_mobs))
						var/mob/current_mob = loading_all_mobs[length(loading_all_mobs)]
						loading_all_mobs.len--
						if(!istype(current_mob))
							continue
						if(isobserver(current_mob)) // AI eye is in mob_list
							continue
						if(current_mob.is_incorporeal() && !(current_weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						currentrun += current_mob
						if(MC_TICK_CHECK)
							return
				phase = PHASE_LIVING_SELECTION

			if(PHASE_LIVING_SELECTION)
				if(current_weather.effect_flags & EFFECT_ONLY_LIVING)
					if(isnull(src.loading_living_mobs))
						src.loading_living_mobs = GLOB.living_mob_list.Copy()
					var/list/loading_living_mobs = src.loading_living_mobs
					while(length(loading_living_mobs))
						var/mob/living/current_living = loading_living_mobs[length(loading_living_mobs)]
						loading_living_mobs.len--
						if(!istype(current_living))
							continue
						if(current_living.is_incorporeal() && !(current_weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						currentrun += current_living
						if(MC_TICK_CHECK)
							return
				phase = PHASE_HUMAN_SELECTION

			if(PHASE_HUMAN_SELECTION)
				if(current_weather.effect_flags & EFFECT_ONLY_HUMANS)
					if(isnull(src.loading_human_mobs))
						src.loading_human_mobs = GLOB.human_mob_list.Copy()
					var/list/loading_human_mobs = src.loading_human_mobs
					while(length(loading_human_mobs))
						var/mob/living/carbon/current_human = loading_human_mobs[length(loading_human_mobs)]
						loading_human_mobs.len--
						if(!istype(current_human))
							continue
						if(current_human.is_incorporeal() && !(current_weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						currentrun += current_human
						if(MC_TICK_CHECK)
							return
				phase = PHASE_ROBOT_SELECTION

			if(PHASE_ROBOT_SELECTION)
				if(current_weather.effect_flags & EFFECT_ONLY_ROBOTS)
					if(isnull(src.loading_silicon_mobs))
						src.loading_silicon_mobs = GLOB.silicon_mob_list.Copy()
					var/list/loading_silicon_mobs = src.loading_silicon_mobs
					while(length(loading_silicon_mobs))
						var/mob/living/silicon/current_robot = loading_silicon_mobs[length(loading_silicon_mobs)]
						loading_silicon_mobs.len--
						if(!istype(current_robot))
							continue
						if(current_robot.is_incorporeal() && !(current_weather.effect_flags & EFFECT_ALWAYS_HITS))
							continue
						currentrun += current_robot
						if(MC_TICK_CHECK)
							return
				phase = PHASE_SOUND_UPDATE

			if(PHASE_SOUND_UPDATE)
				if(current_weather.outdoor_sounds || current_weather.indoor_sounds) // No point bothering if we have no sounds.
					if(isnull(src.mobs_processing_sounds))
						src.mobs_processing_sounds = GLOB.player_list.Copy()
					var/list/mobs_processing_sounds = src.mobs_processing_sounds
					while(length(mobs_processing_sounds))
						current_weather.mob_update_sounds(mobs_processing_sounds[length(mobs_processing_sounds)])
						mobs_processing_sounds.len--
						if(MC_TICK_CHECK)
							return

				phase = PHASE_PRE_PROCESSING
				if(MC_TICK_CHECK)
					return

			if(PHASE_PRE_PROCESSING)
				// Finalize for the actual weather loops
				current_weather.show_message = FALSE
				if(current_weather.effect_message)	// Only bother with the code below if we actually need to display something
					if(world.time >= current_weather.last_message + current_weather.message_delay)
						current_weather.last_message = world.time	// Reset the timer
						current_weather.show_message = TRUE			// Tell the rest of the process that we need to make a message
				current_weather.handle_weather_events()
				phase = PHASE_PROCESSING
				if(MC_TICK_CHECK)
					return

			if(PHASE_PROCESSING)
				while(length(currentrun))
					if(QDELETED(current_weather))
						currentrun.Cut()
						break
					var/mob/current_mob = currentrun[length(currentrun)]
					if(QDELETED(current_mob))
						currentrun.len--
						continue
					current_weather.planet_effect(current_mob)
					currentrun.len--
					if(MC_TICK_CHECK)
						return
				planets_to_process.len--
				current_weather = null
				loading_all_mobs = null
				loading_human_mobs = null
				loading_living_mobs = null
				loading_silicon_mobs = null
				mobs_processing_sounds = null
				phase = PHASE_PLANET_SELECTION

/// For the love of god do not use on live
/datum/controller/subsystem/weather/proc/weatherDisco()
	var/count = 100000
	while(count > 0)
		count--
		for(var/datum/planet/P as anything in SSplanets.planets)
			if(P.weather_holder)
				P.weather_holder.change_weather(pick(P.weather_holder.allowed_weather_types))
		sleep(3)

#undef PHASE_PLANET_SELECTION
#undef PHASE_PLANET_EFFECT
#undef PHASE_MOB_SELECTION
#undef PHASE_LIVING_SELECTION
#undef PHASE_HUMAN_SELECTION
#undef PHASE_ROBOT_SELECTION
#undef PHASE_SOUND_UPDATE
#undef PHASE_PRE_PROCESSING
#undef PHASE_PROCESSING
