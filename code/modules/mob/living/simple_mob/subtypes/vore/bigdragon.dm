/*
HARK, YON CODE DIVER.
What lays before you is a lot of spaghetti in order to make a fairly unique boss mob.
Scour its code if you dare.

Here's a summary, however.

This is a 128x92px mob with sprites drawn by Przyjaciel (thanks mate) and some codersprites.

The bigdragon is an 800 health hostile boss mob with three special attacks.
The first (disarm intent) is a charge attack that activates when the target is >5 tiles away and requires line of sight.
While charging, the dragon can run up/down cliffs harmlessly, but will thunk into objects for a brief stun.
Charging requires direct line of sight to start the attack.
Charging directly onto someone deals 50 brute and stuns them, likely with vore to follow.
Charging next to someone will deal 20 brute and send them flying.

The second (grab intent) is a tail sweep attack that activates when 2 or more hostiles are within 2 tiles of it.
The tail sweep deals 20 brute to all targets and throws them back a great distance with a brief stun.
Tail sweeping while ontop of a target will deal 50 brute like the charge above.

The third (harm intent) is a telegraphed flame swathe attack. The inidividual flame pellets deal 30 burn each and set mobs and carbons on fire alike.
This attack is the mobs default attack.

When the big dragon is below 1/2 health, or was previously friendly and was pissed off, it will enrage.
While enraged, the dragon will NOT stop and stand still while telegraphing its attacks.
This is exceptionally dangerous, as it will actively breathe fire whilest pursuing a target.

DO NOT challenge this beast in open fields. You need cover to survive.
Unless you're a tesh or something I guess. Speed.

As a flex, this mob has six vore organs.
It will swap between two variants (heal and digest) depending on if it's friendly or not.
It will eat prey with its maw, which has code in place to automatically push prey deeper over time.
The mob will only get increased "fullness" for prey who have made it to its stomach. Y'know. So the fat sprites make sense.

This mob can be made friendly by supplying it with a gold coin or a gold ingot. I'd make it every gold item, but then you could just raid its hoard for an easy tame. And that's lame.

While friendly, it will actively search for players with <95% health and attempt to vore them into its heal bellies.
On success, the targets are also injected with some helpful chemicals. Just to make sure they don't.. y'know, die while being swallowed.

The mobs icons are modular and interchangeable, there's even a neat verb in the abilities tab when player controlled to pick and choose what you want.
Otherwise, when naturally spawned, their icons are picked from a curated list.

I think I covered everything.
*/

///
///		Main type
///

/mob/living/simple_mob/vore/bigdragon
	name = "large dragon"
	desc = "A large, intimidating creature reminiscent of the traditional idea of medieval fire breathing lizards."
	catalogue_data = list(/datum/category_item/catalogue/fauna/bigdragon)
	tt_desc = "S Draco Ignis"
	icon = 'icons/mob/vore128x64.dmi'
	icon_state = "dragon_bodyScaled"
	icon_rest = "dragon_maneNone"
	icon_living = "dragon_maneNone"
	player_msg = "You can perform a charge attack by disarm intent clicking somewhere. Grab intent clicking will perform a tail sweep and fling any nearby mobs. You can fire breath with harm intent. Your attacks have cooldowns associated with them. You can heal slowly by resting. Check your abilities tab for other functions!"
	meat_amount = 40
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	pixel_x = -48
	default_pixel_x = -48
	old_x = -48
	old_y = 0
	vis_height = 92
	melee_damage_lower = 35
	melee_damage_upper = 25
	melee_miss_chance = 0
	melee_attack_delay = 0
	friendly = list("nudges", "sniffs on", "rumbles softly at", "slobberlicks")
	response_help = "pats"
	response_disarm = "shoves"
	response_harm = "smacks"
	movement_cooldown = 2
	maxHealth = 800
	attacktext = list("slashed")
	see_in_dark = 8
	minbodytemp = 0
	maxbodytemp = 99999
	min_oxy = 0
	heat_resist = 1
	ai_holder_type = /datum/ai_holder/simple_mob/intentional/dragon
	max_buckled_mobs = 1
	mount_offset_y = 32
	mount_offset_x = -16
	can_buckle = 1
	buckle_movable = 1
	buckle_lying = 0
	vore_bump_chance = 50
	vore_pounce_chance = 100
	vore_active = TRUE
	vore_icons = 2
	vore_capacity = 2
	vore_pounce_maxhealth = 125
	vore_bump_emote = "tries to snap up"
	icon_dead = "dragon-dead"
	faction = FACTION_DRAGON
	glow_range = 7
	glow_intensity = 3
	glow_color = "#ED9200"
	say_list_type = /datum/say_list/bigdragon
	devourable = 0	//No
	universal_understand = 1 //So they can hear synth speach
	max_tox = 0 // for virgo3b survivability
	max_co2 = 0 // Also needed for 3b Survivability otherwise it chokes to death

	special_attack_min_range = 1
	special_attack_max_range = 10
	special_attack_cooldown = 80

	export_research_value = TECHWEB_TIER_4_POINTS
	export_research_diminished_max = 2

	plane = MOB_PLANE

	//Dragon vars
	var/notame
	var/norange
	var/nospecial
	var/noenrage
	var/enraged
	var/flametoggle = 1
	var/specialtoggle = 1
	var/obj/belly/gut1
	var/obj/belly/gut2
	var/small = 0
	var/small_icon = 'icons/mob/bigdragon_small.dmi'
	var/small_icon_state = "dragon_small"
	var/flames
	var/firebreathtimer
	var/chargetimer

	tame_items = list(
	/obj/item/coin/gold = 100,
	/obj/item/stack/material/gold = 100
	)

	//recycling spider lunge with some modifications
	var/charge_warmup = 2 SECOND
	var/charge_sound = 'sound/weapons/spiderlunge.ogg'

	//Modular icons. Lists are referred to when picking styles.

	//Sprites are layered ontop of one-another in order of this list
	var/list/overlay_colors = list(
		"Underbelly" = "#FFFFFF",
		"Body" = "#FFFFFF",
		"Ears" = "#FFFFFF",
		"Mane" = "#FFFFFF",
		"Horns" = "#FFFFFF",
		"Eyes" = "#FFFFFF"
	)
	//If you add any more, it's as easy as adding the icons to these lists
	var/list/underbelly_styles = list(
		"Smooth",
		"Plated"
	)
	var/under
	var/list/body_styles = list(
		"Smooth",
		"Scaled"
	)
	var/body
	var/list/ear_styles = list(
		"Normal"
	)
	var/ears
	var/list/mane_styles = list(
		"None",
		"Shaggy",
		"Dorsalfin"
	)
	var/mane
	var/list/horn_styles = list(
		"Pointy",
		"Curved",
		"Curved2",
		"Jagged",
		"Crown",
		"Skull"
	)
	var/horns
	var/list/eye_styles = list(
		"Normal"
	)
	var/eyes

	can_be_drop_prey = FALSE

