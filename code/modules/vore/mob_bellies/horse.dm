/datum/belly_data/basic/horse
	desc = "With a final few gulps, the horse finishes swallowing you down into its hot, dark gut... and with a slosh, your weight makes the equine's belly hang down slightly like some sort of organic hammock. The thick, humid air is tinged with the smell of half-digested grass, and the surrounding flesh wastes no time in clenching and massaging down over its newfound fodder."

	emote_lists = list(
			DM_HOLD = list(
				"The horse's idle trotting helps its stomach gently churn around you, slimily squelching against your figure.",
				"The equine predator takes a moment to intentionally clench its gut around you, encapsulating you in a strange, fleshy hug.",
				"Some hot, viscous slime oozes down over your form, helping slicken you up during your stay.",
				"During a moment of relative silence, you can hear the beast's soft, relaxed breathing as it casually goes about its day.",
				"The thick, humid atmosphere within the horse's hanging belly works in tandem with its steady, metronome-like heartbeat to soothe you.",
				"Your surroundings sway from side to side as the horse trots about, as if it is showing off its newest catch."
			),
			DM_DIGEST = list(
				"The horse huffs in annoyance before clenching those wrinkled walls tight against your form, grinding away at you!",
				"As the beast trots about, you're forced to slip and slide around amidst a pool of thick digestive goop!",
				"You can barely hear the horse let out a pleased nicker as its stomach eagerly gurgles around its newfound meal!",
				"As the thinning air begins to make you feel dizzy, menacing bworps and grumbles fill that dark, constantly shifting organ!",
				"The constant, rhythmic kneading and massaging starts to take its toll along with the muggy heat, making you feel weaker and weaker!",
				"The horse happily trots around while digesting its meal, almost like it is trying to show off the hanging gut you've given it."
			)
		)

/datum/belly_data/basic/horse/New(mob/owner)
	return

/datum/belly_data/basic/kelpie
	desc = "With a final few gulps, the kelpie finishes swallowing you down into its hot, humid gut... and with a slosh, your weight makes the equine's belly hang down slightly like some sort of organic hammock. The thick, damp air is tinged with the smell of seaweed, and the surrounding flesh wastes no time in clenching and massaging down over its newfound fodder."
	digest_brute = 3
	digest_burn = 3
	digestchance = 40
	absorbchance = 1
	escapechance = 7

	emote_lists = list(
			DM_HOLD = list(
				"The kelpie's idle trotting helps its stomach gently churn around you, slimily squelching against your figure.",
				"The equine predator takes a moment to intentionally clench its gut around you, encapsulating you in a strange, fleshy hug.",
				"Some hot, viscous slime oozes down over your form, helping slicken you up during your stay.",
				"During a moment of relative silence, you can hear the beast's soft, relaxed breathing as it casually goes about its day.",
				"The thick, humid atmosphere within the kelpie's hanging belly works in tandem with its steady, metronome-like heartbeat to soothe you.",
				"Your surroundings sway from side to side as the kelpie trots about, as if it is showing off its newest catch."
			),
			DM_DIGEST = list(
				"The kelpie huffs in annoyance before clenching those wrinkled walls tight against your form, grinding away at you!",
				"As the beast trots about, you're forced to slip and slide around amidst a pool of thick digestive goop!",
				"You can barely hear the horse let out a pleased nicker as its stomach eagerly gurgles around its newfound meal!",
				"As the thinning air begins to make you feel dizzy, menacing bworps and grumbles fill that dark, constantly shifting organ!",
				"The constant, rhythmic kneading and massaging starts to take its toll along with the muggy heat, making you feel weaker and weaker!",
				"The kelpie happily trots around while digesting its meal, almost like it is trying to show off the hanging gut you've given it."
			)
		)

/datum/belly_data/basic/kelpie/New(mob/owner)
	return
