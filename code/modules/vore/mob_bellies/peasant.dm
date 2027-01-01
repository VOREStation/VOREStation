/datum/belly_data/basic/peasant
	desc = "You've somehow managed to get yourself eaten by one of the local peasants. After jamming you down into their stomach, you find yourself cramped up tight in a space that clearly shouldn't be able to accept you. They let out a relieved sigh as they heft around their new found weight, giving it a hearty pat, clearly content to get a good meal for once. The world around you groans and grumbles, but the gut is far from harmful to you right now, even as the walls clench down on your body."
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_HOLD
	belly_fullscreen = "VBO_fleshs"
	digest_brute = 1
	digest_burn = 1
	digestchance = 25 // But don't you dare try to escape...
	escapechance = 15
	selective_preference = DM_HOLD

/datum/belly_data/basic/peasant/New(mob/owner)
	return
