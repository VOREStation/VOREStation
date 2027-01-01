/datum/belly_data/basic/succlet
	name = "Stummy"
	desc = "It's a star shaped stomach. A stummy, if you will. It's warm and soft, not unlike plush, but it's tight!"
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_NUMBING
	digest_mode = DM_SELECT
	item_digest_mode = IM_DIGEST
	digest_brute = 0
	digest_burn = 0
	digest_oxy = 12
	digestchance = 0
	escapechance = 35
	selective_preference = DM_ABSORB

/datum/belly_data/basic/succlet/New(mob/owner)
	return
