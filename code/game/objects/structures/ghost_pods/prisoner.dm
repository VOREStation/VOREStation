// Mostly copied off human and unified ghost hole, at least at the start.

// Ghost Activated.

/obj/structure/ghost_pod/ghost_activated/prison
	name = "prison cryopod"
	desc = "A cryopod allowing for suspended animation of prisoners. It is linked to a large, heavily armored storage in the walls. A cheap placard states : Time Spent in Suspended Animation may or may not count towards the duration of your sentence."
	icon = 'icons/obj/Cryogenic2.dmi'
	icon_state = "sleeper_1"
	icon_state_opened = "sleeper_0"
	density = FALSE
	ghost_query_type = /datum/ghost_query/prisoner
	anchored = TRUE

	var/occupant_type = "prisoner"

	// var/make_antag = MODE_STOWAWAY I'd like to have an antag option, like revolt or escapee, but for now, commented out.

	var/start_injured = FALSE

	var/list/clothing_possibilities

/obj/structure/ghost_pod/ghost_activated/prison/Initialize(mapload)
	. = ..()

	handle_clothing_setup()

/obj/structure/ghost_pod/ghost_activated/prison/proc/handle_clothing_setup()
	clothing_possibilities = list()

	clothing_possibilities |= /obj/item/clothing/under/color/prison
	clothing_possibilities |= /obj/item/clothing/shoes/orange
	clothing_possibilities |= /obj/item/radio/headset

/obj/structure/ghost_pod/ghost_activated/prison/create_occupant(mob/M)
	..()

	var/picked_ckey = M.ckey
	var/picked_slot = M.client.prefs.default_slot
	GLOB.active_ghost_pods -= src

	var/mob/living/carbon/human/new_character = new(src.loc)
	if(!new_character)
		to_chat(M, span_warning("Something went wrong and spawning failed. Please check your character slot doesn't have any obvious errors, then either try again or send an adminhelp!"))
		reset_ghostpod()
		return
	log_and_message_admins("successfully used a prisoner ghost pod to spawn in as their loaded character.", M)

	M.client.prefs.copy_to(new_character)
	new_character.dna.ResetUIFrom(new_character)
	new_character.sync_organ_dna()
	new_character.sync_addictions()
	new_character.key = M.key
	new_character.mind.loaded_from_ckey = picked_ckey
	new_character.mind.loaded_from_slot = picked_slot

	SSjob.equip_rank(new_character, JOB_PRISONER, 1, 1)

	for(var/lang in new_character.client.prefs.alternate_languages)
		var/datum/language/chosen_language = GLOB.all_languages[lang]
		if(chosen_language)
			if(is_lang_whitelisted(M, chosen_language) || (new_character.species && (chosen_language.name in new_character.species.secondary_langs)))
				new_character.add_language(lang)

	SEND_SIGNAL(new_character, COMSIG_HUMAN_DNA_FINALIZED)

	new_character.regenerate_icons()

	new_character.update_transform()

	to_chat(M, span_notice("You are a [occupant_type]!"))
	// if(make_antag)
	// 	to_chat(M, span_warning("Your intent may not be completely beneficial."))
	visible_message(span_warning("As \the [src] opens, the pipes on \the [src] surge, before it grows dark."))
	log_and_message_admins("successfully opened \a [src] and became a [occupant_type].")

	var/list/uniform_options
	var/list/shoe_options
	var/list/head_options
	var/list/headset_options

	if(clothing_possibilities && clothing_possibilities.len)
		for(var/path in clothing_possibilities)
			if(ispath(path, /obj/item/clothing/under))
				if(!uniform_options)
					uniform_options = list()
				uniform_options |= path
			if(ispath(path, /obj/item/clothing/shoes))
				if(!shoe_options)
					shoe_options = list()
				shoe_options |= path
			if(ispath(path, /obj/item/radio/headset))
				if(!headset_options)
					headset_options = list()
				headset_options |= path

	if(uniform_options && uniform_options.len)
		var/newpath = pick(uniform_options)
		var/obj/item/clothing/C = new newpath(new_character)
		new_character.equip_to_appropriate_slot(C)

	if(shoe_options && shoe_options.len)
		var/newpath = pick(shoe_options)
		var/obj/item/clothing/C = new newpath(new_character)
		new_character.equip_to_appropriate_slot(C)

	if(headset_options && headset_options.len)
		var/newpath = pick(headset_options)
		var/obj/item/C = new newpath(new_character)
		new_character.equip_to_appropriate_slot(C)

	var/newname = tgui_input_text(new_character, "Your mind feels foggy, and you recall your name might be [new_character.real_name]. Would you like to change your name?", "Name change", null, MAX_NAME_LEN)
	if (newname)
		new_character.real_name = newname

	icon_state = icon_state_opened

	// if(make_antag)
	// 	var/datum/antagonist/antag = SSantag_job.all_antag_types[make_antag]
	// 	if(antag)
	// 		if(antag.add_antagonist(new_character.mind, 1, 1, 0, 1, 1))
	// 			log_admin("\The [src] made [key_name(src)] into a [antag.role_text].")

	if(start_injured) // Done 3 different times to disperse damage.
		new_character.adjustBruteLoss(rand(1,20))
		new_character.adjustBruteLoss(rand(1,20))
		new_character.adjustBruteLoss(rand(1,20))


	visible_message(span_alert("\The [src] [pick("hisses", "clangs")] before releasing \the [new_character]!"))

	qdel(src)
