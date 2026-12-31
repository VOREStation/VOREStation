/datum/belly_data/basic/vampire
	desc = "Having been rapidly gulped up by the vampire, you find yourself tightly contained with a set of groaning, wrinkled walls. It seems that the beast has decided against draining your lifeforce through you blood, and instead taking a more direct approach as it saps your strength from all around you. Your attacker seems content to just take that essence for now, but it is a gut afterall and struggling may set it off."
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_DRAIN
	belly_fullscreen = "VBO_fleshs"
	digest_brute = 3
	digest_burn = 0
	digest_oxy = 1
	digestchance = 25
	escapechance = 10
	selective_preference = DM_DRAIN

/datum/belly_data/basic/vampire/New(mob/owner)
	return
