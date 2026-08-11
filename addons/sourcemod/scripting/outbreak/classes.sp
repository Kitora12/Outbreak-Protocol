
#if !defined _outbreak_included
    #include <outbreak>
#endif

enum ClassType
{
    CLASS_SOLDAT       =  0,
    CLASS_RUNNER       =  1,
    CLASS_MEDIC        =  2,
    CLASS_GUNNER       =  3,
    CLASS_JUGGERNAUT   =  4,
    CLASS_BERSERKER    =  5,
    CLASS_PYRO         =  6,
    CLASS_SNIPER       =  7,
    CLASS_REVENANT     =  8,
    CLASS_BRAWLER      =  9,
    CLASS_SHADOW       = 10,
    CLASS_ENGINEER     = 11,
    CLASS_WARLORD      = 12,
    CLASS_DEATHBRINGER = 13,
    CLASS_TITAN        = 14,
    CLASS_COUNT        = 15
}

#define WEAPON_COUNT 24

static char g_sWpnClassname[WEAPON_COUNT][] = {
    "weapon_mac10","weapon_tmp","weapon_ump45","weapon_mp5navy",
    "weapon_galil","weapon_famas","weapon_m3","weapon_ak47",
    "weapon_m4a1","weapon_xm1014","weapon_scout","weapon_sg552",
    "weapon_p90","weapon_aug","weapon_sg550","weapon_g3sg1",
    "weapon_awp","weapon_m249",
    "weapon_glock","weapon_usp","weapon_p228","weapon_elite",
    "weapon_fiveseven","weapon_deagle"
};
static char g_sWpnName[WEAPON_COUNT][] = {
    "MAC-10","TMP","UMP-45","MP5-Navy","Galil","FAMAS",
    "Shotgun M3","AK-47","M4A1","XM1014 Auto","Scout",
    "SG-552","P90","AUG (scope)","SG-550","G3SG1","AWP","M249 Para",
    "Glock 18","USP","P228","Dual Elites","Five-Seven","Desert Eagle"
};
static int g_iWpnCost[WEAPON_COUNT] = {
    COST_WPN_MAC10,COST_WPN_TMP,COST_WPN_UMP45,COST_WPN_MP5,
    COST_WPN_GALIL,COST_WPN_FAMAS,COST_WPN_M3,COST_WPN_AK47,
    COST_WPN_M4A1,COST_WPN_XM1014,COST_WPN_SCOUT,COST_WPN_SG552,
    COST_WPN_P90,COST_WPN_AUG,COST_WPN_SG550,COST_WPN_G3SG1,
    COST_WPN_AWP,COST_WPN_M249,
    COST_WPN_GLOCK,COST_WPN_USP,COST_WPN_P228,COST_WPN_ELITE,
    COST_WPN_FIVESEVEN,COST_WPN_DEAGLE
};
static int g_iWpnSlot[WEAPON_COUNT] = {
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    1,1,1,1,1,1
};

static char g_sClassName[CLASS_COUNT][] = {
    "Soldat","Runner","Medic","Gunner",
    "Juggernaut","Berserker","Pyro","Sniper Elite",
    "Revenant","Brawler","Shadow","Engineer",
    "Warlord","Deathbringer","Titan"
};

static char g_sClassDesc[CLASS_COUNT][] = {
    "150HP | Q:Frag Burst | E:Combat Shield",
    "+25%spd | Q:Sprint x2 | E:Blink",
    "Aura heal | Q:+60HP | E:Mass Heal alliés",
    "Refill/kill | Q:Overcharge | E:Suppression 8s",
    "250HP -35%dmg | Q:Iron Skin | E:Unstoppable 5s",
    "Rage/HP | Q:Blood Rush | E:Rampage x3 6s",
    "Kill=AoE feu | Q:Fire Zone | E:Inferno",
    "HS=x3 crédits | Q:Eagle Eye | E:Bullet Time",
    "Auto-revive | Q:Soul Drain | E:Death Embrace",
    "180HP melee+ | Q:Shockwave | E:Ground Slam",
    "20%esquive | Q:Phase Shift | E:Ghost Walk x2spd",
    "Mines prox | Q:Deploy Mine | E:Sentry Burst",
    "Kills=crédits éq. | Q:War Cry | E:Rally",
    "Charges/kill | Q:Death Strike | E:Annihilation",
    "350HP -50%dmg | Q:Fortress | E:Cataclysm"
};

static int g_iClassCost[CLASS_COUNT] = {
    1500, 1200, 1500, 1800,
    6000, 6000, 6000, 6000,
    15000, 15000, 15000, 15000,
    30000, 30000, 30000
};

static int g_iClassSF[CLASS_COUNT] = {
    0, 0, 0, 0,
    0, 0, 0, 0,
    2, 2, 2, 2,
    5, 5, 5
};

static int g_iClassTier[CLASS_COUNT] = {
    1, 1, 1, 1,
    2, 2, 2, 2,
    3, 3, 3, 3,
    4, 4, 4
};

static float g_fCDAbility[CLASS_COUNT] = {
    25.0, 15.0, 20.0, 20.0,
    30.0, 25.0, 20.0, 30.0,
    25.0, 18.0, 18.0, 20.0,
    15.0, 10.0, 30.0
};
static float g_fCDUltimate[CLASS_COUNT] = {
    60.0, 50.0, 70.0, 50.0,
    90.0, 60.0, 75.0, 80.0,
    90.0, 70.0, 75.0, 60.0,
    120.0, 90.0, 120.0
};

static bool g_bTierUnlocked[5];

static int g_iSoulFrag[MAXPLAYERS + 1];

static bool  g_bHasClass  [MAXPLAYERS + 1];
static int   g_iClass     [MAXPLAYERS + 1];
static int   g_iMaxHP     [MAXPLAYERS + 1];
static char  g_sWeapon    [MAXPLAYERS + 1][64];
static char  g_sPistol    [MAXPLAYERS + 1][64];

static float g_fAbilReady [MAXPLAYERS + 1];
static float g_fUltReady  [MAXPLAYERS + 1];

static bool  g_bIronSkin     [MAXPLAYERS + 1];
static float g_fIronSkinEnd  [MAXPLAYERS + 1];
static bool  g_bUnstoppable  [MAXPLAYERS + 1];
static float g_fUnstopEnd    [MAXPLAYERS + 1];
static bool  g_bBerserkAbil  [MAXPLAYERS + 1];
static float g_fBerserkAbEnd [MAXPLAYERS + 1];
static bool  g_bBerserkUlt   [MAXPLAYERS + 1];
static float g_fBerserkUltEnd[MAXPLAYERS + 1];
static bool  g_bBerserkRage  [MAXPLAYERS + 1];
static float g_fPyroZone     [MAXPLAYERS + 1][3];
static float g_fPyroZoneEnd  [MAXPLAYERS + 1];
static bool  g_bSniperEagle  [MAXPLAYERS + 1];
static bool  g_bSniperBullet [MAXPLAYERS + 1];
static float g_fSniperBTEnd  [MAXPLAYERS + 1];
static bool  g_bRevenantUsed [MAXPLAYERS + 1];
static bool  g_bRevenantEmb  [MAXPLAYERS + 1];
static float g_fRevenantEEnd [MAXPLAYERS + 1];
static bool  g_bShadowPhase  [MAXPLAYERS + 1];
static float g_fShadowPhEnd  [MAXPLAYERS + 1];
static bool  g_bShadowWalk   [MAXPLAYERS + 1];
static float g_fShadowWkEnd  [MAXPLAYERS + 1];
static int   g_iEngMines     [MAXPLAYERS + 1][3];
static int   g_iEngMineCount [MAXPLAYERS + 1];
static bool  g_bWarCryBuff   [MAXPLAYERS + 1];
static float g_fWarCryEnd    [MAXPLAYERS + 1];
static int   g_iDeathCharges [MAXPLAYERS + 1];
static bool  g_bDeathStrike  [MAXPLAYERS + 1];
static float g_fDeathStrEnd  [MAXPLAYERS + 1];
static bool  g_bTitanFortress[MAXPLAYERS + 1];
static float g_fTitanFortEnd [MAXPLAYERS + 1];
static bool  g_bTitanUlt     [MAXPLAYERS + 1];
static bool  g_bGunnerOvr    [MAXPLAYERS + 1];
static float g_fGunnerOvrEnd [MAXPLAYERS + 1];
static bool  g_bGunnerSup    [MAXPLAYERS + 1];
static float g_fGunnerSupEnd [MAXPLAYERS + 1];

