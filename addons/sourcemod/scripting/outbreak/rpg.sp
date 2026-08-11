
#if !defined _outbreak_included
    #include <outbreak>
#endif

#define RPG_COUNT 26

enum RPGUpgrade
{
    RPG_ANTIFLASH = 0,
    RPG_ARMOR_PLUS,
    RPG_FIRE_BULLETS,
    RPG_PARA_BULLETS,
    RPG_BIG_MAG,
    RPG_MOLOTOV,
    RPG_PARA_KNIFE,
    RPG_DMG_PLUS,
    RPG_FAST_TRIGGER,
    RPG_TEARGAS,
    RPG_PARA_NADE,
    RPG_IMPULSE,
    RPG_INVIS,
    RPG_MINI,
    RPG_MIRROR,
    RPG_MEDIC,
    RPG_FAST_RELOAD,
    RPG_RECOIL_RES,
    RPG_FALL_REDUCE,
    RPG_REGEN_HP,
    RPG_REGEN_NADE,
    RPG_REGEN_AMMO,
    RPG_REGEN_ARMOR,
    RPG_JUMP_PLUS,
    RPG_VAMPIRE,
    RPG_HP_PLUS
}

static char g_sRPGName[RPG_COUNT][32] = {
    "Anti-Flash",
    "Armure+",
    "Balles Incendiaires",
    "Balles Paralysantes",
    "Chargeur Ameliore",
    "Cocktail Molotov",
    "Couteau Paralysant",
    "Degats+",
    "Gachette Rapide",
    "Gaz Lacrymogene",
    "Grenade Paralysante",
    "Impulsion",
    "Invisibilite",
    "Miniaturisation",
    "Miroir (Mirror DMG)",
    "Medecin",
    "Pro du Rechargement",
    "Resistance Recul",
    "Chute Amortie",
    "Regeneration Vie",
    "Regeneration Grenade",
    "Regeneration Munitions",
    "Regeneration Armure",
    "Saut+",
    "Vampire",
    "Vie+"
};

static int g_iRPGMaxLevel[RPG_COUNT] = {
     5,   10,   5,   8,  10,   3,   8,  10,  10,   3,   5,   8,   8,   5,   8,   8,  10,   8,   8,  10,   8,  10,  10,   8,  10,  15
};

static int g_iRPGBaseCost[RPG_COUNT] = {
    250, 200, 450, 400, 200, 600, 350, 350, 350, 550, 450, 300, 500, 250, 400, 500, 250, 200, 150, 300, 350, 200, 200, 350, 400, 250
};

static int g_iRPGCostInc[RPG_COUNT] = {
    100, 100, 130, 110,  90, 250, 110, 120, 110, 250, 140, 100, 140, 100, 120, 140,  90,  80,  60, 100, 120,  75,  75, 110, 110,  90
};

static int   g_iRPGLevel    [MAXPLAYERS + 1][RPG_COUNT];
static int   g_iRPGMaxHP    [MAXPLAYERS + 1];
static float g_fNadeRegenCD [MAXPLAYERS + 1];
static float g_fRPGSlowEnd  [MAXPLAYERS + 1];
static float g_fZombieTintEnd[MAXPLAYERS + 1];

static int g_iOfsFlashDur   = -1;
static int g_iOfsFlashAlpha = -1;
static int g_iOfsModelScale = -1;

static Handle g_hRPGTick = null;

void RPG_Init()
{
    RegConsoleCmd("sm_rpg", RPG_CmdOpen, "Ouvre le menu RPG Upgrades");

    HookEvent("player_jump",        RPG_OnPlayerJump);
    HookEvent("hegrenade_detonate", RPG_OnHEDetonate);
    HookEvent("flashbang_detonate", RPG_OnFlashDetonate);

    g_iOfsFlashDur   = FindSendPropInfo("CCSPlayer", "m_flFlashDuration");
    g_iOfsFlashAlpha = FindSendPropInfo("CCSPlayer", "m_flFlashMaxAlpha");
    g_iOfsModelScale = FindSendPropInfo("CCSPlayer", "m_flModelScale");
}

