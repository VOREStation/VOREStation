/obj/structure/closet/secure_closet/guncabinet
	name = "gun cabinet"
	icon = 'icons/obj/guncabinet.dmi'
	icon_state = "baseold"
	req_one_access = list(ACCESS_ARMORY)
	closet_appearance = null

/obj/structure/closet/secure_closet/guncabinet/Initialize(mapload)
	. = ..()
	update_icon()

/obj/structure/closet/secure_closet/guncabinet/toggle()
	..()
	update_icon()

/obj/structure/closet/secure_closet/guncabinet/open(mob/user) //Don't dump everything to the floor, why would this be a good idea?
	if(opened)
		return FALSE
	if(!can_open())
		return FALSE
	opened = TRUE
	playsound(src, open_sound, 15, 1, -3)
	update_icon()
	return TRUE

/obj/structure/closet/secure_closet/guncabinet/close(mob/user) //Don't auto scoop
	if(!opened)
		return FALSE
	if(!can_close())
		return FALSE
	opened = FALSE
	playsound(src, close_sound, 15, 1, -3)
	update_icon()
	return TRUE

/obj/structure/closet/secure_closet/guncabinet/update_icon()
	cut_overlays()
	if(opened)
		add_overlay("door_openold") //all of these should be considered 'old' sprites, but keep backwards compatability.
	else
		var/lazors = 0
		var/shottas = 0
		for (var/obj/item/gun/G in contents)
			if (istype(G, /obj/item/gun/energy))
				lazors++
			if (istype(G, /obj/item/gun/projectile))
				shottas++
		for (var/i = 0 to 2)
			if(lazors || shottas) // only make icons if we have one of the two types.
				var/image/gun = image(icon(src.icon))
				if (lazors > shottas)
					lazors--
					gun.icon_state = "laserold"
				else if (shottas)
					shottas--
					gun.icon_state = "projectileold"
				gun.pixel_x = i*4
				add_overlay(gun)

		add_overlay("doorold")

		if(sealed)
			add_overlay("sealedold")

		if(broken)
			add_overlay("brokenold")
		else if (locked)
			add_overlay("lockedold")
		else
			add_overlay("openold")

/obj/structure/closet/secure_closet/guncabinet/excursion
	name = "expedition weaponry cabinet"
	req_one_access = list(ACCESS_ARMORY)

/obj/structure/closet/secure_closet/guncabinet/excursion/Initialize(mapload)
	. = ..()
	for(var/i = 1 to 2)
		new /obj/item/gun/energy/locked/frontier(src)
	for(var/i = 1 to 2)
		new /obj/item/gun/energy/locked/frontier/holdout(src)

// case_type
#define GUN_SIDEARM 0
#define GUN_LONGARM 1
#define GUN_HEAVY   2
//Armor locker classes, one per row of the armor locker
#define EQUIP_HEAD	3
#define EQUIP_CHEST	4
#define EQUIP_ARMS	5
#define EQUIP_LEGS	6

// magic number resistant defaults
#define DEFAULT_RACK_SLOTS 4
#define DEFAULT_MAX_ROWS 1
#define GUNCABINET_SPACER_X 3
#define GUNCABINET_SPACER_Y 0

//locker door state
#define CABINET_NORMAL 0
#define CABINET_REPAIR 1
#define CABINET_BROKEN 2

/obj/structure/closet/secure_closet/guncabinet/fancy
	name = "arms locker"
	desc = "A high-security cabinet designed to store and display firearms."
	icon = 'icons/obj/guncabinet.dmi'
	icon_state = "shotguncase"
	anchored = TRUE
	density = TRUE
	store_mobs = FALSE

	var/case_type = GUN_LONGARM
	var/welded = FALSE
	var/emagged = FALSE
	var/repair_material = /obj/item/stack/material/plasteel
	var/doorstatus = CABINET_NORMAL
	/// Future proofing, default one row, four slots, four per row.
	var/max_gear_rows = DEFAULT_MAX_ROWS
	var/max_gear_slots = DEFAULT_RACK_SLOTS
	var/slots_per_row = DEFAULT_RACK_SLOTS
	/// Use these offsets if you add a new type of gunlocker that has a different point for guns to be overlayed onto
	var/gear_sprite_offsetx = 0
	var/gear_sprite_offsety = 0
	/// Use these if you're adjusting how close or wide the slots are, default 3 pixels.
	var/gear_sprite_spacingx = GUNCABINET_SPACER_X
	var/gear_sprite_spacingy = GUNCABINET_SPACER_Y
	/// Slot array storing references to placed weapons, needed so people can put it whereever instead of defaulting to slot 0
	var/list/slots
	/// What this cabinet stores. Don't mix guns with armor in one cabinet. easier like this!
	var/stored_type = /obj/item/gun
	/// Optional, a heading for each row in the UI, same order as row_classes
	var/list/row_labels

