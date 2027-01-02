/datum/space_level
	var/name = "NAME MISSING"
	var/list/neigbours = list()
	var/list/traits
	var/z_value = 1 //actual z placement
	// NOT IMPLEMENTED YET: var/linkage = SELFLOOPING
	var/xi
	var/yi   //imaginary placements on the grid

/datum/space_level/New(new_z, new_name, list/new_traits = list())
	z_value = new_z
	name = new_name
	traits = new_traits

	// NOT IMPLEMENTED YET: if (islist(new_traits))
	// NOT IMPLEMENTED YET: 	for (var/trait in new_traits)
	// NOT IMPLEMENTED YET: 		SSmapping.z_trait_levels[trait] += list(new_z)
	// NOT IMPLEMENTED YET: else // in case a single trait is passed in
	// NOT IMPLEMENTED YET: 	SSmapping.z_trait_levels[new_traits] += list(new_z)

	// NOT IMPLEMENTED YET: set_linkage(new_traits[ZTRAIT_LINKAGE])
