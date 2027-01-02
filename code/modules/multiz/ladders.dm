/obj/structure/ladder
	name = "ladder"
	desc = "A ladder. You can climb it up and down."
	icon_state = "ladder01"
	icon = 'icons/obj/structures/multiz.dmi'
	density = FALSE
	opacity = 0
	anchored = TRUE

	var/allowed_directions = DOWN
	var/obj/structure/ladder/target_up
	var/obj/structure/ladder/target_down

	var/climb_time = 2 SECONDS

/obj/structure/ladder/Initialize(mapload)
	. = ..()
	attempt_connection()

/obj/structure/ladder/proc/attempt_connection()
	// the upper will connect to the lower
	if(allowed_directions & DOWN) //we only want to do the top one, as it will initialize the ones before it.
		for(var/obj/structure/ladder/L in GetBelow(src))
			if(L.allowed_directions & UP)
				target_down = L
				L.target_up = src
				return
	update_icon()

/obj/structure/ladder/Destroy()
	if(target_down)
		target_down.target_up = null
		target_down = null
	if(target_up)
		target_up.target_down = null
		target_up = null
	return ..()

/obj/structure/ladder/attack_generic(mob/user)
	//Simple Animal
	if(isanimal(user))
		attack_hand(user)
	else
		return ..()

/obj/structure/ladder/attackby(obj/item/C as obj, mob/user as mob)
	if(C.has_tool_quality(TOOL_WELDER))
		var/obj/item/weldingtool/WT = C.get_welder()
		if(WT.remove_fuel(0, user))
			playsound(src, 'sound/items/Welder2.ogg', 50, 1)
			user.visible_message("\The [user] starts to deconstruct \the [src].", \
				"You start to deconstruct \the [src].", \
				"You hear welding")
			if(do_after(user, 2 SECONDS, target = src))
				if(QDELETED(src) || !WT.isOn()) return
				var/obj/structure/ladder_assembly/A
				to_chat(user, "You deconstruct \the [src].")
				if(target_up)
					target_up.visible_message("\The [target_up] deconstructs from below")
					A = new /obj/structure/ladder_assembly(target_up.loc)
					A.state = LADDER_CONSTRUCTION_WELDED
					A.anchored = TRUE
					qdel(target_up)
				if(target_down)
					target_down.visible_message("\The [target_down] deconstructs from above")
					A = new /obj/structure/ladder_assembly(target_down.loc)
					A.state = LADDER_CONSTRUCTION_WELDED
					A.anchored = TRUE
					qdel(target_down)
				A = new /obj/structure/ladder_assembly(loc)
				A.state = LADDER_CONSTRUCTION_WRENCHED
				A.anchored = TRUE
				qdel(src)
			return
	attack_hand(user)
	return

/obj/structure/ladder/attack_hand(mob/M)
	if(!M.may_climb_ladders(src))
		return

	var/obj/structure/ladder/target_ladder = getTargetLadder(M)
	if(!target_ladder)
		return
	if(!(M.loc == loc) && !M.Move(get_turf(src)))
		to_chat(M, span_notice("You fail to reach \the [src]."))
		return

	climbLadder(M, target_ladder)

/obj/structure/ladder/attack_ghost(mob/M)
	var/target_ladder = getTargetLadder(M)
	if(target_ladder)
		M.forceMove(get_turf(target_ladder))

/obj/structure/ladder/attack_robot(mob/M)
	attack_hand(M)
	return

/obj/structure/ladder/proc/getTargetLadder(mob/M)
	if((!target_up && !target_down) || (target_up && !istype(target_up.loc, /turf) || (target_down && !istype(target_down.loc,/turf))))
		to_chat(M, span_notice("\The [src] is incomplete and can't be climbed."))
		return
	if(target_down && target_up)
		var/direction = tgui_alert(M,"Do you want to go up or down?", "Ladder", list("Up", "Down", "Cancel"))

		if(!direction || direction == "Cancel")
			return

		if(!M.may_climb_ladders(src))
			return

		switch(direction)
			if("Up")
				return target_up
			if("Down")
				return target_down
	else
		return target_down || target_up

/mob/proc/may_climb_ladders(ladder)
	if(!Adjacent(ladder))
		to_chat(src, span_warning("You need to be next to \the [ladder] to start climbing."))
		return FALSE
	if(incapacitated())
		to_chat(src, span_warning("You are physically unable to climb \the [ladder]."))
		return FALSE
	return TRUE

/mob/observer/dead/may_climb_ladders(ladder)
	return TRUE