///
///		Subtypes
///

/mob/living/simple_mob/vore/bigdragon/Destroy()
	gut1 = null
	gut2 = null
	. = ..()

/mob/living/simple_mob/vore/bigdragon/friendly
	ai_holder_type = /datum/ai_holder/simple_mob/healbelly/retaliate/dragon
	desc = "A large, intimidating creature reminiscent of the traditional idea of medieval fire breathing lizards. This one seems particularly relaxed and jovial."
	faction = FACTION_NEUTRAL
	player_msg = "You're a variant of the large dragon stripped of its firebreath attack (harm intent). You can still charge (disarm) and tail sweep (grab). Rest to heal slowly. Check your abilities tab for functions."
	norange = 1
	noenrage = 1
	nom_mob = TRUE

// Weakened variant for maintpreds
/mob/living/simple_mob/vore/bigdragon/friendly/maintpred
	name = "lesser dragon"
	desc = "A large, intimidating creature reminiscent of the traditional idea of medieval fire breathing lizards. This one seems weaker than the rest."
	player_msg = "You're a nerfed variant of the large dragon with reduced health, reduced melee damage and your special attacks disabled. Resting will heal you slowly over time. Check abilities tab for functions."
	nospecial = 1
	maxHealth = 200
	melee_damage_lower = 20
	melee_damage_upper = 15
	allow_mind_transfer = TRUE

///
///		Misc define stuff
///

/datum/say_list/bigdragon
	speak = list("Rhf.", "Hrff.", "Grph.", "Rhrrr.")
	emote_hear = list("chuffs", "rawrs", "wehs", "roars", "scoffs", "yawns")
	emote_see = list("licks their chops", "stretches", "yawns", "snarls")
	say_maybe_target = list("Hrmph?")
	say_got_target = list("FOOL.", "+INSOLENT+.", "YOU'VE MADE A MISTAKE TODAY.")

/datum/category_item/catalogue/fauna/bigdragon
	name = "Invasive Fauna - Large Dragon"
	desc = "Classification: S Draco Ignis\
	<br><br>\
	Dragons have long since been a familiar species across the frontier,\
	with origins tracing them all the way back to originating somewhere within the Sol system.\
	While they are in no way an uncommon species in modern times, their innate nomadic and often times hermited tendancies make discovery of \
	all their evolutionary forks troubling.\
	<br>\
	Some have long since evolved to intergrate well within our definitions of society as a whole, while others, such as this one, have maintained a \
	far more \"traditonal\" way of life, in line with ancient history dictating them to be long lifed hermits with great hoardes of wealth. \
	This is not to say that all variants prefer this lifestyle, of course. \
	<br>\
	These dragons, unlike their cousins, have evolved to remain quadrupedal in likeness of their origins. Though some have evolved the necessary opposable grip \
	necessary for tool manipulation.\
	<br>\
	If uptaking a threatening, imposing stance, it is rumoured that these Dragons can be woo'd or otherwise distracted by offering them an item that could be added to their hoard.\
	The most common example of this being gold coins and ingots."
	value = CATALOGUER_REWARD_SUPERHARD //Scan range is the same as flame breath range. Good luck.

