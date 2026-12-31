GLOBAL_LIST_INIT(vore_words_goo, list("muck","goo","sludge","slime","mire","ectoplasm","quagmire","glop","jelly","ooze","slush","mush","quicksand"))//%goo
GLOBAL_LIST_INIT(vore_words_hbellynoises, list("gurgle","gloorp","squelch","gloosh","squish","groan","grrrrrrn","sloooooOrp","slooosh","grrrbles","worbles"))//%happybelly
GLOBAL_LIST_INIT(vore_words_fat, list("love handles","fat","pudge","plumpness","squish","chunk","meat","softness","blubber","flab","paunch","hip dip","mass","dough","chub","marshmellowy goodness","girth","fluff","thickness","jello","adipose "))//%fat
GLOBAL_LIST_INIT(vore_words_grip, list("grip","grasp","clutch","hold"))//%grip
GLOBAL_LIST_INIT(vore_words_cozyholdingwords, list("soft","cozy","comfortable","gentle","snug","safe","restful","snuggly","intimate","secure"))//%cozy
GLOBAL_LIST_INIT(vore_words_angry, list("hated","unsafe","angry"))//%angry
GLOBAL_LIST_INIT(vore_words_acid, list("acid","burbling goo","angry slop","chime","devouring liquid","slop","liquid","goo","mush","boiling liquid","hot oil"))//%acid
GLOBAL_LIST_INIT(vore_words_snackname, list("snack","lunch","meat","calories","food","meal","dinner","chow","future pudge","fuel"))//%snack
GLOBAL_LIST_INIT(vore_words_hot, list("sweltering","hot","boiling","sizzling","burning","steaming","firey"))//%hot
GLOBAL_LIST_INIT(vore_words_snake, list("snake","serpent","reptilian","noodle","snek","noperope","throattube","armless mouth"))//%snake

/// Replaces a bunch of format strings with relevant messages.
/// `prey` may be a string or a specific prey ref.
/obj/belly/proc/belly_format_string(message, prey, use_absorbed_count = FALSE, item = null, dest = null, use_first_only = FALSE)
	if(islist(message))
		if(!LAZYLEN(message))
			. = ""
		else
			. = "[pick(message)]"
	else
		. = "[message]"

	. = replacetext(., "%belly", get_belly_name())
	. = replacetext(., "%pred", owner)
	. = replacetext(., "%prey", prey)

	var/total_prey_count = 0
	var/all_object_and_prey_count = LAZYLEN(contents)
	var/ghost_count = 0
	var/absorbed_count = 0
	for(var/mob/M in contents)
		total_prey_count++

		if(isobserver(M))
			all_object_and_prey_count--
			ghost_count++

		if(isliving(M))
			var/mob/living/L = M
			if(L.absorbed)
				absorbed_count++

	. = replacetext(., "%countpreytotal", total_prey_count)
	. = replacetext(., "%countpreyabsorbed", absorbed_count)
	. = replacetext(., "%countprey", use_absorbed_count ? absorbed_count : total_prey_count)
	. = replacetext(., "%countghosts", ghost_count)
	. = replacetext(., "%count", all_object_and_prey_count)
	. = replacetext(., "%digestedprey", digested_prey_count)

	if(!isnull(item))
		. = replacetext(., "%item", item)
	if(!isnull(dest))
		. = replacetext(., "%dest", dest)

	// Belly messages
	. = replacetext(., "%goo", use_first_only ? GLOB.vore_words_goo[1] : pick(GLOB.vore_words_goo))
	. = replacetext(., "%happybelly", use_first_only ? GLOB.vore_words_hbellynoises[1] : pick(GLOB.vore_words_hbellynoises))
	. = replacetext(., "%fat", use_first_only ? GLOB.vore_words_fat[1] : pick(GLOB.vore_words_fat))
	. = replacetext(., "%grip", use_first_only ? GLOB.vore_words_grip[1] : pick(GLOB.vore_words_grip))
	. = replacetext(., "%cozy", use_first_only ? GLOB.vore_words_cozyholdingwords[1] : pick(GLOB.vore_words_cozyholdingwords))
	. = replacetext(., "%angry", use_first_only ? GLOB.vore_words_angry[1] : pick(GLOB.vore_words_angry))
	. = replacetext(., "%acid", use_first_only ? GLOB.vore_words_acid[1] : pick(GLOB.vore_words_acid))
	. = replacetext(., "%snack", use_first_only ? GLOB.vore_words_snackname[1] : pick(GLOB.vore_words_snackname))
	. = replacetext(., "%hot", use_first_only ? GLOB.vore_words_hot[1] : pick(GLOB.vore_words_hot))
	. = replacetext(., "%snake", use_first_only ? GLOB.vore_words_snake[1] : pick(GLOB.vore_words_snake))
	if(!.)
		. = "No message set for this action. Please inform your pred to fix this."

