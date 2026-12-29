/// This handles serializing, deserializing, and storing most data for an /obj/belly
/datum/belly_data
	/// Name of this location
	var/name = ""
	/// Flavor text description of inside sight/sound/smells/feels.
	var/desc = ""
	/// Current mode the belly is set to from digest_modes (+transform_modes if human)
	var/digest_mode = DM_HOLD
	/// Simply drains the prey then does nothing.
	var/drainmode = DR_NORMAL
	/// Optional display name
	var/display_name = ""
	/// If all options for messages are shown
	var/message_mode = FALSE
	/// Sound when ingesting someone
	var/vore_sound = "Gulp"
	/// Verb for eating with this in messages
	var/vore_verb = "ingest"
	/// Verb for releasing something from a stomach
	var/release_verb = "expels"
	/// Nutritional percentage per tick in digestion mode
	var/nutrition_percent = 100
	/// maximum total damage across all types
	var/digest_max = 36 // TODO: hardcode for non-admins
	/// Brute damage per tick in digestion mode
	var/digest_brute = 0.5
	/// Burn damage per tick in digestion mode
	var/digest_burn = 0.5
	/// Oxy damage per tick in digestion mode
	var/digest_oxy = 0
	/// Toxins damage per tick in digestion mode
	var/digest_tox = 0
	/// Clone damage per tick in digestion mode
	var/digest_clone = 0
	/// Belly can be resisted out of at any time
	var/escapable = B_ESCAPABLE_NONE
	/// Deciseconds, how long to escape this belly
	var/escapetime = 10 SECONDS
	/// % Chance of stomach switching to selective mode if prey struggles
	var/selectchance = 0
	/// % Chance of stomach beginning to digest if prey struggles
	var/digestchance = 0
	/// % Chance of stomach beginning to absorb if prey struggles
	var/absorbchance = 0
	/// % Chance of prey beginning to escape if prey struggles.
	var/escapechance = 0
	/// % Chance of absorbed prey finishing an escape. Requires a successful escape roll against the above as well.
	var/escapechance_absorbed = 0
	/// % Chance of prey being trasnsfered, goes from 0-100%
	var/transferchance = 0
	/// % Chance of prey being transfered to transferchance_secondary, also goes 0-100%
	var/transferchance_secondary = 0
	/// Whether this belly's digest mode persists across rounds
	var/save_digest_mode = TRUE
	/// If this belly prints the flavor of prey when it eats someone.
	var/can_taste = FALSE
	/// The minimum size the prey has to be in order to show up on examine.
	var/bulge_size = 0.25
	/// Do we display absorption examine messages for this belly at all?
	var/display_absorbed_examine = FALSE
	/// Desc shown to absorbed prey. Defaults to regular if left empty.
	var/absorbed_desc
	/// This horribly named variable determines the minimum/maximum size it will shrink/grow prey to.
	var/shrink_grow_size = 1
	/// Location that the prey is released if they struggle and get dropped off.
	var/transferlocation
	/// Secondary location that prey is released to.
	var/transferlocation_secondary
	/// Location that prey is moved to if they get absorbed.
	var/transferlocation_absorb
	/// Sound for letting someone out. Replaced from True/false
	var/release_sound = "Splatter"
	/// Stripping, numbing, etc.
	var/mode_flags = NONE
	/// Using the new sounds?
	var/fancy_vore = FALSE
	/// Is this belly's insides made of slimy parts?
	var/is_wet = TRUE
	/// Does the belly have a fleshy loop playing?
	var/wet_loop = TRUE
	/// Default egg type in GLOB.tf_vore_egg_types
	var/egg_type = "Egg"
	/// Custom egg name
	var/egg_name = null
	/// Custom egg size
	var/egg_size = 0
	/// How long between stomach emotes at prey (in seconds)
	var/emote_time = 60
	/// Are we even giving emotes out at all or not?
	var/emote_active = TRUE
	/// Which type of selective bellymode do we default to?
	var/selective_preference = DM_DIGEST
	/// Overrides eating_privacy_global if not "default". Determines if attempt/success messages are subtle/loud
	var/eating_privacy_local = "default"
	/// If this belly shows up in belly selections for others.
	var/is_feedable = TRUE
	/// Selects between placing belly overlay in sleeper or normal vore mode. Exclusive
	var/silicon_belly_overlay_preference = "Sleeper"
	/// Multiplier for how filling mob types are in borg bellies
	var/belly_mob_mult = 1
	/// Multiplier for how filling items are in borg borg bellies. Items are also weighted on item size
	var/belly_item_mult = 1
	/// Multiplier applied ontop of any other specific multipliers
	var/belly_overall_mult = 1
	/// If struggles are made public or not
	var/private_struggle = FALSE
	/// If absorbed prey are renamed.
	var/absorbedrename_enabled = FALSE
	/// What absorbed prey are renamed to.
	var/absorbedrename_name = "%pred's %belly"
	/// Current item-related mode from item_digest_modes
	var/item_digest_mode = IM_DIGEST_FOOD
	/// Whether the belly will contaminate stuff
	var/contaminates = TRUE
	/// Determines descriptions of contaminated items
	var/contamination_flavor = "Generic"
	/// Color of contamination overlay
	var/contamination_color = "green"
	/// Lets you do a fullscreen overlay. Set to an icon_state string.
	var/belly_fullscreen = ""
	/// Disable prey hud
	var/disable_hud = FALSE // TODO: Remove
	/// Enable colorized fullscreens
	var/colorization_enabled = TRUE
	/// Fullscreen Overlay Color 1
	var/belly_fullscreen_color = "#823232"
	/// Fullscreen Overlay Color 2
	var/belly_fullscreen_color2 = "#FFFFFF"
	/// Fullscreen Overlay Color 3
	var/belly_fullscreen_color3 = "#823232"
	/// Fullscreen Overlay Color 4
	var/belly_fullscreen_color4 = "#FFFFFF"
	/// Fullscreen Overlay Alpha
	var/belly_fullscreen_alpha = 255
	/// % Chance of prey being autotransferred to transfer location
	var/autotransferchance = 0
	/// Time between trying to transfer.
	var/autotransferwait = 10
	/// Place to send them
	var/autotransferlocation
	/// Flags for what can be transferred to the primary location
	var/autotransfer_whitelist = NONE
	/// Flags for what can not be transferred to the primary location, defaults to Absorbed
	var/autotransfer_blacklist = AT_FLAG_ABSORBED
	/// Flags for what can be transferred to the primary location
	var/autotransfer_whitelist_items = NONE
	/// Flags for what can not be transferred to the primary location
	var/autotransfer_blacklist_items = NONE
	/// % Chance of prey being autotransferred to secondary transfer location
	var/autotransferchance_secondary = 0
	/// Second place to send them
	var/autotransferlocation_secondary
	/// Flags for what can be transferred to the secondary location
	var/autotransfer_secondary_whitelist = NONE
	/// Flags for what can not be transferred to the secondary location, defaults to Absorbed
	var/autotransfer_secondary_blacklist = AT_FLAG_ABSORBED
	/// Flags for what can be transferred to the secondary location
	var/autotransfer_secondary_whitelist_items = NONE
	/// Flags for what can not be transferred to the secondary location
	var/autotransfer_secondary_blacklist_items = NONE
	/// Player toggle
	var/autotransfer_enabled = FALSE
	/// Minimum amount of things to pass at once.
	var/autotransfer_min_amount = 0
	/// Maximum amount of things to pass at once.
	var/autotransfer_max_amount = 0
	// Liquid belly vars
	/// Our lower percentage limit of nutrition / charge until which we produce liquids
	var/reagent_gen_cost_limit = 10
	/// Belly has abilities to make liquids from digested/absorbed/drained prey and/or nutrition
	var/reagentbellymode = FALSE
	/// Reagent mode flags, see reagent_mode_flag_list
	var/reagent_mode_flags = NONE
	/// Show liquids in belly overlay
	var/show_liquids = FALSE
	/// Show reagent fullness in examine
	var/show_fullness_messages = FALSE
	/// Belly-specific liquid overlay toggle
	var/liquid_overlay = TRUE
	/// Custom max level for liquid overlay
	var/max_liquid_level = 100
	/// Toggle for nutrition mush overlay
	var/mush_overlay = FALSE
	/// If reagents touch and interact with things in belly
	var/reagent_touches = TRUE
	/// Nutrition mush overlay color
	var/mush_color = "#664330"
	/// Mush overlay transparency.
	var/mush_alpha = 255
	/// How much nutrition for full mush overlay
	var/max_mush = 500
	/// Manual setting for lowest mush level
	var/min_mush = 0
	/// How much solid belly contents raise mush level per item
	var/item_mush_val = 0
	/// Extra mush layer for reagents reagents currently in metabolism.
	var/metabolism_overlay = FALSE
	/// Metabolism reagent volume per unit compared to nutrition units.
	var/metabolism_mush_ratio = 15
	/// How much metabolism content for full overlay.
	var/max_ingested = 500
	/// Custom color for ingested reagent layer.
	var/custom_ingested_color = null
	/// Custom alpha for ingested reagent layer if not using normal mush layer.
	var/custom_ingested_alpha = 255
	/// What is shown when reagents are removed, doesn't need to be an actual reagent
	var/reagent_name = REAGENT_WATER
	/// Selected reagent's id, for use in puddle system currently
	var/reagentid = REAGENT_ID_WATER
	/// Selected reagents for use in puddle system currently
	var/reagent_chosen = REAGENT_WATER
	/// Custom reagent color. Blank for normal reagent color
	var/custom_reagentcolor
	/// Custom reagent alpha. Blank for capacity based alpha
	var/custom_reagentalpha
	/// Time it takes in seconds to produce one cycle of reagents, technically add 1 second to it for the tick where the fluid is produced
	var/gen_time = 5
	/// The displayed time it takes from a belly to go from 0 to 100
	var/gen_time_display = "1 hour"
	/// Variable for people to limit amount of liquid they can receive/produce in a belly
	var/custom_max_volume = 100
	/// verb for transfer of reagent from a vore belly
	var/reagent_transfer_verb = "injects"

	/// If this belly can make sounds when someone walks around
	var/vorefootsteps_sounds = FALSE
	/// Whether or not to display fullness1_messages
	var/liquid_fullness1_messages = FALSE
	/// Whether or not to display fullness2_messages
	var/liquid_fullness2_messages = FALSE
	/// Whether or not to display fullness3_messages
	var/liquid_fullness3_messages = FALSE
	/// Whether or not to display fullness4_messages
	var/liquid_fullness4_messages = FALSE
	/// Whether or not to display fullness5_messages
	var/liquid_fullness5_messages = FALSE
	/// Which messages to display
	var/displayed_message_flags = ALL
	/// Makes vorespawn_whitelist act as a blacklist instead
	var/vorespawn_blacklist = FALSE
	/// Whether or not prey vorespawn already absorbed
	var/vorespawn_absorbed = NONE

	/// Mob specific custom entry sound set by mob's init_vore when applicable
	var/special_entrance_sound
	/// Gradual corpse digestion
	var/slow_digestion = FALSE
	/// Gradual corpse digestion: Stumpy's Special
	var/slow_brutal = FALSE
	/// Volume knob.
	var/sound_volume = 100
	/// Recycling mode.
	var/recycling = FALSE
	/// Belly-specific entry message toggle.
	var/entrance_logs = TRUE
	/// Tasty sound prefs.
	var/noise_freq = 42500
	/// Chat messages for digested items.
	var/item_digest_logs = FALSE
	/// Storing gained nutrition as paste instead of absorbing it.
	var/storing_nutrition = FALSE
	/// % Chance of pred belching on prey struggle
	var/belchchance = 0
	/// Temperature applied to humans in the belly.
	var/bellytemperature = T20C
	/// Does temperature damage prey?
	var/temperature_damage = FALSE

	// Vore Sprite handling
	/// Flags controlling vore sprite behavior.
	var/vore_sprite_flags = DM_FLAG_VORESPRITE_BELLY
	/// Does this belly affect vore sprites?
	var/affects_vore_sprites = FALSE
	/// Should absorbed prey count towards sprite size?
	var/count_absorbed_prey_for_sprite = TRUE
	/// Multiplier applied to absorbed prey when calculating sprite size.
	var/absorbed_multiplier = 1
	/// Should liquid contents count towards sprite size?
	var/count_liquid_for_sprite = FALSE
	/// Multiplier applied to liquid contents when calculating sprite size.
	var/liquid_multiplier = 1
	/// Should items inside the belly count towards sprite size?
	var/count_items_for_sprite = FALSE
	/// Multiplier applied to items when calculating sprite size.
	var/item_multiplier = 1
	/// Does the prey's health affect the belly's sprite size?
	var/health_impacts_size = TRUE
	/// Does resisting trigger a vore sprite animation?
	var/resist_triggers_animation = SQUIRM_NORMAL
	/// Factor used to determine the sprite size.
	var/size_factor_for_sprite = 1
	/// Which belly sprite should be affected.
	var/belly_sprite_to_affect = "stomach"
	/// Should the tail be changed?
	var/tail_to_change_to = FALSE
	/// Should the tail's coloration be changed?
	var/tail_colouration = FALSE
	/// Should an additional overlay be applied to the tail?
	var/tail_extra_overlay = FALSE
	/// Should a second additional overlay be applied to the tail?
	var/tail_extra_overlay2 = FALSE
	/// Selected undergarment for the belly.
	var/undergarment_chosen = "Underwear, bottom"
	/// Undergarment to use if none is selected.
	var/undergarment_if_none
	/// Color of the undergarment.
	var/undergarment_color = COLOR_GRAY

	/// Vore type and special attributes for user flagging used for pref checking
	var/vore_pref_type_flags = VORE_TYPE_FLAG_ORAL

	// Reference types that require special handling
	/// Idle emotes that happen on their own, depending on the bellymode. Contains lists of strings indexed by bellymode
	var/list/emote_lists = list()
	/// List of extra places this could go
	var/list/autotransferextralocation = list()
	/// List of extra places the secondary transfer could go
	var/list/autotransferextralocation_secondary = list()
	/// White or blacklist of ckeys that can join/not join in a given tummy
	var/vorespawn_whitelist = list()

	/// 0-20% liquids
	var/list/fullness1_messages = list("%pred's %belly looks empty")
	/// 20-40% liquids
	var/list/fullness2_messages = list("%pred's %belly looks filled")
	/// 40-60% liquids
	var/list/fullness3_messages = list("%pred's %belly looks like it's full of liquid")
	/// 60-80% liquids
	var/list/fullness4_messages = list("%pred's %belly is quite full!")
	/// 80-100% liquids
	var/list/fullness5_messages = list("%pred's %belly is completely filled to it's limit!")

	// All of the many many messages
	var/list/struggle_messages_outside = list(
		"%pred's %belly wobbles with a squirming meal.",
		"%pred's %belly jostles with movement.",
		"%pred's %belly briefly swells outward as someone pushes from inside.",
		"%pred's %belly fidgets with a trapped victim.",
		"%pred's %belly jiggles with motion from inside.",
		"%pred's %belly sloshes around.",
		"%pred's %belly gushes softly.",
		"%pred's %belly lets out a wet squelch.")

	var/list/struggle_messages_inside = list(
		"Your useless squirming only causes %pred's slimy %belly to squelch over your body.",
		"Your struggles only cause %pred's %belly to gush softly around you.",
		"Your movement only causes %pred's %belly to slosh around you.",
		"Your motion causes %pred's %belly to jiggle.",
		"You fidget around inside of %pred's %belly.",
		"You shove against the walls of %pred's %belly, making it briefly swell outward.",
		"You jostle %pred's %belly with movement.",
		"You squirm inside of %pred's %belly, making it wobble around.")

	var/list/absorbed_struggle_messages_outside = list(
		"%pred's %belly wobbles, seemingly on its own.",
		"%pred's %belly jiggles without apparent cause.",
		"%pred's %belly seems to shake for a second without an obvious reason.")

	var/list/absorbed_struggle_messages_inside = list(
		"You try and resist %pred's %belly, but only cause it to jiggle slightly.",
		"Your fruitless mental struggles only shift %pred's %belly a tiny bit.",
		"You can't make any progress freeing yourself from %pred's %belly.")

	var/list/escape_attempt_messages_owner = list(
		"%prey is attempting to free themselves from your %belly!")

	var/list/escape_attempt_messages_prey = list(
		"You start to climb out of %pred's %belly.")

	var/list/escape_messages_owner = list(
		"%prey climbs out of your %belly!")

	var/list/escape_messages_prey = list(
		"You climb out of %pred's %belly.")

	var/list/escape_messages_outside = list(
		"%prey climbs out of %pred's %belly!")

	var/list/escape_item_messages_owner = list(
		"%item suddenly slips out of your %belly!")

	var/list/escape_item_messages_prey = list(
		"Your struggles successfully cause %pred to squeeze your %item out of their %belly.")

	var/list/escape_item_messages_outside = list(
		"%item suddenly slips out of %pred's %belly!")

	var/list/escape_fail_messages_owner = list(
		"%prey's attempt to escape from your %belly has failed!")

	var/list/escape_fail_messages_prey = list(
		"Your attempt to escape %pred's %belly has failed!")

	var/list/escape_attempt_absorbed_messages_owner = list(
		"%prey is attempting to free themselves from your %belly!")

	var/list/escape_attempt_absorbed_messages_prey = list(
		"You try to force yourself out of %pred's %belly.")

	var/list/escape_absorbed_messages_owner = list(
		"%prey forces themselves free of your %belly!")

	var/list/escape_absorbed_messages_prey = list(
		"You manage to free yourself from %pred's %belly.")

	var/list/escape_absorbed_messages_outside = list(
		"%prey climbs out of %pred's %belly!")

	var/list/escape_fail_absorbed_messages_owner = list(
		"%prey's attempt to escape form your %belly has failed!")

	var/list/escape_fail_absorbed_messages_prey = list(
		"Before you manage to reach freedom, you feel yourself getting dragged back into %pred's %belly!")

	var/list/primary_transfer_messages_owner = list(
		"%prey slid into your %dest due to their struggling inside your %belly!")

	var/list/primary_transfer_messages_prey = list(
		"Your attempt to escape %pred's %belly has failed and your struggles only results in you sliding into %pred's %dest!")

	var/list/secondary_transfer_messages_owner = list(
		"%prey slid into your %dest due to their struggling inside your %belly!")

	var/list/secondary_transfer_messages_prey = list(
		"Your attempt to escape %pred's %belly has failed and your struggles only results in you sliding into %pred's %dest!")

	var/list/primary_autotransfer_messages_owner = list(
		"%prey moves along into your %dest!")

	var/list/primary_autotransfer_messages_prey = list(
		"%pred's %belly moves you along into their %dest!")

	var/list/secondary_autotransfer_messages_owner = list(
		"%prey moves along into your %dest!")

	var/list/secondary_autotransfer_messages_prey = list(
		"%pred's %belly moves you along into their %dest!")

	var/list/digest_chance_messages_owner = list(
		"You feel your %belly beginning to become active!")

	var/list/digest_chance_messages_prey = list(
		"In response to your struggling, %pred's %belly begins to get more active...")

	var/list/absorb_chance_messages_owner = list(
		"You feel your %belly start to cling onto its contents...")

	var/list/absorb_chance_messages_prey = list(
		"In response to your struggling, %pred's %belly begins to cling more tightly...")

	var/list/select_chance_messages_owner = list(
		"You feel your %belly beginning to become active!")

	var/list/select_chance_messages_prey = list(
		"In response to your struggling, %pred's %belly begins to get more active...")

	var/list/digest_messages_owner = list(
		"You feel %prey's body succumb to your digestive system, which breaks it apart into soft slurry.",
		"You hear a lewd glorp as your %belly muscles grind %prey into a warm pulp.",
		"Your %belly lets out a rumble as it melts %prey into sludge.",
		"You feel a soft gurgle as %prey's body loses form in your %belly. They're nothing but a soft mass of churning slop now.",
		"Your %belly begins gushing %prey's remains through your system, adding some extra weight to your thighs.",
		"Your %belly begins gushing %prey's remains through your system, adding some extra weight to your rump.",
		"Your %belly begins gushing %prey's remains through your system, adding some extra weight to your belly.",
		"Your %belly groans as %prey falls apart into a thick soup. You can feel their remains soon flowing deeper into your body to be absorbed.",
		"Your %belly kneads on every fiber of %prey, softening them down into mush to fuel your next hunt.",
		"Your %belly churns %prey down into a hot slush. You can feel the nutrients coursing through your digestive track with a series of long, wet glorps.")

	var/list/digest_messages_prey = list(
		"Your body succumbs to %pred's digestive system, which breaks you apart into soft slurry.",
		"%pred's %belly lets out a lewd glorp as their muscles grind you into a warm pulp.",
		"%pred's %belly lets out a rumble as it melts you into sludge.",
		"%pred feels a soft gurgle as your body loses form in their %belly. You're nothing but a soft mass of churning slop now.",
		"%pred's %belly begins gushing your remains through their system, adding some extra weight to %pred's thighs.",
		"%pred's %belly begins gushing your remains through their system, adding some extra weight to %pred's rump.",
		"%pred's %belly begins gushing your remains through their system, adding some extra weight to %pred's belly.",
		"%pred's %belly groans as you fall apart into a thick soup. Your remains soon flow deeper into %pred's body to be absorbed.",
		"%pred's %belly kneads on every fiber of your body, softening you down into mush to fuel their next hunt.",
		"%pred's %belly churns you down into a hot slush. Your nutrient-rich remains course through their digestive track with a series of long, wet glorps.")

	var/list/absorb_messages_owner = list(
		"You feel %prey becoming part of you.")

	var/list/absorb_messages_prey = list(
		"You feel yourself becoming part of %pred's %belly!")

	var/list/unabsorb_messages_owner = list(
		"You feel %prey reform into a recognizable state again.")

	var/list/unabsorb_messages_prey = list(
		"You are released from being part of %pred's %belly.")

	var/list/examine_messages = list(
		"They have something solid in their %belly!",
		"It looks like they have something in their %belly!")

	var/list/examine_messages_absorbed = list(
		"Their body looks somewhat larger than usual around the area of their %belly.",
		"Their %belly looks larger than usual.")

	var/list/trash_eater_in = list(
		"%pred demonstrates their voracious capabilities by swallowing %item whole!"
	)
	var/list/trash_eater_out = list( //handles all item expulsions regardless of whether they have the trash perk
		"%pred expels %item from their %belly!"
	)

