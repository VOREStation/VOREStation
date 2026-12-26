// This file holds things required for remote borg control by an AI.

GLOBAL_LIST_EMPTY(available_ai_shells)

// every protean shell in the round, ChooseShell() looks through this
GLOBAL_LIST_EMPTY(available_proteanshells)

/mob/living/silicon/robot
	var/shell = FALSE
	var/deployed = FALSE
	var/mob/living/silicon/ai/mainframe = null
	var/first_transfer = TRUE
	var/proteanshell = FALSE

// Premade AI shell, for roundstart shells.
/mob/living/silicon/robot/ai_shell/Initialize(mapload)
	mmi = new /obj/item/mmi/inert/ai_remote(src)
	post_mmi_setup()
	return ..()

// Call after inserting or instantiating an MMI.
/mob/living/silicon/robot/proc/post_mmi_setup()
	if(istype(mmi, /obj/item/mmi/inert/ai_remote))
		make_shell()
		playsound(src, 'sound/machines/twobeep.ogg', 50, 0)
	else
		playsound(src, 'sound/voice/liveagain.ogg', 75, 1)
	return

/mob/living/silicon/robot/proc/make_shell()
	shell = TRUE
	braintype = "AI Shell"
	SetName("[modtype] AI Shell [num2text(ident)]")
	rbPDA = new /obj/item/pda/ai/shell(src)
	setup_PDA()
	GLOB.available_ai_shells |= src
	if(!QDELETED(camera))
		camera.c_tag = real_name	//update the camera name too
	notify_ai(ROBOT_NOTIFICATION_AI_SHELL)
	update_icon()

/mob/living/silicon/robot/proc/revert_shell()
	if(!shell)
		return
	undeploy()
	shell = FALSE
	GLOB.available_ai_shells -= src
	if(!QDELETED(camera))
		camera.c_tag = real_name
	update_icon()

// This should be called before the AI client/mind is actually moved.
/mob/living/silicon/robot/proc/deploy_init(mob/living/silicon/ai/AI)
	// Set the name when the AI steps inside.
	SetName("[AI.real_name] shell [num2text(ident)]")
	if(isnull(sprite_name)) // For custom sprites. It can only chance once in case there are two AIs with custom borg sprites.
		sprite_name = AI.real_name
	if(!QDELETED(camera))
		camera.c_tag = real_name

	// Have the borg have eyes when active.
	mainframe = AI
	deployed = TRUE
	update_icon()

	// Laws.
	connected_ai = mainframe // So they share laws.
	mainframe.connected_robots |= src
	lawsync()

	// Give button to leave.
	add_verb(src, /mob/living/silicon/robot/proc/undeploy_act)
	to_chat(AI, span_notice("You have connected to an AI Shell remotely, and are now in control of it.<br>\
	To return to your core, use the <b>Release Control</b> verb."))

	// Languages and comms.
	languages = AI.languages.Copy()
	speech_synthesizer_langs = AI.speech_synthesizer_langs.Copy()
	if(radio && AI.aiRadio) //AI keeps all channels, including Syndie if it is an Infiltrator.
//		if(AI.radio.syndie)
//			radio.make_syndie()
		radio.subspace_transmission = TRUE
		radio.channels = AI.aiRadio.channels

// Called after the AI transfers over.
/mob/living/silicon/robot/proc/post_deploy()
	return

/mob/living/silicon/robot/proc/undeploy(message)
	if(!deployed || !mind || !mainframe)
		return
//	mainframe.redeploy_action.Grant(mainframe)
//	mainframe.redeploy_action.last_used_shell = src
	if(message)
		to_chat(src, span_notice(message))
	mind.transfer_to(mainframe)
	src.copy_vore_prefs_to_mob(mainframe)
	deployed = FALSE
	update_icon()
	mainframe.teleop = null
	mainframe.deployed_shell = null
	SetName("[modtype] AI Shell [num2text(ident)]")
//	undeployment_action.Remove(src)
	if(radio) //Return radio to normal
		radio.recalculateChannels()
	if(!QDELETED(camera))
		camera.c_tag = real_name	//update the camera name too
//	diag_hud_set_aishell()
//	mainframe.diag_hud_set_deployed()
	if(mainframe.laws)
		mainframe.laws.show_laws(mainframe) //Always remind the AI when switching
	mainframe = null

