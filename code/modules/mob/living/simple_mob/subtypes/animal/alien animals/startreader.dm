/datum/category_item/catalogue/fauna/startreader
	name = "Alien Wildlife - Star Treader"
	desc = "A hard shelled creature that lives on asteroids.\
	It is quite durable and very opportunistic in its feeding habits.\
	It is vulnerable to extreme vibrations, and from the bottom."
	value = CATALOGUER_REWARD_EASY


/mob/living/simple_mob/vore/alienanimals/startreader
	name = "asteroid star treader"
	desc = "A slow, hard shelled creature that stalks asteroids."
	tt_desc = "Testudines Stellarus"
	catalogue_data = list(/datum/category_item/catalogue/fauna/startreader)

	icon = 'icons/mob/alienanimals_x32.dmi'
	icon_state = "startreader"
	icon_living = "startreader"
	icon_dead = "startreader_dead"

	faction = FACTION_SPACE_TURTLE
	maxHealth = 1000
	health = 1000
	movement_cooldown = 10

	see_in_dark = 10

	response_help  = "pets"
	response_disarm = "gently pushes aside"
	response_harm   = "punches"

	harm_intent_damage = 1
	melee_damage_lower = 1
	melee_damage_upper = 10
	attack_sharp = FALSE
	attacktext = list("chomped", "bashed", "monched", "bumped")

	ai_holder_type = /datum/ai_holder/simple_mob/melee/startreader

	min_oxy = 0
	max_oxy = 0
	min_tox = 0
	max_tox = 0
	min_co2 = 0
	max_co2 = 0
	min_n2 = 0
	max_n2 = 0
	minbodytemp = 0
	maxbodytemp = 900

	loot_list = list(/obj/random/underdark/uncertain = 25)

	armor = list(
			"melee" = 100,
			"bullet" = 100,
			"laser" = 100,
			"energy" = 100,
			"bomb" = 0,
			"bio" = 100,
			"rad" = 100)

	speak_emote = list("rumbles")

	say_list_type = /datum/say_list/startreader

	vore_active = TRUE
	vore_capacity = 2
	vore_bump_chance = 25
	vore_ignores_undigestable = 0
	vore_icons = SA_ICON_LIVING

	var/flipped = FALSE
	var/flip_cooldown = 0

	can_be_drop_prey = FALSE

/datum/say_list/startreader
	emote_see = list("bobs", "digs around","gnashes at something","yawns","snaps at something")
	emote_hear = list("thrumms","clicks","rattles","groans","burbles")


/mob/living/simple_mob/vore/alienanimals/startreader/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/startreader(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/datum/ai_holder/simple_mob/melee/startreader
	hostile = TRUE
	retaliate = TRUE
	destructive = TRUE
	violent_breakthrough = TRUE

/mob/living/simple_mob/vore/alienanimals/startreader/apply_melee_effects(mob/living/L)
	if(!isliving(L))
		return
	if(L.weakened) //Don't stun people while they're already stunned! That's SILLY!
		return
	if(prob(15))
		visible_message(span_danger("\The [src] trips \the [L]!"))
		L.weakened += rand(1,10)

/mob/living/simple_mob/vore/alienanimals/startreader/Life()
	. = ..()
	if(flip_cooldown == 1)
		flip_cooldown = 0
		flipped = FALSE
		handle_flip()
		visible_message(span_notice("\The [src] rights itself!!!"))
		return
	if(flip_cooldown)
		flip_cooldown --
		SetStunned(2)

/mob/living/simple_mob/vore/alienanimals/startreader/proc/handle_flip()
	if(flipped)
		armor = list(
			"melee" = 0,
			"bullet" = 0,
			"laser" = 0,
			"energy" = 0,
			"bomb" = 0,
			"bio" = 0,
			"rad" = 0)
		icon_living = "startreader_flipped"
		AdjustStunned(flip_cooldown)
	else
		armor = list(
			"melee" = 100,
			"bullet" = 100,
			"laser" = 100,
			"energy" = 100,
			"bomb" = 0,
			"bio" = 100,
			"rad" = 100)
		icon_living = "startreader"
		SetStunned(0)

	update_icon()
