/mob/living/simple_mob/vore/bat
	name = "giant bat"
	desc = "Blimey, that's a big sky fox."
	tt_desc = "Homo paramour"

	icon_state = "bat"
	icon = 'icons/mob/vore.dmi'
	icon_living = "bat"
	icon_rest = "batasleep"
	icon_dead = "bat-dead"

	harm_intent_damage = 5
	melee_damage_lower = 2
	melee_damage_upper = 5

	response_help = "nuzzles"
	response_disarm = "flaps at"
	response_harm = "bites"

	attacktext = list("bites","scratches")

	say_list_type = /datum/say_list/bat
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate/edible

	faction = FACTION_VAMPIRE

	allow_mind_transfer = TRUE

// Activate Noms!
/mob/living/simple_mob/vore/bat
	vore_active = TRUE
	vore_bump_chance = 50
	vore_pounce_chance = 50
	vore_standing_too = 1
	vore_ignores_undigestable = 0
	vore_icons = SA_ICON_LIVING | SA_ICON_REST

/datum/say_list/bat
	speak = list("Chirp!")
	emote_hear = list("chirps","pings","clicks")
	emote_see = list("flaps","grooms itself")

/mob/living/simple_mob/vore/bat/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/bat(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	default_belly.escape_stun = 0.5 SECONDS
	return default_belly
