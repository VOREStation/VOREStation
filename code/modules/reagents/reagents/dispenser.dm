/datum/reagent/aluminum
	name = REAGENT_ALUMINIUM
	id = REAGENT_ID_ALUMINIUM
	description = "A silvery white and ductile member of the boron group of chemical elements."
	taste_description = "metal"
	taste_mult = 1.1
	reagent_state = SOLID
	color = "#A8A8A8"
	scannable = SCANNABLE_ADVANCED
	supply_conversion_value = 1  // has sheet value
	industrial_use = REFINERYEXPORT_REASON_RAW

/datum/reagent/calcium
	name = REAGENT_CALCIUM
	id = REAGENT_ID_CALCIUM
	description = "A chemical element, the building block of bones."
	taste_description = "metallic chalk" // Apparently, calcium tastes like calcium.
	taste_mult = 1.3
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#e9e6e4"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW

//VOREStation Edit
/datum/reagent/calcium/affect_ingest(mob/living/carbon/M, alien, removed)
	if(ishuman(M) && rand(1,10000) == 1)
		var/mob/living/carbon/human/H = M
		for(var/obj/item/organ/external/O in H.bad_external_organs)
			if(O.status & ORGAN_BROKEN)
				O.mend_fracture()
				H.custom_pain("You feel the agonizing power of calcium mending your bones!",60)
				H.AdjustWeakened(1)
				break // Only mend one bone, whichever comes first in the list
//VOREStation Edit End

/datum/reagent/carbon
	name = REAGENT_CARBON
	id = REAGENT_ID_CARBON
	description = "A chemical element, the building block of life."
	taste_description = "sour chalk"
	taste_mult = 1.5
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#1C1300"
	ingest_met = REM * 5
	supply_conversion_value = REFINERYEXPORT_VALUE_UNWANTED
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/carbon/affect_ingest(mob/living/carbon/M, alien, removed)
	if(alien == IS_DIONA)
		return
	if(M.ingested && M.ingested.reagent_list.len > 1) // Need to have at least 2 reagents - cabon and something to remove
		var/effect = 1 / (M.ingested.reagent_list.len - 1)
		for(var/datum/reagent/R in M.ingested.reagent_list)
			if(R == src)
				continue
			M.ingested.remove_reagent(R.id, removed * effect)

/datum/reagent/carbon/touch_turf(turf/T)
	..()
	if(!istype(T, /turf/space))
		var/obj/effect/decal/cleanable/dirt/dirtoverlay = locate(/obj/effect/decal/cleanable/dirt, T)
		if (!dirtoverlay)
			dirtoverlay = new/obj/effect/decal/cleanable/dirt(T)
			dirtoverlay.alpha = volume * 30
		else
			dirtoverlay.alpha = min(dirtoverlay.alpha + volume * 30, 255)

/datum/reagent/chlorine
	name = REAGENT_CHLORINE
	id = REAGENT_ID_CHLORINE
	description = "A chemical element with a characteristic odour."
	taste_description = "pool water"
	reagent_state = GAS
	color = "#808080"
	scannable = SCANNABLE_ADVANCED
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW
	coolant_modifier = 0.15

/datum/reagent/chlorine/affect_blood(mob/living/carbon/M, alien, removed)
	M.take_organ_damage(1*REM, 0)

/datum/reagent/chlorine/affect_touch(mob/living/carbon/M, alien, removed)
	M.take_organ_damage(1*REM, 0)

