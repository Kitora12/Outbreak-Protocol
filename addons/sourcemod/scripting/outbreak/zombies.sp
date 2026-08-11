
#if !defined _outbreak_included
    #include <outbreak>
#endif

static int   g_iZombieType     [MAXPLAYERS + 1];
static bool  g_bIsZombie       [MAXPLAYERS + 1];
static int   g_iZombieMaxHP    [MAXPLAYERS + 1];
static float g_fZombieSpawnEnd [MAXPLAYERS + 1];
static int   g_iTargetQuota = 0;

static float g_fSlowEndTime[MAXPLAYERS + 1];

static Handle g_hSpecialTick   = null;

static Handle g_hAmbientTick   = null;

static char g_sAmbientIdle[12][] = {
    "outbreak/ambient/zombie_voice_idle1.mp3",
    "outbreak/ambient/zombie_voice_idle2.mp3",
    "outbreak/ambient/zombie_voice_idle4.mp3",
    "outbreak/ambient/zombie_voice_idle5.mp3",
    "outbreak/ambient/zombie_voice_idle6.mp3",
    "outbreak/ambient/zombie_voice_idle7.mp3",
    "outbreak/ambient/zombie_voice_idle8.mp3",
    "outbreak/ambient/zombie_voice_idle9.mp3",
    "outbreak/ambient/zombie_voice_idle10.mp3",
    "outbreak/ambient/zombie_voice_idle11.mp3",
    "outbreak/ambient/zombie_voice_idle12.mp3",
    "outbreak/ambient/zombie_voice_idle13.mp3"
};
#define AMBIENT_IDLE_COUNT 12

static char g_sAmbientPoison[2][] = {
    "outbreak/ambient/nh_poison_infection.wav",
    "outbreak/ambient/nh_poison_infection2.wav"
};
#define AMBIENT_POISON_COUNT 2

#define AMBIENT_BOSS "outbreak/ambient/tanker_yell_2.wav"

static int  g_iBossClient          = 0;
static int  g_iBossMaxHP           = 0;
static bool g_bBossSpawnedThisWave = false;
static bool g_bIsBoss[MAXPLAYERS + 1];

static char g_sPoolClassic[][] = {
    "models/player/gregrogers/infectedl4d1/male/gregrogers.mdl",
    "models/player/gregrogers/infectedl4d1/male_military/gregrogers.mdl",
    "models/player/gregrogers/infectedl4d1/male_patient/gregrogers.mdl",
    "models/player/gregrogers/infectedl4d1/male_police/gregrogers.mdl",
    "models/player/gregrogers/infectedl4d1/male_rural/gregrogers.mdl",
    "models/player/gregrogers/infectedl4d1/male_worker/gregrogers.mdl"
};
#define POOL_CLASSIC_COUNT 6

static char g_sPoolRunner[][] = {
    "models/player/kodua/hellhound/hellhound.mdl"
};
#define POOL_RUNNER_COUNT 1

static char g_sPoolNecro[][] = {
    "models/player/kodua/necromorphs/slasher_m11.mdl",
    "models/player/kodua/necromorphs/slasher_n12.mdl"
};
#define POOL_NECRO_COUNT 2

static char g_sModelTank    [] = "models/player/kodua/necromorphs/slasher_n12.mdl";
static char g_sModelBuffer  [] = "models/player/gregrogers/infectedl4d1/male_suit/gregrogers.mdl";
static char g_sModelGhost   [] = "models/player/gregrogers/infectedl4d1/male_patient/gregrogers.mdl";
static char g_sModelScreamer[] = "models/player/gregrogers/infectedl4d1/female/gregrogers.mdl";
static char g_sModelArmored [] = "models/player/kodua/necromorphs/slasher_m11.mdl";
static char g_sModelBoss    [] = "models/player/kodua/necromorphs/slasher_n12.mdl";

static int g_iZombieColor[ZOMBIE_COUNT][3] = {
    {255, 255, 255},
    {255, 255, 255},
    {210,  50,  50},
    {255, 140,   0},
    {  0, 220,  80},
    {200, 200, 255},
    {180,   0, 220},
    {255,  60,  20},
    {160, 160, 160}
};

