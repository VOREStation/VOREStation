/////////////////////////////////////////////////////////////////
/mob/living/simple_mob/shadekin/red
	name = "red-eyed shadekin"
	eye_state = RED_EYES
	//hostile = TRUE
	//animal = TRUE
	//stop_when_pulled = FALSE
	//destroy_surroundings = TRUE
	armor = list(
			"melee" = 30,
			"bullet" = 20,
			"laser" = 20,
			"energy" = 50,
			"bomb" = 10,
			"bio" = 100,
			"rad" = 100)

	eye_desc = "red eyes"

	player_msg = "You hunt for energy to fuel yourself, not minding in the least \
	if you strip it off unsuspecting prey. You're stronger than other shadekin, faster, and more capable in \
	a brawl, but you barely generate any of your own energy. You can stand in a dark spot to gather scraps \
	of energy in a pinch, but otherwise need to take it, by force if necessary."
	vore_active = TRUE
	ai_holder_type = /datum/ai_holder/simple_mob/melee

/mob/living/simple_mob/shadekin/red/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/red(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

/mob/living/simple_mob/shadekin/red/white
	icon_state = "white"
/mob/living/simple_mob/shadekin/red/dark
	icon_state = "dark"
/mob/living/simple_mob/shadekin/red/brown
	icon_state = "brown"

/////////////////////////////////////////////////////////////////
/mob/living/simple_mob/shadekin/blue
	name = "blue-eyed shadekin"
	eye_state = BLUE_EYES
	health = 100
	//hostile = FALSE
	//animal = FALSE
	//stop_when_pulled = TRUE
	//specific_targets = TRUE //For finding injured people
	//destroy_surroundings = FALSE
	vore_standing_too = 1
	vore_pounce_chance = 100
	vore_ignores_undigestable = FALSE
	attacktext = list("shoved")
	armor = list(
			"melee" = 5,
			"bullet" = 5,
			"laser" = 5,
			"energy" = 5,
			"bomb" = 0,
			"bio" = 100,
			"rad" = 100)

	eye_desc = "blue eyes"
	shy_approach = TRUE
	stalker = TRUE

	player_msg = "You've chosen to generate your own energy rather than taking \
	it from others. Most of the time, anyway. You don't have a need to steal energy from others, and gather it up \
	without doing so, albeit slowly. Dark and light are irrelevant to you, they are just different places to explore and \
	discover new things and new people."
	vore_active = TRUE
	ai_holder_type = /datum/ai_holder/simple_mob/passive

/mob/living/simple_mob/shadekin/blue/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/blue(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 4 SECONDS, 4 SECONDS) //A little longer to compensate for the above
	return default_belly

/mob/living/simple_mob/shadekin/blue/white
	icon_state = "white"
/mob/living/simple_mob/shadekin/blue/dark
	icon_state = "dark"
/mob/living/simple_mob/shadekin/blue/brown
	icon_state = "brown"

/////////////////////////////////////////////////////////////////
/mob/living/simple_mob/shadekin/purple
	name = "purple-eyed shadekin"
	eye_state = PURPLE_EYES
	health = 150
	//hostile = FALSE
	//animal = TRUE
	//stop_when_pulled = FALSE
	//destroy_surroundings = TRUE
	armor = list(
		"melee" = 15,
		"bullet" = 15,
		"laser" = 15,
		"energy" = 15,
		"bomb" = 15,
		"bio" = 100,
		"rad" = 100)

	eye_desc = "purple eyes"
	shy_approach = TRUE
	stalker = TRUE

	player_msg = "You're familiar with generating your own energy, but occasionally \
	steal it from others when it suits you. You generate energy at a moderate pace in dark areas, and staying in well-lit \
	areas is taxing on your energy. You can harvest energy from others in a fight, but since you don't need to, you may \
	just choose to simply not fight."
	vore_active = TRUE
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate

/mob/living/simple_mob/shadekin/purple/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/purple(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

/mob/living/simple_mob/shadekin/purple/white
	icon_state = "white"
/mob/living/simple_mob/shadekin/purple/dark
	icon_state = "dark"
/mob/living/simple_mob/shadekin/purple/brown
	icon_state = "brown"

/////////////////////////////////////////////////////////////////
/mob/living/simple_mob/shadekin/yellow
	name = "yellow-eyed shadekin"
	eye_state = YELLOW_EYES
	health = 100
	//hostile = FALSE
	//animal = TRUE
	//stop_when_pulled = FALSE
	//destroy_surroundings = TRUE
	vore_ignores_undigestable = FALSE
	armor = list(
		"melee" = 5,
		"bullet" = 5,
		"laser" = 5,
		"energy" = 5,
		"bomb" = 0,
		"bio" = 100,
		"rad" = 100)

	eye_desc = "yellow eyes"
	stalker = FALSE
	check_for_observer = TRUE

	player_msg = "Your kind rarely ventures into realspace. Being in any well-lit \
	area is very taxing on you, but you gain energy extremely fast in any very dark area. You're weaker than other \
	shadekin, but your fast energy generation in the dark allows you to phase shift more often."

	nom_mob = TRUE
	vore_active = TRUE
	ai_holder_type = /datum/ai_holder/simple_mob/melee/hit_and_run

/mob/living/simple_mob/shadekin/yellow/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/yellow(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

/mob/living/simple_mob/shadekin/yellow/white
	icon_state = "white"
/mob/living/simple_mob/shadekin/yellow/dark
	icon_state = "dark"
/mob/living/simple_mob/shadekin/yellow/brown
	icon_state = "brown"

/mob/living/simple_mob/shadekin/yellow/retaliate
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate

/mob/living/simple_mob/shadekin/yellow/retaliate/white
	icon_state = "white"
/mob/living/simple_mob/shadekin/yellow/retaliate/dark
	icon_state = "dark"
/mob/living/simple_mob/shadekin/yellow/retaliate/brown
	icon_state = "brown"

/////////////////////////////////////////////////////////////////
/mob/living/simple_mob/shadekin/green
	name = "green-eyed shadekin"
	eye_state = GREEN_EYES
	health = 125
	//hostile = FALSE
	//animal = TRUE
	//stop_when_pulled = FALSE
	//destroy_surroundings = TRUE
	vore_ignores_undigestable = FALSE
	armor = list(
		"melee" = 5,
		"bullet" = 5,
		"laser" = 5,
		"energy" = 5,
		"bomb" = 0,
		"bio" = 100,
		"rad" = 100)

	eye_desc = "green eyes"
	stalker = TRUE
	check_for_observer = TRUE

	player_msg = "Your kind rarely ventures into realspace. Being in any well-lit area is very taxing on you, but you \
	have more experience than your yellow-eyed cousins. You gain energy decently fast in any very dark area. You're weaker than other \
	shadekin, but your slight energy generation constnatly, and especially in the dark allows for a good mix of uses."
	vore_active = TRUE
	ai_holder_type = /datum/ai_holder/simple_mob/passive

/mob/living/simple_mob/shadekin/green/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/green(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

/mob/living/simple_mob/shadekin/green/white
	icon_state = "white"
/mob/living/simple_mob/shadekin/green/dark
	icon_state = "dark"
/mob/living/simple_mob/shadekin/green/brown
	icon_state = "brown"

/////////////////////////////////////////////////////////////////
/mob/living/simple_mob/shadekin/orange
	name = "orange-eyed shadekin"
	eye_state = ORANGE_EYES
	health = 175
	//hostile = TRUE
	//animal = TRUE
	//stop_when_pulled = FALSE
	//destroy_surroundings = TRUE
	armor = list(
			"melee" = 20,
			"bullet" = 15,
			"laser" = 15,
			"energy" = 25,
			"bomb" = 10,
			"bio" = 100,
			"rad" = 100)

	eye_desc = "orange eyes"

	player_msg = "You usually hunt for energy to fuel yourself, though not as often as your red-eyed cousins. \
	You're stronger than most shadekin, faster, and more capable in a brawl, but you don't generate much of your own energy. \
	You can stand in a dark spot to gather some energy, but otherwise need to take it, by force if necessary."
	vore_active = TRUE
	ai_holder_type = /datum/ai_holder/simple_mob/melee

/mob/living/simple_mob/shadekin/orange/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/orange(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

/mob/living/simple_mob/shadekin/orange/white
	icon_state = "white"
/mob/living/simple_mob/shadekin/orange/dark
	icon_state = "dark"
/mob/living/simple_mob/shadekin/orange/brown
	icon_state = "brown"

/////////////////////////////////////////////////////////////////
//Fluffy specific fluffer
/mob/living/simple_mob/shadekin/blue/rivyr
	name = "Rivyr"
	desc = "She appears to be a fluffer of some sort. Deep blue eyes and curious attitude."
	icon_state = "rivyr"
	ai_holder_type = /datum/ai_holder/simple_mob/passive
	eye_desc = ""
	player_msg = "Mar? Mar mar. Mar mar mar. Mar. Mar mar? Mar! Mar. Marrrr."

/mob/living/simple_mob/shadekin/blue/rivyr/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/blue/rivyr(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

//Special event mob. "Hunger." - Rakshasa
/mob/living/simple_mob/shadekin/red/rakshasa
	name ="Rakshasa"
	desc = "A scary, black shadekin? Their body oozes like goop."
	icon_state = "rakshasa"
	player_msg = "You are Rakshasa. You are not to directly harm crew, only consume. You never speak a language. You have special emotes: 'evillaugh', 'evilno', 'evilbreath', 'evilbreath2', and 'goodripsound'"
	maxHealth = 1000000000000
	health = 1000000000000
	eye_state = "BLUE EYES"
	eye_icon_state = "e_rakshasa"
	comp = /datum/component/shadekin/full/rakshasa

/mob/living/simple_mob/shadekin/red/rakshasa/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/red/rakshasa(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

/mob/living/simple_mob/shadekin/red/rakshasa/Initialize(mapload)
	. = ..()
	if(comp)
		comp.dark_energy_infinite = TRUE

/mob/living/simple_mob/shadekin/red/rakshasa/get_available_emotes()
	. = GLOB.simple_mob_default_emotes.Copy()
	. += /datum/decl/emote/audible/evil_laugh
	. += /datum/decl/emote/audible/evil_no
	. += /datum/decl/emote/audible/evil_breathing
	. += /datum/decl/emote/audible/evil_breathing_2
	. += /datum/decl/emote/audible/goodripsound

/mob/living/simple_mob/shadekin/blue/luna
	name = "Luna"
	desc = "She appears to be a fuzzy critter of some sort. Her eyes shimmer a dark blue, glancing around curiously."
	icon_state = "luna"
	eye_desc = "blue eyes"
	player_msg = "You are a shadekin that goes by the name of Luna. Curious, you have tasked yourself and yourself alone \
	with studying this foreign world. Learn their language. Learn their culture. Adapt. Everything is wonderful and new, \
	and your mind is set on retaining knowledge of these odd planescape."

/mob/living/simple_mob/shadekin/blue/luna/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/blue/luna(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

//"All your chickens are belong to me!" - Zylas
/mob/living/simple_mob/shadekin/purple/zylas
	name ="Zylas"
	desc = "He's a chubby looking creature, black and grey fur accompanied by purple eyes and a large hoody."
	icon_state = "zylashoody"
	eye_desc = "purple eyes"
	player_msg = "You are Zylas. You enjoy scaring the local population and eating every chicken you find."

/mob/living/simple_mob/shadekin/purple/zylas/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/purple/zylas(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

//"Two scarves. No more, No Less." -Muninn
/mob/living/simple_mob/shadekin/blue/muninn
	name ="Muninn"
	desc = "A gray furred shadekin, a little on the hefty side. Rocks two scarves, one on the neck, one on the tail. \
	He seems eager to take in the various sights and sounds of the station"
	icon_state = "muninn"
	eye_desc = "blue eyes"
	player_msg = "You are Muninn. Today you feel... Curious."

/mob/living/simple_mob/shadekin/blue/muninn/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/blue/muninn(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

//"Here's a little lesson in the trickeries" -Muninn
/mob/living/simple_mob/shadekin/purple/muninn
	name ="Muninn"
	desc = "A gray furred shadekin, a little on the hefty side. Rocks two scarves, one on the neck, one on the tail.\
	He seems a little mischevious... better keep an eye on him."
	icon_state = "muninn"
	eye_desc = "purple eyes"
	player_msg = "You are Muninn. Today you feel... Mischevious."

/mob/living/simple_mob/shadekin/purple/muninn/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/purple/muninn(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

//Whealty's shadekin anno!
/mob/living/simple_mob/shadekin/purple/anno
	name ="Anno"
	desc = "A white furred shadekin with a chubby form. His ears seem to be close to even in length and his snout seems longer than the usual.\
	He seems energetic and playful."
	icon_state = "anno"
	eye_desc = "purple eyes"
	player_msg = "You are Anno, you are energetic and playful"

/mob/living/simple_mob/shadekin/purple/anno/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/purple/anno(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

/mob/living/simple_mob/shadekin/blue/roti
	name ="Roti"
	desc = "Roti is a shadekin with blue eyes, is chubby since he has eaten others before hand. He enjoys chocolate, the taste of it, the smell of it, he just wants anything sweet and chocolately to be in his belly. So be careful around him this is also a way to summon him by laying around chocolate and calling him out."
	icon_state = "roti"
	eye_desc = "blue eyes"
	player_msg = "You are Roti, a curious shadekin that wishes to learn from the station and eventually speak with them."

/mob/living/simple_mob/shadekin/blue/roti/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/shadekin/blue/roti(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 2 SECONDS, 2 SECONDS)
	return default_belly

//kcin2001's soft shadekin
/mob/living/simple_mob/shadekin/green/soft
	name = "Softpatch"
	desc = "A green eyed brown shadekin, looks fluffy and a bit chubby around the middle underneath his well worn cloak \
	He seems curious but ready to flee"
	icon_state = "soft"
	eye_desc = "soft green eyes"
	player_msg = "You are Softpatch, you like things that are soft and are curious about the beings in realspace"

//"Marr marr marr-marr maaarr marr?~ (Ever had your ass eaten by a shadekin before?~)" - Yrmir (Shadowfire117)
/mob/living/simple_mob/shadekin/orange/yrmir
	name = "Green and black shadekin" //Name is Yrmir and known only to other shadekins he talks to, he doesn't speak common to any degree so far
	desc = "An orange eyed shadekin, this one has a very dark coat with several spots with faintly glowing green patches of fur. \
	Said fur looks quite soft and warm with it filling out a bit, a closer look tells its a slim upper body while rump, hips and thighs are nice and filled out well. \
	While he may have a more padded out soft build below, the masculine part of them is quite visible as a large fat furred sack and sheath rests comfortably between his thighs. \
	From the way he looks at you, you get the feeling he is possibly scheming something fun, at least for himself."
	icon_state = "yrmir"
	eye_desc = "glimmering orange eyes"
	player_msg = "You are Yrmir, an orange shadekin with interest in revelry, trickery and pleasures. Mostly for you but to a degree to the willing and unwilling that interest you."