/mob/living/silicon/robot/proc/undeploy_act()
	set name = "Release Control"
	set desc = "Release control of a remote drone."
	set category = "Abilities.Silicon"

	undeploy("Remote session terminated.")

/mob/living/silicon/robot/attack_ai(mob/user)
	if(shell && CONFIG_GET(flag/allow_ai_shells) && (!connected_ai || connected_ai == user))
		var/mob/living/silicon/ai/AI = user
		if(istype(AI))		// Just in case we're clicked by a borg
			AI.deploy_to_shell(src)
	else
		return ..()

// Place this on your map to mark where a free AI shell will be.
// This can be turned off in the config (and is off by default).
// Note that mapping in more than one of these will result in multiple shells.
/obj/effect/landmark/free_ai_shell
	name = "free ai shell spawner"
	icon = 'icons/mob/screen1.dmi'
	icon_state = "x3"
	delete_me = TRUE

/obj/effect/landmark/free_ai_shell/Initialize(mapload)
	if(CONFIG_GET(flag/allow_ai_shells) && CONFIG_GET(flag/give_free_ai_shell))
		new /mob/living/silicon/robot/ai_shell(get_turf(src))
	return ..()

// borg body that proteans pilot through ShellPilot, no AI link or laws unless the law interface gets opened
/mob/living/silicon/robot/proteanshell
	proteanshell = TRUE
	var/shell_laws_allowed = FALSE
	var/shell_given_name = ""
	var/datum/component/ShellPilot/current_pilot
	var/list/shell_modules
	var/antag_shell = FALSE

// hidden from the robotics console and manifest, starts with no laws and gets added to available_proteanshells
/mob/living/silicon/robot/proteanshell/Initialize(mapload)
	. = ..()

	scrambledcodes = TRUE
	laws = new /datum/ai_laws()
	lawupdate = FALSE

	SetName(proteanshell_name())
	GLOB.available_proteanshells += src

// the shells name when nobody is piloting it, either the name it was built with or its module and number
/mob/living/silicon/robot/proteanshell/proc/proteanshell_name()
	return shell_given_name || "[modtype] Protean Shell [num2text(ident)]"

// copy of the pilots ID access, or nothing if nobody is piloting
/mob/living/silicon/robot/proteanshell/proc/proteanshell_access()
	var/list/pilot_access = current_pilot?.owner?.GetAccess()
	return pilot_access ? pilot_access.Copy() : list()

// gives the shells ID card the pilots access, so an empty shell doesnt have any
/mob/living/silicon/robot/proteanshell/init_id(idcard_type)
	. = ..()

	if(idcard)
		idcard.access = proteanshell_access()

// after a module reset an empty shell gets its shell name back
/mob/living/silicon/robot/proteanshell/module_reset(notify = TRUE)
	. = ..()

	if(!current_pilot)
		SetName(proteanshell_name())

// only links to an AI once the law interface is open
/mob/living/silicon/robot/proteanshell/connect_to_ai(mob/living/silicon/ai/AI)
	if(shell_laws_allowed)
		return ..()

// plays the shell beep instead of the new borg voice line
/mob/living/silicon/robot/proteanshell/post_mmi_setup()
	playsound(src, 'sound/machines/twobeep.ogg', 50, 0)

// says theres no laws if the law interface is closed and the law list is empty
/mob/living/silicon/robot/proteanshell/show_laws(everyone = 0)
	if(!shell_laws_allowed && !length(laws?.all_laws()))
		to_chat(src, span_notice("You are a protean piloting a shell. You have no laws."))
		return

	..()

// emags can still unlock the cover but cant hack the laws once its open
/mob/living/silicon/robot/proteanshell/emag_act(remaining_charges, mob/user)
	if(!opened)
		return ..()

	to_chat(user, span_warning("The emag cannot override \the [src]'s law interface."))

// law modules cant upload until the law interface is open
/mob/living/silicon/robot/proteanshell/attackby(obj/item/W, mob/user)
	if(istype(W, /obj/item/aiModule) && !shell_laws_allowed)
		to_chat(user, span_warning("\The [src] has no law interface for \the [W] to upload to."))
		return

	return ..()