void Zombie_BeginWave(int maxAlive)
{
    g_iBossClient          = 0;
    g_iBossMaxHP           = 0;
    g_bBossSpawnedThisWave = false;

    for (int i = 1; i <= MaxClients; i++)
    {
        g_bIsZombie[i]    = false;
        g_bIsBoss[i]      = false;
        g_iZombieType[i]  = 0;
        g_fSlowEndTime[i] = 0.0;
    }

    g_iTargetQuota = maxAlive;

    ServerCommand("bot_quota 0");
    ServerCommand("bot_kick");
    ServerCommand("bot_knives_only 1");
    ServerCommand("bot_quota_mode normal");

    if (Wave_IsBossWave())
    {
        g_iTargetQuota = 2;
    }
    CreateTimer(0.5, Timer_ApplyBotQuota);

    if (g_hSpecialTick != null) { delete g_hSpecialTick; g_hSpecialTick = null; }
    g_hSpecialTick = CreateTimer(0.5, Timer_ZombieSpecialTick, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);

    if (g_hAmbientTick != null) { delete g_hAmbientTick; g_hAmbientTick = null; }
    g_hAmbientTick = CreateTimer(2.5, Timer_ZombieAmbient, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void Zombie_OnBotJoined(int bot)
{
    if (Wave_IsPoolExhausted())
    {
        CreateTimer(0.1, Timer_KickLateBot, GetClientUserId(bot));
        return;
    }

    g_bIsZombie[bot]   = true;
    g_iZombieType[bot] = view_as<int>(Wave_GetNextZombieType());

    if (GetClientTeam(bot) != CS_TEAM_T)
        CS_SwitchTeam(bot, CS_TEAM_T);

    SDKHook(bot, SDKHook_WeaponCanUse,      Hook_ZombieWeaponCanUse);
    SDKHook(bot, SDKHook_OnTakeDamageAlive, Hook_ZombieDamage);

    CreateTimer(0.5, Timer_InitialSpawnBot, GetClientUserId(bot));
}

public Action Timer_ApplyBotQuota(Handle timer)
{
    if (g_iTargetQuota <= 0) return Plugin_Handled;
    char cmd[32];
    FormatEx(cmd, sizeof(cmd), "bot_quota %d", g_iTargetQuota);
    ServerCommand(cmd);
    return Plugin_Handled;
}

public Action Timer_InitialSpawnBot(Handle timer, any userid)
{
    int bot = GetClientOfUserId(userid);
    if (!bot || !IsClientInGame(bot) || !IsFakeClient(bot)) return Plugin_Handled;
    if (!g_bIsZombie[bot]) return Plugin_Handled;

    if (!IsPlayerAlive(bot))
    {
        if (GetClientTeam(bot) != CS_TEAM_T)
            CS_SwitchTeam(bot, CS_TEAM_T);
        CS_RespawnPlayer(bot);
    }
    return Plugin_Handled;
}

public Action Hook_ZombieWeaponCanUse(int bot, int weapon)
{
    if (!g_bIsZombie[bot]) return Plugin_Continue;
    char classname[64];
    GetEntityClassname(weapon, classname, sizeof(classname));
    return StrEqual(classname, "weapon_knife") ? Plugin_Continue : Plugin_Handled;
}

void Zombie_OnBotSpawned(int bot)
{
    if (!g_bIsZombie[bot])
    {
        g_bIsZombie[bot]   = true;
        g_iZombieType[bot] = view_as<int>(Wave_GetNextZombieType());
    }

    if (GetClientTeam(bot) != CS_TEAM_T)
        CS_SwitchTeam(bot, CS_TEAM_T);

    if (Wave_IsBossWave())
    {
        Zombie_ApplyBossStats(bot);
    }
    else
    {
        g_iZombieType[bot] = view_as<int>(Wave_GetNextZombieType());
        ZombieType type = view_as<ZombieType>(g_iZombieType[bot]);
        Zombie_ApplyStats(bot, type);
    }

    g_fZombieSpawnEnd[bot] = GetGameTime() + ZOMBIE_SPAWN_PROTECT;

    Wave_OnZombieSpawned();

    CreateTimer(0.0, Timer_StripSpawnWeapon, GetClientUserId(bot));

    float pos[3], ang[3];
    if (Zombie_GetSpawnPoint(pos, ang))
        TeleportEntity(bot, pos, ang, NULL_VECTOR);
}

public Action Timer_StripSpawnWeapon(Handle timer, any userid)
{
    int bot = GetClientOfUserId(userid);
    if (!bot || !IsClientInGame(bot) || !IsPlayerAlive(bot)) return Plugin_Handled;

    int pistol = GetPlayerWeaponSlot(bot, 1);
    if (pistol != -1)
    {
        RemovePlayerItem(bot, pistol);
        RemoveEdict(pistol);
    }
    return Plugin_Handled;
}

void Zombie_GetModel(ZombieType type, bool isBoss, char[] out, int maxlen)
{
    if (isBoss) { strcopy(out, maxlen, g_sModelBoss); return; }
    switch (type)
    {
        case ZOMBIE_RUNNER:    strcopy(out, maxlen, g_sPoolRunner [GetRandomInt(0, POOL_RUNNER_COUNT-1)]);
        case ZOMBIE_TANK:      strcopy(out, maxlen, g_sModelTank);
        case ZOMBIE_EXPLODER:  strcopy(out, maxlen, g_sPoolNecro  [GetRandomInt(0, POOL_NECRO_COUNT-1)]);
        case ZOMBIE_BUFFER:    strcopy(out, maxlen, g_sModelBuffer);
        case ZOMBIE_GHOST:     strcopy(out, maxlen, g_sModelGhost);
        case ZOMBIE_SCREAMER:  strcopy(out, maxlen, g_sModelScreamer);
        case ZOMBIE_BERSERKER: strcopy(out, maxlen, g_sPoolNecro  [GetRandomInt(0, POOL_NECRO_COUNT-1)]);
        case ZOMBIE_ARMORED:   strcopy(out, maxlen, g_sModelArmored);
        default:               strcopy(out, maxlen, g_sPoolClassic[GetRandomInt(0, POOL_CLASSIC_COUNT-1)]);
    }
}

void Zombie_PrecacheModels()
{
    for (int i = 0; i < POOL_CLASSIC_COUNT; i++)
    {
        PrecacheModel(g_sPoolClassic[i], true);
        AddFileToDownloadsTable(g_sPoolClassic[i]);
    }
    for (int i = 0; i < POOL_RUNNER_COUNT; i++)
    {
        PrecacheModel(g_sPoolRunner[i], true);
        AddFileToDownloadsTable(g_sPoolRunner[i]);
    }
    for (int i = 0; i < POOL_NECRO_COUNT; i++)
    {
        PrecacheModel(g_sPoolNecro[i], true);
        AddFileToDownloadsTable(g_sPoolNecro[i]);
    }
    PrecacheModel(g_sModelTank,     true); AddFileToDownloadsTable(g_sModelTank);
    PrecacheModel(g_sModelBuffer,   true); AddFileToDownloadsTable(g_sModelBuffer);
    PrecacheModel(g_sModelGhost,    true); AddFileToDownloadsTable(g_sModelGhost);
    PrecacheModel(g_sModelScreamer, true); AddFileToDownloadsTable(g_sModelScreamer);
    PrecacheModel(g_sModelArmored,  true); AddFileToDownloadsTable(g_sModelArmored);
    PrecacheModel(g_sModelBoss,     true); AddFileToDownloadsTable(g_sModelBoss);

    for (int i = 0; i < AMBIENT_IDLE_COUNT; i++)
    {
        PrecacheSound(g_sAmbientIdle[i], true);
        char dl[PLATFORM_MAX_PATH];
        FormatEx(dl, sizeof(dl), "sound/%s", g_sAmbientIdle[i]);
        AddFileToDownloadsTable(dl);
    }
    for (int i = 0; i < AMBIENT_POISON_COUNT; i++)
    {
        PrecacheSound(g_sAmbientPoison[i], true);
        char dl[PLATFORM_MAX_PATH];
        FormatEx(dl, sizeof(dl), "sound/%s", g_sAmbientPoison[i]);
        AddFileToDownloadsTable(dl);
    }
    PrecacheSound(AMBIENT_BOSS, true);
    AddFileToDownloadsTable("sound/outbreak/ambient/tanker_yell_2.wav");
}

void Zombie_ApplyStats(int bot, ZombieType type)
{
    float difficulty = Wave_GetDifficulty();
    int   idx  = view_as<int>(type);
    int   hp   = RoundToFloor(float(g_iZombieHP[idx]) * difficulty);

    g_iZombieMaxHP[bot] = hp;
    SetEntityHealth(bot, hp);
    SetEntPropFloat(bot, Prop_Send, "m_flLaggedMovementValue",
                    g_fZombieSpeed[idx] / 250.0);
    char model[PLATFORM_MAX_PATH];
    Zombie_GetModel(type, false, model, sizeof(model));
    SetEntityModel(bot, model);

    if (type == ZOMBIE_GHOST)
    {
        SetEntityRenderMode (bot, RENDER_TRANSALPHA);
        SetEntityRenderColor(bot, g_iZombieColor[idx][0], g_iZombieColor[idx][1],
                                  g_iZombieColor[idx][2], 15);
    }
    else
    {
        SetEntityRenderMode (bot, RENDER_TRANSCOLOR);
        SetEntityRenderColor(bot, g_iZombieColor[idx][0], g_iZombieColor[idx][1],
                                  g_iZombieColor[idx][2], 255);
    }
}

static void DrawZombieSpawnRing(int bot)
{
    if (g_iBeamSprite <= 0) return;
    float pos[3];
    GetEntPropVector(bot, Prop_Send, "m_vecOrigin", pos);
    pos[2] += 15.0;
    int color[4] = {255, 160, 0, 220};
    TE_SetupBeamRingPoint(pos, 30.0, 46.0, g_iBeamSprite, g_iBeamSprite,
        0, 30, 0.5, 5.0, 0.0, color, 0, 0);
    TE_SendToAll();
    TE_SetupBeamRingPoint(pos, 46.0, 62.0, g_iBeamSprite, g_iBeamSprite,
        0, 30, 0.5, 4.0, 0.0, color, 0, 0);
    TE_SendToAll();
}

public Action Timer_ZombieSpecialTick(Handle timer)
{
    float now = GetGameTime();

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i)) continue;

        if (g_bIsZombie[i] && !g_bIsBoss[i])
        {
            if (g_fZombieSpawnEnd[i] > 0.0 && now < g_fZombieSpawnEnd[i])
            {
                SetEntityRenderMode(i, RENDER_TRANSCOLOR);
                SetEntityRenderColor(i, 255, 160, 0, 255);
                DrawZombieSpawnRing(i);
            }
            else if (g_fZombieSpawnEnd[i] > 0.0)
            {
                g_fZombieSpawnEnd[i] = 0.0;
                ZombieType ztype = view_as<ZombieType>(g_iZombieType[i]);
                int idx = view_as<int>(ztype);
                SetEntityRenderMode(i, RENDER_TRANSCOLOR);
                SetEntityRenderColor(i, g_iZombieColor[idx][0], g_iZombieColor[idx][1],
                                        g_iZombieColor[idx][2], 255);
            }
        }

        if (!g_bIsZombie[i] && g_fSlowEndTime[i] > 0.0 && now > g_fSlowEndTime[i])
        {
            g_fSlowEndTime[i] = 0.0;
            SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue", 1.0);
        }

        if (!g_bIsZombie[i]) continue;

        switch (view_as<ZombieType>(g_iZombieType[i]))
        {
            case ZOMBIE_GHOST:     Zombie_GhostTick(i);
            case ZOMBIE_SCREAMER:  Zombie_ScreamerTick(i, now);
            case ZOMBIE_BERSERKER: Zombie_BerserkerTick(i);
        }
    }
    return Plugin_Continue;
}

