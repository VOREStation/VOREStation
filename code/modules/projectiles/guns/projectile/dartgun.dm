/obj/item/projectile/bullet/chemdart
	name = "dart"
	icon_state = "dart"
	damage = 5
	var/reagent_amount = 15
	range = 15 //shorter range

	muzzle_type = null

/obj/item/projectile/bullet/chemdart/Initialize(mapload)
	. = ..()
	reagents = new/datum/reagents(reagent_amount)
	reagents.my_atom = src

/obj/item/projectile/bullet/chemdart/on_hit(atom/target, blocked = 0, def_zone = null)
	if(blocked < 2 && isliving(target))
		var/mob/living/L = target
		if(L.can_inject(target_zone=def_zone))
			reagents.trans_to_mob(L, reagent_amount, CHEM_BLOOD)

/obj/item/ammo_casing/chemdart
	name = "chemical dart"
	desc = "A casing containing a small hardened, hollow dart."
	icon_state = "dartcasing"
	caliber = "dart"
	projectile_type = /obj/item/projectile/bullet/chemdart

/obj/item/ammo_casing/chemdart/expend()
	..()
	//qdel(src)		//Wasn't able to find the exact issue with the qdel-ing. Possibly because it was still being processed by the gun when this is called.

/obj/item/ammo_magazine/chemdart
	name = "dart cartridge"
	desc = "A rack of hollow darts."
	icon_state = "darts"
	item_state = "rcdammo"
	mag_type = MAGAZINE
	caliber = "dart"
	ammo_type = /obj/item/ammo_casing/chemdart
	max_ammo = 5
	multiple_sprites = 1

/obj/item/gun/projectile/dartgun
	name = "dart gun"
	desc = "Zeng-Hu Pharmaceutical's entry into the arms market, the Z-H P Artemis is a gas-powered dart gun capable of delivering chemical cocktails swiftly across short distances."
	description_info = "The dart gun is capable of storing three beakers. In order to use the dart gun, you must first use it in-hand to open its mixing UI. The dart-gun will only draw from beakers with mixing enabled. If multiple are enabled, the gun will draw from them in equal amounts."
	description_antag = "The dart gun is silenced, but cannot pierce thick clothing such as armor or space-suits, and thus is better for use against soft targets, or commonly exposed areas of the body."
	icon_state = "dartgun-empty"
	item_state = null
	var/base_state = "dartgun"

	caliber = "dart"
	fire_sound = 'sound/weapons/empty.ogg'
	fire_sound_text = "a metallic click"
	recoil = 0
	silenced = 1
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/chemdart
	allowed_magazines = list(/obj/item/ammo_magazine/chemdart)
	var/default_magazine_casing_count = 5
	var/track_magazine = 1
	auto_eject = 0

	var/list/beakers = list() //All containers inside the gun.
	var/list/mixing = list() //Containers being used for mixing.
	var/max_beakers = 3
	var/dart_reagent_amount = 15
	var/container_type = /obj/item/reagent_containers/glass/beaker
	var/list/starting_chems = null
	special_weapon_handling = TRUE

/obj/item/gun/projectile/dartgun/Initialize(mapload)
	. = ..()
	if(starting_chems)
		for(var/chem in starting_chems)
			var/obj/B = new container_type(src)
			B.reagents.add_reagent(chem, 60)
			beakers += B
	update_icon()

/obj/item/gun/projectile/dartgun/update_icon()
	if(!ammo_magazine)
		icon_state = "[base_state]-empty"
		return 1
	if(track_magazine)
		if(!ammo_magazine.stored_ammo || ammo_magazine.stored_ammo.len == 0)
			icon_state = "[base_state]-0"
		else if(ammo_magazine.stored_ammo.len > default_magazine_casing_count)
			icon_state = "[base_state]-[default_magazine_casing_count]"
		else
			icon_state = "[base_state]-[ammo_magazine.stored_ammo.len]"
		return 1
	else
		icon_state = "[base_state]"

/obj/item/gun/projectile/dartgun/consume_next_projectile()
	. = ..()
	var/obj/item/projectile/bullet/chemdart/dart = .
	if(istype(dart))
		fill_dart(dart)

/obj/item/gun/projectile/dartgun/examine(mob/user)
	. = ..()
	if(beakers.len)
		. += span_notice("[src] contains:")
		for(var/obj/item/reagent_containers/glass/beaker/B in beakers)
			if(B.reagents && B.reagents.reagent_list.len)
				for(var/datum/reagent/R in B.reagents.reagent_list)
					. += span_notice("[R.volume] units of [R.name]")

