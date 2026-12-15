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
	var/max_page = 1
	var/current_page = 1
	var/static/list/archive_cache = list()

/obj/machinery/librarypubliccomp/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LibraryPublicComp", name)
		ui.open()

/obj/machinery/librarypubliccomp/tgui_data(mob/user)
	var/list/data = list(
		"is_public" = TRUE,
		"screenstate" = screenstate,
		"max_page" = max_page,
		"current_page" = current_page
	)
	return data

/obj/machinery/librarypubliccomp/tgui_static_data(mob/user)
	var/list/data = ..()
	var/list/inv = list()

	switch(screenstate)
		if(SCREEN_PUBLICARCHIVE)
			if(CONFIG_GET(flag/sql_enabled))
				var/offset = (current_page - 1) * LIBRARY_PAGE_ENTRIES

				var/datum/db_query/query = SSdbcore.NewQuery({"
					SELECT id, author, title, category, protected
					FROM [format_table_name("library")]
					ORDER BY title ASC
					LIMIT :limit OFFSET :offset
				"}, list(
					"limit" = entries_per_page,
					"offset" = offset
				))

				if(query.Execute())
					while(query.NextRow())
						var/list/book = list(
							"id" = text2num(query.item[1]),
							"author" = query.item[2],
							"title" = query.item[3],
							"category" = query.item[4],
						)

						UNTYPED_LIST_ADD(inv, book)

				qdel(query)

				var/datum/db_query/query = SSdbcore.NewQuery({"
					SELECT COUNT(*)
					FROM [format_table_name("library")]
				"})

				if(query.Execute() && query.NextRow())
					var/total_entries = text2num(query.item[1])
					max_page = max(1, round((total_entries + LIBRARY_PAGE_ENTRIES - 1) / LIBRARY_PAGE_ENTRIES))

				qdel(query)

				current_page = clamp(current_page, 1, max_page)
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

		if("dec_page")
			if(current_page <= 1)
				return FALSE
			current_page--
			playsound(src, "keyboard", 40)
			return TRUE

		if("inc_page")
			if(current_page >= max_page)
				return FALSE
			current_page++
			playsound(src, "keyboard", 40)
			return TRUE

/obj/machinery/librarypubliccomp/attack_hand(mob/user)
	add_fingerprint(user)
	tgui_interact(user)

/obj/machinery/librarypubliccomp/proc/refresh_archive_page()
	var/offset = (current_page - 1) * LIBRARY_PAGE_ENTRIES
	var/list/new_cache = list()

	var/datum/db_query/query = SSdbcore.NewQuery({"
		SELECT id, author, title, category, protected
		FROM [format_table_name("library")]
		ORDER BY title ASC
		LIMIT :limit OFFSET :offset
	"}, list(
		"limit" = LIBRARY_PAGE_ENTRIES,
		"offset" = offset
	))

	if(!query.Execute())
		qdel(query)
		return FALSE

	while(query.NextRow())
		var/list/book = list(
			"id" = query.item[1],
			"author" = query.item[2],
			"title" = query.item[3],
			"category" = query.item[4],
			"protected" = text2num(query.item[5]),
			"unique" = TRUE,
			"type" = "[/obj/item/book]"
		)

		UNTYPED_LIST_ADD(new_cache, book)

	qdel(query)

	archive_cache = new_cache

	return TRUE

/obj/machinery/librarypubliccomp/proc/refresh_page_count()
	var/datum/db_query/query = SSdbcore.NewQuery({"
		SELECT COUNT(*)
		FROM [format_table_name("library")]
	"})

	if(!query.Execute())
		qdel(query)
		return FALSE

	if(query.NextRow())
		var/total_entries = text2num(query.item[1])
		max_page = max(1, round((total_entries + LIBRARY_PAGE_ENTRIES - 1) / LIBRARY_PAGE_ENTRIES))

	qdel(query)

	current_page = clamp(current_page, 1, max_page)

	return TRUE

#undef SCREEN_PUBLICONLINE
#undef SCREEN_PUBLICARCHIVE
