/mob/living/simple_mob/vore/gryphon
	name = "gryphon"
	desc = "A large, lazy feline-avian hybrid. Best not to walk too close to a gryphon alone."

	icon_state = "gryphon"
	icon_living = "gryphon"
	icon = 'icons/mob/vore64x64.dmi'
	vis_height = 64

	faction = FACTION_GRYPHON
	maxHealth = 200 // Pretty tanky, but not a boss
	health = 200
	see_in_dark = 8

	melee_damage_lower = 5
	melee_damage_upper = 30

	meat_amount = 15
	meat_type = /obj/item/reagent_containers/food/snacks/meat

	response_help = "pats"
	response_disarm = "tries to shove"
	response_harm = "hits"
	attacktext = list("scratches", "bites")

	friendly = list("beak-nudges", "purrs towards", "slobberlicks")
	vore_bump_emote = "tries to quickly devour"

	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0
	mount_offset_y = 15
	mount_offset_x = -12
	max_buckled_mobs = 1
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE

	var/random_skin = TRUE
	var/list/skins = list(
		"gryphon"
	)

	special_attack_min_range = 2
	special_attack_max_range = 4
	special_attack_cooldown = 30 SECONDS

	devourable = FALSE

	ai_holder_type = /datum/ai_holder/simple_mob/vore/gryphon
	say_list_type = /datum/say_list/gryphon

	can_be_drop_prey = FALSE
	var/leap_warmup = 2 SECOND // How long the leap telegraphing is.
	var/leap_sound = 'sound/weapons/spiderlunge.ogg'

// Activate Noms!
/mob/living/simple_mob/vore/gryphon
	vore_bump_chance = 25
	// Strong pounce, but needs to be alone to trigger it
	vore_pounce_chance = 100
	vore_pounce_falloff = 0
	vore_active = TRUE
	vore_icons = 0
	vore_capacity = 2
	vore_ignores_undigestable = TRUE
	vore_pounce_maxhealth = 125
	vore_bump_emote = "tries to gulp down"
	vore_capacity_ex = list("stomach" = 1, "throat" = 1)
	vore_fullness_ex = list("stomach" = 0, "throat" = 0)
	vore_icon_bellies = list("stomach", "throat")

/datum/ai_holder/simple_mob/vore/gryphon
	var/eat_attempts = 0
	var/maybe_eating = null

/datum/ai_holder/simple_mob/vore/gryphon/find_target(list/possible_targets, has_targets_list)
	ai_log("find_target() : Entered.", AI_LOG_TRACE)
	var/targets = list()
	if(!has_targets_list)
		possible_targets = list_targets()
	var/mob/sentient = null
	var/alone = TRUE
	for(var/mob/possible_target in possible_targets)
		if(can_attack(possible_target)) // Can we attack it?
			targets += possible_target
			if (possible_target.client != null)
				if (sentient == null)
					if (vore_check(possible_target))
						sentient = possible_target
					else
						alone = FALSE
				else
					alone = FALSE

	// Only one player, consider eating them
	if (sentient != null)
		return possibly_eat(sentient, alone)

	// Only one mob, eat them
	if (length(targets) == 1 && alone)
		var/target = pick_target(targets)
		if (vore_check(target) && can_attack(target))
			give_target(target)
			return target
	eat_attempts = 0
	return null

/datum/ai_holder/simple_mob/vore/gryphon/proc/possibly_eat(target, alone)
	if (target != maybe_eating)
		eat_attempts = 0

	maybe_eating = target
	if (eat_attempts == 5)
		to_chat(target, span_danger("\The [holder] licks its beak"))
	else if (eat_attempts == 10)
		to_chat(target, span_danger("\The [holder]'s stomach grumbles loudly"))
	else if (alone && eat_attempts > 15 && can_attack(target))
		give_target(target)

	if (eat_attempts < 11 || alone)
		eat_attempts += 1

/mob/living/simple_mob/vore/gryphon/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/gryphon/beak(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)

	custom_data = new /datum/belly_data/gryphon/throat(src)
	new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)

	custom_data = new /datum/belly_data/gryphon/stomach(src)
	new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)

	return default_belly

/mob/living/simple_mob/vore/gryphon/do_special_attack(atom/A)	//Mostly copied from cryptdrake.dm
	set waitfor = FALSE
	if(!isliving(A))
		return FALSE
	var/mob/living/L = A
	if(!L.devourable || !L.allowmobvore || !L.can_be_drop_prey || !L.throw_vore || L.unacidable)
		return FALSE

	set_AI_busy(TRUE)
	visible_message(span_warning("\The [src] crouches down and wiggles its haunches!"))
	to_chat(L, span_danger("\The [src] is looking right at you!"))
	// Telegraph, since getting stunned suddenly feels bad.
	do_windup_animation(A, leap_warmup)
	sleep(leap_warmup) // For the telegraphing.

	if(L.z != z)	//Make sure you haven't disappeared to somewhere we can't go
		set_AI_busy(FALSE)
		return FALSE

	// Do the actual leap.
	status_flags |= LEAPING // Lets us pass over everything.
	visible_message(span_critical("\The [src] leaps at \the [L]!"))
	throw_at(get_step(L, get_turf(src)), special_attack_max_range+1, 1, src)
	playsound(src, leap_sound, 75, 1)

	sleep(5) // For the throw to complete. It won't hold up the AI ticker due to waitfor being false.

	if(status_flags & LEAPING)
		status_flags &= ~LEAPING // Revert special passage ability.

	set_AI_busy(FALSE)
	if(Adjacent(L))	//We leapt at them but we didn't manage to hit them, let's see if we're next to them
		L.Weaken(2)	//get knocked down, idiot

/mob/living/simple_mob/vore/gryphon/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	add_verb(src,/mob/living/simple_mob/proc/animal_mount)
	add_verb(src,/mob/living/proc/toggle_rider_reins)
	movement_cooldown = 0

/mob/living/simple_mob/vore/gryphon/MouseDrop_T(mob/living/M, mob/living/user)
	return

/datum/say_list/gryphon
	emote_hear = list("squawks!", "looks around as its stomach growls.")
	emote_see = list("licks its beak.", "looks around.")
	say_maybe_target = list("squawks")
	say_got_target = list("screeches")
