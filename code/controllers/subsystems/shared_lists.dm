/**
 * 	SHARED LISTS
 *
 *
 * OUTLINE:
 *
 * Byond lists are expensive, and scale linearly with every instance of an object created.
 * This is because each list is it's own type of byond internal object. Which is why they also
 * pass by reference when used as arguments.
 *
 * Unfortunately, this means that if you have several hundred to thousand datums for things like
 * player markings. You quickly run into a horrifying scaling issue. Every datum will multiply
 * the number of lists that exist, even if those lists have exactly the same content. Once again
 * just like our sprite_accessory marking datums.
 *
 * This system is an attempt to fix that, however, if a better method to do those tasks exists
 * it should be chosen instead. Shared lists are meant for places where massive large scale system
 * changes would not be possible, or would be outright impossible to do ex: markings can't be moved
 * to things like bitflags for species easily without ripping out so many other systems it's unfeasible.
 *
 *
 * USAGE GUIDE:
 *
 * Shared lists primarily use the SHAREDLIST() helper proc. This proc converts lists into a
 * returned shared_list datum. When you pass two lists with the same contents into SHAREDLIST()
 * the second list will instead be discarded, and the proc will return the first datum constructed
 * of that list! This is done by hashing the contents on both lists, and storing the first list
 * by its hash as an id. Then doing a lookup on all future calls.
 *
 * Once a list is converted into a shared_list datum, it is not neccessary to call SHAREDLIST()
 * again. Using get_list() on the shared_list datum will return a copy of the list for local use.
 * If you need to update the list for some reason, the local copy of your now edited list should be
 * run back through SHAREDLIST(), and the new datum should replace the old one your object was holding.
 *
 * The above behavior is also performed when you call Append(), Merge(), Set() and Remove() on the
 * shared_list datum. It will return a new shared_list datum with the modified contents. If a list with
 * the same contents already existed, it will return the already existing shared_list datum! The returned
 * shared_list datum should replace the previous shared_list your object was holding.
 *
 *
 * IMPORTANT:
 *
 * Shared lists should be used for situations where an object has many MANY instances with lists that
 * are not (or rarely) altered. For instance, the allowed contents of a storage item, or the allowed
 * species of a marking or clothing. These lists are almost or never altered, and can easily be converted
 * into just a single shared_list in memory that all the objects point to.
 *
 * Shared lists SHOULD NEVER be used for anything directly player facing. Where players can continually make
 * new permutations of a list without limit. If a limit is reasonable (ex: players can only select a
 * combination of species) you should consider the number of possible permutations before using a shared_list
 * as the solution. As:
 *
 * !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
 * !!!!SHARED LISTS ARE NOT REMOVED FROM MEMORY ONCE CREATED!!!!
 * !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
 *
 *
 * IMPLEMENTATION:
 *
 * Shared lists rely on the length and content hash of the list provided. When SHAREDLIST() is called it
 * looks to see if the list already exists in all_shared_lists, this alist is sorted by list length first.
 * Each list length entry contains an alist with the list keys being the hash of the list, and the value being
 * the list itself.
 *
 * If no entry exists, the hash and list will be stored, and a new shared_list datum will be created. Using
 * Append(), Merge(), Set(), or Remove() will perform the same hashing and lookup. Returning the datum found
 * or the datum created. These procs should be avoided if possible. If you are running into many situations
 * where your shared_list is modified. Consider using a normal list, or rethinking your code entirely.
 *
 * The internal list of a shared_list should never be directly modifier, as it's length and hash are both
 * used for indexing in the list cache. The list returned by get_list() is a COPY of the stored list, and
 * does NOT have any risk of damage to the shared_list datum's list.
 *
 * The shared list subsystem contains an all_potential_lists_made var. This is incremented whenever a list
 * is converted into a shared_list. On startup this should reflect the number of lists that have been
 * compressed into the shared_list_count of shared_list datums. The shared_list_count is incremented up
 * for every UNIQUE shared_list that exists, and not just the number of converted lists.
 */


SUBSYSTEM_DEF(shared_lists)
	name = "Shared Lists"
	flags = SS_NO_INIT | SS_NO_FIRE
	var/list/stats
	var/static/shared_list_count = 0
	var/static/all_potential_lists_made = 0
	VAR_PRIVATE/alist/all_shared_lists = alist() // nested lists, first sorted by length, then hash to avoid searching the entire list at once

/datum/controller/subsystem/shared_lists/PreInit()
	stats = list()

/datum/controller/subsystem/shared_lists/Shutdown()
	WRITE_LOG("[GLOB.log_directory]-sharedlist.log", render_stats(stats))

/datum/controller/subsystem/shared_lists/Recover()
	stats = SSshared_lists.stats

