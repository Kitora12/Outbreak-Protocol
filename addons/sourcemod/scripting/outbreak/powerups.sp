
#if !defined _outbreak_included
    #include <outbreak>
#endif

#define MAX_POWERUPS  16

enum PowerUpType
{
    POWERUP_DOUBLE_POINTS = 0,
    POWERUP_INSTA_KILL    = 1,
    POWERUP_MAX_AMMO      = 2,
    POWERUP_NUKE          = 3
}

static int   g_iPUEntRef [MAX_POWERUPS];
static int   g_iPUType   [MAX_POWERUPS];
static float g_fPUBase   [MAX_POWERUPS][3];
static float g_fPUPhase  [MAX_POWERUPS];
static float g_fPUYaw    [MAX_POWERUPS];
static int   g_iPUCount = 0;

static Handle g_hDoubleTimer = null;
static Handle g_hInstaTimer  = null;
static Handle g_hPUTick      = null;

#define PU_SPRITE "sprites/glow01.vmt"

static float g_fPUScale[4] = { 1.8, 1.8, 1.8, 2.2 };

static int g_iPUColor[4][3] = {
    {255, 215,   0},
    {255,  40,  40},
    { 40, 160, 255},
    {255, 120,   0}
};

static char g_sPULabel[4][] = {
    "★ DOUBLE POINTS ★",
    "☠ INSTA-KILL ☠",
    "◉ MAX AMMO ◉",
    "★ NUKE ★"
};

static int g_iPUTickCount = 0;

void PowerUp_Precache()
{
    PrecacheModel(PU_SPRITE, false);

    PrecacheSound("outbreak/doublepoints.mp3", false);
    PrecacheSound("outbreak/mortinsta.mp3",    false);
    PrecacheSound("outbreak/maxmun.mp3",       false);
    PrecacheSound("outbreak/kaboom.mp3",       false);
}

static void PU_DrawRing(const float pos[3], int type, float life, float r1, float r2)
{
    if (g_iBeamSprite <= 0) return;

    float ringPos[3];
    ringPos[0] = pos[0];
    ringPos[1] = pos[1];
    ringPos[2] = pos[2] - 15.0;

    int col[4];
    col[0] = g_iPUColor[type][0];
    col[1] = g_iPUColor[type][1];
    col[2] = g_iPUColor[type][2];
    col[3] = 200;

    TE_SetupBeamRingPoint(ringPos, r1, r2,
        g_iBeamSprite, g_iBeamSprite,
        0, 30, life, 5.0, 0.0, col, 0, 0);
    TE_SendToAll();
}