/mob/living/simple_mob/vore/bigdragon/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	add_verb(src, /mob/living/simple_mob/proc/animal_mount)
	add_verb(src, /mob/living/proc/toggle_rider_reins)
	add_verb(src, /mob/living/simple_mob/vore/bigdragon/proc/set_style)
	add_verb(src, /mob/living/simple_mob/vore/bigdragon/proc/toggle_glow)
	add_verb(src, /mob/living/simple_mob/vore/bigdragon/proc/sprite_toggle)
	add_verb(src, /mob/living/simple_mob/vore/bigdragon/proc/flame_toggle)
	add_verb(src, /mob/living/simple_mob/vore/bigdragon/proc/special_toggle)
	add_verb(src,/mob/living/simple_mob/vore/bigdragon/proc/export_style)
	add_verb(src,/mob/living/simple_mob/vore/bigdragon/proc/import_style)
	faction = FACTION_NEUTRAL

/mob/living/simple_mob/vore/bigdragon/Initialize(mapload)
	. = ..()
	src.adjust_nutrition(src.max_nutrition)
	build_icons(1)
	add_language(LANGUAGE_DRUDAKAR)
	add_language(LANGUAGE_UNATHI)
	mob_radio = new /obj/item/radio/headset/mob_headset(src)	//We always give radios to spawned mobs anyway
	icon_state = "dragon_maneNone"

/mob/living/simple_mob/vore/bigdragon/MouseDrop_T(mob/living/M, mob/living/user)
	return

/mob/living/simple_mob/vore/bigdragon/runechat_y_offset(width, height)
	return (..()*size_multiplier) + 40

/mob/living/simple_mob/vore/bigdragon/death()
	. = ..()
	canceltimers()

///
///		Verbs
///

/mob/living/simple_mob/vore/bigdragon/proc/toggle_glow()
	set name = "Toggle Glow"
	set desc = "Switch between glowing and not glowing."
	set category = "Abilities.Settings"

	glow_toggle = !glow_toggle

/mob/living/simple_mob/vore/bigdragon/proc/sprite_toggle()
	set name = "Toggle Small Sprite"
	set desc = "Switches your sprite to a smaller variant so you can see what you're doing. Others will always see your standard sprite instead. "
	set category = "Abilities.Settings"

	if(!small)
		var/image/I = image(icon = small_icon, icon_state = small_icon_state, loc = src)
		I.override = TRUE
		var/list/L = list(src)
		src.add_alt_appearance("smallsprite", I, displayTo = L)
		small = TRUE
	else
		src.remove_alt_appearance("smallsprite")
		small = FALSE

/mob/living/simple_mob/vore/bigdragon/proc/flame_toggle()
	set name = "Toggle breath attack"
	set desc = "Toggles whether you will breath attack on harm intent (If you have one)."
	set category = "Abilities.Settings"

	if(norange)
		to_chat(src, span_userdanger("You don't have a breath attack!"))
		return

	flametoggle = !flametoggle
	to_chat(src, span_notice("You will [flametoggle?"now breath":"no longer breath"] attack on harm intent."))

/mob/living/simple_mob/vore/bigdragon/proc/special_toggle()
	set name = "Toggle special attacks"
	set desc = "Toggles whether you will tail spin and charge (If you have them)."
	set category = "Abilities.Settings"

	if(nospecial)
		to_chat(src, span_userdanger("You don't have special attacks!"))
		return

	specialtoggle = !specialtoggle
	to_chat(src, span_notice("You will [specialtoggle?"now special":"no longer special"] attack on grab/disarm intent."))


///
///		Icon generation stuff
///

/mob/living/simple_mob/vore/bigdragon/update_icon()
	..()
	update_fullness()
	build_icons()

