/datum/decl/hierarchy/outfit/job/centcom_officer
	name = OUTFIT_JOB_NAME("CentCom Officer")
	uniform = /obj/item/clothing/under/rank/centcom
	gloves = /obj/item/clothing/gloves/white
	shoes = /obj/item/clothing/shoes/laceup
	head = /obj/item/clothing/head/beret/centcom/officer
	glasses = /obj/item/clothing/glasses/omnihud/all
	id_type = /obj/item/card/id/centcom
	pda_type = /obj/item/pda/centcom
	flags = OUTFIT_EXTENDED_SURVIVAL|OUTFIT_COMPREHENSIVE_SURVIVAL

	headset = /obj/item/radio/headset/centcom
	headset_alt = /obj/item/radio/headset/centcom
	headset_earbud = /obj/item/radio/headset/centcom

/datum/decl/hierarchy/outfit/job/emergency_responder
	name = OUTFIT_JOB_NAME("Emergency Responder")
	uniform = /obj/item/clothing/under/ert
	shoes = /obj/item/clothing/shoes/boots/swat
	gloves = /obj/item/clothing/gloves/swat
	glasses = /obj/item/clothing/glasses/sunglasses
	back = /obj/item/storage/backpack/satchel
	id_type = /obj/item/card/id/centcom/ert
	pda_type = /obj/item/pda/centcom
	flags = OUTFIT_EXTENDED_SURVIVAL|OUTFIT_COMPREHENSIVE_SURVIVAL

	headset = /obj/item/radio/headset/ert
	headset_alt = /obj/item/radio/headset/ert
	headset_earbud = /obj/item/radio/headset/ert

/datum/decl/hierarchy/outfit/job/emergency_responder/post_equip(mob/living/carbon/human/H)
	..()
	GLOB.ert.add_antagonist(H.mind)

/datum/decl/hierarchy/outfit/job/clown
	name = OUTFIT_JOB_NAME(JOB_CLOWN)
	uniform = /obj/item/clothing/under/rank/clown
	back = /obj/item/storage/backpack/clown
	shoes = /obj/item/clothing/shoes/clown_shoes
	mask = /obj/item/clothing/mask/gas/clown_hat
	backpack_contents = list(/obj/item/stamp/clown = 1, /obj/item/bikehorn = 1)
	id_type = /obj/item/card/id/civilian/clown
	pda_type = /obj/item/pda/clown
	flags = NONE

/datum/decl/hierarchy/outfit/job/mime
	name = OUTFIT_JOB_NAME(JOB_MIME)
	uniform = /obj/item/clothing/under/mime
	shoes = /obj/item/clothing/shoes/mime
	head = /obj/item/clothing/head/soft/mime
	mask = /obj/item/clothing/mask/gas/mime
	backpack_contents = list(
		/obj/item/reagent_containers/food/drinks/bottle/bottleofnothing = 1,
		/obj/item/stamp/mime = 1)
		// /obj/item/spellbook/oneuse/mime/mimery = 1) //Disabled on Virgo - No magic
	id_type = /obj/item/card/id/civilian/mime
	pda_type = /obj/item/pda/mime
	l_hand = /obj/item/storage/backpack/mime

/datum/decl/hierarchy/outfit/job/mime/post_equip(mob/living/carbon/human/H)
	..()
	if(H.backbag == 1)
		H.equip_to_slot_or_del(new /obj/item/pen/crayon/mime(H), slot_l_hand)

/datum/decl/hierarchy/outfit/job/prisoner
	name = OUTFIT_JOB_NAME(JOB_PRISONER)
	uniform = /obj/item/clothing/under/color/prison
	shoes = /obj/item/clothing/shoes/orange
	id_type = /obj/item/card/id/civilian/prisoner
	pda_type = /obj/item/pda //Not sure they should have a PDA at all, but... We can remove it if it proves to be a bad idea.
	back = NULL //No backpacks for you!

/datum/decl/hierarchy/outfit/job/prisoner/post_equip(mob/living/carbon/human/H)
	..()
