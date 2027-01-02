#define MAX_ENTRY_MESSAGES 20
#define ENTRY_MESSAGE_INTERVAL 1 SECOND

//
//  Belly system 2.0, now using objects instead of datums because EH at datums.
//	How many times have I rewritten bellies and vore now? -Aro
//

// If you change what variables are on this, then you need to update the copy() proc.

//
// Parent type of all the various "belly" varieties.
//

/obj/belly
	name = "Belly"
	desc = "YOU SHOULD NOT SEE THIS MESSAGE. PLEASE REPORT TO THE DEVS WHERE AND HOW YOU SAW IT."

	/// Prevents this belly from being deleted
	var/tmp/immutable = FALSE
	/// Has vorgan entrance made a wet slosh this cycle? Soundspam prevention for multiple items entered.
	var/tmp/cycle_sloshed = FALSE
	/// Process egg mode after 10 cycles.
	var/tmp/egg_cycles = 0
	/// AI controlled mobs with a number here will be weakened by the provided var when someone escapes, to prevent endless nom loops
	var/tmp/escape_stun = 0
	/// Selected reagent's color, for use in puddle system currently
	var/reagentcolor = "#0064C877"
	/// Normal color holder for ingested layer. Blended from existing reagent colors.
	var/tmp/ingested_color = "#664330"
	/// Sets a reagent as a beneficial one / healing reagents
	var/tmp/is_beneficial = FALSE
	/// Does not actually influence amount produced, but is used as a way to tell the system how much total reagent it has to take into account when filling a belly
	var/tmp/gen_amount = 1
	/// amount of nutrient taken from the host everytime nutrition is used to make reagents
	var/tmp/gen_cost = 1
	/// Interval in seconds for generating fluids, once it reaches the value of gen_time one cycle of reagents generation will occur
	var/tmp/gen_interval = 0
	/// Any number of reagents, the associated value is how many units are generated per process()
	var/tmp/list/generated_reagents = list(REAGENT_ID_WATER = 1)
	/// variable to store temporary nutrition gain from digestion and allow a seperate proc to ease up on the wall of code
	var/tmp/digest_nutri_gain = 0
	/// Prevent server message spam!
	var/tmp/last_transfer_log = 0
	/// Prevent server message spam!
	var/tmp/next_transfer_log = 0
	/// Entrance count before spawm
	var/tmp/entrance_log_count = 0
	/// When we're supposed to print our next emote, as a world.time
	var/tmp/next_emote = 0
	/// Do not save this belly to file
	var/tmp/prevent_saving = FALSE
	/// Time in deciseconds to swallow /mob/living/carbon/human
	var/tmp/human_prey_swallow_time = 100
	/// Time in deciseconds to swallow anything else
	var/tmp/nonhuman_prey_swallow_time = 30

	/// Holder that handles decode/encode/storage for our many many fields
	var/datum/belly_data/belly_data

	var/tmp/list/autotransfer_queue = list()// Reserve for above things.

	//Auto-transfer flags for whitelist
	var/tmp/static/list/autotransfer_flags_list = list(AT_CREATURES = AT_FLAG_CREATURES, AT_ABSORBED = AT_FLAG_ABSORBED, AT_CARBON = AT_FLAG_CARBON, AT_SILICON = AT_FLAG_SILICON, AT_MOBS = AT_FLAG_MOBS, AT_ANIMALS = AT_FLAG_ANIMALS, AT_MICE = AT_FLAG_MICE, AT_DEAD = AT_FLAG_DEAD, AT_OBSERVERS = AT_FLAG_OBSERVERS, AT_CANDIGEST = AT_FLAG_CANDIGEST, AT_CANABSORB = AT_FLAG_CANABSORB, AT_HEALTHY = AT_FLAG_HEALTHY)
	var/tmp/static/list/autotransfer_flags_list_items = list(AT_ITEMS = AT_FLAG_ITEMS, AT_TRASH = AT_FLAG_TRASH, AT_EGGS = AT_FLAG_EGGS, AT_REMAINS = AT_FLAG_REMAINS, AT_INDIGESTIBLE = AT_FLAG_INDIGESTIBLE, AT_RECYCLABLE = AT_FLAG_RECYCLABLE, AT_ORES = AT_FLAG_ORES, AT_CLOTHES = AT_FLAG_CLOTHES, AT_FOOD = AT_FLAG_FOOD)

	//I don't think we've ever altered these lists. making them static until someone actually overrides them somewhere.
	//Actual full digest modes
	var/tmp/static/list/digest_modes = list(DM_HOLD,DM_DIGEST,DM_ABSORB,DM_DRAIN,DM_SELECT,DM_UNABSORB,DM_HEAL,DM_SHRINK,DM_GROW,DM_SIZE_STEAL,DM_EGG)
	//Digest mode addon flags
	var/tmp/static/list/mode_flag_list = list("Numbing" = DM_FLAG_NUMBING, "Stripping" = DM_FLAG_STRIPPING, "Leave Remains" = DM_FLAG_LEAVEREMAINS, "Muffles" = DM_FLAG_THICKBELLY, "Affect Worn Items" = DM_FLAG_AFFECTWORN, "Jams Sensors" = DM_FLAG_JAMSENSORS, "Complete Absorb" = DM_FLAG_FORCEPSAY, "Spare Prosthetics" = DM_FLAG_SPARELIMB, "Slow Body Digestion" = DM_FLAG_SLOWBODY, "Muffle Items" = DM_FLAG_MUFFLEITEMS, "TURBO MODE" = DM_FLAG_TURBOMODE, "Absorbed Prey Can Devour" = DM_FLAG_ABSORBEDVORE, "Makes Prey Wet" = DM_FLAG_WETTENS)
	//Item related modes
	var/tmp/static/list/item_digest_modes = list(IM_HOLD,IM_DIGEST_FOOD,IM_DIGEST,IM_DIGEST_PARALLEL)
	//drain modes
	var/tmp/static/list/drainmodes = list(DR_NORMAL,DR_SLEEP,DR_FAKE,DR_WEIGHT)

	//List of slots that stripping handles strips
	var/tmp/static/list/slots = list(slot_back,slot_handcuffed,slot_l_store,slot_r_store,slot_wear_mask,slot_l_hand,slot_r_hand,slot_wear_id,slot_glasses,slot_gloves,slot_head,slot_shoes,slot_belt,slot_wear_suit,slot_w_uniform,slot_s_store,slot_l_ear,slot_r_ear)

	var/tmp/mob/living/owner					// The mob whose belly this is.
	var/tmp/list/items_preserved = list()		// Stuff that wont digest so we shouldn't process it again.
	var/tmp/recent_sound = FALSE				// Prevent audio spam
	var/tmp/digested_prey_count = 0				// Amount of prey that have been digested

	var/tmp/static/list/reagent_mode_flag_list= list(
		"Produce Liquids" = DM_FLAG_REAGENTSNUTRI,
		"Digestion Liquids" = DM_FLAG_REAGENTSDIGEST,
		"Absorption Liquids" = DM_FLAG_REAGENTSABSORB,
		"Draining Liquids" = DM_FLAG_REAGENTSDRAIN
	)

	var/tmp/static/list/reagent_choices = list(		// List of reagents people can chose, maybe one day expand so it covers criterias like dogborgs who can make meds, booze, etc - Jack
		REAGENT_WATER,
		REAGENT_MILK,
		REAGENT_CREAM,
		REAGENT_HONEY,
		REAGENT_CHERRYJELLY,
		REAGENT_STOMACID,
		REAGENT_DIETSTOMACID,
		REAGENT_CLEANER,
		REAGENT_LUBE,
		REAGENT_BIOMASS,
		REAGENT_CONCENTRATEDRADIUM,
		REAGENT_TRICORDRAZINE,
		REAGENT_ETHANOL
	)

	var/list/belly_surrounding = list()		// A list of living mobs surrounded by this belly, including inside containers, food, on mobs, etc. Exclusing inside other bellies.

	flags = NOREACT|REMOTEVIEW_ON_ENTER		// We dont want bellies to start bubling nonstop due to people mixing when transfering and making different reagents

	var/tmp/static/list/vore_sprite_flag_list= list(
		"Normal Belly Sprite" = DM_FLAG_VORESPRITE_BELLY,
		//"Tail adjustment" = DM_FLAG_VORESPRITE_TAIL,
		//"Marking addition" = DM_FLAG_VORESPRITE_MARKING
		"Undergarment addition" = DM_FLAG_VORESPRITE_ARTICLE,
	)

	var/tmp/static/list/resist_modes = list(SQUIRM_NONE,SQUIRM_NORMAL,SQUIRM_ABSORB,SQUIRM_BOTH)

