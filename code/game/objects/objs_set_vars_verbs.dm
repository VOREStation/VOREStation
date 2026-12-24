#define OBJ_ADJUST_MAX_SHIFT 16
#define OBJ_ADJUST_MAX_TILT 180
#define OBJ_ADJUST_MAX_LAYER 40

/// Checks if we can still edit this object. Called again after every prompt, since those can stay open while we wander off...
/mob/living/proc/can_edit_obj_vars(obj/O)
	if(QDELETED(O) || !isturf(O.loc) || !Adjacent(O) || incapacitated())
		return FALSE

	// Wall-mounted stuff: anchored and further than players can shift things
	var/wall_mounted = O.anchored && (abs(O.pixel_x) > OBJ_ADJUST_MAX_SHIFT || abs(O.pixel_y) > OBJ_ADJUST_MAX_SHIFT)

	// Whitelist of exceptions to the blacklist below
	var/whitelisted = istype(O, /obj/structure/flora/pottedplant)

	// Blacklist of stuff that isn't allowed to be modified
	if(wall_mounted || (!whitelisted && ( \
		(O.anchored && istype(O, /obj/machinery)) || \
		istype(O, /obj/effect) || \
		istype(O, /obj/structure/flora) || \
		istype(O, /obj/structure/window) || \
		istype(O, /obj/structure/grille) || \
		istype(O, /obj/structure/simple_door) || \
		istype(O, /obj/structure/cable) || \
		istype(O, /obj/structure/disposalpipe) || \
		istype(O, /obj/structure/ladder) || \
		istype(O, /obj/structure/stairs) || \
		istype(O, /obj/structure/railing) || \
		istype(O, /obj/structure/catwalk) || \
		istype(O, /obj/mecha) || \
		istype(O, /obj/vehicle) || \
		istype(O, /obj/singularity))))

		to_chat(src, span_danger("You can't move that!"))
		return FALSE

	return TRUE

/// Opens the window to shift, rotate or change the layer of the designed object
/mob/living/verb/objs_edit_vars(obj/O as obj in view(1))
	set name = "Adjust Object"
	set desc = "Shift, rotate or change the layer of a nearby object. Cosmetic only."
	set category = "Object"

	if(!can_edit_obj_vars(O))
		return

	var/datum/obj_adjuster/adjuster = new(O)
	adjuster.tgui_interact(src)

/datum/obj_adjuster
	var/datum/weakref/target_ref

/datum/obj_adjuster/New(obj/O)
	target_ref = WEAKREF(O)

/datum/obj_adjuster/tgui_state(mob/user)
	return GLOB.tgui_always_state	// can_edit_obj_vars() does the real checks

/datum/obj_adjuster/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ObjectAdjuster", "Adjust Object")
		ui.open()

/datum/obj_adjuster/tgui_close(mob/user)
	. = ..()
	qdel(src)

/datum/obj_adjuster/tgui_static_data(mob/user)
	var/list/data = ..()
	var/obj/O = target_ref?.resolve()
	data["x"] = O ? clamp(O.pixel_x, -OBJ_ADJUST_MAX_SHIFT, OBJ_ADJUST_MAX_SHIFT) : 0
	data["y"] = O ? clamp(O.pixel_y, -OBJ_ADJUST_MAX_SHIFT, OBJ_ADJUST_MAX_SHIFT) : 0
	data["rotation"] = O ? clamp(O.icon_rotation, -OBJ_ADJUST_MAX_TILT, OBJ_ADJUST_MAX_TILT) : 0
	data["layer"] = O ? clamp(O.layer - initial(O.layer), -OBJ_ADJUST_MAX_LAYER, OBJ_ADJUST_MAX_LAYER) : 0
	data["max_shift"] = OBJ_ADJUST_MAX_SHIFT
	data["max_tilt"] = OBJ_ADJUST_MAX_TILT
	data["max_layer"] = OBJ_ADJUST_MAX_LAYER
	return data

/datum/obj_adjuster/tgui_act(action, list/params, datum/tgui/ui)
	. = ..()
	if(.)
		return

	var/mob/living/user = ui.user
	var/obj/O = target_ref?.resolve()
	if(!istype(user) || !user.can_edit_obj_vars(O))
		return

	switch(action)
		if("apply")
			var/new_x = params["x"]
			var/new_y = params["y"]
			var/new_rotation = params["rotation"]
			var/new_layer = params["layer"]
			//checking if the numbers that have been inputed are correct
			if(!isnum(new_x) || !isnum(new_y) || !isnum(new_rotation) || !isnum(new_layer))
				return

			playsound(O, 'sound/effects/stonedoor_openclose.ogg', 50, TRUE)
			if(!do_after(user, 1 SECOND, target = O))
				return
			if(QDELETED(src) || !user.can_edit_obj_vars(O))
				return

			O.pixel_x = clamp(new_x, -OBJ_ADJUST_MAX_SHIFT, OBJ_ADJUST_MAX_SHIFT)
			O.pixel_y = clamp(new_y, -OBJ_ADJUST_MAX_SHIFT, OBJ_ADJUST_MAX_SHIFT)
			O.adjust_rotation(clamp(new_rotation, -OBJ_ADJUST_MAX_TILT, OBJ_ADJUST_MAX_TILT))
			O.layer = max(initial(O.layer) + clamp(new_layer, -OBJ_ADJUST_MAX_LAYER, OBJ_ADJUST_MAX_LAYER), 0.1)
			user.visible_message(span_notice("[user] adjusts \the [O] to the perfect spot!"))
			return TRUE

		if("reset")
			playsound(O, 'sound/effects/stonedoor_openclose.ogg', 50, TRUE)
			if(!do_after(user, 1 SECOND, target = O))
				return
			if(QDELETED(src) || !user.can_edit_obj_vars(O))
				return

			O.pixel_x = initial(O.pixel_x)
			O.pixel_y = initial(O.pixel_y)
			O.adjust_rotation(initial(O.icon_rotation))
			O.layer = initial(O.layer)
			user.visible_message(span_notice("[user] puts \the [O] back to how it was!"))
			SStgui.close_uis(src)
			return TRUE

// doubt that any other file will ever need these declarations anywhere else

#undef OBJ_ADJUST_MAX_SHIFT
#undef OBJ_ADJUST_MAX_TILT
#undef OBJ_ADJUST_MAX_LAYER
