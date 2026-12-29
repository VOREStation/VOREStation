/datum/belly_data/basic/catslug
	desc = "The hot slick gut of a catslug!! Copious slime smears over you as you're packed away into the gloom and oppressive humidity of this churning gastric sac. The pressure around you is intense, the squashy flesh bends and forms to your figure, clinging to you insistently! There's basically no free space at all as your ears are filled with the slick slide of flesh against flesh and the burbling of gastric juices glooping all around you. The thumping of a heart booms from somewhere nearby, making everything pulse in against you in time with it! This is it! You've been devoured by a catslug!!!"
	mode_flags = DM_FLAG_THICKBELLY | DM_FLAG_JAMSENSORS
	item_digest_mode = IM_DIGEST
	digest_brute = 0.5
	digest_burn = 0.5
	digestchance = 10
	absorbchance = 1
	escapechance = 15
	contaminates = TRUE
	contamination_flavor = "Wet"
	contamination_color = "grey"

/datum/belly_data/basic/catslug/New(mob/owner)
	return
