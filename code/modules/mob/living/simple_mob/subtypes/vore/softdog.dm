/datum/category_item/catalogue/fauna/woof
	name = "Wildlife - Dog"
	desc = "It's a relatively ordinary looking canine. \
	It has an ominous aura..."
	value = CATALOGUER_REWARD_EASY

/mob/living/simple_mob/vore/woof
	name = "dog"
	desc = "It is a relatively ordinary looking canine mutt! It radiates mischief!"
	tt_desc = "E Canis lupus softus"

	icon_state = "woof"
	icon_living = "woof"
	icon_dead = "woof_dead"
	icon_rest = "woof_rest"
	icon = 'icons/mob/vore.dmi'

	faction = FACTION_DOG
	maxHealth = 600
	health = 600
	movement_cooldown = -1

	response_help = "pets"
	response_disarm = "rudely paps"
	response_harm = "punches"

	harm_intent_damage = 5
	melee_damage_lower = 5
	melee_damage_upper = 1
	catalogue_data = list(/datum/category_item/catalogue/fauna/woof)

	var/knockdown_chance = 20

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

	attacktext = list("nipped", "chomped", "bullied", "gnaws on")
	attack_sound = 'sound/voice/bork.ogg'
	friendly = list("snoofs", "nuzzles", "ruffs happily at", "smooshes on")

	ai_holder_type = /datum/ai_holder/simple_mob/woof

	mob_size = MOB_SMALL

	has_langs = list(LANGUAGE_ANIMAL, LANGUAGE_CANILUNZT, LANGUAGE_GALCOM)
	say_list_type = /datum/say_list/softdog

/mob/living/simple_mob/vore/woof/Initialize(mapload)
	. = ..()

	add_verb(src, /mob/living/proc/ventcrawl)
	add_verb(src, /mob/living/proc/hide)

/datum/say_list/softdog
	speak = list("Woof~", "Woof!", "Yip!", "Yap!", "Yip~", "Yap~", "Awoooooo~", "Awoo!", "AwooooooooooOOOOOOoOooOoooOoOOoooo!")
	emote_hear = list("barks", "woofs", "yaps", "yips","pants", "snoofs")
	emote_see = list("wags its tail", "stretches", "yawns", "swivels its ears")
	say_maybe_target = list("Whuff?")
	say_got_target = list("Grrrr YIP YAP!!!")

/datum/ai_holder/simple_mob/woof
	hostile = FALSE
	cooperative = TRUE
	retaliate = TRUE
	speak_chance = 1
	wander = TRUE

// Activate Noms!
/mob/living/simple_mob/vore/woof
	vore_active = TRUE
	vore_capacity = 3
	vore_bump_chance = 5
	vore_bump_emote	= "greedily homms at"
	vore_pounce_chance = 5
	vore_ignores_undigestable = 0
	vore_icons = SA_ICON_LIVING

/mob/living/simple_mob/vore/woof/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/woof(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 0.1 SECONDS, 0.1 SECONDS)
	return default_belly

/obj/item/projectile/awoo_missile
	name = "awoo missile"
	icon_state = "force_missile"
	fire_sound = 'sound/voice/long_awoo.ogg'
	damage = 1
	damage_type = BRUTE
	check_armour = "melee"

	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser
	hitsound_wall = 'sound/voice/bork.ogg'

/mob/living/simple_mob/vore/woof/cass
	name = "Cass"
	desc = "Well trained, comfy company. They have a pretty red bow tied into their fur. They look very soft."

	icon_state = "cass"
	icon_living = "cass"
	icon_dead = "cass_dead"
	icon_rest = "cass_rest"
	ic_revivable = 0

	faction = FACTION_THEATRE
	gender = PLURAL
	ai_holder_type = /datum/ai_holder/simple_mob/woof/cass
	digestable = 0

/mob/living/simple_mob/vore/woof/cass/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/woof/cass(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 0.1 SECONDS, 0.1 SECONDS)
	return default_belly

/datum/ai_holder/simple_mob/woof/cass
	retaliate = 0
	violent_breakthrough = 0

/datum/ai_holder/simple_mob/ranged/kiting/threatening/woof
	hostile = 1
	retaliate = 1
	cooperative = TRUE
	speak_chance = 1
	lose_target_timeout = 0 // Easily distracted

/datum/ai_holder/simple_mob/woof/hostile
	hostile = 1
	retaliate = 1

/mob/living/simple_mob/vore/woof/apply_melee_effects(atom/A)
	if(isliving(A))
		var/mob/living/L = A
		if(prob(knockdown_chance))
			L.Weaken(3)
			L.visible_message(span_danger("\The [src] pounces on \the [L]!"))