/mob/living/simple_mob/vore/bigdragon/proc/build_icons(random)
	cut_overlays()
	if(stat == DEAD)
		plane = MOB_LAYER
		return
	else
		plane = ABOVE_MOB_PLANE
	if(random)
		var/list/bodycolors = list("#1E1E1E","#3F3F3F","#545454","#969696","#DBDBDB","#ABBBD8","#3D0B00","#3A221D","#77554F","#281D1B","#631F00","#964421","#936B24","#381313","#380000","#682121","#700E00","#44525B","#283035","#29353D","#353E44","#281000","#38261A","#302F3D","#322E3A","#262738")
		under = pick(underbelly_styles)
		overlay_colors["Underbelly"] = pick(bodycolors)
		body = pick(body_styles)
		overlay_colors["Body"] = pick(bodycolors)
		ears = pick(ear_styles)
		overlay_colors["Ears"] = get_random_colour(0, 100, 150)
		mane = pick(mane_styles)
		overlay_colors["Mane"] = pick(bodycolors)
		horns = pick(horn_styles)
		var/list/horncolors = list("#000000","#151515","#303030","#606060","#808080","#AAAAAA","#CCCCCC","#EEEEEE","#FFFFFF")
		overlay_colors["Horns"] = pick(horncolors)
		eyes = pick(eye_styles)
		overlay_colors["Eyes"] = get_random_colour(1)

	var/image/I = image(icon, "dragon_under[under][resting? "-rest" : (vore_fullness? "-[vore_fullness]" : null)]")
	I.color = overlay_colors["Underbelly"]
	I.appearance_flags |= (RESET_COLOR|PIXEL_SCALE)
	I.plane = MOB_PLANE
	I.layer = MOB_LAYER
	add_overlay(I)

	I = image(icon, "dragon_body[body][resting? "-rest" : null]")
	I.color = overlay_colors["Body"]
	I.appearance_flags |= (RESET_COLOR|PIXEL_SCALE)
	I.plane = MOB_PLANE
	I.layer = MOB_LAYER
	add_overlay(I)

	I = image(icon, "dragon_ears[ears][resting? "-rest" : null]")
	I.color = overlay_colors["Ears"]
	I.appearance_flags |= (RESET_COLOR|PIXEL_SCALE)
	I.plane = MOB_PLANE
	I.layer = MOB_LAYER
	add_overlay(I)

	I = image(icon, "dragon_mane[mane][resting? "-rest" : null]")
	I.color = overlay_colors["Mane"]
	I.appearance_flags |= (RESET_COLOR|PIXEL_SCALE)
	I.plane = MOB_PLANE
	I.layer = MOB_LAYER
	add_overlay(I)

	I = image(icon, "dragon_horns[horns][resting? "-rest" : null]")
	I.color = overlay_colors["Horns"]
	I.appearance_flags |= (RESET_COLOR|PIXEL_SCALE)
	I.plane = MOB_PLANE
	I.layer = MOB_LAYER
	add_overlay(I)

	I = image(icon, "dragon_eyes[eyes][resting? "-rest" : null]")
	I.color = overlay_colors["Eyes"]
	I.appearance_flags |= (RESET_COLOR|PIXEL_SCALE)
	I.plane = PLANE_LIGHTING_ABOVE
	add_overlay(I)

	if(enraged)
		I = image(icon, "dragon_rage")
		I.appearance_flags |= PIXEL_SCALE
		I.plane = MOB_PLANE
		I.layer = MOB_LAYER
		add_overlay(I)
	if(flames)
		I = image(icon, "dragon_flame[resting? "-rest" : null]")
		I.appearance_flags |= PIXEL_SCALE
		I.plane = PLANE_LIGHTING_ABOVE
		add_overlay(I)

/mob/living/simple_mob/vore/bigdragon/proc/set_style()
	set name = "Set Dragon Style"
	set desc = "Customise your icons."
	set category = "Abilities.Settings"

	var/list/options = list("Underbelly","Body","Ears","Mane","Horns","Eyes")
	for(var/option in options)
		LAZYSET(options, option, image('icons/effects/bigdragon_labels.dmi', option))
	var/choice = show_radial_menu(src, src, options, radius = 60)
	if(!choice || QDELETED(src) || src.incapacitated())
		return FALSE
	. = TRUE
	switch(choice)
		if("Underbelly")
			options = underbelly_styles
			for(var/option in options)
				var/image/I = image(icon, "dragon_under[option]", dir = 4, pixel_x = -48)
				LAZYSET(options, option, I)
			choice = show_radial_menu(src, src, options, radius = 90)
			if(!choice || QDELETED(src) || src.incapacitated())
				return 0
			var/new_color = tgui_color_picker(src, "Pick underbelly color:","Underbelly Color", overlay_colors["Underbelly"])
			if(!new_color)
				return 0
			under = choice
			overlay_colors["Underbelly"] = new_color
		if("Body")
			options = body_styles
			for(var/option in options)
				var/image/I = image(icon, "dragon_body[option]", dir = 4, pixel_x = -48)
				LAZYSET(options, option, I)
			choice = show_radial_menu(src, src, options, radius = 90)
			if(!choice || QDELETED(src) || src.incapacitated())
				return 0
			var/new_color = tgui_color_picker(src, "Pick body color:","Body Color", overlay_colors["Body"])
			if(!new_color)
				return 0
			body = choice
			overlay_colors["Body"] = new_color
		if("Ears")
			options = ear_styles
			for(var/option in options)
				var/image/I = image(icon, "dragon_ears[option]", dir = 4, pixel_x = -76, pixel_y = -50)
				LAZYSET(options, option, I)
			choice = show_radial_menu(src, src, options, radius = 90)
			if(!choice || QDELETED(src) || src.incapacitated())
				return 0
			var/new_color = tgui_color_picker(src, "Pick ear color:","Ear Color", overlay_colors["Ears"])
			if(!new_color)
				return 0
			ears = choice
			overlay_colors["Ears"] = new_color
		if("Mane")
			options = mane_styles
			for(var/option in options)
				var/image/I = image(icon, "dragon_mane[option]", dir = 4, pixel_x = -76, pixel_y = -50)
				LAZYSET(options, option, I)
			choice = show_radial_menu(src, src, options, radius = 90)
			if(!choice || QDELETED(src) || src.incapacitated())
				return 0
			var/new_color = tgui_color_picker(src, "Pick mane color:","Mane Color", overlay_colors["Mane"])
			if(!new_color)
				return 0
			mane = choice
			overlay_colors["Mane"] = new_color
		if("Horns")
			options = horn_styles
			for(var/option in options)
				var/image/I = image(icon, "dragon_horns[option]", dir = 4, pixel_x = -86, pixel_y = -50)
				LAZYSET(options, option, I)
			choice = show_radial_menu(src, src, options, radius = 90)
			if(!choice || QDELETED(src) || src.incapacitated())
				return 0
			var/new_color = tgui_color_picker(src, "Pick horn color:","Horn Color", overlay_colors["Horns"])
			if(!new_color)
				return 0
			horns = choice
			overlay_colors["Horns"] = new_color
		if("Eyes")
			options = eye_styles
			for(var/option in options)
				var/image/I = image(icon, "dragon_eyes[option]", dir = 2, pixel_x = -48, pixel_y = -50)
				LAZYSET(options, option, I)
			choice = show_radial_menu(src, src, options, radius = 90)
			if(!choice || QDELETED(src) || src.incapacitated())
				return 0
			var/new_color = tgui_color_picker(src, "Pick eye color:","Eye Color", overlay_colors["Eyes"])
			if(!new_color)
				return 0
			eyes = choice
			overlay_colors["Eyes"] = new_color
	if(.)
		build_icons()

