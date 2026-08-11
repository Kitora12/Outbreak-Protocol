
#if !defined _outbreak_included
    #include <outbreak>
#endif

static int g_iWaveKills    [MAXPLAYERS + 1];
static int g_iWaveHeadshots[MAXPLAYERS + 1];
static int g_iWaveDamage   [MAXPLAYERS + 1];

static int g_iTotalKills    [MAXPLAYERS + 1];
static int g_iTotalHeadshots[MAXPLAYERS + 1];
static int g_iTotalDamage   [MAXPLAYERS + 1];

void Stats_OnKill(int client, bool headshot)
{
    if (!IsValidClient(client) || IsFakeClient(client)) return;
    g_iWaveKills[client]++;
    g_iTotalKills[client]++;
    if (headshot)
    {
        g_iWaveHeadshots[client]++;
        g_iTotalHeadshots[client]++;
    }
}

void Stats_OnDamage(int client, int damage)
{
    if (!IsValidClient(client) || IsFakeClient(client)) return;
    g_iWaveDamage[client]  += damage;
    g_iTotalDamage[client] += damage;
}

void Stats_ShowWaveEnd(int wave)
{
    int mvpKills = -1, mvpClient     = 0;
    int topHS    = -1, topHSClient   = 0;
    int topDmg   = -1, topDmgClient  = 0;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i)) continue;

        if (g_iWaveKills[i]     > mvpKills) { mvpKills = g_iWaveKills[i];     mvpClient    = i; }
        if (g_iWaveHeadshots[i] > topHS)    { topHS    = g_iWaveHeadshots[i]; topHSClient  = i; }
        if (g_iWaveDamage[i]    > topDmg)   { topDmg   = g_iWaveDamage[i];   topDmgClient = i; }
    }

    PrintToChatAll("%s \x04======= Stats — Wave %d =======\x01", PLUGIN_TAG, wave);

    char name[MAX_NAME_LENGTH];

    if (mvpClient > 0)
    {
        GetClientName(mvpClient, name, sizeof(name));
        PrintToChatAll("%s \x04[MVP]\x01  %s  \x05%d kills\x01", PLUGIN_TAG, name, mvpKills);
    }

    if (topHSClient > 0 && topHS > 0)
    {
        GetClientName(topHSClient, name, sizeof(name));
        PrintToChatAll("%s \x04[Headhunter]\x01  %s  \x05%d HS\x01", PLUGIN_TAG, name, topHS);
    }

    if (topDmgClient > 0 && topDmg > 0)
    {
        GetClientName(topDmgClient, name, sizeof(name));
        PrintToChatAll("%s \x04[Top Damage]\x01  %s  \x05%d dmg\x01", PLUGIN_TAG, name, topDmg);
    }

    for (int i = 1; i <= MaxClients; i++)
    {
        g_iWaveKills[i]     = 0;
        g_iWaveHeadshots[i] = 0;
        g_iWaveDamage[i]    = 0;
    }
}

void Stats_ShowPersonal(int client)
{
    int hsRate = 0;
    if (g_iTotalKills[client] > 0)
        hsRate = RoundToFloor(float(g_iTotalHeadshots[client]) / float(g_iTotalKills[client]) * 100.0);

    PrintToChat(client,
        "%s Kills: \x04%d\x01  HS: \x04%d\x01  (%d%%)  Dmg total: \x04%d\x01  Streak: \x04%d\x01",
        PLUGIN_TAG,
        g_iTotalKills[client],
        g_iTotalHeadshots[client],
        hsRate,
        g_iTotalDamage[client],
        KS_GetStreak(client));
}

void Stats_ResetClient(int client)
{
    g_iWaveKills[client]     = 0;
    g_iWaveHeadshots[client] = 0;
    g_iWaveDamage[client]    = 0;
    g_iTotalKills[client]    = 0;
    g_iTotalHeadshots[client] = 0;
    g_iTotalDamage[client]   = 0;
}

void Stats_ResetAll()
{
    for (int i = 1; i <= MaxClients; i++)
        Stats_ResetClient(i);
}