void Zombie_GhostTick(int ghost)
{
    float gPos[3];
    GetEntPropVector(ghost, Prop_Send, "m_vecOrigin", gPos);

    float minDist = 99999.0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || g_bIsZombie[i]) continue;
        float pPos[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", pPos);
        float d = GetVectorDistance(gPos, pPos);
        if (d < minDist) minDist = d;
    }

    int alpha;
    if      (minDist < 120.0) alpha = 230;
    else if (minDist < 380.0) alpha = RoundToFloor(230.0 - (minDist - 120.0) / 260.0 * 210.0);
    else                      alpha = 20;

    SetEntityRenderColor(ghost,
        g_iZombieColor[view_as<int>(ZOMBIE_GHOST)][0],
        g_iZombieColor[view_as<int>(ZOMBIE_GHOST)][1],
        g_iZombieColor[view_as<int>(ZOMBIE_GHOST)][2],
        alpha);
}

void Zombie_ScreamerTick(int screamer, float now)
{
    float sPos[3];
    GetEntPropVector(screamer, Prop_Send, "m_vecOrigin", sPos);

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || g_bIsZombie[i]) continue;
        float pPos[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", pPos);

        if (GetVectorDistance(sPos, pPos) <= 260.0)
        {
            if (g_fSlowEndTime[i] <= now)
                SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue", 0.60);
            g_fSlowEndTime[i] = now + 2.0;
        }
    }
}

