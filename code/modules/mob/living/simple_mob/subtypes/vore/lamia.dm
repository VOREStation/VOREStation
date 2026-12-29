#define BELLY_PRESET_DEFAULT 0
#define BELLY_PRESET_CAVE_ALBINO 1
#define BELLY_PRESET_CAVE 2

/mob/living/simple_mob/vore/lamia
	name = "purple lamia"
	desc = "Combination snake-human. This one is purple."

	icon = 'icons/mob/vore_lamia.dmi'
	icon_state = "ffta"
	icon_living = "ffta"
	icon_rest = "ffta_rest"
	icon_dead = "ffta_dead"

	harm_intent_damage = 5
	melee_damage_lower = 0
	melee_damage_upper = 0

	response_help = "pets"
	response_disarm = "gently baps"
	response_harm = "hits"

	health = 60
	maxHealth = 60

	old_x = -16
	old_y = 0
	default_pixel_x = -16
	pixel_x = -16
	pixel_y = 0
	faction = FACTION_LAMIA

	// Vore tags
	vore_active = 1
	vore_capacity = 1
	vore_capacity_ex = list("stomach" = 1, "tail" = 1)
	vore_fullness_ex = list("stomach" = 0, "tail" = 0)
	vore_bump_emote = "coils their tail around"
	vore_icons = 0
	vore_icon_bellies = list("stomach", "tail")
	// Default stomach
	vore_stomach_name = "upper stomach"
	vore_stomach_flavor = "You've ended up inside of the lamia's human stomach. It's pretty much identical to any human stomach, but the valve leading deeper is much bigger."

	// Meaningful stats
	vore_pounce_chance = 65
	vore_bump_chance = 50
	vore_standing_too = TRUE
	var/preset_type = BELLY_PRESET_DEFAULT

	say_list_type = /datum/say_list/lamia
	ai_holder_type = /datum/ai_holder/simple_mob/passive

	can_be_drop_prey = FALSE

/mob/living/simple_mob/vore/lamia/update_icon()
	. = ..()

	if(vore_active)
		// Icon_state for fullness is as such if they are CONSCIOUS:
		// [icon_living]_vore_[upper_shows]_[tail_shows]
		// So copper_vore_1_1 is a full upper stomach *and* tail stomach
		// And copper_vore_1_0 is full upper stomach, but empty tail stomach
		// For unconscious: [icon_rest]_vore_[upper]_[tail]
		// For dead, it doesn't show.
		var/upper_shows = vore_fullness_ex["stomach"]
		var/tail_shows = vore_fullness_ex["tail"]

		if(upper_shows || tail_shows)
			if((stat == CONSCIOUS) && (!icon_rest || !resting || !incapacitated(INCAPACITATION_DISABLED)))
				icon_state = "[icon_living]_vore_[upper_shows]_[tail_shows]"
			else if(stat >= DEAD)
				icon_state = icon_dead
			else if(((stat == UNCONSCIOUS) || resting || incapacitated(INCAPACITATION_DISABLED) ) && icon_rest)
				icon_state = "[icon_rest]_vore_[upper_shows]_[tail_shows]"

