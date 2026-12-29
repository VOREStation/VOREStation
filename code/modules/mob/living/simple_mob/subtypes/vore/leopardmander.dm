/mob/living/simple_mob/vore/leopardmander
	name = "leopardmander"
	desc = "A huge salamander-like drake. They are best known for their rarity, their voracity, their very potent paralyzing venom, and their healing stomach. This one is white."
	catalogue_data = list(/datum/category_item/catalogue/fauna/leopardmander)
	tt_desc = "S Draconis uncia"
	icon = 'icons/mob/vore128x64.dmi'
	icon_dead = "leopardmander-dead"
	icon_living = "leopardmander"
	icon_state = "leopardmander"
	icon_rest = "leopardmander-rest"
	faction = FACTION_NEUTRAL
	meat_amount = 40 //I mean...
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	old_x = -48
	old_y = 0
	vis_height = 92
	melee_damage_lower = 10
	melee_damage_upper = 25
	friendly = list("nudges", "sniffs on", "rumbles softly at", "slobberlicks")
	default_pixel_x = -48
	pixel_x = -48
	pixel_y = 0
	response_help = "pats"
	response_disarm = "shoves"
	response_harm = "bops"
	movement_cooldown = -1 // 2 on Downstream
	maxHealth = 1500
	attacktext = list("chomped")
	see_in_dark = 8
	minbodytemp = 0
	ai_holder_type = /datum/ai_holder/simple_mob/healbelly
	max_buckled_mobs = 1
	mount_offset_y = 32
	mount_offset_x = -16
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE
	vore_bump_chance = 50
	vore_pounce_chance = 100
	vore_active = TRUE
	vore_icons = SA_ICON_LIVING|SA_ICON_REST
	vore_capacity = 4
	vore_pounce_maxhealth = 125
	vore_bump_emote = "tries to snap up"
	max_tox = 0 // for virgo3b survivability

	nom_mob = TRUE

	can_be_drop_prey = FALSE
	species_sounds = "Canine" // Argue about whether it should have canine or feline later
	pain_emote_1p = list("yelp", "whine", "bark", "growl")
	pain_emote_3p = list("yelps", "whines", "barks", "growls")

	export_research_value = TECHWEB_TIER_2_POINTS
	export_research_diminished_max = 2

/datum/category_item/catalogue/fauna/leopardmander
	name = "Sivian Fauna - Va'aen Drake"
	desc = "Classification: S Draconis uncia\
	<br><br>\
	The Va'aen drake, or Sivian leopardmander, is a very large predator known for its unusual ability to heal people's wounds via saliva, or storing them in one of its multiple stomachs for extended periods of time. \
	The majority of the Va'aen drake's long life is spent in isolation, hunting saviks and shantaks in Sif's mountainous regions or roaming the vast tundras of Sif, \
	only seeking out other individuals during the summer mating season where they spend several months in courtship, usually only producing a single egg. \
	Though completely docile towards humans and other large sapients, the Va'aen drake posesses great strength and a very potent paralyzing venom; \
	a provoked Va'aen can be a danger to even the most hardy of explorers due to its surprising speed, crushing bite, and long lasting venom. \
	The Va'aen has been hunted to near extinction by poachers due to its secretions' unusual healing properties, and its beautiful hide; encountering one has become very rare."
	value = CATALOGUER_REWARD_HARD

/mob/living/simple_mob/vore/leopardmander/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	add_verb(src,/mob/living/simple_mob/proc/animal_mount)
	add_verb(src,/mob/living/proc/toggle_rider_reins)
	movement_cooldown = -1 // 2 on Downstream
	plane_holder.set_vis(VIS_CH_HEALTH_VR, 1)
	plane_holder.set_vis(VIS_CH_ID, 1)
	plane_holder.set_vis(VIS_CH_STATUS_R, 1)
	plane_holder.set_vis(VIS_CH_BACKUP, 1)

/mob/living/simple_mob/vore/leopardmander/Initialize(mapload)
	. = ..()
	src.adjust_nutrition(src.max_nutrition)

/mob/living/simple_mob/vore/leopardmander/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/leopardmander_maw(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 10 SECONDS, 10 SECONDS)

	custom_data = new /datum/belly_data/leopardmander_stomach(src)
	new /obj/belly(src, custom_data)
	return default_belly

/datum/say_list/leopardmander
	speak = list("Prurr.", "Rrrhf.", "Rrrrrll.", "Mrrrrph.")
	emote_hear = list("chuffs", "murrs", "churls", "hisses", "rrrrrls", "yawns that big ol' maw open.")
	emote_see = list("licks their chops", "stretches", "yawns", "whisker-twitches")
	say_maybe_target = list("Rrrrh?")
	say_got_target = list("Rurrr!", "ROAR!", "RAH!")

/mob/living/simple_mob/vore/leopardmander/blue
	name = "blue leopardmander"
	desc = "A huge, pale blue, salamander-like drake. They are best known for their rarity, their voracity, their very potent paralyzing, yet somehow very beneficial venom, and their healing stomach. This one seems to have had a rare genetic mutation, making its skin appear blue."
	tt_desc = "Draconis Va'aen"
	icon_dead = "leopardmander_blue-dead"
	icon_living = "leopardmander_blue"
	icon_state = "leopardmander_blue"
	icon_rest = "leopardmander_blue-rest"

/mob/living/simple_mob/vore/leopardmander/exotic
	name = "glass-belly leopardmander"
	desc = "A huge salamander-like drake. They are best known for their rarity, their voracity, their very potent paralyzing venom, and their healing stomach. This one seems to have had a rare genetic mutation, making its entire underside somewhat translucent! A dazzling pink glow comes from within its soft, squishy underside."
	tt_desc = "Draconis Va'essa Lucent"
	icon_dead = "leopardmander_exotic-dead"
	icon_living = "leopardmander_exotic"
	icon_state = "leopardmander_exotic"
	icon_rest = "leopardmander_exotic-rest"

	glow_toggle = TRUE //Glow!
	glow_range = 2
	glow_color = "#FF006E"
	glow_intensity = 1.5

/mob/living/simple_mob/vore/leopardmander/exotic/proc/toggle_glow()
	set name = "Toggle Glow"
	set desc = "Switch between glowing and not glowing."
	set category = "Abilities.Leopardmander"

	glow_toggle = !glow_toggle

/mob/living/simple_mob/vore/leopardmander/exotic/Initialize(mapload)
	. = ..()
	add_verb(src,/mob/living/simple_mob/vore/leopardmander/exotic/proc/toggle_glow)

/mob/living/simple_mob/vore/leopardmander/exotic/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/leopardmander_maw/ex(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 10 SECONDS, 10 SECONDS)

	custom_data = new /datum/belly_data/leopardmander_stomach/ex(src)
	new /obj/belly(src, custom_data)
	return default_belly

/obj/random/mob/leopardmander/item_to_spawn() //Random map spawner
	return pick(prob(89);/mob/living/simple_mob/vore/leopardmander,
		prob(10);/mob/living/simple_mob/vore/leopardmander/blue,
		prob(1);/mob/living/simple_mob/vore/leopardmander/exotic)