/datum/reagent/copper
	name = REAGENT_COPPER
	id = REAGENT_ID_COPPER
	description = "A highly ductile metal."
	taste_description = "pennies"
	color = "#6E3B08"
	scannable = SCANNABLE_BENEFICIAL
	supply_conversion_value = 0.5 SHEET_TO_REAGENT_EQUIVILENT // has sheet value
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/ethanol
	name = REAGENT_ETHANOL //Parent class for all alcoholic reagents.
	id = REAGENT_ID_ETHANOL
	description = "A well-known alcohol with a variety of applications."
	taste_description = "pure alcohol"
	reagent_state = LIQUID
	scannable = SCANNABLE_BENEFICIAL
	color = "#404030"
	cup_prefix = "alcoholic"

	ingest_met = REM * 2

	var/nutriment_factor = 0
	var/strength = 10 // This is, essentially, units between stages - the lower, the stronger. Less fine tuning, more clarity.
	var/toxicity = 1

	var/druggy = 0
	var/adj_temp = 0
	var/targ_temp = 310
	var/halluci = 0

	glass_name = REAGENT_ID_ETHANOL
	glass_desc = "A well-known alcohol with a variety of applications."
	allergen_factor = 1	//simulates mixed drinks containing less of the allergen, as they have only a single actual reagent unlike food

	affects_robots = 1 //kiss my shiny metal ass
	wiki_flag = WIKI_DRINK
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_FOOD
	coolant_modifier = 1.15

/datum/reagent/ethanol/touch_mob(mob/living/L, amount)
	..()
	if(istype(L))
		L.adjust_fire_stacks(amount / 15)

/datum/reagent/ethanol/affect_blood(mob/living/carbon/M, alien, removed) //This used to do just toxin. That's boring. Let's make this FUN.
	if(issmall(M))
		removed *= 2

	var/strength_mod = 3 //Alcohol is 3x stronger when injected into the veins.
	if(!strength_mod)
		return

	if(!(M.isSynthetic()))
		M.add_chemical_effect(CE_ALCOHOL, 1)
		var/effective_dose = dose * strength_mod * (1 + volume/60) //drinking a LOT will make you go down faster

		if(effective_dose >= (strength * M.species.chem_strength_alcohol)) // Early warning
			M.make_dizzy(18) // It is decreased at the speed of 3 per tick
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 2) // Slurring
			M.slurring = max(M.slurring, 90)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 3) // Confusion - walking in random directions
			M.Confuse(60)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 4) // Blurry vision
			M.eye_blurry = max(M.eye_blurry, 30)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 5) // Drowsyness - periodically falling asleep
			M.drowsyness = max(M.drowsyness, 60)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 6) // Toxic dose
			M.add_chemical_effect(CE_ALCOHOL_TOXIC, toxicity*3)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 7) // Pass out
			M.Paralyse(60)
			M.Sleeping(90)

		if(druggy != 0)
			M.druggy = max(M.druggy, druggy*3)

		if(adj_temp > 0 && M.bodytemperature < targ_temp) // 310 is the normal bodytemp. 310.055
			M.bodytemperature = min(targ_temp, M.bodytemperature + (adj_temp * TEMPERATURE_DAMAGE_COEFFICIENT))
		if(adj_temp < 0 && M.bodytemperature > targ_temp)
			M.bodytemperature = min(targ_temp, M.bodytemperature - (adj_temp * TEMPERATURE_DAMAGE_COEFFICIENT))

		if(halluci)
			M.hallucination = max(M.hallucination, halluci*3)

