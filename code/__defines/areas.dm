/proc/requireAreaResort()
	GLOB.sortedAreas = null

/// Returns a sorted version of GLOB.areas, by name
/proc/getSortedAreas()
	if(!GLOB.sortedAreas)
		GLOB.sortedAreas = sortTim(GLOB.areas.Copy(), /proc/cmp_name_asc)
	return GLOB.sortedAreas