static Handle g_hClassTick = null;

void Classes_OnPluginStart()
{
    RegConsoleCmd("+ability",  Cmd_Ability,  "Active la capacité de classe");
    RegConsoleCmd("-ability",  Cmd_AbilityOff, "");
    RegConsoleCmd("+ultimate", Cmd_Ultimate, "Active l'ultime de classe");
    RegConsoleCmd("-ultimate", Cmd_UltimateOff, "");

    g_bTierUnlocked[1] = true;
    g_bTierUnlocked[2] = false;
    g_bTierUnlocked[3] = false;
    g_bTierUnlocked[4] = false;
}

void Classes_StartTick()
{
    if (g_hClassTick != null) delete g_hClassTick;
    g_hClassTick = CreateTimer(0.3, Timer_ClassTick, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void Classes_StopTick()
{
    if (g_hClassTick != null) { delete g_hClassTick; g_hClassTick = null; }
}

public Action Timer_ClassTick(Handle timer)
{
    float now = GetGameTime();

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || Zombie_IsZombie(i)) continue;
        if (!g_bHasClass[i]) continue;

        int cls = g_iClass[i];
        int hp  = GetClientHealth(i);
        int mhp = Classes_GetMaxHP(i);

        if (g_bIronSkin[i]     && now > g_fIronSkinEnd[i])  { g_bIronSkin[i]     = false; PrintToChat(i, "%s Iron Skin expiré.", PLUGIN_TAG); }
        if (g_bUnstoppable[i]  && now > g_fUnstopEnd[i])    { g_bUnstoppable[i]  = false; PrintToChat(i, "%s Unstoppable expiré.", PLUGIN_TAG); }
        if (g_bBerserkAbil[i]  && now > g_fBerserkAbEnd[i]) { g_bBerserkAbil[i]  = false; }
        if (g_bBerserkUlt[i]   && now > g_fBerserkUltEnd[i]){ g_bBerserkUlt[i]   = false; PrintToChat(i, "%s Rampage terminé.", PLUGIN_TAG); }
        if (g_bShadowPhase[i]  && now > g_fShadowPhEnd[i])  { g_bShadowPhase[i]  = false; }
        if (g_bShadowWalk[i]   && now > g_fShadowWkEnd[i])  {
            g_bShadowWalk[i] = false;
            SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue", Classes_Is(i, CLASS_RUNNER) ? 1.25 : 1.0);
            PrintToChat(i, "%s Ghost Walk expiré.", PLUGIN_TAG);
        }
        if (g_bRevenantEmb[i]  && now > g_fRevenantEEnd[i]) { g_bRevenantEmb[i]  = false; }
        if (g_bDeathStrike[i]  && now > g_fDeathStrEnd[i])  { g_bDeathStrike[i]  = false; PrintToChat(i, "%s Death Strike expiré.", PLUGIN_TAG); }
        if (g_bTitanFortress[i]&& now > g_fTitanFortEnd[i]) {
            g_bTitanFortress[i] = false;
            float base = (cls == view_as<int>(CLASS_TITAN)) ? 0.70 : 1.0;
            SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue", base);
            PrintToChat(i, "%s Fortress terminée.", PLUGIN_TAG);
        }
        if (g_bGunnerOvr[i]    && now > g_fGunnerOvrEnd[i]) { g_bGunnerOvr[i]   = false; }
        if (g_bGunnerSup[i]    && now > g_fGunnerSupEnd[i]) { g_bGunnerSup[i]   = false; PrintToChat(i, "%s Suppression terminée.", PLUGIN_TAG); }
        if (g_bWarCryBuff[i]   && now > g_fWarCryEnd[i])    { g_bWarCryBuff[i]  = false; }

        switch (view_as<ClassType>(cls))
        {
            case CLASS_MEDIC:
            {
                float pos[3];
                GetEntPropVector(i, Prop_Send, "m_vecOrigin", pos);
                for (int j = 1; j <= MaxClients; j++)
                {
                    if (j == i || !IsClientInGame(j) || !IsPlayerAlive(j) || Zombie_IsZombie(j)) continue;
                    float p2[3];
                    GetEntPropVector(j, Prop_Send, "m_vecOrigin", p2);
                    if (GetVectorDistance(pos, p2) > 250.0) continue;
                    int hj = GetClientHealth(j);
                    int mj = Classes_GetMaxHP(j);
                    if (hj < mj) SetEntityHealth(j, (hj + 2 > mj) ? mj : hj + 2);
                }
                if (hp < mhp) SetEntityHealth(i, (hp + 2 > mhp) ? mhp : hp + 2);
            }

            case CLASS_JUGGERNAUT:
            {
                if (hp < 80 && hp < mhp)
                {
                    int nhp = hp + 2;
                    if (nhp > mhp) nhp = mhp;
                    SetEntityHealth(i, nhp);
                }
            }

            case CLASS_BERSERKER:
            {
                if (!g_bBerserkAbil[i] && !g_bBerserkUlt[i])
                {
                    float ratio = float(hp) / float(mhp);
                    float spd = 1.0 + (1.0 - ratio) * 0.7;
                    if (spd > 1.8) spd = 1.8;
                    SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue", spd);
                }
                g_bBerserkRage[i] = (hp <= 30);
            }

            case CLASS_PYRO:
            {
                if (g_fPyroZoneEnd[i] > now)
                {
                    for (int z = 1; z <= MaxClients; z++)
                    {
                        if (!IsClientInGame(z) || !IsPlayerAlive(z) || !Zombie_IsZombie(z)) continue;
                        float zp[3];
                        GetEntPropVector(z, Prop_Send, "m_vecOrigin", zp);
                        if (GetVectorDistance(g_fPyroZone[i], zp) <= 120.0)
                            SDKHooks_TakeDamage(z, i, i, 25.0, DMG_BURN);
                    }
                    if (g_iBeamSprite > 0)
                    {
                        int col[4] = {255, 120, 0, 150};
                        TE_SetupBeamRingPoint(g_fPyroZone[i], 5.0, 125.0,
                            g_iBeamSprite, g_iBeamSprite, 0, 10, 0.3, 3.0, 0.0, col, 0, 0);
                        TE_SendToAll();
                    }
                }
            }

            case CLASS_BRAWLER:
            {
                float pos[3];
                GetEntPropVector(i, Prop_Send, "m_vecOrigin", pos);
                for (int z = 1; z <= MaxClients; z++)
                {
                    if (!IsClientInGame(z) || !IsPlayerAlive(z) || !Zombie_IsZombie(z)) continue;
                    float zp[3];
                    GetEntPropVector(z, Prop_Send, "m_vecOrigin", zp);
                    if (GetVectorDistance(pos, zp) <= 130.0)
                        SDKHooks_TakeDamage(z, i, i, 35.0, DMG_SLASH);
                }
            }

            case CLASS_SNIPER:
            {
                if (g_bSniperBullet[i] && now < g_fSniperBTEnd[i])
                {
                    float pos[3];
                    GetEntPropVector(i, Prop_Send, "m_vecOrigin", pos);
                    for (int z = 1; z <= MaxClients; z++)
                    {
                        if (!IsClientInGame(z) || !IsPlayerAlive(z) || !Zombie_IsZombie(z)) continue;
                        float zp[3];
                        GetEntPropVector(z, Prop_Send, "m_vecOrigin", zp);
                        if (GetVectorDistance(pos, zp) <= 350.0)
                            SetEntPropFloat(z, Prop_Send, "m_flLaggedMovementValue", 0.25);
                    }
                }
                else if (g_bSniperBullet[i])
                {
                    g_bSniperBullet[i] = false;
                    for (int z = 1; z <= MaxClients; z++)
                    {
                        if (!IsClientInGame(z) || !IsPlayerAlive(z) || !Zombie_IsZombie(z)) continue;
                        int zt = view_as<int>(Zombie_GetType(z));
                        SetEntPropFloat(z, Prop_Send, "m_flLaggedMovementValue", g_fZombieSpeed[zt] / 250.0);
                    }
                    PrintToChat(i, "%s Bullet Time terminé.", PLUGIN_TAG);
                }
            }

            case CLASS_ENGINEER:
            {
                for (int m = 0; m < g_iEngMineCount[i]; m++)
                {
                    int mEnt = EntRefToEntIndex(g_iEngMines[i][m]);
                    if (mEnt == INVALID_ENT_REFERENCE || !IsValidEdict(mEnt))
                    {
                        for (int k = m; k < g_iEngMineCount[i] - 1; k++)
                            g_iEngMines[i][k] = g_iEngMines[i][k+1];
                        g_iEngMineCount[i]--;
                        m--;
                        continue;
                    }
                    float mpos[3];
                    GetEntPropVector(mEnt, Prop_Data, "m_vecAbsOrigin", mpos);
                    for (int z = 1; z <= MaxClients; z++)
                    {
                        if (!IsClientInGame(z) || !IsPlayerAlive(z) || !Zombie_IsZombie(z)) continue;
                        float zp[3];
                        GetEntPropVector(z, Prop_Send, "m_vecOrigin", zp);
                        if (GetVectorDistance(mpos, zp) <= 100.0)
                        {
                            Eng_ExplodeMine(i, m, mpos);
                            m--;
                            break;
                        }
                    }
                }
            }

            case CLASS_TITAN:
            {
                if (g_bTitanFortress[i])
                {
                    float zero[3];
                    TeleportEntity(i, NULL_VECTOR, NULL_VECTOR, zero);
                }
            }

            case CLASS_GUNNER:
            {
                if (g_bGunnerSup[i])
                {
                    int wpn = GetEntPropEnt(i, Prop_Send, "m_hActiveWeapon");
                    if (wpn != -1 && IsValidEdict(wpn))
                    {
                        SetEntProp(wpn, Prop_Send, "m_iClip1", 999);
                        SetEntProp(wpn, Prop_Send, "m_iClip2", 999);
                    }
                }
            }
        }
    }
    return Plugin_Continue;
}