/obj/structure/closet/secure_closet/guncabinet/fancy/Initialize(mapload)
	. = ..()

	if(max_gear_rows > 0)
		slots_per_row = ceil(max_gear_slots / max_gear_rows)

	if(!slots)
		slots = new /list(max_gear_slots)

	return INITIALIZE_HINT_LATELOAD

//Legacy support for people just leaving guns on the map floor. If starting_contents becomes a thing, then we can yeet this.
/obj/structure/closet/secure_closet/guncabinet/fancy/LateInitialize()
	. = ..()

	// The base closet just scooped up every loose item on the tile, put back what isn't ours to store
	for(var/obj/item/loose in src)
		if(!istype(loose, stored_type))
			loose.forceMove(loc)

	//check first if we've already been stuffed with guns
	for(var/obj/item/gun/mugglewand in src)
		if(mugglewand in slots)
			continue

		// wrong kind of rack (pistols in a rifle case, etc) or no room, back out it goes so it doesn't get deleted
		var/empty_slot = slots.Find(null)
		if(!empty_slot || mugglewand.locker_class != case_type)
			mugglewand.forceMove(loc)
			continue
		slots[empty_slot] = mugglewand

	//Then scoop up any guns from the floor and place them into racks
	for(var/obj/item/gun/mugglewand in loc)
		//don't let pistol lockers pick up rifles, etc.
		if(mugglewand.density || mugglewand.anchored || mugglewand.locker_class != case_type)
			continue

		var/empty_slot = slots.Find(null)
		// No vacancies
		if(!empty_slot)
			break

		mugglewand.forceMove(src)
		slots[empty_slot] = mugglewand

	update_icon()

/obj/structure/closet/secure_closet/guncabinet/fancy/open(mob/user) //Don't dump everything to the floor, why would this be a good idea?
	. = ..()
	if(. && user)
		tgui_interact(user)

	return .

/obj/structure/closet/secure_closet/guncabinet/fancy/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "GunLocker")
		ui.open()

/obj/structure/closet/secure_closet/guncabinet/fancy/tgui_data(mob/user, datum/tgui/ui, datum/tgui_state/state)
	var/list/data = list(
		"welded" = welded,
		"locked" = locked,
		"open" = opened,
	)
	var/list/slots_data = list()

	for(var/i in 1 to max_gear_slots)
		var/obj/item/equipitem = slots[i]

		if(equipitem)
			if(istype(equipitem, /obj/item/gun))
				//we only actually care about the gun icons. clothing tries to regen the mob
				equipitem.update_icon()
			var/current_charge = get_gun_ammo(equipitem)
			var/max_charge = get_max_gun_ammo(equipitem)

			UNTYPED_LIST_ADD(slots_data, list(
				"index" = i,
				"ref" = REF(equipitem),
				"icon" = equipitem.icon,
				"state" = equipitem.icon_state,
				"name" = capitalize(equipitem.name),
				"charge" = current_charge,
				"maxCharge" = max_charge,
				"depleted" = (max_charge && current_charge <= 0),
			))
			continue

		UNTYPED_LIST_ADD(slots_data, list(
			"index" = i,
			"ref" = null,
			"icon" = null,
			"state" = null,
			"name" = "Empty Slot",
			"charge" = 0,
			"maxCharge" = 0,
			"depleted" = TRUE,
		))
	// multirow tracking
	data["slots_per_row"] = slots_per_row
	// fluff
	data["row_labels"] = row_labels
	// our tracked slots
	data["slots"] = slots_data
	return data

