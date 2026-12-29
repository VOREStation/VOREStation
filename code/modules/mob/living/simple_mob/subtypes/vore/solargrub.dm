/*
A work in progress, lore will go here later. "Later." // Chompstation snrk, Rykka waz here. *pawstamp*
List of things solar grubs should be able to do:
1. What happened to item 1? Did one of you dorks eat it? :T -Ace
2. have three stages of growth depending on time. (Or energy drained altho that seems like a hard one to code)
3. be capable of eating people that get knocked out. (also be able to shock attackers that don’t wear insulated gloves.)
5. ((potentially use digested people to reproduce))
6. add glow?
*/

/datum/category_item/catalogue/fauna/solargrub		//TODO: VIRGO_LORE_WRITING_WIP
	name = "Solargrub"
	desc = "Some form of mutated space larva, they seem to crop up on space stations wherever there is power. \
	They seem to have the chance to cocoon and mutate if left alone, but no recorded instances of this have happened yet. \
	Therefore, if you see the grubs, kill them while they're small, or things might escalate." // TODO: PORT SOLAR MOTHS - Rykka
	value = CATALOGUER_REWARD_EASY

GLOBAL_VAR_INIT(moth_amount, 0)

/mob/living/simple_mob/vore/solargrub
	name = "juvenile solargrub"
	desc = "A young sparkling solargrub"
	catalogue_data = list(/datum/category_item/catalogue/fauna/solargrub)
	icon = 'icons/mob/vore.dmi'
	icon_state = "solargrub"
	icon_living = "solargrub"
	icon_dead = "solargrub-dead"

	var/charge = null // The amount of power we sucked off, in K as in THOUSANDS.

	var/can_evolve = 1 // To decide whether this subspecies is allowed to become a queen, which Ace has set as 0 because there's no evolution form yet.
	var/adult_forms = "/mob/living/simple_mob/vore/solarmoth" // This decides what mob the queen form is. ex adult_forms = /mob/living/simple_mob/subtypes/vore/solarmoth

	// Don't leave that as null if you add solar moths.

	faction = FACTION_GRUBS
	maxHealth = 50
	health = 50

	melee_damage_lower = 1
	melee_damage_upper = 3 	//low damage, but poison and stuns are strong

	movement_cooldown = 3

	meat_type = /obj/item/reagent_containers/food/snacks/meat/grubmeat
	meat_amount = 6

	response_help = "pokes"
	response_disarm = "pushes"
	response_harm = "roughly pushes"

	ai_holder_type = /datum/ai_holder/simple_mob/retaliate/solargrub
	say_list_type = /datum/say_list/solargrub

	var/poison_per_bite = 5 //grubs cause a shock when they bite someone
	var/poison_type = REAGENT_ID_SHOCKCHEM
	var/poison_chance = 50
	var/datum/powernet/PN            // Our powernet
	var/obj/structure/cable/attached        // the attached cable
	var/shock_chance = 10 // Beware
	var/powerdraw = 100000
	var/tracked = FALSE

	can_be_drop_prey = FALSE
	allow_mind_transfer = TRUE
	glow_override = TRUE

	export_research_value = TECHWEB_TIER_1_POINTS
	export_research_diminished_max = 6

/datum/say_list/solargrub
	emote_see = list("squelches", "squishes")

/mob/living/simple_mob/vore/solargrub/Initialize(mapload)
	. = ..()
	GLOB.existing_solargrubs += src