/datum/reagent/ethanol/affect_ingest(mob/living/carbon/M, alien, removed)
	var/ep_base_power = 60	//base nutrition gain for ethanol-processing synthetics, reduced by alcohol strength
	var/ep_final_mod = 30	//final divisor on nutrition gain
	if(issmall(M))
		removed *= 2

	if(!(M.species.allergens & allergen_type) && !(M.species.medallergens & medallergen_type) && !(M.isSynthetic()))	//assuming it doesn't cause a horrible reaction, we get the nutrition effects - VOREStation Edit (added synth check)
		M.adjust_nutrition(nutriment_factor * removed)

	if(M.isSynthetic() && M.nutrition < 500 && M.species.robo_ethanol_proc)
		M.adjust_nutrition(round(max(0,ep_base_power - strength) * removed)/ep_final_mod)	//the stronger it is, the more juice you gain

	var/effective_dose = dose
	if(!effective_dose)
		return

	if(M.species.robo_ethanol_drunk || !(M.isSynthetic()))
		M.add_chemical_effect(CE_ALCOHOL, 1)

		if(effective_dose >= (strength * M.species.chem_strength_alcohol)) // Early warning
			M.make_dizzy(6) // It is decreased at the speed of 3 per tick
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 2) // Slurring
			M.slurring = max(M.slurring, 30)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 3) // Confusion - walking in random directions
			M.Confuse(20)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 4) // Blurry vision
			M.eye_blurry = max(M.eye_blurry, 10)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 5) // Drowsyness - periodically falling asleep
			M.drowsyness = max(M.drowsyness, 20)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 6) // Toxic dose
			M.add_chemical_effect(CE_ALCOHOL_TOXIC, toxicity)
		if(effective_dose >= (strength * M.species.chem_strength_alcohol) * 7) // Pass out
			M.Paralyse(20)
			M.Sleeping(30)

		if(druggy != 0)
			M.druggy = max(M.druggy, druggy)

		if(halluci)
			M.hallucination = max(M.hallucination, halluci)

		if(adj_temp > 0 && M.bodytemperature < targ_temp) // 310 is the normal bodytemp. 310.055
			M.bodytemperature = min(targ_temp, M.bodytemperature + (adj_temp * TEMPERATURE_DAMAGE_COEFFICIENT))
		if(adj_temp < 0 && M.bodytemperature > targ_temp)
			M.bodytemperature = min(targ_temp, M.bodytemperature - (adj_temp * TEMPERATURE_DAMAGE_COEFFICIENT))

/datum/reagent/ethanol/touch_obj(obj/O)
	..()
	if(istype(O, /obj/item/paper))
		var/obj/item/paper/paperaffected = O
		paperaffected.clearpaper()
		to_chat(usr, "The solution dissolves the ink on the paper.")
		return
	if(istype(O, /obj/item/book))
		if(volume < 5)
			return
		if(istype(O, /obj/item/book/tome))
			to_chat(usr, span_notice("The solution does nothing. Whatever this is, it isn't normal ink."))
			return
		var/obj/item/book/affectedbook = O
		affectedbook.dat = null
		to_chat(usr, span_notice("The solution dissolves the ink on the book."))
	return

/datum/reagent/ethanol/handle_addiction(mob/living/carbon/M, alien)
	// A copy of the base with withdrawl, but with much less effects, such as vomiting.
	var/current_addiction = M.get_addiction_to_reagent(id)
	var/realistic_addiction = FALSE //DEFAULT set to FALSE. Toggle to TRUE for a more realistic addiction with potentially fatal side effects.
	// slow degrade
	if(prob(8))
		current_addiction  -= 1
	// withdrawl mechanics
	if(!(CE_STABLE in M.chem_effects)) //Without stabilization effects
		if(current_addiction <= 60)
			M.pulse = PULSE_2FAST
		if(prob(2))
			if(current_addiction < 90 && prob(10))
				to_chat(M, span_warning("[pick("You feel miserable.","You feel nauseous.","You get a raging headache.")]"))
				M.adjustHalLoss(7)
				M.make_jittery(25) //Restlessness.
			else if(current_addiction <= 20)
				to_chat(M, span_danger("You feel absolutely awful. You need some some liquor. Now."))
				if(realistic_addiction && prob(20)) //1 in 5 on a 1 in 50, so 1 in 250 chance. DTs
					to_chat(src, span_red("You have a seizure!"))
					for(var/mob/O in viewers(M, null))
						if(O == src)
							continue
						O.show_message(span_danger("[M] starts having a seizure!"), 1)
					M.Paralyse(10)
					M.Sleeping(10)
					M.make_jittery(1000)
			else if(current_addiction <= 50)
				to_chat(M, span_warning("You're really craving some alcohol. You feel nauseated."))
				if(realistic_addiction)
					M.emote("vomit")
					M.AdjustConfused(10) // Disorientation.
			else if(current_addiction <= 100)
				to_chat(M, span_notice("You're feeling the need for some booze."))
			// effects
			if(current_addiction < 60 && prob(20)) // 1 in 50 x 1 in 5 = 1 in 250
				M.emote(pick("pale","shiver","twitch"))
				M.drop_item() //Hand tremors
				if(realistic_addiction)
					M.add_chemical_effect(CE_WITHDRAWL, rand(4,10) * REM)
	else //Stabilization effects
		if(current_addiction <= 60)
			M.pulse = PULSE_FAST
		if(prob(2))
			if(current_addiction < 90 && prob(10))
				to_chat(M, span_warning("[pick("You feel a light throbbing in your head.","Your stomach feels upset.","Your .")]"))
				M.adjustHalLoss(3)
				M.make_jittery(10) //Restlessness.
			else if(current_addiction <= 20)
				to_chat(M, span_warning("You feel nauseated."))
				if(realistic_addiction)
					M.emote("vomit")
					M.AdjustConfused(10) // Disorientation.
			else if(current_addiction <= 50)
				to_chat(M, span_warning("Your head throbs and the room spins."))
				if(realistic_addiction)
					M.AdjustConfused(3) // Disorientation.
			else if(current_addiction <= 100)
				to_chat(M, span_notice("A drink would be nice."))
			// effects
			if(current_addiction < 60 && prob(5)) // 1 in 50 x 1 in 20 = 1 in 1000
				M.emote(pick("pale","shiver","twitch"))
				M.drop_item() //Hand tremors
	if(current_addiction <= 0) //safety
		current_addiction = 0
	return current_addiction

