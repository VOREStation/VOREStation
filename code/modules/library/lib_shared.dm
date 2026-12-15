/*
 * Borrowbook datum
 */
/datum/borrowbook // Datum used to keep track of who has borrowed what when and for how long.
	var/bookname
	var/mobname
	var/getdate
	var/duedate

/proc/tgui_add_library_book(obj/item/book/book)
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

/proc/tgui_add_library_token(list/token)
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

/proc/init_book_values(obj/item/book/book_path)
	var/author = initial(book_path.author)
	if(!author)
		author = "Anonymous"

	var/list/book = list(
		"id" = book_path,
		"title" = initial(book_path.name),
		"category" = initial(book_path.libcategory),
		"author" = author
	)
	return book

/proc/load_books()
	// Load hardcoded library books
	var/list/base_genre_books = list(
		/obj/item/book/custom_library/fiction,
		/obj/item/book/custom_library/nonfiction,
		/obj/item/book/custom_library/reference,
		/obj/item/book/custom_library/religious,
		/obj/item/book/bundle/custom_library/fiction,
		/obj/item/book/bundle/custom_library/nonfiction,
		/obj/item/book/bundle/custom_library/reference,
		/obj/item/book/bundle/custom_library/religious
		)

	var/list/booklist = list()
	for(var/obj/item/book/path as anything in subtypesof(/obj/item/book/codex/lore))
		booklist[initial(path.name)] = init_book_values(path)
	for(var/obj/item/book/path as anything in subtypesof(/obj/item/book/custom_library) - base_genre_books)
		booklist[initial(path.name)] = init_book_values(path)
	for(var/obj/item/book/path as anything in subtypesof(/obj/item/book/bundle/custom_library) - base_genre_books)
		booklist[initial(path.name)] = init_book_values(path)

	return booklist
