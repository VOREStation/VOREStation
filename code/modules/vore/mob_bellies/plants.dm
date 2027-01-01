/datum/belly_data/basic/mantrap
	name = "Trap"
	desc = "As you step onto the large leaves of the mantrap, they suddenly shoot up and snap shut around you, encasing you in a fleshy-feeling gut. The saw-toothed spikes around the edge of the leaves interlock with one another and exerts a tremendous pressure on your body. Copious volumes of fluids begin to seep in from the walls themselves, rapidly coating your body and pooling around you, all of your movements only seem to speed up this process..."
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_SELECT
	belly_fullscreen = "VBO_maw26"
	belly_fullscreen_color = "#02a802"
	digest_brute = 2
	digest_burn = 2
	digest_oxy = 1
	digestchance = 100
	escapechance = 10
	selective_preference = DM_SELECT

/datum/belly_data/basic/mantrap/New()
	return

/datum/belly_data/basic/pitcher
	desc = "Walking a little too close to the pitcher plant, you trigger its trap mechanism and a tendril shoots out towards you. Wrapping around your body, you are rapidly dragged into the open mouth of the plant, stuffing your entire body into a fleshy, green stomach filled with a pool of some sort of tingling liquid. The lid of the plant slams down over the mouth, making it far more difficult to escape, all whilst that pool steadily seems to be filling up."
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_SELECT
	belly_fullscreen = "VBOanim_belly3"
	belly_fullscreen_color = "#02a802"
	digest_brute = 1
	digest_burn = 1
	digestchance = 100
	escapechance = 10
	selective_preference = DM_SELECT

/datum/belly_data/basic/pitcher/New()
	return

// The vine event pitchers
/datum/belly_data/basic/pitcher_plant
	name = "Pitcher"
	desc	= "You leaned a little too close to the pitcher plant, stumbling over the lip and splashing into a puddle of liquid filling the bottom of the cramped pitcher. You squirm madly, righting yourself and scrabbling at the walls in vain as the slick surface offers no purchase. The dim light grows dark as the pitcher's cap lowers, silently sealing the exit. With a sinking feeling, you realize you won't be able to push the exit open even if you could somehow climb that high, leaving you helplessly trapped in the slick, tingling fluid. The ONLY POSSIBLE WAY OUT is if someone either kills this thing or lowers a lifeline down to help. Maybe some string, a wire, or a good rope would do the trick..."
	digest_burn = 0.1 // Sloowwwwww churns
	digest_brute = 0.1 // Okay so I know there's no physical churning because it's a plant just trust me on this you want both of these
	vore_verb = "trip"
	mode_flags = DM_FLAG_THICKBELLY
	wet_loop = 0 // As nice as the fancy internal sounds are, this is a plant.
	digestchance = 0
	escapechance = 0
	fancy_vore = 1
	vore_sound = "Squish2"
	release_sound = "Pred Escape"
	contaminates = TRUE
	contamination_color = "purple"
	contamination_flavor = "Wet"

	emote_lists = list(
			DM_HOLD = list(
				"Slick fluid trickles over you, carrying threads of sweetness.",
				"Everything is still, dark, and quiet. Your breaths echo quietly.",
				"The surrounding air feels thick and humid."
			),
			DM_DIGEST = list(
				"The slimy puddle stings faintly. It seems the plant has no need to quickly break down victims.",
				"The humid air settles in your lungs, keeping each breath more labored than the last.",
				"Fluid drips onto you, burning faintly as your body heat warms it.",
				"Digestive enzymes itch at your flesh as you are slowly dissolved into soupy nutrients."
			),
			DM_DRAIN = list(
				"Each bead of slick fluid running down your body leaves you feeling weaker.",
				"It's cramped and dark, the air thick and heavy. Your limbs feel like lead.",
				"Strength drains from your frame. The cramped chamber feels easier to settle into with each passing moment."
			)
		)

	struggle_messages_inside = list(
		"The narrow shape of the pitcher plant's stomach make it impossible to get any leverage. You can't escape.",
		"You struggle and push against the slick and slimy plant flesh surrounding you, but it's no use. There's no way out by yourself.",
		"Other predators would probably be getting queasy by now with all that fussing. Unfortunately, this thing just doesn't care. You're plant food.",
		"Squirm and struggle all you want, you're no closer to freedom. Nothing you're doing is working.",
		"You're just exhausting yourself with all this resistance, and the fumes of the plant's stomach are making you lightheaded.",
		"All that exertion is just making you exhausted. For something with no muscles, it seems perfectly built for keeping you in its gut.",
		"You literally can't escape by yourself. All you can do is wait for rescue and hope this dreadfully slow digestion doesn't snuff you out first.",
		"You can't reach the lid of the pitcher plant to pry yourself out. Even if you could, the walls are too slippery. If only someone could lower a string or a wire or a rope for you to grab on!",
		"The waxy walls are far too slippery for you to climb your way out, and trying to do so only drenches you in even more stinging slime.",
		"Although you try your best to claw your way to freedom, the pitcher's gut is too smooth and too tough for you to get any progress."
	)
	struggle_messages_outside = list(
		"Struggles from inside %pred cause its bulbous form to slosh from side-to-side. They might need some help to escape.",
		"You notice someone moving inside that pitcher plant! However, they clearly can't get out on their own.",
		"%pred's stomach shifts and slushes as someone inside of it tries in vain to escape. It doesn't look like they can, though.",
		"%pred seems unpertubed by the stubborn movement of its prey. They clearly aren't getting out on their own.")

/datum/belly_data/basic/pitcher_plant/New()
	return
