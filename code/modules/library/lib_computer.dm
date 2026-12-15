/*
 * Library Computer
 */
#define SCREEN_HOME "home"
#define SCREEN_INVENTORY "inventory"
#define SCREEN_CHECKING "checking"
#define SCREEN_CHECKOUT "checkedout"
#define SCREEN_ONLINE "online"
#define SCREEN_ARCHIVE "archive"
#define SCREEN_BIBLE "bible"
#define SCREEN_ARCANE "arcane"

// TODO: Make this an actual /obj/machinery/computer that can be crafted from circuit boards and such
// It is August 22nd, 2012... This TODO has already been here for months.. I wonder how long it'll last before someone does something about it. // Nov 2019. Nope.
/obj/machinery/librarycomp
	name = "Check-In/Out Computer"
	desc = "Print books from the archives! (You aren't quite sure how they're printed by it, though.)"
	icon = 'icons/obj/library.dmi'
	icon_state = "computer"
	anchored = TRUE
	density = TRUE
	var/screenstate = SCREEN_HOME
	var/sortby = "author"
	var/buffer_book
	var/buffer_mob
	var/static/list/book_categories = list("Fiction", "Non-Fiction", "Adult", "Reference", "Religion")
	var/list/checkouts = list()
	var/list/inventory = list()
	var/checkoutperiod = 5 // In minutes
	var/obj/machinery/libraryscanner/scanner // Book scanner that will be used when uploading books to the Archive

	var/bibledelay = FALSE // LOL NO SPAM (1 minute delay) -- Doohl
	var/max_page = 1
	var/current_page = 1

/obj/machinery/librarycomp/Destroy()
	checkouts.Cut()
	QDEL_LIST(inventory)
	scanner = null
	. = ..()

/obj/machinery/librarycomp/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LibraryPublicComp", name)
		ui.open()

/obj/machinery/librarycomp/tgui_data(mob/user)
	var/list/data = list(
		"admin_mode" = check_rights_for(user.client, (R_ADMIN|R_MOD)),
		"screenstate" = screenstate,
		"emagged" = emagged,
		"checks" = null,
		"scanned" = null,
		"scanner_error" = "",
		"categories" = book_categories,
		"checkoutperiod" = checkoutperiod,
		"buffer_book" = buffer_book,
		"buffer_mob" = buffer_mob,
	)

	// Checkout entrys

	// Book storage
	switch(screenstate)
		if(SCREEN_CHECKOUT) // books checked out of the library
			var/list/checks = list()
			for(var/datum/borrowbook/borrowed_book as anything in checkouts)
				// for returns
				var/timetaken = world.time - borrowed_book.getdate
				timetaken /= (1 MINUTE)
				timetaken = round(timetaken)
				var/timedue = borrowed_book.duedate - world.time
				timedue /= (1 MINUTE)

				var/list/book = list(
					"bookname" = borrowed_book.bookname,
					"mobname" = borrowed_book.mobname,
					"timetaken" = round(timetaken),
					"timedue" = round(timedue),
					"ref" = REF(borrowed_book)
				)
				UNTYPED_LIST_ADD(checks, book)
			data["checks"] = checks

	// Book scanner
	if(!scanner)
		for(var/obj/machinery/libraryscanner/S in range(9))
			scanner = S
			break
	if(!scanner)
		data["scanner_error"] = "No scanner found within wireless network range."
	else if(!scanner.cache)
		data["scanner_error"] = "No data found in scanner memory."
	else
		data["scanned"] = tgui_add_library_book(scanner.cache)
	return data

