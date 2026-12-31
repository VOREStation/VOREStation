/mob/living/simple_mob/animal/passive/fox
	name = "fox"
	desc = "It's a fox. I wonder what it says?"
	tt_desc = "Vulpes vulpes"

	icon_state = "fox2"
	icon_living = "fox2"
	icon_dead = "fox2_dead"
	icon_rest = "fox2_rest"
	icon = 'icons/mob/pets.dmi'

	movement_cooldown = -1
	see_in_dark = 6
	mob_size = MOB_SMALL //Foxes are not smaller than cats so bumping them up to small

	faction = FACTION_FOX

	response_help = "scritches"
	response_disarm = "gently pushes aside"
	response_harm = "kicks"

	min_oxy = 16 			//Require atleast 16kPA oxygen
	minbodytemp = 223		//Below -50 Degrees Celcius
	maxbodytemp = 323		//Above 50 Degrees Celcius

	meat_amount = 2
	meat_type = /obj/item/reagent_containers/food/snacks/meat/fox

	say_list_type = /datum/say_list/fox
	ai_holder_type = /datum/ai_holder/simple_mob/fox
	holder_type = /obj/item/holder/fox

	var/turns_since_scan = 0
	var/mob/flee_target

/datum/say_list/fox
	speak = list("Ack-Ack","Ack-Ack-Ack-Ackawoooo","Awoo","Tchoff")
	emote_hear = list("howls","barks","geckers",)
	emote_see = list("shakes its head", "shivers", "geckers")
	say_maybe_target = list("Yip?","Yap?")
	say_got_target = list("YAP!","YIP!")

/datum/ai_holder/simple_mob/fox
	hostile = FALSE
	cooperative = TRUE
	returns_home = FALSE
	retaliate = TRUE
	can_flee = TRUE
	speak_chance = 1 // If the mob's saylist is empty, nothing will happen.
	wander = TRUE
	base_wander_delay = 4

/mob/living/simple_mob/animal/passive/fox/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/fox(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/mob/living/simple_mob/animal/passive/fox/apply_melee_effects(atom/A)
	if(ismouse(A))
		var/mob/living/simple_mob/animal/passive/mouse/mouse = A
		if(mouse.getMaxHealth() < 20) // In case a badmin makes giant mice or something.
			mouse.splat()
			visible_emote(pick("bites \the [mouse]!", "toys with \the [mouse].", "chomps on \the [mouse]!"))
	else
		..()

/mob/living/simple_mob/animal/passive/fox/MouseDrop(atom/over_object)
	var/mob/living/carbon/H = over_object
	if(!istype(H) || !Adjacent(H)) return ..()

	if(H.a_intent == I_HELP)
		get_scooped(H)
		return
	else
		return ..()

/mob/living/simple_mob/animal/passive/fox/get_scooped(mob/living/carbon/grabber)
	if (stat >= DEAD)
		return //since the holder icon looks like a living cat
	..()

/mob/living/simple_mob/animal/passive/fox/renault/IIsAlly(mob/living/L)
	if(L == friend) // Always be pals with our special friend.
		return TRUE

	. = ..()

	if(.) // We're pals, but they might be a dirty mouse (or any other small fun to kill pest)...
		if(HAS_TRAIT(L, TRAIT_AMBIENT_PEST_MOB))
			return FALSE // Cats and mice can never get along.

/mob/living/simple_mob/animal/passive/fox/renault/verb/become_friends()
	set name = "Become Friends"
	set category = "IC.Game"
	set src in view(1)

	var/mob/living/L = usr
	if(!istype(L))
		return // Fuck off ghosts.

	if(friend)
		if(friend == L)
			to_chat(L, span_notice("\The [src] is already your friend!"))
			return
		else
			to_chat(L, span_warning("\The [src] ignores you."))
			return

	friend = L
	face_atom(L)
	to_chat(L, span_notice("\The [src] is now your friend!"))
	visible_emote(pick("nips [friend].", "brushes against [friend].", "tugs on [friend].", "chrrrrs."))

	if(has_AI())
		var/datum/ai_holder/AI = ai_holder
		AI.set_follow(friend)

/* Old fox friend AI, I'm not sure how to add the fancy "friend is dead" stuff so I'm commenting it out for someone else to figure it out, this is just baseline stuff.
//Basic friend AI
/mob/living/simple_mob/animal/passive/fox/fluff
	var/mob/living/carbon/human/friend
	var/befriend_job = null

/mob/living/simple_mob/animal/passive/fox/fluff/Life()
	. = ..()
	if(!. || !friend) return

	var/friend_dist = get_dist(src,friend)

	if (friend_dist <= 4)
		if(stance == STANCE_IDLE)
			if(set_follow(friend))
				handle_stance(STANCE_FOLLOW)

	if (friend_dist <= 1)
		if (friend.stat >= DEAD || friend.health <= config.health_threshold_softcrit)
			if (prob((friend.stat < DEAD)? 50 : 15))
				var/verb = pick("yaps", "howls", "whines")
				audible_emote(pick("[verb] in distress.", "[verb] anxiously."))
		else
			if (prob(5))
				visible_emote(pick("nips [friend].",
								   "brushes against [friend].",
								   "tugs on [friend].",
								   "chrrrrs."))
	else if (friend.health <= 50)
		if (prob(10))
			var/verb = pick("yaps", "howls", "whines")
			audible_emote("[verb] anxiously.")

/mob/living/simple_mob/animal/passive/fox/fluff/verb/friend()
	set name = "Become Friends"
	set category = "IC.Game"
	set src in view(1)

	if(friend && usr == friend)
		set_dir(get_dir(src, friend))
		say("Yap!")
		return

	if (!(ishuman(usr) && befriend_job && usr.job == befriend_job))
		to_chat(usr, span_notice("[src] ignores you."))
		return

	friend = usr

	set_dir(get_dir(src, friend))
	say("Yap!")
*/

//Captain fox
/mob/living/simple_mob/animal/passive/fox/renault
	name = "Renault"
	desc = "Renault, the " + JOB_SITE_MANAGER + "'s trustworthy fox. I wonder what it says?"
	tt_desc = "Vulpes nobilis"
	//befriend_job = "Site Manager" Sebbe edit: couldn't make this work, commenting out for now.

	var/mob/living/friend = null // Our best pal, who we'll follow. awoo.
	ai_holder_type = /datum/ai_holder/simple_mob/passive
	makes_dirt = FALSE	// No more dirt

/mob/living/simple_mob/animal/passive/fox/renault/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/fox/renault(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/mob/living/simple_mob/animal/passive/fox/syndicate
	name = "syndi-fox"
	desc = "It's a DASTARDLY fox! The horror! Call the shuttle!"
	tt_desc = "Vulpes malus"
	icon = 'icons/mob/pets.dmi'
	icon_state = "syndifox"
	icon_living = "syndifox"
	icon_dead = "syndifox_dead"
	icon_rest = "syndifox_rest"

	// this fox wears a hardsuit
	maxHealth = 100
	health = 100
	min_oxy = 0
	max_oxy = 0
	min_tox = 0
	max_tox = 0
	min_co2 = 0
	max_co2 = 0
	min_n2 = 0
	max_n2 = 0
	minbodytemp = 0

/mob/living/simple_mob/animal/passive/fox/beastmode
	movement_cooldown = 1
