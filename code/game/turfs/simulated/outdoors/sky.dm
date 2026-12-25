// A simple turf to fake the appearance of flying.
/turf/simulated/sky
	name = "sky"
	desc = "Hope you don't have a fear of heights."
	icon = 'icons/turf/floors.dmi'
	icon_state = "sky_slow"
	outdoors = OUTDOORS_YES

	// Assume there's a vacuum for the purposes of avoiding active edges at initialization, as well as ZAS fun if a window breaks.
	oxygen = 0
	carbon_dioxide = 0
	nitrogen = 0
	phoron = 0
	var/sky_color_override = null

/turf/simulated/sky/Initialize(mapload, color = "#FFFFFF")
	. = ..()
	//SSplanets.addTurf(src)    VOREStation edit - Handled by parent
	if(sky_color_override)
		color = sky_color_override
	set_light(2, 2, color)

/turf/simulated/sky/north
	dir = NORTH

/turf/simulated/sky/south
	dir = SOUTH

/turf/simulated/sky/east
	dir = EAST

/turf/simulated/sky/west
	dir = WEST



/turf/simulated/sky/moving
	icon_state = "sky_fast"

/turf/simulated/sky/moving/north
	dir = NORTH

/turf/simulated/sky/moving/south
	dir = SOUTH

/turf/simulated/sky/moving/east
	dir = EAST

/turf/simulated/sky/moving/west
	dir = WEST


// Borealis2
/turf/simulated/sky/borealis2
	sky_color_override = "#E0FFFF"

/turf/simulated/sky/snowscroll
	name = "snow transit"
	icon = 'icons/turf/transit_vr.dmi'
	icon_state = "snow_ns"
	sky_color_override = "#E0FFFF"