/datum/reagent/ethanol/addiction_cure_message()
	return span_notice("You feel your symptoms end, you no longer feel the craving for alcohol.")

/datum/reagent/fluorine
	name = REAGENT_FLUORINE
	id = REAGENT_ID_FLUORINE
	description = "A highly-reactive chemical element."
	taste_description = "acid"
	reagent_state = GAS
	scannable = SCANNABLE_ADVANCED
	color = "#808080"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW

/datum/reagent/fluorine/affect_blood(mob/living/carbon/M, alien, removed)
	M.adjustToxLoss(removed)

/datum/reagent/fluorine/affect_touch(mob/living/carbon/M, alien, removed)
	M.adjustToxLoss(removed)

/datum/reagent/hydrogen
	name = REAGENT_HYDROGEN
	id = REAGENT_ID_HYDROGEN
	description = "A colorless, odorless, nonmetallic, tasteless, highly combustible diatomic gas."
	taste_mult = 0 //no taste
	reagent_state = GAS
	scannable = SCANNABLE_ADVANCED
	color = "#808080"
	supply_conversion_value = REFINERYEXPORT_VALUE_NO
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/iron
	name = REAGENT_IRON
	id = REAGENT_ID_IRON
	description = "Pure iron is a metal."
	taste_description = "metal"
	reagent_state = SOLID
	scannable = SCANNABLE_BENEFICIAL
	color = "#353535"
	supply_conversion_value = 1 SHEET_TO_REAGENT_EQUIVILENT // has sheet value
	industrial_use = REFINERYEXPORT_REASON_RAW

/datum/reagent/lithium
	name = REAGENT_LITHIUM
	id = REAGENT_ID_LITHIUM
	description = "A chemical element, used as antidepressant."
	taste_description = "metal"
	reagent_state = SOLID
	scannable = SCANNABLE_BENEFICIAL
	color = "#808080"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR
	coolant_modifier = 0.15

/datum/reagent/lithium/affect_blood(mob/living/carbon/M, alien, removed)
	if(alien != IS_DIONA)
		if(M.canmove && !M.restrained() && istype(M.loc, /turf/space))
			step(M, pick(GLOB.cardinal))
		if(prob(5))
			M.emote(pick("twitch", "drool", "moan"))

