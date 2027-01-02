/obj/item/towel
	name = "towel"
	icon = 'icons/obj/weapons.dmi'
	icon_state = "towel"
	slot_flags = SLOT_HEAD | SLOT_BELT | SLOT_OCLOTHING
	force = 3.0
	w_class = ITEMSIZE_NORMAL
	attack_verb = list("whipped")
	hitsound = 'sound/weapons/towelwhip.ogg'
	desc = "A soft cotton towel."
	drop_sound = 'sound/items/drop/cloth.ogg'
	pickup_sound = 'sound/items/pickup/cloth.ogg'

/obj/item/towel/equipped(M, slot)
	..()
	switch(slot)
		if(slot_head)
			sprite_sheets = SHAREDLIST(list(SPECIES_TESHARI = 'icons/inventory/head/mob_teshari.dmi'))
		if(slot_wear_suit)
			sprite_sheets = SHAREDLIST(list(SPECIES_TESHARI = 'icons/inventory/suit/mob_teshari.dmi'))
		if(slot_belt)
			sprite_sheets = SHAREDLIST(list(SPECIES_TESHARI = 'icons/inventory/belt/mob_teshari.dmi'))

/obj/item/towel/attack_self(mob/living/user)
	. = ..(user)
	if(.)
		return TRUE
	user.visible_message(span_notice("[user] uses [src] to towel themselves off."))
	playsound(src, 'sound/weapons/towelwipe.ogg', 25, 1)
	if(user.fire_stacks > 0)
		user.adjust_fire_stacks(-1.5)

/obj/item/towel/random/Initialize(mapload)
	. = ..()
	color = get_random_colour()
