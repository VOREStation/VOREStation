/// Test all hardcoded books are valid and unique
/datum/unit_test/hardcoded_book_validity

/datum/unit_test/hardcoded_book_validity/Run()
	var/failed = FALSE
	var/list/used_titles = list()
	for(var/obj/item/book/path as anything in get_all_hardcoded_book_paths())
		if(used_titles in initial(path.name))
			TEST_ASSERT(initial(path.name), "[path] : Hardcoded Book - Name already in use.")
			failed = TRUE
		if(initial(path.name) != initial(path.title))
			TEST_ASSERT(initial(path.name), "[path] : Hardcoded Book - Name did not match title.")
			failed = TRUE
		if(isnull(initial(path.dat)))
			TEST_ASSERT(initial(path.name), "[path] : Hardcoded Book - Did not have any contents.")
			failed = TRUE
		if(!icon_exists(initial(path.icon), initial(path.icon_state)))
			TEST_ASSERT(initial(path.name), "[path] : Hardcoded Book - Did not have a valid icon or icon_state.")
			failed = TRUE
		used_titles += initial(path.name)

	if(failed)
		TEST_FAIL("A hardcoded book had invalid data")
