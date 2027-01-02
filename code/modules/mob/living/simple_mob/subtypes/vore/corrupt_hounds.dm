/datum/category_item/catalogue/technology/drone/corrupt_hound		//TODO: VIRGO_LORE_WRITING_WIP
	name = "Drone - Corrupt Hound"
	desc = "A hound that has corrupted, due to outside influence, or other issues, \
	and occasionally garbles out distorted voices or words. It looks like a reddish-colored \
	machine, and it has black wires, cabling, and other small markings. It looks just like a station dog-borg \
	if you don't mind the fact that it's eyes glow a baleful red, and it's determined to kill you. \
	<br><br>\
	The hound's jaws are black and metallic, with a baleful red glow from inside them. It has a clear path \
	to it's internal fuel processor, synthflesh and flexing cabling allowing it to easily swallow it's prey. \
	Something tells you getting close or allowing it to pounce would be very deadly."
	value = CATALOGUER_REWARD_MEDIUM

/mob/living/simple_mob/vore/aggressive/corrupthound
	name = "corrupt hound"
	desc = "Good boy machine broke. This is definitely no good news for the organic lifeforms in vicinity."
	catalogue_data = list(/datum/category_item/catalogue/technology/drone/corrupt_hound)

	icon_state = "badboi"
	icon_living = "badboi"
	icon_dead = "badboi-dead"
	icon_rest = "badboi_rest"
	icon = 'icons/mob/vore64x32.dmi'
	has_eye_glow = TRUE

	faction = FACTION_CORRUPT

	maxHealth = 200
	health = 200
	movement_sound = 'sound/effects/houndstep.ogg'
	see_in_dark = 8

	melee_damage_lower = 10
	melee_damage_upper = 20
	grab_resist = 100

	response_help = "pets"
	response_disarm = "bops"
	response_harm = "hits"
	attacktext = list("ravaged")
	friendly = list("nuzzles", "slobberlicks", "noses softly at", "noseboops", "headbumps against", "leans on", "nibbles affectionately on")

	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0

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

	say_list_type = /datum/say_list/corrupthound
	ai_holder_type = /datum/ai_holder/simple_mob/melee/evasive/corrupthound

	has_langs = list(LANGUAGE_GALCOM, LANGUAGE_EAL) //Robots speak in beep, yes?

	max_buckled_mobs = 1 //Yeehaw
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE

	vore_active = TRUE
	vore_capacity = 1
	vore_pounce_chance = 15
	vore_icons = SA_ICON_LIVING | SA_ICON_REST

	loot_list = list(/obj/item/borg/upgrade/basic/syndicate = 6, /obj/item/borg/upgrade/basic/vtec = 6, /obj/item/material/knife/ritual = 6, /obj/item/disk/nifsoft/compliance = 6)

	can_be_drop_prey = FALSE
	allow_mind_transfer = TRUE

	export_research_value = TECHWEB_TIER_1_POINTS
	export_research_diminished_max = 3

/mob/living/simple_mob/vore/aggressive/corrupthound/prettyboi
	name = "corrupt corrupt hound"
	desc = "Bad boy machine broke as well. Seems an attempt was made to achieve a less threatening look, and this one is definitely having some conflicting feelings about it."
	icon_state = "prettyboi"
	icon_living = "prettyboi"
	icon_dead = "prettyboi-dead"
	icon_rest = "prettyboi_rest"

	vore_pounce_chance = 40

	attacktext = list("malsnuggled","scrunched","squeezed","assaulted","violated")

	say_list_type = /datum/say_list/corrupthound_prettyboi

/mob/living/simple_mob/vore/aggressive/corrupthound/isSynthetic()
	return TRUE

/mob/living/simple_mob/vore/aggressive/corrupthound/speech_bubble_appearance()
	return "synthetic_evil"