void RPG_StartTick()
{
    if (g_hRPGTick != null) delete g_hRPGTick;
    g_hRPGTick = CreateTimer(0.5, Timer_RPGTick, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

public Action RPG_CmdOpen(int client, int args)
{
    if (client < 1 || client > MaxClients) return Plugin_Handled;
    if (Zombie_IsZombie(client)) return Plugin_Handled;
    RPG_Open(client);
    return Plugin_Handled;
}

int RPG_NextCost(int client, int upgrade)
{
    int lvl = g_iRPGLevel[client][upgrade];
    return g_iRPGBaseCost[upgrade] + lvl * g_iRPGCostInc[upgrade];
}

int RPG_SellRefund(int client, int upgrade)
{
    int lvl = g_iRPGLevel[client][upgrade];
    if (lvl <= 0) return 0;
    int paidForLastLevel = g_iRPGBaseCost[upgrade] + (lvl - 1) * g_iRPGCostInc[upgrade];
    return paidForLastLevel / 2;
}

void RPG_Open(int client)
{
    Menu menu = new Menu(RPG_MainMenuHandler);

    char title[64];
    FormatEx(title, sizeof(title), "RPG Upgrades  —  %d credits", Economy_GetCredits(client));
    menu.SetTitle(title);

    menu.AddItem("buy",  "Acheter un upgrade");
    menu.AddItem("sell", "Vendre un upgrade (50%% remboursement)");
    menu.AddItem("view", "Mes upgrades");

    menu.Display(client, 0);
}

public int RPG_MainMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_End) { delete menu; return 0; }
    if (action != MenuAction_Select) return 0;

    int client = param1;
    char idx[8];
    menu.GetItem(param2, idx, sizeof(idx));

    if (StrEqual(idx, "buy"))
        RPG_OpenBuy(client);
    else if (StrEqual(idx, "sell"))
        RPG_OpenSell(client);
    else if (StrEqual(idx, "view"))
        RPG_OpenView(client);

    return 0;
}

void RPG_OpenBuy(int client)
{
    Menu menu = new Menu(RPG_BuyMenuHandler);

    char title[64];
    FormatEx(title, sizeof(title), "Acheter  —  %d credits", Economy_GetCredits(client));
    menu.SetTitle(title);

    for (int i = 0; i < RPG_COUNT; i++)
    {
        int  lvl    = g_iRPGLevel[client][i];
        int  maxLvl = g_iRPGMaxLevel[i];
        bool maxed  = (lvl >= maxLvl);
        int  cost   = RPG_NextCost(client, i);

        char item[72];
        if (maxed)
            FormatEx(item, sizeof(item), "%s  [MAX %d/%d]", g_sRPGName[i], lvl, maxLvl);
        else
            FormatEx(item, sizeof(item), "%s  %d/%d  — %d cr", g_sRPGName[i], lvl, maxLvl, cost);

        char sidx[4];
        FormatEx(sidx, sizeof(sidx), "%d", i);
        menu.AddItem(sidx, item, maxed ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
    }

    menu.ExitBackButton = true;
    menu.Display(client, 0);
}

public int RPG_BuyMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_End)        { delete menu; return 0; }
    if (action == MenuAction_Cancel)     { if (param2 == MenuCancel_ExitBack) RPG_Open(param1); return 0; }
    if (action != MenuAction_Select)     return 0;

    int client = param1;
    char idx[4];
    menu.GetItem(param2, idx, sizeof(idx));
    int upgrade = StringToInt(idx);
    if (upgrade < 0 || upgrade >= RPG_COUNT) return 0;

    int lvl    = g_iRPGLevel[client][upgrade];
    int maxLvl = g_iRPGMaxLevel[upgrade];
    int cost   = RPG_NextCost(client, upgrade);

    if (lvl >= maxLvl)
        PrintToChat(client, "%s \x02%s\x01 est déjà au niveau max.", PLUGIN_TAG, g_sRPGName[upgrade]);
    else if (!Economy_Spend(client, cost))
        PrintToChat(client, "%s Pas assez de crédits (\x02%d\x01 requis).", PLUGIN_TAG, cost);
    else
    {
        g_iRPGLevel[client][upgrade]++;
        int newLvl   = g_iRPGLevel[client][upgrade];
        int nextCost = RPG_NextCost(client, upgrade);

        if (newLvl >= maxLvl)
            PrintToChat(client, "%s \x04%s\x01 → lvl \x05%d/%d\x01 \x02[MAX]\x01",
                PLUGIN_TAG, g_sRPGName[upgrade], newLvl, maxLvl);
        else
            PrintToChat(client, "%s \x04%s\x01 → lvl \x05%d/%d\x01  (prochain : \x05%d cr\x01)",
                PLUGIN_TAG, g_sRPGName[upgrade], newLvl, maxLvl, nextCost);

        if (IsPlayerAlive(client))
            RPG_ApplyImmediate(client, view_as<RPGUpgrade>(upgrade));
    }

    RPG_OpenBuy(client);
    return 0;
}

void RPG_OpenSell(int client)
{
    Menu menu = new Menu(RPG_SellMenuHandler);
    menu.SetTitle("Vendre un upgrade — 50%% remboursé");

    bool hasAny = false;
    for (int i = 0; i < RPG_COUNT; i++)
    {
        int lvl = g_iRPGLevel[client][i];
        if (lvl <= 0) continue;

        int refund = RPG_SellRefund(client, i);
        char item[72];
        FormatEx(item, sizeof(item), "%s  lvl %d  — +%d cr", g_sRPGName[i], lvl, refund);

        char sidx[4];
        FormatEx(sidx, sizeof(sidx), "%d", i);
        menu.AddItem(sidx, item);
        hasAny = true;
    }

    if (!hasAny)
    {
        PrintToChat(client, "%s Aucun upgrade à vendre.", PLUGIN_TAG);
        delete menu;
        RPG_Open(client);
        return;
    }

    menu.ExitBackButton = true;
    menu.Display(client, 0);
}

