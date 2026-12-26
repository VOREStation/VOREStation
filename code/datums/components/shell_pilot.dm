GLOBAL_LIST_INIT(protean_department_shells, list(
	DEPARTMENT_COMMAND = list("Command", "Clerical"),
	DEPARTMENT_SECURITY = list("Security"),
	DEPARTMENT_ENGINEERING = list("Engineering"),
	DEPARTMENT_MEDICAL = list("Surgeon", "Crisis"),
	DEPARTMENT_RESEARCH = list("Research"),
	DEPARTMENT_CARGO = list("Miner"),
	DEPARTMENT_CIVILIAN = list("Standard", "Service", "Janitor", "Clown")
))

/datum/component/ShellPilot
	var/mob/living/carbon/human/owner
	var/mob/living/silicon/robot/proteanshell/shell
	var/pilot_verb = /mob/living/carbon/human/proc/PilotBorgShell

/datum/component/ShellPilot/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

	owner = parent

/datum/component/ShellPilot/RegisterWithParent()
	add_verb(parent, pilot_verb)

/datum/component/ShellPilot/UnregisterFromParent()
	remove_verb(parent, pilot_verb)

/datum/component/ShellPilot/Destroy(force)
	if(shell)
		var/mob/living/silicon/robot/proteanshell/old_shell = DetachShell()
		INVOKE_ASYNC(old_shell, TYPE_PROC_REF(/mob, ghostize))

	owner = null
	return ..()

/datum/component/ShellPilot/proc/CanPilot()
	if(owner.stat || owner.incapacitated())
		to_chat(owner, span_warning("You must be awake and standing to perform this action!"))
		return FALSE

	if(owner.prey_controlled)
		to_chat(owner, span_warning("You cannot pilot a shell while you are in control of someone else's body."))
		return FALSE

	if(shell)
		to_chat(owner, span_warning("You are already piloting a shell."))
		return FALSE

	return TRUE

/datum/component/ShellPilot/proc/ShellUsableCheck(mob/living/silicon/robot/proteanshell/target_shell)
	return !target_shell.current_pilot && target_shell.stat != DEAD && !isbelly(target_shell.loc) && owner.Adjacent(target_shell) && (!target_shell.antag_shell || owner.mind?.special_role)

/datum/component/ShellPilot/proc/ShellJobs()
	var/datum/job/protean_job = SSjob.get_job(owner.mind?.assigned_role)
	var/list/job_shells = list()

	for(var/department in protean_job?.departments)
		var/list/department_shells = GLOB.protean_department_shells[department]
		if(department_shells)
			job_shells |= department_shells

	if(!length(job_shells))
		job_shells += "Standard"

	return job_shells

/datum/component/ShellPilot/proc/AllowedShellsFor(mob/living/silicon/robot/proteanshell/target_shell)
	return target_shell.shell_modules || ShellJobs()

/datum/component/ShellPilot/proc/ChooseShell()
	if(!CanPilot())
		return

	var/list/usable_shells = list()

	for(var/mob/living/silicon/robot/proteanshell/target_shell as anything in GLOB.available_proteanshells)
		if(ShellUsableCheck(target_shell))
			usable_shells += target_shell

	if(!length(usable_shells))
		to_chat(owner, span_warning("No usable shell within reach."))
		return

	var/mob/living/silicon/robot/proteanshell/target_shell = tgui_input_list(owner, "Which shell?", "Shell Choice", usable_shells)
	if(!(target_shell in GLOB.available_proteanshells) || !owner.Adjacent(target_shell))
		return

	if(target_shell.module && !(target_shell.modtype in AllowedShellsFor(target_shell)))
		to_chat(owner, span_warning("That shell is set up for another job. It needs a module reset before you can pilot it."))
		return

	if(!do_after(owner, 3 SECONDS, target = target_shell))
		return

	if(!CanPilot())
		return

	if(!owner.mind || !ShellUsableCheck(target_shell))
		to_chat(owner, span_warning("It is no longer possible to pilot \the [target_shell]."))
		return

	PilotShell(target_shell, AllowedShellsFor(target_shell))

/datum/component/ShellPilot/proc/PilotShell(mob/living/silicon/robot/proteanshell/target_shell, list/allowed_shells)
	log_and_message_admins("began piloting [target_shell].", owner)

	owner.stop_pulling()
	owner.pulledby?.stop_pulling()
	owner.buckled?.unbuckle_mob(owner)
	for(var/buckled_mob in owner.buckled_mobs)
		owner.riding_datum.force_dismount(buckled_mob)

	owner.drop_l_hand()
	owner.drop_r_hand()
	remove_micros(owner, owner)

	shell = target_shell
	target_shell.current_pilot = src
	GLOB.available_proteanshells -= target_shell

	RegisterSignal(target_shell, COMSIG_MOB_DEATH, PROC_REF(OnShellDeath))
	RegisterSignal(target_shell, COMSIG_MOB_GHOSTIZED, PROC_REF(OnShellGhostized))
	RegisterSignal(target_shell, COMSIG_MOB_LOGIN, PROC_REF(OnShellLogin))
	RegisterSignal(target_shell, COMSIG_QDELETING, PROC_REF(OnShellDeleted))

	target_shell.deployed = TRUE
	target_shell.restrict_modules_to = allowed_shells
	target_shell.SetName(owner.real_name)
	add_verb(target_shell, /mob/living/silicon/robot/proc/undeploy_act)
	target_shell.update_icon()

	target_shell.release_vore_contents(silent = TRUE)
	QDEL_LIST(target_shell.vore_organs)

	MovePilot(owner, target_shell)

	target_shell.updatename()
	target_shell.idcard.access = target_shell.proteanshell_access()

	owner.moveToNullspace()

