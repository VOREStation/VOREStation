//
//	Gravity Pull effect which draws in movable objects to its center.
//	In this case, "number" refers to the range.  directions is ignored.
//
/datum/effect/effect/system/grav_pull
	var/pull_radius = 3
	var/pull_anchored = 0
	var/break_windows = 0

/datum/effect/effect/system/grav_pull/set_up(range, num, loca)
	pull_radius = range
	number = num
	if(istype(loca, /turf/))
		location = loca
	else
		location = get_turf(loca)

/datum/effect/effect/system/grav_pull/start()
	spawn(0)
		if(holder)
			location = get_turf(holder)
		for(var/i = 0, i < number, i++)
			do_pull()
			sleep(25)

/datum/effect/effect/system/grav_pull/proc/do_pull()
	// Let's just make this one loop.
	for(var/X in orange(pull_radius, location))
		// Movable atoms only
		if(!ismovable(X) || istype(X, /obj/effect/overlay))
			continue

		if(isliving(X))
			var/mob/living/creature = X
			if(creature.Check_Shoegrip() && !creature.flying)
				step_towards(creature, location) //step just once if we've got magboots or we're flyin'
				continue

		if(break_windows && istype(X, /obj/structure/window)) //shatter windows
			var/obj/structure/window/W = X
			W.ex_act(2.0)

		if(isobj(X))
			var/obj/O = X
			if(O.anchored)
				if(!pull_anchored)
					continue // Don't pull anchored stuff unless configured
				step_towards(X, location)  // step just once if anchored
				continue

		step_towards(X, location) // Step twice
		step_towards(X, location)