void Classes_HookClient(int client)
{
    SDKHook(client, SDKHook_OnTakeDamageAlive, Hook_ClassDmg);
    SDKHook(client, SDKHook_OnTakeDamageAlive, Hook_ClassDefend);
}

public Action Hook_ClassDmg(int victim, int &attacker, int &inflictor,
                             float &damage, int &damagetype)
{
    if (!Zombie_IsZombie(victim))  return Plugin_Continue;
    if (attacker < 1 || attacker > MaxClients || !IsClientInGame(attacker)) return Plugin_Continue;
    if (Zombie_IsZombie(attacker)) return Plugin_Continue;

    float mult = Classes_GetDmgMult(attacker);
    if (mult == 1.0) return Plugin_Continue;
    damage *= mult;
    return Plugin_Changed;
}

public Action Hook_ClassDefend(int victim, int &attacker, int &inflictor,
                                float &damage, int &damagetype)
{
    if (Zombie_IsZombie(victim)) return Plugin_Continue;
    if (!g_bHasClass[victim])   return Plugin_Continue;

    if (g_bUnstoppable[victim] || g_bShadowWalk[victim] ||
        g_bShadowPhase[victim] || g_bRevenantEmb[victim] || g_bTitanFortress[victim])
        return Plugin_Handled;

    if (g_bIronSkin[victim])
    {
        damage *= 0.2;
        return Plugin_Changed;
    }

    if (Classes_Is(victim, CLASS_SHADOW) && !g_bShadowPhase[victim])
    {
        if (GetRandomInt(1, 100) <= 20)
        {
            PrintToChat(victim, "%s \x04Esquive !", PLUGIN_TAG);
            return Plugin_Handled;
        }
    }

    if (Classes_Is(victim, CLASS_JUGGERNAUT))
    {
        damage *= 0.65;
        return Plugin_Changed;
    }
    if (Classes_Is(victim, CLASS_TITAN))
    {
        damage *= 0.50;
        return Plugin_Changed;
    }

    return Plugin_Continue;
}

float Classes_GetDmgMult(int client)
{
    if (!g_bHasClass[client]) return 1.0;
    float mult = 1.0;

    switch (view_as<ClassType>(g_iClass[client]))
    {
        case CLASS_BERSERKER:
        {
            if (g_bBerserkUlt[client])    mult *= 3.0;
            else if (g_bBerserkAbil[client]) mult *= 2.0;
            else if (g_bBerserkRage[client]) mult *= 2.0;
        }
        case CLASS_DEATHBRINGER:
        {
            if (g_bDeathStrike[client])
                mult *= float(1 + g_iDeathCharges[client]) * 0.5 + 1.0;
        }
    }

    if (g_bWarCryBuff[client]) mult *= 1.3;

    return mult;
}

void Classes_OnKill(int client, const char[] weapon)
{
    if (!g_bHasClass[client]) return;

    switch (view_as<ClassType>(g_iClass[client]))
    {
        case CLASS_GUNNER:
        {
            Classes_RefillAmmo(client);
        }
        case CLASS_PYRO:
        {
            float pos[3];
            GetEntPropVector(client, Prop_Send, "m_vecOrigin", pos);
            for (int z = 1; z <= MaxClients; z++)
            {
                if (!IsClientInGame(z) || !IsPlayerAlive(z) || !Zombie_IsZombie(z)) continue;
                float zp[3];
                GetEntPropVector(z, Prop_Send, "m_vecOrigin", zp);
                if (GetVectorDistance(pos, zp) <= 160.0)
                    SDKHooks_TakeDamage(z, client, client, 60.0, DMG_BURN);
            }
        }
        case CLASS_SNIPER:
        {
            g_bSniperEagle[client] = false;
        }
        case CLASS_REVENANT:
        {
            if (g_bRevenantEmb[client])
            {
                int hp = GetClientHealth(client);
                int mhp = Classes_GetMaxHP(client);
                int nhp = hp + 30;
                if (nhp > mhp) nhp = mhp;
                SetEntityHealth(client, nhp);
            }
        }
        case CLASS_DEATHBRINGER:
        {
            if (g_iDeathCharges[client] < 10)
            {
                g_iDeathCharges[client]++;
                PrintToChat(client, "%s \x04Charge\x01 ×%d / 10", PLUGIN_TAG, g_iDeathCharges[client]);
            }
        }
        case CLASS_WARLORD:
        {
            float pos[3];
            GetEntPropVector(client, Prop_Send, "m_vecOrigin", pos);
            for (int j = 1; j <= MaxClients; j++)
            {
                if (j == client || !IsClientInGame(j) || IsFakeClient(j) || Zombie_IsZombie(j)) continue;
                float p2[3];
                GetEntPropVector(j, Prop_Send, "m_vecOrigin", p2);
                if (GetVectorDistance(pos, p2) <= 350.0)
                    Economy_AddCredits(j, 10);
            }
        }
        case CLASS_BERSERKER:
        {
            if (g_bBerserkUlt[client])
            {
                int hp = GetClientHealth(client);
                int mhp = Classes_GetMaxHP(client);
                int nhp = hp + 5;
                if (nhp > mhp) nhp = mhp;
                SetEntityHealth(client, nhp);
            }
        }
    }
}