/obj/belly/Initialize(mapload, datum/belly_data/mob_preset, mob_swallow_time, human_swallow_time)
	. = ..()
	if(mob_preset)
		belly_data = mob_preset
		name = mob_preset.name
		immutable = TRUE // Mob default belly
	else
		belly_data = new()
	if(isnum(mob_swallow_time))
		nonhuman_prey_swallow_time = mob_swallow_time
	if(isnum(human_swallow_time))
		human_prey_swallow_time = human_swallow_time
	//If not, we're probably just in a prefs list or something.
	if(ismob(loc))
		owner = loc
		owner.vore_organs += src
		if(isliving(loc))
			if(belly_data.mode_flags & DM_FLAG_TURBOMODE)
				START_PROCESSING(SSobj, src)
			else
				START_PROCESSING(SSbellies, src)

	create_reagents(300)	// So we can have some liquids in bellies
	AddElement(/datum/element/empprotection, EMP_PROTECT_ALL)

/obj/belly/Destroy()
	if(belly_data.mode_flags & DM_FLAG_TURBOMODE)
		STOP_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSbellies, src)
	if(owner)
		if(owner.soulgem?.linked_belly == src)
			owner.soulgem.update_linked_belly(null)
		owner.vore_organs?.Remove(src)
		owner = null
	for(var/mob/observer/G in src)
		G.forceMove(get_turf(src)) //ported from CHOMPStation PR#7132
	return ..()

/obj/belly/Moved(atom/old_loc)
	. = ..()

	for(var/mob/living/L in src)
		if(L.ckey)
			log_admin("[key_name(owner)]'s belly `[src]` moved from [old_loc] ([old_loc?.x],[old_loc?.y],[old_loc?.z]) to [loc] ([loc?.x],[loc?.y],[loc?.z]) while containing [key_name(L)].")
			break

/obj/belly/proc/set_name(new_name)
	name = new_name
	belly_data.name = name

// Called whenever an atom enters this belly
/obj/belly/Entered(atom/movable/thing, atom/OldLoc)
	. = ..()
	if(!owner)
		thing.forceMove(get_turf(src))
		return
	thing.enter_belly(src) // Atom movable proc, does nothing by default. Overridden in children for special behavior.
	if(owner && istype(owner.loc,/turf/simulated) && !cycle_sloshed && reagents.total_volume > 0)
		var/S = pick(GLOB.slosh)
		if(S)
			playsound(owner.loc, S, belly_data.sound_volume * (reagents.total_volume / 100), FALSE, frequency = belly_data.noise_freq, preference = /datum/preference/toggle/digestion_noises)
			cycle_sloshed = TRUE
	thing.belly_cycles = 0 //reset cycle count
	if(istype(thing, /mob/observer)) //Ports CHOMPStation PR#3072
		if(belly_data.desc) //Ports CHOMPStation PR#4772
			//Allow ghosts see where they are if they're still getting squished along inside.
			to_chat(thing, span_vnotice(span_bold("[belly_format_string(belly_data.desc, thing)]")))

	if(OldLoc in contents)
		return //Someone dropping something (or being stripdigested)
	if(istype(OldLoc, /mob/observer) || istype(OldLoc, /obj/item/mmi)) // Prevent reforming causing a lot of log spam/sounds
		return //Someone getting reformed most likely (And if not, uh... shouldn't happen anyways?)

	//Generic entered message
	if(!owner.mute_entry && belly_data.entrance_logs)
		if(!istype(thing, /mob/observer))	//Don't have ghosts announce they're reentering the belly on death
			if(world.time - last_transfer_log > ENTRY_MESSAGE_INTERVAL)
				last_transfer_log = world.time
				entrance_log_count = 0
			if(world.time >= next_transfer_log)
				to_chat(owner,span_vnotice("[thing] slides into your [lowertext(get_belly_name())]."))
				entrance_log_count++
				if(entrance_log_count >= MAX_ENTRY_MESSAGES)
					next_transfer_log = world.time + ENTRY_MESSAGE_INTERVAL
					last_transfer_log = world.time

	//Sound w/ antispam flag setting
	if(belly_data.vore_sound && !recent_sound && !istype(thing, /mob/observer))
		var/soundfile
		if(!belly_data.fancy_vore)
			soundfile = GLOB.classic_vore_sounds[belly_data.vore_sound]
		else
			soundfile = GLOB.fancy_vore_sounds[belly_data.vore_sound]
		if(belly_data.special_entrance_sound) // Custom sound set by mob's init_vore or ingame varedits.
			soundfile = belly_data.special_entrance_sound
		if(soundfile)
			playsound(src, soundfile, vol = belly_data.sound_volume, vary = 1, falloff = VORE_SOUND_FALLOFF, frequency = belly_data.noise_freq, preference = /datum/preference/toggle/eating_noises, volume_channel = VOLUME_CHANNEL_VORE)
			recent_sound = TRUE

	if(reagents.total_volume >= 5 && !isliving(thing) && (belly_data.item_digest_mode == IM_DIGEST || belly_data.item_digest_mode == IM_DIGEST_PARALLEL))
		reagents.trans_to(thing, reagents.total_volume * 0.1, 1 / max(LAZYLEN(contents), 1), FALSE)
	//Messages if it's a mob
	// Include indirect viewers in seeing vorefx
	var/list/startfx = list()
	if(isliving(thing))
		var/mob/living/L = thing
		startfx.Add(L)
		startfx.Add(get_belly_surrounding(L.contents))
		owner.handle_belly_update() // This is run whenever a belly's contents are changed.
	if(istype(thing,/obj/item))
		var/obj/item/I = thing
		startfx.Add(get_belly_surrounding(I.contents))

	for(var/mob/living/living_mob in startfx) // End of indirect vorefx changes
		living_mob.updateVRPanel()
		var/raw_desc //Let's use this to avoid needing to write the reformat code twice
		if(belly_data.absorbed_desc && living_mob.absorbed)
			raw_desc = belly_data.absorbed_desc
		else if(belly_data.desc)
			raw_desc = belly_data.desc

		//Was there a description text? If so, it's time to format it!
		if(raw_desc)
			//Replace placeholder vars
			to_chat(living_mob, span_vnotice(span_bold("[belly_format_string(raw_desc, living_mob)]")))

		var/taste
		if(belly_data.can_taste && living_mob.loc == src && (taste = living_mob.get_taste_message(FALSE))) // Prevent indirect tasting
			to_chat(owner, span_vnotice("[living_mob] tastes of [taste]."))
		vore_fx(living_mob)
		if(owner.previewing_belly == src)
			vore_fx(owner)
		//Stop AI processing in bellies
		if(living_mob.ai_holder)
			living_mob.ai_holder.go_sleep()
		if(reagents.total_volume >= 5)
			if(belly_data.digest_mode == DM_DIGEST && living_mob.digestable)
				reagents.splash_mob(living_mob, reagents.total_volume * 0.1, FALSE)
			if(reagents.has_reagent(REAGENT_ID_LUBE)) //Slip people on entry if we're full of lube. Teehee.
				living_mob.slip(10, src, GALOSHES_DONT_HELP, 0, 0, FALSE)
			to_chat(living_mob, span_vwarning(span_bold("You splash into a pool of [belly_data.reagent_name]!")))
	if(!isliving(thing) && belly_data.count_items_for_sprite) // If this is enabled also update fullness for non-living things
		owner.handle_belly_update() // This is run whenever a belly's contents are changed.

