#define MECHA_INT_FIRE 1
#define MECHA_INT_TEMP_CONTROL 2
#define MECHA_INT_SHORT_CIRCUIT 4
#define MECHA_INT_TANK_BREACH 8
#define MECHA_INT_CONTROL_LOST 16

#define MECHA_PROC_MOVEMENT 1
#define MECHA_PROC_DAMAGE   2
#define MECHA_PROC_INT_TEMP 4

#define MECH_MELEE 1
#define RANGED 2

#define MECH_FACTION_NT "nano"
#define MECH_FACTION_SYNDI "syndi"
#define MECH_FACTION_NONE "none"

//Mecha Equipment
#define EQUIP_HULL		"hull"
#define EQUIP_WEAPON	"weapon"
#define EQUIP_UTILITY	"utility"
#define EQUIP_SPECIAL	"special"

#define EQUIP_MICRO_UTILITY	"micro_utility"
#define EQUIP_MICRO_WEAPON	"micro_weapon"


// Mecha Attach Messages
#define EQUIP_SUCCESS 0
#define EQUIP_FAIL_GENERIC 1
#define EQUIP_FAIL_DUPLICATE 2
#define EQUIP_FAIL_SPACE 3
#define EQUIP_FAIL_TYPE 4

// Mecha states
#define MECHA_OPERATING     0
#define MECHA_BOLTS_SECURED 1
#define MECHA_PANEL_LOOSE   2
#define MECHA_CELL_OPEN     3
#define MECHA_CELL_OUT      4
