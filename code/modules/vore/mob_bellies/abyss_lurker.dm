/datum/belly_data/basic/abyss_lurker
	name = "Interior"
	desc = "It's hot and overwhelmingly tight! The interior of the pale creature groans with the effort of squeezing you. Everything is hot and churning and eager to grind and smother you in thick fluids. The weight of the creature's body pressing in at you makes it hard to move at all, while you are squeezed to the very core of the creature! There seems almost not to even be an organ for this so much as the creature has folded around you, trying to incorporate your matter into its body with vigor!"
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_NUMBING
	digest_mode = DM_SELECT
	item_digest_mode = DM_DIGEST
	digest_brute = 3
	digest_burn = 2
	digestchance = 0

/datum/belly_data/basic/abyss_lurker/New(mob/owner)
	return