// unlinks the shell and resets it back to an empty shell, returns the old shell
/datum/component/ShellPilot/proc/DetachShell()
	var/mob/living/silicon/robot/proteanshell/old_shell = shell

	UnregisterSignal(old_shell, list(COMSIG_MOB_DEATH, COMSIG_MOB_GHOSTIZED, COMSIG_MOB_LOGIN, COMSIG_QDELETING))
	old_shell.current_pilot = null
	shell = null
	GLOB.available_proteanshells += old_shell

	old_shell.deployed = FALSE
	old_shell.idcard.access = old_shell.proteanshell_access()
	remove_verb(old_shell, /mob/living/silicon/robot/proc/undeploy_act)
	old_shell.SetName(old_shell.proteanshell_name())
	old_shell.update_icon()

	return old_shell

/datum/component/ShellPilot/proc/ReleaseShell(pshell_message)
	var/mob/living/silicon/robot/proteanshell/old_shell = DetachShell()

	if(isbelly(old_shell.loc))
		owner.forceMove(old_shell.loc)
	else
		owner.forceMove(get_turf(old_shell))

	MovePilot(old_shell, owner)

	log_and_message_admins("stopped piloting [old_shell].", owner)

	if(pshell_message)
		to_chat(owner, span_notice(pshell_message))

	owner.reset_perspective()

/datum/component/ShellPilot/proc/MovePilot(mob/living/source, mob/living/target)
	target.ooc_notes = source.ooc_notes
	target.ooc_notes_favs = source.ooc_notes_favs
	target.ooc_notes_likes = source.ooc_notes_likes
	target.ooc_notes_maybes = source.ooc_notes_maybes
	target.ooc_notes_dislikes = source.ooc_notes_dislikes
	target.ooc_notes_style = source.ooc_notes_style
	source.copy_vore_prefs_to_mob(target)

	target.vore_selected = source.vore_selected
	source.vore_selected = null
	target.mob_belly_transfer(source)

	source.soulgem?.transfer_self(target)

	source.handle_belly_update()
	target.handle_belly_update()

	for(var/mob/living/dominated_brain/pilot_temp_brain in source)
		pilot_temp_brain.forceMove(target)
		pilot_temp_brain.UnregisterSignal(source, COMSIG_QDELETING)
		pilot_temp_brain.pred_body = target
		pilot_temp_brain.lets_register_our_signals()

	source.absorb_langs()
	target.absorb_langs()

	source.mind?.transfer_to(target)

/datum/component/ShellPilot/proc/CryoPilot(obj/machinery/cryopod/pod)
	if(shell.prey_controlled)
		return

	ReleaseShell()

	owner.forceMove(pod)
	pod.despawn_occupant(owner)

/datum/component/ShellPilot/proc/ShellDied(shell_digested)
	if(!shell_digested)
		ReleaseShell("Your shell has been destroyed.")
		return

	ReleaseShell("Your shell has been digested.")

	owner.death()

/datum/component/ShellPilot/proc/OnShellDeath()
	SIGNAL_HANDLER

	if(shell.prey_controlled)
		return

	INVOKE_ASYNC(src, PROC_REF(ShellDied), isbelly(shell.loc))

/datum/component/ShellPilot/proc/OnShellGhostized()
	SIGNAL_HANDLER

	shell.deployed = FALSE
	shell.resting = TRUE
	shell.lights_on = FALSE
	shell.update_icon()

/datum/component/ShellPilot/proc/OnShellLogin()
	SIGNAL_HANDLER

	if(shell.deployed)
		return

	shell.deployed = TRUE
	shell.update_icon()

/datum/component/ShellPilot/proc/OnShellDeleted()
	SIGNAL_HANDLER

	if(shell.prey_controlled)
		return

	INVOKE_ASYNC(src, PROC_REF(ReleaseShell))

/mob/living/carbon/human/proc/PilotBorgShell()
	set name = "Pilot Shell"
	set desc = "Take control of an unoccupied shell within reach."
	set category = "Abilities.General"

	var/datum/component/ShellPilot/pilot = GetComponent(/datum/component/ShellPilot)
	pilot?.ChooseShell()