/mob/living/simple_mob/vore/solargrub/Life()
	. = ..()
	if(!.) return

	if(!ai_holder.target)
			//first, check for potential cables nearby to powersink
		var/turf/S = loc
		attached = locate(/obj/structure/cable) in S
		if(attached)
			set_AI_busy(TRUE)
			if(prob(2))
				src.visible_message(span_infoplain(span_bold("\The [src]") + " begins to sink power from the net."))
			if(prob(5))
				var/datum/effect/effect/system/spark_spread/sparks = new /datum/effect/effect/system/spark_spread()
				sparks.set_up(5, 0, get_turf(src))
				sparks.start()
			anchored = TRUE
			PN = attached.powernet
			PN.draw_power(powerdraw)
			charge = charge + (powerdraw/1000) //This adds raw powerdraw to charge(Charge is in Ks as in 1 = 1000)
			var/apc_drain_rate = 750 //Going to see if grubs are better as a minimal bother. previous value : 4000
			for(var/obj/machinery/power/terminal/T in PN.nodes)
				if(istype(T.master, /obj/machinery/power/apc))
					var/obj/machinery/power/apc/A = T.master
					if(A.operating && A.cell)
						var/cur_charge = A.cell.charge / CELLRATE
						var/drain_val = min(apc_drain_rate, cur_charge)
						A.cell.use(drain_val * CELLRATE)
		else if(!attached && anchored)
			anchored = FALSE
			PN = null
		if(prob(1) && charge >= 32000 && can_evolve == 1 && GLOB.moth_amount < 1) //it's reading from the moth_amount global list to determine if it can evolve. There should only ever be a maxcap of 1 existing solar moth alive at any time. TODO: make the code decrease the list after 1 has spawned this shift.
			anchored = 0
			PN = null
			release_vore_contents()
			if(prey_excludes)
				prey_excludes.Cut()
			GLOB.moth_amount = GLOB.moth_amount + 1
			death_star()

/mob/living/simple_mob/vore/solargrub/proc/death_star()
	visible_message(span_warning("\The [src]'s shell rips open and evolves!"))

/*
//Commenting this bit out. It's unncecessary, especially since we only use one form.
	var/chosen_form = pickweight(adult_forms)
	new chosen_form(get_turf(src))
*/
	new adult_forms(get_turf(src)) //Added this line to spawn the only form because the above is commented out.
	qdel(src)

/mob/living/simple_mob/vore/solargrub //active noms
	vore_bump_chance = 50
	vore_bump_emote = "applies minimal effort to try and slurp up"
	vore_active = TRUE
	vore_capacity = 1
	vore_pounce_chance = 0 //grubs only eat incapacitated targets

/mob/living/simple_mob/vore/solargrub/apply_melee_effects(atom/A)
	if(isliving(A))
		var/mob/living/L = A
		if(prob(shock_chance))
			A.emp_act(4) //The weakest strength of EMP
			playsound(src, 'sound/weapons/egloves.ogg', 75, 1)
			L.Weaken(4)
			L.Stun(4)
			L.stuttering = max(L.stuttering, 4)
			var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
			s.set_up(5, 1, L)
			s.start()
			visible_message(span_danger("The grub releases a powerful shock!"))
		else
			if(L.reagents)
				var/target_zone = pick(BP_TORSO,BP_TORSO,BP_TORSO,BP_L_LEG,BP_R_LEG,BP_L_ARM,BP_R_ARM,BP_HEAD)
				if(L.can_inject(src, null, target_zone))
					inject_poison(L, target_zone)

// Does actual poison injection, after all checks passed.
/mob/living/simple_mob/vore/solargrub/proc/inject_poison(mob/living/L, target_zone)
	if(prob(poison_chance))
		to_chat(L, span_warning("You feel a small shock rushing through your veins."))
		L.reagents.add_reagent(poison_type, poison_per_bite)

/mob/living/simple_mob/vore/solargrub/death()
	src.anchored = FALSE
	set_light(0)
	..()

/mob/living/simple_mob/vore/solargrub/Destroy()
	GLOB.existing_solargrubs -= src
	. = ..()

/mob/living/simple_mob/vore/solargrub/handle_light()
	. = ..()
	if(. == 0 && !is_dead())
		set_light(2.5, 1, COLOR_YELLOW)
		return 1
	else if(is_dead())
		glow_override = FALSE

/mob/living/simple_mob/vore/solargrub/load_default_bellies()
	var/datum/belly_data/custom_data = new /datum/belly_data/basic/solargrub(src)
	var/obj/belly/default_belly = new /obj/belly(src, custom_data, DEFAULT_SIMPLEMOB_SWALLOWTIME, DEFAULT_SIMPLEMOB_SWALLOWTIME)
	return default_belly

/datum/ai_holder/simple_mob/retaliate/solargrub/react_to_attack(atom/movable/attacker, ignore_timers)
	holder.anchored = FALSE
	holder.set_AI_busy(FALSE)
	..()
