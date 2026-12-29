GLOBAL_LIST_INIT(succubus_safewords, list(
	"pineapple",
	"red",
	"snuggletime",
	"bad touch",
	"hyperdodecahedron",
	"sriracha",
	"alright bingle",
	"abracadabra",
	"bicycle",
	"submarine",
	"avacado",
	"safe word",
))

/mob/living/simple_mob/vore/succubus
	name = "succubus"
	desc = "She's giving you the 'come hither' look."
	tt_desc = "Homo paramour"

	icon_state = "succubus"
	icon = 'icons/mob/vore.dmi'

	harm_intent_damage = 5
	melee_damage_lower = 2
	melee_damage_upper = 5

	response_help = "strokes"
	response_disarm = "pushes"
	response_harm = "bites"

	attacktext = list("swatted","bapped")

	say_list_type = /datum/say_list/succubus
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate/edible

	var/random_skin = 1
	var/list/skins = list(
		"succubus",
		"succubusbob",
		"succubusginger",
		"succubusclothed",
		"succubusbobclothed",
		"succubusgingerclothed"
	)
	var/safeword

	faction = FACTION_SUCCUBUS

/mob/living/simple_mob/vore/succubus/Initialize(mapload)
	. = ..()
	safeword = pick(GLOB.succubus_safewords)
	if(random_skin)
		icon_living = pick(skins)
		icon_rest = "[icon_living]asleep"
		icon_dead = "[icon_living]-dead"
		update_icon()

// Activate Noms!
/mob/living/simple_mob/vore/succubus
	vore_active = 1
	vore_bump_chance = 100
	vore_pounce_chance = 50
	vore_standing_too = 1
	vore_ignores_undigestable = 0
	vore_icons = SA_ICON_LIVING | SA_ICON_REST

/datum/say_list/succubus
	speak = list("Come here cutie!","Let me get a good look at you!","Want to spend a little quality time together?","I don't bite. Much.","Like what you see?","Feel free to sample the goods.")
	emote_hear = list("makes a kissing sound","giggles","lets out a needy whine")
	emote_see = list("gestures for you to come over","winks","smiles","stretches")

/mob/living/simple_mob/vore/succubus/load_default_bellies()
	var/datum/vore_data/custom_data = new /datum/vore_data/basic/shadekin(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	default_belly.escape_stun = 0.5 SECONDS

	custom_data = new /datum/vore_data/basic/shadekin(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)

	return default_belly

/mob/living/simple_mob/vore/succubus/hear_say(list/message_pieces, verb, italics, mob/speaker, sound/speech_sound, sound_vol)
	. = ..()

	// Don't do this if we have a player
	if(!has_AI())
		return

	// Ignore ourselves
	if(speaker == src)
		return

	// Only allow people inside us~ish to safeword
	if(get_turf(speaker) != get_turf(src))
		return

	var/string = multilingual_to_message(message_pieces)

	if(findtext(lowertext(string), safeword))
		vore_selected?.digest_mode = DM_DRAIN
		release_vore_contents()
		SetStunned(10)
		say("I'm sorry sweetie, are you okay?")

/mob/living/simple_mob/vore/succubus/animal_nom()
	. = ..()
	if(has_AI())
		whisper("Remember cutie, the safeword is \"[safeword]\"~")
