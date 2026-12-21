/*
 * Expert Jobs
 */
/obj/machinery/smartfridge
	var/expert_job = JOB_CHEF
/obj/machinery/smartfridge/seeds
	expert_job = JOB_BOTANIST
/obj/machinery/smartfridge/secure/extract
	expert_job = JOB_XENOBIOLOGIST
/obj/machinery/smartfridge/secure/medbay
	expert_job = JOB_CHEMIST
/obj/machinery/smartfridge/secure/chemistry
	expert_job = JOB_CHEMIST
/obj/machinery/smartfridge/secure/virology
	expert_job = JOB_MEDICAL_DOCTOR //Virologist is an alt-title unfortunately
/obj/machinery/smartfridge/drinks
	expert_job = JOB_BARTENDER

/*
 * Allow thrown items into smartfridges
 */
/obj/machinery/smartfridge/hitby(atom/movable/source, datum/thrownthing/throwingdatum)
	. = ..()
	var/mob/thrower = throwingdatum?.get_thrower()
	if(accept_check(source) && thrower)
		//Try to find what job they are via ID
		var/obj/item/card/id/thrower_id
		if(ismob(thrower))
			var/mob/T = thrower
			thrower_id = T.GetIdCard()

		//98% chance the expert makes it
		if(expert_job && thrower_id && thrower_id.rank == expert_job && prob(98))
			stock(source)

		//20% chance a non-expert makes it
		else if(prob(20))
			stock(source)


/*
 * Chemistry 'chemavator' (multi-z chem storage)
 */
/obj/machinery/smartfridge/chemistry/chemvator
	name = "\improper Smart Chemavator - Upper"
	desc = "A refrigerated storage unit for medicine and chemical storage. Now sporting a fancy system of pulleys to lift bottles up and down."
	expert_job = JOB_CHEMIST
	var/obj/machinery/smartfridge/chemistry/chemvator/attached
	circuit = /obj/item/circuitboard/smartfridge/chemvator

/obj/machinery/smartfridge/chemistry/chemvator/Destroy()
	if(attached)
		item_records = list() // Give the destroy parent an empty list. We don't want to destroy the lower/upper machine and have the other drain its storage.
		attached.attached = null
	attached = null
	. = ..()

/obj/machinery/smartfridge/chemistry/chemvator/stock(obj/item/O)
	. = ..()
	attached?.update_icon()

/obj/machinery/smartfridge/chemistry/chemvator/vend(datum/stored_item/I, count)
	. = ..()
	attached?.update_icon()

/obj/machinery/smartfridge/chemistry/chemvator/stored_count()
	return max(length(contents), length(attached?.contents)) - SMARTFRIDGE_BASE_COMPONENT_COUNT

/obj/machinery/smartfridge/chemistry/chemvator/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/storage/pill_bottle) || istype(O,/obj/item/reagent_containers) || istype(O,/obj/item/reagent_containers/glass/))
		return 1
	return 0

/obj/machinery/smartfridge/chemistry/chemvator/down
	name = "\improper Smart Chemavator - Lower"
	circuit = /obj/item/circuitboard/smartfridge/chemvator/down

/obj/machinery/smartfridge/chemistry/chemvator/down/Initialize(mapload)
	. = ..()
	var/obj/machinery/smartfridge/chemistry/chemvator/above = locate(/obj/machinery/smartfridge/chemistry/chemvator,get_zstep(src,UP))
	if(istype(above))
		if(mapload)
			to_chat(world,span_danger("[src] at [AREACOORD(loc)] cannot find the unit above it!"))
		return
	above.attached = src
	attached = above
	item_records = attached.item_records



/*
 * Hydroponics 'plantavator' (multi-z plant storage)
 */
/obj/machinery/smartfridge/produce/plantvator
	name = "\improper Smart Plantavator - Upper"
	desc = "A refrigerated storage unit for Food and plant storage. With a nice set of hydraulic racks to move items up and down."
	expert_job = JOB_BOTANIST
	var/obj/machinery/smartfridge/produce/plantvator/attached
	circuit = /obj/item/circuitboard/smartfridge/plantavator

/obj/machinery/smartfridge/produce/plantvator/Destroy()
	if(attached)
		item_records = list() // Give the destroy parent an empty list. We don't want to destroy the lower/upper machine and have the other drain its storage.
		attached.attached = null
	attached = null
	. = ..()

/obj/machinery/smartfridge/produce/plantvator/stock(obj/item/O)
	. = ..()
	attached?.update_icon()

/obj/machinery/smartfridge/produce/plantvator/vend(datum/stored_item/I, count)
	. = ..()
	attached?.update_icon()

/obj/machinery/smartfridge/produce/plantvator/stored_count()
	return max(length(contents), length(attached?.contents)) - SMARTFRIDGE_BASE_COMPONENT_COUNT

/obj/machinery/smartfridge/produce/plantvator/down
	name = "\improper Smart Plantavator - Lower"
	circuit = /obj/item/circuitboard/smartfridge/plantavator/down

/obj/machinery/smartfridge/produce/plantvator/down/Initialize(mapload)
	. = ..()
	var/obj/machinery/smartfridge/produce/plantvator/above = locate(/obj/machinery/smartfridge/produce/plantvator,get_zstep(src,UP))
	if(!istype(above))
		if(mapload)
			to_chat(world, span_danger("[src] at [x],[y],[z] cannot find the unit above it!"))
		return
	above.attached = src
	attached = above
	item_records = attached.item_records
