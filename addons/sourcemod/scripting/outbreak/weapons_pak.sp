
#if !defined _outbreak_included
    #include <outbreak>
#endif

#define PAK_MAX_TIER  3
#define PAK_ENT_MAX   2048

static int   g_iPakTier    [PAK_ENT_MAX];
static int   g_iPakClipBase[PAK_ENT_MAX];

static int   g_iPakCost[PAK_MAX_TIER]    = {2500, 5000, 8000};

static float g_fPakClip[PAK_MAX_TIER]    = {1.5, 2.0, 3.0};

static float g_fPakDmg [PAK_MAX_TIER]    = {1.5, 2.0, 3.0};

static int g_iPakColor[PAK_MAX_TIER][3] = {
    { 50, 150, 255},
    {210,   0, 255},
    {255, 200,   0},
};

static char g_sPakLabel[PAK_MAX_TIER][] = {
    "MKII",
    "ELITE",
    "LEGENDARY"
};

void WeaponPak_OnPluginStart()
{
    RegConsoleCmd("sm_pak", Cmd_Pak, "Upgrade l'arme active via Pack-a-Punch");
    HookEvent("player_hurt", Event_PakHurt, EventHookMode_Post);
}

void WeaponPak_HookClient(int client)
{
    SDKHook(client, SDKHook_OnTakeDamageAlive, Hook_PakDamage);
}

void WeaponPak_Reset()
{
    for (int i = 0; i < PAK_ENT_MAX; i++)
    {
        g_iPakTier    [i] = 0;
        g_iPakClipBase[i] = 0;
    }
}

public Action Hook_PakDamage(int victim, int &attacker, int &inflictor,
                              float &damage, int &damagetype)
{
    if (victim  < 1 || victim  > MaxClients || !IsClientInGame(victim))  return Plugin_Continue;
    if (attacker < 1 || attacker > MaxClients || !IsClientInGame(attacker)) return Plugin_Continue;
    if (!Zombie_IsZombie(victim))   return Plugin_Continue;
    if (Zombie_IsZombie(attacker))  return Plugin_Continue;

    int wpn = GetEntPropEnt(attacker, Prop_Send, "m_hActiveWeapon");
    if (wpn < 1 || wpn >= PAK_ENT_MAX || !IsValidEdict(wpn)) return Plugin_Continue;

    int tier = g_iPakTier[wpn];
    if (tier <= 0) return Plugin_Continue;

    damage *= g_fPakDmg[tier - 1];
    return Plugin_Changed;
}

public void Event_PakHurt(Event event, const char[] name, bool dontBroadcast)
{
    int victim   = GetClientOfUserId(event.GetInt("userid"));
    int attacker = GetClientOfUserId(event.GetInt("attacker"));

    if (attacker < 1 || attacker > MaxClients || !IsClientInGame(attacker)) return;
    if (victim   < 1 || victim   > MaxClients || !IsClientInGame(victim))   return;
    if (!IsPlayerAlive(victim)) return;
    if (!Zombie_IsZombie(victim))  return;
    if (Zombie_IsZombie(attacker)) return;

    int wpn = GetEntPropEnt(attacker, Prop_Send, "m_hActiveWeapon");
    if (wpn < 1 || wpn >= PAK_ENT_MAX || !IsValidEdict(wpn)) return;

    int tier = g_iPakTier[wpn];
    if (tier <= 0) return;

    if (g_iBeamSprite <= 0) return;

    int r = g_iPakColor[tier-1][0];
    int g = g_iPakColor[tier-1][1];
    int b = g_iPakColor[tier-1][2];
    int col[4]; col[0] = r; col[1] = g; col[2] = b; col[3] = 220;

    float eyePos[3], hitPos[3];
    GetClientEyePosition(attacker, eyePos);
    GetEntPropVector(victim, Prop_Send, "m_vecOrigin", hitPos);
    hitPos[2] += 32.0;

    float beamWidth  = (tier == 3) ? 4.0 : 2.5;
    float beamLife   = (tier == 3) ? 0.18 : 0.12;
    float amplitude  = (tier == 3) ? 1.5 : 0.0;

    TE_SetupBeamPoints(eyePos, hitPos,
        g_iBeamSprite, g_iBeamSprite,
        0, 1, beamLife,
        beamWidth, 0.3,
        0, amplitude,
        col, 0);
    TE_SendToAll();

    if (tier >= 2)
    {
        TE_SetupBeamRingPoint(hitPos, 4.0, 40.0,
            g_iBeamSprite, g_iBeamSprite,
            0, 10, 0.2, 3.5, 0.0, col, 0, 0);
        TE_SendToAll();
    }

    if (tier == 3)
    {
        TE_SetupBeamRingPoint(hitPos, 4.0, 70.0,
            g_iBeamSprite, g_iBeamSprite,
            0, 10, 0.3, 2.5, 0.0, col, 0, 0);
        TE_SendToAll();

        TE_SetupGlowSprite(hitPos, g_iBeamSprite, 0.2, 2.0, 200);
        TE_SendToAll();
    }
}

