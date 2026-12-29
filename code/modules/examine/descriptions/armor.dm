/obj/item/clothing/proc/describe_armor(armor_type, descriptive_attack_type)
	if(armor[armor_type])
		switch(armor[armor_type])
			if(1 to 9)
				return "It provides almost no protection against [descriptive_attack_type]."
			if(10 to 19)
				return "It provides [using_map.company_name] tier 1 protection against [descriptive_attack_type]."
			if(20 to 29)
				return "It provides [using_map.company_name] tier 2 protection against [descriptive_attack_type]."
			if(30 to 39)
				return "It provides [using_map.company_name] tier 3 protection against [descriptive_attack_type]."
			if(40 to 49)
				return "It provides [using_map.company_name] tier 4 protection against [descriptive_attack_type]."
			if(50 to 59)
				return "It provides [using_map.company_name] tier 5 protection against [descriptive_attack_type]."
			if(60 to 69)
				return "It provides [using_map.company_name] tier 6 protection against [descriptive_attack_type]."
			if(70 to 79)
				return "It provides [using_map.company_name] tier 7 protection against [descriptive_attack_type]."
			if(80 to 89)
				return "It provides [using_map.company_name] tier 8 protection against [descriptive_attack_type]."
			if(90 to 99)
				return "It provides [using_map.company_name] tier 9 protection against [descriptive_attack_type]."
			if(100)
				return "It provides [using_map.company_name] tier 10 protection against [descriptive_attack_type]."

/obj/item/clothing/proc/describe_slowdown()
	switch(slowdown)
		if(-INFINITY to -0.1)
			return "It looks like it might actually make you faster!"
		if(0,null)
			return "It doesn't look like it'll impede your mobility."
		if(0.5)
			return "It might slow you down a little bit."
		if(1)
			return "It'll slow you down noticeably, but not too much."
		if(1.5)
			return "You'll be moving a fair bit slower than everyone else."
		if(2)
			return "Your speed will be noticeably impaired by its weight and inflexibility."
		if(3)
			return "You'd have a pretty hard time moving in it."
		if(4)
			return "It looks heavy enough to seriously impede your mobility."
		if(5)
			return "It's heavy enough that moving in it will be extremely difficult!"
		else
			return "It's difficult to tell how much it'll influence your speed."

/obj/item/clothing/get_description_info(list/additional_information)
	var/armor_stats = description_info + "\
	<br>"

	if(armor["melee"])
		armor_stats += "[describe_armor("melee","blunt force")] \n"
	if(armor["bullet"])
		armor_stats += "[describe_armor("bullet","ballistics")] \n"
	if(armor["laser"])
		armor_stats += "[describe_armor("laser","lasers")] \n"
	if(armor["energy"])
		armor_stats += "[describe_armor("energy","energy")] \n"
	if(armor["bomb"])
		armor_stats += "[describe_armor("bomb","explosions")] \n"
	if(armor["bio"])
		armor_stats += "[describe_armor("bio","biohazards")] \n"
	if(armor["rad"])
		armor_stats += "[describe_armor("rad","radiation")] \n"

	armor_stats += "\n"

	armor_stats += "[describe_slowdown()] \n"

	if(flags & AIRTIGHT)
		armor_stats += "It is airtight. \n"

	if(min_pressure_protection != null)
		armor_stats += "It is rated for pressures as low as [min_pressure_protection] kPa. \n"
	if(max_pressure_protection)
		armor_stats += "It is rated for pressures as high as [max_pressure_protection] kPa. \n"

	if(flags & THICKMATERIAL)	//stops syringes
		armor_stats += "The material is exceptionally thick. \n"

	if(min_cold_protection_temperature)
		armor_stats += "It is rated for temperatures as low as [min_cold_protection_temperature] Kelvin. \n"
	if(max_heat_protection_temperature)
		armor_stats += "It is rated for temperatures as high as [max_heat_protection_temperature] Kelvin. \n"

	var/list/covers = list()
	var/list/slots = list()

	for(var/name in GLOB.string_part_flags)
		if(body_parts_covered & GLOB.string_part_flags[name])
			covers += name

	for(var/name in GLOB.string_slot_flags)
		if(slot_flags & GLOB.string_slot_flags[name])
			slots += name

	if(covers.len)
		armor_stats += "It covers the [english_list(covers)]. \n"

	if(slots.len)
		armor_stats += "It can be worn on your [english_list(slots)]. \n"

	return armor_stats
