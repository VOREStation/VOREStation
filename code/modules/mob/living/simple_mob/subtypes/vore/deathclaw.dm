/datum/category_item/catalogue/fauna/deathclaw
	name = "Creature - Deathclaw"
	desc = "Classification: Trioceros dominus\
	<br><br>\
	Originally the deathclaw was a top secret genetics project that was run by ancestral zorren. \
	While it is not immediately evident in their body structure, these creatures bare a \
	subtle genetic connection to Zorren, however, this connection is marred by the other genes that \
	have been grafted onto the DNA structure of the Deathclaw. The creatures are known to attack humans \
	and other animals regularly to protect their territory or to hunt for food. It is speculated that \
	they escaped roughly around the time as whatever calamity befell the zorren many centuries ago \
	as sighting of these beasts in the wild began around that time according to recovered zorren texts. \
	<br>\
	Deathclaws are a large, carnivorous, bipedal reptile species, designed for maximum lethality. \
	Deathclaws are made even more dangerous by their reproductive instincts. deathclaws are an oviparous species, \
	female deathclaws will lay eggs in clusters, sired by the strongest male deathclaws in the pack, typically the alpha male.\
	<br>\
	These creatures are considered an invasive species, and thus hunters are encouraged to hunt them \
	although they are cautioned when doing so due to the danger that the creature poses."
	value = CATALOGUER_REWARD_HARD

/mob/living/simple_mob/vore/aggressive/deathclaw
	name = "deathclaw"
	desc = "Big! Big! The size of three men! Claws as long as my forearm! Ripped apart! Ripped apart!"
	tt_desc = "Trioceros dominus"
	catalogue_data = list(/datum/category_item/catalogue/fauna/deathclaw)

	icon_dead = "deathclaw_new-dead"
	icon_living = "deathclaw_new"
	icon_state = "deathclaw_new"
	icon = 'icons/mob/vore64x64.dmi'
	vis_height = 64

	attacktext = list("mauled")

	faction = FACTION_DEATHCLAW

	maxHealth = 200
	health = 200
	see_in_dark = 8

	melee_damage_lower = 5
	melee_damage_upper = 30

	meat_amount = 8
	meat_type = /obj/item/reagent_containers/food/snacks/meat

	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0

	max_buckled_mobs = 1 //Yeehaw
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE
	mount_offset_x = 5
	mount_offset_y = 30

	ai_holder_type = /datum/ai_holder/simple_mob/melee/deathclaw

	allow_mind_transfer = TRUE

// Activate Noms!
/mob/living/simple_mob/vore/aggressive/deathclaw
	vore_active = TRUE
	vore_capacity = 2
	vore_max_size = RESIZE_HUGE
	vore_min_size = RESIZE_SMALL
	vore_pounce_chance = 0 // Beat them into crit before eating.
	vore_icons = SA_ICON_LIVING

	can_be_drop_prey = FALSE

	export_research_value = TECHWEB_TIER_2_POINTS
	export_research_diminished_max = 3

/mob/living/simple_mob/vore/aggressive/deathclaw/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	add_verb(src, /mob/living/simple_mob/proc/animal_mount)
	add_verb(src, /mob/living/proc/toggle_rider_reins)
	movement_cooldown = 0

/mob/living/simple_mob/vore/aggressive/deathclaw/MouseDrop_T(mob/living/M, mob/living/user)
	return

/mob/living/simple_mob/vore/aggressive/deathclaw/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/deathclaw(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/datum/ai_holder/simple_mob/melee/deathclaw
	can_breakthrough = TRUE
	violent_breakthrough = TRUE

/mob/living/simple_mob/vore/aggressive/deathclaw/den

	maxHealth = 400
	health = 400
	see_in_dark = 8
	desc = "Big! Big! The size of three men! Claws as long as my forearm! Ripped apart! Ripped apart! This one seems angrier than most."
	melee_damage_lower = 10
	melee_damage_upper = 40