void Zombie_BerserkerTick(int zerker)
{
    int   hp    = GetClientHealth(zerker);
    int   idx   = view_as<int>(ZOMBIE_BERSERKER);
    float maxHp = float(g_iZombieHP[idx]) * Wave_GetDifficulty();
    float ratio = float(hp) / maxHp;

    float baseSpeed = g_fZombieSpeed[idx];
    float speed;
    if      (ratio > 0.75) speed = baseSpeed;
    else if (ratio > 0.50) speed = baseSpeed * 1.25;
    else if (ratio > 0.25) speed = baseSpeed * 1.55;
    else                   speed = baseSpeed * 1.85;

    SetEntPropFloat(zerker, Prop_Send, "m_flLaggedMovementValue", speed / 250.0);
}

public Action Hook_ZombieDamage(int victim, int &attacker, int &inflictor,
                                 float &damage, int &damagetype)
{
    if (!g_bIsZombie[victim]) return Plugin_Continue;

    if (GetGameTime() < g_fZombieSpawnEnd[victim]) return Plugin_Handled;

    if (g_bInstaKill)
    {
        damage = float(GetClientHealth(victim)) + 100.0;
        return Plugin_Changed;
    }

    if (view_as<ZombieType>(g_iZombieType[victim]) == ZOMBIE_ARMORED)
    {
        damage *= 0.50;
        return Plugin_Changed;
    }

    return Plugin_Continue;
}

