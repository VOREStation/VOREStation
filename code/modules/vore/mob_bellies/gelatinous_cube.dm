/datum/belly_data/basic/gelatinous_cube
	name = "Interior"
	desc = "An incredibly thick oozing slime surrounds you, filling in all the space around your form! It's hard to catch a breath here as the jiggling gel that makes up the body of the creature swiftly fills in the hole you made in its surface by entering. The gel is semi-transparent, and you can see your surroundings though its surface, and similarly you can be seen floating in the gel from the outside. When the cube moves, your whole body is wobbled along with it. There are clouds of still processing material floating all around you as the corrosive substance works on breaking everything down."
	mode_flags = DM_FLAG_NUMBING
	digest_mode = DM_SELECT
	belly_fullscreen = "VBO_fleshs"
	colorization_enabled = TRUE
	digest_brute = 2
	digest_burn = 10
	digest_oxy = 12
	digestchance = 0
	escapechance = 10
	escapetime = 5 SECONDS
	selective_preference = DM_DIGEST

/datum/belly_data/basic/gelatinous_cube/New(mob/owner)
	return
