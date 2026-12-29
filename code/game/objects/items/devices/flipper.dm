/*
* Your Multi-Functional Security Companion
*/

// Card
/obj/item/paicard/flipper
	name = "Vix"

/obj/item/paicard/flipper/Initialize(mapload)
	emag_act()
	pai = new /mob/living/silicon/pai/flipper(src)
	. = ..()
	desc = "The [name] is a versatile security device designed to protect and empower users in a variety of contexts. With features such as wireless hacking, radio analysis, signal jamming, and physical lock picking, the [name] is the ultimate tool for security professionals, hobbyists, and anyone seeking to better understand and defend against modern threats. Whether you're investigating a security breach, testing your own defenses, or simply curious about the workings of wireless technology, the [name] has you covered."
	setEmotion(4)

// Mob
/mob/living/silicon/pai/flipper
	name 		= "Vix"
	chassis_name = PAI_DEFAULT_EMAGGED_CHASSIS
	default_pai_card_path = /obj/item/paicard/flipper // Triggers the emag state

// Vore
/mob/living/silicon/pai/flipper/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/flipper/maw(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data)

	custom_data = new /datum/belly_data/flipper/throat(src)
	new /obj/belly(src, custom_data)

	custom_data = new /datum/belly_data/flipper/stomach(src)
	new /obj/belly(src, custom_data)

	return default_belly
