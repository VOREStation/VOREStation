#define SMES_PER_PAGE 4

/datum/tgui_module/rcon
	name = "Power RCON"
	tgui_id = "RCON"

	var/list/known_SMESs
	var/list/known_breakers
	var/list/filtered_smeslist

	var/current_page = 1
	var/number_pages = 0

/datum/tgui_module/rcon/proc/filter_smeslist(page)
	number_pages = ceil(length(known_SMESs) / SMES_PER_PAGE)
	current_page = clamp(page, 1, max(number_pages, 1))
	var/page_index = current_page - 1

	var/lower_bound = page_index * SMES_PER_PAGE + 1
	var/upper_bound = min((page_index + 1) * SMES_PER_PAGE, length(known_SMESs))
	filtered_smeslist = null
	for(var/index = lower_bound, index <= upper_bound, index++)
		LAZYADD(filtered_smeslist, known_SMESs[index])

/datum/tgui_module/rcon/tgui_data(mob/user)
	FindDevices() // Update our devices list
	var/list/data = ..()

	filter_smeslist(current_page)

	// SMES DATA (simplified view)
	var/list/smeslist = list()
	for(var/obj/machinery/power/smes/buildable/SMES in filtered_smeslist)
		var/list/smes_data = SMES.tgui_data()
		smes_data["RCON_tag"] = SMES.RCon_tag
		smeslist.Add(list(smes_data))

	data["pages"] = number_pages
	data["current_page"] = current_page
	data["smes_info"] = smeslist

	// BREAKER DATA (simplified view)
	var/list/breakerlist[0]
	for(var/obj/machinery/power/breakerbox/BR in known_breakers)
		breakerlist.Add(list(list(
		"RCON_tag" = BR.RCon_tag,
		"enabled" = BR.on
		)))
	data["breaker_info"] = breakerlist

	return data

/datum/tgui_module/rcon/tgui_act(action, params, datum/tgui/ui)
	if(..())
		return TRUE

	switch(action)
		if("set_smes_page")
			var/page = params["index"]
			current_page = page
			. = TRUE
		if("smes_in_toggle")
			var/obj/machinery/power/smes/buildable/SMES = GetSMESByTag(params["smes"])
			if(SMES)
				SMES.toggle_input()
			. = TRUE
		if("smes_out_toggle")
			var/obj/machinery/power/smes/buildable/SMES = GetSMESByTag(params["smes"])
			if(SMES)
				SMES.toggle_output()
			. = TRUE
		if("smes_in_set")
			var/obj/machinery/power/smes/buildable/SMES = GetSMESByTag(params["smes"])
			if(SMES)
				SMES.tgui_set_io(SMES_TGUI_INPUT, params["target"], text2num(params["adjust"]))
				/* var/inputset = (tgui_input_number(ui.user, "Enter new input level (0-[SMES.input_level_max/1000] kW)", "SMES Input Power Control", SMES.input_level/1000))
				if(inputset)
					inputset *= 1000
					SMES.set_input(inputset)
				*/
			. = TRUE
		if("smes_out_set")
			var/obj/machinery/power/smes/buildable/SMES = GetSMESByTag(params["smes"])
			if(SMES)
				SMES.tgui_set_io(SMES_TGUI_OUTPUT, params["target"], text2num(params["adjust"]))
				/* var/outputset = (tgui_input_number(ui.user, "Enter new output level (0-[SMES.output_level_max/1000] kW)", "SMES Output Power Control", SMES.output_level/1000))
				if(outputset)
					outputset *= 1000
					SMES.set_input(outputset)
				SMES.set_output(outputset) */
			. = TRUE
		if("toggle_breaker")
			var/obj/machinery/power/breakerbox/toggle = null
			for(var/obj/machinery/power/breakerbox/breaker in known_breakers)
				if(breaker.RCon_tag == params["breaker"])
					toggle = breaker
			if(toggle)
				if(toggle.update_locked)
					to_chat(ui.user, "The breaker box was recently toggled. Please wait before toggling it again.")
				else
					toggle.auto_toggle()
			. = TRUE


// Proc: GetSMESByTag()
// Parameters: 1 (tag - RCON tag of SMES we want to look up)
// Description: Looks up and returns SMES which has matching RCON tag
/datum/tgui_module/rcon/proc/GetSMESByTag(tag)
	if(!tag)
		return

	for(var/obj/machinery/power/smes/buildable/S in known_SMESs)
		if(S.RCon_tag == tag)
			return S

// Proc: FindDevices()
// Parameters: None
// Description: Refreshes local list of known devices.
/datum/tgui_module/rcon/proc/FindDevices()
	known_SMESs = null
	known_breakers = null

	var/list/smes_by_tag = list()

	var/z = get_z(tgui_host())
	var/list/map_levels = using_map.get_map_levels(z)

	for(var/obj/machinery/power/smes/buildable/SMES in GLOB.smeses)
		if(!(SMES.z in map_levels))
			continue
		if(SMES.RCon_tag && (SMES.RCon_tag != "NO_TAG") && SMES.RCon)
			smes_by_tag[SMES.RCon_tag] = SMES

	// Sort here, before paging, so the order is alphabetical across every page instead of only within one
	sortTim(smes_by_tag, GLOBAL_PROC_REF(cmp_text_asc), TRUE)
	for(var/tag in smes_by_tag)
		LAZYADD(known_SMESs, smes_by_tag[tag])

	var/list/breaker_by_tag = list()
	for(var/obj/machinery/power/breakerbox/breaker in GLOB.machines)
		if(!(breaker.z in map_levels))
			continue
		if(breaker.RCon_tag != "NO_TAG")
			breaker_by_tag[breaker.RCon_tag] = breaker

	sortTim(breaker_by_tag, GLOBAL_PROC_REF(cmp_text_asc), TRUE)
	for(var/tag in breaker_by_tag)
		LAZYADD(known_breakers, breaker_by_tag[tag])

/datum/tgui_module/rcon/ntos
	ntos = TRUE

/datum/tgui_module/rcon/robot
/datum/tgui_module/rcon/robot/tgui_state(mob/user)
	return GLOB.tgui_self_state

#undef SMES_PER_PAGE
