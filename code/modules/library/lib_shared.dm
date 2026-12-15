/*
 * Borrowbook datum
 */
/datum/borrowbook // Datum used to keep track of who has borrowed what when and for how long.
	var/bookname
	var/mobname
	var/getdate
	var/duedate

/proc/init_book_values(obj/item/book/book_path)
	var/author = initial(book_path.author)
	if(!author)
		author = "Anonymous"

	var/list/book = list(
		"id" = book_path,
		"title" = initial(book_path.name),
		"author" = author,
		"category" = initial(book_path.libcategory)
	)
	return book

/proc/get_all_hardcoded_book_paths()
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
	var/final_list = subtypesof(/obj/item/book/codex/lore)
	final_list += (subtypesof(/obj/item/book/custom_library) - base_genre_books)
	final_list += (subtypesof(/obj/item/book/bundle/custom_library) - base_genre_books)
	return final_list

/proc/load_books()
	// Load hardcoded library books
	var/list/booklist = list()
	for(var/obj/item/book/path as anything in get_all_hardcoded_book_paths())
		booklist[initial(path.name)] = init_book_values(path)
	return booklist