/obj/structure/closet/secure_closet/guncabinet/fancy/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE

	add_fingerprint(ui.user)

	switch(action)
		if("open")
			if(locked)
				to_chat(ui.user, span_warning("\the [src] is locked."))
				return FALSE
			opened = !opened
			//was silent otherwise if you used the button
			if(opened)
				playsound(src, open_sound, 50, 1, -3)
			else
				playsound(src, close_sound, 50, 1, -3)
			update_icon()
			return TRUE

		if("toggle_lock")
			togglelock(ui.user)
			return TRUE

		if("insert_slot")
			var/target_slot = text2num(params["slot_index"])
			var/obj/item/held_equipment = ui.user.get_active_held_item()
			insert_gear(held_equipment, target_slot, ui.user)
			return TRUE

		if("eject_slot")
			var/target_slot = text2num(params["slot_index"])
			var/obj/item/equipitem = locate(params["ref"]) in src
			if(!equipitem && target_slot && target_slot <= length(slots))
				equipitem = slots[target_slot]

			if(equipitem && eject_gear(equipitem, ui.user))
				if(target_slot && target_slot <= length(slots))
					slots[target_slot] = null
				update_icon()
				return TRUE

	return FALSE

/obj/structure/closet/secure_closet/guncabinet/fancy/togglelock(mob/user)
	if(opened)
		to_chat(user, span_notice("Close \the [src] first."))
		return
	if(welded || emagged)
		to_chat(user, span_warning("\the [src] door lock appears to be damaged."))
		return
	if(user.loc == src)
		//shouldn't happen but uhg
		to_chat(user, span_notice("You can't reach the lock from inside."))
		return
	var/level = get_security_level()
	//security level override
	if(level == ("red" || "delta") || allowed(user))
		locked = !locked
		playsound(src, 'sound/machines/click.ogg', 15, 1, -3)
		for(var/mob/O in viewers(user, 3))
			if((O.client && !( O.blinded )))
				to_chat(O, span_notice("\the [src] has been [locked ? null : "un"]locked by [user]."))
		update_icon()
	else
		to_chat(user, span_notice("Access Denied"))

/obj/structure/closet/secure_closet/guncabinet/fancy/proc/eject_gear(obj/item/equipitem, mob/user)
	if(issilicon(user) || isalien(user) || isanimal(user) || !Adjacent(user))
		return FALSE

	if(equipitem.loc != src)
		return FALSE

	user.put_in_hands(equipitem)
	to_chat(user, span_notice("You take \the [equipitem.name] from [src]."))
	update_icon()
	return TRUE

/obj/structure/closet/secure_closet/guncabinet/fancy/proc/insert_gear(obj/item/equipitem, slot_index, mob/user)
	if(issilicon(user) || isalien(user) || isanimal(user) || !Adjacent(user))
		return FALSE

	if(!slot_index || slot_index < 1 || slot_index > max_gear_slots)
		return FALSE

	if(slots[slot_index])
		to_chat(user, span_warning("That slot is already occupied!"))
		return FALSE

	var/obj/item/held_equipment = equipitem || user.get_active_held_item()
	if(istype(held_equipment) && check_gear(held_equipment, user, slot_index))
		if(user.unEquip(held_equipment))
			held_equipment.forceMove(src)
			slots[slot_index] = held_equipment
			to_chat(user, span_notice("You place \the [held_equipment.name] into [src]."))
			update_icon()
			return TRUE
	return FALSE

//it's fine for this to remain a gun-only check, armor gets its own check
/obj/structure/closet/secure_closet/guncabinet/fancy/proc/check_gear(obj/item/gun/mugglewand, mob/user, slot_index)
	if(!istype(mugglewand))
		to_chat(user, span_warning("You are not holding valid equipment!"))
		return FALSE
	if(mugglewand.locker_class != case_type)
		to_chat(user, span_warning("[mugglewand] doesn't fit into this type of rack!"))
		return FALSE
	return TRUE

/obj/structure/closet/secure_closet/guncabinet/fancy/proc/get_gun_ammo(obj/item/gun/mugglewand)
	if(!mugglewand)
		return 0
	if(istype(mugglewand, /obj/item/gun/projectile))
		var/obj/item/gun/projectile/proj = mugglewand
		if(proj.ammo_magazine)
			return proj.ammo_magazine.stored_ammo.len
	else if(istype(mugglewand, /obj/item/gun/energy))
		var/obj/item/gun/energy/egun = mugglewand
		if(egun.power_supply)
			return FLOOR(egun.power_supply.charge / max(egun.charge_cost, 1), 1)
	return 0

