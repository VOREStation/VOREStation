/mob/living/simple_mob/vore/peasant
	name = "peasant"
	desc = "They're just about getting by."
	tt_desc = "Homo Sapiens"

	icon_state = "peasantfa"
	icon = 'icons/mob/vore.dmi'

	harm_intent_damage = 2
	melee_damage_lower = 1
	melee_damage_upper = 2

	response_help = "pats"
	response_disarm = "pushes"
	response_harm = "punches"

	attacktext = list("punched","kicked")

	say_list_type = /datum/say_list/peasant
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate/edible

	var/random_skin = 1
	var/list/skins = list(
		"peasantfa",
		"peasantfb",
		"peasantfc",
		"peasantma",
		"peasantmb"
	)

	faction = FACTION_PEASANT

/mob/living/simple_mob/vore/peasant/Initialize(mapload)
	. = ..()
	if(random_skin)
		icon_living = pick(skins)
		icon_rest = "[icon_living]asleep"
		icon_dead = "[icon_living]-dead"
		update_icon()

// Activate Noms!
/mob/living/simple_mob/vore/peasant
	vore_active = TRUE
	vore_bump_chance = 10
	vore_pounce_chance = 20
	vore_standing_too = 1
	vore_ignores_undigestable = 0
	vore_icons = SA_ICON_LIVING | SA_ICON_REST

/datum/say_list/peasant
	speak = list("Fine day!","What was I doing again? Oh yeah, nothing.","How are ya?","I sure do love bread.","Where did I leave my scraps of cloth?","Sure is a good time to exist, I guess.")
	emote_hear = list("yawns","'s stomach grumbles","shuffles")
	emote_see = list("exists","just stands there","smiles","looks around")

/mob/living/simple_mob/vore/peasant/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/peasant(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	default_belly.escape_stun = 0.5 SECONDS
	return default_belly