/datum/reagent/mercury
	name = REAGENT_MERCURY
	id = REAGENT_ID_MERCURY
	description = "A chemical element."
	taste_mult = 0 //mercury apparently is tasteless. IDK
	reagent_state = LIQUID
	scannable = SCANNABLE_ADVANCED
	color = "#484848"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/mercury/affect_blood(mob/living/carbon/M, alien, removed)
	if(alien != IS_DIONA)
		if(M.canmove && !M.restrained() && istype(M.loc, /turf/space))
			step(M, pick(GLOB.cardinal))
		if(prob(5))
			M.emote(pick("twitch", "drool", "moan"))
		M.adjustBrainLoss(0.5 * removed)

/datum/reagent/nitrogen
	name = REAGENT_NITROGEN
	id = REAGENT_ID_NITROGEN
	description = "A colorless, odorless, tasteless gas."
	taste_mult = 0 //no taste
	reagent_state = GAS
	scannable = SCANNABLE_ADVANCED
	color = "#808080"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW
	coolant_modifier = 0.25

/datum/reagent/oxygen
	name = REAGENT_OXYGEN
	id = REAGENT_ID_OXYGEN
	description = "A colorless, odorless gas."
	taste_mult = 0
	reagent_state = GAS
	scannable = SCANNABLE_BENEFICIAL
	color = "#808080"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW
	coolant_modifier = 0.25

/datum/reagent/oxygen/affect_blood(mob/living/carbon/M, alien, removed)
	if(alien == IS_VOX)
		M.adjustToxLoss(removed * 3)

/datum/reagent/phosphorus
	name = REAGENT_PHOSPHORUS
	id = REAGENT_ID_PHOSPHORUS
	description = "A chemical element, the backbone of biological energy carriers."
	taste_description = "vinegar"
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#832828"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW

/datum/reagent/potassium
	name = REAGENT_POTASSIUM
	id = REAGENT_ID_POTASSIUM
	description = "A soft, low-melting solid that can easily be cut with a knife. Reacts violently with water."
	taste_description = "sweetness" //potassium is bitter in higher doses but sweet in lower ones.
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#A0A0A0"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW

/datum/reagent/radium
	name = REAGENT_RADIUM
	id = REAGENT_ID_RADIUM
	description = "Radium is an alkaline earth metal. It is extremely radioactive."
	taste_mult = 0	//Apparently radium is tasteless
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#C7C7C7"
	supply_conversion_value = REFINERYEXPORT_VALUE_RARE
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/radium/affect_blood(mob/living/carbon/M, alien, removed)
	if(issmall(M)) removed *= 2
	M.apply_effect(10 * removed, IRRADIATE, 0)

/datum/reagent/radium/touch_turf(turf/T)
	..()
	if(volume >= 3)
		if(!istype(T, /turf/space))
			var/obj/effect/decal/cleanable/greenglow/glow = locate(/obj/effect/decal/cleanable/greenglow, T)
			if(!glow)
				new /obj/effect/decal/cleanable/greenglow(T)
			return

/datum/reagent/radium/concentrated
	name = REAGENT_CONCENTRATEDRADIUM
	id = REAGENT_ID_CONCENTRATEDRADIUM
	description = "Concentrated Radium is a more potent variant of regular radium, able to pierce and irradiate a subject through their skin."
	taste_mult = 0	//Apparently radium is tasteless
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#C7C7C7"
	supply_conversion_value = REFINERYEXPORT_VALUE_RARE
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/radium/affect_blood(mob/living/carbon/M, alien, removed)
	if(issmall(M)) removed *= 2
	M.apply_effect(10 * removed, IRRADIATE, 0) // Radium may increase your chances to cure a disease

/datum/reagent/radium/affect_touch(mob/living/carbon/M, alien, removed)
	if(issmall(M)) removed *= 2
	M.apply_effect(10 * removed, IRRADIATE, 0) // Radium may increase your chances to cure a disease

