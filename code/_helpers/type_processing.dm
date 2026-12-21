// Longer paths should come after shorter ones
GLOBAL_LIST_INIT(fancy_type_replacements, list(
	/datum = "DATUM",
	/area = "AREA",
	/atom/movable = "MOVABLE",
	/obj = "OBJ",
	/turf = "TURF",
	/turf/simulated = "SIMULATED",
	/turf/simulated/open = "OPEN",
	/turf/simulated/wall = "S-WALL",
	/turf/simulated/floor = "S-FLOOR",
	/turf/unsimulated/wall = "US-WALL",
	/turf/unsimulated/floor = "US-FLOOR",
	/turf/unsimulated = "UNSIMULATED",

	/mob = "MOB",
	/mob/living = "LIVING",
	/mob/living/carbon = "CARBON",
	/mob/living/carbon/human = "HUMANOID",
	/mob/living/simple_mob = "SIMPLE",
	/mob/living/silicon = "SILICON",
	/mob/living/silicon/robot = "CYBORG",
	/mob/living/silicon/robot/drone = "DRONE",
	/mob/living/silicon/pai = "PAI",
	/mob/living/silicon/ai = "AI",

	/obj/item = "ITEM",
	/obj/item/mecha_parts/mecha_equipment = "MECHA_EQUIP",
	/obj/item/mecha_parts/mecha_equipment/weapon = "MECHA_WEAPON",
	/obj/item/organ = "ORGAN",
	/obj/item/rig = "RIGSUIT",
	/obj/item/rig_module = "RIGSUIT_MOD",
	/obj/item/ammo_magazine = "AMMO",
	/obj/item/ammo_magazine/ammo_box = "AMMOBOX",
	/obj/item/gun = "GUN",
	/obj/item/gun/magic = "GUN_MAGIC",
	/obj/item/gun/energy = "GUN_ENERGY",
	/obj/item/gun/energy/laser = "GUN_LASER",
	/obj/item/gun/projectile = "GUN_BALLISTIC",
	/obj/item/gun/projectile/automatic = "GUN_AUTOMATIC",
	/obj/item/gun/projectile/revolver = "GUN_REVOLVER",
	/obj/item/gun/projectile/heavysniper = "GUN_RIFLE",
	/obj/item/gun/projectile/shotgun = "GUN_SHOTGUN",
	/obj/item/stack/material = "SHEET",
	/obj/item/ore = "ORE",
	/obj/item/aiModule = "AI_LAW_MODULE",
	/obj/item/circuitboard = "CIRCUITBOARD",
	/obj/item/circuitboard/machine = "MACHINE_BOARD",
	/obj/item/reagent_containers = "REAGENT_CONTAINERS",
	/obj/item/reagent_containers/pill = "PILL",
	/obj/item/reagent_containers/hypospray/autoinjector = "MEDIPEN",
	/obj/item/reagent_containers/food/drinks = "DRINK",
	/obj/item/reagent_containers/food/snacks = "FOOD",
	/obj/item/organ/external = "BODYPART",
	/obj/effect/decal/cleanable = "CLEANABLE",
	/obj/item/radio/headset = "HEADSET",
	/obj/item/clothing = "CLOTHING",
	/obj/item/clothing/accessory = "ACCESSORY",
	/obj/item/clothing/mask/gas = "GASMASK",
	/obj/item/clothing/mask = "MASK",
	/obj/item/clothing/gloves = "GLOVES",
	/obj/item/clothing/shoes = "SHOES",
	/obj/item/clothing/under = "JUMPSUIT",
	/obj/item/clothing/suit/armor = "ARMOR",
	/obj/item/clothing/suit = "SUIT",
	/obj/item/clothing/suit/space = "SPACE_SUIT",
	/obj/item/clothing/suit/space/void = "VOID_SUIT",
	/obj/item/clothing/head/helmet = "HELMET",
	/obj/item/clothing/head/helmet/space = "SPACE_HELMET",
	/obj/item/clothing/head/helmet/space/void = "VOID_HELMET",
	/obj/item/clothing/head = "HEAD",
	/obj/item/storage/backpack = "BACKPACK",
	/obj/item/storage/belt = "BELT",
	/obj/item/storage/pill_bottle = "PILL_BOTTLE",
	/obj/item/book/manual = "MANUAL",

	/obj/structure = "STRUCTURE",
	/obj/structure/closet = "CLOSET",
	/obj/structure/closet/crate = "CRATE",
	/obj/structure/closet/crate/secure = "LOCKED_CRATE",
	/obj/structure/closet/secure_closet = "LOCKED_CLOSET",

	/obj/machinery = "MACHINERY",
	/obj/machinery/atmospherics = "ATMOS_MECH",
	/obj/machinery/portable_atmospherics = "PORT_ATMOS",
	/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack = "MECHA_MISSILE_RACK",
	/obj/item/mecha_parts/mecha_equipment = "MECHA_EQUIP",
	/obj/machinery/door = "DOOR",
	/obj/machinery/door/airlock = "AIRLOCK",
	/obj/machinery/rnd/production = "RND_FABRICATOR",
	/obj/machinery/computer = "COMPUTER",
	/obj/machinery/embedded_controller/radio/docking_port_multi = "DOCKING_CONTROLLER",
	/obj/machinery/vending = "VENDING",
	/obj/machinery/vending/wardrobe = "JOBDROBE",
	/obj/effect = "EFFECT",
	/obj/item/projectile = "PROJECTILE",
))

