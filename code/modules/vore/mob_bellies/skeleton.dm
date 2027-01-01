/datum/belly_data/basic/skeleton
	desc = "You're not sure quite how, but you've found your way inside of the skeleton's stomach! It's cramped and cold and sounds heavily of xylophones!"
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_JAMSENSORS
	digest_mode = DM_DRAIN
	item_digest_mode = IM_DIGEST
	digest_brute = 0.5
	digest_burn = 0.5
	digestchance = 10
	escapechance = 25
	contaminates = TRUE
	contamination_flavor = "Wet"
	contamination_color = "grey"

/datum/belly_data/basic/skeleton/New(mob/owner)
	return