public int RPG_SellMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_End)    { delete menu; return 0; }
    if (action == MenuAction_Cancel) { if (param2 == MenuCancel_ExitBack) RPG_Open(param1); return 0; }
    if (action != MenuAction_Select) return 0;

    int client = param1;
    char idx[4];
    menu.GetItem(param2, idx, sizeof(idx));
    int upgrade = StringToInt(idx);
    if (upgrade < 0 || upgrade >= RPG_COUNT) return 0;

    int lvl = g_iRPGLevel[client][upgrade];
    if (lvl <= 0)
    {
        PrintToChat(client, "%s Cet upgrade n'est pas acheté.", PLUGIN_TAG);
        RPG_OpenSell(client);
        return 0;
    }

    int refund = RPG_SellRefund(client, upgrade);
    g_iRPGLevel[client][upgrade]--;

    Economy_AddCredits(client, refund);
    PrintToChat(client, "%s \x02%s\x01 revendu (lvl %d→%d)  \x04+%d cr\x01",
        PLUGIN_TAG, g_sRPGName[upgrade], lvl, lvl - 1, refund);

    RPG_OpenSell(client);
    return 0;
}

void RPG_OpenView(int client)
{
    Menu menu = new Menu(RPG_ViewMenuHandler);
    menu.SetTitle("Mes Upgrades RPG");

    bool hasAny = false;
    for (int i = 0; i < RPG_COUNT; i++)
    {
        int lvl    = g_iRPGLevel[client][i];
        int maxLvl = g_iRPGMaxLevel[i];
        if (lvl <= 0) continue;

        char item[64];
        if (lvl >= maxLvl)
            FormatEx(item, sizeof(item), "%s  %d/%d  [MAX]", g_sRPGName[i], lvl, maxLvl);
        else
            FormatEx(item, sizeof(item), "%s  %d/%d", g_sRPGName[i], lvl, maxLvl);

        char sidx[4];
        FormatEx(sidx, sizeof(sidx), "%d", i);
        menu.AddItem(sidx, item, ITEMDRAW_DISABLED);
        hasAny = true;
    }

    if (!hasAny)
    {
        PrintToChat(client, "%s Tu n'as pas encore d'upgrades RPG.", PLUGIN_TAG);
        delete menu;
        RPG_Open(client);
        return;
    }

    menu.ExitBackButton = true;
    menu.Display(client, 0);
}

public int RPG_ViewMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_End)    { delete menu; return 0; }
    if (action == MenuAction_Cancel) { if (param2 == MenuCancel_ExitBack) RPG_Open(param1); return 0; }
    return 0;
}

void RPG_ApplyImmediate(int client, RPGUpgrade upg)
{
    int lvl = g_iRPGLevel[client][view_as<int>(upg)];

    switch (upg)
    {
        case RPG_HP_PLUS:
        {
            int newMax = 100 + lvl * 15;
            g_iRPGMaxHP[client] = newMax;
            int hp = GetClientHealth(client);
            if (hp < newMax) SetEntityHealth(client, hp + 15);
        }
        case RPG_ARMOR_PLUS:
        {
            int armor = GetEntProp(client, Prop_Send, "m_ArmorValue");
            int cap   = 200;
            int add   = 20;
            if (armor + add > cap) add = cap - armor;
            if (add > 0) SetEntProp(client, Prop_Send, "m_ArmorValue", armor + add);
        }
        case RPG_BIG_MAG:
        {
            int wpn = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
            if (wpn != -1)
            {
                int clip = GetEntProp(wpn, Prop_Send, "m_iClip1");
                SetEntProp(wpn, Prop_Send, "m_iClip1", RoundToFloor(float(clip) * 1.12));
            }
        }
        case RPG_MOLOTOV:
        {
            GivePlayerItem(client, "weapon_hegrenade");
        }
    }
}