// Called whenever an atom leaves this belly
/obj/belly/Exited(atom/movable/thing, atom/OldLoc)
	. = ..()
	if(QDELETED(owner))
		return
	thing.exit_belly(src) // atom movable proc, does nothing by default. Overridden in children for special behavior.
	if(isbelly(thing.loc))
		var/obj/belly/NB = thing.loc
		if(belly_data.count_items_for_sprite && !NB.belly_data.count_items_for_sprite)
			owner.handle_belly_update()
		return

	// Remove vorefx from all those indirectly viewing as well
	var/list/endfx = list()
	if(isliving(thing))
		var/mob/living/L = thing
		endfx.Add(L)
		endfx.Add(get_belly_surrounding(L.contents))
		owner.handle_belly_update() // This is run whenever a belly's contents are changed.
	if(istype(thing,/obj/item))
		var/obj/item/I = thing
		endfx.Add(get_belly_surrounding(I.contents))
	if(!isbelly(thing.loc))
		for(var/mob/living/L in endfx)
			if(L.surrounding_belly()) continue
			L.clear_fullscreen("belly")
			if(L.hud_used)
				if(!L.hud_used.hud_shown)
					L.toggle_hud_vis()
			if((L.stat != DEAD) && L.ai_holder)
				L.ai_holder.go_wake()
			L.stop_sound_channel(CHANNEL_PREYLOOP) // This was on release_specific_contents proc, why is it not here on belly exit?
	// End of indirect vorefx changes
	if(isitem(thing) && !isbelly(thing.loc)) // Digest stage effects. Don't bother adding overlays to stuff that won't make it back out.
		if(belly_data.count_items_for_sprite) // If this is enabled also update fullness for non-living things
			owner.handle_belly_update() // This is run whenever a belly's contents are changed.
		var/obj/item/I = thing
		if(I.gurgled)
			I.cut_overlay(GLOB.gurgled_overlays[I.gurgled_color]) //No double-overlay for worn items.
			I.add_overlay(GLOB.gurgled_overlays[I.gurgled_color])
		if(I.d_mult < 1)
			if(I.d_stage_overlay)
				I.cut_overlay(I.d_stage_overlay)
			var/image/temp = new /image(GLOB.gurgled_overlays[I.gurgled_color ? I.gurgled_color : "green"])
			temp.filters += filter(type = "alpha", icon = icon(I.icon, I.icon_state))
			I.d_stage_overlay = temp
			for(var/count in I.d_mult to 1 step 0.25)
				// Note, this should be refactored to drop priority overlays
				I.add_overlay(I.d_stage_overlay, TRUE)

/obj/belly/handle_slip(mob/living/M, weaken_amount, obj/slipped_on, lube, slip_dist = 0, stun_amount, force_drop)
	//Super simplified slipping proc for the funny, and also possibly spont noms?
	. = ..()

	if(M.slip_timer || M.slipping)
		if(lube & SLIDE_RECURSIVE)
			playsound(M.loc, 'sound/misc/slip.ogg', 25, 1, -1)
			deltimer(M.slip_timer) //Remove it here so it can be set anew
			M.slip_timer = null
			slip_dist = max(M.slipping, slip_dist) //Extend Slips
		else //Slipping, slip isnt recursive, slip is blocked.
			return FALSE
	else
		to_chat(M, span_notice("You slipped[ slipped_on ? " on the [slipped_on.name]" : ""]!"))
		playsound(M.loc, 'sound/misc/slip.ogg', clamp(15 + (2.5 * weaken_amount), 25, 75), 1, -1) //Slip volume scales with slip strength

	SEND_SIGNAL(M, COMSIG_ON_LIVING_SLIP, M, weaken_amount, slipped_on, lube, slip_dist)

	//At this point, we're getting into doing the actual slip
	if(force_drop)
		M.drop_both_hands()


// Release all contents of this belly into the owning mob's location.
// If that location is another mob, contents are transferred into whichever of its bellies the owning mob is in.
// Returns the number of mobs so released.
/obj/belly/proc/release_all_contents(include_absorbed = FALSE, silent = FALSE)
	//Don't bother if we don't have contents
	if(!contents.len)
		return FALSE

	//Find where we should drop things into (certainly not the owner)
	var/count = 0

	//Iterate over contents and move them all
	for(var/atom/movable/AM as anything in contents)
		if(isliving(AM))
			var/mob/living/L = AM
			if(L.stat)
				L.SetSleeping(min(L.sleeping,20))
			if(L.absorbed && !include_absorbed)
				continue
		count += release_specific_contents(AM, silent = TRUE)

	//Clean up our own business
	items_preserved.Cut()

	//Determines privacy
	var/privacy_range = world.view
	//var/privacy_volume = 100
	switch(belly_data.eating_privacy_local) //Third case of if("loud") not defined, as it'd just leave privacy_range and volume untouched
		if("default")
			if(owner.eating_privacy_global)
				privacy_range = 1
				//privacy_volume = 25
		if("subtle")
			privacy_range = 1
			//privacy_volume = 25

	//Print notifications/sound if necessary
	if(!silent && count)
		owner.visible_message(span_vnotice(span_green(span_bold("[owner] [belly_data.release_verb] everything from their [get_belly_name()]!"))), range = privacy_range)
		var/soundfile
		if(!belly_data.fancy_vore)
			soundfile = GLOB.classic_release_sounds[belly_data.release_sound]
		else
			soundfile = GLOB.fancy_release_sounds[belly_data.release_sound]
		if(soundfile)
			playsound(src, soundfile, vol = belly_data.sound_volume, vary = 1, falloff = VORE_SOUND_FALLOFF, frequency = belly_data.noise_freq, preference = /datum/preference/toggle/eating_noises, volume_channel = VOLUME_CHANNEL_VORE)

	return count