void PowerUp_StartTick()
{
    if (g_hPUTick != null) delete g_hPUTick;
    g_hPUTick = CreateTimer(0.1, Timer_PUTick, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void PowerUp_StopTick()
{
    if (g_hPUTick != null) { delete g_hPUTick; g_hPUTick = null; }
}

public Action Timer_PUTick(Handle timer)
{
    if (g_iPUCount == 0) { g_iPUTickCount = 0; return Plugin_Continue; }

    float t = GetGameTime();
    g_iPUTickCount++;
    bool doPulse = (g_iPUTickCount % 10 == 0);

    for (int s = 0; s < g_iPUCount; s++)
    {
        int ent = EntRefToEntIndex(g_iPUEntRef[s]);
        if (ent == INVALID_ENT_REFERENCE || !IsValidEdict(ent))
        {
            PU_RemoveSlot(s);
            s--;
            continue;
        }

        float pos[3];
        pos[0] = g_fPUBase[s][0];
        pos[1] = g_fPUBase[s][1];
        pos[2] = g_fPUBase[s][2] + Sine(t * 2.5 + g_fPUPhase[s]) * 14.0;

        g_fPUYaw[s] += 4.0;
        if (g_fPUYaw[s] >= 360.0) g_fPUYaw[s] -= 360.0;
        float ang[3];
        ang[0] = 0.0; ang[1] = g_fPUYaw[s]; ang[2] = 0.0;

        TeleportEntity(ent, pos, ang, NULL_VECTOR);

        if (doPulse)
            PU_DrawRing(pos, g_iPUType[s], 1.1, 10.0, 55.0);

        for (int i = 1; i <= MaxClients; i++)
        {
            if (!IsClientInGame(i) || !IsPlayerAlive(i) || Zombie_IsZombie(i)) continue;

            float pPos[3];
            GetEntPropVector(i, Prop_Send, "m_vecOrigin", pPos);
            float dx = g_fPUBase[s][0] - pPos[0];
            float dy = g_fPUBase[s][1] - pPos[1];
            if (SquareRoot(dx*dx + dy*dy) > POWERUP_RADIUS) continue;

            PU_Activate(view_as<PowerUpType>(g_iPUType[s]), i);
            PU_RemoveSlot(s);
            s--;
            break;
        }
    }

    return Plugin_Continue;
}

static void PU_SpawnEntity(int type, const float origin[3])
{
    if (g_iPUCount >= MAX_POWERUPS) return;
    int slot = g_iPUCount++;

    float spawnPos[3];
    spawnPos[0] = origin[0];
    spawnPos[1] = origin[1];
    spawnPos[2] = origin[2] + 30.0;

    int ent = CreateEntityByName("env_sprite");
    if (ent == -1) { g_iPUCount--; return; }

    char colStr[32], scaleStr[16];
    FormatEx(colStr,   sizeof(colStr),   "%d %d %d",
        g_iPUColor[type][0], g_iPUColor[type][1], g_iPUColor[type][2]);
    FormatEx(scaleStr, sizeof(scaleStr), "%.2f", g_fPUScale[type]);

    DispatchKeyValue(ent, "model",       PU_SPRITE);
    DispatchKeyValue(ent, "rendercolor", colStr);
    DispatchKeyValue(ent, "renderamt",   "220");
    DispatchKeyValue(ent, "rendermode",  "5");
    DispatchKeyValue(ent, "scale",       scaleStr);
    DispatchKeyValue(ent, "spawnflags",  "1");
    DispatchSpawn(ent);
    TeleportEntity(ent, spawnPos, NULL_VECTOR, NULL_VECTOR);

    g_iPUEntRef [slot]    = EntIndexToEntRef(ent);
    g_iPUType   [slot]    = type;
    g_fPUBase   [slot][0] = spawnPos[0];
    g_fPUBase   [slot][1] = spawnPos[1];
    g_fPUBase   [slot][2] = spawnPos[2];
    g_fPUPhase  [slot]    = float(GetRandomInt(0, 628)) / 100.0;
    g_fPUYaw    [slot]    = float(GetRandomInt(0, 359));

    PU_DrawRing(spawnPos, type, 0.7,  10.0,  50.0);
    PU_DrawRing(spawnPos, type, 0.9,  10.0,  80.0);
    PU_DrawRing(spawnPos, type, 1.2,  10.0, 110.0);
}

void PowerUp_SpawnAt(float pos[3], int type)
{
    if (type < 0 || type > 3) type = GetRandomInt(0, 3);
    PU_SpawnEntity(type, pos);
}

void PowerUp_TryDrop(float pos[3])
{
    if (GetRandomInt(1, 100) > POWERUP_DROP_CHANCE) return;
    if (g_iPUCount >= MAX_POWERUPS) return;
    PU_SpawnEntity(GetRandomInt(0, 3), pos);
}

void PU_Activate(PowerUpType type, int picker)
{
    int idx = view_as<int>(type);
    PrintToChatAll("%s \x04%s\x01 ramassé par \x05%N\x01 !",
                   PLUGIN_TAG, g_sPULabel[idx], picker);

    switch (type)
    {
        case POWERUP_DOUBLE_POINTS:
        {
            g_bDoublePoints = true;
            if (g_hDoubleTimer != null) delete g_hDoubleTimer;
            g_hDoubleTimer = CreateTimer(POWERUP_DURATION, Timer_EndDouble);
            EmitSoundToAll("outbreak/doublepoints.mp3");
            PrintToChatAll("%s \x04Crédits ×2\x01 pendant \x05%.0fs\x01 !",
                           PLUGIN_TAG, POWERUP_DURATION);
        }
        case POWERUP_INSTA_KILL:
        {
            g_bInstaKill = true;
            if (g_hInstaTimer != null) delete g_hInstaTimer;
            g_hInstaTimer = CreateTimer(POWERUP_DURATION, Timer_EndInsta);
            EmitSoundToAll("outbreak/mortinsta.mp3");
            PrintToChatAll("%s \x021 coup = mort\x01 pendant \x05%.0fs\x01 !",
                           PLUGIN_TAG, POWERUP_DURATION);
        }
        case POWERUP_MAX_AMMO:
        {
            for (int i = 1; i <= MaxClients; i++)
            {
                if (!IsClientInGame(i) || !IsPlayerAlive(i) || Zombie_IsZombie(i)) continue;
                int wpn = GetEntPropEnt(i, Prop_Send, "m_hActiveWeapon");
                if (wpn != -1)
                {
                    SetEntProp(wpn, Prop_Send, "m_iClip1", 999);
                    SetEntProp(wpn, Prop_Send, "m_iClip2", 999);
                }
                for (int j = 1; j <= 12; j++)
                    SetEntProp(i, Prop_Send, "m_iAmmo", 250, _, j);
            }
            EmitSoundToAll("outbreak/maxmun.mp3");
            PrintToChatAll("%s \x04Tout le monde est rechargé !\x01", PLUGIN_TAG);
        }
        case POWERUP_NUKE:
        {
            int nuked = 0;
            for (int i = 1; i <= MaxClients; i++)
            {
                if (!IsClientInGame(i) || !IsPlayerAlive(i) || !Zombie_IsZombie(i)) continue;
                ForcePlayerSuicide(i);
                nuked++;
            }
            for (int i = 1; i <= MaxClients; i++)
            {
                if (!IsClientInGame(i) || !IsPlayerAlive(i) || Zombie_IsZombie(i)) continue;
                Economy_AddCredits(i, POWERUP_NUKE_REWARD);
            }
            EmitSoundToAll("outbreak/kaboom.mp3");
            PrintToChatAll("%s \x02NUKE\x01 — \x05%d zombies\x01 éliminés ! \x04+%d¢\x01 pour les survivants !",
                           PLUGIN_TAG, nuked, POWERUP_NUKE_REWARD);
        }
    }
}

public Action Timer_EndDouble(Handle timer)
{
    g_bDoublePoints = false;
    g_hDoubleTimer  = null;
    PrintToChatAll("%s \x01Double Points terminé.", PLUGIN_TAG);
    return Plugin_Handled;
}

public Action Timer_EndInsta(Handle timer)
{
    g_bInstaKill  = false;
    g_hInstaTimer = null;
    PrintToChatAll("%s \x01Insta-Kill terminé.", PLUGIN_TAG);
    return Plugin_Handled;
}

void PU_RemoveSlot(int s)
{
    int ent = EntRefToEntIndex(g_iPUEntRef[s]);
    if (ent != INVALID_ENT_REFERENCE && IsValidEdict(ent))
        RemoveEdict(ent);

    for (int i = s; i < g_iPUCount - 1; i++)
    {
        g_iPUEntRef [i]    = g_iPUEntRef [i + 1];
        g_iPUType   [i]    = g_iPUType   [i + 1];
        g_fPUBase   [i][0] = g_fPUBase   [i + 1][0];
        g_fPUBase   [i][1] = g_fPUBase   [i + 1][1];
        g_fPUBase   [i][2] = g_fPUBase   [i + 1][2];
        g_fPUPhase  [i]    = g_fPUPhase  [i + 1];
        g_fPUYaw    [i]    = g_fPUYaw    [i + 1];
    }
    g_iPUCount--;
}

void PowerUp_Reset()
{
    for (int i = 0; i < g_iPUCount; i++)
    {
        int ent = EntRefToEntIndex(g_iPUEntRef[i]);
        if (ent != INVALID_ENT_REFERENCE && IsValidEdict(ent))
            RemoveEdict(ent);
    }
    g_iPUCount    = 0;
    g_iPUTickCount = 0;

    g_bDoublePoints = false;
    g_bInstaKill    = false;

    if (g_hDoubleTimer != null) { delete g_hDoubleTimer; g_hDoubleTimer = null; }
    if (g_hInstaTimer  != null) { delete g_hInstaTimer;  g_hInstaTimer  = null; }

    PowerUp_StopTick();
}