/mob/living/simple_mob/vore/woof/hostile/melee

	movement_cooldown = -2

	ai_holder_type = /datum/ai_holder/simple_mob/woof/hostile

/mob/living/simple_mob/vore/woof/hostile/ranged

	ai_holder_type = /datum/ai_holder/simple_mob/ranged/kiting/threatening/woof

	projectiletype = /obj/item/projectile/awoo_missile
	projectilesound = 'sound/voice/long_awoo.ogg'

/mob/living/simple_mob/vore/woof/hostile/horrible

	ai_holder_type = /datum/ai_holder/simple_mob/ranged/kiting/threatening/woof
	armor = list(
			"melee" = 75,
			"bullet" = 75,
			"laser" = 75,
			"energy" = 75,
			"bomb" = 75,
			"bio" = 75,
			"rad" = 75)

	projectiletype = /obj/item/projectile/awoo_missile/heavy
	projectilesound = 'sound/voice/long_awoo.ogg'

/obj/item/projectile/awoo_missile/heavy
	damage = 50

/obj/item/projectile/forcebolt/harmless/awoobolt
	icon_state = "force_missile"
	fire_sound = 'sound/voice/long_awoo.ogg'
	damage = 0
	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser
	hitsound_wall = 'sound/voice/bork.ogg'

/mob/living/simple_mob/vore/woof/hostile/terrible

	ai_holder_type = /datum/ai_holder/simple_mob/ranged/kiting/threatening/woof

	projectiletype = /obj/item/projectile/forcebolt/harmless/awoobolt
	projectilesound = 'sound/voice/long_awoo.ogg'

/mob/living/simple_mob/vore/woof/cass/attack_hand(mob/living/carbon/human/M as mob)
	if(stat != DEAD)
		return ..()
	if(M.a_intent == I_HELP)
		M.visible_message("[M] pets [src].", runemessage = "pets [src]")
		if(do_after(M, 30 SECONDS, target = src))
			faction = M.faction
			revive()
			sight = initial(sight)
			see_in_dark = initial(see_in_dark)
			see_invisible = initial(see_invisible)
			update_icon()
			visible_message("[src] stops playing dead.", runemessage = "[src] stops playing dead")
		else
			M.visible_message("The petting was interrupted!!!", runemessage = "The petting was interrupted")
	return

GLOBAL_VAR_INIT(woof_maximum, 0)
GLOBAL_VAR_INIT(woof_current, 0)
/mob/living/simple_mob/vore/woof/hostile/aweful
	maxHealth = 100
	health = 100
	var/static/killswitch = FALSE

/mob/living/simple_mob/vore/woof/hostile/aweful/Initialize(mapload)
	. = ..()
	var/thismany = (rand(25,500)) / 100
	resize(thismany, animate = FALSE, uncapped = TRUE, ignore_prefs = TRUE)
	if(!GLOB.woof_current) //all our previous brothers have gone to valhallah
		GLOB.woof_maximum = 0 //Let's start duplicating again
	GLOB.woof_current++

/mob/living/simple_mob/vore/woof/hostile/aweful/Destroy()
	GLOB.woof_current--
	. = ..()

/mob/living/simple_mob/vore/woof/hostile/aweful/death()
	if(QDELETED(src))
		return
	. = ..()
	var/thismany = rand(0,3)
	if(!thismany || killswitch || GLOB.woof_maximum >= 20)
		visible_message(span_notice("\The [src] evaporates into nothing..."))
		qdel(src)
		return
	var/list/possiblewoofs = list(/mob/living/simple_mob/vore/woof/hostile/aweful/melee, /mob/living/simple_mob/vore/woof/hostile/aweful/ranged)
	for(var/i = 1 to thismany)
		var/mob/living/simple_mob/vore/woof/hostile/aweful/woof = pick(possiblewoofs)
		new woof(loc, src)
		GLOB.woof_maximum++
		visible_message(span_warning("Another [src] appears!"))
	qdel(src)

/mob/living/simple_mob/vore/woof/hostile/aweful/melee

	movement_cooldown = -2

	ai_holder_type = /datum/ai_holder/simple_mob/woof/hostile

/mob/living/simple_mob/vore/woof/hostile/aweful/ranged
	movement_cooldown = -2

	ai_holder_type = /datum/ai_holder/simple_mob/ranged/kiting/threatening/woof

	projectiletype = /obj/item/projectile/awoo_missile
	projectilesound = 'sound/voice/long_awoo.ogg'
