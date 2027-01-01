/mob/living/simple_mob/vore/sheep
	name = "sheep"
	desc = "looks warm and wooly!."
	tt_desc = "Ovis aries"

	icon_state = "sheep"
	icon_living = "sheep"
	icon_dead = "sheep-dead"
	icon = 'icons/mob/vore.dmi'

	faction = FACTION_SHEEP
	maxHealth = 40
	health = 40

	see_in_dark = 2

	meat_amount = 5
	meat_type = /obj/item/reagent_containers/food/snacks/meat

	response_help  = "pets"
	response_disarm = "gently pushes aside"
	response_harm   = "kicks"

	melee_damage_lower = 1
	melee_damage_upper = 5
	attacktext = list("kicked")
	attack_sound = 'sound/voice/baa.ogg'

	max_buckled_mobs = 1 //Yeehaw
	can_buckle = TRUE
	buckle_movable = TRUE
	buckle_lying = FALSE
	mount_offset_x = 0

	say_list_type = /datum/say_list/sheep
	ai_holder_type = /datum/ai_holder/simple_mob/retaliate/edible

//	var/harvestable_wool = TRUE			//Relating to wool growth and shearing down below.
//	var/wool_growth = 0


// Activate Noms!
/mob/living/simple_mob/vore/sheep
	vore_active = TRUE
	vore_icons = SA_ICON_LIVING

/mob/living/simple_mob/vore/sheep/Login()
	. = ..()
	if(!riding_datum)
		riding_datum = new /datum/riding/simple_mob(src)
	add_verb(src, /mob/living/simple_mob/proc/animal_mount)
	add_verb(src, /mob/living/proc/toggle_rider_reins)
	movement_cooldown = -1

/mob/living/simple_mob/vore/sheep/MouseDrop_T(mob/living/M, mob/living/user)
	return

/mob/living/simple_mob/vore/sheep/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/sheep(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/datum/say_list/sheep
	speak = list("EHEHEHEHEH","eh?","BAAAAAAAHHHH")
	emote_hear = list("brays","smacks its lips loudly.")
	emote_see = list("shakes its head", "stamps a foot", "looks around vacantly.")

/*
/////For when/if someone makes a sprite for the sheep that doesn't have wool/////
//This will probably mostly work but you will need to make sure that it actually updates the way it's supposed to and plug in what you call the iconstates.
//If you just update icon_living it should still work with vore states and dying, you'll just need to make and label the sprites appropriately.
//Make sure you un-comment the variables above too.

/mob/living/simple_mob/vore/sheep/attackby(obj/item/O as obj, mob/user as mob)
	if(istype(O, /obj/item/material/knife) || istype(O, /obj/item/tool/wirecutters))
		if(user.a_intent != I_HELP)
			return ..()
		if(!harvestable_wool)
			return ..()
		if(do_after(user, 3 SECONDS, exclusive = TASK_USER_EXCLUSIVE, target = src))
			user.visible_message(span_notice("\The [user] shears \the [src] with \the [O]."),span_notice("You shear \the [src] with \the [O]."))
			var/obj/item/stack/material/fur/wool/W = new(get_turf(user))
			harvestable_wool = FALSE
			update_icon()
			return
		else
			return ..()
	return ..()


/mob/living/simple_mob/vore/sheep/Life()
	. = ..()
	if(!harvestable_wool)
		wool_growth ++
		return
	if(wool_growth >= 200)
		harvestable_wool = TRUE

/mob/living/simple_mob/vore/sheep/update_icon()
	if(harvestable_wool)
		icon_living = "sheep"
	else
		icon_living = "sheep_bald"
	return ..()
*/