// Release a specific atom from the contents of this belly into the owning mob's location.
// If that location is another mob, the atom is transferred into whichever of its bellies the owning mob is in.
// Returns the number of atoms so released.
/obj/belly/proc/release_specific_contents(atom/movable/M, silent = FALSE)
	if (!(M in contents))
		return 0 // They weren't in this belly anyway

	// Ventcrawlings will explode their vent to avoid exploits
	if(istype(owner.loc,/obj/machinery/atmospherics))
		var/obj/machinery/atmospherics/our_pipe = owner.loc
		our_pipe.blowout(owner)

	if(istype(M, /mob/living/simple_mob/vore/morph/dominated_prey))
		var/mob/living/simple_mob/vore/morph/dominated_prey/p = M
		p.undo_prey_takeover(FALSE)
		return 0
	for(var/mob/living/L in M.contents)
		L.muffled = FALSE
		L.forced_psay = FALSE

	for(var/obj/item/holder/H in M.contents)
		H.held_mob.muffled = FALSE
		H.held_mob.forced_psay = FALSE

	if(isliving(M))
		var/mob/living/slip = M
		slip.slip_protect = world.time + 25 // This is to prevent slipping back into your pred if they stand on soap or something.
		owner.slip_protect = world.time + 25 //And to prevent your pred from immediately becomming food in the same situation
	//Place them into our drop_location
	M.forceMove(drop_location())
	items_preserved -= M

	//Special treatment for absorbed prey
	if(isliving(M))
		var/mob/living/ML = M
		var/mob/living/OW = owner
		if(ML.client)
			ML.stop_sound_channel(CHANNEL_PREYLOOP) //Stop the internal loop, it'll restart if the isbelly check on next tick anyway
		if(ML.muffled)
			ML.muffled = FALSE
		if(ML.forced_psay)
			ML.forced_psay = FALSE
		if(ML.absorbed)
			ML.absorbed = FALSE
			handle_absorb_langs(ML, owner)
			if(ishuman(M) && ishuman(OW))
				var/mob/living/carbon/human/Prey = M
				var/mob/living/carbon/human/Pred = OW
				var/absorbed_count = 2 //Prey that we were, plus the pred gets a portion
				for(var/mob/living/P in contents)
					if(P.absorbed)
						absorbed_count++
				Pred.bloodstr.trans_to(Prey, Pred.reagents.total_volume / absorbed_count)

	//Makes it so that if prey are heavily asleep, they will wake up shortly after release
	if(isliving(M))
		var/mob/living/ML = M
		if(ML.stat)
			ML.SetSleeping(min(ML.sleeping,20))


	//Determines privacy
	var/privacy_range = world.view
	//var/privacy_volume = 100
	switch(belly_data.eating_privacy_local) //Third case of if("loud") not defined, as it'd just leave privacy_range and volume untouched
		if("default")
			if(owner.eating_privacy_global)
				privacy_range = 1
				//privacy_volume = 25
		if("subtle")
			privacy_range = 1
			//privacy_volume = 25

	//Print notifications/sound if necessary
	if(isobserver(M))
		silent = TRUE
	if(!silent)
		if(isitem(M))
			owner.visible_message(span_vnotice(span_green(span_bold(belly_format_string(belly_data.trash_eater_out, M, item=M)))),range = privacy_range) //double dip. prey = item, item = prey. sanity check in case they use %prey in the message.
		else
			owner.visible_message(span_vnotice(span_green(span_bold("[owner] [belly_data.release_verb] [M] from their [get_belly_name()]!"))),range = privacy_range)
		var/soundfile
		if(!belly_data.fancy_vore)
			soundfile = GLOB.classic_release_sounds[belly_data.release_sound]
		else
			soundfile = GLOB.fancy_release_sounds[belly_data.release_sound]
		if(soundfile)
			playsound(src, soundfile, vol = belly_data.sound_volume, vary = 1, falloff = VORE_SOUND_FALLOFF, frequency = belly_data.noise_freq, preference = /datum/preference/toggle/eating_noises, volume_channel = VOLUME_CHANNEL_VORE)

	if(!owner.ckey && escape_stun)
		owner.Weaken(escape_stun)

	return 1

// Actually perform the mechanics of devouring the tasty prey.
// The purpose of this method is to avoid duplicate code, and ensure that all necessary
// steps are taken.
/obj/belly/proc/nom_atom(atom/movable/prey, mob/user)
	if(ismob(prey))
		var/mob/mob_prey = prey
		if(owner.stat == DEAD)
			return
		if(!((mob_prey.vore_pref_type_flags & belly_data.vore_pref_type_flags) == belly_data.vore_pref_type_flags))
			to_chat(owner, span_vwarning("Vore type preferences do not align!"))
			return
		if(mob_prey.buckled)
			mob_prey.buckled.unbuckle_mob()
		if(mob_prey.ckey)
			GLOB.prey_eaten_roundstat++
			if(owner.mind)
				owner.mind.vore_prey_eaten++

	prey.forceMove(src)
	owner.updateVRPanel()

	for(var/mob/living/M in contents)
		M.updateVRPanel()

// new procs for handling digestion damage as a total rather than per-type
// Returns the current total digestion damage per tick of a belly.
/obj/belly/proc/get_total_digestion_damage()
	return (belly_data.digest_brute + belly_data.digest_burn + belly_data.digest_oxy + belly_data.digest_tox + belly_data.digest_clone)

// Returns the remaining 'budget' of digestion damage between the current and the maximum.
/obj/belly/proc/get_unused_digestion_damage()
	return max(belly_data.digest_max - get_total_digestion_damage(), 0)

/obj/belly/proc/set_zero_digestion_damage()
	belly_data.digest_brute = 0
	belly_data.digest_burn = 0
	belly_data.digest_oxy = 0
	belly_data.digest_tox = 0
	belly_data.digest_clone = 0
	return

