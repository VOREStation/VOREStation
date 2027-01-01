/mob/living/simple_mob/vore/horse/unicorn
	name = "unicorn"
	icon_state = "unicorn"
	icon_living = "unicorn"
	icon_dead = "unicorn-dead"
	icon = 'icons/mob/vore64x64.dmi'
	desc = "A bright white horse-like creature with a golden horn protruding from its forehead. It's mane and hooves is a similarly golden."
	tt_desc = "Equus unicornis"

	vore_capacity = 2
	maxHealth = 250
	health = 250
	meat_amount = 10

	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0
	mount_offset_y = 22
	say_list_type = /datum/say_list/horse/unicorn
	ai_holder_type = /datum/ai_holder/simple_mob/vore
	minbodytemp = 0
	movement_cooldown = 1

	vore_bump_chance = 75
	vore_pounce_chance = 75
	vore_pounce_maxhealth = 200
	vore_bump_emote	= "chomps down on"

	faction = FACTION_GLAMOUR

	projectiletype = /obj/item/projectile/beam/rainbow
	projectilesound = 'sound/weapons/sparkle.ogg'
	projectile_dispersion = 7
	projectile_accuracy = -20

/mob/living/simple_mob/vore/horse/unicorn/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/unicorn(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	default_belly.escape_stun = 0.5 SECONDS
	return default_belly

/datum/say_list/horse/unicorn
	speak = list("...","?")
	emote_hear = list("makes some sort of sparkling sound","whinnies with the most beautiful sounds")
	emote_see = list("twinkles prettily", "shakes its mane", "looks so very regal")

/mob/living/simple_mob/vore/horse/unicorn/hostile
	ai_holder_type = /datum/ai_holder/simple_mob/ranged/aggressive/unicorn

/datum/ai_holder/simple_mob/ranged/aggressive/unicorn
	pointblank = FALSE

/mob/living/simple_mob/vore/horse/unicorn/beastmode //for hanner TF
	projectiletype = null
	maxHealth = 100
	health = 100