///
///		Vore stuff
///

/mob/living/simple_mob/vore/bigdragon/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/dragon/maw(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data)
	gut1 = default_belly

	custom_data = new /datum/belly_data/dragon/throat(src)
	new /obj/belly(src, custom_data)

	custom_data = new /datum/belly_data/dragon/stomach(src)
	new /obj/belly(src, custom_data)

	custom_data = new /datum/belly_data/dragon/maw/heal(src)
	gut2 = new /obj/belly(src, custom_data, null, 4 SECONDS)

	custom_data = new /datum/belly_data/dragon/throat/heal(src)
	new /obj/belly(src, custom_data)

	custom_data = new /datum/belly_data/dragon/stomach/heal(src)
	new /obj/belly(src, custom_data)

	return default_belly

///
///		AI handling stuff
///

/datum/ai_holder/simple_mob/intentional/dragon
	intelligence_level = 3
	mauling = 1
	var/yeet_range = 2
	var/yeet_threshold = 2
	var/charge_max = 5

/mob/living/simple_mob/vore/bigdragon/handle_special()
	if(!noenrage)
		if(!enraged)
			if(health <= (maxHealth * 0.5))
				enraged = 1
				say("No more games. COME HERE.")
		if(enraged)
			if(health >= (maxHealth * 0.5))
				enraged = 0
	if(resting)	//Give them a way to slowly heal over time while player controlled
		adjustBruteLoss(-2.5)
		adjustFireLoss(-2.5)
		adjustToxLoss(-5)
		adjustOxyLoss(-5)

/datum/ai_holder/simple_mob/intentional/dragon/pre_special_attack(atom/A)
	if(isliving(A))
		var/mob/living/target = A
		var/tally = 0
		var/list/potential_targets = list_targets()
		//Spin attack if surrounded
		for(var/atom/movable/AM in potential_targets)
			if(get_dist(holder, AM) > yeet_range)
				continue
			if(!can_attack(AM))
				continue
			tally++
		if(tally >= yeet_threshold)
			holder.a_intent = I_GRAB
			return

		//Charge attack if target is far away, but not if there's no line of sight
		if(get_dist(holder, target) > charge_max)
			if(target in check_trajectory(target, holder, pass_flags = PASSTABLE))
				holder.a_intent = I_DISARM
				return

	//Default to firebreath if we can't charge or yeet
	holder.a_intent = I_HURT

/mob/living/simple_mob/vore/bigdragon/do_special_attack(atom/A)
	. = TRUE
	switch(a_intent)
		if(I_DISARM)
			if(!nospecial)
				if(specialtoggle)
					chargestart(A)
		if(I_HURT)
			if(!norange)
				if(flametoggle)
					firebreathstart(A)
		if(I_GRAB)
			if(!nospecial)
				if(specialtoggle)
					repulse()

///
///		AI handling stuff
///
// It hurts me a little to make these mob specific procs instead of effects that can be invoked by any mob, but I'm too lazy to go fix mob attacks like that.
/mob/living/simple_mob/vore/bigdragon/proc/repulse(range = 2)
	var/list/thrownatoms = list()
	for(var/mob/living/victim in oview(range, src))
		thrownatoms += victim
	src.spin(12,1)
	for(var/am in thrownatoms)
		var/atom/movable/AM = am
		if(AM == src || AM.anchored)
			continue
		addtimer(CALLBACK(src, PROC_REF(yeet), am), 1)
	playsound(src, "sound/weapons/punchmiss.ogg", 50, 1)