/datum/belly_data/proc/non_ref_vars()
	var/list/to_save = list(
		nameof(name),
		nameof(desc),
		nameof(drain_mode),
		nameof(display_name),
		nameof(message_mode),
		nameof(vore_sound),
		nameof(vore_verb),
		nameof(release_verb),
		nameof(nutrition_percent),
		nameof(digest_max),
		nameof(digest_brute),
		nameof(digest_burn),
		nameof(digest_oxy),
		nameof(digest_tox),
		nameof(digest_clone),
		nameof(escapable),
		nameof(escapetime),
		nameof(selectchance),
		nameof(digestchance),
		nameof(absorbchance),
		nameof(escapechance),
		nameof(escapechance_absorbed),
		nameof(transferchance),
		nameof(transferchance_secondary),
		nameof(save_digest_mode),
		nameof(can_taste),
		nameof(bulge_size),
		nameof(display_absorbed_examine),
		nameof(absorbed_desc),
		nameof(shrink_grow_size),
		nameof(transferlocation),
		nameof(transferlocation_secondary),
		nameof(transferlocation_absorb),
		nameof(release_sound),
		nameof(mode_flags),
		nameof(fancy_vore),
		nameof(is_wet),
		nameof(wet_loop),
		nameof(egg_type),
		nameof(egg_name),
		nameof(egg_size),
		nameof(emote_time),
		nameof(emote_active),
		nameof(selective_preference),
		nameof(eating_privacy_local),
		nameof(is_feedable),
		nameof(silicon_belly_overlay_preference),
		nameof(belly_mob_mult),
		nameof(belly_item_mult),
		nameof(belly_overall_mult),
		nameof(private_struggle),
		nameof(absorbedrename_enabled),
		nameof(absorbedrename_name),
		nameof(autotransferchance),
		nameof(autotransferwait),
		nameof(autotransferlocation),
		nameof(autotransfer_whitelist),
		nameof(autotransfer_blacklist),
		nameof(autotransfer_whitelist_items),
		nameof(autotransfer_blacklist_items),
		nameof(autotransferchance_secondary),
		nameof(autotransferlocation_secondary),
		nameof(autotransfer_secondary_whitelist),
		nameof(autotransfer_secondary_blacklist),
		nameof(autotransfer_secondary_whitelist_items),
		nameof(autotransfer_secondary_blacklist_items),
		nameof(autotransfer_enabled),
		nameof(autotransfer_min_amount),
		nameof(autotransfer_max_amount),
		nameof(item_digest_mode),
		nameof(contaminates),
		nameof(contamination_flavor),
		nameof(contamination_color),
		nameof(belly_fullscreen),
		nameof(disable_hud),
		nameof(colorization_enabled),
		nameof(belly_fullscreen_color),
		nameof(belly_fullscreen_color2),
		nameof(belly_fullscreen_color3),
		nameof(belly_fullscreen_color4),
		nameof(belly_fullscreen_alpha),
		nameof(reagent_gen_cost_limit),
		nameof(reagentbellymode),
		nameof(reagent_mode_flags),
		nameof(show_liquids),
		nameof(show_fullness_messages),
		nameof(liquid_overlay),
		nameof(max_liquid_level),
		nameof(mush_overlay),
		nameof(reagent_touches),
		nameof(mush_color),
		nameof(mush_alpha),
		nameof(max_mush),
		nameof(min_mush),
		nameof(item_mush_val),
		nameof(metabolism_overlay),
		nameof(metabolism_mush_ratio),
		nameof(max_ingested),
		nameof(ingested_color),
		nameof(custom_ingested_color),
		nameof(custom_ingested_alpha),
		nameof(reagent_name),
		nameof(reagentid),
		nameof(reagent_chosen),
		nameof(reagentcolor),
		nameof(custom_reagentcolor),
		nameof(custom_reagentalpha),
		nameof(gen_time),
		nameof(gen_time_display),
		nameof(custom_max_volume),
		nameof(reagent_transfer_verb),
		nameof(vorefootsteps_sounds),
		nameof(liquid_fullness1_messages),
		nameof(liquid_fullness2_messages),
		nameof(liquid_fullness3_messages),
		nameof(liquid_fullness4_messages),
		nameof(liquid_fullness5_messages),
		nameof(displayed_message_flags),
		nameof(vorespawn_blacklist),
		nameof(vorespawn_absorbed),
		nameof(special_entrance_sound),
		nameof(slow_digestion),
		nameof(slow_brutal),
		nameof(sound_volume),
		nameof(recycling),
		nameof(entrance_logs),
		nameof(noise_freq),
		nameof(item_digest_logs),
		nameof(storing_nutrition),
		nameof(belchchance),
		nameof(bellytemperature),
		nameof(temperature_damage),
		nameof(vore_sprite_flags),
		nameof(affects_vore_sprites),
		nameof(count_absorbed_prey_for_sprite),
		nameof(absorbed_multiplier),
		nameof(count_liquid_for_sprite),
		nameof(liquid_multiplier),
		nameof(count_items_for_sprite),
		nameof(item_multiplier),
		nameof(health_impacts_size),
		nameof(resist_triggers_animation),
		nameof(size_factor_for_sprite),
		nameof(belly_sprite_to_affect),
		nameof(tail_to_change_to),
		nameof(tail_colouration),
		nameof(tail_extra_overlay),
		nameof(tail_extra_overlay2),
		nameof(undergarment_chosen),
		nameof(undergarment_if_none),
		nameof(undergarment_color),
		nameof(vore_pref_type_flags),
	)

	if(save_digest_mode)
		to_save += nameof(digest_mode)

	return to_save

