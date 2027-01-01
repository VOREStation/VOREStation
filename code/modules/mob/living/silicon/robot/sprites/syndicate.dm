// Syndie borg sprites
/*
/datum/robot_sprite/syndie
	module_type = list("Protector", "Mechanist", "Combat Medic")
	sprite_icon = 'icons/mob/robot/syndie.dmi'
	sprite_hud_icon_state = "malf"
*/
// Wide/dogborg sprites

/datum/robot_sprite/dogborg/syndie
	module_type = list("Protector", "Mechanist", "Combat Medic")
	sprite_icon = 'icons/mob/robot/syndie_wide.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/dogborg/syndie/borgi
	name = "Borgi"
	sprite_icon_state = "borgi"
	has_eye_sprites = FALSE
	has_eye_light_sprites = TRUE
	has_dead_sprite_overlay = FALSE
	hat_offset = BORGI_HAT_OFFSET

/datum/robot_sprite/dogborg/syndie/drake
	name = "Drake"
	sprite_icon_state = "drake"
	has_vore_belly_resting_sprites = TRUE
	hat_offset = DRAKE_HAT_OFFSET

/datum/robot_sprite/dogborg/syndie/smolraptor
	sprite_icon = 'icons/mob/robot/smallraptors/smolraptor_syndie.dmi'
	name = "Small Raptor"
	sprite_icon_state = "smolraptor"
	has_eye_light_sprites = TRUE
	has_vore_belly_sprites = TRUE
	has_dead_sprite_overlay = FALSE
	rest_sprite_options = list("Default", "Sit", "Bellyup")
	hat_offset = SMOL_RAPTOR_HAT_OFFSET

// Tall sprites

/datum/robot_sprite/dogborg/tall/syndie
	module_type = list("Protector", "Mechanist", "Combat Medic")
	sprite_icon = 'icons/mob/robot/syndie_large.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/dogborg/tall/syndie/meka
	name = "MEKA"
	sprite_icon_state = "meka"
	has_eye_light_sprites = TRUE
	has_custom_open_sprites = TRUE
	has_vore_belly_sprites = FALSE
	rest_sprite_options = list("Default", "Sit")
	hat_offset = MEKA_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/syndie/newmeka
	name = "MEKA v2"
	sprite_icon_state = "newmeka"
	has_eye_light_sprites = TRUE
	has_custom_open_sprites = TRUE
	rest_sprite_options = list("Default", "Sit")
	hat_offset = MEKA_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/syndie/mmeka
	name = "NIKO"
	sprite_icon_state = "mmeka"
	has_eye_light_sprites = TRUE
	has_custom_open_sprites = TRUE
	rest_sprite_options = list("Default", "Sit")
	hat_offset = MEKA_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/syndie/fmeka
	name = "NIKA"
	sprite_icon_state = "fmeka"
	has_eye_light_sprites = TRUE
	has_custom_open_sprites = TRUE
	rest_sprite_options = list("Default", "Sit")
	hat_offset = MEKA_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/syndie/k4t
	name = "K4T"
	sprite_icon_state = "k4t"
	has_eye_light_sprites = TRUE
	has_custom_open_sprites = TRUE
	has_vore_belly_sprites = FALSE
	rest_sprite_options = list("Default", "Bellyup")
	hat_offset = K4T_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/combat_medic/dullahancombatmedic
	name = "Dullahan Combat Medic"
	sprite_icon = 'icons/mob/robot/dullahan/v1/dullahan_syndie.dmi'
	sprite_icon_state = "dullahansyndi"
	has_eye_light_sprites = TRUE
	has_vore_belly_sprites = TRUE
	has_vore_belly_resting_sprites = TRUE
	has_rest_lights_sprites = TRUE
	has_rest_eyes_sprites = TRUE
	rest_sprite_options = list("Default", "Sit")
	sprite_decals = list("breastplate","loincloth","eyecover")
	icon_x = 32
	pixel_x = 0
	hat_offset = DULLAHAN_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/syndie/dullahanv3syndi
	sprite_icon = 'icons/mob/robot/dullahan/v3/syndi.dmi'
	sprite_icon_state = "dullahan"
	name = "Dullahan syndie v3"
	has_eye_light_sprites = TRUE
	has_custom_open_sprites = TRUE
	has_vore_belly_sprites = TRUE
	has_vore_belly_resting_sprites = TRUE
	belly_capacity_list = list("sleeper" = 3)
	sprite_decals = list("decals")
	rest_sprite_options = list("Default", "Sit")
	hat_offset = DULLAHAN_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/syndie/wyvern
	name = "Wyvern"
	sprite_icon_state = "wyvern"
	has_eye_light_sprites = TRUE
	has_rest_eyes_sprites = TRUE
	has_rest_lights_sprites = TRUE
	has_rest_sprites = TRUE
	sprite_icon = 'icons/mob/robot/wyvern/WyvernFrameSyndi.dmi'
	rest_sprite_options = list("Default")
	has_dead_sprite = FALSE
	has_dead_sprite_overlay = FALSE
	has_custom_open_sprites = TRUE

