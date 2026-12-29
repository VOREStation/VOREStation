/datum/belly_data/basic/leaper
	desc = "The flesh of the tall creature's stomach folds over you in doughy waves, squeezing you into the tightest shape it can manage with idle flexes churning down on you. Your limbs often find themselves lost between folds and tugged this way or that, held in a skin tight press that is not painful, but is hard to pull away from. You can see a strange, glittering pink and purple light glimmering through the flesh of the monster all around you, like your very own sea of stars. The walls rush in to fill all the space, squeezing you from head to toe no matter how you might wiggle, the weight of the semi-transparent interior flesh keeping you neatly secured deep inside while wringing the fight out of you."
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_NUMBING
	digest_mode = DM_SELECT
	item_digest_mode = IM_DIGEST
	digest_brute = 2
	digest_burn = 2
	digestchance = 0
	escapechance = 25
	colorization_enabled = TRUE
	belly_fullscreen_color = "#591579"

/datum/belly_data/basic/leaper/New(mob/owner)
	return