/datum/reagent/acid
	name = REAGENT_SACID
	id = REAGENT_ID_SACID
	description = "A very corrosive mineral acid with the molecular formula H2SO4."
	taste_description = "acid"
	reagent_state = LIQUID
	scannable = SCANNABLE_ADVANCED
	color = "#DB5008"
	metabolism = REM * 2
	dermal_absorption = 0
	touch_met = 50 // It's acid!
	var/power = 5
	var/meltdose = 10 // How much is needed to melt
	affects_robots = TRUE //CHOMPedit, it's acid! Still eats metal!
	supply_conversion_value = REFINERYEXPORT_VALUE_PROCESSED
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/acid/affect_blood(mob/living/carbon/M, alien, removed)
	if(issmall(M)) removed *= 2
	M.take_organ_damage(0, removed * power * 2)

/datum/reagent/acid/affect_touch(mob/living/carbon/M, alien, removed) // This is the most interesting
	if(ishuman(M) && !isbelly(M.loc))
		var/mob/living/carbon/human/H = M
		if(H.head)
			if(H.head.unacidable || is_type_in_list(H.head, GLOB.item_digestion_blacklist))
				to_chat(H, span_danger("Your [H.head] protects you from the acid."))
				remove_self(volume)
				return
			else if(removed > meltdose)
				to_chat(H, span_danger("Your [H.head] melts away!"))
				qdel(H.head)
				H.update_inv_head(1)
				H.update_hair(1)
				removed -= meltdose
		if(removed <= 0)
			return

		if(H.wear_mask)
			if(H.wear_mask.unacidable || is_type_in_list(H.wear_mask, GLOB.item_digestion_blacklist))
				to_chat(H, span_danger("Your [H.wear_mask] protects you from the acid."))
				remove_self(volume)
				return
			else if(removed > meltdose)
				to_chat(H, span_danger("Your [H.wear_mask] melts away!"))
				qdel(H.wear_mask)
				H.update_inv_wear_mask(1)
				H.update_hair(1)
				removed -= meltdose
		if(removed <= 0)
			return

		if(H.glasses)
			if(H.glasses.unacidable || is_type_in_list(H.glasses, GLOB.item_digestion_blacklist))
				to_chat(H, span_danger("Your [H.glasses] partially protect you from the acid!"))
				removed /= 2
			else if(removed > meltdose)
				to_chat(H, span_danger("Your [H.glasses] melt away!"))
				qdel(H.glasses)
				H.update_inv_glasses(1)
				removed -= meltdose / 2
		if(removed <= 0)
			return
	if(isbelly(M.loc))
		var/obj/belly/B = M.loc
		if(!M.digestable || B.belly_data.digest_mode != DM_DIGEST)
			remove_self(volume)
			return
		if(B.owner)
			if(B.belly_data.show_liquids && B.belly_data.reagent_mode_flags & DM_FLAG_REAGENTSDIGEST && B.reagents.total_volume < B.belly_data.custom_max_volume)
				B.owner_adjust_nutrition(removed * (B.belly_data.nutrition_percent / 100) * power)
				B.digest_nutri_gain += removed * (B.belly_data.nutrition_percent / 100) + 0.5
				B.GenerateBellyReagents_digesting()
			else
				B.owner_adjust_nutrition(removed * (B.belly_data.nutrition_percent / 100) * power)

	if(volume < meltdose) // Not enough to melt anything
		M.take_organ_damage(0, removed * power * 0.2) //burn damage, since it causes chemical burns. Acid doesn't make bones shatter, like brute trauma would.
		return
	if(!M.unacidable && removed > 0)
		if(ishuman(M) && volume >= meltdose)
			var/mob/living/carbon/human/H = M
			var/obj/item/organ/external/affecting = H.get_organ(BP_HEAD)
			if(affecting)
				if(affecting.take_damage(0, removed * power * 0.1))
					H.UpdateDamageIcon()
				if(prob(100 * removed / meltdose)) // Applies disfigurement
					if (affecting.organ_can_feel_pain() && !isbelly(H.loc)) //VOREStation Add
						H.emote("scream")
					H.status_flags |= DISFIGURED
		else
			M.take_organ_damage(0, removed * power * 0.1) // Balance. The damage is instant, so it's weaker. 10 units -> 5 damage, double for pacid. 120 units beaker could deal 60, but a) it's burn, which is not as dangerous, b) it's a one-use weapon, c) missing with it will splash it over the ground and d) clothes give some protection, so not everything will hit