/obj/structure/ladder/proc/climbLadder(mob/M, obj/target_ladder)
	var/direction = (target_ladder == target_up ? "up" : "down")
	M.visible_message(span_infoplain(span_bold("\The [M]") + " begins climbing [direction] \the [src]!"),
		span_info("You begin climbing [direction] \the [src]!"),
		span_info("You hear the grunting and clanging of a metal ladder being used."))

	target_ladder.audible_message(span_notice("You hear something coming [direction] \the [src]"), runemessage = "clank clank")

	var/climb_modifier = 1
	if(ishuman(M))
		var/mob/living/carbon/human/MS = M
		climb_modifier = MS.species.climb_mult

	if(do_after(M, (climb_time * climb_modifier), target = src))
		var/mob/living/climber = M
		var/turf/T = get_turf(target_ladder)
		var/list/imminent_prey = list()
		var/mob/living/imminent_pred = null
		for(var/atom/A in T)
			if(A.CanPass(M, M.loc, 1.5, 0))
				continue
			if(isliving(A) && isliving(climber)) //Check spontvore, but only if we dont have a pred in line.
				var/mob/living/in_the_way = A
				//going down, priorize the mover
				if(direction == "down") //not sure if im a fan of this being a string but whatever.
					if(can_drop_vore(pred = climber, prey = in_the_way))
						imminent_prey += in_the_way
						continue
					if(can_drop_vore(pred = in_the_way, prey = climber)) //if they can be prey, it'll block other
						if(in_the_way in imminent_prey) //If they're going to be prey, they cant be pred here
							continue
						imminent_pred = in_the_way
						continue
				else //Going up, priorize the person blocking
					if(can_drop_vore(pred = in_the_way, prey = climber))
						imminent_pred = in_the_way
						continue //Need to continue instead of break here since other things could potentially block passage up and down, which also blocks vore :(
					if(can_drop_vore(pred = climber, prey = in_the_way))
						imminent_prey += in_the_way
						continue

			to_chat(M, span_notice("\The [A] is blocking \the [src]."))
			return FALSE

		if(egg_interdict(M, T))
			return

		if(!isliving(climber)) //Climber isnt /living somehow. skip the vorechecks and move instantly
			return M.forceMove(T)

		if(imminent_pred)
			var/imminent_tummy = imminent_pred.vore_selected
			if(direction == "up" && imminent_pred.spont_belly_rear) //climbing up, and going right up under them! how lewd...
				for(var/obj/belly/lookup_belly in imminent_pred.vore_organs)
					if(lookup_belly.belly_data.name == imminent_pred.spont_belly_rear)
						imminent_tummy = lookup_belly
			//Nom before the message so the prey sees the messages
			imminent_pred.begin_instant_nom(climber, climber, imminent_pred, imminent_tummy)
			if(direction == "up")
				to_chat(climber, span_danger("You run into [imminent_pred]'s [imminent_tummy] as you try to climb up!"))
				imminent_pred.visible_message(span_warning("\The [climber] tries to climb up from below, only to run into [imminent_pred]'s [imminent_tummy]!"), span_danger("\The [climber] vanishes into your [imminent_tummy] as they tried to climb up!"))
			else //Dropping down
				to_chat(climber, span_danger("You drop into [imminent_pred]'s [imminent_tummy] as you come down the ladder!"))
				imminent_pred.visible_message(span_warning("\The [climber] drops into [imminent_pred]'s [imminent_tummy] as they come down from above!"), span_danger("\The [climber] drops into your [imminent_tummy] as they come down from above!"))
			return //We went through... in one way or another.

		//Lets move the person before they vore people.
		. = M.forceMove(T)

		if(length(imminent_prey))
			var/imminent_tummy = climber.vore_selected
			if(direction == "down" && climber.spont_belly_rear)
				for(var/obj/belly/lookup_belly in climber.vore_organs)
					if(lookup_belly.belly_data.name == climber.spont_belly_rear)
						imminent_tummy = lookup_belly
			for(var/mob/living/dropsnack in imminent_prey)
				if(direction == "up")
					to_chat(dropsnack, span_danger("You slip into [climber]'s [imminent_tummy] as they come up from below!"))
					climber.visible_message(span_warning("\The [dropsnack] suddenly slips into [climber]'s [imminent_tummy] as they come up from beneath them!"), span_danger("\The [dropsnack] slips into your [imminent_tummy] as you come up from below!"))
				else
					to_chat(dropsnack, span_danger("\The [climber] drops down onto you, making you vanish into their [imminent_tummy]!"))
					climber.visible_message(span_warning("\The [climber] drops down onto [dropsnack] as they come down the ladder, making them vanish with their [imminent_tummy]!"), span_danger("You drop down onto [dropsnack] as you come down from the ladder, making them vanish into your [imminent_tummy]!"))
				climber.begin_instant_nom(climber, dropsnack, climber, imminent_tummy)

/obj/structure/ladder/CanPass(obj/mover, turf/source, height, airflow)
	return airflow || !density

/obj/structure/ladder/update_icon()
	icon_state = "ladder[!!(allowed_directions & UP)][!!(allowed_directions & DOWN)]"

/obj/structure/ladder/up
	allowed_directions = UP
	icon_state = "ladder10"

/obj/structure/ladder/updown
	allowed_directions = UP|DOWN
	icon_state = "ladder11"