// Protector

// Regular sprites

/datum/robot_sprite/protector
	module_type = "Protector"
	sprite_icon = 'icons/mob/robot/protector.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/protector/bloodhound
	name = "Cerberus"
	sprite_icon_state = "bloodhound"

/datum/robot_sprite/protector/treadhound
	name = "Cerberus-Treaded"
	sprite_icon_state = "treadhound"

/datum/robot_sprite/protector/squats
	name = "Ares"
	sprite_icon_state = "squats"

/datum/robot_sprite/protector/heavy
	name = "XI-ALP"
	sprite_icon_state = "heavy"

// Wide/dogborg sprites

/datum/robot_sprite/dogborg/protector
	module_type = "Protector"
	sprite_icon = 'icons/mob/robot/protector_wide.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/dogborg/protector/k9
	name = "K9"
	sprite_icon_state = "k9"
	has_eye_light_sprites = TRUE

// Tall sprites

/datum/robot_sprite/dogborg/tall/protector
	module_type = "Protector"
	sprite_icon = 'icons/mob/robot/syndie_large.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/dogborg/tall/protector/syndiprotraptor
	name = "Raptor V-4"
	sprite_icon_state = "raptor"
	sprite_icon = 'icons/mob/robot/raptorborg/raptor_protector.dmi'
	belly_capacity_list = list("sleeper" = 3, "throat" = 2, "tail" = 1)
	has_eye_light_sprites = TRUE
	sprite_flags = ROBOT_HAS_GUN_SPRITE
	rest_sprite_options = list("Default", "Bellyup")
	hat_offset = RAPTOR_HAT_OFFSET

// Mechanist

// Regular sprites

/datum/robot_sprite/mechanist
	module_type = "Mechanist"
	sprite_icon = 'icons/mob/robot/mechanist.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/mechanist/spider
	name = "XI-GUS"
	sprite_icon_state = "spider"

/datum/robot_sprite/mechanist/sleek
	name = "WTOperator"
	sprite_icon_state = "sleek"

// Wide/dogborg sprites

/datum/robot_sprite/dogborg/mechanist
	module_type = "Mechanist"
	sprite_icon = 'icons/mob/robot/mechanist_wide.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/dogborg/mechanist/pupdozer
	name = "Pupdozer"
	sprite_icon_state = "pupdozer"
	has_eye_light_sprites = TRUE
	rest_sprite_options = list("Default")

// Tall sprites

/datum/robot_sprite/dogborg/tall/mechanist
	module_type = "Mechanist"
	sprite_icon = 'icons/mob/robot/syndie_large.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/dogborg/tall/mechanist/dullahanv3mech
	sprite_icon = 'icons/mob/robot/dullahan/v3/mechanist.dmi'
	sprite_icon_state = "dullahan"
	name = "Dullahan mechanist v3"
	has_eye_light_sprites = TRUE
	has_custom_open_sprites = TRUE
	has_vore_belly_sprites = TRUE
	has_vore_belly_resting_sprites = TRUE
	belly_capacity_list = list("sleeper" = 3)
	sprite_decals = list("decals")
	rest_sprite_options = list("Default", "Sit")
	hat_offset = DULLAHAN_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/mechanist/syndimechraptor
	name = "Raptor V-4"
	sprite_icon_state = "raptor"
	sprite_icon = 'icons/mob/robot/raptorborg/raptor_mechanist.dmi'
	belly_capacity_list = list("sleeper" = 3, "throat" = 2, "tail" = 1)
	has_eye_light_sprites = TRUE
	rest_sprite_options = list("Default", "Bellyup")

// Combat Medic

// Regular sprites

/datum/robot_sprite/combat_medic
	module_type = "Combat Medic"
	sprite_icon = 'icons/mob/robot/combat_medic.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/combat_medic/toiletbot
	name = "Telemachus"
	sprite_icon_state = "toiletbot"

// Wide/dogborg sprites

/datum/robot_sprite/dogborg/combat_medic
	module_type = "Combat Medic"
	sprite_icon = 'icons/mob/robot/combat_medic_wide.dmi'
	sprite_hud_icon_state = "malf"
	hat_offset = VALE_HAT_OFFSET

