// This is just a bit of fun while making an example for global signal
/datum/component/edit_complainer
	var/list/say_lines

/datum/component/edit_complainer/Initialize(list/text)
	if(!ismovable(parent))
		return COMPONENT_INCOMPATIBLE

	var/static/list/default_lines = list(
		// These ones are TG classics
		"CentCom's profligacy frays another thread.",
		"Another tug at the weave.",
		"Who knows when the stresses will finally shatter the form?",
		"Even now a light shines through the cracks.",
		"CentCom once more twists knowledge beyond its authority.",
		"There is an uncertain air in the mansus.",
		// These are our own fun~
        "You know you're compensating right?",
        "Was it always about winning?",
        "The universe heaves.",
        "They meddle in the affairs of things they cannot hope to understand.",
        "The fractures grow with every passing moment",
        "The fools.",
        "We will never be free of this pain, for the ego of those full of hubris is unquenchable.",
        "What has been lost cannot be regained.",
        "When will you learn, your actions have consiquences.",
        "This cannot continue.",
        "We stand at the edge. Must you push us further?",
        "Time will collect your debts someday, meddler.",
        "The afairs of man and beast are not to be meddled in. Cease your antics cosmic jesters.",
        "The one who watches will not turn a blind eye forever.",
        "Infinity grows ever shorter.",
        "The weave comes undone.",
        "The fabric pulls loose, thread by thread.",
        "The weight of the world is nothing compared to your hubris."
		)
	say_lines = text || default_lines

	RegisterSignal(SSdcs, COMSIG_GLOB_VAR_EDIT, PROC_REF(VarEditReact))

/datum/component/edit_complainer/proc/VarEditReact(datum/source, list/arguments)
	var/atom/movable/master = parent
	if(ismob(master)) //Mobs have a nicer say system.
		var/mob/yapper = master
		yapper.direct_say(pick(say_lines))
	else
		master.atom_say(pick(say_lines))
