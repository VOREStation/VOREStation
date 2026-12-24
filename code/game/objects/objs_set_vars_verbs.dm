GLOBAL_LIST_INIT(obj_vars_allowed_to_modify, list(
	"Pixel Offset" 	= 1,
	"Rotate" 		= 2,
	"Layer" 		= 3,
	"Reset"			= 4,))

//--> Checks if we can still edit this object. Called again after every prompt, since those can stay open while we wander off...
/mob/living/proc/can_edit_obj_vars(obj/O)
	if(QDELETED(O) || !isturf(O.loc) || !Adjacent(O) || incapacitated())
		return FALSE

	//--> Wall-mounted stuff: anchored and further than players can shift things (16 for now- if you decide to remove this limit, you may need to store the shift's initial value since from the map-editor you can shift more than what the initial() can return to)
	var/wall_mounted = O.anchored && (abs(O.pixel_x) > 16 || abs(O.pixel_y) > 16)  // maybe there's a better way to do this...?

	//--> Exceptions to the blacklist below
	var/whitelisted = istype(O, /obj/structure/flora/pottedplant)

	//--> Blacklist of stuff that isn't allowed to be modified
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

/mob/living/verb/objs_edit_vars(obj/O as obj in view(1))
	set name = "Adjust Object"
	set desc = "Shift, rotate or change the layer of the designed object. Cosmetic only."
	set category = "Object"

	if(!can_edit_obj_vars(O))
		return

	var/do_after_delay 			= 1 SECOND
	var/playsound_volume 		= 50
	var/playsound_audio 		= 'sound/effects/stonedoor_openclose.ogg'
	var/max_pixel_shift_allowed = 16	//--> if you edit this remember to shift the limit on var/wall_mounted as well!
	var/max_tilt_shift_allowed 	= 180
	var/max_layer_shift_allowed = 40

	var/choice = tgui_input_list(src, "Choose what you would like to edit", "Adjust [O]", GLOB.obj_vars_allowed_to_modify)
	if(!choice)
		return

	switch(GLOB.obj_vars_allowed_to_modify[choice])
		if(1)  //--> Edit pixel shift
			choice = tgui_input_list(src, "Choose between coordinate X or Y", "Pixel Shift of: [O]", list("Edit X", "Edit Y", "Reset to initial"))
			if(!choice)
				return

			var/new_offset
			if(choice != "Reset to initial")
				var/current_offset = clamp(choice == "Edit X" ? O.pixel_x : O.pixel_y, -max_pixel_shift_allowed, max_pixel_shift_allowed)
				new_offset = tgui_input_number(src, "Insert new pixel offset", "[choice]:", current_offset, max_pixel_shift_allowed, -max_pixel_shift_allowed)
				if(isnull(new_offset))
					return
				if(abs(new_offset) > max_pixel_shift_allowed)
					to_chat(src, span_danger("Selected value is out of allowed bounds!"))
					return

			if(!can_edit_obj_vars(O))
				return
			playsound(O, playsound_audio, playsound_volume, TRUE)
			if(!do_after(src, do_after_delay, target = O))
				return

			switch(choice)
				if("Edit X")
					O.pixel_x = new_offset
					visible_message(span_notice("[src] pushes \the [O] to off-center it to the perfect spot!"))
				if("Edit Y")
					O.pixel_y = new_offset
					visible_message(span_notice("[src] pushes \the [O] to off-center it to the perfect spot!"))
				if("Reset to initial")
					O.pixel_x = initial(O.pixel_x)
					O.pixel_y = initial(O.pixel_y)
					visible_message(span_notice("[src] pushes \the [O] to its original place!"))

		if(2)  //--> Edit rotation
			var/current_rotation = clamp(O.icon_rotation, -max_tilt_shift_allowed, max_tilt_shift_allowed)
			var/new_rotation = tgui_input_number(src, "What angle would you like to rotate \the [O] to?", "Rotation of: [O]", current_rotation, max_tilt_shift_allowed, -max_tilt_shift_allowed)
			if(isnull(new_rotation))
				return
			if(abs(new_rotation) > max_tilt_shift_allowed)
				to_chat(src, span_danger("Selected value is out of allowed bounds!"))
				return

			if(!can_edit_obj_vars(O))
				return
			playsound(O, playsound_audio, playsound_volume, TRUE)
			if(!do_after(src, do_after_delay, target = O))
				return

			O.adjust_rotation(new_rotation)
			visible_message(span_notice("[src] rotates \the [O] to [new_rotation] degrees."))

		if(3)  //--> Edit Layer
			choice = tgui_input_list(src, "Choose if you'd like to change layer value or reset:", "Layer of: [O]", list("Change Layer", "Reset to initial"))
			if(!choice)
				return

			var/layer_offset = 0
			if(choice == "Change Layer")
				var/current_layer = clamp(O.layer - initial(O.layer), -max_layer_shift_allowed, max_layer_shift_allowed)
				layer_offset = tgui_input_number(src, "Insert new layer offset", "[choice]:", current_layer, max_layer_shift_allowed, -max_layer_shift_allowed, round_value = FALSE)
				if(isnull(layer_offset))
					return
				if(abs(layer_offset) > max_layer_shift_allowed)
					to_chat(src, span_danger("Selected value is out of allowed bounds!"))
					return

			if(!can_edit_obj_vars(O))
				return
			playsound(O, playsound_audio, playsound_volume, TRUE)
			if(!do_after(src, do_after_delay, target = O))
				return

			O.layer = max(initial(O.layer) + layer_offset, 0.1)
			if(choice == "Change Layer")
				visible_message(span_notice("[src] shifts \the [O] to the perfect spot!"))
			else
				visible_message(span_notice("[src] pushes \the [O] to its original layer!"))

		if(4)  //--> Reset everything to initial
			if(!can_edit_obj_vars(O))
				return
			playsound(O, playsound_audio, playsound_volume, TRUE)
			if(!do_after(src, do_after_delay, target = O))
				return

			O.pixel_x = initial(O.pixel_x)
			O.pixel_y = initial(O.pixel_y)
			O.adjust_rotation(initial(O.icon_rotation))
			O.layer = initial(O.layer)
			visible_message(span_notice("[src] puts \the [O] back to how it was!"))