/obj/item/gun/projectile/dartgun/attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/reagent_containers/glass))
		if(!istype(I, container_type))
			to_chat(user, span_blue("[I] doesn't seem to fit into [src]."))
			return
		if(beakers.len >= max_beakers)
			to_chat(user, span_blue("[src] already has [max_beakers] beakers in it - another one isn't going to fit!"))
			return
		var/obj/item/reagent_containers/glass/beaker/B = I
		user.drop_item()
		B.loc = src
		beakers += B
		to_chat(user, span_blue("You slot [B] into [src]."))
		return 1
	..()

//fills the given dart with reagents
/obj/item/gun/projectile/dartgun/proc/fill_dart(obj/item/projectile/bullet/chemdart/dart)
	if(mixing.len)
		var/mix_amount = dart.reagent_amount/mixing.len
		for(var/obj/item/reagent_containers/glass/beaker/B in mixing)
			B.reagents.trans_to_obj(dart, mix_amount)

/obj/item/gun/projectile/dartgun/click_alt(mob/user)
	tgui_interact(user)

/obj/item/gun/projectile/dartgun/tgui_interact(mob/user, datum/tgui/ui, datum/tgui/parent_ui, custom_state)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Dartgun", name)
		ui.open()

/obj/item/gun/projectile/dartgun/tgui_data(mob/user, datum/tgui/ui, datum/tgui_state/state)
	var/list/beaker_data
	if(beakers.len)
		beaker_data = list()
		for(var/obj/item/reagent_containers/glass/beaker/B in beakers)
			var/list/reagents
			if(B.reagents && B.reagents.reagent_list.len)
				reagents = list()
				for(var/datum/reagent/R in B.reagents.reagent_list)
					UNTYPED_LIST_ADD(reagents, list("volume" = R.volume, "name" = R.name))
			UNTYPED_LIST_ADD(beaker_data, list("reagents" = reagents, "mixing" = check_beaker_mixing(B)))

	var/list/data = list(
		"beakers" = beaker_data,
		"ammo" = ammo_magazine?.stored_ammo?.len
	)
	return data

/obj/item/gun/projectile/dartgun/proc/check_beaker_mixing(obj/item/B)
	if(!mixing || !beakers)
		return 0
	for(var/obj/item/M in mixing)
		if(M == B)
			return 1
	return 0

/obj/item/gun/projectile/dartgun/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return

	src.add_fingerprint(ui.user)

	switch(action)
		if("mixing_change")
			var/index = text2num(params["index"])
			if(index > beakers.len || index < 1)
				return FALSE
			var/obj/item/beaker = beakers[index]
			if(check_beaker_mixing(beaker))
				mixing -= beaker
			else
				mixing += beaker
			return TRUE

		if("eject")
			var/index = text2num(params["index"])
			if(index > beakers.len || index < 1)
				return FALSE
			if(beakers[index])
				var/obj/item/reagent_containers/glass/beaker/B = beakers[index]
				to_chat(ui.user, "You remove [B] from [src].")
				mixing -= B
				beakers -= B
				B.loc = get_turf(src)
			return TRUE

		if("eject_cart")
			unload_ammo(ui.user)
			return TRUE

///Variants of the Dartgun and Chemdarts.///

/obj/item/gun/projectile/dartgun/research
	name = "prototype dart gun"
	desc = "Zeng-Hu Pharmaceutical's entry into the arms market, the Z-H P Artemis is a gas-powered dart gun capable of delivering chemical cocktails swiftly across short distances. This one seems to be an early model with an NT stamp."
	description_info = "The dart gun is capable of storing two beakers. In order to use the dart gun, you must first use it in-hand to open its mixing UI. The dart-gun will only draw from beakers with mixing enabled. If multiple are enabled, the gun will draw from them in equal amounts."
	icon_state = "dartgun_sci-empty"
	base_state = "dartgun_sci"
	magazine_type = /obj/item/ammo_magazine/chemdart/small
	allowed_magazines = list(/obj/item/ammo_magazine/chemdart)
	default_magazine_casing_count = 3
	max_beakers = 2

/obj/item/ammo_casing/chemdart/small
	name = "short chemical dart"
	desc = "A casing containing a small hardened, hollow dart."
	icon_state = "dartcasing"
	caliber = "dart"
	projectile_type = /obj/item/projectile/bullet/chemdart/small

/obj/item/ammo_magazine/chemdart/small
	name = "small dart cartridge"
	desc = "A rack of hollow darts."
	icon_state = "darts_small"
	item_state = "rcdammo"
	mag_type = MAGAZINE
	caliber = "dart"
	ammo_type = /obj/item/ammo_casing/chemdart/small
	max_ammo = 3
	multiple_sprites = 1

/obj/item/projectile/bullet/chemdart/small
	reagent_amount = 10
