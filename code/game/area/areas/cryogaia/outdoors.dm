//Outdoors Area

/area/borealis2
	icon = 'icons/turf/areas_vr.dmi'

/area/borealis2/outdoors
	name = "Outside - Surface"
	icon_state = "outside1"
	sound_env = SOUND_ENVIRONMENT_MOUNTAINS
	outdoors = OUTDOORS_YES

/area/borealis2/outdoors/exterior
	name = "wilderness"
	icon_state = "outside1unex"
	flags = AREA_FLAG_IS_NOT_PERSISTENT

/area/borealis2/outdoors/exterior/upper
	name = "wilderness"
	icon_state = "outside2unex"

//Outdoors Area - Wilderness
/area/borealis2/outdoors/exterior/traderpad
	name = "\improper Cryogaia Commerce Pad"
	icon_state = "landingpad"

/area/borealis2/outdoors/exterior/traderpad/interior
	name = "\improper Cryogaia Commerce Pad"
	icon_state = "landingpad"
	outdoors = OUTDOORS_NO

/area/borealis2/outdoors/exterior/explore1
	name = "Abandoned building"
	icon_state = "outside1"

/area/borealis2/outdoors/exterior/explore1/interior
	name = "Abandoned building"
	icon_state = "outside1"
	outdoors = OUTDOORS_NO

/area/borealis2/outdoors/exterior/explore2
	name = "Unexplored Area"
	icon_state = "outside2"

/area/borealis2/outdoors/exterior/explore3
	name = "Unexplored Caves"
	icon_state = "outside3"

/area/borealis2/outdoors/exterior/lake
	name = "The Ice Lake"

/area/cryogaia/station/ert_arrival
	name = "\improper Emergency Responder Point"

// Outdoors Area - grounds
/area/borealis2/outdoors/grounds
	name = "outpost grounds"
	flags = AREA_FLAG_IS_NOT_PERSISTENT

/area/borealis2/outdoors/grounds/upper
	name = "outpost grounds"
	base_turf = /turf/simulated/open/turfpack/cryogaia
	icon_state = "outside2"

/area/borealis2/outdoors/grounds/upper/solars
	name = "solar array"
	icon = 'icons/turf/areas.dmi'
	icon_state = "panelsA"

/area/borealis2/outdoors/grounds/power
	name = "Exterior Powerline"
	icon = 'icons/turf/areas.dmi'
	icon_state = "yellow"

/area/borealis2/outdoors/grounds/walkway
	name = "Perimeter Wall Walkway"
	icon = 'icons/turf/areas.dmi'
	icon_state = "submap_trespass_area"

/area/borealis2/outdoors/grounds/walkway/exploration
	name = "Exploration - Exterior Rooftop"

//Outpost Area

/area/cryogaia/outpost/bonfire
	name = "Bonfire Room"
	icon = 'icons/turf/areas.dmi'
	icon_state = "red"

/area/cryogaia/outpost/checkpoint
	name = "Perimeter Checkpoint"
	icon = 'icons/turf/areas.dmi'
	icon_state = "submap_trespass_alt"

/area/cryogaia/outpost/wall
	name = "Perimeter Wall"
	icon = 'icons/turf/areas.dmi'
	icon_state = "submap_hostile_area"

/area/cryogaia/outpost/tower
	name = "Perimeter Tower"
	sound_env = SMALL_ENCLOSED
	flags = AREA_FORBID_EVENTS

/area/cryogaia/outpost/tower/north
	name = "Perimeter Tower - N"
	icon = 'icons/turf/areas.dmi'
	icon_state = "north"

/area/cryogaia/outpost/tower/northeast
	name = "Perimeter Tower - NE"
	icon = 'icons/turf/areas.dmi'
	icon_state = "northeast"

/area/cryogaia/outpost/tower/east
	name = "Perimeter Tower - E"
	icon = 'icons/turf/areas.dmi'
	icon_state = "east"

/area/cryogaia/outpost/tower/southeast
	name = "Perimeter Tower - SE"
	icon = 'icons/turf/areas.dmi'
	icon_state = "southeast"

/area/cryogaia/outpost/tower/south
	name = "Perimeter Tower - S"
	icon = 'icons/turf/areas.dmi'
	icon_state = "south"

/area/cryogaia/outpost/tower/southwest
	name = "Perimeter Tower - SW"
	icon = 'icons/turf/areas.dmi'
	icon_state = "southwest"

/area/cryogaia/outpost/tower/west
	name = "Perimeter Tower - W"
	icon = 'icons/turf/areas.dmi'
	icon_state = "west"

/area/cryogaia/outpost/tower/northwest
	name = "Perimeter Tower - NW"
	icon = 'icons/turf/areas.dmi'
	icon_state = "northwest"
