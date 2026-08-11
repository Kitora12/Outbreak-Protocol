
#if !defined _outbreak_included
    #include <outbreak>
#endif

static int g_iMaxAliveSolo[] = {
     0,
    21,
    26,
    32,
    38,
     0,
    44,
    50,
    56,
    62,
     0,
    70,
    78,
    86,
    94,
     0,
   100,
   106,
   112,
   118,
     0,
};
#define ALIVE_TABLE_SIZE 21

static float g_fPlayerMult[] = { 1.0, 1.0, 1.5, 2.0, 2.5, 3.0 };

static int    g_iCurrentWave     = 0;
static int    g_iZombiesPool     = 0;
static int    g_iZombiesKilled   = 0;
static int    g_iZombiesAlive    = 0;
static bool   g_bPoolExhausted   = false;
static bool   g_bWaveEnded       = false;
static float  g_fDifficultyMult  = 1.0;
static Handle g_hBufferTimer     = null;
static int    g_iNextWave        = 0;

bool Wave_IsBossWave()   { return g_iCurrentWave > 0 && g_iCurrentWave % 5 == 0; }

int Wave_GetPool(int wave)
{
    if (wave < 1) wave = 1;

    int players = Wave_CountHumans();
    if (players < 1) players = 1;
    if (players > 5) players = 5;

    if (wave % 5 == 0)
        return 2;

    int base;
    if      (wave == 1) base = 150;
    else if (wave == 2) base = 200;
    else if (wave == 3) base = 260;
    else if (wave == 4) base = 330;
    else
    {
        int tier       = wave / 5;
        int posInGroup = (wave % 5) - 1;
        int groupBase  = 300 + (tier - 1) * 200;
        int groupInc   = 80  + (tier - 1) * 20;
        base = groupBase + posInGroup * groupInc;
    }

    return RoundToFloor(float(base) * g_fPlayerMult[players]);
}

int   Wave_GetCurrent()      { return g_iCurrentWave; }
int   Wave_GetRemaining()    { int r = g_iZombiesPool - g_iZombiesKilled; return r > 0 ? r : 0; }
bool  Wave_IsPoolExhausted() { return g_bPoolExhausted; }
float Wave_GetDifficulty()   { return g_fDifficultyMult; }

