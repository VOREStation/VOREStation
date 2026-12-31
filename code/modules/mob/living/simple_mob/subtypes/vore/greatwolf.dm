/mob/living/simple_mob/vore/greatwolf
	name = "great white wolf"
	desc = "A massive white wolf, with piercing green eyes. Much like a dire wolf, but bigger. Passive, until you give it a reason to not be."
	catalogue_data = list(/datum/category_item/catalogue/fauna/greatwolf)
	tt_desc = "Canis lupus greatus"
	icon = 'icons/mob/vore128x64.dmi'
	icon_dead = "whitewolf-dead"
	icon_living = "whitewolf"
	icon_state = "whitewolf"
	icon_rest = "whitewolf-rest"
	faction = FACTION_SIF
	has_eye_glow = TRUE
	meat_amount = 40 //Big dog, lots of meat
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	old_x = -48
	old_y = 0
	vis_height = 92
	melee_damage_lower = 20
	melee_damage_upper = 15
	friendly = list("nudges", "sniffs on", "rumbles softly at", "slobberlicks")
	default_pixel_x = -48
	pixel_x = -48
	pixel_y = 0
	response_help = "pets"
	response_disarm = "shoves"
	response_harm = "smacks"
	movement_cooldown = -1 // 2 Downstream
	harm_intent_damage = 10
	melee_damage_lower = 10
	melee_damage_upper = 20
	maxHealth = 500
	attacktext = list("chomped")
	see_in_dark = 8
	minbodytemp = 0
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate
	max_buckled_mobs = 1
	mount_offset_y = 32
	mount_offset_x = -16
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE
	max_tox = 0 // for virgo3b survivability
	vore_bump_chance = 25
	vore_pounce_chance = 25
	vore_active = TRUE
	vore_icons = 2
	vore_icons = SA_ICON_LIVING | SA_ICON_REST
	vore_capacity = 2
	vore_ignores_undigestable = TRUE
	vore_pounce_maxhealth = 125
	vore_bump_emote = "tries to snap up"
	can_be_drop_prey = FALSE
	species_sounds = "Canine"
	pain_emote_1p = list("yelp", "whine", "bark", "growl")
	pain_emote_3p = list("yelps", "whines", "barks", "growls")

	export_research_value = TECHWEB_TIER_2_POINTS
	export_research_diminished_max = 3

/mob/living/simple_mob/vore/greatwolf/black
	name = "great black wolf"
	desc = "A massive black wolf with a sandy colored underside, and intimidating amber eyes. Much like a dire wolf, but bigger. Passive, until you give it a reason to not be."
	icon_dead = "blackwolf-dead"
	icon_living = "blackwolf"
	icon_state = "blackwolf"
	icon_rest = "blackwolf-rest"

/mob/living/simple_mob/vore/greatwolf/grey
	name = "great grey wolf"
	desc = "Shouldn't he have a sword or something?"
	icon_dead = "sifwolf-dead"
	icon_living = "sifwolf"
	icon_state = "sifwolf"
	icon_rest = "blackwolf-rest"
	maxHealth = 900 //boss, with air quotes
	harm_intent_damage = 10
	melee_damage_lower = 15
	melee_damage_upper = 25

/datum/category_item/catalogue/fauna/greatwolf
	name = "Sivian Fauna - Great Wolf"
	desc = "Classification: Canis lupus greatus\
	<br><br>\
	Canis Lupus Greatus, or Great Wolf, is a very large predator not beleived to be native to Sif (because it's a wolf, duh), but it has been never been found anywhere else. Despite their size, they are gentle, unless disturbed.\
	The majority of a great white wolf's long life is spent much the same as ordinary wolves. However, great wolves usually do not trouble themselves with small prey like humans, \
	usually preferring instead to hunt Saviks and Kururaks, and sometimes, leopardmanders or invasive red dragons. \
	Though usually docile towards humans and other large sapients, neesless to say, these wolves posesses great strength and a lethal bite. \
	a provoked great wolf can be a danger to even the most hardy of explorers due to its speed, crushing bite, and sometimes, it's appetite. \
	The great wolves have been hunted to near extinction by poachers due to its extremely valuable hide. They are very rare, as one would expect, and generally cautious around people."
	value = CATALOGUER_REWARD_HARD

/mob/living/simple_mob/vore/greatwolf/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	add_verb(src,/mob/living/simple_mob/proc/animal_mount)
	add_verb(src,/mob/living/proc/toggle_rider_reins)
	add_verb(src,/mob/living/simple_mob/proc/pick_color)
	movement_cooldown = -1.5 // 1.5 Downstream

/mob/living/simple_mob/vore/greatwolf/MouseDrop_T(mob/living/M, mob/living/user)
	return

/mob/living/simple_mob/vore/greatwolf/attackby(obj/item/O, mob/user) // Trade food for people!
	if(istype(O, /obj/item/reagent_containers/food))
		qdel(O)
		playsound(src,'sound/vore/gulp.ogg', rand(10,50), 1)
		if(!has_AI())//No autobarf on player control.
			return
		if(istype(O, /obj/item/reagent_containers/food/snacks/donut) && istype(src, /mob/living/simple_mob/vore/greatwolf/black))
			to_chat(user,span_notice("The huge wolf begrudgingly accepts your offer in exchange for it's catch."))
			release_vore_contents()
		else if(prob(2)) //Small chance to get prey out from white doggos
			to_chat(user,span_notice("The huge wolf accepts your offer for their catch."))
			release_vore_contents()
		return
	. = ..()

/mob/living/simple_mob/vore/greatwolf/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/greatwolf(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, 5 SECONDS, 5 SECONDS)
	return default_belly
