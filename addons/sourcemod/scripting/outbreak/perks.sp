
#if !defined _outbreak_included
    #include <outbreak>
#endif

static bool g_bPerks[MAXPLAYERS + 1][PERK_COUNT];
static int  g_iPerkCount[MAXPLAYERS + 1];
static int  g_iMaxHP[MAXPLAYERS + 1];

bool Perks_Has(int client, PerkType perk)
{
    return g_bPerks[client][view_as<int>(perk)];
}

void Perks_OnKill(int client)
{
    if (!Perks_Has(client, PERK_VAMPIRE)) return;

    int hp    = GetClientHealth(client);
    int maxHP = g_iMaxHP[client] > 0 ? g_iMaxHP[client] : 100;
    int regen = 15;

    if (hp + regen > maxHP)
        regen = maxHP - hp;

    if (regen > 0)
    {
        SetEntityHealth(client, hp + regen);
        PrintToChat(client, "%s \x04Vampire\x01 +%d HP", PLUGIN_TAG, regen);
    }
}

void Perks_ReapplyOnSpawn(int client)
{
    if (Perks_Has(client, PERK_STAMINA))
    {
        float speed = GetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue");
        SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", speed * 1.15);
    }
    if (Perks_Has(client, PERK_JUGGERNAUT))
    {
        g_iMaxHP[client] = 150;
        SetEntityHealth(client, g_iMaxHP[client]);
    }
}

void Perks_ResetClient(int client)
{
    for (int i = 0; i < view_as<int>(PERK_COUNT); i++)
        g_bPerks[client][i] = false;
    g_iPerkCount[client] = 0;
    g_iMaxHP[client]     = 0;
}
