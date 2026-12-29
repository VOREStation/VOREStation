/datum/category_item/catalogue/fauna/squirrel
	name = "Alien Wildlife - Squirrel"
	desc = "Squirrels are said to have originated from Sol III, they typically have thick fur covering most of their bodies and are well known\
	to have long, extremely bushy tails. Squirrels have been spread through space primarily by accident when they sneak aboard landed vessels. \
	While squirrels can live in many places, they thrive in temperate environments with a seasonal cycle. They seem to be almost hard wired to follow \
	the seasons, shedding fur in the spring, gathering food and packing on weight in autumn, and hybernating in winter. They may still attempt to follow \
	these cycles even in places without seasons, which can be stressful to them. Life in space and on the various worlds they now inhabit has over time \
	changed the humble squirrel, as with a more extreme lifestyle, they have adapted to endure much harsher climates and threats in the autumn and winter months."
	value = CATALOGUER_REWARD_TRIVIAL

/mob/living/simple_mob/vore/squirrel
	name = "squirrel"
	desc = "A furry creature with a long fluffy tail, dark eyes, and a cute pink nose."
	tt_desc = "Sciuridae"
	icon_state = "squirrel"
	icon_living = "squirrel"
	icon_dead = "squirrel_dead"
	icon_rest = "squirrel_rest"
	icon = 'icons/mob/alienanimals_x32.dmi'
	color = "#76462c"

	faction = FACTION_ANIMAL
	maxHealth = 40
	health = 40
	movement_cooldown = -1
	meat_amount = 1
	meat_type = /obj/item/reagent_containers/food/snacks/meat

	response_help = "pets"
	response_disarm = "slaps"
	response_harm = "punches"

	harm_intent_damage = 2
	melee_damage_lower = 1
	melee_damage_upper = 5

	catalogue_data = list(/datum/category_item/catalogue/fauna/squirrel)
	vis_height = 32

	attacktext = list("nipped", "squeaked at")
	friendly = list("nuzzles", "nibbles", "leans on")

	ai_holder_type = /datum/ai_holder/simple_mob/retaliate/edible

	has_langs = list(LANGUAGE_ANIMAL)
	say_list_type = /datum/say_list/squirrel

	mob_size = MOB_SMALL
	softfall = TRUE

	var/static/list/overlays_cache = list()
	var/do_seasons = TRUE
	picked_color = FALSE

	allow_mind_transfer = TRUE

/////////////////////////////////////// Vore stuff///////////////////////////////////////////

	vore_active = TRUE
	vore_capacity = 1
	vore_bump_chance = 1
	vore_bump_emote	= "pounces on"
	vore_ignores_undigestable = 0
	vore_icons = SA_ICON_LIVING

/mob/living/simple_mob/vore/squirrel/load_default_bellies()
	var/datum/belly_data/custom_data
	var/obj/belly/default_belly

	if(icon == 'icons/mob/alienanimals_x32.dmi')
		custom_data = new /datum/belly_data/basic/squirrel/small(src)
		default_belly = new /obj/belly(src, custom_data, 4 SECONDS, 4 SECONDS)
	else
		custom_data = new /datum/belly_data/basic/squirrel/big(src)
		default_belly = new /obj/belly(src, custom_data, 1 SECOND, 1 SECOND)

	return default_belly

/datum/say_list/squirrel
	speak = list("Chitter","Squeak","Squee?","Chrrr...","Sqk!")
	emote_hear = list("sniffs", "scratches at something", "chitters")
	emote_see = list("sways its tail", "stretches", "yawns", "nibbles at something","scratches at something")
	say_maybe_target = list("Sqk?")
	say_got_target = list("SQUEAK!!!")

/mob/living/simple_mob/vore/squirrel/Initialize(mapload)
	. = ..()
	if(do_seasons)
		switch(GLOB.world_time_season)
			if("spring")
				if(prob(1))
					winterize()
			if("summer")
				pass()
			if("autumn")
				vore_bump_chance = 20
				if(prob(50))
					winterize()
					vore_bump_chance = 20
					return
			if("winter")
				winterize()
				return
	update_icon()

/mob/living/simple_mob/vore/squirrel/update_icon()
	. = ..()
	var/combine_key
	if(icon == 'icons/mob/alienanimals_x32.dmi')
		combine_key = "small"
	else
		combine_key = "big"

	combine_key = combine_key+icon_state
	var/image/extra_image = overlays_cache[combine_key]
	if(!extra_image)
		extra_image = image(icon,null,"[icon_state]_eye")
		extra_image.appearance_flags = RESET_COLOR|KEEP_APART|PIXEL_SCALE
		overlays_cache[combine_key] = extra_image
	add_overlay(extra_image)

/mob/living/simple_mob/vore/squirrel/proc/winterize()
	desc = desc + " It looks all plumped up for winter! Adorable!"

	icon = 'icons/mob/alienanimals_96x64.dmi'

	maxHealth = 200
	health = 200
	movement_cooldown = 1
	meat_amount = 6
	harm_intent_damage = 1

	pixel_x = -32
	default_pixel_x = -32
	vis_height = 64

	vore_capacity = 3
	vore_bump_chance = 5
	mob_size = MOB_LARGE
	update_icon()

/mob/living/simple_mob/vore/squirrel/verb/squirrel_color()
	set name = "Pick Color"
	set category = "Abilities.Settings"
	set desc = "You can set your color!"
	if(picked_color)
		to_chat(src, span_notice("You have already picked a color! If you picked the wrong color, ask an admin to change your picked_color variable to 0."))
		return
	var/newcolor = tgui_color_picker(src, "Choose a color.", "", color)
	if(newcolor)
		color = newcolor
	picked_color = TRUE
	update_icon()

/mob/living/simple_mob/vore/squirrel/small
	do_seasons = FALSE

/mob/living/simple_mob/vore/squirrel/big
	do_seasons = FALSE

/mob/living/simple_mob/vore/squirrel/big/Initialize(mapload)
	. = ..()
	winterize()
