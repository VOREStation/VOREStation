/mob/living/proc/toggle_active_cloaking() // Borrowed from Rogue Star, thanks guys!
	set category = "Abilities.General"
	set name = "Toggle Active Cloaking"

	if(invisibility == INVISIBILITY_OBSERVER)
		invisibility = initial(invisibility)
		to_chat(src, span_notice("You are now visible."))
		alpha = max(alpha + 100, 255)
	else
		invisibility = INVISIBILITY_OBSERVER
		to_chat(src, span_notice("You are now invisible."))
		alpha = max(alpha - 100, 0)

	var/datum/effect/effect/system/spark_spread/sparks = new /datum/effect/effect/system/spark_spread()
	sparks.set_up(5, 0, src)
	sparks.attach(loc)
	sparks.start()
	visible_message(span_warning("Electrical sparks manifest around \the [src] as they suddenly appear!"))
	qdel(sparks)

/mob/living/carbon/verb/toggle_shaking_up()
	set name = "Toggle Helping People Up"
	set desc = "Toggles whether your help-intent action attempts to pull up people to standing who are resting. (Or pulling yourself up if you click someone while resting)"
	set category = "IC.Settings"

	pullup_active = !pullup_active
	to_chat(src, span_filter_notice("You will [pullup_active ? "now" : "no longer"] attempt to pull up resting mobs when clicking them with help intent."))

/mob/living/carbon/verb/toggle_stubborn_rest()
	set name = "Toggle Stubborn Rest"
	set desc = "Toggles whether you resist attempts to pull you up while you are laying down (but not sleeping). Also prevents you from pulling yourself up by clicking on someone while resting."
	set category = "IC.Settings"

	stubborn_rest_active = !stubborn_rest_active
	to_chat(src, span_filter_notice("You will [stubborn_rest_active ? "now" : "no longer"] resist attempts to be pulled up while you are resting."))