//Split repulse into two parts so I can recycle this later
/mob/living/simple_mob/vore/bigdragon/proc/yeet(atom/movable/AM, gentle = 0)
	var/maxthrow = 7
	var/atom/throwtarget
	var/distfromcaster
	throwtarget = get_edge_target_turf(src, get_dir(src, get_step_away(AM, src)))
	distfromcaster = get_dist(src, AM)
	if(distfromcaster == 0)
		if(isliving(AM))
			var/mob/living/M = AM
			M.Weaken(5)
			if(!gentle)
				M.adjustBruteLoss(50)	//A dragon just slammed ontop of you
			to_chat(M, span_userdanger("You're slammed into the floor by [src]!"))
	else
		if(isliving(AM))
			var/mob/living/M = AM
			M.Weaken(1.5)
			if(!gentle)
				M.adjustBruteLoss(20)
			to_chat(M, span_userdanger("You're thrown back by [src]!"))
			playsound(src, get_sfx("punch"), 50, 1)
		AM.throw_at(throwtarget, maxthrow, 3, src)

/mob/living/simple_mob/vore/bigdragon/proc/chargestart(atom/A)
	if(!enraged)
		set_AI_busy(TRUE)

	do_windup_animation(A, charge_warmup)
	//callbacks are more reliable than byond's process scheduler
	chargetimer = addtimer(CALLBACK(src, PROC_REF(chargeend), A), charge_warmup, TIMER_STOPPABLE)


/mob/living/simple_mob/vore/bigdragon/proc/chargeend(atom/A, explicit = 0, gentle = 0)
	//make sure our target still exists and is on a turf
	if(QDELETED(A) || !isturf(get_turf(A)))
		set_AI_busy(FALSE)
		return
	status_flags |= LEAPING
	flying  = 1		//So we can thunk into things
	hovering = 1	// So we don't hurt ourselves running off cliffs
	visible_message(span_danger("\The [src] charges at \the [A]!"))
	throw_at(A, 7, 2)
	playsound(src, charge_sound, 75, 1)
	if(status_flags & LEAPING)
		status_flags &= ~LEAPING
	flying = 0
	hovering = 0

	var/mob/living/target = null
	if(explicit)	//Allows specific targetting
		if(Adjacent(A))
			target = A
	if(!target)
		for(var/mob/living/victim in orange(1, src))
			target = victim
			break	//take the first target in range
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		if(H.check_shields(0, src, src, null, "the charge"))
			return // We were blocked.
	if(target)
		yeet(target, gentle)
	set_AI_busy(FALSE)

/mob/living/simple_mob/vore/bigdragon/proc/firebreathstart(atom/A)
	glow_toggle = 1
	set_light(glow_range, glow_intensity, glow_color) //Setting it here so the light starts immediately
	if(!enraged)
		set_AI_busy(TRUE)
	flames = 1
	build_icons()
	firebreathtimer = addtimer(CALLBACK(src, PROC_REF(firebreathend), A), charge_warmup, TIMER_STOPPABLE)
	playsound(src, "sound/magic/Fireball.ogg", 50, 1)

/mob/living/simple_mob/vore/bigdragon/proc/firebreathend(atom/A)
	//make sure our target still exists and is on a turf
	if(QDELETED(A) || !isturf(get_turf(A)))
		set_AI_busy(FALSE)
		return
	var/obj/item/projectile/P = new /obj/item/projectile/bullet/dragon(get_turf(src))
	src.visible_message(span_danger("\The [src] spews fire at \the [A]!"))
	playsound(src, "sound/weapons/Flamer.ogg", 50, 1)
	P.launch_projectile(A, BP_TORSO, src)
	set_AI_busy(FALSE)
	glow_toggle = 0
	flames = 0
	build_icons()

/obj/item/projectile/bullet/dragon
	use_submunitions = 1
	only_submunitions = 1 	//lmao this var doesn't even do anything
	range = 0				//so instead we circumvent it with this :^)
	embed_chance = 0
	submunition_spread_max = 300
	submunition_spread_min = 150
	submunitions = list(/obj/item/projectile/bullet/incendiary/dragonflame = 5)

/obj/item/projectile/bullet/dragon/on_range()
	qdel(src)

/obj/item/projectile/bullet/incendiary/dragonflame
	name = "dragon flame"
	icon_state = null
	damage = 30
	embed_chance = 0
	accuracy = 100	//This is a bullet facading as a swathe of fire, how's a wall of fire gonna miss huh?
	speed = 2
	incendiary = 2
	flammability = 2
	range = 12
	penetrating = 5
	var/fire_stacks = 1

//Making it so fire passes through mobs but not walls
/obj/item/projectile/bullet/incendiary/dragonflame/check_penetrate(atom/A)
	if(!A || !A.density) return 1

	if(istype(A, /obj/mecha))
		return 1

	if(ismob(A))
		if(!mob_passthrough_check)
			return 0
		return 1

/obj/item/projectile/bullet/incendiary/dragonflame/on_range()
	qdel(src)

