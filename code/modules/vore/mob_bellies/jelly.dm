/datum/belly_data/basic/jelly
	desc = "The yawning flesh orifice leans over you from above. Its throat dribbles with oozing slick globs of saliva, or maybe it's more like mucus. Then you realize that's not its throat; that's its whole stomach! You're swallowed right into the fleshy sack, and the sphincter above seals you inside. The unthinking %pred goes back to jiggling about its own mindless business. Such a creature isn't even sentient enough to be aware of what it ate. You also realize that the chamber you're in only has one way in or out. Yet the simplicity of the %pred's gut won't mean you'll have it easy. If you stay here for long enough, you'll be broken down until there's nothing left but scraps."
	mode_flags = DM_FLAG_THICKBELLY // They used to also do item striping like a Lik-Lik from Legend of Zelda, but... this got removed because if you lose your items you also lose any means of fighting back. Maybe set the HP really low if this feature comes back.
	digest_brute = 0.3
	digest_burn = 0.3
	escapechance = 10 // You were dumb enough to walk into it or stand still, now good luck escaping.
	contaminates = TRUE
	contamination_flavor = "Slimy"
	contamination_color = "green"
	item_digest_mode = IM_HOLD
	belly_fullscreen = "VBOanim_belly1"
	belly_fullscreen_color = "#823232"
	belly_fullscreen_color2 = "#823232"
	colorization_enabled = TRUE
	fancy_vore = TRUE
	vore_verb = "slurps"

	emote_lists = list(
			DM_DIGEST = list(
				"The constantly undulating walls of the %pred work stinging acid into your form.",
				"Slimy gastric juices and constant jiggling serve to disorient you as you are digested by the %pred.",
				"You're pummeled to the floor of the %pred's %belly and held in a pool of sizzling liquids.",
				"You're being drenched in a viscous, slippery slime. It doesn't just burn you; it makes it impossible to hold onto anything.",
				"Rippling flesh squeezes you over and over and over again. Your body burns all over as you are soaked in a corrosive mucus.",
				"Somehow, all of your belongings are being stripped off one by one. If you're not already naked, you soon will be.",
				"The continuing peristalsis has nowhere left to push you, so you're just squashed to the floor of the soupy wet chamber."
			),
			DM_HOLD = list(
				"The constantly undulating walls of the %pred work you over with a lubricating slime.",
				"Slimy fluids and constant jiggling serve to disorient you as you are held captive by the %pred.",
				"You're pummeled to the floor of the %pred's %belly and held in a pool of gooey liquids.",
				"You're being drenched in a viscous, slippery slime that makes it impossible to hold onto anything.", // Stripping still works even if digestion is off.
				"Rippling flesh squeezes you over and over and over again.",
				"Somehow, all of your belongings are being stripped off one by one. If you're not already naked, you soon will be.",
				"The continuing peristalsis has nowhere left to push you, so you're just squashed to the floor of the soupy wet chamber."
			)
		)
	struggle_messages_inside = list(
			"You jam your limbs against the squashy thick walls in an effort to get some leverage.",
			"You try to grab hold of the pulsating walls to force yourself to freedom.",
			"You pry at the clenched sphincter at the top of the chamber in a bid to escape.",
			"You thrash around the %pred's quivering %belly."
		)
	struggle_messages_outside = list(
			"the %pred jostles around as something inside of it fights to escape.",
			"the %pred's squishy body jiggles with the movement of a trapped victim."
		)
	examine_messages = list(
			"the %pred is swollen fat with the sloshing contents of a recent meal."
		)
	digest_messages_prey = list(
			"Your lifeless form dissolves into a slurry that the %pred's %belly soaks up as nourishment.",
			"No one came to save you, and you couldn't escape with your life. Now you're just another meal to this mindless, wiggling creature.",
			"You meet a humiliating demise as the %pred digests what's left of you into nothing but a sloshing pulp. Everything usable is absorbed by the %belly walls. Whatever it can't process is just left to jumble around in the chamber until it gets spat up somewhere later.",
			"The soggy lump of your body finally breaks down into mush. That mush is further liquefied until it can be absorbed by the fleshy walls.",
			"Somehow you've been bested by a creature with no brain. Maybe it's for the best that nobody rescued you before it churned you into slush. What's left of you is slobbered up by the twitching walls until there's nothing left but undigested clumps of whatever you left behind."
		)

/datum/belly_data/basic/jelly/New(mob/owner)
	return