void RPG_ApplyPassive(int client)
{
    if (!IsPlayerAlive(client) || Zombie_IsZombie(client)) return;

    int hpLvl = g_iRPGLevel[client][view_as<int>(RPG_HP_PLUS)];
    g_iRPGMaxHP[client] = 100 + hpLvl * 15;
    if (hpLvl > 0) SetEntityHealth(client, g_iRPGMaxHP[client]);

    int armorLvl = g_iRPGLevel[client][view_as<int>(RPG_ARMOR_PLUS)];
    if (armorLvl > 0)
    {
        int cur = GetEntProp(client, Prop_Send, "m_ArmorValue");
        int cap = 200;
        int add = armorLvl * 20;
        SetEntProp(client, Prop_Send, "m_ArmorValue", (cur + add > cap) ? cap : cur + add);
    }

    if (g_iRPGLevel[client][view_as<int>(RPG_MOLOTOV)] > 0)
        GivePlayerItem(client, "weapon_hegrenade");

    int miniLvl = g_iRPGLevel[client][view_as<int>(RPG_MINI)];
    if (miniLvl > 0 && g_iOfsModelScale > 0)
        SetEntDataFloat(client, g_iOfsModelScale, 1.0 - float(miniLvl) * 0.08, true);

    CreateTimer(0.5, Timer_RPGBigMag, GetClientUserId(client));
}

public Action Timer_RPGBigMag(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (!client || !IsClientInGame(client) || !IsPlayerAlive(client)) return Plugin_Handled;
    int lvl = g_iRPGLevel[client][view_as<int>(RPG_BIG_MAG)];
    if (lvl <= 0) return Plugin_Handled;

    float mult = 1.0 + float(lvl) * 0.12;
    for (int slot = 0; slot <= 1; slot++)
    {
        int wpn = GetPlayerWeaponSlot(client, slot);
        if (wpn == -1) continue;
        int clip = GetEntProp(wpn, Prop_Send, "m_iClip1");
        if (clip > 0)
            SetEntProp(wpn, Prop_Send, "m_iClip1", RoundToFloor(float(clip) * mult));
    }
    return Plugin_Handled;
}

void RPG_OnClientPutInServer(int client)
{
    if (IsFakeClient(client))
        SDKHook(client, SDKHook_OnTakeDamageAlive, RPG_OnZombieTakeDamage);
    else
        SDKHook(client, SDKHook_OnTakeDamageAlive, RPG_OnHumanTakeDamage);
}

public Action RPG_OnZombieTakeDamage(int victim, int &attacker, int &inflictor,
                                      float &damage, int &damagetype)
{
    if (!Zombie_IsZombie(victim)) return Plugin_Continue;
    if (!IsValidClient(attacker) || Zombie_IsZombie(attacker)) return Plugin_Continue;

    int lvl = g_iRPGLevel[attacker][view_as<int>(RPG_DMG_PLUS)];
    if (lvl <= 0) return Plugin_Continue;

    damage *= 1.0 + float(lvl) * 0.08;
    return Plugin_Changed;
}

public Action RPG_OnHumanTakeDamage(int victim, int &attacker, int &inflictor,
                                     float &damage, int &damagetype)
{
    if (Zombie_IsZombie(victim)) return Plugin_Continue;

    bool changed = false;

    if (damagetype & DMG_FALL)
    {
        int lvl = g_iRPGLevel[victim][view_as<int>(RPG_FALL_REDUCE)];
        if (lvl > 0) { damage *= 1.0 - float(lvl) * 0.11; changed = true; }
    }

    if (IsValidClient(attacker) && Zombie_IsZombie(attacker))
    {
        int recoilLvl = g_iRPGLevel[victim][view_as<int>(RPG_RECOIL_RES)];
        if (recoilLvl > 0) { damage *= 1.0 - float(recoilLvl) * 0.08; changed = true; }

        int mirrorLvl = g_iRPGLevel[victim][view_as<int>(RPG_MIRROR)];
        if (mirrorLvl > 0 && IsClientInGame(attacker) && IsPlayerAlive(attacker))
        {
            float reflected = damage * float(mirrorLvl) * 0.08;
            SDKHooks_TakeDamage(attacker, victim, victim, reflected, DMG_GENERIC);
        }
    }

    return changed ? Plugin_Changed : Plugin_Continue;
}

