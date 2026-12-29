/mob/living/simple_mob/vore/meowl
	name = "Meowl"
	desc = "A rather cute looking creature that seems to have the features of both a cat and an owl."
	catalogue_data = list(/datum/category_item/catalogue/fauna/meowl)
	tt_desc = "Strigiline"
	icon = 'icons/mob/vore.dmi'
	icon_dead = "meowl-dead"
	icon_living = "meowl"
	icon_state = "meowl"
	icon_rest = "meowl_rest"
	faction = FACTION_MEOWL
	friendly = list("nudges", "sniffs on", "rumbles softly at", "nuzzles")
	response_help = "pets"
	response_disarm = "shoves"
	response_harm = "attacks"
	movement_cooldown = 2
	harm_intent_damage = 1
	melee_damage_lower = 1
	melee_damage_upper = 2
	maxHealth = 100
	attacktext = list("scratches")
	see_in_dark = 8
	minbodytemp = 0
	ai_holder_type = /datum/ai_holder/simple_mob/vore/meowl
	var/well_fed = 0

	vore_bump_chance = 0
	vore_pounce_chance = 1000
	vore_active = TRUE
	vore_icons = 1
	vore_icons = SA_ICON_LIVING | SA_ICON_REST
	vore_capacity = 1
	vore_ignores_undigestable = FALSE
	vore_pounce_maxhealth = 1000
	vore_bump_emote = "pounces on"

/mob/living/simple_mob/vore/meowl/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/meowl(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 5 SECONDS, 5 SECONDS)
	default_belly.escape_stun = 0.5 SECONDS

	custom_data = new /datum/belly_data/meowl_chub(src)
	new /obj/belly(src, custom_data)

	return default_belly

/mob/living/simple_mob/vore/meowl/attackby(obj/item/O as obj, mob/user as mob)
	if(istype(O, /obj/item/reagent_containers/food))
		if(health <= 0)
			return
		user.visible_message(span_notice("\The [src] happily gulps down \the [O] right out of \the [user]'s hand, it seems pretty content now."),span_notice("\The [src] happily gulps down \the [O] right out of your hand, it seems pretty content now."))
		user.drop_from_inventory(O)
		qdel(O)
		well_fed = world.time
		return
	return ..()

/mob/living/simple_mob/vore/meowl/PounceTarget(mob/living/M, successrate = 100)
	vore_pounce_cooldown = world.time + 1 SECONDS // don't attempt another pounce for a while
	if(prob(max(successrate,33))) // pounce success!
		M.Weaken(5)
		M.visible_message(span_danger("\The [src] pounces on \the [M]!"))
	else // pounce misses!
		M.visible_message(span_danger("\The [src] attempts to pounce \the [M] but misses!"))
		playsound(src, 'sound/weapons/punchmiss.ogg', 25, 1, -1)

	if(will_eat(M) && (!M.canmove || vore_standing_too)) //if they're edible then eat them too
		return EatTarget(M)
	else
		return //just leave them

/datum/category_item/catalogue/fauna/meowl
	name = "Extra-Realspace Fauna - Meowl"
	desc = "Classification: Strigiline\
	<br><br>\
	These unusual creatures are sometimes found within redgate locations and seem to exhibit both the characteristics of a cat and of an owl. \
	Whilst these animals at a glance appear to be rather sweet and friendly, they are actually very competent predators and excellent opportunists. \
	They will very rarely attack their prey when there are other creatures nearby, preferring to wait until their target is alone and unprotected. \
	Despite this, these creatues can be rather docile in the right conditions, and will not attack those who it believes it can get food from reliably."
	value = CATALOGUER_REWARD_HARD

/datum/ai_holder/simple_mob/vore/meowl
	var/last_friend_time = 0
	violent_breakthrough = FALSE
	destructive = FALSE

