GLOBAL_DATUM_INIT(shared_list_repository, /datum/shared_list_repository, new)

/////////////////////////////////////////////////////////////////////////////////////
// Helper proc, you should ALWAYS use this. Nothing else inside this file is intended to be used outside of it.
/////////////////////////////////////////////////////////////////////////////////////

/// Creates a shared_list datum that can be stored in a var for quick lookup. Do not qdel shared_list datums. They are global singletons stored in the shared_list_repository datum
/proc/SHAREDLIST(list/input_list)
	RETURN_TYPE(/datum/shared_list)

	// Allow clean nullpassing
	if(isnull(input_list))
		return null

	// We are already a shared list, don't bother
	if(istype(input_list, /datum/shared_list))
		return input_list

	// Treat this like a list constructor if we're passing raw list contents
	if(!islist(input_list))
		input_list = args.Copy()

	// We're not going to bother with empty lists. If you are passing one, you're not using this correctly.
	if(!length(input_list))
		return null

	// Check if we already have a sharedlist to return
	var/hash = GLOB.shared_list_repository.create_hash(input_list)
	var/datum/shared_list/get_entry = GLOB.shared_list_repository.find_shared_list(hash, length(input_list))
	if(istype(get_entry))
		return get_entry

	// Byond gets upset about returning New()ed datums directly.
	get_entry = new /datum/shared_list(input_list)
	input_list.Cut()

	return get_entry

/////////////////////////////////////////////////////////////////////////////////////
// Shared List Repo
/////////////////////////////////////////////////////////////////////////////////////
/datum/shared_list_repository
	VAR_PRIVATE/alist/all_shared_lists = alist() // nested lists, first sorted by length, then hash to avoid searching the entire list at once

/datum/shared_list_repository/proc/create_hash(list/input_list)
	// This is the slow part
	var/str_con = "[length(input_list)]"
	for(var/index = 1 to length(input_list))
		var/data_or_key = input_list[index]
		if(!input_list[data_or_key])
			str_con += "_([index])[data_or_key]"
		else
			str_con += "_([data_or_key])[input_list[data_or_key]]"
	return md5(str_con)

/datum/shared_list_repository/proc/find_shared_list(hash, size)
	RETURN_TYPE(/datum/shared_list)
	ASSERT(size, "Lists with length of 0 cannot become shared lists.")
	ASSERT(hash, "Invalid shared list hash: \"[hash]\".")

	var/alist/dict_len_list = all_shared_lists["[size]"]
	if(!dict_len_list) // We have no lists of this size
		return null
	return dict_len_list[hash]

/datum/shared_list_repository/proc/inject_list(hash, size, datum/shared_list/data)
	ASSERT(size, "Lists with length of 0 cannot become shared lists.")
	ASSERT(hash, "Invalid shared list hash: \"[hash]\".")

	var/alist/dict_len_list = all_shared_lists["[size]"]
	if(!dict_len_list) // We have no lists of this size
		dict_len_list = list()
		all_shared_lists["[size]"] = dict_len_list

	// This should be avoided, calling SHARED_LIST() will never arrive here
	if(dict_len_list[hash])
		stack_trace("Duplicated shared_list datum was created. This should not happen. Always use the global SHARED_LIST() helper proc. Do not manually create a shared_list datum.")
		qdel(data, TRUE)
		return dict_len_list[hash]

	// Otherwise this is a new datum being made
	dict_len_list[hash] = data
	return data

/////////////////////////////////////////////////////////////////////////////////////
// Shared List Entry
/////////////////////////////////////////////////////////////////////////////////////
/datum/shared_list
	VAR_PRIVATE/list/contents = list()

// These are intended to be used in a CONST CONTEXT and either rarely, or never extended/changed during gameplay. It should only be done by init for collapsing many duplicated lists into the same sharedlist datum.
/datum/shared_list/Destroy(force)
	..()
	return QDEL_HINT_LETMELIVE

/datum/shared_list/New(list/input)
	contents = input.Copy()
	var/hash = GLOB.shared_list_repository.create_hash(contents)
	GLOB.shared_list_repository.inject_list(hash, length(input), src) // Make a new hash entry

/// Adds an element or list to the content list by creating a new shared_list datum(or return an existing one if a matching list exists).
/datum/shared_list/proc/Append(input)
	RETURN_TYPE(/datum/shared_list)
	if(istype(input, /datum/shared_list))
		var/datum/shared_list/sl_input = input
		input = sl_input.get_list()
	if(!islist(input))
		input = list(input)
	var/list/appended = contents.Copy()
	appended += input
	return SHAREDLIST(appended)

/// Ors an element or list to the content list by creating a new shared_list datum(or return an existing one if a matching list exists).
/datum/shared_list/proc/Merge(input)
	RETURN_TYPE(/datum/shared_list)
	if(istype(input, /datum/shared_list))
		var/datum/shared_list/sl_input = input
		input = sl_input.get_list()
	if(!islist(input))
		input = list(input)
	var/list/mixed = contents.Copy()
	mixed |= input
	return SHAREDLIST(mixed)

/// Remove an element or list from the content list by creating a new shared_list datum(or return an existing one if a matching list exists).
/datum/shared_list/proc/Remove(input)
	RETURN_TYPE(/datum/shared_list)
	if(istype(input, /datum/shared_list))
		var/datum/shared_list/sl_input = input
		input = sl_input.get_list()
	if(!islist(input))
		input = list(input)
	var/list/remove = contents.Copy()
	remove -= input
	return SHAREDLIST(remove)

/// Set a specified element to the value provided, will create a new shared_list datum(or return an existing one if a matching list exists).
/datum/shared_list/proc/Set(key, value)
	RETURN_TYPE(/datum/shared_list)
	var/list/assignment = contents.Copy()
	assignment[key] = value
	return SHAREDLIST(assignment)

/datum/shared_list/proc/get_list()
	RETURN_TYPE(/list)
	return contents.Copy()