public Action Timer_RPGTick(Handle timer)
{
    float now = GetGameTime();

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i)) continue;

        if (Zombie_IsZombie(i) && IsPlayerAlive(i))
        {
            if (g_fRPGSlowEnd[i] > 0.0 && now > g_fRPGSlowEnd[i])
            {
                g_fRPGSlowEnd[i] = 0.0;
                ZombieType t = Zombie_GetType(i);
                float baseSpeed = g_fZombieSpeed[view_as<int>(t)];
                SetEntPropFloat(i, Prop_Send, "m_flLaggedMovementValue",
                    baseSpeed / 250.0 * Wave_GetDifficulty());
            }
            if (g_fZombieTintEnd[i] > 0.0 && now > g_fZombieTintEnd[i])
            {
                g_fZombieTintEnd[i] = 0.0;
                SetEntityRenderMode(i, RENDER_NORMAL);
                SetEntityRenderColor(i, 255, 255, 255, 255);
            }
            continue;
        }

        if (!IsPlayerAlive(i)) continue;

        int aflLvl = g_iRPGLevel[i][view_as<int>(RPG_ANTIFLASH)];
        if (aflLvl > 0 && g_iOfsFlashDur > 0)
        {
            float dur = GetEntDataFloat(i, g_iOfsFlashDur);
            if (dur > 0.0)
            {
                float reduction = float(aflLvl) * 0.30;
                SetEntDataFloat(i, g_iOfsFlashDur, dur * (1.0 - reduction), true);
                if (g_iOfsFlashAlpha > 0)
                {
                    float alpha = GetEntDataFloat(i, g_iOfsFlashAlpha);
                    SetEntDataFloat(i, g_iOfsFlashAlpha, alpha * (1.0 - reduction), true);
                }
            }
        }

        int regenHpLvl = g_iRPGLevel[i][view_as<int>(RPG_REGEN_HP)];
        if (regenHpLvl > 0)
        {
            int hp    = GetClientHealth(i);
            int maxHp = g_iRPGMaxHP[i] > 0 ? g_iRPGMaxHP[i] : 100;
            if (hp < maxHp)
            {
                int heal = 1 + regenHpLvl / 2;
                if (hp + heal > maxHp) heal = maxHp - hp;
                SetEntityHealth(i, hp + heal);
            }
        }

        int regenArmorLvl = g_iRPGLevel[i][view_as<int>(RPG_REGEN_ARMOR)];
        if (regenArmorLvl > 0)
        {
            int armor    = GetEntProp(i, Prop_Send, "m_ArmorValue");
            int maxArmor = 100 + g_iRPGLevel[i][view_as<int>(RPG_ARMOR_PLUS)] * 20;
            if (maxArmor > 200) maxArmor = 200;
            if (armor < maxArmor)
            {
                int add = 1 + regenArmorLvl / 2;
                SetEntProp(i, Prop_Send, "m_ArmorValue",
                    (armor + add > maxArmor) ? maxArmor : armor + add);
            }
        }

        int regenAmmoLvl = g_iRPGLevel[i][view_as<int>(RPG_REGEN_AMMO)];
        if (regenAmmoLvl > 0)
        {
            int add = regenAmmoLvl * 4;
            for (int j = 1; j <= 12; j++)
            {
                int cur = GetEntProp(i, Prop_Send, "m_iAmmo", 4, j);
                if (cur > 0 && cur < 250)
                {
                    int nv = cur + add;
                    SetEntProp(i, Prop_Send, "m_iAmmo", nv > 250 ? 250 : nv, 4, j);
                }
            }
        }

        int regenNadeLvl = g_iRPGLevel[i][view_as<int>(RPG_REGEN_NADE)];
        if (regenNadeLvl > 0)
        {
            float cd = 28.0 - float(regenNadeLvl) * 5.0;
            if (cd < 5.0) cd = 5.0;
            if (now - g_fNadeRegenCD[i] >= cd)
            {
                g_fNadeRegenCD[i] = now;
                GivePlayerItem(i, "weapon_hegrenade");
            }
        }

        int fastTrigLvl = g_iRPGLevel[i][view_as<int>(RPG_FAST_TRIGGER)];
        if (fastTrigLvl > 0)
        {
            int wpn = GetEntPropEnt(i, Prop_Send, "m_hActiveWeapon");
            if (wpn != -1)
            {
                float nextAtk = GetEntPropFloat(wpn, Prop_Send, "m_flNextPrimaryAttack");
                float reduce  = float(fastTrigLvl) * 0.025;
                float minTime = now + 0.04;
                float newNext = nextAtk - reduce;
                if (newNext < minTime) newNext = minTime;
                if (newNext < nextAtk)
                    SetEntPropFloat(wpn, Prop_Send, "m_flNextPrimaryAttack", newNext);
            }
        }

        int reloadLvl = g_iRPGLevel[i][view_as<int>(RPG_FAST_RELOAD)];
        if (reloadLvl > 0)
        {
            int wpn = GetEntPropEnt(i, Prop_Send, "m_hActiveWeapon");
            if (wpn != -1 && GetEntProp(wpn, Prop_Data, "m_bInReload") != 0)
            {
                float nextAtk = GetEntPropFloat(wpn, Prop_Send, "m_flNextPrimaryAttack");
                float reduce  = float(reloadLvl) * 0.10;
                float minTime = now + 0.1;
                float newNext = nextAtk - reduce;
                if (newNext < minTime) newNext = minTime;
                if (newNext < nextAtk)
                {
                    SetEntPropFloat(wpn, Prop_Send, "m_flNextPrimaryAttack", newNext);
                    SetEntPropFloat(wpn, Prop_Send, "m_flNextSecondaryAttack", newNext);
                }
            }
        }

        int invisLvl = g_iRPGLevel[i][view_as<int>(RPG_INVIS)];
        if (invisLvl > 0)
        {
            float vel[3];
            GetEntPropVector(i, Prop_Data, "m_vecVelocity", vel);
            float speed2D = SquareRoot(vel[0]*vel[0] + vel[1]*vel[1]);

            int targetAlpha = (speed2D < 10.0) ? (255 - invisLvl * 25) : 255;
            if (targetAlpha < 35)  targetAlpha = 35;

            SetEntityRenderMode(i, RENDER_TRANSALPHA);
            SetEntityRenderColor(i, 255, 255, 255, targetAlpha);
        }
    }

    return Plugin_Continue;
}

