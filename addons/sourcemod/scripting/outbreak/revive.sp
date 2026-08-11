
#if !defined _outbreak_included
    #include <outbreak>
#endif

#define REVIVE_TIME      4.0
#define DOWNED_DURATION  25.0
#define REVIVE_RADIUS    110.0
#define REVIVE_HP        60

static bool  g_bDowned        [MAXPLAYERS + 1];
static float g_fDownedAt      [MAXPLAYERS + 1];
static float g_fReviveProgress[MAXPLAYERS + 1];
static int   g_iReviver       [MAXPLAYERS + 1];

static Handle g_hReviveTick = null;

public Action Hook_HumanLethal(int victim, int &attacker, int &inflictor,
                                float &damage, int &damagetype)
{
    if (Zombie_IsZombie(victim)) return Plugin_Continue;

    if (GetGameTime() < g_fPlayerSpawnEnd[victim]) return Plugin_Continue;

    if (g_bDowned[victim])
    {
        damage = 0.0;
        return Plugin_Changed;
    }

    if (damage >= float(GetClientHealth(victim)))
    {
        damage = 0.0;
        Revive_GoDown(victim);
        return Plugin_Changed;
    }

    return Plugin_Continue;
}

void Revive_GoDown(int client)
{
    if (g_bDowned[client]) return;

    g_bDowned[client]         = true;
    g_fDownedAt[client]       = GetGameTime();
    g_fReviveProgress[client] = 0.0;
    g_iReviver[client]        = 0;

    SetEntityHealth(client, 1);
    SetEntityMoveType(client, MOVETYPE_NONE);

    SetEntityRenderMode (client, RENDER_TRANSALPHA);
    SetEntityRenderColor(client, 255, 50, 50, 170);

    char name[MAX_NAME_LENGTH];
    GetClientName(client, name, sizeof(name));

    PrintToChatAll("%s \x02☠ %s est à terre !\x01  Ranimez-le en restant près de lui ! \x05(%ds)\x01",
        PLUGIN_TAG, name, RoundToFloor(DOWNED_DURATION));
    PrintToChat(client, "%s \x02Tu es à terre !\x01  Un coéquipier doit te ranimer sous \x05%ds\x01.",
        PLUGIN_TAG, RoundToFloor(DOWNED_DURATION));
}

void Revive_StartTick()
{
    if (g_hReviveTick != null) { delete g_hReviveTick; g_hReviveTick = null; }
    g_hReviveTick = CreateTimer(0.5, Timer_ReviveTick, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void Revive_StopTick()
{
    if (g_hReviveTick != null) { delete g_hReviveTick; g_hReviveTick = null; }
}

public Action Timer_ReviveTick(Handle timer)
{
    float now = GetGameTime();

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !g_bDowned[i]) continue;

        float elapsed = now - g_fDownedAt[i];

        if (elapsed >= DOWNED_DURATION)
        {
            Revive_ForceDie(i);
            continue;
        }

        float dPos[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", dPos);

        int reviver = 0;
        for (int j = 1; j <= MaxClients; j++)
        {
            if (j == i || !IsClientInGame(j) || !IsPlayerAlive(j)) continue;
            if (IsFakeClient(j) || Zombie_IsZombie(j) || g_bDowned[j]) continue;

            float pPos[3];
            GetEntPropVector(j, Prop_Send, "m_vecOrigin", pPos);
            if (GetVectorDistance(dPos, pPos) <= REVIVE_RADIUS)
            {
                reviver = j;
                break;
            }
        }

        if (reviver != 0)
        {
            g_iReviver[i]         = reviver;
            g_fReviveProgress[i] += 0.5;

            if (g_fReviveProgress[i] >= REVIVE_TIME)
                Revive_Complete(i, reviver);
        }
        else
        {
            if (g_fReviveProgress[i] > 0.0)
            {
                g_fReviveProgress[i] = 0.0;
                g_iReviver[i]        = 0;
            }

            int secsLeft = RoundToFloor(DOWNED_DURATION - elapsed);
            if (secsLeft == 20 || secsLeft == 10 || (secsLeft <= 5 && secsLeft > 0))
            {
                char name[MAX_NAME_LENGTH];
                GetClientName(i, name, sizeof(name));
                PrintToChatAll("%s \x02%s\x01 meurt dans \x05%ds\x01 !",
                    PLUGIN_TAG, name, secsLeft);
            }
        }
    }

    return Plugin_Continue;
}

static void Revive_RestoreRender(int client)
{
    SetEntityMoveType(client, MOVETYPE_WALK);
    SetEntityRenderMode(client, RENDER_NORMAL);
    SetEntityRenderColor(client, 255, 255, 255, 255);
}

void Revive_Complete(int client, int reviver)
{
    g_bDowned[client]         = false;
    g_fReviveProgress[client] = 0.0;
    g_iReviver[client]        = 0;

    SetEntityHealth(client, REVIVE_HP);
    Revive_RestoreRender(client);

    char name[MAX_NAME_LENGTH], rName[MAX_NAME_LENGTH];
    GetClientName(client, name, sizeof(name));
    GetClientName(reviver, rName, sizeof(rName));

    PrintToChatAll("%s \x04✔ %s\x01 a ranimé \x04%s\x01  (+%d HP)",
        PLUGIN_TAG, rName, name, REVIVE_HP);

    Economy_AddCredits(reviver, 100);
    PrintToChat(reviver, "%s \x04+100¢\x01 bonus ranimation !", PLUGIN_TAG);
}

void Revive_ReviveAll()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i) || !g_bDowned[i]) continue;

        g_bDowned[i]         = false;
        g_fReviveProgress[i] = 0.0;
        g_iReviver[i]        = 0;

        SetEntityHealth(i, REVIVE_HP);
        Revive_RestoreRender(i);

        PrintToChat(i, "%s \x04Ranimé entre les vagues\x01  (+%d HP) — Achetez vite !", PLUGIN_TAG, REVIVE_HP);
    }
}

void Revive_ForceDie(int client)
{
    g_bDowned[client]         = false;
    g_fReviveProgress[client] = 0.0;
    g_iReviver[client]        = 0;

    Revive_RestoreRender(client);

    char name[MAX_NAME_LENGTH];
    GetClientName(client, name, sizeof(name));
    PrintToChatAll("%s \x02%s\x01 n'a pas été ranimé à temps — mort définitive.",
        PLUGIN_TAG, name);

    ForcePlayerSuicide(client);
}

bool  Revive_IsDowned(int client)        { return g_bDowned[client]; }
int   Revive_GetReviver(int client)      { return g_iReviver[client]; }
float Revive_GetProgress(int client)     { return g_fReviveProgress[client]; }
float Revive_GetElapsed(int client)      { return GetGameTime() - g_fDownedAt[client]; }

int Revive_GetDownedTarget(int reviver)
{
    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && g_bDowned[i] && g_iReviver[i] == reviver)
            return i;
    return 0;
}

void Revive_ResetClient(int client)
{
    if (g_bDowned[client])
    {
        SetEntityMoveType(client, MOVETYPE_WALK);
        SetEntityRenderMode (client, RENDER_NORMAL);
        SetEntityRenderColor(client, 255, 255, 255, 255);
    }
    g_bDowned[client]         = false;
    g_fDownedAt[client]       = 0.0;
    g_fReviveProgress[client] = 0.0;
    g_iReviver[client]        = 0;
}

void Revive_ResetAll()
{
    for (int i = 1; i <= MaxClients; i++)
        Revive_ResetClient(i);
    Revive_StopTick();
}