void Zombie_ApplyBossStats(int bot)
{
    bool firstBoss = !g_bBossSpawnedThisWave;

    g_bIsBoss[bot]         = true;
    g_bBossSpawnedThisWave = true;

    static const int BOSS_HP = 13000;
    g_iZombieMaxHP[bot] = BOSS_HP;
    if (g_iBossClient == 0) g_iBossClient = bot;
    g_iBossMaxHP = BOSS_HP;

    SetEntityHealth(bot, BOSS_HP);
    SetEntPropFloat(bot, Prop_Send, "m_flLaggedMovementValue", 0.68);

    SetEntityModel(bot, g_sModelBoss);
    SetEntityRenderMode (bot, RENDER_TRANSALPHA);
    SetEntityRenderColor(bot, 255, 200, 50, 255);

    if (firstBoss)
    {
        PrintToChatAll("%s \x02☠☠ 2 CHIMERA BOSS ☠☠\x01  \x05%d HP\x01 chacun  —  Kill = \x04+%d¢\x01 !",
            PLUGIN_TAG, BOSS_HP, BOSS_REWARD_BASE);
        EmitSoundToAll("outbreak/ambient/tanker_yell_2.wav");
    }
}

void Zombie_OnDeath(int bot)
{
    if (!g_bIsZombie[bot]) return;

    bool isBoss = g_bIsBoss[bot];

    if (isBoss)
    {
        g_bIsBoss[bot] = false;

        for (int i = 1; i <= MaxClients; i++)
        {
            if (!IsClientInGame(i) || IsFakeClient(i) || !IsPlayerAlive(i)) continue;
            if (Zombie_IsZombie(i) || Revive_IsDowned(i)) continue;
            Economy_AddCredits(i, BOSS_REWARD_BASE);
        }

        g_iBossClient = 0;
        for (int i = 1; i <= MaxClients; i++)
        {
            if (g_bIsBoss[i] && IsClientInGame(i) && IsPlayerAlive(i))
            {
                g_iBossClient = i;
                break;
            }
        }

        if (g_iBossClient == 0)
        {
            g_iBossMaxHP = 0;
            PrintToChatAll("%s \x04☠☠ LES 2 CHIMERAS ELIMINÉS !\x01  \x04+%d¢\x01 pour tous !",
                PLUGIN_TAG, BOSS_REWARD_BASE);
            Classes_OnBossKill();
        }
        else
        {
            PrintToChatAll("%s \x04☠ CHIMERA ELIMINE !\x01  \x04+%d¢\x01  — \x021 boss restant !\x01",
                PLUGIN_TAG, BOSS_REWARD_BASE);
        }
    }

    ZombieType type = view_as<ZombieType>(g_iZombieType[bot]);

    if (type == ZOMBIE_EXPLODER)
        Zombie_Explode(bot);

    bool shouldRespawn = Wave_OnZombieDead();

    if (shouldRespawn && !isBoss)
    {
        CreateTimer(SPAWN_INTERVAL, Timer_RespawnBot, GetClientUserId(bot));
    }
    else
    {
        g_bIsZombie[bot]   = false;
        g_iZombieType[bot] = 0;
        SDKUnhook(bot, SDKHook_WeaponCanUse,      Hook_ZombieWeaponCanUse);
        SDKUnhook(bot, SDKHook_OnTakeDamageAlive, Hook_ZombieDamage);
        CreateTimer(0.1, Timer_KickLateBot, GetClientUserId(bot));
    }
}

