
/obj/item/organ/internal/robotic/heatsink
	name = "heatsink"
	icon_state = "heatsink"

	organ_tag = O_HEATSINK

/obj/item/organ/internal/robotic/heatsink/handle_organ_proc_special()
	if(!owner || owner.stat == DEAD)
		return

	var/thermostat = owner.species.body_temperature
	var/turf/current_turf = get_turf(src)
	if(!current_turf)
		return
	var/datum/gas_mixture/environment = current_turf.return_air()
	var/efficiency = max(0,(1 - owner.get_pressure_weakness(environment.return_pressure())) * (1 - damage / max_damage))
	var/temp_adj = 0
	var/env_temp = get_environment_temperature()
	var/thermal_protection = owner.get_heat_protection(env_temp)

	if(!efficiency)
		owner.bodytemperature -= round(owner.robobody_count * (1 - damage / max_damage), 0.1) // We are dissipating added heat under normal conditions and without damage

	if(thermal_protection < 0.99)
		temp_adj = min(owner.bodytemperature - max(thermostat, env_temp), owner.robobody_count * 2)
	else
		temp_adj = min(owner.bodytemperature - thermostat, owner.robobody_count * 2)

	if(temp_adj < 0)
		return

	owner.bodytemperature -= temp_adj*efficiency

	if(owner.bodytemperature > owner.species.heat_level_3)    // If you're already overheating to the point of melting, the heatsink starts causing problems.
		owner.adjustToxLoss(2 * damage / max_damage)
		take_damage(max(0.5,round(damage / max_damage, 0.1)))
	else if (owner.bodytemperature > owner.species.heat_level_2)
		owner.adjustToxLoss(damage / max_damage)
		take_damage(max(0.25,round(damage / max_damage, 0.1)))

/obj/item/organ/internal/robotic/heatsink/proc/get_environment_temperature()
	if(istype(owner.loc, /obj/mecha))
		var/obj/mecha/M = owner.loc
		return M.return_temperature()
	else if(istype(owner.loc, /obj/machinery/atmospherics/unary/cryo_cell))
		var/obj/machinery/atmospherics/unary/cryo_cell/cc = owner.loc
		return cc.air_contents.temperature

	var/turf/current_turf = get_turf(src)

	var/datum/gas_mixture/environment = current_turf.return_air()

	var/efficiency = 1

	if(environment)
		efficiency = (1 - owner.get_pressure_weakness(environment.return_pressure())) * (1 - damage / max_damage)

	if(isspace(current_turf))
		return owner.species.heat_level_2 * efficiency

	if(!environment)
		return owner.species.heat_level_2

	return environment.temperature
