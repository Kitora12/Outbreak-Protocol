
#if !defined _outbreak_included
    #include <outbreak>
#endif

#define ECONOMY_MAX  60000

static int g_iCredits[MAXPLAYERS + 1];

void Economy_HookClient(int client)
{
    if (IsFakeClient(client)) return;
    SDKHook(client, SDKHook_PostThinkPost, Hook_EnforceMoney);
}

public void Hook_EnforceMoney(int client)
{
    if (!IsClientInGame(client) || IsFakeClient(client)) return;
    int stored  = g_iCredits[client];
    int current = GetEntProp(client, Prop_Send, "m_iAccount");
    if (current != stored)
        SetEntProp(client, Prop_Send, "m_iAccount", stored);
}

static void Sync(int client)
{
    if (client < 1 || client > MaxClients) return;
    if (!IsClientInGame(client) || IsFakeClient(client)) return;
    SetEntProp(client, Prop_Send, "m_iAccount", g_iCredits[client]);
}

int Economy_GetCredits(int client)
{
    if (client < 1 || client > MaxClients) return 0;
    return g_iCredits[client];
}

void Economy_AddCredits(int client, int amount)
{
    if (client < 1 || client > MaxClients) return;
    g_iCredits[client] += amount;
    if (g_iCredits[client] < 0)           g_iCredits[client] = 0;
    if (g_iCredits[client] > ECONOMY_MAX) g_iCredits[client] = ECONOMY_MAX;
    Sync(client);
}

bool Economy_Spend(int client, int cost)
{
    if (g_iCredits[client] < cost)
    {
        PrintToChat(client, "%s \x02Fonds insuffisants.\x01  Besoin : \x05%d$\x01  Avoir : \x05%d$\x01.",
                    PLUGIN_TAG, cost, g_iCredits[client]);
        return false;
    }
    g_iCredits[client] -= cost;
    Sync(client);
    return true;
}

void Economy_RewardHit(int client)
{
    int reward = REWARD_HIT;
    if (g_bDoublePoints) reward *= 2;
    Economy_AddCredits(client, reward);
}

void Economy_RewardKill(int client, const char[] weapon, bool headshot)
{
    int reward;
    char label[32];

    if (StrEqual(weapon, "weapon_knife"))
    {
        reward = REWARD_KILL_KNIFE;
        FormatEx(label, sizeof(label), "Couteau !");
    }
    else if (StrEqual(weapon, "hegrenade"))
    {
        reward = REWARD_KILL_EXPLOSION;
        FormatEx(label, sizeof(label), "Explosion !");
    }
    else if (headshot)
    {
        reward = REWARD_KILL_HEADSHOT;
        FormatEx(label, sizeof(label), "Headshot !");
    }
    else
    {
        reward = REWARD_KILL_NORMAL;
        FormatEx(label, sizeof(label), "Kill");
    }

    if (Perks_Has(client, PERK_CRITBOOST))
        reward = RoundToFloor(float(reward) * 1.5);

    if (g_bDoublePoints) reward *= 2;

    Economy_AddCredits(client, reward);

    PrintToChat(client, "%s \x05%s\x01  \x04+%d$\x01  (total : \x04%d$\x01)",
                PLUGIN_TAG, label, reward, g_iCredits[client]);
}

void Economy_RewardWaveSurvive(int client)
{
    Economy_AddCredits(client, REWARD_WAVE_SURVIVE);
    PrintToChat(client, "%s \x04+%d$\x01 bonus survie !", PLUGIN_TAG, REWARD_WAVE_SURVIVE);
}

void Economy_ResetClient(int client)
{
    if (client < 1 || client > MaxClients) return;
    g_iCredits[client] = 0;
    Sync(client);
}

void Economy_ResetAll()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        g_iCredits[i] = 0;
        if (IsClientInGame(i) && !IsFakeClient(i))
            Sync(i);
    }
}
