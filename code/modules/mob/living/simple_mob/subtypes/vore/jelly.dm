/mob/living/simple_mob/vore/jelly
	name = "jelly blob"
	desc = "Some sort of undulating blob of slime!"

	icon_dead = "jelly_dead"
	icon_living = "jelly"
	icon_state = "jelly"
	icon = 'icons/mob/vore.dmi'

	swallowTime = 1 SECOND
	vore_active = TRUE
	vore_capacity = 3
	vore_default_mode = DM_DIGEST
	vore_icons = SA_ICON_LIVING
	vore_bump_chance = 100 //Don't want to be eaten? Watch your step. :)
	vore_bump_emote	= "glomps"
	vore_standing_too = TRUE
	vore_pounce_chance = 75
	vore_pounce_maxhealth = 80

	faction = FACTION_VIRGO2
	maxHealth = 50
	health = 50

	melee_damage_lower = 2
	melee_damage_upper = 7

	say_list_type = /datum/say_list/jelly
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate/jelly

	can_be_drop_prey = FALSE

	min_oxy = 0
	max_oxy = 0
	min_tox = 0
	max_tox = 0
	min_co2 = 0
	max_co2 = 0
	min_n2 = 0
	max_n2 = 0
	minbodytemp = 0

	allow_mind_transfer = TRUE

// Activate Noms!
	vore_active = TRUE
	vore_pounce_chance = 0
	vore_icons = SA_ICON_LIVING

/datum/say_list/jelly
	emote_hear = list("squishes","spluts","splorts","sqrshes","makes slime noises")
	emote_see = list("undulates quietly")

/datum/ai_holder/simple_mob/retaliate/jelly
	speak_chance = 2

/mob/living/simple_mob/vore/jelly/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/jelly(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS) // Hungry little bastards.
	return default_belly
