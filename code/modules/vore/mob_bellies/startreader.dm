/datum/belly_data/basic/startreader
	name = "Gastric sac"
	desc = "It's cramped and hot! You're forced into a small ball as your shape is squeezed into the slick, wet chamber. Despite being swallowed into the creature, you find that you actually stretch out of the top a ways, and can JUST BARELY wiggle around..."
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_JAMSENSORS
	digest_mode = DM_DRAIN
	item_digest_mode = IM_DIGEST
	digest_brute = 0.5
	digest_burn = 0.5
	digestchance = 10
	escapechance = 15
	contaminates = TRUE
	contamination_flavor = "Wet"
	contamination_color = "grey"

/datum/belly_data/basic/startreader/New(mob/owner)
	return
