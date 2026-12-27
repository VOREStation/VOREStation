// This is a wall you surround the area of your "planet" with, that makes the atmosphere inside stay within bounds, even if canisters
// are opened or other strange things occur.
/turf/unsimulated/wall/planetary
	name = "railroading"
	desc = "Choo choo!"
	icon = 'icons/turf/walls.dmi'
	icon_state = "riveted"
	opacity = 1
	density = TRUE
	alpha = 0
	blocks_air = 0

	// Set these to get your desired planetary atmosphere.
	oxygen = 0
	nitrogen = 0
	carbon_dioxide = 0
	phoron = 0
	temperature = T20C
	skip_init = FALSE

/turf/unsimulated/wall/planetary/Initialize(mapload)
	. = ..()
	SSplanets.addTurf(src)

/turf/unsimulated/wall/planetary/Destroy()
	SSplanets.removeTurf(src)
	return ..()

/turf/unsimulated/wall/planetary/proc/set_temperature(new_temperature)
	if(new_temperature == temperature)
		return
	temperature = new_temperature
	// Force ZAS to reconsider our connections because our temperature has changed
	if(connections)
		connections.erase_all()
	SSair.mark_for_update(src)

// Normal station/earth air.
/turf/unsimulated/wall/planetary/normal
	oxygen = MOLES_O2STANDARD
	nitrogen = MOLES_N2STANDARD

/turf/unsimulated/wall/planetary/firnir
	temperature = 570
	carbon_dioxide = 0.04863

/turf/unsimulated/wall/planetary/tyr
	temperature = 405
	carbon_dioxide = 0.15848

// Fairly close to Mars in terms of temperature and pressure.
/turf/unsimulated/wall/planetary/magni
	carbon_dioxide = 0.90998361
	temperature = 202

/turf/unsimulated/wall/planetary/desert
	oxygen = MOLES_O2STANDARD
	nitrogen = MOLES_N2STANDARD
	temperature = 310.92 // About 37.7C / 100F


//////////////////////////////////////////////////////////////////
// VIRGO
//////////////////////////////////////////////////////////////////
/turf/unsimulated/wall/planetary/virgo3b
	name = "facility wall"
	desc = "An eight-meter tall carbyne wall. For when the wildlife on your planet is mostly militant megacorps."
	alpha = 0xFF
	VIRGO3B_SET_ATMOS

//other set - for map building
/turf/unsimulated/wall2/planetary/virgo3b_better
	icon_state = "riveted2"

/turf/unsimulated/wall/planetary/virgo3b_better
	name = "facility wall"
	desc = "An eight-meter tall carbyne wall. For when the wildlife on your planet is mostly militant megacorps."
	alpha = 0xFF
	VIRGO3BB_SET_ATMOS

/turf/unsimulated/wall/planetary/virgo3b_unpassable
	desc = "You can't go there!"
	icon = 'icons/turf/flooring/plating.dmi'
	icon_state = ""
	name = "impassible landscape"


//////////////////////////////////////////////////////////////////
// CHOMP
//////////////////////////////////////////////////////////////////
// Wiki says it's 92.6 kPa, composition 18.1% O2 80.8% N2 1.1% trace.  We're gonna pretend trace is actually nitrogen.
/turf/unsimulated/wall/planetary/sif
	oxygen		= 114.50978 * 0.181
	nitrogen	= 114.50978 * 0.819
	temperature	= 243.15 // Roughly -30C / -22F

//High Alt Sif
/turf/unsimulated/wall/planetary/sif/alt
	temperature	= 225.15


//////////////////////////////////////////////////////////////////
// YAWNWIDER
//////////////////////////////////////////////////////////////////
/turf/unsimulated/wall/planetary/borealis2
	name = "Ice wall"
	desc = "Frigid Ice that seems to be stronger then most manmade structures."
	icon = 'icons/turf/snow.dmi'
	icon_state = "Icerock"
	alpha = 0xFF
	oxygen = 93.9542
	nitrogen = 31.3181
	carbon_dioxide = 5.21968
	temperature = 233.15

//Unsimulated mine edges
/turf/unsimulated/mineral/cryogaia
	blocks_air = TRUE