/obj/machinery/librarycomp/tgui_static_data(mob/user)
	var/list/data = list(
		"inventory" = null
	)
	switch(screenstate)
		if(SCREEN_INVENTORY) // barcode scanned books for checkout
			var/list/inv = list()
			for(var/obj/item/book/book in inventory)
				UNTYPED_LIST_ADD(inv, tgui_add_library_book(book))
			data["inventory"] = inv

		if(SCREEN_ONLINE) // internal archive (hardcoded books)
			var/list/inv = list()
			for(var/title, book in GLOB.all_books)
				var/obj/item/book/our_book = book
				UNTYPED_LIST_ADD(inv, tgui_add_library_book(our_book))
			data["inventory"] = inv

		if(SCREEN_ARCHIVE) // external archive (SSpersistance database)
			var/list/inv = list()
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
						var/list/token = list(
							"id" = text2num(query.item[1]),
							"author" = query.item[2],
							"title" = query.item[3],
							"category" = query.item[4],
						)
						UNTYPED_LIST_ADD(inv, token)
				qdel(query)
			else
				for(var/token_id, token in SSpersistence.all_books)
					if(token)
						UNTYPED_LIST_ADD(inv, tgui_add_library_token(token))
			data["inventory"] = inv

	return data

/obj/machinery/librarycomp/tgui_act(action, list/params, datum/tgui/ui)
	if(..())
		return TRUE

	switch(action)
		if("switchscreen")
			playsound(src, "keyboard", 40)
			var/next_screen = params["switchscreen"]
			switch(next_screen)
				if(SCREEN_BIBLE)
					if(!bibledelay)
						new /obj/item/storage/bible(get_turf(src))
						bibledelay = TRUE
						VARSET_IN(src, bibledelay, FALSE, 1 MINUTE)
					else
						visible_message(span_infoplain(span_bold("[src]") + "'s monitor flashes, \"Bible printer currently unavailable, please wait a moment.\""))
					return TRUE
				if(SCREEN_ARCANE)
					if(emagged)
						screenstate = SCREEN_ARCANE
					return TRUE
				if(SCREEN_HOME, SCREEN_INVENTORY, SCREEN_CHECKING, SCREEN_CHECKOUT, SCREEN_ONLINE, SCREEN_ARCHIVE)
					screenstate = next_screen
					return TRUE

			return FALSE

		if("arcane_checkout")
			if(!emagged)
				return FALSE
			playsound(src, "keyboard", 40)
			new /obj/item/book/tome(get_turf(src))
			to_chat(ui.user, span_warning("Your sanity barely endures the seconds spent in the vault's browsing window. The only thing to remind you of this when you stop browsing is a dusty old tome sitting on the desk. You don't really remember printing it."))
			ui.user.visible_message(span_infoplain(span_bold("\The [ui.user]") + " stares at the blank screen for a few moments, [ui.user.p_their()] expression frozen in fear. When [ui.user.p_they()] finally awaken from it, [ui.user.p_they()] look a lot older."), 2)
			screenstate = SCREEN_HOME
			emagged = FALSE // used up
			return TRUE

		if("hardprint")
			playsound(src, "sound/machines/printer.ogg", 50, 1)
			var/list/book_entry = GLOB.all_books[params["hardprint"]]
			if(!book_entry)
				return FALSE
			var/new_path = book_entry["id"]
			if(!new_path)
				return FALSE
			var/obj/item/book/NewBook = new new_path(get_turf(src))
			NewBook.name = "Book: [NewBook.name]"
			NewBook.unique = TRUE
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

		if("editbook")
			var/new_value = sanitizeName(params["book_name"])
			if(!new_value)
				return FALSE
			if(new_value == buffer_book)
				return FALSE
			playsound(src, "keyboard", 40)
			buffer_book = new_value
			return TRUE

		if("editmob")
			var/new_value = sanitizeName(params["recipient"])
			if(!new_value)
				return FALSE
			if(new_value == buffer_mob)
				return FALSE
			playsound(src, "keyboard", 40)
			buffer_mob = new_value
			return TRUE

		if("adjust_time")
			var/new_time = params["new_time"]
			if(!isnum(new_time))
				return FALSE
			if(new_time == checkoutperiod)
				return FALSE
			playsound(src, "keyboard", 40)
			checkoutperiod = min(5, new_time)
			return TRUE

		if("checkout")
			playsound(src, "keyboard", 40)
			var/datum/borrowbook/book = new /datum/borrowbook
			book.bookname = buffer_book
			book.mobname = buffer_mob
			book.getdate = world.time
			book.duedate = world.time + (checkoutperiod * MINUTES)
			checkouts += book
			screenstate = SCREEN_CHECKOUT
			return TRUE

		if("checkin")
			var/datum/borrowbook/book = locate(params["checkin"]) in checkouts
			if(!book)
				return FALSE
			playsound(src, "keyboard", 40)
			checkouts -= book
			return TRUE

		if("delbook")
			var/datum/borrowbook/book = locate(params["delbook"]) in inventory
			if(!book)
				return FALSE
			playsound(src, "keyboard", 40)
			inventory -= book
			return TRUE

		if("quickcheck")
			var/datum/borrowbook/book = locate(params["delbook"]) in inventory
			if(!book)
				return FALSE
			playsound(src, "keyboard", 40)
			buffer_book = book.bookname
			screenstate = SCREEN_CHECKING
			return TRUE

		if("setauthor")
			if(!scanner)
				return FALSE
			var/new_author = sanitizeName(params["new_author"])
			if(!new_author)
				return FALSE
			playsound(src, "keyboard", 40)
			scanner.cache.author = new_author
			return TRUE

		if("setcategory")
			if(!scanner)
				return FALSE
			var/new_category = params["new_category"]
			if(!(new_category in book_categories))
				return FALSE
			playsound(src, "keyboard", 40)
			scanner.cache.libcategory = new_category
			return TRUE

		if("upload")
			if(!scanner?.cache)
				return FALSE

			playsound(src, "keyboard", 40)
			if(CONFIG_GET(flag/sql_enabled))
				var/datum/db_query/query = SSdbcore.NewQuery({"
					INSERT INTO [format_table_name("library")] (author, title, content, category)
					VALUES (:author, :title, :content, :category)
				"}, list(
					"author" = scanner.cache.author,
					"title" = scanner.cache.name,
					"content" = scanner.cache.dat,
					"category" = scanner.cache.libcategory
				))

				if(!query.Execute())
					to_chat(ui.user, span_warning("Book upload failed."))
					qdel(query)
					return FALSE

				qdel(query)
				to_chat(ui.user, span_notice("\"[scanner.cache.name]\" by \"[scanner.cache.author]\", Upload Complete!"))
			else
				var/datum/persistent/library_books/SSBooks = SSpersistence.persistence_datums[/datum/persistent/library_books]
				var/status = SSBooks.add_new_book(scanner.cache, ui.user.client)
				switch(status)
					if(LIBRARY_UPLOAD_STATUS_ISPROTECTED)
						to_chat(ui.user, span_notice("Uploaded book \"[scanner.cache.name]\" by \"[scanner.cache.author]\" already exists, and is protected ."))
					if(LIBRARY_UPLOAD_STATUS_SUCCESSFUL)
						to_chat(ui.user, span_notice("\"[scanner.cache.name]\" by \"[scanner.cache.author]\", Upload Complete!"))
					if(LIBRARY_UPLOAD_STATUS_REPLACED)
						to_chat(ui.user, span_notice("Replaced book \"[scanner.cache.name]\" by \"[scanner.cache.author]\"."))
					if(LIBRARY_UPLOAD_STATUS_FAILPARSE)
						to_chat(ui.user, span_warning("Upload failed to parse \"[scanner.cache.name]\" by \"[scanner.cache.author]\"."))
					if(LIBRARY_UPLOAD_STATUS_TIMEOUT)
						to_chat(ui.user, span_warning("Please wait, still processing."))
			return TRUE


		if("import_external")
			playsound(src, "sound/machines/printer.ogg", 50, 1)
			var/get_id = text2num(params["import_external"])
			if(!get_id)
				return FALSE
			if(CONFIG_GET(flag/sql_enabled))
				var/datum/db_query/query = SSdbcore.NewQuery({"
					SELECT author, title, content, category
					FROM [format_table_name("library")]
					WHERE id = :id
				"}, list(
					"id" = text2num(params["import_external"])
				))

				if(!query.Execute())
					qdel(query)
					return FALSE

				if(query.NextRow())
					var/obj/item/book/new_book = new(get_turf(src))
					new_book.author = query.item[1]
					new_book.name = query.item[2]
					new_book.dat = query.item[3]
					new_book.libcategory = query.item[4]
					new_book.unique = TRUE
				else
					to_chat(ui.user, span_warning("This book's data is invalid, please try another from the catalogue."))

				qdel(query)
			else
				var/datum/persistent/library_books/SSBooks = SSpersistence.persistence_datums[/datum/persistent/library_books]
				if(isnull(SSBooks.get_stored_book(get_id, get_turf(src))))
					to_chat(ui.user, span_warning("This book's data is invalid, please try another from the catalogue."))
			return TRUE

		if("delete_external")
			var/get_id = text2num(params["delete_external"])
			if(!get_id)
				return FALSE
			playsound(src, "keyboard", 40)
			if(CONFIG_GET(flag/sql_enabled))
				var/datum/db_query/query = SSdbcore.NewQuery({"
					DELETE FROM [format_table_name("library")]
					WHERE id = :id
					AND protected = 0
				"}, list(
					"id" = get_id
				))

				var/success = query.Execute()
				qdel(query)
				return success
			else
				var/datum/persistent/library_books/SSBooks = SSpersistence.persistence_datums[/datum/persistent/library_books]
				SSBooks.delete_stored_book(get_id)
			return TRUE

		if("restore_external")
			playsound(src, "keyboard", 40)
			if(CONFIG_GET(flag/sql_enabled))
				return FALSE // we delete directly from the DB
			else
				var/get_id = params["restore_external"]
				var/datum/persistent/library_books/SSBooks = SSpersistence.persistence_datums[/datum/persistent/library_books]
				SSBooks.restore_stored_book(get_id)
			return TRUE

		if("protect_external")
			var/get_id = text2num(params["protect_external"])
			if(!get_id)
				return FALSE
			if(!check_rights_for(ui.user.client, (R_ADMIN|R_MOD)))
				return FALSE
			playsound(src, "keyboard", 40)
			if(CONFIG_GET(flag/sql_enabled))
				var/datum/db_query/query = SSdbcore.NewQuery({"
					UPDATE [format_table_name("library")]
					SET protected = NOT protected
					WHERE id = :id
				"}, list(
					"id" = get_id
				))

				var/success = query.Execute()
				qdel(query)
				return success
			else
				var/datum/persistent/library_books/SSBooks = SSpersistence.persistence_datums[/datum/persistent/library_books]
				SSBooks.protect_stored_book(get_id)
			return TRUE

/obj/machinery/librarycomp/attack_hand(mob/user)
	add_fingerprint(user)
	tgui_interact(user)

/obj/machinery/librarycomp/emag_act(remaining_charges, mob/user)
	if (density && !emagged)
		emagged = 1
		return 1

/obj/machinery/librarycomp/attackby(obj/item/W, mob/user)
	if(istype(W, /obj/item/barcodescanner))
		var/obj/item/barcodescanner/scanner = W
		scanner.computer = src
		to_chat(user, span_notice("[scanner]'s associated machine has been set to [src]."))
		visible_message("[src] lets out a low, short blip.", range = 2)
		return
	..()

#undef SCREEN_HOME
#undef SCREEN_INVENTORY
#undef SCREEN_CHECKING
#undef SCREEN_CHECKOUT
#undef SCREEN_ONLINE
#undef SCREEN_ARCHIVE
#undef SCREEN_BIBLE
#undef SCREEN_ARCANE
