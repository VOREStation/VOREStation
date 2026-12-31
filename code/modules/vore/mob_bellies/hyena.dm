/datum/belly_data/basic/hyena
	name = "Gut"
	desc = "Hot, slimy, and kneading constantly around you, as the hyena's heartbeat thuds away above. All you can see are pink, slimy walls, \
			kneading all over your entire form, and what looks like digestive acids pooling along the bottom of it's gut. \
			You can hear cackling laughter and yaps, as well as the lurid sloshing of the hyena's belly as you're rocked around. Best not squirm, since it's belly isn't digesting you... yet."
	digest_mode = DM_HOLD // yeengut takes a sec to kick in :3
	digestchance = 95 // you move, yeengut is gonna kick in~
	escapechance = 5 // 8% chance to escape a hot, slimy, kneading gut. Why would you want to leave~?
	contaminates = TRUE
	contamination_flavor = "Acrid"
	contamination_color = "yellow"


/datum/belly_data/basic/hyena/New(mob/owner)
	return