void WeaponPak_RefreshViewModel(int client)
{
    if (!IsPlayerAlive(client)) return;

    int wpn = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    if (wpn < 1 || wpn >= PAK_ENT_MAX || !IsValidEdict(wpn)) return;

    int tier = g_iPakTier[wpn];
    if (tier <= 0) return;

    PAK_TintViewModel(client, tier);
}

public Action Cmd_Pak(int client, int args)
{
    if (client == 0) return Plugin_Handled;

    if (!IsClientInGame(client) || !IsPlayerAlive(client))
    {
        PrintToChat(client, "%s Tu dois être en vie pour upgrader.", PLUGIN_TAG);
        return Plugin_Handled;
    }
    if (Zombie_IsZombie(client))
    {
        PrintToChat(client, "%s Les zombies n'upgradent pas d'armes.", PLUGIN_TAG);
        return Plugin_Handled;
    }

    int wpn = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    if (wpn == -1 || !IsValidEdict(wpn))
    {
        PrintToChat(client, "%s Aucune arme en main.", PLUGIN_TAG);
        return Plugin_Handled;
    }

    char cls[32];
    GetEntityClassname(wpn, cls, sizeof(cls));
    if (StrEqual(cls, "weapon_knife")      ||
        StrContains(cls, "grenade") != -1  ||
        StrEqual(cls, "weapon_c4"))
    {
        PrintToChat(client, "%s \x02Cette arme ne peut pas être upgradée.", PLUGIN_TAG);
        return Plugin_Handled;
    }

    int curTier = g_iPakTier[wpn];

    if (curTier >= PAK_MAX_TIER)
    {
        PrintToChat(client, "%s \x04Déjà au maximum — \x05[%s]\x04 !",
            PLUGIN_TAG, g_sPakLabel[PAK_MAX_TIER - 1]);
        return Plugin_Handled;
    }

    int newTier = curTier + 1;
    int cost    = g_iPakCost[newTier - 1];

    if (!Economy_Spend(client, cost))
        return Plugin_Handled;

    if (curTier == 0)
        g_iPakClipBase[wpn] = GetEntProp(wpn, Prop_Send, "m_iClip1");

    g_iPakTier[wpn] = newTier;
    PAK_Apply(client, wpn, newTier);

    char wpnShort[32];
    strcopy(wpnShort, sizeof(wpnShort), cls[7]);

    PrintToChatAll("%s \x04%N\x01 a upgradé \x05%s\x01 → \x04[%s]\x01  (%d¢)",
        PLUGIN_TAG, client, wpnShort, g_sPakLabel[newTier - 1], cost);

    return Plugin_Handled;
}

static void PAK_Apply(int client, int wpn, int tier)
{
    SetEntityRenderMode(wpn, RENDER_TRANSALPHA);
    SetEntityRenderColor(wpn,
        g_iPakColor[tier-1][0],
        g_iPakColor[tier-1][1],
        g_iPakColor[tier-1][2], 255);

    PAK_TintViewModel(client, tier);

    int newClip = RoundToFloor(float(g_iPakClipBase[wpn]) * g_fPakClip[tier - 1]);
    if (newClip < 1) newClip = 1;
    SetEntProp(wpn, Prop_Send, "m_iClip1", newClip);

    EmitSoundToClient(client, "buttons/blip2.wav");
}

static void PAK_TintViewModel(int client, int tier)
{
    int vm = GetEntPropEnt(client, Prop_Send, "m_hViewModel");
    if (vm == -1 || !IsValidEdict(vm)) return;

    SetEntityRenderMode(vm, RENDER_TRANSALPHA);
    SetEntityRenderColor(vm,
        g_iPakColor[tier-1][0],
        g_iPakColor[tier-1][1],
        g_iPakColor[tier-1][2], 255);
}

int WeaponPak_GetTier(int wpnEnt)
{
    if (wpnEnt < 1 || wpnEnt >= PAK_ENT_MAX) return 0;
    return g_iPakTier[wpnEnt];
}