bool Classes_OnDeath(int client)
{
    if (!Classes_Is(client, CLASS_REVENANT)) return false;
    if (g_bRevenantUsed[client]) return false;

    g_bRevenantUsed[client] = true;
    PrintToChatAll("%s \x04%N\x01 \x05[Revenant]\x01 se relève depuis la mort !", PLUGIN_TAG, client);
    CreateTimer(0.15, Timer_RevenantRevive, client);
    return true;
}

public Action Timer_RevenantRevive(Handle timer, any client)
{
    if (!IsClientInGame(client) || IsFakeClient(client)) return Plugin_Handled;
    CS_RespawnPlayer(client);
    SetEntityHealth(client, 30);
    PrintToChat(client, "%s \x02Revenant\x01 — tu te relèves à 30 HP !", PLUGIN_TAG);
    return Plugin_Handled;
}

void Classes_OnBossKill()
{
    int wave = Wave_GetCurrent();
    int tier = wave / 5;

    if (tier >= 1 && tier <= 4 && !g_bTierUnlocked[tier + 1])
    {
        g_bTierUnlocked[tier + 1] = true;
        PrintToChatAll("%s \x04★ TIER %d DÉBLOQUÉ ★\x01 — Nouvelles classes disponibles !",
            PLUGIN_TAG, tier + 1);
    }

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i) || !IsPlayerAlive(i) || Zombie_IsZombie(i)) continue;
        g_iSoulFrag[i]++;
        PrintToChat(i, "%s \x05+1 Soul Fragment\x01 (total: \x04%d\x01)",
            PLUGIN_TAG, g_iSoulFrag[i]);
    }
}

void Classes_OnWaveStart()
{
    for (int i = 1; i <= MaxClients; i++)
        g_bRevenantUsed[i] = false;
}

public Action Cmd_Ability(int client, int args)
{
    if (client < 1 || !IsClientInGame(client) || !IsPlayerAlive(client)) return Plugin_Handled;
    if (Zombie_IsZombie(client)) return Plugin_Handled;
    if (!g_bHasClass[client])
    {
        PrintToChat(client, "%s Pas de classe. Achète-en une dans \x04!shop\x01.", PLUGIN_TAG);
        return Plugin_Handled;
    }

    float now = GetGameTime();
    float remain = g_fAbilReady[client] - now;
    if (remain > 0.0)
    {
        PrintToChat(client, "%s Ability en recharge — \x02%.0fs\x01", PLUGIN_TAG, remain);
        return Plugin_Handled;
    }

    Class_UseAbility(client);
    return Plugin_Handled;
}

public Action Cmd_AbilityOff(int client, int args) { return Plugin_Handled; }

public Action Cmd_Ultimate(int client, int args)
{
    if (client < 1 || !IsClientInGame(client) || !IsPlayerAlive(client)) return Plugin_Handled;
    if (Zombie_IsZombie(client)) return Plugin_Handled;
    if (!g_bHasClass[client])
    {
        PrintToChat(client, "%s Pas de classe. Achète-en une dans \x04!shop\x01.", PLUGIN_TAG);
        return Plugin_Handled;
    }

    float now = GetGameTime();
    float remain = g_fUltReady[client] - now;
    if (remain > 0.0)
    {
        PrintToChat(client, "%s Ultimate en recharge — \x02%.0fs\x01", PLUGIN_TAG, remain);
        return Plugin_Handled;
    }

    Class_UseUltimate(client);
    return Plugin_Handled;
}

public Action Cmd_UltimateOff(int client, int args) { return Plugin_Handled; }

