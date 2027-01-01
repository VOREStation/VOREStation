/datum/belly_data/basic/fox
	desc = "Slick foxguts. Cute on the outside, slimy on the inside!"

	emote_lists = list(
			DM_HOLD = list(
				"The foxguts knead and churn around you harmlessly.",
				"With a loud glorp, some air shifts inside the belly.",
				"A thick drop of warm bellyslime drips onto you from above.",
				"The fox turns suddenly, causing you to shift a little.",
				"During a moment of relative silence, you can hear the fox breathing.",
				"The slimey stomach walls squeeze you lightly, then relax."
			),
			DM_DIGEST = list(
				"The guts knead at you, trying to work you into thick soup.",
				"You're ground on by the slimey walls, treated like a mouse.",
				"The acrid air is hard to breathe, and stings at your lungs.",
				"You can feel the acids coating you, ground in by the slick walls.",
				"The fox's stomach churns hungrily over your form, trying to take you.",
				"With a loud glorp, the stomach spills more acids onto you."
			)
		)

/datum/belly_data/basic/fox/New(mob/owner)
	return

/datum/belly_data/basic/fox/renault
	desc = "Slick foxguts. They seem somehow more regal than perhaps other foxes!"
	digest_mode = DM_HOLD
	digestchance = 0

	emote_lists = list(
			DM_HOLD = list(
				"Renault's stomach walls squeeze around you more tightly for a moment, before relaxing, as if testing you a bit.",
				"There's a sudden squeezing as Renault presses a forepaw against his gut over you, squeezing you against the slick walls.",
				"The 'head fox' has a stomach that seems to think you belong to it. It might be hard to argue, as it kneads at your form.",
				"If being in the captain's fox is a promotion, it might not feel like one. The belly just coats you with more thick foxslime.",
				"It doesn't seem like Renault wants to let you out. The stomach and owner possessively squeeze around you.",
				"Renault's stomach walls squeeze closer, as he belches quietly, before swallowing more air. Does he do that on purpose?"
			),
			DM_DIGEST = list(
				"Renault's stomach walls grind hungrily inwards, kneading acids against your form, and treating you like any other food.",
				"The captain's fox impatiently kneads and works acids against you, trying to claim your body for fuel.",
				"The walls knead in firmly, squeezing and tossing you around briefly in disorienting aggression.",
				"Renault belches, letting the remaining air grow more acrid. It burns your lungs with each breath.",
				"A thick glob of acids drip down from above, adding to the pool of caustic fluids in Renault's belly.",
				"There's a loud gurgle as the stomach declares the intent to make you a part of Renault."
			)
		)
