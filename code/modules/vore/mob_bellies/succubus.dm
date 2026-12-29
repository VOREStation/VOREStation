/datum/belly_data/basic/succubus
	desc = "You find yourself tightly compressed into the stomach of the succubus, with immense pressure squeezing down on you from every direction. The wrinkled walls of the gut knead over you, like a swelteringly hot, wet massage. You can feel movement from the outside, as though the demoness is running her hands over your form with delight. The world around you groans and gurgles, but the fluids that ooze into this place don't seem harmful, yet. Instead, you feel your very energy being steadily depleted, much to the joy of the woman who's claiming it all for herself."
	mode_flags = DM_FLAG_THICKBELLY
	belly_fullscreen = "VBO_fleshs"
	digest_mode = DM_DRAIN
	digest_brute = 2
	digest_burn = 2
	digest_oxy = 1
	selectchance = 25
	digestchance = 0
	escapechance = 15
	selective_preference = DM_DIGEST
	transferlocation_absorb = "Curves"

/datum/belly_data/basic/succubus/New(mob/owner)
	return

/datum/belly_data/basic/succubus_curves
	name = "Curves"
	desc = "Your entire being is cast adrift, no longer tight as it was in the succubus's gut but still inexorably bound, a sensation of warmth surrounding your entire being - it's pleasantly comfortable, relaxing even, as though lulling you, tempting you into simply allowing yourself to drift off. It's difficult to focus on yourself at all, any sense of your own position having abandoned you - instead, you can simply feel an odd, gentle sensation of being occasionally rubbed, stroked, squeezed, your captor eager to enjoy her prize. Even trying to move seems to elicit a satisfied chuckle, almost as though she knows that, at least on some level, some part of you wanted to give yourself to her - and she seemingly has little intention of giving you back."
	digest_mode = DM_HOLD // like, shes got you already, doesn't need to get you more
	mode_flags = DM_FLAG_FORCEPSAY
	escapable = B_ESCAPABLE_DEFAULT // good luck
	escapechance = 40 // high chance of STARTING a successful escape attempt
	escapechance_absorbed = 5 // m i n e
	vore_verb = "soak"
	count_absorbed_prey_for_sprite = FALSE
	absorbed_struggle_messages_inside = list(
			"You try and push free from %pred's %belly, but can't seem to will yourself to move.",
			"Your fruitless mental struggles only cause %pred to chuckle lightly.",
			"You can't make any progress freeing yourself from %pred's %belly."
		)

	escape_attempt_absorbed_messages_owner = list(
			"%prey is attempting to free themselves from your %belly!"
		)

	escape_attempt_absorbed_messages_prey = list(
			"You try to force yourself out of %pred's %belly.",
			"You strain and push, attempting to reach out of %pred's %belly.",
			"You work up the will to try and force yourself free of %pred's clutches."
		)

	escape_absorbed_messages_owner = list(
			"%prey forces themselves free of your %belly!"
		)

	escape_absorbed_messages_prey = list(
			"You finally manage to wrest yourself free from %pred's %belly, re-asserting your more usual form.",
			"You heave and push, eventually spilling out from %pred's %belly, eliciting an amused smile from your former captor."
		)

	escape_absorbed_messages_outside = list(
			"%prey suddenly forces themselves free of %pred's %belly!"
		)

	escape_fail_absorbed_messages_owner = list(
			"%prey's attempt to escape form your %belly has failed!"
		)

	escape_fail_absorbed_messages_prey = list(
			"Before you manage to reach freedom, you feel yourself getting dragged back into %pred's %belly!",
			"%pred laughs lightly, simply pressing your wrigging form back into her %belly before you get anywhere.",
			"%pred gently rubs a finger over her %belly, the gentle pressure breaking your concentration and sending you sinking back into her form.",
			"Try as you might, you barely make an impression before %pred simply clenches with the most minimal effort, binding you back into her %belly.",
			"Unfortunately, %pred seems to have absolutely no intention of letting you go, and your futile effort goes nowhere.",
			"Strain as you might, you can't keep up the effort long enough before you sink back into %pred's %belly."
		)

/datum/belly_data/basic/succubus_curves/New(mob/owner)
	return