/obj/structure/closet/secure_closet/guncabinet/fancy/proc/get_max_gun_ammo(obj/item/gun/mugglewand)
	if(!mugglewand)
		return 0
	if(istype(mugglewand, /obj/item/gun/projectile))
		var/obj/item/gun/projectile/proj = mugglewand
		if(proj.ammo_magazine)
			return proj.ammo_magazine.max_ammo
	else if(istype(mugglewand, /obj/item/gun/energy))
		var/obj/item/gun/energy/egun = mugglewand
		if(egun.power_supply)
			return FLOOR(egun.power_supply.maxcharge / max(egun.charge_cost, 1), 1)
	return 0

/obj/structure/closet/secure_closet/guncabinet/fancy/ex_act(severity)
	switch(severity)
		if(4)	//don't open on flash damage lol
			return
		if(3)
			if(prob(10))
				welded = TRUE	//simulate being cut open for ease of repair logic
				locked = FALSE
				doorstatus = CABINET_BROKEN
				if(!opened)
					visible_message(span_warning("\the [src]'s' lock blows apart!"))
				else
					visible_message(span_warning("\the [src]'s' weapons are scattered by the blast!"))
					scatter_contents(max_range = 1, throw_speed = 2)
				update_icon()
				return
		if(2)	//study enough to survive door knockers
			locked = FALSE
			doorstatus = CABINET_BROKEN
			welded = TRUE
			if(!opened)
				visible_message(span_warning("\the [src]'s' lock blows apart!"))
			else
				visible_message(span_warning("\the [src]'s' weapons are hurled by the blast!"))
				scatter_contents(max_range = 3, throw_speed = 2)
			update_icon()
			return
		if(1)
			scatter_contents(max_range = 5, throw_speed = 3)
			qdel(src)

/obj/structure/closet/secure_closet/guncabinet/fancy/attackby(obj/item/I, mob/user, params)
	//isAI check so robits can do construction
	if(isAI(user) || isalien(user) || isanimal(user) || !Adjacent(user))
		return

	//silicon check here so borgs don't depost their onboard guns as a sanity check.
	if(opened && istype(I, stored_type) && !(issilicon(user)))
		tgui_interact(user)
		return

	if(I.has_tool_quality(TOOL_WRENCH))
		var/obj/item/tool/wrench/Wench = I
		user.visible_message(
			"[user] begins [anchored ? "un" : ""]securing [src] [anchored ? "from" : "to"] the floor.",
			span_notice("You start [anchored ? "un" : ""]securing [src] [anchored ? "from" : "to"] the floor."))
		if(do_after(user, 2 SECONDS * Wench.toolspeed, src))
			anchored = !anchored
			to_chat(user, span_notice("You [anchored ? "" : "un"]secured [src]!"))
		return

	if(I.has_tool_quality(IS_WELDER))
		var/obj/item/weldingtool/Wald = I.get_welder()
		if(!Wald.remove_fuel(0,user))
			if(!Wald.isOn())
				return

			to_chat(user, span_notice("You need more welding fuel to complete this task."))
			return

		if(!opened && locked)
			user.visible_message(span_warning("[user] begins to cuts through [src]'s lock with [I]!"))
			if(!do_after(user, 3 SECONDS * Wald.toolspeed, src))
				return

			playsound(src, Wald.usesound, 50)
			welded = TRUE
			locked = FALSE
			doorstatus = CABINET_BROKEN
			update_icon()
			user.visible_message(span_warning("[user] cuts through [src]'s lock with [I]!"))
			return

		if(!opened && doorstatus == CABINET_REPAIR)
			user.visible_message(span_notice("[user] begins to mend the damaged doors on \the [src]."))
			if(!do_after(user, 3 SECONDS * Wald.toolspeed, src))
				return

			playsound(src, Wald.usesound, 50)
			welded = FALSE
			emagged = FALSE
			doorstatus = CABINET_NORMAL
			update_icon()
			to_chat(user, span_notice("You repair the damaged doors on [src]."))
			return

		//deconstruction requirements. cut the lock (like you weld doors for their decon)
		if(welded && doorstatus == CABINET_BROKEN && user.a_intent == I_HURT)
			// Cutter check
			if(contents.len)
				to_chat(user, span_warning("Remove the contents before you cut it apart!"))
				return

			user.visible_message(span_warning("[user] begins to cuts apart [src] with [I]!"))
			//allow enough time to go 'oh whoops' and move away
			if(!do_after(user, 10 SECONDS * Wald.toolspeed, src))
				return
			playsound(src, Wald.usesound, 50)
			//half materials returned so you can't get infinte plasteel but enough to patch a hole in a wall I guess
			new /obj/item/stack/material/plasteel(loc, 5)
			qdel(src)
			return

		to_chat(user, span_notice("There is nothing to cut or mend on [src]."))
		return

	if(welded && doorstatus == CABINET_BROKEN && istype(I, repair_material))
		var/obj/item/stack/M = I
		if(M.get_amount() < 2)
			to_chat(user, span_warning("You need at least two sheets to repair the doors."))
			return

		to_chat(user, span_notice("You begin applying materials to repair [src]..."))
		if(do_after(user, 3 SECONDS, src) && doorstatus == CABINET_BROKEN)
			if(M.use(2))
				doorstatus = CABINET_REPAIR
				update_icon()
				to_chat(user, span_notice("You reinforced the doors. They are ready to be welded back together."))
		return

	return tgui_interact(user)