/obj/item/projectile/bullet/incendiary/dragonflame/Move()
	. = ..()
	var/turf/T = get_turf(src)
	if(T)
		new /obj/effect/decal/cleanable/liquid_fuel(T,0.2,1)
		T.hotspot_expose(500, 50, 1)
		T.create_fire(700)

//Snowflake on_hit so the bullet can set both mobs and carbons on fire, but still let carbons stop drop and roll out the fire stacks.
/obj/item/projectile/bullet/incendiary/dragonflame/on_hit(atom/target, blocked = 0, def_zone)
	if(iscarbon(target))
		var/mob/living/carbon/M = target
		M.adjust_fire_stacks(fire_stacks)
		M.ignite_mob()
	else
		. = ..()

/mob/living/simple_mob/vore/bigdragon/do_tame(obj/O, mob/user)
	if(!user)
		return
	if(faction == FACTION_NEUTRAL)
		return	//We're already friendly
	if(enraged || notame)
		say("NO FORGIVENESS")
		return //No talk me I angy

	handle_tame_item(O, user)

	qdel(ai_holder)	//Dragon goes to therapy
	faction = FACTION_NEUTRAL
	norange = 1		//Don't start fires while friendly
	vore_selected = gut2 //Just incase it eats someone right after being tamed
	ai_holder = new /datum/ai_holder/simple_mob/healbelly/retaliate/dragon(src)

	//Cancel any charges or firebreaths winding up
	canceltimers()

/datum/ai_holder/simple_mob/healbelly
	intelligence_level = 3
	can_breakthrough = 0
	var/vocal = 1
	var/last_speak

/datum/ai_holder/simple_mob/healbelly/retaliate
	retaliate = 1

//dragon variant that'll swap back to hostile if pissed off
/datum/ai_holder/simple_mob/healbelly/retaliate/dragon
	var/warnings = 0
	var/last_warning

/datum/ai_holder/simple_mob/healbelly/proc/confirmPatient(mob/living/P)
	if(isanimal(holder))
		var/mob/living/simple_mob/H = holder
		if(H.will_eat(P))
			if(issilicon(P))
				return
			if(!iscarbon(P))	//Makes healbelly mobs target synths now.
				if(!P.client)	//Don't target simple mobs that aren't player controlled
					return
			if(P.stat == DEAD)
				return
			if(P.suiciding)
				return
			if(P.health <= (P.getMaxHealth() * 0.95))	//Nom em'
				if(vocal)
					if(last_speak + 30 SECONDS < world.time)
						var/message_options = list(
							"Hey, [P.name]! You are injured, hold still.",
							"[P.name]! Come here, let me help.",
							"[P.name], you need help."
							)
						var/message = pick(message_options)
						H.say(message)
						last_speak = world.time
					return 1

//Attack overrides to let us """Attack""" allies and heal them
/datum/ai_holder/simple_mob/healbelly/can_attack(atom/movable/the_target, vision_required = 1)
	if(!can_see_target(the_target) && vision_required)
		return

	if(isliving(the_target))
		var/mob/living/L = the_target
		if(ishuman(L) || issilicon(L))
			if(!L.client)	// SSD players get a pass
				return
		if(L.stat)
			if(L.stat == DEAD && !handle_corpse) // Leave dead things alone
				return
		if(isanimal(L))	//Don't attack simplemobs unless they are hostile.
			var/mob/living/simple_mob/M = L
			if(M.client)	//Don't attack players for no reason even if they're a traditionally hostile mob
				return 0
			if(M.nom_mob)	//Don't attack mobs that are hostile for their vore functions to work
				return 0
			if(M.ai_holder)	//Don't attack non-hostile mobs
				if(M.ai_holder.hostile)
					return 1
				else return 0
			else return 0
		if(holder.IIsAlly(L))
			if(confirmPatient(L))
				holder.a_intent = I_HELP
				return 1
			else
				return 0
	holder.a_intent = I_HURT
	return 1

/datum/ai_holder/simple_mob/healbelly/retaliate/dragon/can_attack(atom/movable/the_target, vision_required = TRUE)
	if(istype(holder,/mob/living/simple_mob/vore/bigdragon))
		var/mob/living/simple_mob/vore/bigdragon/BG = holder
		if(holder.IIsAlly(the_target))
			BG.vore_selected = BG.gut2	//Nom them into the heal guts
		else
			BG.vore_selected = BG.gut1	//Gurgle them if not
	return .=..()

/datum/ai_holder/simple_mob/healbelly/melee_attack(atom/A)
	if(isliving(A))
		var/mob/living/L = A
		if(holder.a_intent == I_HELP)
			var/mob/living/simple_mob/H = holder
			if(H.will_eat(L))
				H.PounceTarget(L)
				//The following is some reagent injections to cover our bases, since being swallowed and dying from internal injuries sucks
				//If this ends up being op because medbay gets replaced by a voremob buckled to a chair, feel free to remove some.
				//Alternatively bully a coder (me) to make a unique digest_mode for mob healbellies that prevents death, or something.
				if(ishuman(A))
					var/mob/living/carbon/human/P = L
					var/list/to_inject = list(REAGENT_ID_MYELAMINE,REAGENT_ID_OSTEODAXON,REAGENT_ID_SPACEACILLIN,REAGENT_ID_PERIDAXON, REAGENT_ID_IRON, REAGENT_ID_HYRONALIN)
					//Lets not OD them...
					for(var/RG in to_inject)
						if(!P.reagents.has_reagent(RG))
							P.reagents.add_reagent(RG, 10)
				L.extinguish_mob()
			return //Don't attack people if we're on help intent
	return .=..()