// Handle the death of a mob via digestion.
// Called from the process_Life() methods of bellies that digest prey.
// Default implementation calls M.death() and removes from internal contents.
// Indigestable items are removed, and M is deleted.
/obj/belly/proc/digestion_death(mob/living/M)
	digested_prey_count++
	add_attack_logs(owner, M, "Digested in [lowertext(name)]")
	owner.changeling_obtain_dna(M)

	// Reverts TF on death. This fixes a bug with posibrains or similar, and also makes reforming easier.
	if(M.tf_mob_holder && M.tf_mob_holder.loc == M)
		M.tf_mob_holder.ckey = M.ckey
		M.tf_mob_holder.enabled = TRUE
		M.tf_mob_holder.loc = M.loc
		M.tf_mob_holder.forceMove(M.loc)
		QDEL_LIST(M.tf_mob_holder.vore_organs)
		M.tf_mob_holder.mob_belly_transfer(M)

	if(M.tf_mob_holder)
		M.tf_mob_holder = null

	// If digested prey is also a pred... anyone inside their bellies gets moved up.
	if(is_vore_predator(M))
		M.release_vore_contents(include_absorbed = TRUE, silent = TRUE)

	var/obj/item/mmi/hasMMI // Adjust how MMI's are handled

	//Drop all items into the belly.
	if(CONFIG_GET(flag/items_survive_digestion))
		for(var/obj/item/W in M)
			if(istype(W, /obj/item/organ/internal/mmi_holder/posibrain))
				var/obj/item/organ/internal/mmi_holder/MMI = W
				var/obj/item/mmi/brainbox = MMI.removed()
				if(brainbox)
					items_preserved += brainbox
					hasMMI = brainbox // Adjust how MMI's are handled
			for(var/slot in slots)
				var/obj/item/I = M.get_equipped_item(slot = slot)
				if(I)
					M.unEquip(I,force = TRUE)
					if(belly_data.contaminates)
						I.gurgle_contaminate(contents, belly_data.contamination_flavor, belly_data.contamination_color, src) //We do an initial contamination pass to get stuff like IDs wet.
					if(belly_data.item_digest_mode == IM_HOLD)
						items_preserved |= I
					else if(belly_data.item_digest_mode == IM_DIGEST_FOOD && !(istype(I,/obj/item/reagent_containers/food) || istype(I,/obj/item/organ)))
						items_preserved |= I

	//Reagent transfer
	if(ishuman(owner))
		var/mob/living/carbon/human/Pred = owner
		if(ishuman(M))
			var/mob/living/carbon/human/Prey = M
			Prey.bloodstr.del_reagent(REAGENT_ID_NUMBENZYME)
			Prey.bloodstr.trans_to_holder(Pred.ingested, Prey.bloodstr.total_volume, 0.5, TRUE) // Copy=TRUE because we're deleted anyway
			Prey.ingested.trans_to_holder(Pred.ingested, Prey.ingested.total_volume, 0.5, TRUE) // Therefore don't bother spending cpu
			//Don't need this stuff in our bloodstream.
			Prey.touching.del_reagent(REAGENT_ID_STOMACID)
			Prey.touching.del_reagent(REAGENT_ID_DIETSTOMACID)
			Prey.touching.del_reagent(REAGENT_ID_PACID)
			Prey.touching.del_reagent(REAGENT_ID_SACID)
			Prey.touching.del_reagent(REAGENT_ID_CLEANER)
			Prey.touching.del_reagent(REAGENT_ID_CONCENTRATEDRADIUM)
			Prey.touching.del_reagent(REAGENT_ID_TRICORDRAZINE)
			Prey.touching.trans_to_holder(Pred.ingested, Prey.touching.total_volume, 0.5, TRUE) // On updating the prey's reagents
		else if(M.reagents)
			//Don't need this stuff in our bloodstream.
			M.reagents.del_reagent(REAGENT_ID_STOMACID)
			M.reagents.del_reagent(REAGENT_ID_DIETSTOMACID)
			M.reagents.del_reagent(REAGENT_ID_PACID)
			M.reagents.del_reagent(REAGENT_ID_SACID)
			M.reagents.del_reagent(REAGENT_ID_CLEANER)
			M.reagents.del_reagent(REAGENT_ID_CONCENTRATEDRADIUM)
			M.reagents.del_reagent(REAGENT_ID_TRICORDRAZINE)
			M.reagents.del_reagent(REAGENT_ID_ETHANOL)
			M.reagents.trans_to_holder(Pred.ingested, M.reagents.total_volume, 0.5, TRUE)

	owner.handle_belly_update()

	//Incase they have the loop going, let's double check to stop it.
	M.stop_sound_channel(CHANNEL_PREYLOOP)
	//Don't let glows stick
	M.glow_toggle = FALSE
	M.set_light(0)
	// Delete the digested mob
	// Changed qdel to a forceMove to allow reforming, and... handled robots special.
	if(isrobot(M))
		var/mob/living/silicon/robot/R = M
		if(R.mmi && R.mind && R.mmi.brainmob)
			if((R.soulcatcher_pref_flags & SOULCATCHER_ALLOW_CAPTURE) && owner.soulgem && owner.soulgem.flag_check(SOULGEM_ACTIVE | NIF_SC_CATCHING_OTHERS, TRUE))
				owner.soulgem.catch_mob(R, R.name)
			else
				R.mmi.loc = src
				items_preserved += R.mmi
				var/obj/item/robot_module/MB = locate() in R.contents
				if(MB)
					R.mmi.brainmob.languages = MB.original_languages
				else
					R.mmi.brainmob.languages = R.languages
				R.mmi.brainmob.remove_language(LANGUAGE_ROBOT_TALK)
				hasMMI = R.mmi
				M.mind.transfer_to(hasMMI.brainmob)
				R.mmi = null
		else if(!R.shell) // Shells don't have brainmobs in their MMIs.
			to_chat(R, span_danger("Oops! Something went very wrong, your MMI was unable to receive your mind. You have been ghosted. Please make a bug report so we can fix this bug."))
		if(R.shell) // Let the standard procedure for shells handle this.
			qdel(R)
			return

	if(istype(hasMMI))
		hasMMI.body_backup = M
		M.enabled = FALSE
		M.forceMove(hasMMI)
	else
		var/mob/observer/G = M.ghostize(FALSE) // Make sure they're out, so we can copy attack logs and such.
		if(G)
			G.forceMove(src)
			G.body_backup = M
			M.enabled = FALSE
			M.forceMove(G)
		else
			qdel(M)
	owner.handle_belly_update()

// Handle a mob being absorbed
/obj/belly/proc/absorb_living(mob/living/M)
	M.absorbed = TRUE
	if(M.ckey)
		handle_absorb_langs(M, owner)
		GLOB.prey_absorbed_roundstat++

	to_chat(M, span_vnotice("[belly_format_string(belly_data.absorb_messages_prey, M, use_absorbed_count = TRUE)]"))
	to_chat(owner, span_vnotice("[belly_format_string(belly_data.absorb_messages_owner, M, use_absorbed_count = TRUE)]"))
	if(M.noisy) //Mute drained absorbee hunger if enabled.
		M.noisy = FALSE

	if(ishuman(M) && ishuman(owner))
		var/mob/living/carbon/human/Prey = M
		var/mob/living/carbon/human/Pred = owner
		//Reagent sharing for absorbed with pred - Copy so both pred and prey have these reagents.
		Prey.bloodstr.trans_to_holder(Pred.ingested, Prey.bloodstr.total_volume, copy = TRUE)
		Prey.ingested.trans_to_holder(Pred.ingested, Prey.ingested.total_volume, copy = TRUE)
		Prey.touching.del_reagent(REAGENT_ID_STOMACID)
		Prey.touching.del_reagent(REAGENT_ID_DIETSTOMACID)
		Prey.touching.del_reagent(REAGENT_ID_PACID)
		Prey.touching.del_reagent(REAGENT_ID_SACID)
		Prey.touching.del_reagent(REAGENT_ID_CLEANER)
		Prey.touching.del_reagent(REAGENT_ID_CONCENTRATEDRADIUM)
		Prey.touching.del_reagent(REAGENT_ID_TRICORDRAZINE)
		Prey.touching.trans_to_holder(Pred.ingested, Prey.touching.total_volume, copy = TRUE)
		// TODO - Find a way to make the absorbed prey share the effects with the pred.
		// Currently this is infeasible because reagent containers are designed to have a single my_atom, and we get
		// problems when A absorbs B, and then C absorbs A,  resulting in B holding onto an invalid reagent container.
		Pred.changeling_obtain_dna(Prey)

	//This is probably already the case, but for sub-prey, it won't be.
	if(M.loc != src)
		M.forceMove(src)

	//Seek out absorbed prey of the prey, absorb them too.
	//This in particular will recurse oddly because if there is absorbed prey of prey of prey...
	//it will just move them up one belly. This should never happen though since... when they were
	//absobred, they should have been absorbed as well!
	for(var/obj/belly/B as anything in M.vore_organs)
		for(var/mob/living/Mm in B)
			if(Mm.absorbed)
				absorb_living(Mm)

	if(belly_data.absorbed_desc)
		//Replace placeholder vars
		to_chat(M, span_vnotice(span_bold("[belly_format_string(belly_data.absorbed_desc, M)]")))

	//Update owner
	owner.updateVRPanel()
	owner.handle_belly_update()
	// Finally, if they're to be sent to a special pudge belly, send them there
	if(belly_data.transferlocation_absorb)
		var/obj/belly/dest_belly
		for(var/obj/belly/B as anything in owner.vore_organs)
			if(B.belly_data.name == belly_data.transferlocation_absorb)
				dest_belly = B
				break
		if(!dest_belly)
			to_chat(owner, span_vwarning("Something went wrong with your belly transfer settings. Your \"" + span_bold("[lowertext(belly_data.name)]") + "\" has had its transfer location cleared as a precaution."))
			belly_data.transferlocation_absorb = null
			return

		transfer_contents(M, dest_belly)

