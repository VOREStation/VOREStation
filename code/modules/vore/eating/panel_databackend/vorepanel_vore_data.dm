#define CONTROL_TAB 0
#define DESCRIPTIONS_TAB 1
#define OPTIONS_TAB 2
#define SOUNDS_TAB 3
#define VISUALS_TAB 4
#define INTERACTIONS_TAB 5
#define CONTENTS_TAB 6
#define LIQUID_OPTIONS_TAB 7

/datum/vore_look/proc/get_vorebellies(mob/owner, full_data = TRUE)
	var/list/our_bellies = list()
	for(var/obj/belly/B as anything in owner.vore_organs)
		var/list/belly_data = list()
		belly_data += list(
			"name" = B.belly_data.name,
			"display_name" = B.belly_data.display_name,
			"ref" = "\ref[B]"
		)
		if(full_data)
			belly_data += list(
				"selected" = (B == owner.vore_selected),
				"digest_mode" = B.belly_data.digest_mode,
				"contents" = LAZYLEN(B.contents),
				"prevent_saving" = B.prevent_saving
			)
		UNTYPED_LIST_ADD(our_bellies, belly_data)
	return our_bellies

/datum/vore_look/proc/get_inside_data(mob/owner)
	var/atom/hostloc = owner.loc
	// Allow VorePanel to show pred belly details even while indirectly inside
	if(isliving(owner))
		var/mob/living/H = owner
		hostloc = H.surrounding_belly()
	if(!isbelly(hostloc))
		return list()

	var/obj/belly/inside_belly = hostloc
	var/mob/living/pred = inside_belly.owner

	var/inside_desc = "No description."
	if(owner.absorbed && inside_belly.belly_data.absorbed_desc)
		inside_desc = inside_belly.belly_data.absorbed_desc
	else if(inside_belly.belly_data.desc)
		inside_desc = inside_belly.belly_data.desc

	if(inside_desc != "No description.")
		inside_desc = inside_belly.belly_format_string(inside_desc, owner, use_first_only = TRUE)

	var/list/inside_contents = list()
	for(var/atom/movable/O in inside_belly)
		if(O == owner)
			continue

		var/list/info = list(
			"name" = "[O]",
			"absorbed" = FALSE,
			"stat" = 0,
			"ref" = "\ref[O]",
			"outside" = FALSE,
			"our_type" = "Item",
			"damage" = 1
		)
		if(show_pictures) //disables icon mode
			if(inside_belly.contents.len <= max_icon_content)
				icon_overflow = FALSE
				info["icon"] = cached_nom_icon(O)
			else
				icon_overflow = TRUE
		if(isliving(O))
			var/mob/living/M = O
			info["stat"] = M.stat
			info["our_type"] = "Living"
			if(M.absorbed)
				info["absorbed"] = TRUE
			info["damage"] = M.health / M.maxHealth
			info["nutrition"] = M.nutrition
		else if(isitem(O))
			var/obj/item/our_item = O
			if(!isnull(our_item.digest_stage))
				info["damage"] = our_item.digest_stage / our_item.w_class

		UNTYPED_LIST_ADD(inside_contents, info)

	var/list/inside = list(
		"absorbed" = owner.absorbed,
		"belly_name" = inside_belly.get_belly_name(),
		"belly_mode" = inside_belly.belly_data.digest_mode,
		"desc" = inside_desc,
		"pred" = pred,
		"ref" = "\ref[inside_belly]",
		"liq_lvl" = inside_belly.reagents.total_volume,
		"liq_reagent_type" = inside_belly.belly_data.reagent_chosen,
		"liuq_name" = inside_belly.belly_data.reagent_name,
		"contents" = inside_contents
	)

	return inside

/datum/vore_look/proc/get_prey_abilities(mob/owner, obj/belly/inside_belly)
	if(!istype(inside_belly))
		return null

	var/list/abilities = list()
	if(inside_belly.belly_data.mode_flags & DM_FLAG_ABSORBEDVORE)
		UNTYPED_LIST_ADD(abilities, list("name" = "devour_as_absorbed", "available" = owner.absorbed))
	return abilities

