/*
 * Library Public Computer
 */
#define SCREEN_PUBLICONLINE "publiconline"
#define SCREEN_PUBLICARCHIVE "publicarchive"

/obj/machinery/librarycomp
	name = "visitor computer"
	desc = "A public computer to search through the archive."
	icon = 'icons/obj/library.dmi'
	icon_state = "computer"
	anchored = TRUE
	density = TRUE
	var/screenstate = SCREEN_PUBLICONLINE
	var/max_page = 1
	var/current_page = 1
	var/list/archive_cache

/obj/machinery/librarycomp/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LibraryPublicComp", name)
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/machinery/librarycomp/tgui_data(mob/user)
	var/list/data = list(
		"is_public" = TRUE,
		"screenstate" = screenstate,
		"max_page" = max_page,
		"current_page" = current_page,
		"inventory" = null
	)
	switch(screenstate)
		if(SCREEN_PUBLICARCHIVE)
			if(CONFIG_GET(flag/sql_enabled))
				data["inventory"] = archive_cache
			else
				var/list/inv = list()
				for(var/token_id, token in SSpersistence.all_books)
					if(token)
						UNTYPED_LIST_ADD(inv, tgui_add_library_token(token))
				data["inventory"] = inv

		if(SCREEN_PUBLICONLINE)
			var/list/inv = list()
			for(var/title, book in GLOB.all_books)
				UNTYPED_LIST_ADD(inv, book)
			data["inventory"] = inv

	return data

/obj/machinery/librarycomp/tgui_act(action, list/params, datum/tgui/ui)
	if(..())
		return TRUE

	switch(action)
		if("switchscreen")
			var/next_screen = params["switchscreen"]
			if(screenstate == next_screen)
				return FALSE
			switch(next_screen)
				if(SCREEN_PUBLICONLINE)
					screenstate = next_screen
					playsound(src, "keyboard", 40)
					return TRUE
				if(SCREEN_PUBLICARCHIVE)
					screenstate = next_screen
					refresh_archive_page()
					playsound(src, "keyboard", 40)
					return TRUE
			return FALSE

		if("dec_page")
			if(current_page <= 1)
				return FALSE
			current_page--
			refresh_archive_page()
			playsound(src, "keyboard", 40)
			return TRUE

		if("inc_page")
			if(current_page >= max_page)
				return FALSE
			current_page++
			refresh_archive_page()
			playsound(src, "keyboard", 40)
			return TRUE

/obj/machinery/librarycomp/attack_hand(mob/user)
	add_fingerprint(user)
	tgui_interact(user)

/obj/machinery/librarycomp/proc/refresh_archive_page()
	if(!CONFIG_GET(flag/sql_enabled))
		return FALSE
	refresh_page_count()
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

/obj/machinery/librarycomp/proc/refresh_page_count()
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

/obj/machinery/librarycomp/proc/tgui_add_library_book(obj/item/book/book)
	var/author = book.author
	if(!author)
		author = "Anonymous"

	var/list/book_data = list(
		"id" = book.type,
		"title" = book.name,
		"author" = author,
		"category" = book.libcategory,
		"protected" = TRUE,
		"unique" = book.unique,
		"ref" = "[REF(book)]",
		"type" = "[book.type]"
	)

	return book_data

/obj/machinery/librarycomp/proc/tgui_add_library_token(list/token)
	var/author = token["author"]
	if(!author)
		author = "Anonymous"

	var/list/book_data = list(
		"id" = token["uid"],
		"title" = token["title"],
		"author" = author,
		"category" = token["libcategory"],
		"deleted" = token["deleted"],
		"protected" = token["protected"], // ADMIN deletion prevention
		"ref" = token["uid"],
		"type" = "[/obj/item/book]"
	)

	return book_data

#undef SCREEN_PUBLICONLINE
#undef SCREEN_PUBLICARCHIVE
