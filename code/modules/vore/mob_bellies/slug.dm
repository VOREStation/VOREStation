/datum/belly_data/basic/slug
	desc = "Somehow you remained still just long enough for the slug to wrap its radula around your body and gradually draw you into its pharynx. The slug moves with agonizing slowness and devours prey at a snail's pace; inch by inch you're crammed down its gullet and squishes and squeezed into the slug's gizzard. Thick walls bear down, covered with shallow, toothy ridges. The slimy moss in here suggests you're not the slug's diet but the gizzard seems intent on churning and scraping over you regardless..."
	digest_burn = 0.1
	digest_brute = 0.2
	vore_verb = "engulf"
	name = "Gizzard"
	mode_flags = DM_FLAG_THICKBELLY
	escapechance = 5
	fancy_vore = TRUE
	vore_sound = "Squish2"
	release_sound = "Pred Escape"
	contamination_color = "cyan"
	contamination_flavor = "Wet"

	emote_lists = list(
				DM_DIGEST = list(
					"The toothy walls scrape and grind against your body.",
					"The humid air feels thick and heavy, stinging faintly with each breath.",
					"Heavy slime oozes over you, making it difficult to move."
				)
			)

/datum/belly_data/basic/slug/New(mob/owner)
	return
