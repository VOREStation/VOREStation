/mob/living/simple_mob/vore/aggressive/panther/thor
	name = "panther"
	desc = "Runtime's larger, less cuddly cousin. Known for murder and being very hard to see coming. If you can see it, either you're about to get mauled, or you aren't its target."
	tt_desc = "Panthera pardus"

	icon_state = "panther"
	icon_living = "panther"
	icon_rest = "panther-rest"
	icon_dead = "panther-dead"
	icon = 'icons/mob/vore64x32.dmi'
	vis_height = 64

	faction = FACTION_PANTHER
	maxHealth = 200
	health = 200
	movement_cooldown = 0
	see_in_dark = 8

	melee_damage_lower = 5
	melee_damage_upper = 15
	attack_sharp = TRUE

	response_help = "pats"
	response_disarm = "tries to shove"
	response_harm = "hits"
	vore_icons = 3
	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0

	max_buckled_mobs = 1 //Yeehaw
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE
	mount_offset_y = 12

	say_list_type = /datum/say_list/panther
	ai_holder_type = /datum/ai_holder/simple_mob/melee/hit_and_run
	var/cloaked_alpha = 60			// Lower = Harder to see.
	var/cloaked_bonus_damage = 30	// This is added on top of the normal melee damage.
	var/cloaked_weaken_amount = 10	// How long to stun for.
	var/cloak_cooldown = 8 SECONDS	// Amount of time needed to re-cloak after losing it.
	var/last_uncloak = 0
	var/cooperative = FALSE

/mob/living/simple_mob/vore/aggressive/panther/thor
	vore_active = TRUE
	vore_capacity = 3
	vore_pounce_chance = 100
	vore_icons = SA_ICON_LIVING | SA_ICON_REST

/mob/living/simple_mob/vore/aggressive/panther/thor/cloak()
	if(cloaked)
		return
	animate(src, alpha = cloaked_alpha, time = 1 SECOND)
	cloaked = TRUE


/mob/living/simple_mob/vore/aggressive/panther/thor/uncloak()
	last_uncloak = world.time // This is assigned even if it isn't cloaked already, to 'reset' the timer if the spider is continously getting attacked.
	if(!cloaked)
		return
	animate(src, alpha = initial(alpha), time = 1 SECOND)
	cloaked = FALSE

// Check if cloaking if possible.
/mob/living/simple_mob/vore/aggressive/panther/thor/proc/can_cloak()
	if(stat)
		return FALSE
	if(last_uncloak + cloak_cooldown > world.time)
		return FALSE

	return TRUE

// Called by things that break cloaks, like Technomancer wards.
/mob/living/simple_mob/vore/aggressive/panther/thor/break_cloak()
	uncloak()


/mob/living/simple_mob/vore/aggressive/panther/thor/is_cloaked()
	return cloaked


// Cloaks the spider automatically, if possible.
/mob/living/simple_mob/vore/aggressive/panther/thor/handle_special()
	if(!cloaked && can_cloak())
		cloak()


// Applies bonus base damage if cloaked.
/mob/living/simple_mob/vore/aggressive/panther/thor/apply_bonus_melee_damage(atom/A, damage_amount)
	if(cloaked)
		uncloak()
		return damage_amount + cloaked_bonus_damage
	return ..()


// Force uncloaking if attacked.
/mob/living/simple_mob/vore/aggressive/panther/thor/bullet_act(obj/item/projectile/P)
	. = ..()
	break_cloak()

/mob/living/simple_mob/vore/aggressive/panther/thor/hit_with_weapon(obj/item/O, mob/living/user, effective_force, hit_zone, hide_attack_message)
	. = ..()
	break_cloak()

/mob/living/simple_mob/vore/aggressive/panther/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/panther/thor(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/datum/say_list/panther
	speak = list("RAWR!","Rawr!","GRR!","Growl!")
	emote_hear = list("rawrs","rumbles","rowls","growls","roars")
	emote_see = list("stares ferociously", "snarls")