/datum/belly_data/proc/list_vars()
	return list(
		nameof(emote_lists),
		nameof(autotransferextralocation),
		nameof(autotransferextralocation_secondary),
		nameof(generated_reagents),
		nameof(vorespawn_whitelist),
		nameof(fullness1_messages),
		nameof(fullness2_messages),
		nameof(fullness3_messages),
		nameof(fullness4_messages),
		nameof(fullness5_messages),
		nameof(struggle_messages_outside),
		nameof(struggle_messages_inside),
		nameof(absorbed_struggle_messages_outside),
		nameof(absorbed_struggle_messages_inside),
		nameof(escape_attempt_messages_owner),
		nameof(escape_attempt_messages_prey),
		nameof(escape_messages_owner),
		nameof(escape_messages_prey),
		nameof(escape_messages_outside),
		nameof(escape_item_messages_owner),
		nameof(escape_item_messages_prey),
		nameof(escape_item_messages_outside),
		nameof(escape_fail_messages_owner),
		nameof(escape_fail_messages_prey),
		nameof(escape_attempt_absorbed_messages_owner),
		nameof(escape_attempt_absorbed_messages_prey),
		nameof(escape_absorbed_messages_owner),
		nameof(escape_absorbed_messages_prey),
		nameof(escape_absorbed_messages_outside),
		nameof(escape_fail_absorbed_messages_owner),
		nameof(escape_fail_absorbed_messages_prey),
		nameof(primary_transfer_messages_owner),
		nameof(primary_transfer_messages_prey),
		nameof(secondary_transfer_messages_owner),
		nameof(secondary_transfer_messages_prey),
		nameof(primary_autotransfer_messages_owner),
		nameof(primary_autotransfer_messages_prey),
		nameof(secondary_autotransfer_messages_owner),
		nameof(secondary_autotransfer_messages_prey),
		nameof(digest_chance_messages_owner),
		nameof(digest_chance_messages_prey),
		nameof(absorb_chance_messages_owner),
		nameof(absorb_chance_messages_prey),
		nameof(select_chance_messages_owner),
		nameof(select_chance_messages_prey),
		nameof(digest_messages_owner),
		nameof(digest_messages_prey),
		nameof(absorb_messages_owner),
		nameof(absorb_messages_prey),
		nameof(unabsorb_messages_owner),
		nameof(unabsorb_messages_prey),
		nameof(examine_messages),
		nameof(examine_messages_absorbed),
		nameof(trash_eater_in),
		nameof(trash_eater_out),
	)

