/datum/belly_data/basic/space_jellyfish
	name = "Internal chamber"
	desc = "It's smooth and translucent. You can see the world around you distort and wobble with the movement of the space jellyfish. It floats casually, while the delicate flesh seems to form to you. It's surprisingly cool, and flickers with its own light. You're on display for all to see, trapped within the confines of this strange space alien!"
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_JAMSENSORS
	digest_mode = DM_DRAIN
	item_digest_mode = IM_DIGEST
	digest_brute = 0.5
	digest_burn = 0.5
	digestchance = 0
	escapechance = 15
	contaminates = TRUE
	contamination_flavor = "Wet"
	contamination_color = "grey"

/datum/belly_data/basic/space_jellyfish/New(mob/owner)
	return
