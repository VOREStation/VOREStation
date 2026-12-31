/datum/belly_data/basic/fluffball
	name = "Tail"
	desc = "The small critter seems to suddenly panic, lunging at you with its massive fluffy tail, using it like a weapon. Despite the appearance of the tail, it seems to be much larger on the inside, suddenly engulfing you completely in a world of endless softness. Inside, you are bound up nice and tight in an oddly comfortable prison of hair, it ripples over your body tickling every bit of exposed body on offer."
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_SELECT
	belly_fullscreen = "VBO_fleshs"
	digest_brute = 1
	digest_burn = 1
	digestchance = 10
	absorbchance = 60
	escapechance = 10
	selective_preference = DM_ABSORB
	transferlocation_absorb = "Fluff"

/datum/belly_data/basic/fluffball/New(mob/owner)
	return

/datum/belly_data/fluffball_fluff
	name = "Fluff"
	desc = "You find yourself sinking deeper and deeper into the fluff around you, steadily it wraps around your entire body, binding you up. It seems to grow tighter and tigher forever, although never to the point of discomfort. Before long, the tightness goes beyond a physical sensation, it starts to feel like it buries into you, becoming part of you. It is becoming hard to discern yourself from the fluff, you feel floaty, wavy and soft yourself. Eventually, you can't feel yourself at all, there's nothing but fur. Every movement you make feels pointless, simply causing the slightest rustling of fluff as though the hair was moving on its own."
	digest_mode = DM_HOLD // like, shes got you already, doesn't need to get you more
	mode_flags = DM_FLAG_FORCEPSAY
	escapable = B_ESCAPABLE_DEFAULT // good luck
	escapechance = 40 // high chance of STARTING a successful escape attempt
	escapechance_absorbed = 5 // m i n e
	vore_verb = "soak"
	count_absorbed_prey_for_sprite = FALSE
	absorbed_struggle_messages_inside = list(
			"You try and push free from %pred's %belly, but can't seem to will yourself to move.",
			"Your fruitless mental struggles only cause %pred to giggle lightly.",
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
			"You heave and push, eventually spilling out from %pred's %belly, eliciting a happy chirp from your former captor."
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
			"Try as you might, you barely make an impression before %pred simply clenches with the most minimal effort, binding you back into her %belly.",
			"Unfortunately, %pred seems to have absolutely no intention of letting you go, and your futile effort goes nowhere.",
			"Strain as you might, you can't keep up the effort long enough before you sink back into %pred's %belly."
		)