/// Creates a copy of us with all the same variables, but any ref types are deep copied
/datum/belly_data/proc/clone()
	var/datum/belly_data/copy = new()

	// Non-reference types
	for(var/V in non_ref_vars())
		copy.vars[V] = vars[V]

	// Reference types
	for(var/V in list_vars())
		copy.vars[V] = deepCopyList(vars[V])

	return copy


// (De)serialization for belly_data and bellies
/datum/belly_data/serialize()
	// we do not include a type header because of our unique serialization method
	var/list/data = list()

	for(var/V in non_ref_vars() + list_vars())
		if(vars[V] != initial(vars[V]))
			data[V] = vars[V]

	return data

/datum/belly_data/deserialize(list/data)
	for(var/V in non_ref_vars() + list_vars())
		if(V in data)
			vars[V] = data[V]

	return data

/datum/belly_data/proc/reset_belly_messages()
	digest_messages_prey = /datum/belly_data::digest_messages_prey
	digest_messages_owner = /datum/belly_data::digest_messages_owner
	absorb_messages_prey = /datum/belly_data::absorb_messages_prey
	absorb_messages_owner = /datum/belly_data::absorb_messages_owner
	unabsorb_messages_prey = /datum/belly_data::unabsorb_messages_prey
	unabsorb_messages_owner = /datum/belly_data::unabsorb_messages_owner
	struggle_messages_outside = /datum/belly_data::struggle_messages_outside
	struggle_messages_inside = /datum/belly_data::struggle_messages_inside
	absorbed_struggle_messages_outside = /datum/belly_data::absorbed_struggle_messages_outside
	absorbed_struggle_messages_inside = /datum/belly_data::absorbed_struggle_messages_inside
	escape_attempt_messages_owner = /datum/belly_data::escape_attempt_messages_owner
	escape_attempt_messages_prey = /datum/belly_data::escape_attempt_messages_prey
	escape_messages_owner = /datum/belly_data::escape_messages_owner
	escape_messages_prey = /datum/belly_data::escape_messages_prey
	escape_messages_outside = /datum/belly_data::escape_messages_outside
	escape_item_messages_owner = /datum/belly_data::escape_item_messages_owner
	escape_item_messages_prey = /datum/belly_data::escape_item_messages_prey
	escape_item_messages_outside = /datum/belly_data::escape_item_messages_outside
	escape_fail_messages_owner = /datum/belly_data::escape_fail_messages_owner
	escape_fail_messages_prey = /datum/belly_data::escape_fail_messages_prey
	escape_attempt_absorbed_messages_owner = /datum/belly_data::escape_attempt_absorbed_messages_owner
	escape_attempt_absorbed_messages_prey = /datum/belly_data::escape_attempt_absorbed_messages_prey
	escape_absorbed_messages_owner = /datum/belly_data::escape_absorbed_messages_owner
	escape_absorbed_messages_prey = /datum/belly_data::escape_absorbed_messages_prey
	escape_absorbed_messages_outside = /datum/belly_data::escape_absorbed_messages_outside
	escape_fail_absorbed_messages_owner = /datum/belly_data::escape_fail_absorbed_messages_owner
	escape_fail_absorbed_messages_prey = /datum/belly_data::escape_fail_absorbed_messages_prey
	primary_transfer_messages_owner = /datum/belly_data::primary_transfer_messages_owner
	primary_transfer_messages_prey = /datum/belly_data::primary_transfer_messages_prey
	secondary_transfer_messages_owner = /datum/belly_data::secondary_transfer_messages_owner
	secondary_transfer_messages_prey = /datum/belly_data::secondary_transfer_messages_prey
	primary_autotransfer_messages_owner = /datum/belly_data::primary_autotransfer_messages_owner
	primary_autotransfer_messages_prey = /datum/belly_data::primary_autotransfer_messages_prey
	secondary_autotransfer_messages_owner = /datum/belly_data::secondary_autotransfer_messages_owner
	secondary_autotransfer_messages_prey = /datum/belly_data::secondary_autotransfer_messages_prey
	digest_chance_messages_owner = /datum/belly_data::digest_chance_messages_owner
	digest_chance_messages_prey = /datum/belly_data::digest_chance_messages_prey
	absorb_chance_messages_owner = /datum/belly_data::absorb_chance_messages_owner
	absorb_chance_messages_prey = /datum/belly_data::absorb_chance_messages_prey
	examine_messages = /datum/belly_data::examine_messages
	examine_messages_absorbed = /datum/belly_data::examine_messages_absorbed
	emote_lists = /datum/belly_data::emote_lists
	trash_eater_in = /datum/belly_data::trash_eater_in
	trash_eater_out = /datum/belly_data::trash_eater_out
	liquid_fullness1_messages = /datum/belly_data::fullness1_messages
	liquid_fullness2_messages = /datum/belly_data::fullness2_messages
	liquid_fullness3_messages = /datum/belly_data::fullness3_messages
	liquid_fullness4_messages = /datum/belly_data::fullness4_messages
	liquid_fullness5_messages = /datum/belly_data::fullness5_messages

/obj/belly/serialize()
	var/list/data = ..()
	// for legacy savefile compat we have to flatten this out
	data += belly_data.serialize()
	return data

/obj/belly/deserialize(list/data)
	..()
	if(!SSchemistry.chemical_reagents[belly_data.reagentid])
		to_chat(owner, span_warning("Belly reagent with ID \"[belly_data.reagentid]\" not found, please reselect your liquid reagent"))
		belly_data.reagentid = REAGENT_ID_WATER
		generated_reagents = list(REAGENT_ID_WATER = 1)
	STOP_PROCESSING(SSbellies, src)
	STOP_PROCESSING(SSobj, src)
	if(belly_data.mode_flags & DM_FLAG_TURBOMODE)
		START_PROCESSING(SSobj, src)
	else
		START_PROCESSING(SSbellies, src)