/datum/robot_sprite/dogborg/combat_medic/do_equipment_glamour(obj/item/robot_module/module)
	..()

	if(!has_custom_equipment_sprites)
		return

	var/obj/item/shockpaddles/robot/SP = locate() in module.modules
	if(SP)
		SP.name = "paws of life"
		SP.desc = "Zappy paws. For fixing cardiac arrest."
		SP.icon = 'icons/mob/dogborg_vr.dmi'
		SP.icon_state = "defibpaddles0"
		SP.attack_verb = list("batted", "pawed", "bopped", "whapped")

/datum/robot_sprite/dogborg/combat_medic/vale
	name = "Hound V2"
	sprite_icon_state = "vale"
	has_eye_light_sprites = TRUE
	has_sleeper_light_indicator = TRUE
	hat_offset = VALE_HAT_OFFSET

// Tall sprites

/datum/robot_sprite/dogborg/tall/combat_medic
	module_type = "Combat Medic"
	sprite_icon = 'icons/mob/robot/syndie_large.dmi'
	sprite_hud_icon_state = "malf"

/datum/robot_sprite/dogborg/tall/combat_medic/syndimediraptor
	name = "Raptor V-4"
	sprite_icon_state = "raptor"
	sprite_icon = 'icons/mob/robot/raptorborg/raptor_syndimed.dmi'
	belly_capacity_list = list("sleeper" = 3, "throat" = 2, "tail" = 1)
	has_eye_light_sprites = TRUE
	rest_sprite_options = list("Default", "Bellyup")
	hat_offset = RAPTOR_HAT_OFFSET

// Ninja models
/* //Unused
/datum/robot_sprite/dogborg/ninja
	module_type = "Ninja"
	sprite_hud_icon_state = "malf"
*/
/datum/robot_sprite/dogborg/tall/ninja
	module_type = "Ninja"
	sprite_hud_icon_state = "malf"
	hat_offset = TALL_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/ninja/dullahan
	name = "dullahan"
	sprite_icon = 'icons/mob/robot/dullahan/v3/ninja.dmi'
	sprite_icon_state = "dullahan"
	has_eye_light_sprites = TRUE
	has_vore_belly_sprites = TRUE
	has_vore_belly_resting_sprites = TRUE
	belly_capacity_list = list("sleeper" = 3)
	sprite_decals = list("decals")
	rest_sprite_options = list("Default", "Sit")
	pixel_x = -16
	icon_x = 64
	hat_offset = DULLAHAN_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/ninja/tall
	sprite_icon = 'icons/mob/robot/tallrobot/tallrobots.dmi'
	icon_x = 32
	pixel_x = 0
	hat_offset = TALL_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/ninja/tall/mekaninja
	name = "Meka"
	sprite_icon_state = "mekaninja"
	has_eye_light_sprites = TRUE
	has_vore_belly_sprites = TRUE
	rest_sprite_options = list("Default", "Sit")
	hat_offset = MEKA_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/ninja/tall/fmekaninja
	name = "Niko"
	sprite_icon_state = "fmekaninja"
	has_eye_light_sprites = TRUE
	has_vore_belly_sprites = TRUE
	rest_sprite_options = list("Default", "Sit")
	hat_offset = MEKA_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/ninja/tall/k4tninja
	name = "K4T"
	sprite_icon_state = "k4tninja"
	has_eye_light_sprites = TRUE
	has_vore_belly_sprites = TRUE
	rest_sprite_options = list("Default", "Sit")
	hat_offset = K4T_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/ninja/tall/mmekaninja
	name = "Nika"
	sprite_icon_state = "mmekaninja"
	has_eye_light_sprites = TRUE
	has_vore_belly_sprites = TRUE
	rest_sprite_options = list("Default", "Sit")
	hat_offset = MEKA_HAT_OFFSET

/datum/robot_sprite/dogborg/tall/ninja/dullataurninja
	name = "Dullataur"
	sprite_icon = 'icons/mob/robot/dullahan/dullataurs/dullataur.dmi'
	sprite_icon_state = "dullataurninja"
	has_eye_light_sprites = TRUE
	has_vore_belly_sprites = FALSE
	has_rest_sprites = TRUE
	has_rest_eyes_sprites = TRUE
	sprite_decals = list("breastplate", "breastplatehalo","swordhalo","tophalo")
	rest_sprite_options = list("Default")
	icon_x = 64
	pixel_x = -16
	hat_offset = DULLAHAN_TAUR_HAT_OFFSET
