/obj/effect/step_trigger/message
	var/message
	var/once = FALSE
	var/once_per_mob = TRUE
	var/list/triggered_mobs

/obj/effect/step_trigger/message/Trigger(atom/movable/A)
	if(!ismob(A))
		return

	var/mob/trigger_mob = A

	if(!trigger_mob.client)
		return

	if(once_per_mob)
		LAZYINITLIST(triggered_mobs)
		var/mob_ref = "\ref[trigger_mob]"
		if(triggered_mobs[mob_ref])
			return
		triggered_mobs[mob_ref] = TRUE

	to_chat(trigger_mob, span_info("[message]"))
	if(once)
		qdel(src)

/obj/effect/step_trigger/teleport_fancy
	var/locationx
	var/locationy
	var/uses = 1	//0 for infinite uses
	var/entersparks = 0
	var/exitsparks = 0
	var/entersmoke = 0
	var/exitsmoke = 0

/obj/effect/step_trigger/teleport_fancy/Trigger(mob/M as mob)
	var/dest = locate(locationx, locationy, z)
	M.Move(dest)

	if(entersparks)
		var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
		s.set_up(4, 1, src)
		s.start()
	if(exitsparks)
		var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
		s.set_up(4, 1, dest)
		s.start()

	if(entersmoke)
		var/datum/effect/effect/system/smoke_spread/s = new /datum/effect/effect/system/smoke_spread
		s.set_up(4, 1, src, 0)
		s.start()
	if(exitsmoke)
		var/datum/effect/effect/system/smoke_spread/s = new /datum/effect/effect/system/smoke_spread
		s.set_up(4, 1, dest, 0)
		s.start()

	uses--
	if(uses == 0)
		qdel(src)
