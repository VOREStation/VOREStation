/mob/living/simple_mob/vore/horse
	name = "small horse"
	desc = "Don't look it in the mouth."
	tt_desc = "Equus ferus caballus"

	icon_state = "horse"
	icon_living = "horse"
	icon_dead = "horse-dead"
	icon = 'icons/mob/vore.dmi'

	faction = FACTION_HORSE
	maxHealth = 60
	health = 60

	movement_cooldown = -2 //horses are fast mkay.
	see_in_dark = 6

	response_help  = "pets"
	response_disarm = "gently pushes aside"
	response_harm   = "kicks"

	melee_damage_lower = 1
	melee_damage_upper = 5
	attacktext = list("kicked")

	meat_amount = 6
	meat_type = /obj/item/reagent_containers/food/snacks/meat

	max_buckled_mobs = 1 //Yeehaw
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE
	mount_offset_x = 0

	say_list_type = /datum/say_list/horse
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate

	can_be_drop_prey = FALSE
	allow_mind_transfer = TRUE

/mob/living/simple_mob/vore/horse/big
	name = "horse"
	icon_state = "horse"
	icon_living = "horse"
	icon_dead = "horse-dead"
	icon = 'icons/mob/vore64x64.dmi'

	maxHealth = 120
	health = 120

	melee_damage_lower = 5
	melee_damage_upper = 15
	attacktext = list("kicked")

	meat_amount = 10

	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0
	mount_offset_y = 22

// Activate Noms!
/mob/living/simple_mob/vore/horse
	vore_active = TRUE
	vore_icons = SA_ICON_LIVING

/mob/living/simple_mob/vore/horse/big
	vore_capacity = 2

/mob/living/simple_mob/vore/horse/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	add_verb(src, /mob/living/simple_mob/proc/animal_mount)
	add_verb(src, /mob/living/proc/toggle_rider_reins)
	movement_cooldown = -2

/mob/living/simple_mob/vore/horse/MouseDrop_T(mob/living/M, mob/living/user)
	return

/mob/living/simple_mob/vore/horse/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/horse(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/datum/say_list/horse
	speak = list("NEHEHEHEHEH","Neh?")
	emote_hear = list("snorts","whinnies")
	emote_see = list("shakes its head", "stamps a hoof", "looks around")

//Kelpie resprite of the big horse

/mob/living/simple_mob/vore/horse/kelpie
	name = "kelpie"
	icon_state = "kelpie"
	icon_living = "kelpie"
	icon_dead = "kelpie-dead"
	icon = 'icons/mob/vore64x64.dmi'
	desc = "A darkly furred horse-like creature with piercing light green eyes. It's mane is a dark green and has an almost seaweed like texture."
	tt_desc = "Equus cailpeach"

	vore_capacity = 2
	maxHealth = 250
	health = 250
	meat_amount = 10
	aquatic_movement = 1

	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0
	mount_offset_y = 22
	say_list_type = /datum/say_list/horse/kelpie
	ai_holder_type = /datum/ai_holder/simple_mob/vore/kelpie

	vore_bump_chance = 75
	vore_pounce_chance = 75
	vore_pounce_maxhealth = 200
	vore_bump_emote	= "chomps down on"

/mob/living/simple_mob/vore/horse/kelpie/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/kelpie(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	default_belly.escape_stun = 0.5 SECONDS
	return default_belly

/datum/say_list/horse/kelpie
	speak = list("...","?")
	emote_hear = list("whispers something","lets out a high pitched, distorted neigh")
	emote_see = list("beckons you near", "watches", "swishes it's grass-like tail")

/datum/ai_holder/simple_mob/vore/kelpie

/datum/ai_holder/simple_mob/vore/kelpie/handle_wander_movement()
	if(!holder)
		return
	ai_log("handle_wander_movement() : Entered.", AI_LOG_TRACE)
	if(isturf(holder.loc) && can_act())
		wander_delay--
		var/turf/simulated/floor/water/underwater/surface = holder.loc
		var/mob/living/simple_mob/H = holder
		if(isdiveablewater(holder.loc) && H.vore_fullness)
			holder.zMove(DOWN)
			wander_delay = base_wander_delay
		else if(istype(surface) && !H.vore_fullness)
			holder.zMove(UP)
			wander_delay = base_wander_delay
		else if(wander_delay <= 0)
			if(!wander_when_pulled && (holder.pulledby || holder.grabbed_by.len))
				ai_log("handle_wander_movement() : Being pulled and cannot wander. Exiting.", AI_LOG_DEBUG)
				return

			var/moving_to = 0 // Apparently this is required or it always picks 4, according to the previous developer for simplemob AI.
			moving_to = pick(GLOB.cardinal)
			holder.set_dir(moving_to)
			holder.IMove(get_step(holder,moving_to))
			wander_delay = base_wander_delay
	ai_log("handle_wander_movement() : Exited.", AI_LOG_TRACE)
