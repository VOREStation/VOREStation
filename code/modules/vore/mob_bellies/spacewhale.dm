/datum/belly_data/basic/spacewhale
	desc = "It's warm and wet, makes sense, considering it's inside of a space whale. You should take a moment to reflect upon how you got here, and how you might avoid situations like this in the future, while this whale attempts to mercilessly destroy you through various gastric processes."
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_NUMBING
	item_digest_mode = IM_DIGEST
	digest_brute = 50
	digest_burn = 50
	escapechance = 0
	contaminates = TRUE
	contamination_flavor = "Wet"
	contamination_color = "grey"

/datum/belly_data/basic/spacewhale/New(mob/owner)
	return
