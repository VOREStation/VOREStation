/datum/belly_data/proc/non_ref_vars()
	var/list/to_save = list(
		nameof(name),
		nameof(desc),
		nameof(drainmode),
		nameof(display_name),
		nameof(message_mode),
		nameof(vore_sound),
		nameof(vore_verb),
		nameof(release_verb),
		nameof(nutrition_percent),
		nameof(digest_max),
		nameof(digest_brute),
		nameof(digest_burn),
		nameof(digest_oxy),
		nameof(digest_tox),
		nameof(digest_clone),
		nameof(escapable),
		nameof(escapetime),
		nameof(selectchance),
		nameof(digestchance),
		nameof(absorbchance),
		nameof(escapechance),
		nameof(escapechance_absorbed),
		nameof(transferchance),
		nameof(transferchance_secondary),
		nameof(save_digest_mode),
		nameof(can_taste),
		nameof(bulge_size),
		nameof(display_absorbed_examine),
		nameof(absorbed_desc),
		nameof(shrink_grow_size),
		nameof(transferlocation),
		nameof(transferlocation_secondary),
		nameof(transferlocation_absorb),
		nameof(release_sound),
		nameof(mode_flags),
		nameof(fancy_vore),
		nameof(is_wet),
		nameof(wet_loop),
		nameof(egg_type),
		nameof(egg_name),
		nameof(egg_size),
		nameof(emote_time),
		nameof(emote_active),
		nameof(selective_preference),
		nameof(eating_privacy_local),
		nameof(is_feedable),
		nameof(silicon_belly_overlay_preference),
		nameof(belly_mob_mult),
		nameof(belly_item_mult),
		nameof(belly_overall_mult),
		nameof(private_struggle),
		nameof(absorbedrename_enabled),
		nameof(absorbedrename_name),
		nameof(autotransferchance),
		nameof(autotransferwait),
		nameof(autotransferlocation),
		nameof(autotransfer_whitelist),
		nameof(autotransfer_blacklist),
		nameof(autotransfer_whitelist_items),
		nameof(autotransfer_blacklist_items),
		nameof(autotransferchance_secondary),
		nameof(autotransferlocation_secondary),
		nameof(autotransfer_secondary_whitelist),
		nameof(autotransfer_secondary_blacklist),
		nameof(autotransfer_secondary_whitelist_items),
		nameof(autotransfer_secondary_blacklist_items),
		nameof(autotransfer_enabled),
		nameof(autotransfer_min_amount),
		nameof(autotransfer_max_amount),
		nameof(item_digest_mode),
		nameof(contaminates),
		nameof(contamination_flavor),
		nameof(contamination_color),
		nameof(belly_fullscreen),
		nameof(disable_hud),
		nameof(colorization_enabled),
		nameof(belly_fullscreen_color),
		nameof(belly_fullscreen_color2),
		nameof(belly_fullscreen_color3),
		nameof(belly_fullscreen_color4),
		nameof(belly_fullscreen_alpha),
		nameof(reagent_gen_cost_limit),
		nameof(reagentbellymode),
		nameof(reagent_mode_flags),
		nameof(show_liquids),
		nameof(show_fullness_messages),
		nameof(liquid_overlay),
		nameof(max_liquid_level),
		nameof(mush_overlay),
		nameof(reagent_touches),
		nameof(mush_color),
		nameof(mush_alpha),
		nameof(max_mush),
		nameof(min_mush),
		nameof(item_mush_val),
		nameof(metabolism_overlay),
		nameof(metabolism_mush_ratio),
		nameof(max_ingested),
		nameof(custom_ingested_color),
		nameof(custom_ingested_alpha),
		nameof(reagent_name),
		nameof(reagentid),
		nameof(reagent_chosen),
		nameof(custom_reagentcolor),
		nameof(custom_reagentalpha),
		nameof(gen_time),
		nameof(gen_time_display),
		nameof(custom_max_volume),
		nameof(reagent_transfer_verb),
		nameof(vorefootsteps_sounds),
		nameof(liquid_fullness1_messages),
		nameof(liquid_fullness2_messages),
		nameof(liquid_fullness3_messages),
		nameof(liquid_fullness4_messages),
		nameof(liquid_fullness5_messages),
		nameof(displayed_message_flags),
		nameof(vorespawn_blacklist),
		nameof(vorespawn_absorbed),
		nameof(special_entrance_sound),
		nameof(slow_digestion),
		nameof(slow_brutal),
		nameof(sound_volume),
		nameof(recycling),
		nameof(entrance_logs),
		nameof(noise_freq),
		nameof(item_digest_logs),
		nameof(storing_nutrition),
		nameof(belchchance),
		nameof(bellytemperature),
		nameof(temperature_damage),
		nameof(vore_sprite_flags),
		nameof(affects_vore_sprites),
		nameof(count_absorbed_prey_for_sprite),
		nameof(absorbed_multiplier),
		nameof(count_liquid_for_sprite),
		nameof(liquid_multiplier),
		nameof(count_items_for_sprite),
		nameof(item_multiplier),
		nameof(health_impacts_size),
		nameof(resist_triggers_animation),
		nameof(size_factor_for_sprite),
		nameof(belly_sprite_to_affect),
		nameof(tail_to_change_to),
		nameof(tail_colouration),
		nameof(tail_extra_overlay),
		nameof(tail_extra_overlay2),
		nameof(undergarment_chosen),
		nameof(undergarment_if_none),
		nameof(undergarment_color),
		nameof(vore_pref_type_flags),
	)

	if(save_digest_mode)
		to_save += nameof(digest_mode)

	return to_save