// Handle a mob being unabsorbed
/obj/belly/proc/unabsorb_living(mob/living/M)
	M.absorbed = FALSE
	handle_absorb_langs(M, owner)
	to_chat(M, span_vnotice(belly_format_string(belly_data.unabsorb_messages_prey, M, use_absorbed_count = TRUE)))
	to_chat(owner, span_vnotice(belly_format_string(belly_data.unabsorb_messages_owner, M, use_absorbed_count = TRUE)))

	if(belly_data.desc)
		to_chat(M, span_vnotice(span_bold("[belly_format_string(belly_data.desc, M)]")))

	//Update owner
	owner.updateVRPanel()
	owner.handle_belly_update()

/////////////////////////////////////////////////////////////////////////
/obj/belly/proc/handle_absorb_langs()
	owner.absorb_langs()

////////////////////////////////////////////////////////////////////////


//Digest a single item
//Receives a return value from digest_act that's how much nutrition
//the item should be worth
/obj/belly/proc/digest_item(obj/item/item, touchable_amount)
	var/digested = item.digest_act(src, touchable_amount)
	if(digested == FALSE)
		items_preserved |= item
	else
		owner_adjust_nutrition((belly_data.nutrition_percent / 100) * 5 * digested)
		digested = TRUE
	return digested

//Determine where items should fall out of us into.
//Typically just to the owner's location.
/obj/belly/drop_location()
	//Should be the case 99.99% of the time
	if(isAI(owner))
		var/mob/living/silicon/ai/AI = owner
		if(AI.holo && AI.holo.masters[AI])
			return AI.holo.masters[AI].drop_location()

	if(owner)
		return owner.drop_location()
	//Sketchy fallback for safety, put them somewhere safe.
	else
		log_runtime("[src] (\ref[src]) doesn't have an owner, and dropped someone at a latespawn point!")
		var/fallback = pick(GLOB.latejoin)
		return get_turf(fallback)

//Yes, it's ""safe"" to drop items here
/obj/belly/AllowDrop()
	return TRUE

/obj/belly/onDropInto(atom/movable/AM)
	return null

/obj/belly/proc/get_mobs_and_objs_in_belly()
	var/list/see = list()
	var/list/belly_mobs = list()
	see["mobs"] = belly_mobs
	var/list/belly_objs = list()
	see["objs"] = belly_objs
	for(var/mob/living/L in loc.contents)
		belly_mobs |= L
	for(var/obj/O in loc.contents)
		belly_objs |= O

	return see

//Transfers contents from one belly to another
/obj/belly/proc/transfer_contents(atom/movable/content, obj/belly/target, silent = FALSE)
	if(!(content in src) || !istype(target))
		return FALSE
	content.belly_cycles = 0
	var/old_entrance_logs = target.belly_data.entrance_logs
	if(silent)
		target.belly_data.entrance_logs = FALSE
	content.forceMove(target)
	target.belly_data.entrance_logs = old_entrance_logs
	if(isitem(content))
		var/obj/item/I = content
		if(istype(I,/obj/item/card/id))
			I.gurgle_contaminate(target.contents, target.belly_data.contamination_flavor, target.belly_data.contamination_color, src)
		if(I.gurgled && target.belly_data.contaminates)
			I.wash(CLEAN_WASH)
			I.gurgle_contaminate(target.contents, target.belly_data.contamination_flavor, target.belly_data.contamination_color, src)
	items_preserved -= content
	if(!silent)
		handle_visual_update()
	return TRUE

//Transfers contents from one belly to the robot's sleeper
/obj/belly/proc/transfer_to_sleeper(atom/movable/content, obj/item/dogborg/sleeper/target)
	if(!(content in src) || !istype(target))
		return FALSE
	if(!ishuman(content) && (!isitem(content) || !target.compactor))
		to_chat(owner, span_warning("Your [target.name] can't contain this."))
		return FALSE
	if(ishuman(content) && target.patient)
		to_chat(owner, span_warning("Your [target.name] already contains a patient."))
		return FALSE
	if(length(target.contents) >= target.max_item_count)
		to_chat(owner, span_warning("Your [target.name] is full. Eject or process contents to continue."))
		return FALSE
	content.belly_cycles = 0
	content.forceMove(target)
	items_preserved -= content
	handle_visual_update()
	return TRUE

/obj/belly/proc/handle_visual_update()
	owner.updateVRPanel()
	for(var/mob/living/M in contents)
		M.updateVRPanel()
	owner.handle_belly_update()

//Autotransfer belly lookup
/obj/belly/proc/compile_autotransfer_bellies()
	var/list/primary_bellies = list()
	var/list/secondary_bellies = list()

	var/list/primary_locations = belly_data.autotransferextralocation.Copy()
	primary_locations += belly_data.autotransferlocation
	var/list/secondary_locations = belly_data.autotransferextralocation_secondary.Copy()
	secondary_locations += belly_data.autotransferlocation_secondary
	for(var/obj/belly/B in owner.vore_organs)
		if(B.belly_data.name in primary_locations)
			primary_bellies += B
		if(B.belly_data.name in secondary_locations)
			secondary_bellies += B

	if(!length(primary_bellies) && !length(secondary_bellies))
		return null

	return list("primary" = primary_bellies, "secondary" = secondary_bellies)