static void Class_UseAbility(int client)
{
    int cls = g_iClass[client];
    float now = GetGameTime();
    g_fAbilReady[client] = now + g_fCDAbility[cls];

    float pos[3];
    GetEntPropVector(client, Prop_Send, "m_vecOrigin", pos);

    switch (view_as<ClassType>(cls))
    {
        case CLASS_SOLDAT:
        {
            DealAoE(client, pos, 200.0, 120.0);
            KnockbackZombies(client, pos, 200.0, 600.0, 200.0);
            VFX_Ring(pos, 255, 200, 50, 200.0, 0.4);
            PrintToChat(client, "%s \x04Frag Burst !\x01", PLUGIN_TAG);
        }
        case CLASS_RUNNER:
        {
            SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", 2.5);
            CreateTimer(2.0, Timer_ResetSpeed, client);
            PrintToChat(client, "%s \x04Sprint !\x01", PLUGIN_TAG);
        }
        case CLASS_MEDIC:
        {
            int hp = GetClientHealth(client);
            int mhp = Classes_GetMaxHP(client);
            int nhp = hp + 60;
            if (nhp > mhp) nhp = mhp;
            SetEntityHealth(client, nhp);
            PrintToChat(client, "%s \x04Inject\x01 +%d HP", PLUGIN_TAG, nhp - hp);
        }
        case CLASS_GUNNER:
        {
            g_bGunnerOvr[client] = true;
            g_fGunnerOvrEnd[client] = now + 5.0;
            int wpn = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
            if (wpn != -1 && IsValidEdict(wpn))
                SetEntProp(wpn, Prop_Send, "m_iClip1", 999);
            PrintToChat(client, "%s \x04Overcharge !\x01 clip x3 pendant 5s", PLUGIN_TAG);
        }
        case CLASS_JUGGERNAUT:
        {
            g_bIronSkin[client]    = true;
            g_fIronSkinEnd[client] = now + 3.0;
            VFX_Ring(pos, 100, 180, 255, 60.0, 0.4);
            PrintToChat(client, "%s \x04Iron Skin !\x01 -80%% dmg pendant 3s", PLUGIN_TAG);
        }
        case CLASS_BERSERKER:
        {
            int hp = GetClientHealth(client);
            if (hp <= 20) { PrintToChat(client, "%s \x02Pas assez de HP pour Blood Rush.", PLUGIN_TAG); g_fAbilReady[client] = now; return; }
            SetEntityHealth(client, hp - 20);
            g_bBerserkAbil[client] = true;
            g_fBerserkAbEnd[client] = now + 3.0;
            SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", 2.0);
            CreateTimer(3.0, Timer_BerserkAbilEnd, client);
            PrintToChat(client, "%s \x02Blood Rush !\x01 -20HP → x2 speed x2 dmg 3s", PLUGIN_TAG);
        }
        case CLASS_PYRO:
        {
            g_fPyroZone[client][0] = pos[0];
            g_fPyroZone[client][1] = pos[1];
            g_fPyroZone[client][2] = pos[2];
            g_fPyroZoneEnd[client] = now + 5.0;
            VFX_Ring(pos, 255, 80, 0, 130.0, 0.5);
            PrintToChat(client, "%s \x04Fire Zone !\x01 zone de feu 5s", PLUGIN_TAG);
        }
        case CLASS_SNIPER:
        {
            g_bSniperEagle[client] = true;
            PrintToChat(client, "%s \x04Eagle Eye !\x01 prochain tir = kill instantané", PLUGIN_TAG);
        }
        case CLASS_REVENANT:
        {
            int nearest = FindNearestZombie(client, 300.0);
            if (nearest == -1) { PrintToChat(client, "%s Aucun zombie à portée.", PLUGIN_TAG); g_fAbilReady[client] = now; return; }
            SDKHooks_TakeDamage(nearest, client, client, 80.0, DMG_GENERIC);
            int hp = GetClientHealth(client);
            int mhp = Classes_GetMaxHP(client);
            int nhp = hp + 50;
            if (nhp > mhp) nhp = mhp;
            SetEntityHealth(client, nhp);
            VFX_Ring(pos, 180, 0, 255, 60.0, 0.3);
            PrintToChat(client, "%s \x04Soul Drain !\x01 +%d HP", PLUGIN_TAG, nhp - hp);
        }
        case CLASS_BRAWLER:
        {
            DealAoE(client, pos, 300.0, 80.0);
            KnockbackZombies(client, pos, 300.0, 900.0, 280.0);
            VFX_Ring(pos, 100, 200, 255, 300.0, 0.4);
            VFX_Ring(pos, 100, 200, 255, 150.0, 0.3);
            PrintToChat(client, "%s \x04Shockwave !\x01", PLUGIN_TAG);
        }
        case CLASS_SHADOW:
        {
            g_bShadowPhase[client] = true;
            g_fShadowPhEnd[client] = now + 1.5;
            PrintToChat(client, "%s \x04Phase Shift !\x01 invincible 1.5s", PLUGIN_TAG);
        }
        case CLASS_ENGINEER:
        {
            if (g_iEngMineCount[client] >= 3)
            {
                PrintToChat(client, "%s \x02Maximum de mines atteint (3/3).", PLUGIN_TAG);
                g_fAbilReady[client] = now;
                return;
            }
            int mEnt = CreateEntityByName("env_sprite");
            if (mEnt == -1) return;
            char col[16];
            FormatEx(col, sizeof(col), "255 200 0");
            DispatchKeyValue(mEnt, "model", "sprites/glow01.vmt");
            DispatchKeyValue(mEnt, "rendercolor", col);
            DispatchKeyValue(mEnt, "renderamt", "220");
            DispatchKeyValue(mEnt, "rendermode", "5");
            DispatchKeyValue(mEnt, "scale", "0.4");
            DispatchKeyValue(mEnt, "spawnflags", "1");
            DispatchSpawn(mEnt);
            float mpos[3];
            mpos[0] = pos[0]; mpos[1] = pos[1]; mpos[2] = pos[2] + 5.0;
            TeleportEntity(mEnt, mpos, NULL_VECTOR, NULL_VECTOR);
            g_iEngMines[client][g_iEngMineCount[client]] = EntIndexToEntRef(mEnt);
            g_iEngMineCount[client]++;
            PrintToChat(client, "%s \x04Mine déployée\x01 (%d/3)", PLUGIN_TAG, g_iEngMineCount[client]);
        }
        case CLASS_WARLORD:
        {
            float t = now + 5.0;
            for (int j = 1; j <= MaxClients; j++)
            {
                if (!IsClientInGame(j) || !IsPlayerAlive(j) || Zombie_IsZombie(j)) continue;
                float p2[3];
                GetEntPropVector(j, Prop_Send, "m_vecOrigin", p2);
                if (GetVectorDistance(pos, p2) <= 350.0)
                {
                    g_bWarCryBuff[j] = true;
                    g_fWarCryEnd[j]  = t;
                }
            }
            VFX_Ring(pos, 255, 100, 0, 350.0, 0.5);
            PrintToChatAll("%s \x04%N\x01 lance \x05War Cry !\x01 alliés +30%% dmg 5s", PLUGIN_TAG, client);
        }
        case CLASS_DEATHBRINGER:
        {
            if (g_iDeathCharges[client] == 0)
            {
                PrintToChat(client, "%s \x02Pas de charges. Tue des zombies d'abord.", PLUGIN_TAG);
                g_fAbilReady[client] = now;
                return;
            }
            g_bDeathStrike[client] = true;
            g_fDeathStrEnd[client] = now + 3.0;
            PrintToChat(client, "%s \x04Death Strike !\x01 prochain 3s → x%.1f dmg (%d charges)",
                PLUGIN_TAG, float(1 + g_iDeathCharges[client]) * 0.5 + 1.0, g_iDeathCharges[client]);
            g_iDeathCharges[client] = 0;
        }
        case CLASS_TITAN:
        {
            g_bTitanFortress[client] = true;
            g_fTitanFortEnd[client]  = now + 4.0;
            SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", 0.0);
            VFX_Ring(pos, 200, 200, 255, 80.0, 0.5);
            PrintToChat(client, "%s \x04Fortress !\x01 immobile + invincible 4s", PLUGIN_TAG);
        }
    }
}