public Action Timer_RespawnBot(Handle timer, any userid)
{
    int bot = GetClientOfUserId(userid);
    if (!bot || !IsClientInGame(bot) || !IsFakeClient(bot)) return Plugin_Handled;
    if (!g_bIsZombie[bot]) return Plugin_Handled;

    if (Wave_IsPoolExhausted())
    {
        g_bIsZombie[bot]   = false;
        g_iZombieType[bot] = 0;
        KickClient(bot);
        return Plugin_Handled;
    }

    if (GetClientTeam(bot) != CS_TEAM_T)
        CS_SwitchTeam(bot, CS_TEAM_T);
    CS_RespawnPlayer(bot);
    return Plugin_Handled;
}

public Action Timer_KickLateBot(Handle timer, any userid)
{
    int bot = GetClientOfUserId(userid);
    if (bot && IsClientInGame(bot) && IsFakeClient(bot))
        KickClient(bot);
    return Plugin_Handled;
}

void Zombie_KickAll()
{
    if (g_hSpecialTick  != null) { delete g_hSpecialTick;  g_hSpecialTick  = null; }
    if (g_hAmbientTick  != null) { delete g_hAmbientTick;  g_hAmbientTick  = null; }

    g_iBossClient = 0;
    g_iBossMaxHP  = 0;

    ServerCommand("bot_quota 0");
    ServerCommand("bot_kick");

    for (int i = 1; i <= MaxClients; i++)
    {
        g_bIsZombie[i]   = false;
        g_iZombieType[i] = 0;
    }
}

bool Zombie_GetSpawnPoint(float pos[3], float ang[3])
{
    int spawns[64];
    int count = 0, ent = -1;
    while ((ent = FindEntityByClassname(ent, "info_player_terrorist")) != -1)
        if (count < 64) spawns[count++] = ent;
    if (count == 0) return false;
    int chosen = spawns[GetRandomInt(0, count - 1)];
    GetEntPropVector(chosen, Prop_Send, "m_vecOrigin", pos);
    GetEntPropVector(chosen, Prop_Send, "m_angRotation", ang);
    return true;
}