void RPG_OnHit(int attacker, int victim, int dmg, const char[] weapon)
{
    if (!IsValidClient(attacker) || Zombie_IsZombie(attacker)) return;
    if (!IsValidClient(victim)  || !Zombie_IsZombie(victim))   return;

    bool isKnife  = StrEqual(weapon, "knife");
    bool isBullet = !isKnife && !StrEqual(weapon, "hegrenade")
                    && !StrEqual(weapon, "flashbang") && !StrEqual(weapon, "smokegrenade");

    int vampLvl = g_iRPGLevel[attacker][view_as<int>(RPG_VAMPIRE)];
    if (vampLvl > 0)
    {
        float pct  = float(vampLvl) * 0.05;
        if (pct > 0.50) pct = 0.50;
        int heal = RoundToFloor(float(dmg) * pct);
        if (heal > 0)
        {
            int maxHp = g_iRPGMaxHP[attacker] > 0 ? g_iRPGMaxHP[attacker] : 100;
            int hp    = GetClientHealth(attacker);
            if (hp + heal > maxHp) heal = maxHp - hp;
            if (heal > 0) SetEntityHealth(attacker, hp + heal);
        }
    }

    if (isBullet)
    {
        int fireLvl = g_iRPGLevel[attacker][view_as<int>(RPG_FIRE_BULLETS)];
        if (fireLvl > 0 && IsPlayerAlive(victim)
            && GetRandomInt(1, 100) <= (8 + fireLvl * 3))
        {
            float fireDur = float(fireLvl) * 1.5;
            IgniteEntity(victim, fireDur);
            RPG_TintZombie(victim, 255, 70, 0, fireDur);
            RPG_DrawProcBeam(attacker, victim, 255, 70, 0);
        }

        int paraLvl = g_iRPGLevel[attacker][view_as<int>(RPG_PARA_BULLETS)];
        if (paraLvl > 0 && IsPlayerAlive(victim)
            && GetRandomInt(1, 100) <= (8 + paraLvl * 3))
        {
            float slow = float(paraLvl) * 0.10;
            if (slow > 0.80) slow = 0.80;
            RPG_SlowZombie(victim, 1.0 - slow, 3.0);
            RPG_TintZombie(victim, 160, 0, 255, 3.0);
            RPG_DrawProcBeam(attacker, victim, 160, 0, 255);
        }

        int impLvl = g_iRPGLevel[attacker][view_as<int>(RPG_IMPULSE)];
        if (impLvl > 0 && IsPlayerAlive(victim)
            && GetRandomInt(1, 100) <= (10 + impLvl * 4))
        {
            RPG_Knockback(attacker, victim, float(impLvl) * 70.0);
            RPG_TintZombie(victim, 255, 220, 0, 0.6);
            RPG_DrawProcBeam(attacker, victim, 255, 220, 0);
        }

        int vampLvlCheck = g_iRPGLevel[attacker][view_as<int>(RPG_VAMPIRE)];
        if (vampLvlCheck > 0)
        {
            int maxHp = g_iRPGMaxHP[attacker] > 0 ? g_iRPGMaxHP[attacker] : 100;
            if (GetClientHealth(attacker) < maxHp)
            {
                RPG_TintZombie(victim, 255, 50, 160, 0.4);
                RPG_DrawProcBeam(attacker, victim, 255, 50, 160);
            }
        }
    }

    if (isKnife)
    {
        int knifeParaLvl = g_iRPGLevel[attacker][view_as<int>(RPG_PARA_KNIFE)];
        if (knifeParaLvl > 0 && IsPlayerAlive(victim)
            && GetRandomInt(1, 100) <= (15 + knifeParaLvl * 6))
        {
            float slow = float(knifeParaLvl) * 0.12;
            if (slow > 0.85) slow = 0.85;
            RPG_SlowZombie(victim, 1.0 - slow, 4.0);
            RPG_TintZombie(victim, 0, 220, 255, 4.0);
            RPG_DrawProcBeam(attacker, victim, 0, 220, 255);
        }
    }
}

