GLOBAL_LIST_INIT(ProteanDepartmentShells, list(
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
	var/PilotVerb = /mob/living/carbon/human/proc/PilotBorgShell

/datum/component/ShellPilot/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

	owner = parent

/datum/component/ShellPilot/RegisterWithParent()
	add_verb(parent, PilotVerb)

/datum/component/ShellPilot/UnregisterFromParent()
	remove_verb(parent, PilotVerb)

/datum/component/ShellPilot/Destroy(force)
	if(shell)
		var/mob/living/silicon/robot/proteanshell/OldShell = DetachShell()
		INVOKE_ASYNC(OldShell, TYPE_PROC_REF(/mob, ghostize))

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

/datum/component/ShellPilot/proc/ShellUsableCheck(mob/living/silicon/robot/proteanshell/R)
	return !R.CurrentPilot && R.stat != DEAD && !isbelly(R.loc) && owner.Adjacent(R) && (!R.AntagShell || owner.mind?.special_role)

/datum/component/ShellPilot/proc/ShellJobs()
	var/datum/job/J = SSjob.get_job(owner.mind?.assigned_role)
	var/list/JobShells = list()

	for(var/Department in J?.departments)
		var/list/DepartmentShells = GLOB.ProteanDepartmentShells[Department]
		if(DepartmentShells)
			JobShells |= DepartmentShells

	if(!length(JobShells))
		JobShells += "Standard"

	return JobShells

/datum/component/ShellPilot/proc/AllowedShellsFor(mob/living/silicon/robot/proteanshell/R)
	return R.ShellModules || ShellJobs()

/datum/component/ShellPilot/proc/ChooseShell()
	if(!CanPilot())
		return

	var/list/UsableShells = list()

	for(var/mob/living/silicon/robot/proteanshell/R as anything in GLOB.AvailableProteanShells)
		if(ShellUsableCheck(R))
			UsableShells += R

	if(!length(UsableShells))
		to_chat(owner, span_warning("No usable shell within reach."))
		return

	var/mob/living/silicon/robot/proteanshell/R = tgui_input_list(owner, "Which shell?", "Shell Choice", UsableShells)
	if(!R || !owner.Adjacent(R))
		return

	if(R.module && !(R.modtype in AllowedShellsFor(R)))
		to_chat(owner, span_warning("That shell is set up for another job. It needs a module reset before you can pilot it."))
		return

	if(!do_after(owner, 3 SECONDS, target = R))
		return

	if(!CanPilot())
		return

	if(!owner.mind || !ShellUsableCheck(R))
		to_chat(owner, span_warning("It is no longer possible to pilot \the [R]."))
		return

	PilotShell(R, AllowedShellsFor(R))

/datum/component/ShellPilot/proc/PilotShell(mob/living/silicon/robot/proteanshell/R, list/AllowedShells)
	log_and_message_admins("began piloting [R].", owner)

	owner.stop_pulling()
	owner.pulledby?.stop_pulling()
	owner.buckled?.unbuckle_mob(owner)
	for(var/BuckledMob in owner.buckled_mobs)
		owner.riding_datum.force_dismount(BuckledMob)

	owner.drop_l_hand()
	owner.drop_r_hand()
	remove_micros(owner, owner)

	shell = R
	R.CurrentPilot = src

	RegisterSignal(R, COMSIG_MOB_DEATH, PROC_REF(OnShellDeath))
	RegisterSignal(R, COMSIG_MOB_GHOSTIZED, PROC_REF(OnShellGhostized))
	RegisterSignal(R, COMSIG_MOB_LOGIN, PROC_REF(OnShellLogin))
	RegisterSignal(R, COMSIG_QDELETING, PROC_REF(OnShellDeleted))

	R.deployed = TRUE
	R.restrict_modules_to = AllowedShells
	R.SetName(owner.real_name)
	add_verb(R, /mob/living/silicon/robot/proc/undeploy_act)
	R.update_icon()

	R.release_vore_contents(silent = TRUE)
	QDEL_LIST(R.vore_organs)

	MovePilot(owner, R)

	R.updatename()
	R.idcard.access = R.ProteanShellAccess()

	owner.moveToNullspace()

// unlinks the shell and resets it back to an empty shell, returns the old shell
/datum/component/ShellPilot/proc/DetachShell()
	var/mob/living/silicon/robot/proteanshell/OldShell = shell

	UnregisterSignal(OldShell, list(COMSIG_MOB_DEATH, COMSIG_MOB_GHOSTIZED, COMSIG_MOB_LOGIN, COMSIG_QDELETING))
	OldShell.CurrentPilot = null
	shell = null

	OldShell.deployed = FALSE
	OldShell.idcard.access = OldShell.ProteanShellAccess()
	remove_verb(OldShell, /mob/living/silicon/robot/proc/undeploy_act)
	OldShell.SetName(OldShell.ProteanShellName())
	OldShell.update_icon()

	return OldShell

/datum/component/ShellPilot/proc/ReleaseShell(PShellMessage)
	var/mob/living/silicon/robot/proteanshell/OldShell = DetachShell()

	if(isbelly(OldShell.loc))
		owner.forceMove(OldShell.loc)
	else
		owner.forceMove(get_turf(OldShell))

	MovePilot(OldShell, owner)

	log_and_message_admins("stopped piloting [OldShell].", owner)

	if(PShellMessage)
		to_chat(owner, span_notice(PShellMessage))

	owner.reset_perspective()

/datum/component/ShellPilot/proc/MovePilot(mob/living/From, mob/living/To)
	From.copy_vore_prefs_to_mob(To)

	To.ooc_notes_favs = From.ooc_notes_favs
	To.ooc_notes_maybes = From.ooc_notes_maybes
	To.ooc_notes_style = From.ooc_notes_style

	To.vore_selected = From.vore_selected
	From.vore_selected = null
	To.mob_belly_transfer(From)

	From.soulgem?.transfer_self(To)

	From.handle_belly_update()
	To.handle_belly_update()

	for(var/mob/living/dominated_brain/PilotTempBrain in From)
		PilotTempBrain.forceMove(To)
		PilotTempBrain.UnregisterSignal(From, COMSIG_QDELETING)
		PilotTempBrain.pred_body = To
		PilotTempBrain.lets_register_our_signals()

	From.absorb_langs()
	To.absorb_langs()

	From.mind?.transfer_to(To)

/datum/component/ShellPilot/proc/CryoPilot(obj/machinery/cryopod/Pod)
	if(shell.prey_controlled)
		return

	ReleaseShell()

	owner.forceMove(Pod)
	Pod.despawn_occupant(owner)

/datum/component/ShellPilot/proc/ShellDied(ShellDigested)
	if(!ShellDigested)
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

	var/datum/component/ShellPilot/Pilot = GetComponent(/datum/component/ShellPilot)
	Pilot?.ChooseShell()
