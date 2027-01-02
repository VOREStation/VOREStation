// Areas that don't fit any of the other files, or only serve one purpose.

/area/space
	name = "\improper Space"
	icon_state = "space"
	requires_power = 1
	always_unpowered = 1
	dynamic_lighting = 0
	has_gravity = 0
	power_light = 0
	power_equip = 0
	power_environ = 0
	base_turf = /turf/space
	ambience = AMBIENCE_SPACE
	flags = AREA_FLAG_IS_NOT_PERSISTENT

/area/space/atmosalert()
	return

/area/space/fire_alert()
	return

/area/space/fire_reset()
	return

/area/space/readyalert()
	return

/area/space/partyalert()
	return

/area/airtunnel1/      // referenced in airtunnel.dm:759

/area/dummy/           // Referenced in engine.dm:261

/area/admin
	name = "\improper Admin room"
	icon_state = "start"

/area/misc/testroom
	requires_power = FALSE
	// default_gravity = STANDARD_GRAVITY
	has_gravity = TRUE
	// Mobs should be able to see inside the testroom
	// static_lighting = FALSE
	// base_lighting_alpha = 255
	name = "Test Room"
	icon_state = "test_room"
