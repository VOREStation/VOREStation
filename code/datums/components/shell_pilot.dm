// which shell modules each department can pilot, ShellJobs() reads this
GLOBAL_LIST_INIT(ProteanDepartmentShells, list(
	DEPARTMENT_COMMAND = list("Command"),
	DEPARTMENT_SECURITY = list("Security"),
	DEPARTMENT_ENGINEERING = list("Engineering"),
	DEPARTMENT_MEDICAL = list("Surgeon", "Crisis"),
	DEPARTMENT_RESEARCH = list("Research"),
	DEPARTMENT_CARGO = list("Miner"),
	DEPARTMENT_CIVILIAN = list("Standard", "Service", "Janitor", "Clown", "Clerical")
))

// lets the human this is on pilot a ProteanShell, proteans get it through species_component
/datum/component/ShellPilot
	var/mob/living/carbon/human/Owner
	var/mob/living/silicon/robot/ProteanShell/Shell
	var/PilotVerb = /mob/living/carbon/human/proc/PilotBorgShell

// only goes on humans, anything else gets refused and the component gets deleted
/datum/component/ShellPilot/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

	Owner = parent

// gives the owner the pilot verb
/datum/component/ShellPilot/RegisterWithParent()
	add_verb(parent, PilotVerb)

// takes the pilot verb away
/datum/component/ShellPilot/UnregisterFromParent()
	remove_verb(parent, PilotVerb)

// if the component goes away while piloting, like the owner getting deleted, it frees the shell and ghosts whoever is in it
/datum/component/ShellPilot/Destroy(force)
	if(Shell)
		var/mob/living/silicon/robot/ProteanShell/OldShell = DetachShell()
		INVOKE_ASYNC(OldShell, TYPE_PROC_REF(/mob, ghostize))

	Owner = null
	return ..()

// checks if the owner can start piloting, subtypes add their own checks on top
/datum/component/ShellPilot/proc/CanPilot()
	if(Owner.stat || Owner.incapacitated())
		to_chat(Owner, span_warning("You must be awake and standing to perform this action!"))
		return FALSE

	if(Owner.prey_controlled)
		to_chat(Owner, span_warning("You cannot pilot a shell while you are in control of someone else's body."))
		return FALSE

	if(Shell)
		to_chat(Owner, span_warning("You are already piloting a shell."))
		return FALSE

	return TRUE

// TRUE if nobody is piloting the shell, its alive, not in a belly, next to the owner and the owner is an antag if its an antag shell
/datum/component/ShellPilot/proc/ShellUsableCheck(mob/living/silicon/robot/ProteanShell/R)
	return !R.CurrentPilot && R.stat != DEAD && !isbelly(R.loc) && Owner.Adjacent(R) && (!R.AntagShell || Owner.mind?.special_role)

// shell modules the owners job allows, or just Standard if the job doesnt have any
/datum/component/ShellPilot/proc/ShellJobs()
	var/datum/job/J = SSjob.get_job(Owner.mind?.assigned_role)
	var/list/JobShells = list()

	for(var/Department in J?.departments)
		var/list/DepartmentShells = GLOB.ProteanDepartmentShells[Department]
		if(DepartmentShells)
			JobShells |= DepartmentShells

	if(!length(JobShells))
		JobShells += "Standard"

	return JobShells

// shell modules the owner can use in this shell, the shells own list if it has one or what the owners job allows
/datum/component/ShellPilot/proc/AllowedShellsFor(mob/living/silicon/robot/ProteanShell/R)
	return R.ShellModules || ShellJobs()

// where the verb starts, lists shells the owner can use, lets them pick one, waits 3 seconds, checks again and then pilots it
/datum/component/ShellPilot/proc/ChooseShell()
	if(!CanPilot())
		return

	var/list/UsableShells = list()
	var/WrongModule = FALSE

	for(var/mob/living/silicon/robot/ProteanShell/R as anything in GLOB.AvailableProteanShells)
		if(!ShellUsableCheck(R))
			continue
		if(R.module && !(R.modtype in AllowedShellsFor(R)))
			WrongModule = TRUE
			continue
		UsableShells += R

	if(!length(UsableShells) && WrongModule)
		to_chat(Owner, span_warning("That shell is set up for another job. It needs a module reset before you can pilot it."))
		return

	if(!length(UsableShells))
		to_chat(Owner, span_warning("No usable shell within reach."))
		return

	var/mob/living/silicon/robot/ProteanShell/R = tgui_input_list(Owner, "Which shell?", "Shell Choice", UsableShells)
	if(!R || !Owner.Adjacent(R))
		return

	if(!do_after(Owner, 3 SECONDS, target = R))
		return

	if(!CanPilot())
		return

	if(!Owner.mind || !ShellUsableCheck(R))
		to_chat(Owner, span_warning("It is no longer possible to pilot \the [R]."))
		return

	PilotShell(R, AllowedShellsFor(R))