static void Class_UseUltimate(int client)
{
    int cls = g_iClass[client];
    float now = GetGameTime();
    g_fUltReady[client] = now + g_fCDUltimate[cls];

    float pos[3];
    GetEntPropVector(client, Prop_Send, "m_vecOrigin", pos);

    switch (view_as<ClassType>(cls))
    {
        case CLASS_SOLDAT:
        {
            g_bIronSkin[client]    = true;
            g_fIronSkinEnd[client] = now + 3.0;
            VFX_Ring(pos, 80, 200, 255, 80.0, 0.5);
            PrintToChat(client, "%s \x04Combat Shield !\x01 -80%% dmg 3s", PLUGIN_TAG);
        }
        case CLASS_RUNNER:
        {
            float eyePos[3], angles[3], endPos[3];
            GetClientEyePosition(client, eyePos);
            GetClientEyeAngles(client, angles);
            Handle trace = TR_TraceRayFilterEx(eyePos, angles, MASK_SOLID, RayType_Infinite,
                TraceFilter_NoPlayers, client);
            TR_GetEndPosition(endPos, trace);
            delete trace;
            float dir[3];
            MakeVectorFromPoints(eyePos, endPos, dir);
            NormalizeVector(dir, dir);
            endPos[0] -= dir[0] * 30.0;
            endPos[1] -= dir[1] * 30.0;
            endPos[2] -= dir[2] * 30.0;
            TeleportEntity(client, endPos, NULL_VECTOR, NULL_VECTOR);
            VFX_Ring(endPos, 100, 180, 255, 60.0, 0.4);
            PrintToChat(client, "%s \x04Blink !\x01", PLUGIN_TAG);
        }
        case CLASS_MEDIC:
        {
            int healed = 0;
            for (int j = 1; j <= MaxClients; j++)
            {
                if (!IsClientInGame(j) || !IsPlayerAlive(j) || Zombie_IsZombie(j)) continue;
                float p2[3];
                GetEntPropVector(j, Prop_Send, "m_vecOrigin", p2);
                if (GetVectorDistance(pos, p2) > 400.0 && j != client) continue;
                int hp = GetClientHealth(j);
                int mhp = Classes_GetMaxHP(j);
                int nhp = hp + 80;
                if (nhp > mhp) nhp = mhp;
                SetEntityHealth(j, nhp);
                healed++;
            }
            VFX_Ring(pos, 80, 255, 120, 400.0, 0.6);
            PrintToChatAll("%s \x04%N\x01 \x05Mass Heal !\x01 %d joueurs soignés +80HP", PLUGIN_TAG, client, healed);
        }
        case CLASS_GUNNER:
        {
            g_bGunnerSup[client] = true;
            g_fGunnerSupEnd[client] = now + 8.0;
            PrintToChat(client, "%s \x04Suppression !\x01 munitions infinies 8s", PLUGIN_TAG);
        }
        case CLASS_JUGGERNAUT:
        {
            g_bUnstoppable[client] = true;
            g_fUnstopEnd[client]   = now + 5.0;
            VFX_Ring(pos, 100, 180, 255, 100.0, 0.6);
            VFX_Ring(pos, 100, 180, 255, 60.0, 0.4);
            PrintToChat(client, "%s \x04UNSTOPPABLE !\x01 invincible 5s", PLUGIN_TAG);
        }
        case CLASS_BERSERKER:
        {
            g_bBerserkUlt[client]    = true;
            g_fBerserkUltEnd[client] = now + 6.0;
            SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", 1.9);
            CreateTimer(6.0, Timer_BerserkUltEnd, client);
            VFX_Ring(pos, 255, 30, 30, 100.0, 0.5);
            PrintToChatAll("%s \x04%N\x01 entre en \x02RAMPAGE !\x01 ×3 dmg + ×1.9 speed 6s", PLUGIN_TAG, client);
        }
        case CLASS_PYRO:
        {
            DealAoE(client, pos, 400.0, 200.0);
            KnockbackZombies(client, pos, 400.0, 1100.0, 350.0);
            VFX_Ring(pos, 255, 80, 0, 400.0, 0.7);
            VFX_Ring(pos, 255, 150, 0, 200.0, 0.5);
            VFX_Ring(pos, 255, 50,  0, 100.0, 0.3);
            PrintToChatAll("%s \x04%N\x01 déclenche \x02INFERNO !\x01", PLUGIN_TAG, client);
        }
        case CLASS_SNIPER:
        {
            g_bSniperBullet[client] = true;
            g_fSniperBTEnd[client]  = now + 5.0;
            VFX_Ring(pos, 200, 200, 255, 350.0, 0.6);
            PrintToChatAll("%s \x04%N\x01 active \x05Bullet Time !\x01 zombies ralentis 5s", PLUGIN_TAG, client);
        }
        case CLASS_REVENANT:
        {
            g_bRevenantEmb[client] = true;
            g_fRevenantEEnd[client] = now + 4.0;
            VFX_Ring(pos, 180, 0, 255, 80.0, 0.5);
            PrintToChat(client, "%s \x04Death's Embrace !\x01 invincible 4s + kills = +30HP", PLUGIN_TAG);
        }
        case CLASS_BRAWLER:
        {
            DealAoE(client, pos, 400.0, 150.0);
            SlowZombies(pos, 400.0, 0.3);
            CreateTimer(3.0, Timer_RestoreZombieSpeeds, 0);
            KnockbackZombies(client, pos, 400.0, 700.0, 400.0);
            VFX_Ring(pos, 100, 200, 255, 400.0, 0.6);
            VFX_Ring(pos, 100, 200, 255, 200.0, 0.4);
            PrintToChatAll("%s \x04%N\x01 GROUND SLAM !\x01 zone slow 3s", PLUGIN_TAG, client);
        }
        case CLASS_SHADOW:
        {
            g_bShadowWalk[client] = true;
            g_fShadowWkEnd[client] = now + 4.0;
            SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", 2.0);
            VFX_Ring(pos, 100, 100, 255, 60.0, 0.4);
            PrintToChat(client, "%s \x04Ghost Walk !\x01 invincible + ×2 speed 4s", PLUGIN_TAG);
        }
        case CLASS_ENGINEER:
        {
            if (g_iEngMineCount[client] == 0)
            {
                PrintToChat(client, "%s Aucune mine à déclencher.", PLUGIN_TAG);
                g_fUltReady[client] = now;
                return;
            }
            for (int m = g_iEngMineCount[client] - 1; m >= 0; m--)
            {
                int mEnt = EntRefToEntIndex(g_iEngMines[client][m]);
                float mpos[3];
                if (mEnt != INVALID_ENT_REFERENCE && IsValidEdict(mEnt))
                    GetEntPropVector(mEnt, Prop_Data, "m_vecAbsOrigin", mpos);
                else
                {
                    mpos[0] = pos[0]; mpos[1] = pos[1]; mpos[2] = pos[2];
                }
                Eng_ExplodeMine(client, m, mpos);
            }
            PrintToChatAll("%s \x04%N\x01 déclenche \x02SENTRY BURST !\x01", PLUGIN_TAG, client);
        }
        case CLASS_WARLORD:
        {
            Revive_ReviveAll();
            for (int j = 1; j <= MaxClients; j++)
            {
                if (!IsClientInGame(j) || !IsPlayerAlive(j) || Zombie_IsZombie(j)) continue;
                int hp = GetClientHealth(j);
                int mhp = Classes_GetMaxHP(j);
                int nhp = hp + 50;
                if (nhp > mhp) nhp = mhp;
                SetEntityHealth(j, nhp);
            }
            VFX_Ring(pos, 255, 150, 0, 400.0, 0.7);
            PrintToChatAll("%s \x04%N\x01 lance \x05RALLY !\x01 tous relevés + +50HP", PLUGIN_TAG, client);
        }
        case CLASS_DEATHBRINGER:
        {
            DealAoE(client, pos, 400.0, 400.0);
            KnockbackZombies(client, pos, 400.0, 1200.0, 500.0);
            VFX_Ring(pos, 255, 50, 50, 400.0, 0.8);
            VFX_Ring(pos, 255, 100, 0, 300.0, 0.6);
            VFX_Ring(pos, 255, 200, 0, 200.0, 0.5);
            PrintToChatAll("%s \x04%N\x01 déclenche \x02ANNIHILATION !\x01", PLUGIN_TAG, client);
        }
        case CLASS_TITAN:
        {
            DealAoE(client, pos, 450.0, 300.0);
            KnockbackZombies(client, pos, 450.0, 1500.0, 450.0);
            VFX_Ring(pos, 200, 200, 255, 450.0, 0.9);
            VFX_Ring(pos, 180, 180, 255, 300.0, 0.7);
            VFX_Ring(pos, 150, 150, 255, 150.0, 0.5);
            PrintToChatAll("%s \x04%N\x01 déclenche \x02CATACLYSM !\x01 tout est repoussé", PLUGIN_TAG, client);
        }
    }
}

static void DealAoE(int inflictor, float center[3], float radius, float dmg)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !Zombie_IsZombie(i)) continue;
        float zp[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", zp);
        if (GetVectorDistance(center, zp) <= radius)
            SDKHooks_TakeDamage(i, inflictor, inflictor, dmg, DMG_BLAST);
    }
}

static void KnockbackZombies(int attacker, float center[3], float radius, float force, float upForce)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !Zombie_IsZombie(i)) continue;
        float zp[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", zp);
        if (GetVectorDistance(center, zp) > radius) continue;
        float dir[3], vel[3];
        SubtractVectors(zp, center, dir);
        dir[2] = 0.0;
        NormalizeVector(dir, dir);
        vel[0] = dir[0] * force;
        vel[1] = dir[1] * force;
        vel[2] = upForce;
        TeleportEntity(i, NULL_VECTOR, NULL_VECTOR, vel);
    }
}