/proc/make_types_fancy(list/types)
	if (ispath(types))
		types = list(types)
	var/static/list/types_to_replacement
	var/static/list/replacement_to_text
	if(!types_to_replacement)
		// ignore_root_path so we can draw the root normally
		var/list/fancy_type_cache = GLOB.fancy_type_replacements
		var/list/local_replacements = zebra_typecacheof(fancy_type_cache, ignore_root_path = TRUE)
		var/list/local_texts = list()
		for(var/key in fancy_type_cache)
			local_texts[fancy_type_cache[key]] = "[key]"
		types_to_replacement = local_replacements
		replacement_to_text = local_texts

	. = list()
	var/list/local_replacements = types_to_replacement
	var/list/local_texts = replacement_to_text
	for(var/type in types)
		var/replace_with = local_replacements[type]
		if(!replace_with)
			.["[type]"] = type
			continue
		var/cut_out = local_texts[replace_with]
		// + 1 to account for /
		.[replace_with + copytext("[type]", length(cut_out) + 1)] = type

/proc/get_fancy_list_of_atom_types()
	var/static/list/pre_generated_list
	if (!pre_generated_list) //init
		pre_generated_list = make_types_fancy(typesof(/atom))
	return pre_generated_list

/proc/get_fancy_list_of_datum_types()
	var/static/list/pre_generated_list
	if (!pre_generated_list) //init
		pre_generated_list = make_types_fancy(sortList(typesof(/datum) - typesof(/atom)))
	return pre_generated_list

/proc/filter_fancy_list(list/L, filter as text)
	var/list/matches = list()
	for(var/key in L)
		var/value = L[key]
		if(findtext("[key]", filter) || findtext("[value]", filter))
			matches[key] = value
	return matches

/proc/pick_closest_path(value, list/matches = get_fancy_list_of_atom_types())
	if (value == FALSE) //nothing should be calling us with a number, so this is safe
		value = tgui_input_text(usr, "Enter type to find (blank for all, cancel to cancel)", "Search for type")
		if (isnull(value))
			return
	value = trim(value)
	if(!isnull(value) && value != "")
		matches = filter_fancy_list(matches, value)

	if(matches.len==0)
		return

	var/chosen
	if(matches.len==1)
		chosen = matches[1]
	else
		chosen = tgui_input_list(usr, "Select a type", "Pick Type", matches)
		if(!chosen)
			return
	chosen = matches[chosen]
	return chosen
