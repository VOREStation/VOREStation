/datum/belly_data/basic/raptor
	desc = "The raptor pounces atop you, pinning you under sharp taloned feet, a heavy weight on your chest. Unable to do much more than look up at the reptilian face, looking back down at you with a curious bird-like expression, you're helpless in the moment. With little more warning, the jaws lunge open and dive down towards your head. Engulfing you in the wet maw, tongue pushing against your face, a cage of jagged teeth hold you in place. Pulling you upwards roughly, the creature begins to chomp it's way down your body, and you're steadily transferred down the rippling, tight tunnel of its gullet. The beast throws its head backwards, sending you spiralling down toward's its stomach, where you land with a wet splash. The walls of the gut immediately clamp down on you, wrinkled flesh grinding the gastric slurry of acids and enzymes into your trapped form. A cacophony of bodily functions, groans, gurgles and heart beats overwhelm your hearing. This creature's body has clearly decided you're little more than meat to it now."
	vore_sound = "Tauric Swallow"
	release_sound = "Pred Escape"
	mode_flags = DM_FLAG_THICKBELLY
	fancy_vore = TRUE
	selective_preference = DM_DIGEST
	vore_verb = "devour"
	digest_brute = 3
	digest_burn = 2
	digestchance = 50
	escapechance = 5
	contaminates = TRUE
	contamination_color = "grey"
	contamination_flavor = "Wet"
	emote_lists = list(
			DM_DIGEST = list(
				"The raptor growls in annoyance before clenching those wrinkled walls tight against your form, grinding away at you!",
				"As the beast wanders about, you're forced to slip and slide around amidst a pool of thick digestive goop, sinking briefly into the thick, heavy walls!",
				"You can barely hear the drake let out a pleased rumble as its stomach eagerly gurgles around its newfound meal!",
				"As the thinning air begins to make you feel dizzy, menacing bworps and grumbles fill that dark, constantly shifting organ!",
				"The constant, rhythmic kneading and massaging starts to take its toll along with the muggy heat, making you feel weaker and weaker!",
				"The raptor happily wanders around while digesting its meal, almost like it is trying to show off the hanging gut you've given it. Not like it made much of a difference on his already borderline obese form anyway~"
			)
		)

/datum/belly_data/basic/raptor/New(mob/owner)
	return
