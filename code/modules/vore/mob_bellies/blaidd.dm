/datum/belly_data/basic/blaidd
	desc = "The canine pounces atop you and wastes now time in wrapping its jaws around your entire head. The beast is strong and determined, there is no wriggling out of it's iron grip. Within its maw, the tongue slathers canine drool across you, hot doglike breaths wash across your face, triangular teeth hold you firmly in place. It doesn't take long before the blaidd is gulping you down aggressively, like a big chunk of meat. The creature's stomach distends and hangs beneath it with your weight, swaying heavily not just with your movements, but every step from the wolf. Bound up uncomfortably tight in this sweltering, dark gut, movement is almost impossible and it's hard to tell which way is up."
	vore_sound = "Tauric Swallow"
	release_sound = "Pred Escape"
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_SELECT
	fancy_vore = TRUE
	selective_preference = DM_DIGEST
	vore_verb = "devour"
	digest_brute = 1
	digest_burn = 1
	digestchance = 50
	selectchance = 50
	escapechance = 10
	contaminates = TRUE
	contamination_color = "grey"
	contamination_flavor = "Wet"
	emote_lists = list(
			DM_DIGEST = list(
				"The blaidd growls as the gut squeeze over your body, smearing caustic oozes into your form!",
				"You are turned over and walls clench around you as the beast moves about, tossing more digestive juices over your body.",
				"You can't make out any sound from the outside as the gut grumbled and reverberates over your body.",
				"As the thinning air begins to make you feel dizzy, menacing bworps and grumbles fill that dark, constantly shifting organ!",
				"The constant, rhythmic kneading and massaging starts to take its toll along with the muggy heat, making you feel weaker and weaker!",
				"The blaidd presses its gut against the floor, giving you a full body crush deep within its gut. The strain on your body aids digestion, making you all the easier to work down."
			)
		)

/datum/belly_data/basic/blaidd/New(mob/owner)
	return