/obj/structure/closet/secure_closet/guncabinet/fancy/emag_act(mob/user)
	if(emagged || !locked)
		return FALSE
	emagged = TRUE
	locked = FALSE
	doorstatus = CABINET_BROKEN
	update_icon()
	playsound(src, 'sound/effects/sparks1.ogg', 50, TRUE)
	to_chat(user, span_warning("You overload the electronic lock on the doors."))
	return TRUE

/obj/structure/closet/secure_closet/guncabinet/fancy/update_icon()
	cut_overlays()

	if(slots)
		for(var/i in 1 to min(slots.len, max_gear_slots))
			var/obj/item/equipitem = slots[i]
			if(!equipitem)
				continue

			var/slot_idx = i - 1
			var/col = slot_idx % slots_per_row
			var/row = (slot_idx - col) / slots_per_row
			if(row >= max_gear_rows)
				break

			// Gun overlays are in the locker file, update the overlay if you add more guns!
			var/mutable_appearance/gun_overlay = mutable_appearance(icon, equipitem.vars["overlay_type"])
			gun_overlay.pixel_x = (col * gear_sprite_spacingx) + gear_sprite_offsetx
			gun_overlay.pixel_y = gear_sprite_offsety - (row * gear_sprite_spacingy)
			add_overlay(gun_overlay)

	// Add door and security overlays
	if(welded)
		var/state_suffix = (doorstatus == CABINET_BROKEN) ? "cut" : "repair"
		add_overlay("[icon_state]_[opened ? "" : "door"][state_suffix]")
	else if(opened)
		add_overlay("[icon_state]_open")
	else
		add_overlay("[icon_state]_door")
		if(emagged)
			add_overlay("[icon_state]_off")
		else
			add_overlay("[icon_state]_[locked ? "locked" : "unlocked"]")

//stops it won't budge! spam because that's annoying.
/obj/structure/closet/secure_closet/guncabinet/fancy/relaymove(mob/user as mob)
	if(user.stat || !isturf(loc))
		return

//so people can open the gui without a gun in hand.
/obj/structure/closet/secure_closet/guncabinet/fancy/click_ctrl_shift(mob/user)
	if(issilicon(user) || isalien(user) || isanimal(user) || !Adjacent(user))
		return
	tgui_interact(user)

/obj/structure/closet/secure_closet/guncabinet/fancy/shotgun
	name = "Shotgun locker"
	icon_state = "shotguncase"

/obj/structure/closet/secure_closet/guncabinet/fancy/shotgun/security
	name = "Security Shotgun locker"
	icon_state = "shotguncase"
	desc = "A high-security cabinet designed to store and display firearms. This one has regular security access."

/obj/structure/closet/secure_closet/guncabinet/fancy/rifle
	name = "Rifle locker"
	icon_state = "riflecase"
	desc = "A strong cabinet used for securing firearms. This one is for long arms such as rifles and shotguns."