/datum/vore_look/proc/get_intent_data(mob/owner, obj/belly/inside_belly)
	if(!isbelly(inside_belly))
		return null

	return list(
		"active" = inside_belly.belly_data.escapable == B_ESCAPABLE_INTENT,
		"current_intent" = owner.a_intent,
		"help" = !!inside_belly.belly_data.belchchance,
		"disarm" = (inside_belly.belly_data.transferchance && inside_belly.belly_data.transferlocation) || (inside_belly.belly_data.transferchance_secondary && inside_belly.belly_data.transferlocation_secondary),
		"grab" = (inside_belly.belly_data.absorbchance && inside_belly.belly_data.digest_mode != DM_ABSORB) || (inside_belly.belly_data.digestchance && inside_belly.belly_data.digest_mode != DM_DIGEST) || (inside_belly.belly_data.selectchance && inside_belly.belly_data.digest_mode != DM_SELECT),
		"harm" = !!inside_belly.belly_data.escapechance
	)

/datum/vore_look/proc/get_host_mobtype(mob/owner)
	var/list/host_mobtype = list("is_cyborg" = FALSE, "is_vore_simple_mob" = FALSE)
	if(isrobot(owner))
		host_mobtype["is_cyborg"] = TRUE
	else if(istype(owner, /mob/living/simple_mob/vore))	//So far, this does nothing. But, creating this for future belly work
		host_mobtype["is_vore_simple_mob"] = TRUE
	return host_mobtype