/datum/belly_data/proc/list_vars()
	return list(
		nameof(emote_lists),
		nameof(autotransferextralocation),
		nameof(autotransferextralocation_secondary),
		nameof(vorespawn_whitelist),
		nameof(fullness1_messages),
		nameof(fullness2_messages),
		nameof(fullness3_messages),
		nameof(fullness4_messages),
		nameof(fullness5_messages),
		nameof(struggle_messages_outside),
		nameof(struggle_messages_inside),
		nameof(absorbed_struggle_messages_outside),
		nameof(absorbed_struggle_messages_inside),
		nameof(escape_attempt_messages_owner),
		nameof(escape_attempt_messages_prey),
		nameof(escape_messages_owner),
		nameof(escape_messages_prey),
		nameof(escape_messages_outside),
		nameof(escape_item_messages_owner),
		nameof(escape_item_messages_prey),
		nameof(escape_item_messages_outside),
		nameof(escape_fail_messages_owner),
		nameof(escape_fail_messages_prey),
		nameof(escape_attempt_absorbed_messages_owner),
		nameof(escape_attempt_absorbed_messages_prey),
		nameof(escape_absorbed_messages_owner),
		nameof(escape_absorbed_messages_prey),
		nameof(escape_absorbed_messages_outside),
		nameof(escape_fail_absorbed_messages_owner),
		nameof(escape_fail_absorbed_messages_prey),
		nameof(primary_transfer_messages_owner),
		nameof(primary_transfer_messages_prey),
		nameof(secondary_transfer_messages_owner),
		nameof(secondary_transfer_messages_prey),
		nameof(primary_autotransfer_messages_owner),
		nameof(primary_autotransfer_messages_prey),
		nameof(secondary_autotransfer_messages_owner),
		nameof(secondary_autotransfer_messages_prey),
		nameof(digest_chance_messages_owner),
		nameof(digest_chance_messages_prey),
		nameof(absorb_chance_messages_owner),
		nameof(absorb_chance_messages_prey),
		nameof(select_chance_messages_owner),
		nameof(select_chance_messages_prey),
		nameof(digest_messages_owner),
		nameof(digest_messages_prey),
		nameof(absorb_messages_owner),
		nameof(absorb_messages_prey),
		nameof(unabsorb_messages_owner),
		nameof(unabsorb_messages_prey),
		nameof(examine_messages),
		nameof(examine_messages_absorbed),
		nameof(trash_eater_in),
		nameof(trash_eater_out),
	)

/// Creates a copy of us with all the same variables, but any ref types are deep copied
/datum/belly_data/proc/clone()
	var/datum/belly_data/copy = new()

	// Non-reference types
	for(var/V in non_ref_vars())
		copy.vars[V] = vars[V]

	// Reference types
	for(var/V in list_vars())
		copy.vars[V] = deepCopyList(vars[V])

	return copy

// (De)serialization for belly_data and bellies
/datum/belly_data/serialize()
	// we do not include a type header because of our unique serialization method
	var/list/data = list()

	for(var/V in non_ref_vars() + list_vars())
		if(vars[V] != initial(vars[V]))
			data[V] = vars[V]

	return data

/datum/belly_data/deserialize(list/data)
	for(var/V in non_ref_vars() + list_vars())
		if(V in data)
			vars[V] = data[V]

	return data

/obj/belly/serialize()
	var/list/data = ..()
	// for legacy savefile compat we have to flatten this out
	data += belly_data.serialize()
	return data

/obj/belly/deserialize(list/data)
	..()
	belly_data.deserialize(data)
	belly.name = belly_data.name
	if(!SSchemistry.chemical_reagents[belly_data.reagentid])
		to_chat(owner, span_warning("Belly reagent with ID \"[belly_data.reagentid]\" not found, please reselect your liquid reagent"))
		belly_data.reagentid = REAGENT_ID_WATER
		generated_reagents = list(REAGENT_ID_WATER = 1)
	STOP_PROCESSING(SSbellies, src)
	STOP_PROCESSING(SSobj, src)
	if(belly_data.mode_flags & DM_FLAG_TURBOMODE)
		START_PROCESSING(SSobj, src)
	else
		START_PROCESSING(SSbellies, src)
