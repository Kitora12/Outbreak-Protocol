#if defined _outbreak_included
    #endinput
#endif
#define _outbreak_included

#define PLUGIN_VERSION  "0.1.0"
#define PLUGIN_TAG      "[Outbreak]"

#define MAX_PERKS       4
#define MAX_WAVE        30
#define MAX_ZOMBIES     64

enum ZombieType
{
    ZOMBIE_CLASSIC   = 0,
    ZOMBIE_RUNNER    = 1,
    ZOMBIE_TANK      = 2,
    ZOMBIE_EXPLODER  = 3,
    ZOMBIE_BUFFER    = 4,
    ZOMBIE_GHOST     = 5,
    ZOMBIE_SCREAMER  = 6,
    ZOMBIE_BERSERKER = 7,
    ZOMBIE_ARMORED   = 8,
    ZOMBIE_COUNT     = 9
}

enum PerkType
{
    PERK_JUGGERNAUT  = 0,
    PERK_VAMPIRE     = 1,
    PERK_STAMINA     = 2,
    PERK_RAPIDFIRE   = 3,
    PERK_SPEEDRELOAD = 4,
    PERK_CRITBOOST   = 5,
    PERK_COUNT       = 6
}

enum GameState
{
    STATE_WAITING    = 0,
    STATE_PREP       = 1,
    STATE_WAVE       = 2,
    STATE_GAMEOVER   = 3
}

#define COLOR_WAVE_R    255
#define COLOR_WAVE_G    60
#define COLOR_WAVE_B    0

#define COLOR_CREDITS_R 80
#define COLOR_CREDITS_G 255
#define COLOR_CREDITS_B 120

#define COLOR_DANGER_R  255
#define COLOR_DANGER_G  0
#define COLOR_DANGER_B  0

#define BOSS_HP_BASE        3000
#define BOSS_HP_PER_TIER    2500
#define BOSS_REWARD_BASE    200
#define BOSS_REWARD_SCALE   75

#define REWARD_HIT              1
#define REWARD_KILL_NORMAL      15
#define REWARD_KILL_HEADSHOT    20
#define REWARD_KILL_KNIFE       35
#define REWARD_KILL_EXPLOSION   15
#define REWARD_WAVE_SURVIVE     75

#define COST_CLASS_SOLDAT       1500
#define COST_CLASS_VAMPIRE      1800
#define COST_CLASS_SNIPER       1500
#define COST_CLASS_RUNNER       1200
#define COST_CLASS_COMMANDO     2000
#define COST_CLASS_DEMOMAN      1800
#define COST_CLASS_TANK         2500
#define COST_CLASS_DEMOMAN_BONUS 200

#define COST_WPN_MAC10          500
#define COST_WPN_TMP            600
#define COST_WPN_UMP45          700
#define COST_WPN_MP5            800
#define COST_WPN_GALIL          1000
#define COST_WPN_SCOUT          1000
#define COST_WPN_FAMAS          1200
#define COST_WPN_M3             1400
#define COST_WPN_AK47           1500
#define COST_WPN_M4A1           1600
#define COST_WPN_XM1014         1600
#define COST_WPN_SG552          1800
#define COST_WPN_P90            1800
#define COST_WPN_AUG            2000
#define COST_WPN_SG550          2000
#define COST_WPN_G3SG1          2000
#define COST_WPN_AWP            2500
#define COST_WPN_M249           3000

#define COST_WPN_GLOCK          250
#define COST_WPN_USP            300
#define COST_WPN_P228           450
#define COST_WPN_ELITE          550
#define COST_WPN_FIVESEVEN      650
#define COST_WPN_DEAGLE         800

#define COST_HEALTH_KIT         500
#define COST_AMMO               250
#define COST_GRENADES           400
#define COST_ARMOR              300

#define COST_PERK_JUGGERNAUT    500
#define COST_PERK_VAMPIRE       400
#define COST_PERK_STAMINA       350
#define COST_PERK_RAPIDFIRE     450
#define COST_PERK_SPEEDRELOAD   300
#define COST_PERK_CRITBOOST     400

#define POWERUP_DROP_CHANCE     5
#define POWERUP_RADIUS          120.0
#define POWERUP_DURATION        30.0
#define POWERUP_NUKE_REWARD     400

#define PREP_TIME               12.0
#define SPAWN_INTERVAL          1.5

#define ZOMBIE_SPAWN_PROTECT    3.0
#define PLAYER_SPAWN_PROTECT    3.0

bool g_bDoublePoints = false;
bool g_bInstaKill    = false;

bool g_bJoiningMidGame[MAXPLAYERS + 1];

float g_fPlayerSpawnEnd[MAXPLAYERS + 1];

int g_iBeamSprite = -1;

float g_fZombieSpeed[ZOMBIE_COUNT] = {195.0, 300.0, 150.0, 210.0, 170.0, 215.0, 160.0, 210.0, 140.0};

int g_iZombieHP[ZOMBIE_COUNT] = {250,    150,    800,   180,     280,   130,    320,      400,       700};