/mob/living/simple_mob/vore/lamia/load_default_bellies()
	switch(preset_type)
		if(BELLY_PRESET_CAVE_ALBINO)
			var/datum/belly_data/custom_data = new /datum/belly_data/basic/lamia/cave(src)
			var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)

			custom_data = new /datum/belly_data/basic/lamia_tail/albino_cave(src)
			var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
			return default_belly
		if(BELLY_PRESET_CAVE)
			var/datum/belly_data/custom_data = new /datum/belly_data/basic/lamia/cave(src)
			var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)

			custom_data = new /datum/belly_data/basic/lamia_tail(src)
			var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
			return default_belly

	var/datum/belly_data/custom_data = new /datum/belly_data/basic/lamia(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)

	custom_data = new /datum/belly_data/basic/lamia_tail(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

// FFTA Bra
/mob/living/simple_mob/vore/lamia/bra
	desc = "Combination snake-human. This one is purple. They're wearing a bra."
	icon_state = "ffta_bra"
	icon_living = "ffta_bra"
	icon_rest = "ffta_bra_rest"
	icon_dead = "ffta_bra_dead"

// Albino
/mob/living/simple_mob/vore/lamia/albino
	name = "albino lamia"
	desc = "Combination snake-human. This one is albino."
	icon_state = "albino"
	icon_living = "albino"
	icon_rest = "albino_rest"
	icon_dead = "albino_dead"

/mob/living/simple_mob/vore/lamia/albino/bra
	desc = "Combination snake-human. This one is albino. They're wearing a bra."
	icon_state = "albino_bra"
	icon_living = "albino_bra"
	icon_rest = "albino_bra_rest"
	icon_dead = "albino_bra_dead"

/mob/living/simple_mob/vore/lamia/albino/shirt
	desc = "Combination snake-human. This one is albino. They're wearing a shirt."
	icon_state = "albino_shirt"
	icon_living = "albino_shirt"
	icon_rest = "albino_shirt_rest"
	icon_dead = "albino_shirt_dead"

// Cobra
/mob/living/simple_mob/vore/lamia/cobra
	name = "cobra lamia"
	desc = "Combination snake-human. This one looks like a cobra."
	icon_state = "cobra"
	icon_living = "cobra"
	icon_rest = "cobra_rest"
	icon_dead = "cobra_dead"

/mob/living/simple_mob/vore/lamia/cobra/bra
	desc = "Combination snake-human. This one looks like a cobra. They're wearing a bra."
	icon_state = "cobra_bra"
	icon_living = "cobra_bra"
	icon_rest = "cobra_bra_rest"
	icon_dead = "cobra_bra_dead"

/mob/living/simple_mob/vore/lamia/cobra/shirt
	desc = "Combination snake-human. This one looks like a cobra. They're wearing a shirt."
	icon_state = "cobra_shirt"
	icon_living = "cobra_shirt"
	icon_rest = "cobra_shirt_rest"
	icon_dead = "cobra_shirt_dead"

// Copper
/mob/living/simple_mob/vore/lamia/copper
	name = "copper lamia"
	desc = "Combination snake-human. This one is copper."
	icon_state = "copper"
	icon_living = "copper"
	icon_rest = "copper_rest"
	icon_dead = "copper_dead"

/mob/living/simple_mob/vore/lamia/copper/bra
	desc = "Combination snake-human. This one is copper. They're wearing a bra."
	icon_state = "copper_bra"
	icon_living = "copper_bra"
	icon_rest = "copper_bra_rest"
	icon_dead = "copper_bra_dead"

/mob/living/simple_mob/vore/lamia/copper/shirt
	desc = "Combination snake-human. This one is copper. They're wearing a shirt."
	icon_state = "copper_shirt"
	icon_living = "copper_shirt"
	icon_rest = "copper_shirt_rest"
	icon_dead = "copper_shirt_dead"

// Green
/mob/living/simple_mob/vore/lamia/green
	name = "green lamia"
	desc = "Combination snake-human. This one is green."
	icon_state = "green"
	icon_living = "green"
	icon_rest = "green_rest"
	icon_dead = "green_dead"

/mob/living/simple_mob/vore/lamia/green/bra
	desc = "Combination snake-human. This one is green. They're wearing a bra."
	icon_state = "green_bra"
	icon_living = "green_bra"
	icon_rest = "green_bra_rest"
	icon_dead = "green_bra_dead"

/mob/living/simple_mob/vore/lamia/green/shirt
	desc = "Combination snake-human. This one is green. They're wearing a shirt."
	icon_state = "green_shirt"
	icon_living = "green_shirt"
	icon_rest = "green_shirt_rest"
	icon_dead = "green_shirt_dead"

// Zebra
/mob/living/simple_mob/vore/lamia/zebra
	name = "zebra lamia"
	desc = "Combination snake-human. This one has a zebra pattern."
	icon_state = "zebra"
	icon_living = "zebra"
	icon_rest = "zebra_rest"
	icon_dead = "zebra_dead"

/mob/living/simple_mob/vore/lamia/zebra/bra
	desc = "Combination snake-human. This one has a zebra pattern. They're wearing a bra."
	icon_state = "zebra_bra"
	icon_living = "zebra_bra"
	icon_rest = "zebra_bra_rest"
	icon_dead = "zebra_bra_dead"

/mob/living/simple_mob/vore/lamia/zebra/shirt
	desc = "Combination snake-human. This one has a zebra pattern. They're wearing a shirt."
	icon_state = "zebra_shirt"
	icon_living = "zebra_shirt"
	icon_rest = "zebra_shirt_rest"
	icon_dead = "zebra_shirt_dead"

GLOBAL_LIST_INIT(valid_random_lamias, list(
	/mob/living/simple_mob/vore/lamia,
	/mob/living/simple_mob/vore/lamia/bra,
	/mob/living/simple_mob/vore/lamia/albino,
	/mob/living/simple_mob/vore/lamia/albino/bra,
	/mob/living/simple_mob/vore/lamia/albino/shirt,
	/mob/living/simple_mob/vore/lamia/cobra,
	/mob/living/simple_mob/vore/lamia/cobra/bra,
	/mob/living/simple_mob/vore/lamia/cobra/shirt,
	/mob/living/simple_mob/vore/lamia/copper,
	/mob/living/simple_mob/vore/lamia/copper/bra,
	/mob/living/simple_mob/vore/lamia/copper/shirt,
	/mob/living/simple_mob/vore/lamia/green,
	/mob/living/simple_mob/vore/lamia/green/bra,
	/mob/living/simple_mob/vore/lamia/green/shirt,
	/mob/living/simple_mob/vore/lamia/zebra,
	/mob/living/simple_mob/vore/lamia/zebra/bra,
	/mob/living/simple_mob/vore/lamia/zebra/shirt,
))

/mob/living/simple_mob/vore/lamia/random

/mob/living/simple_mob/vore/lamia/random/Initialize(mapload)
	var/mob/living/simple_mob/vore/lamia/new_attrs = pick(GLOB.valid_random_lamias)

	name = initial(new_attrs.name)
	desc = initial(new_attrs.desc)

	icon_state = initial(new_attrs.icon_state)
	icon_living = initial(new_attrs.icon_living)
	icon_rest = initial(new_attrs.icon_rest)
	icon_dead = initial(new_attrs.icon_dead)

	preset_type = initial(preset_type)

/datum/say_list/lamia
	speak = list("Sss...","Sss!","Hiss!","HSSSSS")
	emote_hear = list("hisses","slithers")
	emote_see = list("shakes her head","coils","stretches","slithers")

/mob/living/simple_mob/vore/lamia/albino/cave
	name = "albino cave lamia"
	desc = "Combination snake-human. This one looks ravenous!"
	melee_damage_lower = 5
	melee_damage_upper = 5
	ai_holder_type = /datum/ai_holder/simple_mob/vore/stalker // Good enough for now.
	preset_type = BELLY_PRESET_CAVE_ALBINO

/mob/living/simple_mob/vore/lamia/copper/cave
	name = "cave lamia"
	desc = "Combination snake-human. This one looks hungry!"
	melee_damage_lower = 5
	melee_damage_upper = 5
	ai_holder_type = /datum/ai_holder/simple_mob/melee/evasive
	preset_type = BELLY_PRESET_CAVE

#define BELLY_PRESET_DEFAULT 0
#define BELLY_PRESET_CAVE_ALBINO 1
#define BELLY_PRESET_CAVE 2