// Get the line that should show up in Examine message if the owner of this belly
// is examined.   By making this a proc, we not only take advantage of polymorphism,
// but can easily make the message vary based on how many people are inside, etc.
// Returns a string which shoul be appended to the Examine output.
/obj/belly/proc/get_examine_msg()
	if(!(LAZYLEN(contents)) || !(LAZYLEN(belly_data.examine_messages)))
		return ""

	var/raw_message = pick(belly_data.examine_messages)
	var/total_bulge = 0

	var/list/vore_contents = list()
	for(var/G in contents)
		if(!isobserver(G))
			vore_contents += G //Exclude any ghosts from %prey

	for(var/mob/living/P in contents)
		if(!P.absorbed) //This is required first, in case there's a person absorbed and not absorbed in a stomach.
			total_bulge += P.size_multiplier

	if(total_bulge < belly_data.bulge_size || belly_data.bulge_size == 0)
		return ""

	return(span_red(span_italics("[belly_format_string(raw_message, english_list(vore_contents))]")))

/obj/belly/proc/get_examine_msg_absorbed()
	if(!(LAZYLEN(contents)) || !(LAZYLEN(belly_data.examine_messages_absorbed)) || !belly_data.display_absorbed_examine)
		return ""

	var/raw_message = pick(belly_data.examine_messages_absorbed)

	var/absorbed_count = 0
	var/list/absorbed_victims = list()
	for(var/mob/living/L in contents)
		if(L.absorbed)
			absorbed_victims += L
			absorbed_count++

	if(!absorbed_count)
		return ""

	return(span_red(span_italics("[belly_format_string(raw_message, english_list(absorbed_victims), use_absorbed_count = TRUE)]")))