/datum/reagent/acid/touch_obj(obj/O, amount)
	if(istype(O, /obj/item) && O.loc)
		if(isbelly(O.loc) || isbelly(O.loc.loc))
			var/obj/belly/B = (isbelly(O.loc) ? O.loc : O.loc.loc)
			if(B.belly_data.item_digest_mode == IM_HOLD)
				return
			var/obj/item/I = O
			var/spent_amt = I.digest_act(B, 1, amount / (meltdose / 3))
			remove_self(spent_amt) //10u stomacid per w_class, less if stronger acid.
			if(B.owner)
				B.owner_adjust_nutrition((B.belly_data.nutrition_percent / 100) * 5 * spent_amt)
			return
	..()
	if(O.unacidable || is_type_in_list(O, GLOB.item_digestion_blacklist))
		return
	if((istype(O, /obj/item) || istype(O, /obj/effect/plant)) && (volume > meltdose))
		eject_container_from_machines(O)
		var/obj/effect/decal/cleanable/molten_item/I = new/obj/effect/decal/cleanable/molten_item(O.loc)
		I.desc = "Looks like this was \an [O] some time ago."
		for(var/mob/M in viewers(5, O))
			to_chat(M, span_warning("\The [O] melts."))
		qdel(O)
		remove_self(meltdose) // 10 units of acid will not melt EVERYTHING on the tile

/datum/reagent/acid/touch_mob(mob/living/L) //CHOMPAdd Start
	if(!isliving(L))
		return
	if(isbelly(L.loc))
		var/obj/belly/B = L.loc
		if(B.belly_data.digest_mode != DM_DIGEST || !L.digestable)
			remove_self(volume)
			return
		if(B.owner)
			if(B.belly_data.show_liquids && B.belly_data.reagent_mode_flags & DM_FLAG_REAGENTSDIGEST && B.reagents.total_volume < B.belly_data.custom_max_volume)
				B.owner_adjust_nutrition(volume * (B.belly_data.nutrition_percent / 100) * power)
				B.digest_nutri_gain += volume * (B.belly_data.nutrition_percent / 100) + 0.5
				B.GenerateBellyReagents_digesting()
			else
				B.owner_adjust_nutrition(volume * (B.belly_data.nutrition_percent / 100) * power)
	L.adjustFireLoss(volume * power * 0.2)
	remove_self(volume) //CHOMPAdd End

/// Eject from chemdispenser if melted inside of one. Handled here with typechecks instead of adding logic to every machine for acid's snowflake behavior
/datum/reagent/acid/proc/eject_container_from_machines(obj/melting_object)
	if(istype(melting_object.loc, /obj/machinery/chemical_dispenser))
		var/obj/machinery/chemical_dispenser/dispenser = melting_object.loc
		dispenser.container.forceMove(get_turf(dispenser))
		dispenser.container = null
		dispenser.update_icon()
		return
	if(istype(melting_object.loc, /obj/machinery/chem_master))
		var/obj/machinery/chem_master/mixer = melting_object.loc
		mixer.beaker.forceMove(get_turf(mixer))
		mixer.beaker = null
		mixer.update_icon()
		return

/datum/reagent/silicon
	name = REAGENT_SILICON
	id = REAGENT_ID_SILICON
	description = "A tetravalent metalloid, silicon is less reactive than its chemical analog carbon."
	taste_mult = 0
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#A8A8A8"
	supply_conversion_value = REFINERYEXPORT_VALUE_UNWANTED
	industrial_use = REFINERYEXPORT_REASON_RAW

/datum/reagent/sodium
	name = REAGENT_SODIUM
	id = REAGENT_ID_SODIUM
	description = "A chemical element, readily reacts with water."
	taste_description = "salty metal"
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#808080"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW
	coolant_modifier = 0.25