//Autotransfer callback
/obj/belly/proc/check_autotransfer(atom/movable/prey, list/transfer_locations)
	if(!(prey in contents) || !prey.autotransferable)
		return FALSE
	var/obj/belly/dest_belly
	if(length(transfer_locations["secondary"]))
		if(belly_data.autotransferlocation_secondary && prob(belly_data.autotransferchance_secondary))
			if(ismob(prey) && autotransfer_filter(prey, belly_data.autotransfer_secondary_whitelist, belly_data.autotransfer_secondary_blacklist))
				dest_belly = pick(transfer_locations["secondary"])
			if(isitem(prey) && autotransfer_filter(prey, belly_data.autotransfer_secondary_whitelist_items, belly_data.autotransfer_secondary_blacklist_items))
				dest_belly = pick(transfer_locations["secondary"])
	if(length(transfer_locations["primary"]))
		if(belly_data.autotransferlocation && prob(belly_data.autotransferchance))
			if(ismob(prey) && autotransfer_filter(prey, belly_data.autotransfer_whitelist, belly_data.autotransfer_blacklist))
				dest_belly = pick(transfer_locations["primary"])
			if(isitem(prey) && autotransfer_filter(prey, belly_data.autotransfer_whitelist_items, belly_data.autotransfer_blacklist_items))
				dest_belly = pick(transfer_locations["primary"])
	if(!dest_belly) // Didn't transfer, so wait before retrying
		prey.belly_cycles = 0
		return FALSE
	if(ismob(prey))
		var/autotransfer_owner_message
		var/autotransfer_prey_message
		var/dest_belly_name = dest_belly.get_belly_name()
		if(dest_belly.belly_data.name == belly_data.autotransferlocation)
			autotransfer_owner_message = span_vwarning(belly_format_string(belly_data.primary_autotransfer_messages_owner, prey, dest = dest_belly_name))
			autotransfer_prey_message = span_vwarning(belly_format_string(belly_data.primary_autotransfer_messages_prey, prey, dest = dest_belly_name))
		else
			autotransfer_owner_message =  span_vwarning(belly_format_string(belly_data.secondary_autotransfer_messages_owner, prey, dest = dest_belly_name))
			autotransfer_prey_message = span_vwarning(belly_format_string(belly_data.secondary_autotransfer_messages_prey, prey, dest = dest_belly_name))

		to_chat(prey, autotransfer_prey_message)
		if(belly_data.entrance_logs)
			to_chat(owner, autotransfer_owner_message)

	transfer_contents(prey, dest_belly, TRUE)
	return TRUE

//Autotransfer filter
/obj/belly/proc/autotransfer_filter(atom/movable/prey, whitelist, blacklist)
	if(ismob(prey))
		if(blacklist & autotransfer_flags_list[AT_ABSORBED])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.absorbed) return FALSE
		if(blacklist != 2) // Default is 2 for Absorbed, if it's not 2, check everything else
			if(blacklist & autotransfer_flags_list[AT_CREATURES])
				if(isliving(prey)) return FALSE
			if(blacklist & autotransfer_flags_list[AT_CARBON])
				if(iscarbon(prey)) return FALSE
			if(blacklist & autotransfer_flags_list[AT_SILICON])
				if(issilicon(prey)) return FALSE
			if(blacklist & autotransfer_flags_list[AT_MOBS])
				if(isanimal(prey)) return FALSE
			if(blacklist & autotransfer_flags_list[AT_ANIMALS])
				if(istype(prey, /mob/living/simple_mob/animal)) return FALSE
			if(blacklist & autotransfer_flags_list[AT_MICE])
				if(ismouse(prey)) return FALSE
			if(blacklist & autotransfer_flags_list[AT_DEAD])
				if(isliving(prey))
					var/mob/living/L = prey
					if(L.stat == DEAD) return FALSE
			if(blacklist & autotransfer_flags_list[AT_OBSERVERS])
				if(isobserver(prey)) return FALSE
			if(blacklist & autotransfer_flags_list[AT_CANDIGEST])
				if(isliving(prey))
					var/mob/living/L = prey
					if(L.digestable) return FALSE
			if(blacklist & autotransfer_flags_list[AT_CANABSORB])
				if(isliving(prey))
					var/mob/living/L = prey
					if(L.absorbable) return FALSE
			if(blacklist & autotransfer_flags_list[AT_HEALTHY])
				if(isliving(prey))
					var/mob/living/L = prey
					if((L.getOxyLoss() + L.getToxLoss() + L.getFireLoss() + L.getBruteLoss() + L.getCloneLoss()) == 0) return FALSE
		if(whitelist == 0) return TRUE
		if(whitelist & autotransfer_flags_list[AT_CREATURES])
			if(isliving(prey)) return TRUE
		if(whitelist & autotransfer_flags_list[AT_ABSORBED])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.absorbed) return TRUE
		if(whitelist & autotransfer_flags_list[AT_CARBON])
			if(iscarbon(prey)) return TRUE
		if(whitelist & autotransfer_flags_list[AT_SILICON])
			if(issilicon(prey)) return TRUE
		if(whitelist & autotransfer_flags_list[AT_MOBS])
			if(isanimal(prey)) return TRUE
		if(whitelist & autotransfer_flags_list[AT_ANIMALS])
			if(istype(prey, /mob/living/simple_mob/animal)) return TRUE
		if(whitelist & autotransfer_flags_list[AT_MICE])
			if(ismouse(prey)) return TRUE
		if(whitelist & autotransfer_flags_list[AT_DEAD])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.stat == DEAD) return TRUE
		if(whitelist & autotransfer_flags_list[AT_OBSERVERS])
			if(isobserver(prey)) return TRUE
		if(whitelist & autotransfer_flags_list[AT_CANDIGEST])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.digestable) return TRUE
		if(whitelist & autotransfer_flags_list[AT_CANABSORB])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.absorbable) return TRUE
		if(whitelist & autotransfer_flags_list[AT_HEALTHY])
			if(isliving(prey))
				var/mob/living/L = prey
				if((L.getOxyLoss() + L.getToxLoss() + L.getFireLoss() + L.getBruteLoss() + L.getCloneLoss()) == 0) return TRUE
	else
		if(blacklist & autotransfer_flags_list_items[AT_ITEMS])
			if(isitem(prey)) return FALSE
		if(blacklist & autotransfer_flags_list_items[AT_TRASH])
			if(istype(prey, /obj/item/trash)) return FALSE
		if(blacklist & autotransfer_flags_list_items[AT_EGGS])
			if(istype(prey, /obj/item/storage/vore_egg)) return FALSE
		if(blacklist & autotransfer_flags_list_items[AT_REMAINS])
			if(istype(prey, /obj/item/digestion_remains)) return FALSE
		if(blacklist & autotransfer_flags_list_items[AT_INDIGESTIBLE])
			if(prey in items_preserved) return FALSE
		if(blacklist & autotransfer_flags_list_items[AT_RECYCLABLE])
			if(isitem(prey))
				var/obj/item/I = prey
				if(I.matter) return FALSE
		if(blacklist & autotransfer_flags_list_items[AT_ORES])
			if(istype(prey, /obj/item/ore)) return FALSE
		if(blacklist & autotransfer_flags_list_items[AT_CLOTHES])
			if(istype(prey, /obj/item/clothing) || istype(prey, /obj/item/storage)) return FALSE
		if(blacklist & autotransfer_flags_list_items[AT_FOOD])
			if(istype(prey, /obj/item/reagent_containers/food)) return FALSE
		if(whitelist == 0) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_ITEMS])
			if(isitem(prey)) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_TRASH])
			if(istype(prey, /obj/item/trash)) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_EGGS])
			if(istype(prey, /obj/item/storage/vore_egg)) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_REMAINS])
			if(istype(prey, /obj/item/digestion_remains)) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_INDIGESTIBLE])
			if(prey in items_preserved) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_RECYCLABLE])
			if(isitem(prey))
				var/obj/item/I = prey
				if(I.matter) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_ORES])
			if(istype(prey, /obj/item/ore)) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_CLOTHES])
			if(istype(prey, /obj/item/clothing) || istype(prey, /obj/item/storage)) return TRUE
		if(whitelist & autotransfer_flags_list_items[AT_FOOD])
			if(istype(prey, /obj/item/reagent_containers/food)) return TRUE
	return FALSE

