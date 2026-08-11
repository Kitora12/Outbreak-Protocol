
#if !defined _outbreak_included
    #include <outbreak>
#endif

#define KS_COUNT 7

static int g_iStreak[MAXPLAYERS + 1];

static int  g_iKSThreshold[KS_COUNT] = { 2,  3,  5,  7, 10, 15, 20 };

static char g_sKSLabel[KS_COUNT][] = {
    "DOUBLE KILL",
    "TRIPLE KILL",
    "RAMPAGE",
    "DOMINATING",
    "UNSTOPPABLE",
    "GODLIKE",
    "LEGENDARY"
};

static char g_sKSColor[KS_COUNT][] = {
    "\x04",
    "\x04",
    "\x05",
    "\x05",
    "\x02",
    "\x02",
    "\x02"
};

void KS_OnKill(int client)
{
    if (!IsValidClient(client) || IsFakeClient(client)) return;

    g_iStreak[client]++;
    int streak = g_iStreak[client];

    for (int i = 0; i < KS_COUNT; i++)
    {
        if (streak == g_iKSThreshold[i])
        {
            char name[MAX_NAME_LENGTH];
            GetClientName(client, name, sizeof(name));
            PrintToChatAll("%s %s%s\x01  —  %s  \x05[%d kills]\x01",
                PLUGIN_TAG, g_sKSColor[i], g_sKSLabel[i], name, streak);
            return;
        }
    }

    if (streak > g_iKSThreshold[KS_COUNT - 1]
        && (streak - g_iKSThreshold[KS_COUNT - 1]) % 5 == 0)
    {
        char name[MAX_NAME_LENGTH];
        GetClientName(client, name, sizeof(name));
        PrintToChatAll("%s \x02LEGENDARY+\x01  —  %s  \x05[%d kills]\x01",
            PLUGIN_TAG, name, streak);
    }
}

void KS_OnDeath(int client)
{
    if (!IsValidClient(client) || IsFakeClient(client)) return;

    if (g_iStreak[client] >= 5)
    {
        char name[MAX_NAME_LENGTH];
        GetClientName(client, name, sizeof(name));
        PrintToChatAll("%s \x01La série de \x02%s\x01 (%d kills) est brisée !",
            PLUGIN_TAG, name, g_iStreak[client]);
    }

    g_iStreak[client] = 0;
}

int  KS_GetStreak(int client) { return g_iStreak[client]; }

void KS_ResetClient(int client) { g_iStreak[client] = 0; }

void KS_ResetAll()
{
    for (int i = 1; i <= MaxClients; i++)
        g_iStreak[i] = 0;
}