void Wave_Start(int wave)
{
    for (int j = 1; j <= MaxClients; j++)
    {
        if (!IsClientInGame(j) || IsFakeClient(j) || !g_bJoiningMidGame[j]) continue;
        g_bJoiningMidGame[j] = false;
        if (GetClientTeam(j) != CS_TEAM_CT) ChangeClientTeam(j, CS_TEAM_CT);
        CS_RespawnPlayer(j);
        Economy_AddCredits(j, 200);
        PrintToChat(j, "%s \x04Bienvenue !\x01  Tu rejoins à la vague \x04%d\x01 avec \x05200¢\x01 de départ.",
                    PLUGIN_TAG, wave);
    }

    g_iCurrentWave   = wave;
    g_fDifficultyMult = 1.0 + (float(wave - 1) * 0.25);
    g_iZombiesKilled = 0;
    g_iZombiesAlive  = 0;
    g_iZombiesPool   = Wave_GetPool(wave);
    g_bPoolExhausted = false;
    g_bWaveEnded     = false;

    Classes_OnWaveStart();
    HUD_WaveAnnounce(wave);
    EmitSoundToAll("outbreak/wave_start.mp3");

    if (wave % 5 == 0)
        PrintToChatAll("%s \x02☠ BOSS WAVE %d ☠\x01  Boss + \x05%d zombies\x01 — tuez \x02TOUT\x01 !",
                       PLUGIN_TAG, wave, g_iZombiesPool - 1);
    else
        PrintToChatAll("%s \x04★ WAVE %d ★\x01  Tuez \x05%d zombies\x01 !",
                       PLUGIN_TAG, wave, g_iZombiesPool);

    Zombie_BeginWave(Wave_GetMaxAlive());

    if (g_hBufferTimer != null) { delete g_hBufferTimer; g_hBufferTimer = null; }
    if (wave >= 11)
        g_hBufferTimer = CreateTimer(2.0, Timer_BufferAura, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void Wave_End()
{
    if (g_bWaveEnded) return;
    g_bWaveEnded = true;

    Zombie_KickAll();

    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && IsPlayerAlive(i) && !Zombie_IsZombie(i))
            Economy_RewardWaveSurvive(i);

    EmitSoundToAll("outbreak/wave_end.mp3");
    HUD_WaveEndAnnounce();
    Stats_ShowWaveEnd(g_iCurrentWave);
    Revive_ReviveAll();
    Shop_OpenAll();

    g_iNextWave = g_iCurrentWave + 1;

    PrintToChatAll("%s \x04★ Wave %d terminée ! ★\x01  Wave \x04%d\x01 dans \x05%.0fs\x01 — Shop ouvert !",
                   PLUGIN_TAG, g_iCurrentWave, g_iNextWave, PREP_TIME);

    CS_TerminateRound(PREP_TIME, CSRoundEnd_CTWin);
}

bool Wave_OnZombieDead()
{
    g_iZombiesAlive--;
    if (g_iZombiesAlive < 0) g_iZombiesAlive = 0;
    g_iZombiesKilled++;

    if (g_iZombiesKilled < g_iZombiesPool)
        return true;

    g_bPoolExhausted = true;
    Wave_End();
    return false;
}

void Wave_OnZombieSpawned()
{
    g_iZombiesAlive++;
}

int Wave_GetMaxAlive()
{
    int wave    = g_iCurrentWave;
    int players = Wave_CountHumans();
    if (wave < 1)    wave    = 1;
    if (players < 1) players = 1;
    if (players > 5) players = 5;

    if (wave % 5 == 0)
        return 2;

    int soloMax = (wave < ALIVE_TABLE_SIZE) ? g_iMaxAliveSolo[wave] : 21;
    int coopMax = RoundToFloor(float(soloMax) * g_fPlayerMult[players]);

    if (coopMax > 21) coopMax = 21;

    int slotMax = MaxClients - 4;
    if (slotMax < 1) slotMax = 1;
    return coopMax < slotMax ? coopMax : slotMax;
}

ZombieType Wave_GetNextZombieType()
{
    int wave = g_iCurrentWave;
    int roll = GetRandomInt(1, 100);

    if (wave <= 2) return ZOMBIE_CLASSIC;

    if (wave <= 4)
    {
        if (roll <= 25) return ZOMBIE_RUNNER;
        return ZOMBIE_CLASSIC;
    }

    if (wave <= 6)
    {
        if (roll <= 15) return ZOMBIE_GHOST;
        if (roll <= 35) return ZOMBIE_RUNNER;
        return ZOMBIE_CLASSIC;
    }

    if (wave <= 9)
    {
        if (roll <= 10) return ZOMBIE_TANK;
        if (roll <= 20) return ZOMBIE_GHOST;
        if (roll <= 30) return ZOMBIE_SCREAMER;
        if (roll <= 50) return ZOMBIE_RUNNER;
        return ZOMBIE_CLASSIC;
    }

    if (wave <= 12)
    {
        if (roll <= 8)  return ZOMBIE_TANK;
        if (roll <= 16) return ZOMBIE_GHOST;
        if (roll <= 24) return ZOMBIE_SCREAMER;
        if (roll <= 34) return ZOMBIE_BERSERKER;
        if (roll <= 44) return ZOMBIE_EXPLODER;
        if (roll <= 60) return ZOMBIE_RUNNER;
        return ZOMBIE_CLASSIC;
    }

    if (roll <= 6)  return ZOMBIE_BUFFER;
    if (roll <= 14) return ZOMBIE_ARMORED;
    if (roll <= 22) return ZOMBIE_EXPLODER;
    if (roll <= 30) return ZOMBIE_TANK;
    if (roll <= 40) return ZOMBIE_BERSERKER;
    if (roll <= 50) return ZOMBIE_SCREAMER;
    if (roll <= 60) return ZOMBIE_GHOST;
    if (roll <= 75) return ZOMBIE_RUNNER;
    return ZOMBIE_CLASSIC;
}

public Action Timer_BufferAura(Handle timer)
{
    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && IsPlayerAlive(i)
            && Zombie_IsZombie(i) && Zombie_GetType(i) == ZOMBIE_BUFFER)
            Zombie_BufferAura(i);
    return Plugin_Continue;
}

int Wave_CountHumans()
{
    int count = 0;
    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && !IsFakeClient(i))
            count++;
    return count;
}

void Wave_Reset()
{
    if (g_hBufferTimer != null) { delete g_hBufferTimer; g_hBufferTimer = null; }

    g_iCurrentWave   = 0;
    g_iZombiesPool   = 0;
    g_iZombiesKilled = 0;
    g_iZombiesAlive  = 0;
    g_bPoolExhausted = false;
    g_bWaveEnded     = false;
    g_iNextWave      = 0;
    g_fDifficultyMult = 1.0;
    Zombie_QueueReset();
}
