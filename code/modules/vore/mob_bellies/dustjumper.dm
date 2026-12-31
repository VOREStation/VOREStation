/datum/belly_data/basic/dustjumper
	desc = "You've been packed into the impossibly tight stomach of the dust jumper!!! The broiling heat seeps into you while the walls churn in powerfully, forcing you to curl up in the darkness."
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_NUMBING
	digest_mode = DM_DRAIN
	item_digest_mode = IM_DIGEST
	digest_brute = 0.5
	digest_burn = 0.5
	digestchance = 10
	escapechance = 25
	contaminates = TRUE
	contamination_flavor = "Wet"
	contamination_color = "grey"

/datum/belly_data/basic/dustjumper/New(mob/owner)
	return
