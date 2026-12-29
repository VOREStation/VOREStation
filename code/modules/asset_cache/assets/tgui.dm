// If you use a file(...) object, instead of caching the asset it will be loaded from disk every time it's requested.
// This is useful for development, but not recommended for production.
// And if TGS is defined, we're being run in a production environment.

#ifdef TGS
/datum/asset/simple/tgui
	keep_local_name = FALSE
	assets = list(
		"tgui.bundle.js" = "tgui/public/tgui.bundle.js",
		"tgui-vendor.bundle.js" = "tgui/public/tgui-vendor.bundle.js",
		"tgui-interfaces.bundle.js" = "tgui/public/tgui-interfaces.bundle.js",
		"tgui.bundle.css" = "tgui/public/tgui.bundle.css",
	)

/datum/asset/simple/tgui_panel
	keep_local_name = FALSE
	assets = list(
		"tgui-panel.bundle.js" = "tgui/public/tgui-panel.bundle.js",
		"tgui-panel.bundle.css" = "tgui/public/tgui-panel.bundle.css",
	)

#else
/datum/asset/simple/tgui
	keep_local_name = TRUE
	assets = list(
		"tgui.bundle.js" = file("tgui/public/tgui.bundle.js"),
		"tgui-vendor.bundle.js" = file("tgui/public/tgui-vendor.bundle.js"),
		"tgui-interfaces.bundle.js" = file("tgui/public/tgui-interfaces.bundle.js"),
		"tgui.bundle.css" = file("tgui/public/tgui.bundle.css"),
	)

/datum/asset/simple/tgui_panel
	keep_local_name = TRUE
	assets = list(
		"tgui-panel.bundle.js" = file("tgui/public/tgui-panel.bundle.js"),
		"tgui-panel.bundle.css" = file("tgui/public/tgui-panel.bundle.css"),
	)

#endif

/// Source maps for the tgui bundles, so crash screens show real file:line stacks.
/// CDN transport only: there the client fetches a map after a crash, while plain BYOND transfer would push megabytes of maps to every player up front.
/datum/asset/simple/tgui_source_maps
	keep_local_name = TRUE

/datum/asset/simple/tgui_source_maps/register()
	if(istype(SSassets.transport, /datum/asset_transport/webroot))
		for(var/map_name in list("tgui.bundle.js.map", "tgui-vendor.bundle.js.map", "tgui-interfaces.bundle.js.map", "tgui-panel.bundle.js.map"))
			if(fexists("tgui/public/[map_name]"))
				assets[map_name] = file("tgui/public/[map_name]")
	return ..()

// Let TGUI use all of our custom fonts
/datum/asset/simple/namespaced/tgui_extra_fonts
	assets = list(
		"Grand9K_Pixel.ttf" = file("interface/fonts/Grand9K_Pixel.ttf"),
		"Pixellari.ttf" = file("interface/fonts/Pixellari.ttf"),
		"TinyUnicode.ttf" = file("interface/fonts/TinyUnicode.ttf"),
		"VCR_OSD_Mono.ttf" = file("interface/fonts/VCR_OSD_Mono.ttf"),
	)

	parents = list(
		"fonts.css" = file("interface/fonts/fonts.css"),
	)