void RPG_OnKill(int attacker, int victim)
{
    if (!IsValidClient(attacker) || Zombie_IsZombie(attacker)) return;
    if (!IsValidClient(victim)  || !Zombie_IsZombie(victim))   return;

    int medicLvl = g_iRPGLevel[attacker][view_as<int>(RPG_MEDIC)];
    if (medicLvl <= 0) return;

    float aPos[3];
    GetEntPropVector(attacker, Prop_Send, "m_vecOrigin", aPos);

    float minDist = 99999.0;
    int   nearest = -1;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (i == attacker) continue;
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || Zombie_IsZombie(i)) continue;
        float tPos[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", tPos);
        float d = GetVectorDistance(aPos, tPos);
        if (d < minDist) { minDist = d; nearest = i; }
    }

    if (nearest != -1 && minDist < 450.0)
    {
        int heal  = medicLvl * 18;
        int maxHp = g_iRPGMaxHP[nearest] > 0 ? g_iRPGMaxHP[nearest] : 100;
        int hp    = GetClientHealth(nearest);
        if (hp + heal > maxHp) heal = maxHp - hp;
        if (heal > 0)
        {
            SetEntityHealth(nearest, hp + heal);
            PrintToChat(nearest, "%s \x04Medecin\x01 +%d HP soigne par %N !",
                PLUGIN_TAG, heal, attacker);
        }
    }
}

public Action RPG_OnPlayerJump(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (!IsValidClient(client) || Zombie_IsZombie(client)) return Plugin_Continue;

    int lvl = g_iRPGLevel[client][view_as<int>(RPG_JUMP_PLUS)];
    if (lvl <= 0) return Plugin_Continue;

    float vel[3];
    GetEntPropVector(client, Prop_Data, "m_vecAbsVelocity", vel);
    vel[2] += float(lvl) * 45.0;
    SetEntPropVector(client, Prop_Data, "m_vecAbsVelocity", vel);

    return Plugin_Continue;
}

public Action RPG_OnHEDetonate(Event event, const char[] name, bool dontBroadcast)
{
    int thrower = GetClientOfUserId(event.GetInt("userid"));
    if (!IsValidClient(thrower) || Zombie_IsZombie(thrower)) return Plugin_Continue;

    float pos[3];
    pos[0] = event.GetFloat("x");
    pos[1] = event.GetFloat("y");
    pos[2] = event.GetFloat("z");

    int molotovLvl = g_iRPGLevel[thrower][view_as<int>(RPG_MOLOTOV)];
    int tearGasLvl = g_iRPGLevel[thrower][view_as<int>(RPG_TEARGAS)];

    if (molotovLvl <= 0 && tearGasLvl <= 0) return Plugin_Continue;

    if (molotovLvl > 0) RPG_DrawBlastRing(pos, 260.0, 255, 70,  0);
    if (tearGasLvl > 0) RPG_DrawBlastRing(pos, 340.0,  60, 255, 80);

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !Zombie_IsZombie(i)) continue;

        float zPos[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", zPos);
        float dist = GetVectorDistance(pos, zPos);

        if (molotovLvl > 0 && dist <= 260.0)
        {
            float fireDur = 4.0 + float(molotovLvl);
            IgniteEntity(i, fireDur);
            RPG_TintZombie(i, 255, 70, 0, fireDur);
            RPG_DrawBeamFromPos(pos, i, 255, 70, 0);
        }

        if (tearGasLvl > 0 && dist <= 340.0)
        {
            float gasDur = 5.0 + float(tearGasLvl);
            RPG_SlowZombie(i, 0.28, gasDur);
            RPG_TintZombie(i, 60, 255, 80, gasDur);
            RPG_DrawBeamFromPos(pos, i, 60, 255, 80);
        }
    }

    return Plugin_Continue;
}

public Action RPG_OnFlashDetonate(Event event, const char[] name, bool dontBroadcast)
{
    int thrower = GetClientOfUserId(event.GetInt("userid"));
    if (!IsValidClient(thrower) || Zombie_IsZombie(thrower)) return Plugin_Continue;

    int lvl = g_iRPGLevel[thrower][view_as<int>(RPG_PARA_NADE)];
    if (lvl <= 0) return Plugin_Continue;

    float pos[3];
    pos[0] = event.GetFloat("x");
    pos[1] = event.GetFloat("y");
    pos[2] = event.GetFloat("z");

    float slow     = float(lvl) * 0.18;
    if (slow > 0.80) slow = 0.80;
    float duration = 2.0 + float(lvl) * 1.2;

    RPG_DrawBlastRing(pos, 320.0, 160, 0, 255);

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || !Zombie_IsZombie(i)) continue;
        float zPos[3];
        GetEntPropVector(i, Prop_Send, "m_vecOrigin", zPos);
        if (GetVectorDistance(pos, zPos) <= 320.0)
        {
            RPG_SlowZombie(i, 1.0 - slow, duration);
            RPG_TintZombie(i, 160, 0, 255, duration);
            RPG_DrawBeamFromPos(pos, i, 160, 0, 255);
        }
    }

    return Plugin_Continue;
}