// links the shell, listens to its signals, sets it up as the owner, then moves the pilot in and
// parks the body in nullspace
/datum/component/ShellPilot/proc/PilotShell(mob/living/silicon/robot/ProteanShell/R, list/AllowedShells)
	log_and_message_admins("began piloting [R].", Owner)

	Owner.stop_pulling()
	Owner.pulledby?.stop_pulling()
	Owner.buckled?.unbuckle_mob(Owner)
	for(var/BuckledMob in Owner.buckled_mobs)
		Owner.riding_datum.force_dismount(BuckledMob)

	Owner.drop_l_hand()
	Owner.drop_r_hand()
	remove_micros(Owner, Owner)

	Shell = R
	R.CurrentPilot = src

	RegisterSignal(R, COMSIG_MOB_DEATH, PROC_REF(OnShellDeath))
	RegisterSignal(R, COMSIG_MOB_GHOSTIZED, PROC_REF(OnShellGhostized))
	RegisterSignal(R, COMSIG_MOB_LOGIN, PROC_REF(OnShellLogin))
	RegisterSignal(R, COMSIG_QDELETING, PROC_REF(OnShellDeleted))

	R.deployed = TRUE
	R.restrict_modules_to = AllowedShells
	R.SetName(Owner.real_name)
	add_verb(R, /mob/living/silicon/robot/proc/undeploy_act)
	R.update_icon()

	R.release_vore_contents(silent = TRUE)
	QDEL_LIST(R.vore_organs)

	MovePilot(Owner, R)

	R.updatename()
	R.idcard.access = R.ProteanShellAccess()

	Owner.moveToNullspace()

// unlinks the shell and resets it back to an empty shell, returns the old shell
/datum/component/ShellPilot/proc/DetachShell()
	var/mob/living/silicon/robot/ProteanShell/OldShell = Shell

	UnregisterSignal(OldShell, list(COMSIG_MOB_DEATH, COMSIG_MOB_GHOSTIZED, COMSIG_MOB_LOGIN, COMSIG_QDELETING))
	OldShell.CurrentPilot = null
	Shell = null

	OldShell.deployed = FALSE
	OldShell.idcard.access = OldShell.ProteanShellAccess()
	remove_verb(OldShell, /mob/living/silicon/robot/proc/undeploy_act)
	OldShell.SetName(OldShell.ProteanShellName())
	OldShell.update_icon()

	return OldShell

// ends piloting, frees the shell, puts the body back next to it or in the belly its in, then moves the pilot back
/datum/component/ShellPilot/proc/ReleaseShell(PShellMessage)
	var/mob/living/silicon/robot/ProteanShell/OldShell = DetachShell()

	if(isbelly(OldShell.loc))
		Owner.forceMove(OldShell.loc)
	else
		Owner.forceMove(get_turf(OldShell))

	MovePilot(OldShell, Owner)

	log_and_message_admins("stopped piloting [OldShell].", Owner)

	if(PShellMessage)
		to_chat(Owner, span_notice(PShellMessage))

	Owner.reset_perspective()

// moves the pilot from one body to the other and works both ways, vore prefs, OOC notes, bellies, soulgem, dominated brains, languages and the mind last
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

// when a cryo pod despawns the shell the pilot goes back to their body and the pod despawns the body too, does nothing while the shell is prey controlled
/datum/component/ShellPilot/proc/CryoPilot(obj/machinery/cryopod/Pod)
	if(Shell.prey_controlled)
		return

	ReleaseShell()

	Owner.forceMove(Pod)
	Pod.despawn_occupant(Owner)

// kicks the pilot out of a dead shell, if the shell got digested the owner dies too
/datum/component/ShellPilot/proc/ShellDied(ShellDigested)
	if(!ShellDigested)
		ReleaseShell("Your shell has been destroyed.")
		return

	ReleaseShell("Your shell has been digested.")

	Owner.death()

// runs when the shell dies, does nothing while the shell is prey controlled
/datum/component/ShellPilot/proc/OnShellDeath()
	SIGNAL_HANDLER

	if(Shell.prey_controlled)
		return

	INVOKE_ASYNC(src, PROC_REF(ShellDied), isbelly(Shell.loc))

// if the pilot ghosts out the shell powers down, no eyes, resting and lights off
/datum/component/ShellPilot/proc/OnShellGhostized()
	SIGNAL_HANDLER

	Shell.deployed = FALSE
	Shell.resting = TRUE
	Shell.lights_on = FALSE
	Shell.update_icon()

// turns the shells eyes back on when the pilot logs back in
/datum/component/ShellPilot/proc/OnShellLogin()
	SIGNAL_HANDLER

	if(Shell.deployed)
		return

	Shell.deployed = TRUE
	Shell.update_icon()

// sends the pilot back to their body before the shells deleted, unless the shell is prey controlled
/datum/component/ShellPilot/proc/OnShellDeleted()
	SIGNAL_HANDLER

	if(Shell.prey_controlled)
		return

	INVOKE_ASYNC(src, PROC_REF(ReleaseShell))

// hands off to the ShellPilot component
/mob/living/carbon/human/proc/PilotBorgShell()
	set name = "Pilot Shell"
	set desc = "Take control of an unoccupied shell within reach."
	set category = "Abilities.General"

	var/datum/component/ShellPilot/Pilot = GetComponent(/datum/component/ShellPilot)
	Pilot?.ChooseShell()