/obj/structure/closet/secure_closet/guncabinet/fancy/rifle/security
	name = "Security Rifle locker"
	req_one_access = list(ACCESS_SECURITY, ACCESS_ARMORY)
	desc = "A strong cabinet used for securing firearms. This one is for long arms with regular security access."

/obj/structure/closet/secure_closet/guncabinet/fancy/rifle/wood
	icon_state = "riflefancy"
	repair_material = /obj/item/stack/material/glass/reinforced

/obj/structure/closet/secure_closet/guncabinet/fancy/pistol
	name = "Small Arms locker"
	icon_state = "pistolcase"
	desc = "A strong cabinet used for securing firearms. This one is for hand-held sidearms."
	case_type = GUN_SIDEARM
	repair_material = /obj/item/stack/material/glass/reinforced

/obj/structure/closet/secure_closet/guncabinet/fancy/pistol/security
	name = "Security Small Arms locker"
	desc = "A strong cabinet used for securing firearms. This one is for hand-held sidearms with regular security access."
	req_one_access = list(ACCESS_SECURITY, ACCESS_ARMORY)

/obj/structure/closet/secure_closet/guncabinet/fancy/pistol/wood
	icon_state = "fancypistol"

/* Fancy Armor locker, for storing the sets of riot armor piles I guess! */

/obj/structure/closet/secure_closet/guncabinet/fancy/armor
	name = "Armor Locker"
	icon_state = "armorcase"
	desc = "A strong cabinet used for storing armor sets."
	stored_type = /obj/item/clothing
	// so the gun handling in the base LateInitialize never matches anything
	case_type = null
	// 4 rows of 4 slots each, this just makes it acceptable
	max_gear_slots = 16
	// one row for each class
	max_gear_rows = 4
	row_labels = list("Helmets", "Body Armor", "Arm Guards", "Leg Guards & Boots")
	// The locker_class each row accepts, top to bottom
	var/list/row_classes = list(EQUIP_HEAD, EQUIP_CHEST, EQUIP_ARMS, EQUIP_LEGS)

/obj/structure/closet/secure_closet/guncabinet/fancy/armor/security
	name = "Security Armor Locker"
	desc = "A strong cabinet used for storing armor sets. This one has regular security access"
	req_one_access = list(ACCESS_SECURITY, ACCESS_ARMORY)

/obj/structure/closet/secure_closet/guncabinet/fancy/armor/LateInitialize()
	. = ..()
	for(var/obj/item/clothing/gear in src)
		if(gear in slots)
			continue

		var/placed = FALSE
		for(var/i in 1 to max_gear_slots)
			if(!slots[i] && check_gear(gear, null, i))
				slots[i] = gear
				placed = TRUE
				break

		// no matching row, or the row is full, back out it goes
		if(!placed)
			gear.forceMove(loc)

	// then floor scoop check
	for(var/obj/item/clothing/gear in loc)
		if(gear.density || gear.anchored)
			continue

		for(var/i in 1 to max_gear_slots)
			if(slots[i] || !check_gear(gear, null, i))
				continue
			gear.forceMove(src)
			slots[i] = gear
			break

	update_icon()

//need to typecheck our clothing, duh.
/obj/structure/closet/secure_closet/guncabinet/fancy/armor/check_gear(obj/item/equipitem, mob/user, slot_index)
	if(!slot_index || !istype(equipitem, stored_type) || !("locker_class" in equipitem.vars))
		to_chat(user, span_warning("[src] only holds armor pieces!"))
		return FALSE

	var/row = min(ceil(slot_index / slots_per_row), length(row_classes))
	if(equipitem.vars["locker_class"] != row_classes[row])
		to_chat(user, span_warning("[equipitem] doesn't fit into this part of the rack!"))
		return FALSE
	return TRUE

#undef DEFAULT_RACK_SLOTS
#undef DEFAULT_MAX_ROWS
#undef GUN_SIDEARM
#undef GUN_LONGARM
#undef GUN_HEAVY
#undef EQUIP_HEAD
#undef EQUIP_CHEST
#undef EQUIP_ARMS
#undef EQUIP_LEGS
#undef GUNCABINET_SPACER_X
#undef GUNCABINET_SPACER_Y
#undef CABINET_NORMAL
#undef CABINET_REPAIR
#undef CABINET_BROKEN