// Belly copies and then returns the copy
// Needs to be updated for any var changes
/obj/belly/proc/copy(mob/new_owner)
	var/obj/belly/dupe = new /obj/belly(new_owner)
	dupe.belly_data = belly_data.clone()
	return dupe

/obj/belly/container_resist(mob/M)
	return relay_resist(M)

/obj/belly/proc/GetFullnessFromBelly()
	if(!belly_data.affects_vore_sprites)
		return 0
	var/belly_fullness = 0
	for(var/mob/living/M in src)
		if(belly_data.count_absorbed_prey_for_sprite || !M.absorbed)
			var/fullness_to_add = M.size_multiplier
			fullness_to_add *= M.mob_size / 20
			if(M.absorbed)
				fullness_to_add *= belly_data.absorbed_multiplier
			if(belly_data.health_impacts_size)
				if(ishuman(M))
					fullness_to_add *= (M.health + 100) / (M.getMaxHealth() + 100)
				else
					fullness_to_add *= M.health / M.getMaxHealth()
			if(fullness_to_add > 0)
				belly_fullness += fullness_to_add
	if(belly_data.count_liquid_for_sprite)
		belly_fullness += (reagents.total_volume / 100) * belly_data.liquid_multiplier
	if(belly_data.count_items_for_sprite)
		for(var/obj/item/I in src)
			var/fullness_to_add = 0
			if(I.w_class == ITEMSIZE_TINY)
				fullness_to_add = ITEMSIZE_COST_TINY
			else if(I.w_class == ITEMSIZE_SMALL)
				fullness_to_add = ITEMSIZE_COST_SMALL
			else if(I.w_class == ITEMSIZE_NORMAL)
				fullness_to_add = ITEMSIZE_COST_NORMAL
			else if(I.w_class == ITEMSIZE_LARGE)
				fullness_to_add = ITEMSIZE_COST_LARGE
			else if(I.w_class == ITEMSIZE_HUGE)
				fullness_to_add = ITEMSIZE_COST_HUGE
			else
				fullness_to_add = I.w_class
			fullness_to_add /= 32
			belly_fullness += fullness_to_add * belly_data.item_multiplier
	belly_fullness *= belly_data.size_factor_for_sprite
	return belly_fullness

/obj/item/debris_pack/digested
	name = "digested material"
	desc = "Some thoroughly digested mass of ... something. Might be useful for recycling."
	icon = 'icons/obj/recycling.dmi'
	icon_state = "matdust"
	color = "#664330"
	w_class = ITEMSIZE_SMALL

/obj/belly/proc/recycle(obj/item/O)
	if(!belly_data.recycling || (!LAZYLEN(O.matter) && !istype(O, /obj/item/ore)))
		return FALSE
	if(istype(O, /obj/item/ore))
		var/obj/item/ore/ore = O
		for(var/obj/item/ore_chunk/C in contents)
			if(istype(C))
				C.stored_ore[ore.material]++
				return TRUE
		var/obj/item/ore_chunk/newchunk = new /obj/item/ore_chunk(src)
		newchunk.stored_ore[ore.material]++
		return TRUE
	else
		var/list/modified_mats = list()
		var/trash = 1
		if(istype(O,/obj/item/trash))
			trash = 5
		if(istype(O,/obj/item/stack))
			var/obj/item/stack/S = O
			trash = S.amount
		for(var/mat in O.matter)
			modified_mats[mat] = O.matter[mat] * trash
		for(var/obj/item/debris_pack/digested/D in contents)
			if(istype(D))
				for(var/mat in modified_mats)
					D.matter[mat] += modified_mats[mat]
				if(O.w_class > D.w_class)
					D.w_class = O.w_class
				if(O.possessed_voice && O.possessed_voice.len)
					for(var/mob/living/voice/V in O.possessed_voice)
						D.inhabit_item(V, null, V.tf_mob_holder)
						qdel(V)
					O.possessed_voice = list()
				return TRUE
		var/obj/item/debris_pack/digested/D = new /obj/item/debris_pack/digested(src, modified_mats)
		if(O.possessed_voice && O.possessed_voice.len)
			for(var/mob/living/voice/V in O.possessed_voice)
				D.inhabit_item(V, null, V.tf_mob_holder)
				qdel(V)
			O.possessed_voice = list()
	return TRUE

/obj/belly/proc/owner_adjust_nutrition(amount = 0)
	if(belly_data.storing_nutrition && amount > 0)
		for(var/obj/item/reagent_containers/food/rawnutrition/R in contents)
			if(istype(R))
				R.stored_nutrition += amount
				return
		var/obj/item/reagent_containers/food/rawnutrition/NR = new /obj/item/reagent_containers/food/rawnutrition(src)
		NR.stored_nutrition += amount
		return
	else
		owner.adjust_nutrition(amount)

/obj/item/reagent_containers/food/rawnutrition
	name = "raw nutrition"
	desc = "A nutritious pile of converted mass ready for consumption."
	icon = 'icons/obj/recycling.dmi'
	icon_state = "matdust"
	color = "#664330"
	w_class = ITEMSIZE_SMALL
	var/stored_nutrition = 0

/obj/item/reagent_containers/food/rawnutrition/standard_feed_mob(mob/user, mob/target)
	if(isliving(target))
		var/mob/living/L = target
		L.nutrition += stored_nutrition
		stored_nutrition = 0
		qdel(src)
		return
	.=..()

// Updates the belly_surrounding list variable. Called in bellymodes_vr.dm
/obj/belly/proc/update_belly_surrounding()
	if(!contents.len && !LAZYLEN(owner.soulgem?.brainmobs))
		belly_surrounding = list()
		return
	belly_surrounding = get_belly_surrounding(contents)
	if(owner.soulgem?.linked_belly == src)
		belly_surrounding += owner.soulgem.brainmobs

// Recursive proc that returns all living mobs directly and indirectly inside a belly
// This can also be called more generically to get all living mobs not in bellies within any contents list
/obj/belly/proc/get_belly_surrounding(list/C)
	var/list/surrounding = list()
	for(var/thing in C)
		if(istype(thing,/mob/living))
			var/mob/living/L = thing
			surrounding.Add(L)
			surrounding.Add(get_belly_surrounding(L.contents))
		if(istype(thing,/obj/item))
			var/obj/item/I = thing
			surrounding.Add(get_belly_surrounding(I.contents))
	return surrounding

/obj/belly/proc/effective_emote_hearers()
	. = list(loc)
	for(var/atom/movable/AM as anything in contents)
		//if(AM.atom_flags & ATOM_HEAR)
		. += AM

/obj/belly/proc/get_belly_name(original)
	if(original)
		return belly_data.display_name ? belly_data.display_name : belly_data.name
	return belly_data.display_name ? lowertext(belly_data.display_name) : lowertext(belly_data.name)

/obj/belly/proc/toggle_displayed_message_flags(flags_to_set)
	belly_data.displayed_message_flags ^= flags_to_set

#undef MAX_ENTRY_MESSAGES
#undef ENTRY_MESSAGE_INTERVAL
