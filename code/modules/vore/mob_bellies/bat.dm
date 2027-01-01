/datum/belly_data/basic/bat
	desc = "The giant bat has managed to swallow you alive, which is particularly impressive given that it's still a rather small creature. It's belly bulges out as you're squeezed into the oppressively tight stomach, and it lands to manage the weight, wings curling over your form beneath. The body groans under your strain, burbling and growling as it gets to work on it's feed. However, at least for now, it seems to do you no physical harm. Instead, the damp walls that squelch across your body try to leech out your energy through some less direct means."
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_DRAIN // They just want to drain you!
	belly_fullscreen = "VBO_fleshs"
	digest_brute = 2
	digest_burn = 2
	digest_oxy = 1
	digestchance = 25 // But don't you dare try to escape...
	escapechance = 15
	selective_preference = DM_DRAIN

/datum/belly_data/basic/bat/New(mob/owner)
	return
