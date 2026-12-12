/area/centcom
	name = "\improper CentCom"
	icon_state = "centcom"
	requires_power = 0
	dynamic_lighting = 0
	flags = AREA_FLAG_IS_NOT_PERSISTENT

/area/centcom/control
	name = "\improper CentCom Control"

/area/centcom/evac
	name = "\improper CentCom Emergency Shuttle"

/area/centcom/suppy
	name = "\improper CentCom Supply Shuttle"

/area/centcom/ferry
	name = "\improper CentCom Transport Shuttle"

/area/centcom/shuttle
	name = "\improper CentCom Administration Shuttle"

/area/centcom/test
	name = "\improper CentCom Testing Facility"

/area/centcom/living
	name = "\improper CentCom Living Quarters"

/area/centcom/specops
	name = "\improper CentCom Special Ops"

/area/centcom/creed
	name = "Creed's Office"

/area/centcom/holding
	name = "\improper Holding Facility"

/area/centcom/terminal
	name = "\improper Docking Terminal"
	icon_state = "centcom_dock"
	ambience = AMBIENCE_ARRIVALS

/area/centcom/tram
	name = "\improper Tram Station"
	ambience = AMBIENCE_ARRIVALS

/area/centcom/security
	name = "\improper CentCom Security"
	icon_state = "centcom_security"

/area/centcom/security/residential
	name = "\improper CentCom Residential Security"

/area/centcom/security/arrivals
	name = "\improper CentCom Security Arrivals"

/area/centcom/medical
	name = "\improper CentCom Medical"
	icon_state = "centcom_medical"

/area/centcom/command
	name = "\improper CentCom Command" //Central Command Command totally isn't RAS Syndrome in action.
	icon_state = "centcom_command"
	ambience = AMBIENCE_HIGHSEC

/area/centcom/main_hall
	name = "\improper Main Hallway"
	icon_state = "centcom_hallway1"

/area/centcom/bar
	name = "\improper CentCom Bar"
	icon_state = "centcom_crew"

/area/centcom/restaurant
	name = "\improper CentCom Restaurant"
	icon_state = "centcom_crew"

/area/centcom/bathroom
	name = "\improper CentCom Bathroom"
	icon_state = "centcom_crew"
	sound_env = SMALL_ENCLOSED

/area/centcom/terminal/tramfluff
	name = "Orange Line Tram"
	icon_state = "centcom_dock"
	ambience = AMBIENCE_ARRIVALS
	base_turf = /turf/simulated/floor/tiled/techfloor/grid

/area/centcom/terminal/shuttlefluff
	name = "NRV Transfer Shuttle"
	icon_state = "centcom_dock"
	ambience = AMBIENCE_ARRIVALS
	base_turf = /turf/simulated/floor/reinforced

//////// Abductor Areas ////////
/area/unknown
	requires_power = 0
	flags = RAD_SHIELDED | AREA_ALLOW_LARGE_SIZE
	icon_state = "red2"

/area/unknown/dorm1
	name = "Unknown Dorm 1"

/area/unknown/dorm2
	name = "Unknown Dorm 2"

/area/unknown/dorm3
	name = "Unknown Dorm 3"

/area/unknown/dorm4
	name = "Unknown Dorm 4"

/area/unknown/dorm5
	name = "Unknown Dorm 5"

/area/unknown/dorm6
	name = "Unknown Dorm 6"