void RPG_TintZombie(int zombie, int r, int g, int b, float duration)
{
    if (!IsClientInGame(zombie) || !IsPlayerAlive(zombie)) return;
    SetEntityRenderMode(zombie, RENDER_TRANSCOLOR);
    SetEntityRenderColor(zombie, r, g, b, 255);
    float endTime = GetGameTime() + duration;
    if (endTime > g_fZombieTintEnd[zombie])
        g_fZombieTintEnd[zombie] = endTime;
}

void RPG_DrawProcBeam(int attacker, int victim, int r, int g, int b)
{
    if (g_iBeamSprite <= 0) return;
    if (!IsClientInGame(attacker) || !IsPlayerAlive(attacker)) return;
    if (!IsClientInGame(victim)   || !IsPlayerAlive(victim))   return;

    float src[3], dst[3];
    GetClientEyePosition(attacker, src);
    GetEntPropVector(victim, Prop_Send, "m_vecOrigin", dst);
    dst[2] += 36.0;

    int color[4];
    color[0] = r; color[1] = g; color[2] = b; color[3] = 230;

    TE_SetupBeamPoints(src, dst, g_iBeamSprite, g_iBeamSprite,
        0, 30, 0.35, 4.0, 0.5, 3, 1.5, color, 10);
    TE_SendToAll();
}

void RPG_DrawBlastRing(const float pos[3], float radius, int r, int g, int b)
{
    if (g_iBeamSprite <= 0) return;

    int color[4];
    color[0] = r; color[1] = g; color[2] = b; color[3] = 230;

    TE_SetupBeamRingPoint(pos, 10.0, radius, g_iBeamSprite, g_iBeamSprite,
        0, 30, 0.55, 7.0, 0.0, color, 0, 0);
    TE_SendToAll();

    color[3] = 140;
    TE_SetupBeamRingPoint(pos, 10.0, radius * 1.1, g_iBeamSprite, g_iBeamSprite,
        0, 30, 0.35, 4.0, 0.0, color, 0, 0);
    TE_SendToAll();
}

void RPG_DrawBeamFromPos(const float src[3], int victim, int r, int g, int b)
{
    if (g_iBeamSprite <= 0) return;
    if (!IsClientInGame(victim) || !IsPlayerAlive(victim)) return;

    float dst[3];
    GetEntPropVector(victim, Prop_Send, "m_vecOrigin", dst);
    dst[2] += 36.0;

    int color[4];
    color[0] = r; color[1] = g; color[2] = b; color[3] = 200;

    TE_SetupBeamPoints(src, dst, g_iBeamSprite, g_iBeamSprite,
        0, 30, 0.4, 3.0, 0.3, 3, 2.0, color, 8);
    TE_SendToAll();
}

void RPG_SlowZombie(int zombie, float speedMult, float duration)
{
    if (!IsClientInGame(zombie) || !IsPlayerAlive(zombie)) return;
    float curSpeed = GetEntPropFloat(zombie, Prop_Send, "m_flLaggedMovementValue");
    float newSpeed = curSpeed * speedMult;
    if (newSpeed < 0.05) newSpeed = 0.05;
    SetEntPropFloat(zombie, Prop_Send, "m_flLaggedMovementValue", newSpeed);
    g_fRPGSlowEnd[zombie] = GetGameTime() + duration;
}

void RPG_Knockback(int attacker, int victim, float force)
{
    if (!IsClientInGame(attacker) || !IsClientInGame(victim)) return;
    float aPos[3], vPos[3], dir[3];
    GetEntPropVector(attacker, Prop_Send, "m_vecOrigin", aPos);
    GetEntPropVector(victim,   Prop_Send, "m_vecOrigin", vPos);
    dir[0] = vPos[0] - aPos[0];
    dir[1] = vPos[1] - aPos[1];
    dir[2] = 80.0;
    NormalizeVector(dir, dir);
    ScaleVector(dir, force);
    float vel[3];
    GetEntPropVector(victim, Prop_Data, "m_vecAbsVelocity", vel);
    AddVectors(vel, dir, vel);
    SetEntPropVector(victim, Prop_Data, "m_vecAbsVelocity", vel);
}

void RPG_ResetClient(int client)
{
    for (int i = 0; i < RPG_COUNT; i++)
        g_iRPGLevel[client][i] = 0;
    g_iRPGMaxHP      [client] = 0;
    g_fNadeRegenCD   [client] = 0.0;
    g_fRPGSlowEnd    [client] = 0.0;
    g_fZombieTintEnd [client] = 0.0;

    if (IsClientInGame(client))
    {
        SetEntityRenderMode(client, RENDER_NORMAL);
        SetEntityRenderColor(client, 255, 255, 255, 255);
    }
}

void RPG_ResetAll()
{
    if (g_hRPGTick != null) { delete g_hRPGTick; g_hRPGTick = null; }
    for (int i = 1; i <= MaxClients; i++)
        RPG_ResetClient(i);
}
