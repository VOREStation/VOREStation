/datum/belly_data/basic/snake
	desc = "The snake coils its tail around you, pushing you to the ground and pinning you with its weight. It flicks its tongue at you, before pouncing onto your head, engulfing the upper half of your body with ease as it unhinges its jaw. With greedy swallows, it pulls you deeper, and deeper. The tight walls undulate rhythmically as the danger noodle rumbles contentedly at this new meal. The snake sends the last of you down with a deep swallow, hissing softly and closing its eyes as it enjoys its new meal, tucked away nicely under those beautiful, green scales."
	item_digest_mode = IM_DIGEST_FOOD
	mode_flags = DM_FLAG_THICKBELLY
	digestchance = 25
	escapechance = 20

	emote_lists = list(
			DM_HOLD = list(
				"A near-constant string of soft, slick noises drift over you as waves of peristalsis slowly drag you further within the possessive serpent.",
				"The %pred's stomach suddenly squishes inwards from everywhere at once, wrapping you up in a warm, doughy embrace before easing back again.",
				"A growing sense of relaxed lethargy seeps into your muscles the longer you're massaged over amidst those hot, humid confines.",
				"Slimy, heat-trapping muscles rhythmically ripple over and knead down into your figure, ensuring the snake's new filling was subdued.",
				"The %pred occasionally hisses out in satisfaction as it feels your twitching, filling weight bulge out its scales before giving you a compressing squeeze.",
				"Hot, viscous ooze clings to and coats your body as time passes, encouraging you to submit and let the snake do all the serpentine, winding slithering."
			),
			DM_DIGEST = list(
				"A chorus of sordid, slick sounds fill your senses as another wave of peristalsis ripples over you, tugging you a deeper into the serpent's digestive system.",
				"The %pred's all-encompassing stomach closes in tight around your figure, soaking acid into your flesh.",
				"You find it harder to breathe as time goes on, your dizziness growing as you lack the space to breathe in enough of that caustic, thinning air.",
				"The %pred's ample, kneading muscle gradually squeezes the strength and fight from your body with clench after clench.",
				"A pleased hiss emanates from the well fed serpent, clearly satisfied with the meal it's made out of you.",
				"Your movements grow sluggish as the %pred's oozing stomach walls cling to your entire body, drenchning you in corrosive juices."
			)
		)
	struggle_messages_inside = list(
			"You jam your limbs against the tight walls in an effort to get some leverage.",
			"You writhe inside the tube-like gastric chamber in a bid to force yourself to freedom.",
			"You push back at the clenched sphincter at the entrance to the %pred's gut."
		)
	struggle_messages_outside = list(
			"The %pred's tail jostles around as something inside of it fights to escape.",
			"The %pred's tail lurches with the struggles of a live meal."
		)
	examine_messages = list(
			"The %pred's tail is swollen fat with a lump of prey it swallowed whole."
		)

/datum/belly_data/basic/snake/New(mob/owner)
	return

/datum/belly_data/basic/snake/noodle
	digest_mode = DM_HOLD
