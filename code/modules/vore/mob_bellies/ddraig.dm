/datum/belly_data/basic/ddraig
	desc = "Despite the jaws of the dragon not being particular visible, once they begin to part it reveals a rather vast maw. More than wide enough to engulf your head and upper body, the ddraig lifts you effortlessly from the ground, standing up to full height with only your legs dangling from the beast's mouth. Inside you are engulfed in the wet, slimy and hot slobber of the creature. A massive tongue beneath your body curls over you to taste and lather every inch on offer. Soon enough, the dragon tosses its head backwards, sending your body beyond the throat, wrapped in the rippled lining of the creatures gullet for a slow, dark descent into the abyss below. It is a long journey through that seemingly endless neck, but eventually you are deposited in the creature's stomach. Little sound from the outside makes it inside, all drowned out by the cacophony of bodily functions groaning, burbling and beating around you. Despite the size of the beast, the gut is not massive, the walls clench down tight around your helplessly trapped body. The stomach lining grinds roughly over your body, smearing you in a slurry of slimy fluids."
	vore_sound = "Tauric Swallow"
	release_sound = "Pred Escape"
	mode_flags = DM_FLAG_THICKBELLY
	fancy_vore = 1
	selective_preference = DM_DIGEST
	digestchance = 50
	vore_verb = "devour"
	digest_brute = 3
	digest_burn = 2
	digest_oxy = 0
	selectchance = 50
	absorbchance = 0
	escapechance = 3
	contaminates = TRUE
	contamination_color = "grey"
	contamination_flavor = "Wet"
	emote_lists = list(
			DM_DIGEST = list(
				"The ddraig coos contentedly as the walls crush and squeeze over your body!",
				"As the ddraig moves about, it becomes more difficult to keep yourself upright, being forced to turn and slip of the slime slickened stomach lining.",
				"You can't make out any sound from the outside as the gut grumbled and reverberates over your body.",
				"As the thinning air begins to make you feel dizzy, menacing bworps and grumbles fill that dark, constantly shifting organ!",
				"The constant, rhythmic kneading and massaging starts to take its toll along with the muggy heat, making you feel weaker and weaker!",
				"The slender creature has no issue showing off the weak movements of you inside, even the churning of the gut itself tosses you about, all bumps so very visible on its flesh."
			)
		)

/datum/belly_data/basic/ddraig/New(mob/owner)
	return
