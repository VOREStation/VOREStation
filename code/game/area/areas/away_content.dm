/area
	name = "\improper Unknown Location"
	icon_state = "away"
	var/tmp/list/valid_spawn_turfs = list()
	var/tmp/list/valid_mobs = list()
	var/tmp/list/valid_flora = list()
	var/tmp/mobcountmax = 0
	var/tmp/floracountmax = 0
	var/tmp/semirandom = FALSE
	var/tmp/semirandom_groups = 0
	var/tmp/semirandom_group_min = 0
	var/tmp/semirandom_group_max = 10
	var/tmp/mob_intent = "default"	//"default" uses default settings, use "hostile", "retaliate", or "passive" respectively
	var/tmp/ghostjoin = FALSE		//If true, enables ghost join on semirandom spawned mobs

/area/proc/EvalValidSpawnTurfs()
	//Adds turfs to the valid)turfs list, used for spawning.
	if(mobcountmax || floracountmax || semirandom)
		for(var/turf/simulated/floor/F in src)
			valid_spawn_turfs |= F
		for(var/turf/unsimulated/floor/F in src)
			valid_spawn_turfs |= F

/area/LateInitialize()
	. = ..()
	EvalValidSpawnTurfs()

	if(!valid_spawn_turfs.len && (mobcountmax || floracountmax))
		log_and_message_admins("Error! [src] does not have any turfs!")
		return TRUE

	//Handles random mob placement for mobcountmax, as defined/randomized in initialize of each individual area.
	if(mobcountmax || semirandom)
		spawn_mob_on_turf()

	//Handles random flora placement for floracountmax, as defined/randomized in initialize of each individual area.
	if(floracountmax)
		spawn_flora_on_turf()

/area/proc/spawn_mob_on_turf()
	if(!valid_mobs.len)
		log_mapping("[src] does not have a set valid mobs list!")
		return TRUE

	var/mob/M
	var/turf/Turf
	if(semirandom)
		for(var/groupscount = 1 to semirandom_groups)
			var/ourgroup = pickweight(valid_mobs)
			var/goodnum = rand(semirandom_group_min, semirandom_group_max)
			for(var/mobscount = 1 to goodnum)
				M = pickweight(ourgroup)
				Turf = pick(valid_spawn_turfs)
				valid_spawn_turfs -= Turf
				var/mob/ourmob = new M(Turf)
				adjust_mob(ourmob)
	else
		for(var/mobscount = 1 to mobcountmax)
			M = pickweight(valid_mobs)
			Turf = pick(valid_spawn_turfs)
			valid_spawn_turfs -= Turf
			var/mob/ourmob = new M(Turf)
			adjust_mob(ourmob)

/area/proc/adjust_mob(mob/living/simple_mob/M)
	if(!isanimal(M))
		log_admin("[src] spawned [M.type], which is not a simplemob, FIXIT")
		return
	var/datum/ai_holder/our_ai_holder = M.ai_holder
	if(ghostjoin)
		M.ghostjoin = TRUE
		M.ghostjoin_icon()
	if(!our_ai_holder)
		return
	switch(mob_intent)
		if("default")
			return
		if("hostile")
			our_ai_holder.hostile = TRUE
			our_ai_holder.retaliate = TRUE
		if("retaliate")
			our_ai_holder.hostile = FALSE
			our_ai_holder.retaliate = TRUE
		if("passive")
			our_ai_holder.hostile = FALSE
			our_ai_holder.retaliate = FALSE

/area/proc/spawn_flora_on_turf()
	if(!valid_flora.len)
		log_mapping("[src] does not have a set valid flora list!")
		return TRUE

	var/obj/F
	var/turf/Turf
	for(var/floracount = 1 to floracountmax)
		F = pick(valid_flora)
		Turf = pick(valid_spawn_turfs)
		valid_spawn_turfs -= Turf
		new F(Turf)

/area/awaymission
	name = "\improper Strange Location"
	icon_state = "away"
	ambience = AMBIENCE_FOREBODING
	flags = AREA_FLAG_IS_NOT_PERSISTENT

/area/awaymission/gateway
	name = "\improper Gateway"
	icon_state = "teleporter"
	music = "signal"

/area/awaymission/example
	name = "\improper Strange Station"
	icon_state = "away"

/area/awaymission/wwmines
	name = "\improper Wild West Mines"
	icon_state = "away1"
	luminosity = 1
	requires_power = 0

/area/awaymission/wwgov
	name = "\improper Wild West Mansion"
	icon_state = "away2"
	luminosity = 1
	requires_power = 0

/area/awaymission/wwrefine
	name = "\improper Wild West Refinery"
	icon_state = "away3"
	luminosity = 1
	requires_power = 0

/area/awaymission/wwvault
	name = "\improper Wild West Vault"
	icon_state = "away3"
	luminosity = 0

/area/awaymission/wwvaultdoors
	name = "\improper Wild West Vault Doors"  // this is to keep the vault area being entirely lit because of requires_power
	icon_state = "away2"
	requires_power = 0
	luminosity = 0

/area/awaymission/desert
	name = "Mars"
	icon_state = "away"

/area/awaymission/BMPship1
	name = "\improper Aft Block"
	icon_state = "away1"

/area/awaymission/BMPship2
	name = "\improper Midship Block"
	icon_state = "away2"

/area/awaymission/BMPship3
	name = "\improper Fore Block"
	icon_state = "away3"

/area/awaymission/spacebattle
	name = "\improper Space Battle"
	icon_state = "away"
	requires_power = 0

/area/awaymission/spacebattle/cruiser
	name = "\improper NanoTrasen Cruiser"

/area/awaymission/spacebattle/syndicate1
	name = "\improper Syndicate Assault Ship 1"

/area/awaymission/spacebattle/syndicate2
	name = "\improper Syndicate Assault Ship 2"

/area/awaymission/spacebattle/syndicate3
	name = "\improper Syndicate Assault Ship 3"

/area/awaymission/spacebattle/syndicate4
	name = "\improper Syndicate War Sphere 1"

/area/awaymission/spacebattle/syndicate5
	name = "\improper Syndicate War Sphere 2"

/area/awaymission/spacebattle/syndicate6
	name = "\improper Syndicate War Sphere 3"

/area/awaymission/spacebattle/syndicate7
	name = "\improper Syndicate Fighter"

/area/awaymission/spacebattle/secret
	name = "\improper Hidden Chamber"

/area/awaymission/listeningpost
	name = "\improper Listening Post"
	icon_state = "away"
	requires_power = 0

/area/awaymission/beach
	name = "Beach"
	icon_state = "null"
	luminosity = 1
	dynamic_lighting = 0
	requires_power = 0