/datum/vore_look/proc/get_selected_data(mob/owner)
	var/list/selected_list = null
	if(owner.vore_selected)
		var/obj/belly/selected = owner.vore_selected
		selected_list = list(
							"belly_name" = selected.belly_data.name,
							"display_name" = selected.belly_data.display_name
							)
		switch(active_vore_tab)
			if(CONTROL_TAB)
				var/list/addons = list()
				var/list/vore_pref_type_list = list()
				for(var/flag_name in selected.mode_flag_list)
					UNTYPED_LIST_ADD(addons, list("label" = flag_name, "selection" = selected.belly_data.mode_flags & selected.mode_flag_list[flag_name]))
				for(var/flag_name in GLOB.vore_pref_types)
					UNTYPED_LIST_ADD(vore_pref_type_list, list("label" = flag_name, "selection" = selected.belly_data.vore_pref_type_flags & GLOB.vore_pref_types[flag_name]))

				var/list/belly_mode_data = list(
					"mode" = selected.belly_data.digest_mode,
					"item_mode" = selected.belly_data.item_digest_mode,
					"egg_cycles" = selected.egg_cycles,
					"addons" = addons,
					"vore_types" = vore_pref_type_list,
					"name_length" = BELLIES_NAME_MAX,
					"name_min" = BELLIES_NAME_MIN,
					"mode_options" = selected.digest_modes,
					"item_mode_options" = selected.item_digest_modes,
				)
				selected_list["belly_mode_data"] = belly_mode_data

			if(DESCRIPTIONS_TAB)
				// Compile our displayed options
				var/list/displayed_options = list(
					VPANEL_DESCRIPTION_TAB,
					VPANEL_EXAMINE_TAB,
					VPANEL_TRASH_EATER_TAB
				)
				if(selected.belly_data.message_mode || selected.belly_data.escapable)
					displayed_options += VPANEL_STRUGGLE_TAB
					displayed_options += VPANEL_ESCAPE_TAB
					displayed_options += VPANEL_ESCAPE_ABSORBED_TAB
				if(selected.belly_data.message_mode || (selected.belly_data.escapable && (selected.belly_data.transferlocation || selected.belly_data.transferlocation_secondary)) || selected.belly_data.autotransfer_enabled && (selected.belly_data.autotransferlocation || selected.belly_data.autotransferlocation_secondary))
					displayed_options += VPANEL_TRANSFER_TAB
				if(selected.belly_data.message_mode || selected.belly_data.escapable && (selected.belly_data.digestchance || selected.belly_data.absorbchance))
					displayed_options += VPANEL_INTERACTION_TAB
				if(selected.belly_data.message_mode || selected.belly_data.digest_mode == DM_DIGEST || selected.belly_data.digest_mode == DM_SELECT || selected.belly_data.digest_mode == DM_ABSORB || selected.belly_data.digest_mode == DM_UNABSORB)
					displayed_options += VPANEL_BELLYMODE_TAB
				if(selected.belly_data.message_mode || selected.belly_data.emote_active)
					displayed_options += VPANEL_IDLE_TAB
				if(selected.belly_data.message_mode || selected.belly_data.show_fullness_messages)
					displayed_options += VPANEL_LIQUIDS_TAB

				var/list/belly_description_data = list(
					"displayed_message_types" = compile_message_data(selected),
					"verb" = selected.belly_data.vore_verb,
					"release_verb" = selected.belly_data.release_verb,
					"message_mode" = selected.belly_data.message_mode,
					"displayed_options" = displayed_options,
					"message_option" = message_option,
					"message_subtab" = message_subtab,
					"selected_message" = selected_message,
					"show_liq_fullness" = selected.belly_data.show_fullness_messages,
					"emote_time" = selected.belly_data.emote_time,
					"emote_active" = selected.belly_data.emote_active,
					"entrance_logs" = selected.belly_data.entrance_logs,
					"item_digest_logs" = selected.belly_data.item_digest_logs,
					"name_min" = BELLIES_NAME_MIN,
					"name_length" = BELLIES_NAME_MAX,
				)
				selected_list["belly_description_data"] = belly_description_data

			if(OPTIONS_TAB)
				var/list/belly_option_data = list(
					"can_taste" = selected.belly_data.can_taste,
					"is_feedable" = selected.belly_data.is_feedable,
					"nutrition_percent" = selected.belly_data.nutrition_percent,
					"digest_brute" = selected.belly_data.digest_brute,
					"digest_burn" = selected.belly_data.digest_burn,
					"digest_oxy" = selected.belly_data.digest_oxy,
					"digest_tox" = selected.belly_data.digest_tox,
					"digest_clone" = selected.belly_data.digest_clone,
					"digest_max" = selected.belly_data.digest_max,
					"digest_free" = selected.get_unused_digestion_damage(),
					"bellytemperature" = selected.belly_data.bellytemperature,
					"temperature_damage" = selected.belly_data.temperature_damage,
					"bulge_size" = selected.belly_data.bulge_size,
					"shrink_grow_size" = selected.belly_data.shrink_grow_size,
					"contaminates" = selected.belly_data.contaminates,
					"egg_type" = selected.belly_data.egg_type,
					"egg_types" = GLOB.global_vore_egg_types,
					"egg_name" = selected.belly_data.egg_name,
					"egg_name_length" = BELLIES_NAME_MAX,
					"egg_size" = selected.belly_data.egg_size,
					"recycling" = selected.belly_data.recycling,
					"storing_nutrition" = selected.belly_data.storing_nutrition,
					"selective_preference" = selected.belly_data.selective_preference,
					"save_digest_mode" = selected.belly_data.save_digest_mode,
					"eating_privacy_local" = selected.belly_data.eating_privacy_local,
					"vorespawn_blacklist" = selected.belly_data.vorespawn_blacklist,
					"vorespawn_whitelist" = selected.belly_data.vorespawn_whitelist,
					"vorespawn_absorbed" = (global_flag_check(selected.belly_data.vorespawn_absorbed, VS_FLAG_ABSORB_YES) + global_flag_check(selected.belly_data.vorespawn_absorbed, VS_FLAG_ABSORB_PREY)),
					"private_struggle" = selected.belly_data.private_struggle,
					"absorbedrename_enabled" = selected.belly_data.absorbedrename_enabled,
					"absorbedrename_name" = selected.belly_data.absorbedrename_name,
					"absorbedrename_name_max" = BELLIES_NAME_MAX,
					"absorbedrename_name_min" = BELLIES_NAME_MIN,
					"drainmode" = selected.belly_data.drainmode,
					"drainmode_options" = selected.drainmodes,
				)
				if(selected.belly_data.contaminates)
					belly_option_data += list(
					"contaminate_flavor" = selected.belly_data.contamination_flavor,
					"contaminate_options" = GLOB.contamination_flavors,
					"contaminate_color" = selected.belly_data.contamination_color,
					"contaminate_colors" = GLOB.contamination_colors
					)

				selected_list["belly_option_data"] = belly_option_data

			if(SOUNDS_TAB)
				var/list/belly_sound_data = list(
					"is_wet" = selected.belly_data.is_wet,
					"wet_loop" = selected.belly_data.wet_loop,
					"fancy" = selected.belly_data.fancy_vore,
					"sound" = selected.belly_data.vore_sound,
					"release_sound" = selected.belly_data.release_sound,
					"sound_volume" = selected.belly_data.sound_volume,
					"noise_freq" = selected.belly_data.noise_freq,
					"min_voice_freq" = MIN_VOICE_FREQ,
					"max_voice_freq" = MAX_VOICE_FREQ,
					"vore_sound_list" = (selected.belly_data.fancy_vore ? GLOB.fancy_vore_sounds : GLOB.classic_vore_sounds),
					"release_sound_list" = (selected.belly_data.fancy_vore ? GLOB.fancy_release_sounds : GLOB.classic_release_sounds)
				)
				selected_list["belly_sound_data"] = belly_sound_data

			if(VISUALS_TAB)
				var/list/silicon_control = list(
					"silicon_belly_overlay_preference"	= selected.belly_data.silicon_belly_overlay_preference,
					"belly_sprite_option_shown" = LAZYLEN(owner.vore_icon_bellies) >= 1 ? TRUE : FALSE,
					"belly_sprite_to_affect" = selected.belly_data.belly_sprite_to_affect
				)
				var/list/belly_fullscreens
				if(selected.belly_data.colorization_enabled)
					belly_fullscreens = icon_states_fast('icons/mob/vore_fullscreens/ui_lists/screen_full_vore_list_base.dmi') //Makes any icons inside of here selectable.
				else
					belly_fullscreens = icon_states_fast('icons/mob/vore_fullscreens/ui_lists/screen_full_vore.dmi') //Non colorable

				var/list/vs_flags = list()
				for(var/flag_name in selected.vore_sprite_flag_list)
					UNTYPED_LIST_ADD(vs_flags, list("label" = flag_name, "selection" = selected.belly_data.vore_sprite_flags & selected.vore_sprite_flag_list[flag_name]))

				var/datum/category_group/underwear/UWC = GLOB.global_underwear.categories_by_name[host.vore_selected.belly_data.undergarment_chosen]
				var/list/undergarments
				if(UWC)
					undergarments = UWC.items

				var/list/belly_visual_data = list(
				"belly_fullscreen" = selected.belly_data.belly_fullscreen,
				"colorization_enabled" = selected.belly_data.colorization_enabled,
				"belly_fullscreen_color" = selected.belly_data.belly_fullscreen_color,
				"belly_fullscreen_color2" = selected.belly_data.belly_fullscreen_color2,
				"belly_fullscreen_color3" = selected.belly_data.belly_fullscreen_color3,
				"belly_fullscreen_color4" = selected.belly_data.belly_fullscreen_color4,
				"belly_fullscreen_alpha" = selected.belly_data.belly_fullscreen_alpha,
				"possible_fullscreens" = belly_fullscreens,
				"disable_hud" = selected.belly_data.disable_hud,
				"vore_sprite_flags" = vs_flags,
				"affects_voresprite" = selected.belly_data.affects_vore_sprites,
				"absorbed_voresprite" = selected.belly_data.count_absorbed_prey_for_sprite,
				"absorbed_multiplier" = selected.belly_data.absorbed_multiplier,
				"liquid_voresprite" = selected.belly_data.count_liquid_for_sprite,
				"liquid_multiplier" = selected.belly_data.liquid_multiplier,
				"item_voresprite" = selected.belly_data.count_items_for_sprite,
				"item_multiplier" = selected.belly_data.item_multiplier,
				"health_voresprite" = selected.belly_data.health_impacts_size,
				"resist_animation" = selected.belly_data.resist_triggers_animation,
				"voresprite_size_factor" = selected.belly_data.size_factor_for_sprite,
				"belly_sprite_to_affect" = selected.belly_data.belly_sprite_to_affect,
				"belly_sprite_options" = host.vore_icon_bellies,
				"undergarment_chosen" = selected.belly_data.undergarment_chosen,
				"undergarment_if_none" = selected.belly_data.undergarment_if_none || "None",
				"undergarment_options" = GLOB.global_underwear.categories,
				"undergarment_options_if_none" = undergarments,
				"undergarment_color" = selected.belly_data.undergarment_color,
				"tail_option_shown" = ishuman(owner),
				"tail_to_change_to" = selected.belly_data.tail_to_change_to,
				"tail_sprite_options" = GLOB.tail_styles_list,
				"mob_belly_controls" = silicon_control
				)
				selected_list["belly_visual_data"] = belly_visual_data

			if(INTERACTIONS_TAB)
				var/list/belly_interaction_data = list(
					"escapable" = selected.belly_data.escapable,
					"interacts" = compile_interact_data(selected),
					"autotransfer_enabled" = selected.belly_data.autotransfer_enabled,
					"autotransfer" = compile_autotransfer_data(selected)
				)
				selected_list["belly_interaction_data"] = belly_interaction_data


		var/list/selected_contents
		var/total_content_count = 0
		for(var/O in selected)

			// Please don't pass the options as a list... let TGUI handle that

			total_content_count++
			if(active_vore_tab == CONTENTS_TAB)
				var/list/info = list(
					"name" = "[O]",
					"absorbed" = FALSE,
					"stat" = 0,
					"ref" = "\ref[O]",
					"outside" = TRUE,
					"damage" = 1
				)
				if(show_pictures) //disables icon mode
					if(selected.contents.len <= max_icon_content)
						icon_overflow = FALSE
						info["icon"] = cached_nom_icon(O)
					else
						icon_overflow = TRUE

				var/our_type = "Item"
				if(isobserver(O) || istype(O,/obj/item/mmi))
					our_type = "Obeserver"

				else if(isliving(O))
					var/mob/living/datarget = O
					if(ishuman(O))
						if(datarget.client)
							our_type = "HumanC"
						else
							our_type = "Human"
					else
						if(datarget.client)
							our_type = "LivingC"
						else
							our_type = "Living"

					info["stat"] = datarget.stat
					if(datarget.absorbed)
						info["absorbed"] = TRUE
					if(ishuman(datarget) || isrobot(datarget))
						info["damage"] = ((datarget.health + datarget.getMaxHealth()) / (datarget.getMaxHealth() * 2))
					else
						info["damage"] = (datarget.health / datarget.getMaxHealth())
					info["nutrition"] = datarget.nutrition
				else if(isitem(O))
					var/obj/item/our_item = O
					if(!isnull(our_item.digest_stage))
						info["damage"] = our_item.digest_stage / our_item.w_class

				info["our_type"] = our_type
				LAZYADD(selected_contents, list(info))

		selected_list["content_length"] = total_content_count
		switch(active_vore_tab)
			if(CONTENTS_TAB)
				selected_list["contents"] = selected_contents

			if(LIQUID_OPTIONS_TAB)
				var/liq_gen_resources = 0
				if(isrobot(owner))
					var/mob/living/silicon/robot/robot_owner = owner
					if(robot_owner.cell)
						liq_gen_resources = robot_owner.cell.percent()
				else if(isliving(owner))
					var/mob/living/living_owner = owner
					liq_gen_resources = living_owner.nutrition_percent()
				// liquid belly options
				var/list/belly_liquid_data = list(
					"show_liq" = selected.belly_data.show_liquids,
					"liq_gen_resources" = liq_gen_resources,
					"liq_interacts" = compile_liquid_interact_data(selected)
				)
				selected_list["belly_liquid_data"] = belly_liquid_data

	return selected_list

#undef CONTROL_TAB
#undef DESCRIPTIONS_TAB
#undef OPTIONS_TAB
#undef SOUNDS_TAB
#undef VISUALS_TAB
#undef INTERACTIONS_TAB
#undef CONTENTS_TAB
#undef LIQUID_OPTIONS_TAB
