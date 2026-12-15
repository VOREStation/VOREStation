/*
 * Library Public Computer
 */
#define SCREEN_PUBLICONLINE "publiconline"
#define SCREEN_PUBLICARCHIVE "publicarchive"

/obj/machinery/librarypubliccomp
	name = "visitor computer"
	icon = 'icons/obj/library.dmi'
	icon_state = "computer"
	anchored = TRUE
	density = TRUE
	var/screenstate = SCREEN_PUBLICARCHIVE

/obj/machinery/librarypubliccomp/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LibraryPublicComp", name)
		ui.open()

/obj/machinery/librarypubliccomp/tgui_data(mob/user)
	var/list/data = list(
		"is_public" = TRUE,
		"screenstate" = screenstate
	)
	return data

/obj/machinery/librarypubliccomp/tgui_static_data(mob/user)
	var/list/data = ..()
	var/list/inv = list()

	switch(screenstate)
		if(SCREEN_PUBLICARCHIVE)
			if(CONFIG_GET(flag/sql_enabled))
				var/datum/db_query/query = SSdbcore.NewQuery(
					"SELECT id, author, title, content, category FROM library"
				)

				if(query.Execute())
					while(query.NextRow())
						var/list/book = list(
							"id" = text2num(query.item[1]),
							"author" = query.item[2],
							"title" = query.item[3],
							"content" = query.item[4],
							"category" = query.item[5],
						)

						UNTYPED_LIST_ADD(inv, book)

				qdel(query)
			else
				for(var/token_id, token in SSpersistence.all_books)
					if(token)
						UNTYPED_LIST_ADD(inv, tgui_add_library_token(token))

		if(SCREEN_PUBLICONLINE)
			for(var/title, book in GLOB.all_books)
				UNTYPED_LIST_ADD(inv, book)

	data["inventory"] = inv
	return data

/obj/machinery/librarypubliccomp/tgui_act(action, list/params, datum/tgui/ui)
	if(..())
		return TRUE

	switch(action)
		if("switchscreen")
			playsound(src, "keyboard", 40)
			var/next_screen = params["switchscreen"]
			if(next_screen == SCREEN_PUBLICARCHIVE || next_screen == SCREEN_PUBLICONLINE)
				screenstate = next_screen
			return TRUE

		if("inv_page")
			playsound(src, "keyboard", 40)
			return TRUE

/obj/machinery/librarypubliccomp/attack_hand(mob/user)
	add_fingerprint(user)
	tgui_interact(user)

#undef SCREEN_PUBLICONLINE
#undef SCREEN_PUBLICARCHIVE
