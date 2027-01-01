/datum/belly_data/leopardmander_stomach
	affects_vore_sprites = TRUE
	digest_mode = DM_HEAL
	belly_sprite_to_affect = "stomach"
	name = "Stomach"
	desc = "The leopardmander tosses its head back with you firmly clasped in its jaws, and in a few swift moments it finishes swallowing you down into its hot, dark gut. Your weight makes absolutely no impact on its form, the doughy walls giving way beneath you with unnatural softness. The thick, humid air is tinged with an oddly pleasant smell, and the surrounding flesh wastes no time in clenching and massaging down over its newfound fodder, smothering you in thick hot gutflesh~"
	vore_sound = "Tauric Swallow"
	release_sound = "Pred Escape"
	mode_flags = DM_FLAG_NUMBING | DM_FLAG_THICKBELLY | DM_FLAG_TURBOMODE
	fancy_vore = TRUE
	vore_verb = "slurp"
	contaminates = TRUE
	contamination_color = "grey"
	contamination_flavor = "Wet"
	belly_fullscreen_color = "#c47cb4"
	belly_fullscreen = "VBOanim_belly1"
	emote_lists = list(
			DM_HEAL = list(
				"The drake's idle movement helps its stomach gently churn around you, slimily squelching against your figure.",
				"The draconic predator takes a moment to intentionally clench its gut around you, encapsulating you in a strange, fleshy hug.",
				"Some hot, viscous slime oozes down over your form, helping slicken you up, and heal your injuries during your stay.",
				"During a moment of relative silence, you can hear the beast's soft, relaxed breathing as it casually goes about its day.",
				"The thick, humid atmosphere within the drake's thick hanging belly works in tandem with its steady, metronome-like heartbeat to soothe you.",
				"Your surroundings sway from side to side as the drake wanders about, your form sinking bodily into the doughy, soft gutflesh."
			),
			DM_DIGEST = list(
				"The drake growls in annoyance before clenching those wrinkled walls tight against your form, grinding away at you!",
				"As the beast wanders about, you're forced to slip and slide around amidst a pool of thick digestive goop, sinking briefly into the thick, heavy walls!",
				"You can barely hear the drake let out a pleased rumble as its stomach eagerly gurgles around its newfound meal!",
				"As the thinning air begins to make you feel dizzy, menacing bworps and grumbles fill that dark, constantly shifting organ!",
				"The constant, rhythmic kneading and massaging starts to take its toll along with the muggy heat, making you feel weaker and weaker!",
				"The drake happily wanders around while digesting its meal, almost like it is trying to show off the hanging gut you've given it. Not like it made much of a difference on his already borderline obese form anyway~"
			)
		)

/datum/belly_data/leopardmander_maw
	name = "Maw"
	desc = "Slrrrrrp... You get snatched up by the Exotic Leopardmander's large tongue, resulting in you getting dragged into the humid, dank interior of the large drake's cavernous mouth!"
	//Not going to change the default sounds. Personally I think the non-fancy sounds work good as enterance nom sounds and the fancy ones are better for transfer sounds. -Reo
	digest_mode = DM_HEAL
	vore_verb = "slurp"
	release_verb = "plehs"
	contaminates = FALSE
	belly_fullscreen_color = "#c47cb4"
	belly_fullscreen_color2 = "#C2B4B4"
	belly_fullscreen_color3 = "#FFCCFF"
	belly_fullscreen = "VBO_maw20"
	emote_time = 1 //Short emote time, since they wont spend long here!
	emote_lists = list(
			DM_HOLD = list(
				"The drake's thick tongue presses against your form, smothering you with thick, gooey saliva as it pushes you around in it's maw.",
				"The exotic drake lets out a deep rumble as it idly maws over you, shifting you in a warm, slimy embrace as it passively prepares to send you into a deeper embrace."
			)
		)
	autotransfer_enabled = TRUE
	autotransferchance = 30
	autotransferwait = 5
	autotransferlocation = "Stomach"
	escapetime = 1 SECONDS
	escapechance = 75

/datum/belly_data/leopardmander_stomach/ex
	desc = "The exotic leopardmander tosses its head back with you firmly clasped in its jaws, and in a few swift moments it finishes swallowing you down into its hot, brightly glowing gut. Your weight makes absolutely no impact on its form, the doughy walls giving way beneath you, with their unnatural softness. The thick, humid air is tinged with an oddly pleasant smell, and the surrounding flesh wastes no time in clenching and massaging down over its newfound fodder, smothering you in thick hot gutflesh~ You can only really sort of see outside that thick-walled gut."
	contamination_color = "pink"
	belly_fullscreen_color = "#df3dbc"
	belly_fullscreen_alpha = 240
	transferchance = 50
	transferlocation = "Maw"

/datum/belly_data/leopardmander_maw/ex
	belly_fullscreen_color3 = "#8D60CE"
	belly_fullscreen_color4 = "#B593F9"