static void SlowZombies(float center[3], float radius, float speedMult)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !Zombie_IsZombie(i)) continue;
        float zp[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", zp);
        if (GetVectorDistance(center, zp) <= radius)
            SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue", speedMult);
    }
}

static void VFX_Ring(float pos[3], int r, int g, int b, float radius, float life)
{
    if (g_iBeamSprite <= 0) return;
    int col[4]; col[0]=r; col[1]=g; col[2]=b; col[3]=200;
    TE_SetupBeamRingPoint(pos, 5.0, radius,
        g_iBeamSprite, g_iBeamSprite, 0, 10, life, 4.0, 0.0, col, 0, 0);
    TE_SendToAll();
}

static int FindNearestZombie(int client, float maxDist)
{
    float pos[3];
    GetEntPropVector(client, Prop_Send, "m_vecOrigin", pos);
    int best = -1;
    float bestDist = maxDist + 1.0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !Zombie_IsZombie(i)) continue;
        float zp[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", zp);
        float d = GetVectorDistance(pos, zp);
        if (d < bestDist) { bestDist = d; best = i; }
    }
    return best;
}

static void Eng_ExplodeMine(int owner, int slot, float mpos[3])
{
    int mEnt = EntRefToEntIndex(g_iEngMines[owner][slot]);
    if (mEnt != INVALID_ENT_REFERENCE && IsValidEdict(mEnt))
        RemoveEdict(mEnt);

    for (int k = slot; k < g_iEngMineCount[owner] - 1; k++)
        g_iEngMines[owner][k] = g_iEngMines[owner][k+1];
    g_iEngMineCount[owner]--;

    DealAoE(owner, mpos, 180.0, 250.0);
    KnockbackZombies(owner, mpos, 180.0, 700.0, 200.0);
    VFX_Ring(mpos, 255, 150, 0, 180.0, 0.4);
    VFX_Ring(mpos, 255, 80,  0, 100.0, 0.3);
}

public bool TraceFilter_NoPlayers(int entity, int contentsMask, any data)
{
    return entity != data && (entity < 1 || entity > MaxClients);
}

public Action Timer_ResetSpeed(Handle timer, any client)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client) || Zombie_IsZombie(client)) return Plugin_Handled;
    if (!g_bHasClass[client]) return Plugin_Handled;
    int cls = g_iClass[client];
    float spd = (cls == view_as<int>(CLASS_RUNNER)) ? 1.25 :
                (cls == view_as<int>(CLASS_TITAN))  ? 0.70 : 1.0;
    if (!g_bShadowWalk[client])
        SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", spd);
    return Plugin_Handled;
}

public Action Timer_BerserkAbilEnd(Handle timer, any client)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client)) return Plugin_Handled;
    g_bBerserkAbil[client] = false;
    return Plugin_Handled;
}

public Action Timer_BerserkUltEnd(Handle timer, any client)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client)) return Plugin_Handled;
    g_bBerserkUlt[client] = false;
    return Plugin_Handled;
}

public Action Timer_RestoreZombieSpeeds(Handle timer, any data)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !Zombie_IsZombie(i)) continue;
        int zt = view_as<int>(Zombie_GetType(i));
        SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue", g_fZombieSpeed[zt] / 250.0);
    }
    return Plugin_Handled;
}

bool Classes_Buy(int client, ClassType cls)
{
    if (g_bHasClass[client])
    {
        PrintToChat(client, "%s \x02Tu as déjà une classe !", PLUGIN_TAG);
        return false;
    }

    int idx  = view_as<int>(cls);
    int tier = g_iClassTier[idx];

    if (!g_bTierUnlocked[tier])
    {
        PrintToChat(client, "%s \x02Tier %d non débloqué — survie le boss wave %d d'abord !",
            PLUGIN_TAG, tier, (tier - 1) * 5);
        return false;
    }

    int sf = g_iClassSF[idx];
    if (sf > 0 && g_iSoulFrag[client] < sf)
    {
        PrintToChat(client, "%s \x02Soul Fragments insuffisants\x01 — besoin: \x05%d\x01, tu as: \x05%d\x01.",
            PLUGIN_TAG, sf, g_iSoulFrag[client]);
        return false;
    }

    if (!Economy_Spend(client, g_iClassCost[idx])) return false;

    g_iSoulFrag[client] -= sf;
    g_bHasClass[client]  = true;
    g_iClass   [client]  = idx;

    Classes_ApplyNow(client);

    PrintToChat(client, "%s \x04[%s]\x01 activée !  Bind: \x05bind q +ability\x01  \x05bind e +ultimate",
        PLUGIN_TAG, g_sClassName[idx]);
    return true;
}

void Classes_ApplyNow(int client)
{
    if (!IsValidClient(client) || !IsPlayerAlive(client)) return;
    if (!g_bHasClass[client]) return;

    Classes_ApplyStats(client);

    if (Classes_HasWeapon(client) || Classes_HasPistol(client))
        Classes_GiveStoredWeapon(client);
}

static void SetClassHP(int client, int hp)
{
    g_iMaxHP[client] = hp;
    SetEntProp(client, Prop_Data, "m_iMaxHealth", hp);
    SetEntityHealth(client, hp);
}