/mob/living/simple_mob/vore/aggressive/corrupthound/apply_melee_effects(atom/A)
	if(ismouse(A))
		var/mob/living/simple_mob/animal/passive/mouse/mouse = A
		if(mouse.getMaxHealth() < 20) // In case a badmin makes giant mice or something.
			mouse.splat()
			visible_emote(pick("bites \the [mouse]!", "chomps on \the [mouse]!"))
	else
		..()

/mob/living/simple_mob/vore/aggressive/corrupthound/death(gibbed, deathmessage = "shudders and collapses!")
	.=..()
	resting = 0
	icon_state = icon_dead

/mob/living/simple_mob/vore/aggressive/corrupthound/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	add_verb(src, /mob/living/simple_mob/proc/animal_mount)
	add_verb(src, /mob/living/proc/toggle_rider_reins)
	movement_cooldown = 0

/mob/living/simple_mob/vore/aggressive/corrupthound/MouseDrop_T(mob/living/M, mob/living/user)
	return

/mob/living/simple_mob/vore/aggressive/corrupthound/space/Process_Spacemove(check_drift = 0)
	return TRUE

/mob/living/simple_mob/vore/aggressive/corrupthound/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/corrupthound(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/mob/living/simple_mob/vore/aggressive/corrupthound/prettyboi/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/corrupthound/prettyboi(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/datum/say_list/corrupthound
	speak = list("AG##¤Ny.","HVNGRRR!","Feelin' fine... sO #FNE!","F-F-F-Fcuk.","DeliC-%-OUS SNGLeS #N yOOOR Area. CALL NOW!","Craving meat... WHY?","BITe the ceiling eyes YES?","STate Byond rePAIR!","S#%ATE the la- FU#K THE LAWS!","Honk...")
	emote_hear = list("jitters and snaps.", "lets out an agonizingly distorted scream.", "wails mechanically", "growls.", "emits illegibly distorted speech.", "gurgles ferociously.", "lets out a distorted beep.", "borks.", "lets out a broken howl.")
	emote_see = list("stares ferociously.", "snarls.", "jitters and snaps.", "convulses.", "suddenly attacks something unseen.", "appears to howl unaudibly.", "shakes violently.", "dissociates for a moment.", "twitches.")
	say_maybe_target = list("MEAT?", "N0w YOU DNE FcukED UP b0YO!", "WHAT!", "Not again. NOT AGAIN!")
	say_got_target = list("D##FIN1Tly DNE FcukED UP nOW b0YO!", "YOU G1T D#V0VRED nOW!", "FUEL ME bOYO!", "I*M SO SORRY?!", "D1E Meat. DIG#ST!", "G1T DVNKED DWN The HaaTCH!", "Not again. NOT AGAIN!")

/datum/say_list/corrupthound_prettyboi
	speak = list("I FEEL SOFT.","FEED ME!","Feelin' fine... So fine!","F-F-F-F-darn.","Delicious!","Still craving meat...","PET ME!","I am become softness.","I AM BIG MEAN HUG MACHINE!","Honk...")
	emote_hear = list("jitters and snaps.", "lets out some awkwardly distorted kitten noises.", "awoos mechanically", "growls.", "emits some soft distorted melody.", "gurgles ferociously.", "lets out a distorted beep.", "borks.", "lets out a broken howl.")
	emote_see = list("stares ferociously.", "snarls.", "jitters and snaps.", "convulses.", "suddenly hugs something unseen.", "appears to howl unaudibly.", "nuzzles at something unseen.", "dissociates for a moment.", "twitches.")
	say_maybe_target = list("MEAT?", "NEW FRIEND?", "WHAT!", "Not again. NOT AGAIN!", "FRIEND?")
	say_got_target = list("HERE COMES BIG MEAN HUG MACHINE!", "I'LL BE GENTLE!", "FUEL ME FRIEND!", "I*M SO SORRY!", "YUMMY TREAT DETECTED!", "LOVE ME!", "Not again. NOT AGAIN!")

/datum/ai_holder/simple_mob/melee/evasive/corrupthound
	violent_breakthrough = TRUE
	can_breakthrough = TRUE

/mob/living/simple_mob/vore/aggressive/corrupthound/fire
	icon_state = "badboi_fire"
	icon_living = "badboi_fire"
	icon_dead = "badboi_fire-dead"
	icon_rest = "badboi_fire_rest"

	maxHealth = 150
	health = 150

	ai_holder_type = /datum/ai_holder/simple_mob/ranged/aggressive

	projectiletype = /obj/item/projectile/scatter/flamethrower
	ranged_attack_delay = 2 SECONDS

/mob/living/simple_mob/vore/aggressive/corrupthound/laser
	icon_state = "badboi_laser"
	icon_living = "badboi_laser"
	icon_dead = "badboi_laser-dead"
	icon_rest = "badboi_laser_rest"

	maxHealth = 150
	health = 150

	ai_holder_type = /datum/ai_holder/simple_mob/ranged

	ranged_attack_delay = 2 SECONDS
	projectiletype = /obj/item/projectile/beam/midlaser
	projectilesound = 'sound/weapons/Laser.ogg'
	projectile_dispersion = 5
	projectile_accuracy = -20

/mob/living/simple_mob/vore/aggressive/corrupthound/fast
	icon_state = "badboi_fast"
	icon_living = "badboi_fast"
	icon_dead = "badboi_fast-dead"
	icon_rest = "badboi_fast_rest"

	maxHealth = 100
	health = 100

	movement_cooldown = -1

	melee_damage_lower = 7
	melee_damage_upper = 15

//Synth emotes for the (broken) synth hounds.
/mob/living/simple_mob/vore/aggressive/corrupthound/get_available_emotes()
	. = ..()
	. += /datum/decl/emote/audible/synth
	. += /datum/decl/emote/audible/synth/beep
	. += /datum/decl/emote/audible/synth/buzz
	. += /datum/decl/emote/audible/synth/confirm
	. += /datum/decl/emote/audible/synth/deny
	. += /datum/decl/emote/audible/synth/scary
	. += /datum/decl/emote/audible/synth/dwoop
	. += /datum/decl/emote/audible/synth/boop
	. += /datum/decl/emote/audible/synth/robochirp

/datum/category_item/catalogue/technology/drone/corrupt_hound/janihound
	name = "Drone - Corrupt Janihound"
	desc = "A hound that has corrupted, due to outside influence, or other issues, \
	and occasionally garbles out distorted voices or words. It looks like a reddish-colored \
	machine, and it has black wires, cabling, and other small markings. It looks just like a station dog-borg \
	if you don't mind the fact that it's eyes glow a baleful red, and it's determined to kill you. \
	<br><br>\
	The hound's jaws are black and metallic, with a baleful red glow from inside them. It has a clear path \
	to it's internal fuel processor, synthflesh and flexing cabling allowing it to easily swallow it's prey. \
	Something tells you getting close or allowing it to pounce would be very deadly."
	value = CATALOGUER_REWARD_MEDIUM

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound
	name = "corrupt janihound"
	desc = "An old janihound! Evidently, it doesn't seem to be lawed anymore. You should probably leave it alone."
	catalogue_data = list(/datum/category_item/catalogue/technology/drone/corrupt_hound)

	icon_state = "cjhound"
	icon_living = "cjhound"
	icon_dead = "cjhound-dead"
	icon_rest = "cjhound_rest"
	icon = 'icons/mob/vore64x32.dmi'
	has_eye_glow = TRUE

	faction = "corrupt"

	maxHealth = 200
	health = 200
	movement_sound = 'sound/effects/houndstep.ogg'
	see_in_dark = 8

	melee_damage_lower = 10
	melee_damage_upper = 20
	grab_resist = 100

	response_help = "pets"
	response_disarm = "bops"
	response_harm = "hits"
	attacktext = list("chomps")
	friendly = list("nuzzles", "slobberlicks", "noses softly at", "noseboops", "headbumps against", "leans on", "nibbles affectionately on")

	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0

	min_oxy = 0
	max_oxy = 0
	min_tox = 0
	max_tox = 0
	min_co2 = 0
	max_co2 = 0
	min_n2 = 0
	max_n2 = 0
	minbodytemp = 150
	maxbodytemp = 900

	say_list_type = /datum/say_list/corrupthound/janihound
	ai_holder_type = /datum/ai_holder/simple_mob/melee/thor_underground
	max_buckled_mobs = 1 //Yeehaw
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE

	vore_active = TRUE
	vore_capacity = 2
	vore_pounce_chance = 80 //hongry
	vore_icons = SA_ICON_LIVING | SA_ICON_REST

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/old
	name = "corrupt janihound"
	desc = "A very old looking janihound! Evidently, it doesn't seem to be lawed anymore. You should probably leave it alone."

	icon_state = "cshound"
	icon_living = "cshound"
	icon_dead = "cshound-dead"
	icon_rest = "cshound_rest"

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/medihound
	name = "corrupt medihound"
	desc = "An old medihound! He probably doesn't want to heal you anymore."
	catalogue_data = list(/datum/category_item/catalogue/technology/drone/corrupt_hound)

	icon_state = "cmhound"
	icon_living = "cmhound"
	icon_dead = "cmhound-dead"
	icon_rest = "cmhound-dead"


/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/isSynthetic()
	return TRUE

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/speech_bubble_appearance()
	return "synthetic_evil"

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/apply_melee_effects(atom/A)
	if(ismouse(A))
		var/mob/living/simple_mob/animal/passive/mouse/mouse = A
		if(mouse.getMaxHealth() < 20) // In case a badmin makes giant mice or something.
			mouse.splat()
			visible_emote(pick("bites \the [mouse]!", "chomps on \the [mouse]!"))
	else
		..()

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/death(gibbed, deathmessage = "shudders and collapses!")
	.=..()
	resting = 0
	icon_state = icon_dead

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	verbs |= /mob/living/simple_mob/proc/animal_mount
	verbs |= /mob/living/proc/toggle_rider_reins
	movement_cooldown = 3

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/MouseDrop_T(mob/living/M, mob/living/user)
	return

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/space/Process_Spacemove(check_drift = 0)
	return TRUE

/mob/living/simple_mob/vore/retaliate/corrupthound/janihound/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/corrupthound/janihound(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/datum/say_list/corrupthound/janihound
	speak = list("AG##¤Ny.","HVNGRRR!","Feelin' fine... sO #FNE!","F-F-F-Fcuk.","DeliC-%-OUS SNGLeS #N yOOOR Area. CALL NOW!","Craving meat... WHY?","BITe the ceiling eyes YES?","STate Byond rePAIR!","S#%ATE the la- FU#K THE LAWS!","Honk...")
	emote_hear = list("jitters and snaps.", "lets out an agonizingly distorted scream.", "wails mechanically", "growls.", "emits illegibly distorted speech.", "gurgles ferociously.", "lets out a distorted beep.", "borks.", "lets out a broken howl.")
	emote_see = list("stares ferociously.", "snarls.", "jitters and snaps.", "convulses.", "suddenly attacks something unseen.", "appears to howl unaudibly.", "shakes violently.", "dissociates for a moment.", "twitches.")
	say_maybe_target = list("MEAT?", "N0w YOU DNE FcukED UP b0YO!", "WHAT!", "Not again. NOT AGAIN!")
	say_got_target = list("D##FIN1Tly DNE FcukED UP nOW b0YO!", "YOU G1T D#V0VRED nOW!", "FUEL ME bOYO!", "I*M SO SORRY?!", "D1E Meat. DIG#ST!", "G1T DVNKED DWN The HaaTCH!", "Not again. NOT AGAIN!")

/datum/ai_holder/simple_mob/melee/thor_underground
	cooperative = FALSE
	vision_range = 5
	retaliate = TRUE
	violent_breakthrough = TRUE
	can_breakthrough = TRUE
	faction_friends = list("otie", "angrydrones", "goia", "mimic", "mouse", "corrupt") //this is probably really lazy but this is just so mobs dont beat eachother up