/datum/ai_holder/simple_mob/vore/meowl/engage_target()
	ai_log("engage_target() : Entering.", AI_LOG_DEBUG)

	// Can we still see them?
	if(!target || !can_attack(target))
		ai_log("engage_target() : Lost sight of target.", AI_LOG_TRACE)
		if(lose_target()) // We lost them (returns TRUE if we found something else to do)
			ai_log("engage_target() : Pursuing other options (last seen, or a new target).", AI_LOG_TRACE)
			return

	var/distance = get_dist(holder, target)
	ai_log("engage_target() : Distance to target ([target]) is [distance].", AI_LOG_TRACE)
	holder.face_atom(target)
	last_conflict_time = world.time

	// Check if there is more than one person nearby and if they allow eating them
	if(target)
		if(!check_attacker(target)) //Only act friendly if you haven't been attacked yet
			var/list/crowd = list_targets()

			var/mob/living/L = target
			if(istype(L))
				if(!L.allowmobvore && vore_hostile && distance <= 8)
					play_friend(target)
					set_stance(STANCE_APPROACH)
					return

			if(crowd.len > 1 && distance <= 8)
				play_friend(target)
				set_stance(STANCE_APPROACH)
				return

		// Don't attack if you're well fed!

			var/mob/living/simple_mob/vore/meowl/M = holder

			if(istype(M))
				if(M.well_fed + 10 MINUTES > world.time)
					set_stance(STANCE_APPROACH)
					return


	// Do a 'special' attack, if one is allowed.
//	if(prob(special_attack_prob) && (distance >= special_attack_min_range) && (distance <= special_attack_max_range))
	if(holder.ICheckSpecialAttack(target))
		ai_log("engage_target() : Attempting a special attack.", AI_LOG_TRACE)
		on_engagement(target)
		if(special_attack(target)) // If this fails, then we try a regular melee/ranged attack.
			ai_log("engage_target() : Successful special attack. Exiting.", AI_LOG_DEBUG)
			return

	// Stab them.
	else if(distance <= 1 && !pointblank)
		ai_log("engage_target() : Attempting a melee attack.", AI_LOG_TRACE)
		on_engagement(target)
		melee_attack(target)

	else if(distance <= 1 && !holder.ICheckRangedAttack(target)) // Doesn't have projectile, but is pointblank
		ai_log("engage_target() : Attempting a melee attack.", AI_LOG_TRACE)
		on_engagement(target)
		melee_attack(target)

	// Shoot them.
	else if(holder.ICheckRangedAttack(target) && (distance <= max_range(target)) )
		on_engagement(target)
		if(firing_lanes && !test_projectile_safety(target))
			// Nudge them a bit, maybe they can shoot next time.
			var/turf/T = get_step(holder, pick(GLOB.cardinal))
			if(T)
				holder.IMove(T) // IMove() will respect movement cooldown.
				holder.face_atom(target)
			ai_log("engage_target() : Could not safely fire at target. Exiting.", AI_LOG_DEBUG)
			return

		ai_log("engage_target() : Attempting a ranged attack.", AI_LOG_TRACE)
		ranged_attack(target)

	// Run after them.
	else if(!stand_ground)
		ai_log("engage_target() : Target ([target]) too far away. Exiting.", AI_LOG_DEBUG)
		set_stance(STANCE_APPROACH)

/datum/ai_holder/simple_mob/vore/meowl/proc/play_friend(target)
	if(last_friend_time + 60 SECONDS > world.time)
		return

	var/list/friend_text_close = list("nuzzles its head against \the [target] sweetly.",
								"lets out a cute little chirp and flaps its wings.",
								"wriggles its tail excitedly and begins to purr.",
								"hops up and down on the spot!",
								"looks at \the [target] with the biggest, roundest eyes that it can manage.",
								"claws at the ground for a moment, as if looking for something.",
								"stares off into the distance before letting out a quiet meow.",
								"cheeps a high pitch sound, before looking up.",
								"rubs its head gently against \the [target].",
								"raises a wing to wash under it.",
								"lets out a long, sing-songy mrowl.",
								"purrs happily as it snuggles up to \the [target].",
								"flaps its wings and wiggles its whole body.",
								"shakes rapidly to ruffle its own feathers."
								)
	var/list/friend_text_far = list("lets out a cute little chirp and flaps its wings.",
								"wriggles its tail excitedly and begins to purr.",
								"hops up and down on the spot!",
								"claws at the ground for a moment, as if looking for something.",
								"stares off into the distance before letting out a quiet meow.",
								"cheeps a high pitch sound, before looking up.",
								"raises a wing to wash under it.",
								"lets out a long, sing-songy mrowl.",
								"flaps its wings and wiggles its whole body.",
								"shakes rapidly to ruffle its own feathers."
								)

	var/distance = get_dist(holder, target)
	if(distance <= 1)
		var/talkies = pick(friend_text_close)
		holder.visible_message(span_infoplain(span_bold("\The [holder]") + " [talkies]"))
	else
		var/talkies = pick(friend_text_far)
		holder.visible_message(span_infoplain(span_bold("\The [holder]") + " [talkies]"))
	last_friend_time = world.time