/datum/ai_holder/simple_mob/healbelly/retaliate/dragon/handle_special_strategical()
	if(last_warning + 1 MINUTE < world.time)
		warnings = 0	//calm down

/datum/ai_holder/simple_mob/healbelly/retaliate/dragon/react_to_attack(atom/movable/attacker, ignore_timers = FALSE)
	if(holder.stat)
		return
	if(istype(holder,/mob/living/simple_mob/vore/bigdragon))
		var/mob/living/simple_mob/vore/bigdragon/H = holder
		if(!H.noenrage)
			if(H.IIsAlly(attacker))
				switch(warnings)
					if(0)
						H.say("Stop that.")
					if(1)
						H.say("I'm warning you here.")
					if(2)
						H.say("You do that again, and you'll regret it.")
					if(3)
						H.enrage(attacker)
						return
				last_warning = world.time
				warnings += 1
				dissuade(attacker)
				return
	return .=..()

/mob/living/simple_mob/vore/bigdragon/proc/enrage(atom/movable/attacker)
	enraged = 1
	norange = 0
	faction = FACTION_DRAGON
	say("HAVE IT YOUR WAY THEN")
	qdel(ai_holder)
	var/datum/ai_holder/simple_mob/intentional/dragon/D = new /datum/ai_holder/simple_mob/intentional/dragon(src)
	ai_holder = D
	vore_selected = gut1
	D.give_target(attacker)

/mob/living/simple_mob/vore/bigdragon/proc/canceltimers()
	//Cancel any charges or firebreaths winding up
	if(firebreathtimer)
		deltimer(firebreathtimer)
		firebreathtimer = null
	if(chargetimer)
		deltimer(chargetimer)
		chargetimer = null
	//re-enable the AI
	set_AI_busy(FALSE)

//Smack people it warns
/datum/ai_holder/simple_mob/healbelly/retaliate/dragon/proc/dissuade(chump)
	if(chump in check_trajectory(chump, holder, pass_flags = PASSTABLE))
		if(istype(holder,/mob/living/simple_mob/vore/bigdragon))
			var/mob/living/simple_mob/vore/bigdragon/H = holder
			H.chargeend(chump,1,1)

/mob/living/simple_mob/vore/bigdragon/proc/export_style()
	set name = "Export style string"
	set desc = "Export a string of text that can be used to instantly get the current style back using the import style verb"
	set category = "Abilities.Settings"
	var/output_style = jointext(list(
		overlay_colors["Underbelly"],
		under,
		overlay_colors["Body"],
		body,
		overlay_colors["Ears"],
		ears,
		overlay_colors["Mane"],
		mane,
		overlay_colors["Horns"],
		horns,
		overlay_colors["Eyes"],
		eyes), ";")
	to_chat(src, span_notice("Exported style string is \" [output_style] \". Use this to get the same style in the future with import style"))

/mob/living/simple_mob/vore/bigdragon/proc/import_style()
	set name = "Import style string"
	set desc = "Import a string of text that was made using the import style verb to get back that style"
	set category = "Abilities.Settings"
	var/input_style
	input_style = sanitizeSafe(tgui_input_text(src,"Paste the style string you exported with Export Style.", "Style loading"))
	if(input_style)
		var/list/input_style_list = splittext(input_style, ";")
		if((LAZYLEN(input_style_list) == 12) && (input_style_list[2] in underbelly_styles) && (input_style_list[4] in body_styles) && (input_style_list[6] in ear_styles) && (input_style_list[8] in mane_styles) && (input_style_list[10] in horn_styles) && (input_style_list[12] in ear_styles))
			try
				if(rgb2num(input_style_list[1]))
					overlay_colors["Underbelly"] = input_style_list[1]
			catch
			under = input_style_list[2]
			try
				if(rgb2num(input_style_list[3]))
					overlay_colors["Body"] = input_style_list[3]
			catch
			body = input_style_list[4]
			try
				if(rgb2num(input_style_list[5]))
					overlay_colors["Ears"] = input_style_list[5]
			catch
			ears = input_style_list[6]
			try
				if(rgb2num(input_style_list[7]))
					overlay_colors["Mane"] = input_style_list[7]
			catch
			mane = input_style_list[8]
			try
				if(rgb2num(input_style_list[9]))
					overlay_colors["Horns"] = input_style_list[9]
			catch
			horns = input_style_list[10]
			try
				if(rgb2num(input_style_list[11]))
					overlay_colors["Eyes"] = input_style_list[11]
			catch
			eyes = input_style_list[12]
			build_icons()