static void Classes_ApplyStats(int client)
{
    switch (view_as<ClassType>(g_iClass[client]))
    {
        case CLASS_SOLDAT:    { SetClassHP(client, 150); }
        case CLASS_RUNNER:    { SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", 1.25); }
        case CLASS_JUGGERNAUT:{ SetClassHP(client, 250); }
        case CLASS_BRAWLER:   { SetClassHP(client, 180); }
        case CLASS_TITAN:
        {
            SetClassHP(client, 350);
            SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", 0.70);
        }
    }
}

void Classes_ReapplyOnSpawn(int client)
{
    if (!g_bHasClass[client]) return;

    g_bIronSkin[client]     = false;
    g_bUnstoppable[client]  = false;
    g_bBerserkAbil[client]  = false;
    g_bBerserkUlt[client]   = false;
    g_bBerserkRage[client]  = false;
    g_bShadowPhase[client]  = false;
    g_bShadowWalk[client]   = false;
    g_bRevenantEmb[client]  = false;
    g_bTitanFortress[client]= false;
    g_bGunnerOvr[client]    = false;
    g_bGunnerSup[client]    = false;
    g_bSniperEagle[client]  = false;
    g_bSniperBullet[client] = false;
    g_iEngMineCount[client] = 0;

    Classes_ApplyStats(client);
    CreateTimer(0.2, Timer_Classes_GiveWeapon, client);
}

bool Classes_BuyWeapon(int client, int idx)
{
    if (idx < 0 || idx >= WEAPON_COUNT) return false;
    if (!Economy_Spend(client, g_iWpnCost[idx])) return false;

    if (g_iWpnSlot[idx] == 0)
    {
        strcopy(g_sWeapon[client], sizeof(g_sWeapon[]), g_sWpnClassname[idx]);
        if (IsValidClient(client) && IsPlayerAlive(client))
        {
            int primary = GetPlayerWeaponSlot(client, 0);
            if (primary != -1) { RemovePlayerItem(client, primary); RemoveEdict(primary); }
            GivePlayerItem(client, g_sWpnClassname[idx]);
            CreateTimer(0.1, Timer_Classes_RefillAmmo, client);
        }
    }
    else
    {
        strcopy(g_sPistol[client], sizeof(g_sPistol[]), g_sWpnClassname[idx]);
        if (IsValidClient(client) && IsPlayerAlive(client))
        {
            int secondary = GetPlayerWeaponSlot(client, 1);
            if (secondary != -1) { RemovePlayerItem(client, secondary); RemoveEdict(secondary); }
            GivePlayerItem(client, g_sWpnClassname[idx]);
        }
    }
    PrintToChat(client, "%s \x04%s\x01 achetée.", PLUGIN_TAG, g_sWpnName[idx]);
    return true;
}

void Classes_GiveStoredWeapon(int client)
{
    if (!IsValidClient(client) || !IsPlayerAlive(client)) return;
    if (g_sWeapon[client][0] != '\0')
    {
        int primary = GetPlayerWeaponSlot(client, 0);
        if (primary != -1) { RemovePlayerItem(client, primary); RemoveEdict(primary); }
        GivePlayerItem(client, g_sWeapon[client]);
    }
    {
        int secondary = GetPlayerWeaponSlot(client, 1);
        if (secondary != -1) { RemovePlayerItem(client, secondary); RemoveEdict(secondary); }
        GivePlayerItem(client, (g_sPistol[client][0] != '\0') ? g_sPistol[client] : "weapon_elite");
    }
    CreateTimer(0.1, Timer_Classes_RefillAmmo, client);
}

void Classes_RefillAmmo(int client)
{
    if (!IsValidClient(client) || !IsPlayerAlive(client)) return;
    int wpn = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    if (wpn != -1)
    {
        SetEntProp(wpn, Prop_Send, "m_iClip1", 999);
        SetEntProp(wpn, Prop_Send, "m_iClip2", 999);
    }
    for (int i = 1; i <= 12; i++)
        SetEntProp(client, Prop_Send, "m_iAmmo", 250, _, i);
}

public Action Hook_ClassDmgEagleEye(int victim, int &attacker, int &inflictor,
                                     float &damage, int &damagetype)
{
    if (!Zombie_IsZombie(victim)) return Plugin_Continue;
    if (attacker < 1 || attacker > MaxClients || !IsClientInGame(attacker)) return Plugin_Continue;
    if (!Classes_Is(attacker, CLASS_SNIPER)) return Plugin_Continue;
    if (!g_bSniperEagle[attacker]) return Plugin_Continue;

    g_bSniperEagle[attacker] = false;
    damage = 99999.0;
    PrintToChat(attacker, "%s \x04Eagle Eye\x01 — kill instantané !", PLUGIN_TAG);
    return Plugin_Changed;
}

bool Classes_HasClass(int client)          { return g_bHasClass[client]; }
int  Classes_GetClass(int client)          { return g_iClass[client]; }
bool Classes_Is(int client, ClassType cls) { return g_bHasClass[client] && g_iClass[client] == view_as<int>(cls); }
int  Classes_GetMaxHP(int client)          { return g_iMaxHP[client] > 0 ? g_iMaxHP[client] : 100; }
bool Classes_HasWeapon(int client)         { return g_sWeapon[client][0] != '\0'; }
bool Classes_HasPistol(int client)         { return g_sPistol[client][0] != '\0'; }
int  Classes_GetSoulFrags(int client)      { return g_iSoulFrag[client]; }
bool Classes_IsTierUnlocked(int tier)      { return (tier >= 1 && tier <= 4) ? g_bTierUnlocked[tier] : false; }
int  Classes_GetDeathCharges(int client)   { return g_iDeathCharges[client]; }

void Classes_GetClassName(int idx, char[] buf, int size) { strcopy(buf, size, g_sClassName[idx]); }
void Classes_GetClassDesc(int idx, char[] buf, int size) { strcopy(buf, size, g_sClassDesc[idx]); }
int  Classes_GetClassCost(int idx)  { return g_iClassCost[idx]; }
int  Classes_GetClassSF(int idx)    { return g_iClassSF[idx]; }
int  Classes_GetClassTier(int idx)  { return g_iClassTier[idx]; }

void Classes_GetWpnName(int idx, char[] buf, int size) { strcopy(buf, size, g_sWpnName[idx]); }
int  Classes_GetWpnCost(int idx)    { return g_iWpnCost[idx]; }
int  Classes_GetWpnSlot(int idx)    { return g_iWpnSlot[idx]; }

bool Classes_IsWpnEquipped(int client, int idx)
{
    if (g_iWpnSlot[idx] == 0)
        return g_sWeapon[client][0] != '\0' && StrEqual(g_sWeapon[client], g_sWpnClassname[idx]);
    else
        return g_sPistol[client][0] != '\0' && StrEqual(g_sPistol[client], g_sWpnClassname[idx]);
}

void Classes_PrintInfo(int client)
{
    if (g_bHasClass[client])
    {
        float abRem = g_fAbilReady[client] - GetGameTime();
        float utRem = g_fUltReady[client]  - GetGameTime();
        if (abRem < 0.0) abRem = 0.0;
        if (utRem < 0.0) utRem = 0.0;
        PrintToChat(client, "%s Classe: \x04%s\x01  SF: \x05%d\x01  Q: \x04%.0fs\x01  E: \x04%.0fs\x01",
            PLUGIN_TAG, g_sClassName[g_iClass[client]], g_iSoulFrag[client], abRem, utRem);
    }
    else
        PrintToChat(client, "%s Pas de classe | SF: \x05%d\x01", PLUGIN_TAG, g_iSoulFrag[client]);
}

public Action Timer_Classes_RefillAmmo(Handle timer, any client)
{
    if (!IsValidClient(client) || IsFakeClient(client) || !IsPlayerAlive(client)) return Plugin_Handled;
    Classes_RefillAmmo(client);
    return Plugin_Handled;
}

public Action Timer_Classes_GiveWeapon(Handle timer, any client)
{
    if (!IsValidClient(client) || IsFakeClient(client) || !IsPlayerAlive(client)) return Plugin_Handled;
    Classes_GiveStoredWeapon(client);
    return Plugin_Handled;
}

void Classes_ResetClient(int client)
{
    g_bHasClass[client]      = false;
    g_iClass   [client]      = 0;
    g_iMaxHP   [client]      = 0;
    g_sWeapon  [client][0]   = '\0';
    g_sPistol  [client][0]   = '\0';
    g_fAbilReady[client]     = 0.0;
    g_fUltReady [client]     = 0.0;
    g_bIronSkin[client]      = false;
    g_bUnstoppable[client]   = false;
    g_bBerserkAbil[client]   = false;
    g_bBerserkUlt[client]    = false;
    g_bBerserkRage[client]   = false;
    g_bShadowPhase[client]   = false;
    g_bShadowWalk[client]    = false;
    g_bRevenantUsed[client]  = false;
    g_bRevenantEmb[client]   = false;
    g_bSniperEagle[client]   = false;
    g_bSniperBullet[client]  = false;
    g_bDeathStrike[client]   = false;
    g_iDeathCharges[client]  = 0;
    g_bTitanFortress[client] = false;
    g_bGunnerOvr[client]     = false;
    g_bGunnerSup[client]     = false;
    g_bWarCryBuff[client]    = false;
    g_iEngMineCount[client]  = 0;
}

void Classes_ResetAll()
{
    for (int i = 1; i <= MaxClients; i++)
        Classes_ResetClient(i);
}

void Classes_FullReset()
{
    Classes_ResetAll();
    g_bTierUnlocked[1] = true;
    g_bTierUnlocked[2] = false;
    g_bTierUnlocked[3] = false;
    g_bTierUnlocked[4] = false;
    for (int i = 1; i <= MaxClients; i++)
        g_iSoulFrag[i] = 0;
}
