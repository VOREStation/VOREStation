#define Z_LEVEL_LIGHTING_TEST 1

/datum/map/lighting_test
	name = "Lighting_test"
	full_name = "Lighting Test"
	path = "lighting_test"

	lobby_screens = list('html/lobby/logo2.png')
	id_hud_icons = 'icons/mob/hud_jobs_vr.dmi'

	accessible_z_levels = list("1" = 100)
	base_turf_by_z = list("1" = /turf/space)
	use_overmap = FALSE
	zlevel_datum_type = /datum/map_z_level/lighting_test

	station_name = "Lighting Test"
	station_short = "Lighting Test"
	dock_name = "Lighting Test CC"
	boss_name = "Central Command"
	boss_short = "CentCom"
	company_name = "NanoTrasen"
	company_short = "NT"
	starsys_name = "Lighting Test"

	allowed_spawns = list("Arrivals Shuttle")

/datum/map/lighting_test/New()
	..()
	SSticker.start_immediately = TRUE

/datum/map/lighting_test/perform_map_generation()
	return 1

/datum/map_z_level/lighting_test/station
	z = Z_LEVEL_LIGHTING_TEST
	name = "Lighting Test"
	flags = MAP_LEVEL_STATION|MAP_LEVEL_CONTACT|MAP_LEVEL_PLAYER|MAP_LEVEL_CONSOLES|MAP_LEVEL_XENOARCH_EXEMPT

/obj/effect/fake_sun/lighting_test
	advanced_lighting = TRUE
	possible_light_setups = list(list("brightness" = 1, "color" = "#FFFFFF"))

/area/lighting_test
	name = "Lighting Test"
	icon_state = "yellow"
	requires_power = FALSE

/area/lighting_test/yard
	name = "Lighting Test Yard"
	icon_state = "green"

/area/lighting_test/dark
	name = "Lighting Test Dark Room"
	icon_state = "dark"

/area/lighting_test/switch_room
	name = "Lighting Test Switch Room"
	icon_state = "blue"

/area/lighting_test/color_room
	name = "Lighting Test Color Room"
	icon_state = "purple"

/area/lighting_test/hall
	name = "Lighting Test Hall"
	icon_state = "hallC"

/area/lighting_test/field
	name = "Lighting Test Field"
	icon_state = "red"
