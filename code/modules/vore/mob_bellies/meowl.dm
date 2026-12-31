/datum/belly_data/basic/meowl
	desc = "The strange critter suddenly takes advantage of you being alone to pounce atop you and quickly engulf your head within its maw! Before you even have a chance to react, the world goes dark with the inside of the meowls mouth covering your face, a rough tounge lapping smearing wet hot slobber over you. The rest of the process is pretty quick as the cat-owl begins to gulp your head down through a surprisingly stretchy throat and along the tight, flexing tunnel of its gullet. Before long you are pushing face first into the creature's stomach, the wrinkled walls quickly beginning grind slick flesh across it like any other piece of food. The rest of your body soon follows into the increasingly tight space, forced to curl up over yourself as the stomach lining bears down on you from every angle. At first, the stomach itself seems rather inactive, happily just squeezing and massaging you as the meowl settles down to slowly enjoy their snack. Though, struggling might risk setting off the gut one way or another..."
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_HOLD
	belly_fullscreen = "VBO_fleshs"
	digest_brute = 1
	digest_burn = 1
	digest_oxy = 1
	selectchance = 25
	digestchance = 0
	escapechance = 10
	selective_preference = DM_DIGEST
	transferlocation_absorb = "Chub"

/datum/belly_data/basic/meowl/New(mob/owner)
	return

/datum/belly_data/meowl_chub
	name = "Chub"
	desc = "Your body quickly begins to feel very... different? In fact, you can't really feel your body much at all any more, but you certainly still feel something. The pressure of the gut that was practically crushing you before is relieved, but somehow still present as though you were now on the other side of the interaction. Your being feels much more spread out and practically intertwined with the world around, that world being the meowl itself. The strange cat-owl's purring feels like it's reverberating throughout your entire form, whatever that might be. Every time the critter shakes to ruffle its feathers, you feel yourself shake with it. Even the creatures emotions feel tangible to you, as though you share themselves, and mostly they are ones of fullness and content."
	digest_mode = DM_HOLD // like, its got you already, doesn't need to get you more
	mode_flags = DM_FLAG_FORCEPSAY
	escapable = B_ESCAPABLE_DEFAULT // good luck
	escapechance = 40 // high chance of STARTING a successful escape attempt
	escapechance_absorbed = 5 // m i n e
	vore_verb = "soak"
	count_absorbed_prey_for_sprite = FALSE
	absorbed_struggle_messages_inside = list(
			"You try and push free from %pred's %belly, but can't seem to will yourself to move.",
			"Your fruitless mental struggles only cause %pred to purr happily.",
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
			"You heave and push, eventually spilling out from %pred's %belly, eliciting a mildly annoyed flurry of wing flapping."
		)

	escape_absorbed_messages_outside = list(
			"%prey suddenly forces themselves free of %pred's %belly!"
		)

	escape_fail_absorbed_messages_owner = list(
			"%prey's attempt to escape form your %belly has failed!"
		)

	escape_fail_absorbed_messages_prey = list(
			"Before you manage to reach freedom, you feel yourself getting dragged back into %pred's %belly!",
			"%pred cheeps playfully, simply pressing your wrigging form back into their %belly before you get anywhere.",
			"%pred holds a wing down on their %belly, the gentle pressure breaking your concentration and sending you sinking back into its form.",
			"Try as you might, you barely make an impression before %pred simply clenches with the most minimal effort, binding you back into their %belly.",
			"Unfortunately, %pred seems to have absolutely no intention of letting you go, and your futile effort goes nowhere.",
			"Strain as you might, you can't keep up the effort long enough before you sink back into %pred's %belly."
		)
