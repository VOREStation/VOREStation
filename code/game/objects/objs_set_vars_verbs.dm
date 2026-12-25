#define OBJ_ADJUST_MAX_SHIFT 16
#define OBJ_ADJUST_MAX_TILT 180
#define OBJ_ADJUST_MAX_LAYER 40

/// Checks if we can still edit this object. Called again after every prompt, since those can stay open while we wander off...
/mob/living/proc/can_edit_obj_vars(obj/target_object)
	if(QDELETED(target_object) || !isturf(target_object.loc) || !Adjacent(target_object) || incapacitated())
		return FALSE

	// Wall-mounted stuff: anchored and further than players can shift things
	var/wall_mounted = target_object.anchored && (abs(target_object.pixel_x) > OBJ_ADJUST_MAX_SHIFT || abs(target_object.pixel_y) > OBJ_ADJUST_MAX_SHIFT)

	// Whitelist of exceptions to the blacklist below
	var/whitelisted = istype(target_object, /obj/structure/flora/pottedplant)

	// Blacklist of stuff that isn't allowed to be modified
	if(wall_mounted || (!whitelisted && ( \
		(target_object.anchored && istype(target_object, /obj/machinery)) || \
		istype(target_object, /obj/effect) || \
		istype(target_object, /obj/structure/flora) || \
		istype(target_object, /obj/structure/window) || \
		istype(target_object, /obj/structure/grille) || \
		istype(target_object, /obj/structure/simple_door) || \
		istype(target_object, /obj/structure/cable) || \
		istype(target_object, /obj/structure/disposalpipe) || \
		istype(target_object, /obj/structure/ladder) || \
		istype(target_object, /obj/structure/stairs) || \
		istype(target_object, /obj/structure/railing) || \
		istype(target_object, /obj/structure/catwalk) || \
		istype(target_object, /obj/mecha) || \
		istype(target_object, /obj/vehicle) || \
		istype(target_object, /obj/singularity))))

		to_chat(src, span_danger("You can't move that!"))
		return FALSE

	return TRUE

/// Opens the window to shift, rotate or change the layer of the designed object
/mob/living/verb/objs_edit_vars(obj/target_object as obj in view(1))
	set name = "Adjust Object"
	set desc = "Shift, rotate or change the layer of a nearby object. Cosmetic only."
	set category = "Object"

	if(!can_edit_obj_vars(target_object))
		return

	var/datum/obj_adjuster/adjuster = new(target_object)
	adjuster.tgui_interact(src)

/datum/obj_adjuster
	var/datum/weakref/target_ref

/datum/obj_adjuster/New(obj/target_object)
	target_ref = WEAKREF(target_object)

/datum/obj_adjuster/tgui_state(mob/user)
	return GLOB.tgui_always_state	// can_edit_obj_vars() does the real checks

/datum/obj_adjuster/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ObjectAdjuster", "Adjust Object")
		ui.open()

/datum/obj_adjuster/tgui_close(mob/user)
	. = ..()
	target_ref = null
	qdel(src)

/datum/obj_adjuster/tgui_static_data(mob/user)
	var/obj/target_object = target_ref?.resolve()
	var/list/data = list(
		"x" = target_object ? clamp(target_object.pixel_x, -OBJ_ADJUST_MAX_SHIFT, OBJ_ADJUST_MAX_SHIFT) : 0,
		"y" = target_object ? clamp(target_object.pixel_y, -OBJ_ADJUST_MAX_SHIFT, OBJ_ADJUST_MAX_SHIFT) : 0,
		"rotation" = target_object ? clamp(target_object.icon_rotation, -OBJ_ADJUST_MAX_TILT, OBJ_ADJUST_MAX_TILT) : 0,
		"layer" = target_object ? clamp(target_object.layer - initial(target_object.layer), -OBJ_ADJUST_MAX_LAYER, OBJ_ADJUST_MAX_LAYER) : 0,
		"max_shift" = OBJ_ADJUST_MAX_SHIFT,
		"max_tilt" = OBJ_ADJUST_MAX_TILT,
		"max_layer" = OBJ_ADJUST_MAX_LAYER
	)
	return data

/datum/obj_adjuster/tgui_act(action, list/params, datum/tgui/ui)
	. = ..()
	if(.)
		return

	var/mob/living/user = ui.user
	var/obj/target_object = target_ref?.resolve()
	if(!istype(user) || !user.can_edit_obj_vars(target_object))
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

			playsound(target_object, 'sound/effects/stonedoor_openclose.ogg', 50, TRUE)
			if(!do_after(user, 1 SECOND, target = target_object))
				return
			if(QDELETED(src) || !user.can_edit_obj_vars(target_object))
				return

			target_object.pixel_x = clamp(new_x, -OBJ_ADJUST_MAX_SHIFT, OBJ_ADJUST_MAX_SHIFT)
			target_object.pixel_y = clamp(new_y, -OBJ_ADJUST_MAX_SHIFT, OBJ_ADJUST_MAX_SHIFT)
			target_object.adjust_rotation(clamp(new_rotation, -OBJ_ADJUST_MAX_TILT, OBJ_ADJUST_MAX_TILT))
			target_object.layer = max(initial(target_object.layer) + clamp(new_layer, -OBJ_ADJUST_MAX_LAYER, OBJ_ADJUST_MAX_LAYER), 0.1)
			user.visible_message(span_notice("[user] adjusts \the [target_object] to the perfect spot!"))
			return TRUE

		if("reset")
			playsound(target_object, 'sound/effects/stonedoor_openclose.ogg', 50, TRUE)
			if(!do_after(user, 1 SECOND, target = target_object))
				return
			if(QDELETED(src) || !user.can_edit_obj_vars(target_object))
				return

			target_object.pixel_x = initial(target_object.pixel_x)
			target_object.pixel_y = initial(target_object.pixel_y)
			target_object.adjust_rotation(initial(target_object.icon_rotation))
			target_object.layer = initial(target_object.layer)
			user.visible_message(span_notice("[user] puts \the [target_object] back to how it was!"))
			SStgui.close_uis(src)
			return TRUE

// doubt that any other file will ever need these declarations anywhere else

#undef OBJ_ADJUST_MAX_SHIFT
#undef OBJ_ADJUST_MAX_TILT
#undef OBJ_ADJUST_MAX_LAYER
