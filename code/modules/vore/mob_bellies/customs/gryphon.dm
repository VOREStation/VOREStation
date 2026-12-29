/datum/belly_data/gryphon
	autotransferchance = 50
	autotransferwait = 150
	fancy_vore = TRUE
	contaminates = TRUE
	contamination_color = "green"
	contamination_flavor = "Wet"
	vore_verb = "chomp"
	belly_fullscreen_color = "#711e1e"

/datum/belly_data/gryphon/beak
	name = "Beak"
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_HOLD
	escapable = B_ESCAPABLE_DEFAULT
	escapechance = 5
	desc = "Noticing you alone, the gryphon lunges forwards and wraps its beak around your head, forcing you to stare into the dark abyss at the back of the gryphon's throat. It quickly tries to swallow you down, beak closing around your torso and head tilting back, letting gravity help make you disappear before anyone sees."
	struggle_messages_inside = list(
			"You try to push the gryphon's tongue away, instead getting tossed around and savoured by the massive beast",
			"Pressing against the beak around your body, you barely pry them off of your torso, trying to wiggle out-- only for the gryphon to clamp right back down around you and continue swallowing their meal",
			"You try to shy away from the back of the gryphon's maw, desperately avoiding the massive beast's gullet. The gryphon easily counterracts your efforts, pushing you closer and closer towards the fate that throat promises"
		)
	autotransferlocation = "Throat"
	autotransfer_enabled = TRUE
	autotransferchance = 30
	autotransferwait = 5
	belly_fullscreen = "a_tumby"
	vore_sound = "Insertion1"
	affects_vore_sprites = FALSE
	emote_lists = list(
			DM_HOLD = list(
				"You get pushed around the creature's maw, that tongue pressing you against the roof of its mouth and humming as it savors your taste",
				"The gryphon swallows, pulling you closer to the gullet desperately trying to gulp you down.",
				"You feel that beak tilt upwards to help pull you deeper into the gryphon's body, intent on making you disappear."
			)
		)

/datum/belly_data/gryphon/throat
	name = "Throat"
	mode_flags = DM_FLAG_THICKBELLY
	digest_mode = DM_HOLD
	transferchance = 20
	transferlocation = "Beak"
	escapechance = 0
	desc = "After pushing you about its maw for a while the gryphon finally swallows its treat, the gullet squeezing around you and the creature's head lifting as it gulps you down. Your upper body gets shoved into its throat, the powerful muscles kneading down on your body and continuing to coax you deeper towards the gurgling stomach below."
	struggle_messages_inside = list(
			"You try to push yourself back with your hands, finding no purchase against those slick, spittle-coated muscles.",
			"Your hands push those throat walls away from you, only for them to clench down around you in another powerful swallow."
		)
	autotransferlocation = "Stomach"
	autotransfer_enabled = TRUE
	autotransferchance = 50
	autotransferwait = 5
	belly_fullscreen = "VBOanim_intestine2"
	vore_sound = "Tauric Swallow"
	affects_vore_sprites = TRUE
	belly_sprite_to_affect = "throat"
	emote_lists = list(
			DM_HOLD = list(
				"You hear the light gurgling of the stomach below you, calling you to relax and allow the beast to claim you.",
				"Those throat muscles squeeze and knead all along your body, pressing you deeper into the gryphon's body."
			)
		)

/datum/belly_data/gryphon/stomach
	name = "Stomach"
	mode_flags = DM_FLAG_THICKBELLY
	escapechance = 0
	transferchance = 10
	transferlocation = "Throat"
	desc = "Finally, you get shoved into the beast's stomach, that hammock-like gut welcoming you into a pool of digestive acids. The heat is oppressive, the stomach walls kneading it against your skin, coaxing you to simply give in and become gryphon food. Other than the constant pleasure, the snug warmth is at least pleasant at the moment, rolling across your body in time with the creature's rhythmic breaths and heartbeats, the air stale and thick with the tinge of acid."
	digest_mode = DM_DIGEST
	digestchance = 100
	digest_brute = 1
	digest_burn = 3
	struggle_messages_inside = list(
		"You press your hands out at the tight stomach muscles, feeling the stiff resistance give way for a second, only for the walls to squeeze back down around you even tighter.",
		"The gryphon presses its talons down on its midsection as you struggle, forcing you to stay still in the depths of its guts and await whatever fate the beast plans for you"
	)
	belly_fullscreen = "VBOanim_belly1"
	vore_sound = "Stomach Move"
	affects_vore_sprites = TRUE
	belly_sprite_to_affect = "stomach"
	emote_lists = list(
			DM_HOLD = list(
				"The gryphon lightly sways its filled gut, tossing you around inside of the tight chamber.",
				"A sudden pressure presses down across your body as the gryphon gives its gut a squeeze.",
				"Sitting in the hot, stewing guts of the gryphon you wonder when someone will finally notice that you've disappeared."
			),
			DM_DIGEST = list(
				"The churning gut squeezes down on your body, rubbing more of those acids into your skin and trying to claim you as nutrients to fuel the massive gryphon.",
				"The gryphon lightly sways its filled gut, tossing you around inside of the tight chamber.",
				"A sudden pressure presses down across your body as the gryphon gives its gut a squeeze.",
				"Sitting in the hot, stewing guts of the gryphon you wonder when someone will finally notice that you've disappeared."
			)
		)