/datum/reagent/sugar
	name = REAGENT_SUGAR
	id = REAGENT_ID_SUGAR
	description = "The organic compound commonly known as table sugar and sometimes called saccharose. This white, odorless, crystalline powder has a pleasing, sweet taste."
	taste_description = "sugar"
	taste_mult = 1.8
	reagent_state = SOLID
	scannable = SCANNABLE_BENEFICIAL
	color = "#FFFFFF"

	glass_name = REAGENT_ID_SUGAR
	glass_desc = "The organic compound commonly known as table sugar and sometimes called saccharose. This white, odorless, crystalline powder has a pleasing, sweet taste."
	glass_icon = DRINK_ICON_NOISY

	supply_conversion_value = REFINERYEXPORT_VALUE_RARE
	industrial_use = REFINERYEXPORT_REASON_FOOD
	coolant_modifier = -0.25

/datum/reagent/sugar/affect_blood(mob/living/carbon/M, alien, removed)
	M.adjust_nutrition(removed * 3)

	var/effective_dose = dose
	if(issmall(M))
		effective_dose *= 2

	if(alien == IS_UNATHI)
		if(effective_dose < 2)
			if(effective_dose == metabolism * 2 || prob(5))
				M.emote("yawn")
		else if(effective_dose < 5)
			M.eye_blurry = max(M.eye_blurry, 10)
		else if(effective_dose < 20)
			if(prob(50))
				M.Weaken(2)
			M.drowsyness = max(M.drowsyness, 20)
		else
			M.Sleeping(20)
			M.drowsyness = max(M.drowsyness, 60)

/datum/reagent/sulfur
	name = REAGENT_SULFUR
	id = REAGENT_ID_SULFUR
	description = "A chemical element with a pungent smell."
	taste_description = "old eggs"
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#BF8C00"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_RAW
	coolant_modifier = -0.25

/datum/reagent/tungsten
	name = REAGENT_TUNGSTEN
	id = REAGENT_ID_TUNGSTEN
	description = "A chemical element, and a strong oxidising agent."
	taste_description = "metal"
	taste_mult = 0 //no taste
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#DCDCDC"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/titanium_dioxide
	name = REAGENT_TITANIUMDIOX
	id = REAGENT_ID_TITANIUMDIOX
	description = "A crumbly white powder, often used in dyes."
	taste_description = "metal"
	taste_mult = 0 //no taste
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#cadcef"
	supply_conversion_value = REFINERYEXPORT_VALUE_COMMON
	industrial_use = REFINERYEXPORT_REASON_COSMETIC

/datum/reagent/titanium
	name = REAGENT_TITANIUM
	id = REAGENT_ID_TITANIUM
	description = "A chemical element, lightweight and biologically inert."
	taste_description = "metal"
	taste_mult = 0 //no taste
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#cadcef"
	supply_conversion_value = REFINERYEXPORT_VALUE_RARE
	industrial_use = REFINERYEXPORT_REASON_INDUSTRY

/datum/reagent/tin
	name = REAGENT_TIN
	id = REAGENT_ID_TIN
	description = "A chemical element, soft and highly flexible."
	taste_description = "metal"
	taste_mult = 0 //no taste
	reagent_state = SOLID
	scannable = SCANNABLE_ADVANCED
	color = "#efe9ca"
	supply_conversion_value = 0.5 SHEET_TO_REAGENT_EQUIVILENT // has sheet value
	industrial_use = REFINERYEXPORT_REASON_PRECURSOR

/datum/reagent/miasma
	name = REAGENT_MIASMA
	id = REAGENT_ID_MIASMA
	description = "Not necessarily a gas, miasma refers to biological pollutants found in the atmosphere."
	reagent_state = GAS
	scannable = SCANNABLE_ADVANCED
	taste_description = "indescribable"
	color = "#808000"
	supply_conversion_value = REFINERYEXPORT_VALUE_NO
	industrial_use = REFINERYEXPORT_REASON_BIOHAZARD