void Zombie_Explode(int bot)
{
    float pos[3];
    GetEntPropVector(bot, Prop_Send, "m_vecOrigin", pos);
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || g_bIsZombie[i]) continue;
        float playerPos[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", playerPos);
        if (GetVectorDistance(pos, playerPos) <= 200.0)
            SDKHooks_TakeDamage(i, bot, bot,
                float(RoundToFloor(60.0 * Wave_GetDifficulty())), DMG_BLAST);
    }
    int exp = CreateEntityByName("env_explosion");
    if (exp != -1)
    {
        SetEntProp(exp, Prop_Send, "m_nMagnitude", 50);
        DispatchSpawn(exp);
        TeleportEntity(exp, pos, NULL_VECTOR, NULL_VECTOR);
        AcceptEntityInput(exp, "Explode");
        RemoveEdict(exp);
    }
}

void Zombie_BufferAura(int bot)
{
    if (!g_bIsZombie[bot] || !IsPlayerAlive(bot)) return;
    float pos[3];
    GetEntPropVector(bot, Prop_Send, "m_vecOrigin", pos);
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !g_bIsZombie[i] || i == bot) continue;
        float zPos[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", zPos);
        if (GetVectorDistance(pos, zPos) <= 300.0)
            SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue",
                            g_fZombieSpeed[g_iZombieType[i]] / 250.0 * 1.2);
    }
}

bool       Zombie_IsZombie(int client)    { return g_bIsZombie[client]; }
bool       Zombie_IsBossZombie(int client){ return g_bIsBoss[client]; }
ZombieType Zombie_GetType(int client)    { return view_as<ZombieType>(g_iZombieType[client]); }
int        Zombie_GetMaxHP(int client)   { return g_iZombieMaxHP[client]; }
int        Zombie_GetBossClient()       { return g_iBossClient; }
int        Zombie_GetBossMaxHP()        { return g_iBossMaxHP; }

public Action Timer_ZombieAmbient(Handle timer)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !g_bIsZombie[i]) continue;

        if (GetRandomInt(1, 100) > 10) continue;

        char snd[PLATFORM_MAX_PATH];
        ZombieType ztype = view_as<ZombieType>(g_iZombieType[i]);

        if (g_bIsBoss[i])
        {
            FormatEx(snd, sizeof(snd), AMBIENT_BOSS);
        }
        else if (ztype == ZOMBIE_GHOST || ztype == ZOMBIE_SCREAMER)
        {
            int idx = GetRandomInt(0, AMBIENT_POISON_COUNT - 1);
            FormatEx(snd, sizeof(snd), "%s", g_sAmbientPoison[idx]);
        }
        else
        {
            int idx = GetRandomInt(0, AMBIENT_IDLE_COUNT - 1);
            FormatEx(snd, sizeof(snd), "%s", g_sAmbientIdle[idx]);
        }

        EmitSoundToAll(snd, i, SNDCHAN_VOICE, SNDLEVEL_NORMAL);
    }
    return Plugin_Continue;
}

void Zombie_ResetClient(int client)
{
    g_bIsZombie       [client] = false;
    g_bIsBoss         [client] = false;
    g_iZombieType     [client] = 0;
    g_iZombieMaxHP    [client] = 0;
    g_fSlowEndTime    [client] = 0.0;
    g_fZombieSpawnEnd [client] = 0.0;
    SDKUnhook(client, SDKHook_WeaponCanUse,      Hook_ZombieWeaponCanUse);
    SDKUnhook(client, SDKHook_OnTakeDamageAlive, Hook_ZombieDamage);
}

void Zombie_QueueReset()
{
    if (g_hSpecialTick != null) { delete g_hSpecialTick; g_hSpecialTick = null; }
    if (g_hAmbientTick != null) { delete g_hAmbientTick; g_hAmbientTick = null; }
    ServerCommand("bot_quota 0");
    ServerCommand("bot_kick");
}
