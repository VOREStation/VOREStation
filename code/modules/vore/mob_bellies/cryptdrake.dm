/datum/belly_data/basic/cryptdrake
	desc = "The enormous beast snaps it's boney jaws around your form, effortlessly lifting you from the ground. Throwing it's head backwards, your body is tossed up momentarily as the maw parts wider, only for you to descend rapidly moments later. You're caught in the creature's throat for a moment, contracting dark purple flesh holding tightly onto you, there's no going back at this point. The peristaltic motions squeeze you down this tunnel towards your final destination, where you're soon relieved of the intense squelching to be pushed into a move flexible, stretching chamber. Immediately coated in caustic oozes, the world around you seems more than eager to ensure that you're soaked over every inch, wrinkled walls twisting and grinding around your body. The drake's stomach clenches and compresses over you rhythmically, attempting to eagerly add you to the soup of fluids that fill this sloshing gut. Omnipresent sounds of groaning, gurgling and burbling bodily functions signify just how active this process already is."
	vore_sound = "Tauric Swallow"
	release_sound = "Pred Escape"
	mode_flags = DM_FLAG_THICKBELLY
	fancy_vore = TRUE
	selective_preference = DM_DIGEST
	vore_verb = "devour"
	digest_brute = 3
	digest_burn = 2
	digestchance = 50
	escapechance = 3
	contaminates = TRUE
	contamination_color = "grey"
	contamination_flavor = "Wet"
	emote_lists = list(
			DM_DIGEST = list(
				"The drake growls in annoyance before clenching those wrinkled walls tight against your form, grinding away at you!",
				"As the beast wanders about, you're forced to slip and slide around amidst a pool of thick digestive goop, sinking briefly into the thick, heavy walls!",
				"You can barely hear the drake let out a pleased rumble as its stomach eagerly gurgles around its newfound meal!",
				"As the thinning air begins to make you feel dizzy, menacing bworps and grumbles fill that dark, constantly shifting organ!",
				"The constant, rhythmic kneading and massaging starts to take its toll along with the muggy heat, making you feel weaker and weaker!",
				"The drake happily wanders around while digesting its meal, almost like it is trying to show off the hanging gut you've given it. Not like it made much of a difference on his already borderline obese form anyway~"
			)
		)

/datum/belly_data/basic/cryptdrake/New(mob/owner)
	return
