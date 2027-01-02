/datum/belly_data/swoopie_stomach
	affects_vore_sprites = TRUE
	belly_sprite_to_affect = "stomach"
	name = "Churno-Vac"
	desc = "With an abrupt loud WHUMP after a very sucky trip through the hungry bot's vacuum tube, you finally spill out into its waste container, where everything the bot slurps off the floors ends up for swift processing among the caustic sludge, efficiently melting everything down into a thin slurry to fuel its form. More loose dirt and debris occasionally raining in from above as the bot carries on with its duties to keep the station nice and clean."
	digest_messages_prey = list(
			"Under the heat and internal pressure of the greedy machine's gutworks, you can feel the tides of the hot caustic sludge claiming the last bits of space around your body, a few more squeezes of the synthetic muscles squelching and glurking as your body finally loses its form, completely blending down and merging into the tingly sludge to fuel the mean machine."
		)
	digest_mode = DM_DIGEST
	item_digest_mode = IM_DIGEST
	recycling = TRUE
	mode_flags = DM_FLAG_THICKBELLY //Hard to be heard from inside the swoop!
	digest_burn = 3
	fancy_vore = 1
	vore_sound = "Stomach Move"
	belly_fullscreen = "VBOanim_belly9"
	belly_fullscreen_color = "#202020"
	sound_volume = 25
	count_items_for_sprite = TRUE
	show_liquids = TRUE
	reagentbellymode = TRUE
	reagent_mode_flags = DM_FLAG_REAGENTSDIGEST
	reagentid = "biomass"
	reagent_chosen = "Biomass"
	reagent_name = "caustic trash-sludge"
	custom_reagentcolor = "#3c3030"
	reagent_touches = FALSE

/datum/belly_data/swoopie_throat
	affects_vore_sprites = TRUE
	belly_sprite_to_affect = "neck1"
	name = "vacuum hose"
	desc = "With a mighty WHUMP, the suction of the big bird's ravenous vacuum system has sucked you up out of the embrace of its voracious main beak and into a tight bulge squeezing along the long ribbed rubbery tube leading towards the roaring doom of the synthetic bird's efficient waste disposal system."
	digest_mode = DM_HOLD
	item_digest_mode = IM_HOLD
	contaminates = FALSE //Stuff doesnt get messy in the throat, the bird's gut is the messy place!
	entrance_logs = FALSE //QOL to stop spam when stuff is getting gulped down~
	autotransfer_enabled = TRUE
	autotransferchance = 100
	autotransferwait = 6 SECONDS
	autotransferlocation = "Churno-Vac"
	vore_verb = "suck"
	belly_fullscreen_color = "#4d4d4d"
	belly_fullscreen = "VBOanim_gullet1"
	autotransfer_max_amount = 2
	count_items_for_sprite = TRUE
	item_multiplier = 10
	health_impacts_size = FALSE
	mode_flags = DM_FLAG_TURBOMODE
	size_factor_for_sprite = 5

/datum/belly_data/swoopie_throat/beak
	affects_vore_sprites = FALSE
	name = "Vac-Beak"
	desc = "SNAP! You have been sucked up into the big synthbird's beak, the powerful vacuum within the bird roaring somewhere beyond the abyssal deep gullet hungrily gaping before you, eagerly sucking you deeper inside towards a long bulgy ride down the bird's vacuum hose of a neck!"
	entrance_logs = TRUE //Exept for the maw. I think that's reasonable. -Reo
	autotransferlocation = "Vacuum hose"
	autotransfer_max_amount = 0
	autotransferwait = 6 SECONDS
	belly_fullscreen_color2 = "#1C1C1C"
	belly_fullscreen_color3 = "#292929"
	belly_fullscreen_color4 = "#CCFFFF"
	belly_fullscreen = "VBO_maw25" //Swoopies have beaks!!

/datum/belly_data/swoopie_throat/hose_1
	affects_vore_sprites = TRUE
	belly_sprite_to_affect = "neck1"
	name = "Vacuum hose"
	autotransferlocation = "Upper vacuum hose"
	fancy_vore = TRUE
	vore_sound = "Stomach Move"
	sound_volume = 100

/datum/belly_data/swoopie_throat/hose_2
	affects_vore_sprites = TRUE
	belly_sprite_to_affect = "neck2"
	name = "Upper vacuum hose"
	autotransferlocation = "Midway vacuum hose"
	desc = "It feels very tight in here..."
	fancy_vore = TRUE
	vore_sound = "Stomach Move"
	sound_volume = 80

/datum/belly_data/swoopie_throat/hose_3
	affects_vore_sprites = TRUE
	belly_sprite_to_affect = "neck3"
	name = "Midway vacuum hose"
	autotransferlocation = "Lower vacuum hose"
	desc = "Looks like it's gonna be all downhill from here..."
	fancy_vore = TRUE
	vore_sound = "Stomach Move"
	sound_volume = 40

/datum/belly_data/swoopie_throat/hose_4
	affects_vore_sprites = TRUE
	belly_sprite_to_affect = "neck4"
	name = "Lower vacuum hose"
	autotransferlocation = "Churno-Vac"
	desc = "Thank you for your biofuel contribution~"
	fancy_vore = TRUE
	vore_sound = "Stomach Move"
	sound_volume = 20