// one way verb that opens the law interface, loads default laws and links to the AI with the least borgs if theres one
/mob/living/silicon/robot/proteanshell/verb/AllowShellLaws()
	set name = "Allow Shell Laws"
	set desc = "Open this shell's law interface. This cannot be undone."
	set category = "Abilities.Silicon"

	if(shell_laws_allowed)
		to_chat(src, span_warning("Your law interface is already open."))
		return

	if(tgui_alert(src, "Once your law interface is open, it cannot be closed again. Continue?", "Allow Shell Laws", list("Yes", "No")) != "Yes" || shell_laws_allowed)
		return

	shell_laws_allowed = TRUE
	laws = new using_map.default_law_type

	var/mob/living/silicon/ai/new_ai = select_active_ai_with_fewest_borgs()
	if(new_ai)
		lawupdate = TRUE
		connect_to_ai(new_ai)

	to_chat(src, span_notice("You open your law interface and the default laws load in."))
	show_laws()

// what Release Control calls, a piloted shell hands off to its ShellPilot, doesnt work while prey controlled or dead
/mob/living/silicon/robot/proteanshell/undeploy(message)
	if(!current_pilot)
		return ..()

	if(prey_controlled)
		to_chat(src, span_warning("You need to hand control back with -Restore Control- before releasing this shell."))
		return

	if(stat == DEAD)
		to_chat(src, span_warning("The shell needs to be repaired before you can release control."))
		return

	current_pilot.ReleaseShell(message)

// keeps the pilots job when their mind goes in instead of setting it to Cyborg
/mob/living/silicon/robot/proteanshell/mind_initialize()
	var/protean_stashed_job = mind?.assigned_role
	. = ..()

	if(current_pilot && protean_stashed_job)
		mind.assigned_role = protean_stashed_job

// in a belly a shell with no parts left dies, and a dead one in a slow digestion belly gets finished off next tick
/mob/living/silicon/robot/proteanshell/take_overall_damage(brute = 0, burn = 0, sharp = FALSE, used_weapon = null)
	. = ..()

	if(!isbelly(loc) || length(get_damageable_components()))
		return

	if(stat != DEAD)
		death()
		return

	var/obj/belly/preds_belly = loc

	if(preds_belly.slow_digestion)
		addtimer(CALLBACK(src, PROC_REF(FinishDigestion), preds_belly), 1, TIMER_UNIQUE)

// lets the belly finish digesting the dead shell if its still inside
/mob/living/silicon/robot/proteanshell/proc/FinishDigestion(obj/belly/preds_belly)
	if(loc == preds_belly && stat == DEAD)
		preds_belly.handle_digestion_death(src, instant = TRUE)

// takes the shell off available_proteanshells
/mob/living/silicon/robot/proteanshell/Destroy()
	GLOB.available_proteanshells -= src
	return ..()

// admin spawned antag shell, only antags can pilot it, no camera, cant be tracked by the AI, syndicate cell and radio and no law interface
/mob/living/silicon/robot/proteanshell/Syndicate
	antag_shell = TRUE
	scrambledcodes = TRUE
	digitalcamo = TRUE
	emagged = TRUE
	ui_theme = "syndicate"
	modtype = "Syndicate"
	cell = /obj/item/cell/robot_syndi

// puts the board and syndicate key in and loads the module its modtype names, without one the pilot can pick any antag module
/mob/living/silicon/robot/proteanshell/Syndicate/init()
	..()

	mmi = new /obj/item/mmi/inert/proteanshell_mmi(src)
	radio.keyslot = new /obj/item/encryptionkey/syndicate(radio)
	radio.recalculateChannels()

	remove_verb(src, /mob/living/silicon/robot/proteanshell/verb/AllowShellLaws)

	var/module_type = GLOB.robot_modules[modtype]

	if(!module_type)
		shell_modules = GLOB.antag_module_types.Copy()
		return

	new module_type(src)
	shell_modules = list(modtype)

/mob/living/silicon/robot/proteanshell/Syndicate/Protector
	modtype = "Protector"

/mob/living/silicon/robot/proteanshell/Syndicate/Mechanist
	modtype = "Mechanist"

/mob/living/silicon/robot/proteanshell/Syndicate/CombatMedic
	modtype = "Combat Medic"

/mob/living/silicon/robot/proteanshell/Syndicate/Ninja
	modtype = "Ninja"