// The next function gets the messages set on the belly, in human-readable format.
// This is useful in customization boxes and such. The delimiter right now is \n\n so
// in message boxes, this looks nice and is easily delimited.
/obj/belly/proc/get_messages(type, delim = "\n\n")
	VB_MESSAGE_SANITY(type)

	var/list/raw_messages
	switch(type)
		if(STRUGGLE_OUTSIDE)
			raw_messages = belly_data.struggle_messages_outside
		if(STRUGGLE_INSIDE)
			raw_messages = belly_data.struggle_messages_inside
		if(ABSORBED_STRUGGLE_OUSIDE)
			raw_messages = belly_data.absorbed_struggle_messages_outside
		if(ABSORBED_STRUGGLE_INSIDE)
			raw_messages = belly_data.absorbed_struggle_messages_inside
		if(ESCAPE_ATTEMPT_OWNER)
			raw_messages = belly_data.escape_attempt_messages_owner
		if(ESCAPE_ATTEMPT_PREY)
			raw_messages = belly_data.escape_attempt_messages_prey
		if(ESCAPE_OWNER)
			raw_messages = belly_data.escape_messages_owner
		if(ESCAPE_PREY)
			raw_messages = belly_data.escape_messages_prey
		if(ESCAPE_OUTSIDE)
			raw_messages = belly_data.escape_messages_outside
		if(ESCAPE_ITEM_OWNER)
			raw_messages = belly_data.escape_item_messages_owner
		if(ESCAPE_ITEM_PREY)
			raw_messages = belly_data.escape_item_messages_prey
		if(ESCAPE_ITEM_OUTSIDE)
			raw_messages = belly_data.escape_item_messages_outside
		if(ESCAPE_FAIL_OWNER)
			raw_messages = belly_data.escape_fail_messages_owner
		if(ESCAPE_FAIL_PREY)
			raw_messages = belly_data.escape_fail_messages_prey
		if(ABSORBED_ESCAPE_ATTEMPT_OWNER)
			raw_messages = belly_data.escape_attempt_absorbed_messages_owner
		if(ABSORBED_ESCAPE_ATTEMPT_PREY)
			raw_messages = belly_data.escape_attempt_absorbed_messages_prey
		if(ABSORBED_ESCAPE_OWNER)
			raw_messages = belly_data.escape_absorbed_messages_owner
		if(ABSORBED_ESCAPE_PREY)
			raw_messages = belly_data.escape_absorbed_messages_prey
		if(ABSORBED_ESCAPE_OUTSIDE)
			raw_messages = belly_data.escape_absorbed_messages_outside
		if(ABSORBED_ESCAPE_FAIL_OWNER)
			raw_messages = belly_data.escape_fail_absorbed_messages_owner
		if(ABSORBED_ESCAPE_FAIL_PREY)
			raw_messages = belly_data.escape_fail_absorbed_messages_prey
		if(PRIMARY_TRANSFER_OWNER)
			raw_messages = belly_data.primary_transfer_messages_owner
		if(PRIMARY_TRANSFER_PREY)
			raw_messages = belly_data.primary_transfer_messages_prey
		if(SECONDARY_TRANSFER_OWNER)
			raw_messages = belly_data.secondary_transfer_messages_owner
		if(SECONDARY_TRANSFER_PREY)
			raw_messages = belly_data.secondary_transfer_messages_prey
		if(PRIMARY_AUTO_TRANSFER_OWNER)
			raw_messages = belly_data.primary_autotransfer_messages_owner
		if(PRIMARY_AUTO_TRANSFER_PREY)
			raw_messages = belly_data.primary_autotransfer_messages_prey
		if(SECONDARY_AUTO_TRANSFER_OWNER)
			raw_messages = belly_data.secondary_autotransfer_messages_owner
		if(SECONDARY_AUTO_TRANSFER_PREY)
			raw_messages = belly_data.secondary_autotransfer_messages_prey
		if(DIGEST_CHANCE_OWNER)
			raw_messages = belly_data.digest_chance_messages_owner
		if(DIGEST_CHANCE_PREY)
			raw_messages = belly_data.digest_chance_messages_prey
		if(ABSORB_CHANCE_OWNER)
			raw_messages = belly_data.absorb_chance_messages_owner
		if(ABSORB_CHANCE_PREY)
			raw_messages = belly_data.absorb_chance_messages_prey
		if(DIGEST_OWNER)
			raw_messages = belly_data.digest_messages_owner
		if(DIGEST_PREY)
			raw_messages = belly_data.digest_messages_prey
		if(EXAMINES)
			raw_messages = belly_data.examine_messages
		if(EXAMINES_ABSORBED)
			raw_messages = belly_data.examine_messages_absorbed
		if(ABSORB_OWNER)
			raw_messages = belly_data.absorb_messages_owner
		if(ABSORB_PREY)
			raw_messages = belly_data.absorb_messages_prey
		if(UNABSORBS_OWNER)
			raw_messages = belly_data.unabsorb_messages_owner
		if(UNABSORBS_PREY)
			raw_messages = belly_data.unabsorb_messages_prey
		if(BELLY_MODE_DIGEST)
			raw_messages = belly_data.emote_lists[DM_DIGEST]
		if(BELLY_MODE_HOLD)
			raw_messages = belly_data.emote_lists[DM_HOLD]
		if(BELLY_MODE_HOLD_ABSORB)
			raw_messages = belly_data.emote_lists[DM_HOLD_ABSORBED]
		if(BELLY_MODE_ABSORB)
			raw_messages = belly_data.emote_lists[DM_ABSORB]
		if(BELLY_MODE_HEAL)
			raw_messages = belly_data.emote_lists[DM_HEAL]
		if(BELLY_MODE_DRAIN)
			raw_messages = belly_data.emote_lists[DM_DRAIN]
		if(BELLY_MODE_STEAL)
			raw_messages = belly_data.emote_lists[DM_SIZE_STEAL]
		if(BELLY_MODE_EGG)
			raw_messages = belly_data.emote_lists[DM_EGG]
		if(BELLY_MODE_SHRINK)
			raw_messages = belly_data.emote_lists[DM_SHRINK]
		if(BELLY_MODE_GROW)
			raw_messages = belly_data.emote_lists[DM_GROW]
		if(BELLY_MODE_UNABSORB)
			raw_messages = belly_data.emote_lists[DM_UNABSORB]
		if(BELLY_TRASH_EATER_IN)
			raw_messages = belly_data.trash_eater_in
		if(BELLY_TRASH_EATER_OUT)
			raw_messages = belly_data.trash_eater_out
		if(BELLY_LIQUID_MESSAGE1)
			raw_messages = belly_data.fullness1_messages
		if(BELLY_LIQUID_MESSAGE2)
			raw_messages = belly_data.fullness2_messages
		if(BELLY_LIQUID_MESSAGE3)
			raw_messages = belly_data.fullness3_messages
		if(BELLY_LIQUID_MESSAGE4)
			raw_messages = belly_data.fullness4_messages
		if(BELLY_LIQUID_MESSAGE5)
			raw_messages = belly_data.fullness5_messages

	var/messages = null
	if(raw_messages)
		messages = raw_messages.Join(delim)
	return messages

