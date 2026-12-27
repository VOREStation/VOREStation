//	Observer Pattern Implementation: Stat Set
//		Registration type: /mob/living
//
//		Raised when: A /mob/living changes stat, using the set_stat() proc
//
//		Arguments that the called proc should expect:
//			/mob/living/stat_mob: The mob whose stat changed
//			/old_stat: Status before the change.
//			/new_stat: Status after the change.
/*
stat_set_event, /datum/decl/observ/stat_set, new)

/datum/decl/observ/stat_set
	name = "Stat Set"
	expected_type = /mob/living
*/
//Deprecated in favor of Comsigs

/****************
* Stat Handling *
****************/
/mob/living/set_stat(new_stat)
	var/old_stat = stat
	. = ..()
	if(stat != old_stat)
		SEND_SIGNAL(src, COMSIG_MOB_STATCHANGE, old_stat, new_stat)

		if(isbelly(src.loc)) //Should probably be listening to the signal tbh
			var/obj/belly/ourbelly = src.loc
			if(!ourbelly.owner.client)
				return
			if(stat == CONSCIOUS && old_stat >= UNCONSCIOUS) //Unconcious or dead to concious
				to_chat(ourbelly.owner, span_notice("\The [src.name] is awake."))
			else if(stat >= UNCONSCIOUS && old_stat == CONSCIOUS) //Concious to dead or unconcious
				to_chat(ourbelly.owner, span_red("\The [src.name] has fallen unconscious!"))
