/area/shuttle
	requires_power = 0
	flags = RAD_SHIELDED | AREA_FLAG_IS_NOT_PERSISTENT | AREA_FORBID_EVENTS
	sound_env = SMALL_ENCLOSED
	base_turf = /turf/space

/area/shuttle/arrival
	name = "\improper Arrival Shuttle"
	ambience = AMBIENCE_ARRIVALS

/area/shuttle/supply
	name = "\improper Supply Shuttle"
	icon_state = "shuttle2"

/area/shuttle/escape
	name = "\improper Emergency Shuttle"
	music = "music/escape.ogg"

/area/shuttle/escape/techfloor_grid_base
	base_turf = /turf/simulated/floor/tiled/techfloor/grid

/area/shuttle/escape_pod1
	name = "\improper Escape Pod One"
	music = "music/escape.ogg"

/area/shuttle/escape_pod2
	name = "\improper Escape Pod Two"
	music = "music/escape.ogg"

/area/shuttle/escape_pod3
	name = "\improper Escape Pod Three"
	music = "music/escape.ogg"

/area/shuttle/escape_pod4
	name = "\improper Escape Pod Four"
	music = "music/escape.ogg"

/area/shuttle/escape_pod5
	name = "\improper Escape Pod Five"
	music = "music/escape.ogg"

/area/shuttle/escape_pod6
	name = "\improper Escape Pod Six"
	music = "music/escape.ogg"

/area/shuttle/large_escape_pod1
	name = "\improper Large Escape Pod One"
	music = "music/escape.ogg"

/area/shuttle/large_escape_pod2
	name = "\improper Large Escape Pod Two"
	music = "music/escape.ogg"

/area/shuttle/cryo
	name = "\improper Cryogenic Storage"

/area/shuttle/mining
	name = "\improper Mining Elevator"
	music = "music/escape.ogg"
	dynamic_lighting = 0
	base_turf = /turf/simulated/mineral/floor/ignore_mapgen

/area/shuttle/transport1/centcom
	icon_state = "shuttle"
	name = "\improper Transport Shuttle CentCom"

/area/shuttle/transport1/station
	icon_state = "shuttle"
	name = "\improper Transport Shuttle"

/area/shuttle/alien/base
	icon_state = "shuttle"
	name = "\improper Alien Shuttle Base"
	requires_power = 1

/area/shuttle/alien/mine
	icon_state = "shuttle"
	name = "\improper Alien Shuttle Mine"
	requires_power = 1

/area/shuttle/prison/
	name = "\improper Prison Shuttle"

/area/shuttle/prison/station
	icon_state = "shuttle"

/area/shuttle/prison/prison
	icon_state = "shuttle2"

/area/shuttle/specops/centcom
	name = "\improper Special Ops Shuttle"
	icon_state = "shuttlered"

/area/shuttle/specops/station
	name = "\improper Special Ops Shuttle"
	icon_state = "shuttlered2"

/area/shuttle/syndicate_elite/mothership
	name = "\improper Merc Elite Shuttle"
	icon_state = "shuttlered"

/area/shuttle/syndicate_elite/station
	name = "\improper Merc Elite Shuttle"
	icon_state = "shuttlered2"

/area/shuttle/administration/centcom
	name = "Centcom Large Bay (AS)" //VOREStation Edit
	icon_state = "shuttlered"

/area/shuttle/administration/station
	name = "NSB Adephagia (AS)" //VOREStation Edit
	icon_state = "shuttlered2"

/area/shuttle/trade
	name = "\improper Trade Station"
	icon_state = "red"
	dynamic_lighting = 0

/area/shuttle/thunderdome
	name = "honk"

/area/shuttle/research
	name = "\improper Research Elevator"
	music = "music/escape.ogg"
	dynamic_lighting = 0
	base_turf = /turf/simulated/mineral/floor/ignore_mapgen

/area/shuttle/belter
	name = "Belter Shuttle"
	icon_state = "shuttle2"