// The next function sets the messages on the belly, from human-readable var
// replacement strings and linebreaks as delimiters (two \n\n by default).
// They also sanitize the messages.
// Give them a limit for each type...
/obj/belly/proc/set_messages(raw_text, type, delim = "\n\n", limit)
	if(!limit)
		CRASH("[src] set message called without limit!")
	VB_MESSAGE_SANITY(type)

	var/list/raw_list

	if(islist(raw_text))
		raw_list = raw_text
	else if(findtext(raw_text, delim))
		raw_list = splittext(raw_text, delim)
	else
		raw_list = list(raw_text)

	for(var/i = 1, i <= LAZYLEN(raw_list), i++)
		raw_list[i] = html_encode(raw_list[i])
		if(!length(raw_list[i]))
			raw_list.Cut(i, i + 1)
			i--

	if(LAZYLEN(raw_list) > 10)
		raw_list.Cut(11)
		log_admin("[owner] tried to set [lowertext(name)] with 11+ messages")

	var/realIndex = 0
	for(var/i = 1, i <= LAZYLEN(raw_list), i++)
		realIndex++
		raw_list[i] = readd_quotes(raw_list[i])
		//Also fix % sign for var replacement
		raw_list[i] = replacetext(raw_list[i],"&#37;","%")
		if(length(raw_list[i]) > limit || length(raw_list[i]) < 10)
			to_chat(owner, span_warning("One of the message for [lowertext(name)] exceeded the limit of [limit] characters or has been below the lower limit of 10 characters and has been removed. Actual length: [length(raw_list[i])]"))
			//Reflect message to the player so that they don't just lose it
			to_chat(owner, span_warning("Message [realIndex]: [raw_list[i]]"))
			log_admin("[owner] tried to set [lowertext(name)] [type] message with >[limit] or <10 characters")
			raw_list.Cut(i, i + 1)
			i--

	var/final_length = LAZYLEN(raw_list)
	if(!final_length && !(type in OPTIONAL_BELLY_MESSSAGES))
		to_chat(owner, span_warning("At least one message needs to be set for: [type]"))
		return

	ASSERT(final_length <= 10) //Sanity

	switch(type)
		if(STRUGGLE_OUTSIDE)
			belly_data.struggle_messages_outside = raw_list
		if(STRUGGLE_INSIDE)
			belly_data.struggle_messages_inside = raw_list
		if(ABSORBED_STRUGGLE_OUSIDE)
			belly_data.absorbed_struggle_messages_outside = raw_list
		if(ABSORBED_STRUGGLE_INSIDE)
			belly_data.absorbed_struggle_messages_inside = raw_list
		if(ESCAPE_ATTEMPT_OWNER)
			belly_data.escape_attempt_messages_owner = raw_list
		if(ESCAPE_ATTEMPT_PREY)
			belly_data.escape_attempt_messages_prey = raw_list
		if(ESCAPE_OWNER)
			belly_data.escape_messages_owner = raw_list
		if(ESCAPE_PREY)
			belly_data.escape_messages_prey = raw_list
		if(ESCAPE_OUTSIDE)
			belly_data.escape_messages_outside = raw_list
		if(ESCAPE_ITEM_OWNER)
			belly_data.escape_item_messages_owner = raw_list
		if(ESCAPE_ITEM_PREY)
			belly_data.escape_item_messages_prey = raw_list
		if(ESCAPE_ITEM_OUTSIDE)
			belly_data.escape_item_messages_outside = raw_list
		if(ESCAPE_FAIL_OWNER)
			belly_data.escape_fail_messages_owner = raw_list
		if(ESCAPE_FAIL_PREY)
			belly_data.escape_fail_messages_prey = raw_list
		if(ABSORBED_ESCAPE_ATTEMPT_OWNER)
			belly_data.escape_attempt_absorbed_messages_owner = raw_list
		if(ABSORBED_ESCAPE_ATTEMPT_PREY)
			belly_data.escape_attempt_absorbed_messages_prey = raw_list
		if(ABSORBED_ESCAPE_OWNER)
			belly_data.escape_absorbed_messages_owner = raw_list
		if(ABSORBED_ESCAPE_PREY)
			belly_data.escape_absorbed_messages_prey = raw_list
		if(ABSORBED_ESCAPE_OUTSIDE)
			belly_data.escape_absorbed_messages_outside = raw_list
		if(ABSORBED_ESCAPE_FAIL_OWNER)
			belly_data.escape_fail_absorbed_messages_owner = raw_list
		if(ABSORBED_ESCAPE_FAIL_PREY)
			belly_data.escape_fail_absorbed_messages_prey = raw_list
		if(PRIMARY_TRANSFER_OWNER)
			belly_data.primary_transfer_messages_owner = raw_list
		if(PRIMARY_TRANSFER_PREY)
			belly_data.primary_transfer_messages_prey = raw_list
		if(SECONDARY_TRANSFER_OWNER)
			belly_data.secondary_transfer_messages_owner = raw_list
		if(SECONDARY_TRANSFER_PREY)
			belly_data.secondary_transfer_messages_prey = raw_list
		if(PRIMARY_AUTO_TRANSFER_OWNER)
			belly_data.primary_autotransfer_messages_owner = raw_list
		if(PRIMARY_AUTO_TRANSFER_PREY)
			belly_data.primary_autotransfer_messages_prey = raw_list
		if(SECONDARY_AUTO_TRANSFER_OWNER)
			belly_data.secondary_autotransfer_messages_owner = raw_list
		if(SECONDARY_AUTO_TRANSFER_PREY)
			belly_data.secondary_autotransfer_messages_prey = raw_list
		if(DIGEST_CHANCE_OWNER)
			belly_data.digest_chance_messages_owner = raw_list
		if(DIGEST_CHANCE_PREY)
			belly_data.digest_chance_messages_prey = raw_list
		if(ABSORB_CHANCE_OWNER)
			belly_data.absorb_chance_messages_owner = raw_list
		if(ABSORB_CHANCE_PREY)
			belly_data.absorb_chance_messages_prey = raw_list
		if(DIGEST_OWNER)
			belly_data.digest_messages_owner = raw_list
		if(DIGEST_PREY)
			belly_data.digest_messages_prey = raw_list
		if(ABSORB_OWNER)
			belly_data.absorb_messages_owner = raw_list
		if(ABSORB_PREY)
			belly_data.absorb_messages_prey = raw_list
		if(UNABSORBS_OWNER)
			belly_data.unabsorb_messages_owner = raw_list
		if(UNABSORBS_PREY)
			belly_data.unabsorb_messages_prey = raw_list
		if(EXAMINES)
			belly_data.examine_messages = raw_list
		if(EXAMINES_ABSORBED)
			belly_data.examine_messages_absorbed = raw_list
		if(BELLY_MODE_DIGEST)
			belly_data.emote_lists[DM_DIGEST] = raw_list
		if(BELLY_MODE_HOLD)
			belly_data.emote_lists[DM_HOLD] = raw_list
		if(BELLY_MODE_HOLD_ABSORB)
			belly_data.emote_lists[DM_HOLD_ABSORBED] = raw_list
		if(BELLY_MODE_ABSORB)
			belly_data.emote_lists[DM_ABSORB] = raw_list
		if(BELLY_MODE_HEAL)
			belly_data.emote_lists[DM_HEAL] = raw_list
		if(BELLY_MODE_DRAIN)
			belly_data.emote_lists[DM_DRAIN] = raw_list
		if(BELLY_MODE_STEAL)
			belly_data.emote_lists[DM_SIZE_STEAL] = raw_list
		if(BELLY_MODE_EGG)
			belly_data.emote_lists[DM_EGG] = raw_list
		if(BELLY_MODE_SHRINK)
			belly_data.emote_lists[DM_SHRINK] = raw_list
		if(BELLY_MODE_GROW)
			belly_data.emote_lists[DM_GROW] = raw_list
		if(BELLY_MODE_UNABSORB)
			belly_data.emote_lists[DM_UNABSORB] = raw_list
		if(BELLY_TRASH_EATER_IN)
			belly_data.trash_eater_in = raw_list
		if(BELLY_TRASH_EATER_OUT)
			belly_data.trash_eater_out = raw_list
		if(BELLY_LIQUID_MESSAGE1)
			belly_data.fullness1_messages = raw_list
		if(BELLY_LIQUID_MESSAGE2)
			belly_data.fullness2_messages = raw_list
		if(BELLY_LIQUID_MESSAGE3)
			belly_data.fullness3_messages = raw_list
		if(BELLY_LIQUID_MESSAGE4)
			belly_data.fullness4_messages = raw_list
		if(BELLY_LIQUID_MESSAGE5)
			belly_data.fullness5_messages = raw_list
