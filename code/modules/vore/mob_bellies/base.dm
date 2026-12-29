/datum/vore_data/basic
	name = "Stomach"
	desc = "Your surroundings are warm, soft, and slimy. Makes sense, considering you're inside "
	immutable = TRUE
	digest_mode = DM_DIGEST
	mode_flags = NONE
	affects_vore_sprites = TRUE
	item_digest_mode = IM_DIGEST_FOOD
	contaminates = FALSE
	contamination_flavor = "Generic"
	contamination_color = "green"
	escapable = B_ESCAPABLE_DEFAULT
	escapechance = 25
	escapechance_absorbed = 20
	digestchance = 25
	absorbchance = 0
	vore_verb = "swallow"
	emote_lists = list(
			DM_HOLD = list( // We need more that aren't repetitive. I suck at endo. -Ace
				"The insides knead at you gently for a moment.",
				"The guts glorp wetly around you as some air shifts.",
				"The predator takes a deep breath and sighs, shifting you somewhat.",
				"The stomach squeezes you tight for a moment, then relaxes harmlessly.",
				"The predator's calm breathing and thumping heartbeat pulses around you.",
				"The warm walls kneads harmlessly against you.",
				"The liquids churn around you, though there doesn't seem to be much effect.",
				"The sound of bodily movements drown out everything for a moment.",
				"The predator's movements gently force you into a different position."
			),
			DM_DIGEST = list(
				"The burning acids eat away at your form.",
				"The muscular stomach flesh grinds harshly against you.",
				"The caustic air stings your chest when you try to breathe.",
				"The slimy guts squeeze inward to help the digestive juices soften you up.",
				"The onslaught against your body doesn't seem to be letting up; you're food now.",
				"The predator's body ripples and crushes against you as digestive enzymes pull you apart.",
				"The juices pooling beneath you sizzle against your sore skin.",
				"The churning walls slowly pulverize you into meaty nutrients.",
				"The stomach glorps and gurgles as it tries to work you into slop."
			)
		)
	can_be_drop_pred = TRUE // Mobs will eat anyone that decides to drop/slip into them by default.
	belly_fullscreen = "a_tumby"
	belly_fullscreen_color = "#823232"
	belly_fullscreen_color2 = "#823232"

/datum/vore_data/basic/New(mob/owner)
	desc += "\the [owner]."