/datum/controller/subsystem/shared_lists/stat_entry(msg)
	msg = "L: [shared_list_count] | G: [length(all_shared_lists)] | Sv: [all_potential_lists_made]"
	. = ..()

/// This is the most expensive proc here. Any optimizations to the hashing will easily impact performance. As this gets run atleast 50k times during init to collapse all the duplicate lists together into around 400ish shared list datums. The compression is wild, but at an init cost...
/datum/controller/subsystem/shared_lists/proc/create_hash(list/input_list, unique_flag)
	// This is the slow part
	var/str_con = "[length(input_list)]"
	if(unique_flag) // This exists so that vv can still edit items with shared lists by flagging it as unique first
		str_con = "_|[world.time]x[all_potential_lists_made]|"
	for(var/index = 1 to length(input_list))
		var/data_or_key = input_list[index]
		if(!input_list[data_or_key])
			str_con += "_([index])[data_or_key]"
		else
			str_con += "_([data_or_key])[input_list[data_or_key]]"
	return md5(str_con)

/// Returns an existing shared_list datum if one exists. If not returns null.
/datum/controller/subsystem/shared_lists/proc/find_shared_list(hash, size)
	RETURN_TYPE(/datum/shared_list)
	ASSERT(size, "Lists with length of 0 cannot become shared lists.")
	ASSERT(hash, "Invalid shared list hash: \"[hash]\".")

	var/alist/dict_len_list = all_shared_lists["[size]"]
	if(!dict_len_list) // We have no lists of this size
		return null
	return dict_len_list[hash]

/// Adds a shared_list datum to the cache. This is for INTERNAL USE, and should not be called directly.
/datum/controller/subsystem/shared_lists/proc/inject_list(hash, size, datum/shared_list/data)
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

/// Forces a shared_list to be destroyed. This should not happen under normal conditions.
/datum/controller/subsystem/shared_lists/proc/destroy_list(hash, size)
	var/alist/dict_len_list = all_shared_lists["[size]"]
	if(!dict_len_list) // We have no lists of this size
		return
	var/datum/shared_list/entry = dict_len_list[hash]
	if(!QDELETED(entry))
		qdel(entry, TRUE)
	dict_len_list -= hash


/////////////////////////////////////////////////////////////////////////////////////
// Shared List Entry
/////////////////////////////////////////////////////////////////////////////////////
/datum/shared_list
	VAR_PRIVATE/hash
	VAR_PRIVATE/is_unique = FALSE
	VAR_PRIVATE/list/contents = list()

// These are intended to be used in a CONST CONTEXT and either rarely, or never extended/changed during gameplay. It should only be done by init for collapsing many duplicated lists into the same sharedlist datum.
/datum/shared_list/New(list/input, precalculated_hash = null, make_unique = FALSE)
	contents = input.Copy()
	is_unique = make_unique
	if(precalculated_hash)
		hash = precalculated_hash
	else
		hash = SSshared_lists.create_hash(contents, is_unique)
	SSshared_lists.inject_list(hash, length(input), src) // Make a new hash entry
	SSshared_lists.shared_list_count++

/datum/shared_list/Destroy(force)
	. = ..()
	if(force)
		SSshared_lists.destroy_list(hash, length(contents))
		SSshared_lists.shared_list_count--
		contents.Cut()
		return
	return QDEL_HINT_LETMELIVE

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

// VV handling for event gremlins
/datum/shared_list/can_vv_get(var_name)
	. = ..()

/datum/shared_list/vv_edit_var(var_name, var_value)
	if(!is_unique) // Forbid editing unless we are unique
		return FALSE
	if(var_name == NAMEOF(src, is_unique))
		return FALSE
	return TRUE

/datum/shared_list/CanProcCall(procname)
	return is_unique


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
	if(!islist(input_list) && !isalist(input_list))
		input_list = args.Copy()

	// We're not going to bother with empty lists. If you are passing one, you're not using this correctly.
	if(!length(input_list))
		return null

	STAT_START_STOPWATCH
	// Check if we already have a sharedlist to return
	SSshared_lists.all_potential_lists_made++
	var/hash = SSshared_lists.create_hash(input_list, FALSE)
	var/datum/shared_list/get_entry = SSshared_lists.find_shared_list(hash, length(input_list))
	if(istype(get_entry))
		return get_entry

	// Byond gets upset about returning New()ed datums directly.
	get_entry = new /datum/shared_list(input_list, hash, FALSE)
	STAT_STOP_STOPWATCH
	STAT_LOG_ENTRY(SSshared_lists.stats, "[length(input_list)]_[hash]")
	input_list.Cut()

	return get_entry
