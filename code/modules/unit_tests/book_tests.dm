/// Test all hardcoded books are valid and unique
/datum/unit_test/hardcoded_book_validity

/datum/unit_test/hardcoded_book_validity/Run()
	var/failed = FALSE
	var/list/used_titles = list()
	for(var/obj/item/book/path as anything in get_all_hardcoded_book_paths())
		if(initial(path.name) in used_titles)
			TEST_NOTICE(src,"[path] : Hardcoded Book - Name \"[initial(path.name)]\" already in use.")
			failed = TRUE
		if(initial(path.name) != initial(path.title))
			TEST_NOTICE(src, "[path] : Hardcoded Book - Name \"[initial(path.name)]\" did not match title \"[initial(path.title)]\".")
			failed = TRUE
		if(is_type_in_list(path, typesof(/obj/item/book/bundle)))
			var/obj/item/book/bundle/bun_path = path
			if(!length(initial(bun_path.pages)))
				TEST_NOTICE(src, "[bun_path] : Hardcoded Book - Did not have any contents.")
				failed = TRUE
		else if(isnull(initial(path.dat)))
			TEST_NOTICE(src, "[path] : Hardcoded Book - Did not have any contents.")
			failed = TRUE
		if(!icon_exists(initial(path.icon), initial(path.icon_state)))
			TEST_NOTICE(src, "[path] : Hardcoded Book - Did not have a valid icon or icon_state.")
			failed = TRUE
		used_titles += initial(path.name)

	if(failed)
		TEST_FAIL("A hardcoded book had invalid data")
