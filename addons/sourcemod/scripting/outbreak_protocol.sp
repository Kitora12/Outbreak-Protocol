
#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>
#include <cstrike>
#include <outbreak>

#include "outbreak/economy.sp"
#include "outbreak/perks.sp"
#include "outbreak/zombies.sp"
#include "outbreak/revive.sp"
#include "outbreak/waves.sp"
#include "outbreak/classes.sp"
#include "outbreak/killstreak.sp"
#include "outbreak/shop.sp"
#include "outbreak/hud.sp"
#include "outbreak/powerups.sp"
#include "outbreak/stats.sp"
#include "outbreak/rpg.sp"
#include "outbreak/weapons_pak.sp"

static bool   g_bGameRunning      = false;
static Handle g_hAutoStartTimer   = null;
static int    g_iAutoStartSecs    = 0;
static Handle g_hAutoRestartTimer = null;
static int    g_iAutoRestartSecs  = 0;
static Handle g_hCountdownTimer   = null;
static int    g_iCountdownSecs    = 0;

public Plugin myinfo =
{
    name        = "Outbreak Protocol",
    author      = "Kito",
    description = "Zombie survival — wave-based co-op",
    version     = PLUGIN_VERSION,
    url         = ""
};

public void OnPluginStart()
{
    HookEvent("player_death",  Event_PlayerDeath);
    HookEvent("player_spawn",  Event_PlayerSpawn);
    HookEvent("player_hurt",   Event_PlayerHurt);
    HookEvent("player_team",   Event_PlayerTeam, EventHookMode_Pre);
    HookEvent("round_start",   Event_RoundStart);
    HookEvent("round_end",     Event_RoundEnd);

    RegAdminCmd("sm_start",        Cmd_Start,       ADMFLAG_GENERIC, "Lance le jeu (vague 1)");
    RegAdminCmd("sm_wave_start",   Cmd_WaveStart,   ADMFLAG_GENERIC, "Force une vague spécifique");
    RegAdminCmd("sm_wave_reset",   Cmd_WaveReset,   ADMFLAG_GENERIC, "Reset toutes les vagues");
    RegAdminCmd("sm_give_credits", Cmd_GiveCredits, ADMFLAG_GENERIC, "Donne des crédits");
    RegAdminCmd("sm_powerup",      Cmd_SpawnPowerUp, ADMFLAG_GENERIC, "Spawn un power-up (0=double 1=insta 2=ammo 3=nuke, sans arg=aléatoire)");

    RegConsoleCmd("sm_shop",  Cmd_Shop,  "Ouvre le shop");
    RegConsoleCmd("sm_perks", Cmd_Perks, "Affiche tes perks");
    RegConsoleCmd("sm_stats", Cmd_Stats, "Affiche tes stats");

    AddCommandListener(Listener_Buy,  "buy");
    AddCommandListener(Listener_Buy,  "autobuy");
    AddCommandListener(Listener_Buy,  "rebuy");

    AddCommandListener(Listener_Drop, "drop");

    AddCommandListener(Listener_Say, "say");
    AddCommandListener(Listener_Say, "say_team");

    RPG_Init();
    WeaponPak_OnPluginStart();
    Classes_OnPluginStart();

    LogMessage("[Outbreak Protocol] v%s loaded.", PLUGIN_VERSION);
}

public void OnMapStart()
{
    g_bGameRunning = false;

    if (g_hAutoStartTimer   != null) { delete g_hAutoStartTimer;   g_hAutoStartTimer   = null; }
    if (g_hAutoRestartTimer != null) { delete g_hAutoRestartTimer; g_hAutoRestartTimer = null; }
    if (g_hCountdownTimer   != null) { delete g_hCountdownTimer;   g_hCountdownTimer   = null; }

    ServerCommand("mp_roundtime 60");
    ServerCommand("mp_ignore_round_win_conditions 1");
    ServerCommand("mp_round_restart_delay 0");
    ServerCommand("mp_autoteambalance 0");
    ServerCommand("mp_limitteams 0");
    ServerCommand("mp_autokick 0");
    ServerCommand("bot_quota 0");
    ServerCommand("bot_quota_mode normal");
    ServerCommand("bot_join_after_player 0");
    ServerCommand("mp_buytime 0");
    ServerCommand("mp_buy_anywhere 0");

    Zombie_PrecacheModels();

    PowerUp_Precache();
    PowerUp_StartTick();

    g_iBeamSprite = PrecacheModel("sprites/laserbeam.spr", true);

    PrecacheSound("outbreak/wave_start.mp3",   false);
    PrecacheSound("outbreak/wave_end.mp3",     false);
    PrecacheSound("outbreak/home.mp3",         false);
    PrecacheSound("outbreak/doublepoints.mp3", false);
    PrecacheSound("outbreak/mortinsta.mp3",    false);
    PrecacheSound("outbreak/maxmun.mp3",       false);
    PrecacheSound("outbreak/kaboom.mp3",       false);

    char cdBuf[64];
    for (int n = 0; n <= 10; n++)
    {
        FormatEx(cdBuf, sizeof(cdBuf), "outbreak/countdown/%d.mp3", n);
        PrecacheSound(cdBuf, true);
        FormatEx(cdBuf, sizeof(cdBuf), "sound/outbreak/countdown/%d.mp3", n);
        AddFileToDownloadsTable(cdBuf);
    }

    AddFileToDownloadsTable("sound/outbreak/wave_start.mp3");
    AddFileToDownloadsTable("sound/outbreak/wave_end.mp3");
    AddFileToDownloadsTable("sound/outbreak/home.mp3");
    AddFileToDownloadsTable("sound/outbreak/doublepoints.mp3");
    AddFileToDownloadsTable("sound/outbreak/mortinsta.mp3");
    AddFileToDownloadsTable("sound/outbreak/maxmun.mp3");
    AddFileToDownloadsTable("sound/outbreak/kaboom.mp3");

    PrecacheModel("models/player/t_leet.mdl",     true);
    PrecacheModel("models/player/t_arctic.mdl",   true);
    PrecacheModel("models/player/t_guerilla.mdl", true);
    PrecacheModel("models/player/t_phoenix.mdl",  true);

    HUD_Start();
}

public void OnEntityCreated(int entity, const char[] classname)
{
    if (StrContains(classname, "weapon_") == 0)
        RequestFrame(Frame_RemoveOrphanWeapon, EntIndexToEntRef(entity));
}

public void Frame_RemoveOrphanWeapon(any entref)
{
    int ent = EntRefToEntIndex(entref);
    if (ent == INVALID_ENT_REFERENCE || !IsValidEdict(ent)) return;
    if (GetEntPropEnt(ent, Prop_Data, "m_hOwnerEntity") <= 0)
        RemoveEdict(ent);
}

void StartGame(int client)
{
    if (g_hAutoStartTimer   != null) { delete g_hAutoStartTimer;   g_hAutoStartTimer   = null; }
    if (g_hAutoRestartTimer != null) { delete g_hAutoRestartTimer; g_hAutoRestartTimer = null; }

    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && IsFakeClient(i)) KickClient(i);
    Zombie_QueueReset();

    Wave_Reset();
    Economy_ResetAll();
    Classes_FullReset();
    KS_ResetAll();
    Stats_ResetAll();
    Revive_ResetAll();
    PowerUp_Reset();
    WeaponPak_Reset();
    PowerUp_StartTick();
    RPG_ResetAll();
    RPG_StartTick();
    Classes_StartTick();

    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && !IsFakeClient(i))
            Economy_AddCredits(i, 500);

    g_bGameRunning = true;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i)) continue;
        g_bJoiningMidGame[i] = false;
        if (GetClientTeam(i) != CS_TEAM_CT) ChangeClientTeam(i, CS_TEAM_CT);
        CS_RespawnPlayer(i);
    }
    HUD_Start();
    Revive_StartTick();

    if (client > 0)
        PrintToChatAll("%s \x04Outbreak Protocol\x01 — lancé par %N. Préparez-vous !",
                       PLUGIN_TAG, client);
    else
        PrintToChatAll("%s \x04Outbreak Protocol\x01 — démarrage automatique. Préparez-vous !",
                       PLUGIN_TAG);

    Countdown_Start();
}

public void OnClientPutInServer(int client)
{
    RPG_OnClientPutInServer(client);
    WeaponPak_HookClient(client);
    Classes_HookClient(client);
    Economy_HookClient(client);

    if (IsFakeClient(client))
    {
        Zombie_OnBotJoined(client);
        return;
    }

    SDKHook(client, SDKHook_OnTakeDamageAlive, Hook_HumanFromZombie);
    SDKHook(client, SDKHook_OnTakeDamageAlive, Hook_HumanLethal);
    SDKHook(client, SDKHook_OnTakeDamageAlive, Hook_SpawnProtect);

    g_fPlayerSpawnEnd[client] = 0.0;

    CreateTimer(1.5, Timer_WelcomeSound, client);

    if (g_bGameRunning)
    {
        g_bJoiningMidGame[client] = true;
        PrintToChat(client, "%s \x02Partie en cours !\x01  Tu rejoindras à la prochaine vague avec 500¢.",
                    PLUGIN_TAG);
        CreateTimer(0.5, Timer_PutInSpectator, client);
    }
    else
    {
        CreateTimer(0.5, Timer_ForceTeamCT, client);
        CreateTimer(0.2, Timer_CheckAutoStart, client);
    }
}

public void OnClientDisconnect(int client)
{
    SDKUnhook(client, SDKHook_OnTakeDamageAlive, Hook_HumanFromZombie);
    SDKUnhook(client, SDKHook_OnTakeDamageAlive, Hook_HumanLethal);
    SDKUnhook(client, SDKHook_OnTakeDamageAlive, Hook_SpawnProtect);

    g_fPlayerSpawnEnd[client] = 0.0;

    Economy_ResetClient(client);
    Perks_ResetClient(client);
    RPG_ResetClient(client);
    Zombie_ResetClient(client);
    Classes_ResetClient(client);
    KS_ResetClient(client);
    Stats_ResetClient(client);
    Revive_ResetClient(client);
    g_bJoiningMidGame[client] = false;

    if (g_bGameRunning)
    {
        CreateTimer(0.5, Timer_CheckGameOver);
    }
    else
    {
        if (g_hAutoStartTimer != null)
        {
            int humans = 0;
            for (int i = 1; i <= MaxClients; i++)
                if (i != client && IsClientInGame(i) && !IsFakeClient(i)) humans++;
            if (humans == 0)
            {
                delete g_hAutoStartTimer;
                g_hAutoStartTimer = null;
                PrintToChatAll("%s Auto-start annulé — plus aucun joueur.", PLUGIN_TAG);
            }
        }
    }
}

public Action Event_PlayerDeath(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_bGameRunning) return Plugin_Continue;

    int victim    = GetClientOfUserId(event.GetInt("userid"));
    int killer    = GetClientOfUserId(event.GetInt("attacker"));
    bool headshot = event.GetBool("headshot");
    char weapon[64];
    event.GetString("weapon", weapon, sizeof(weapon));

    if (!IsValidClient(victim)) return Plugin_Continue;

    if (Zombie_IsZombie(victim))
    {
        float victimPos[3];
        GetEntPropVector(victim, Prop_Send, "m_vecOrigin", victimPos);

        Zombie_OnDeath(victim);

        if (IsValidClient(killer) && !Zombie_IsZombie(killer))
        {
            Economy_RewardKill(killer, weapon, headshot);
            Perks_OnKill(killer);
            Classes_OnKill(killer, weapon);
            KS_OnKill(killer);
            Stats_OnKill(killer, headshot);
            RPG_OnKill(killer, victim);
        }

        PowerUp_TryDrop(victimPos);
    }
    else
    {
        if (g_bJoiningMidGame[victim]) return Plugin_Continue;

        if (Classes_OnDeath(victim)) return Plugin_Continue;

        for (int slot = 0; slot <= 4; slot++)
        {
            int wpn = GetPlayerWeaponSlot(victim, slot);
            if (wpn != -1) { RemovePlayerItem(victim, wpn); RemoveEdict(wpn); }
        }

        KS_OnDeath(victim);
        CreateTimer(0.5, Timer_CheckGameOver);
    }

    return Plugin_Continue;
}

public Action Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (!IsValidClient(client)) return Plugin_Continue;

    if (IsFakeClient(client))
    {
        if (Zombie_IsZombie(client))
            Zombie_OnBotSpawned(client);
    }
    else
    {
        if (g_bJoiningMidGame[client])
        {
            CreateTimer(0.1, Timer_PutInSpectator, client);
            return Plugin_Continue;
        }

        if (GetClientTeam(client) != CS_TEAM_CT)
            ChangeClientTeam(client, CS_TEAM_CT);

        if (g_bGameRunning)
        {
            g_fPlayerSpawnEnd[client] = GetGameTime() + PLAYER_SPAWN_PROTECT;

            SetEntProp(client, Prop_Send, "m_ArmorValue", 100);
            SetEntProp(client, Prop_Send, "m_bHasHelmet", 1);

            Perks_ReapplyOnSpawn(client);
            Classes_ReapplyOnSpawn(client);
            RPG_ApplyPassive(client);
            CreateTimer(0.1, Timer_GiveAmmo, client);
        }
    }

    SetEntProp(client, Prop_Data, "m_CollisionGroup", 2);

    return Plugin_Continue;
}

public Action Event_PlayerHurt(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_bGameRunning) return Plugin_Continue;

    int victim   = GetClientOfUserId(event.GetInt("userid"));
    int attacker = GetClientOfUserId(event.GetInt("attacker"));

    if (!IsValidClient(victim)) return Plugin_Continue;

    if (Zombie_IsZombie(victim))
    {
        if (IsValidClient(attacker) && !Zombie_IsZombie(attacker))
        {
            int dmg = event.GetInt("dmg_health");
            Economy_RewardHit(attacker);
            Stats_OnDamage(attacker, dmg);
            HUD_DamageNumber(attacker, dmg);

            char weapon[64];
            event.GetString("weapon", weapon, sizeof(weapon));
            RPG_OnHit(attacker, victim, dmg, weapon);
        }
    }
    else
    {
        HUD_DamageFlash(victim);
    }

    return Plugin_Continue;
}

public Action Event_PlayerTeam(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (!IsValidClient(client)) return Plugin_Continue;

    if (IsFakeClient(client))
    {
        if (Zombie_IsZombie(client) && event.GetInt("team") != CS_TEAM_T)
            CreateTimer(0.0, Timer_ForceBotTeamT, GetClientUserId(client));
    }
    else
    {
        if (g_bJoiningMidGame[client]) return Plugin_Continue;

        if (event.GetInt("team") != CS_TEAM_CT)
            CreateTimer(0.1, Timer_ForceTeamCT, client);
    }

    return Plugin_Continue;
}

public Action Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_bGameRunning)
    {
        for (int i = 1; i <= MaxClients; i++)
            if (IsClientInGame(i) && IsFakeClient(i)) KickClient(i);
        Zombie_QueueReset();
        return Plugin_Continue;
    }

    if (Wave_GetCurrent() == 0) return Plugin_Continue;
    if (!Wave_IsPoolExhausted()) return Plugin_Continue;

    CreateTimer(0.5, Timer_StartNextWave);
    return Plugin_Continue;
}

public Action Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_bGameRunning) return Plugin_Continue;
    if (!Wave_IsPoolExhausted())
        CreateTimer(0.1, Timer_CheckGameOver);
    return Plugin_Continue;
}

public Action Timer_StartNextWave(Handle timer)
{
    if (!g_bGameRunning) return Plugin_Handled;
    Wave_Start(Wave_GetCurrent() + 1);
    return Plugin_Handled;
}

public Action Cmd_Start(int client, int args)
{
    if (g_bGameRunning)
    {
        ReplyToCommand(client, "[Outbreak] Le jeu tourne déjà. Utilise sm_wave_reset pour recommencer.");
        return Plugin_Handled;
    }
    StartGame(client);
    return Plugin_Handled;
}

public Action Cmd_WaveStart(int client, int args)
{
    if (args < 1) { ReplyToCommand(client, "Usage: sm_wave_start <N>"); return Plugin_Handled; }
    char arg[8];
    GetCmdArg(1, arg, sizeof(arg));
    if (g_hAutoStartTimer   != null) { delete g_hAutoStartTimer;   g_hAutoStartTimer   = null; }
    if (g_hAutoRestartTimer != null) { delete g_hAutoRestartTimer; g_hAutoRestartTimer = null; }
    g_bGameRunning = true;
    Wave_Start(StringToInt(arg));
    return Plugin_Handled;
}

public Action Cmd_WaveReset(int client, int args)
{
    if (g_hAutoStartTimer   != null) { delete g_hAutoStartTimer;   g_hAutoStartTimer   = null; }
    if (g_hAutoRestartTimer != null) { delete g_hAutoRestartTimer; g_hAutoRestartTimer = null; }
    if (g_hCountdownTimer   != null) { delete g_hCountdownTimer;   g_hCountdownTimer   = null; }
    g_bGameRunning = false;
    Wave_Reset();
    Economy_ResetAll();
    PowerUp_Reset();
    PowerUp_StartTick();
    Classes_ResetAll();
    KS_ResetAll();
    Stats_ResetAll();
    Revive_ResetAll();
    HUD_Stop();
    for (int i = 1; i <= MaxClients; i++)
    {
        g_bJoiningMidGame[i] = false;
        if (IsClientInGame(i) && IsFakeClient(i)) KickClient(i);
    }
    Zombie_QueueReset();
    ReplyToCommand(client, "[Outbreak] Reset. Tape sm_start pour relancer.");
    return Plugin_Handled;
}

public Action Cmd_SpawnPowerUp(int client, int args)
{
    int type = -1;
    if (args >= 1)
    {
        char arg[4];
        GetCmdArg(1, arg, sizeof(arg));
        type = StringToInt(arg);
        if (type < 0 || type > 3) type = -1;
    }

    float pos[3];
    bool found = false;
    if (client >= 1 && IsClientInGame(client))
    {
        if (IsPlayerAlive(client))
            GetEntPropVector(client, Prop_Send, "m_vecOrigin", pos);
        else
            GetClientEyePosition(client, pos);
        found = true;
    }
    else
    {
        for (int i = 1; i <= MaxClients; i++)
        {
            if (IsClientInGame(i) && !IsFakeClient(i) && IsPlayerAlive(i))
            {
                GetEntPropVector(i, Prop_Send, "m_vecOrigin", pos);
                found = true;
                break;
            }
        }
    }

    if (!found)
    {
        ReplyToCommand(client, "[Outbreak] Aucun joueur vivant trouvé pour placer le power-up.");
        return Plugin_Handled;
    }

    PowerUp_SpawnAt(pos, type);

    static char typeNames[5][] = { "Double Points", "Insta-Kill", "Max Ammo", "Nuke", "Aléatoire" };
    int labelIdx = (type == -1) ? 4 : type;
    ReplyToCommand(client, "[Outbreak] Power-up spawné : %s", typeNames[labelIdx]);
    return Plugin_Handled;
}

public Action Cmd_GiveCredits(int client, int args)
{
    if (args < 2) { ReplyToCommand(client, "Usage: sm_give_credits <joueur> <montant>"); return Plugin_Handled; }
    char targetArg[64], amountArg[16];
    GetCmdArg(1, targetArg, sizeof(targetArg));
    GetCmdArg(2, amountArg, sizeof(amountArg));
    char target_name[MAX_TARGET_LENGTH];
    int target_list[MAXPLAYERS];
    bool tn_is_ml;
    int target_count = ProcessTargetString(targetArg, client, target_list, MAXPLAYERS,
                                           COMMAND_FILTER_ALIVE, target_name, sizeof(target_name), tn_is_ml);
    if (target_count <= 0) { ReplyToTargetError(client, target_count); return Plugin_Handled; }
    int amount = StringToInt(amountArg);
    for (int i = 0; i < target_count; i++)
        Economy_AddCredits(target_list[i], amount);
    ReplyToCommand(client, "[Outbreak] +%d crédits à %s.", amount, target_name);
    return Plugin_Handled;
}

public Action Cmd_Shop(int client, int args)
{
    if (!IsPlayerAlive(client)) { PrintToChat(client, "%s Tu dois être vivant.", PLUGIN_TAG); return Plugin_Handled; }
    if (Zombie_IsZombie(client)) return Plugin_Handled;
    Shop_Open(client);
    return Plugin_Handled;
}

public Action Cmd_Perks(int client, int args) { Classes_PrintInfo(client); return Plugin_Handled; }

public Action Cmd_Stats(int client, int args)
{
    PrintToChat(client, "%s Crédits: \x04%d¢\x01  Vague: \x04%d\x01  Zombies restants: \x04%d\x01",
                PLUGIN_TAG, Economy_GetCredits(client), Wave_GetCurrent(), Wave_GetRemaining());
    Stats_ShowPersonal(client);
    return Plugin_Handled;
}

public Action Timer_WelcomeSound(Handle timer, any client)
{
    if (!IsValidClient(client) || IsFakeClient(client)) return Plugin_Handled;
    EmitSoundToClient(client, "outbreak/home.mp3");
    return Plugin_Handled;
}

public Action Timer_StartFirstWave(Handle timer)
{
    Wave_Start(1);
    return Plugin_Handled;
}

void Countdown_Start()
{
    if (g_hCountdownTimer != null) { delete g_hCountdownTimer; g_hCountdownTimer = null; }

    g_iCountdownSecs = 10;

    char snd[64];
    FormatEx(snd, sizeof(snd), "outbreak/countdown/%d.mp3", g_iCountdownSecs);
    EmitSoundToAll(snd);

    PrintToChatAll("%s \x02★\x01 Vague 1 dans \x05%d\x01 secondes...", PLUGIN_TAG, g_iCountdownSecs);
    HUD_Countdown(g_iCountdownSecs);

    g_hCountdownTimer = CreateTimer(1.0, Timer_Countdown, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_Countdown(Handle timer)
{
    g_iCountdownSecs--;

    char snd[64];
    FormatEx(snd, sizeof(snd), "outbreak/countdown/%d.mp3", g_iCountdownSecs);
    EmitSoundToAll(snd);

    HUD_Countdown(g_iCountdownSecs);

    if (g_iCountdownSecs <= 3 && g_iCountdownSecs > 0)
        PrintToChatAll("%s \x02%d...\x01", PLUGIN_TAG, g_iCountdownSecs);

    if (g_iCountdownSecs <= 0)
    {
        g_hCountdownTimer = null;
        CreateTimer(1.5, Timer_StartFirstWave);
        return Plugin_Stop;
    }

    return Plugin_Continue;
}

public Action Timer_CheckAutoStart(Handle timer, any client)
{
    if (!IsValidClient(client) || IsFakeClient(client)) return Plugin_Handled;
    if (g_bGameRunning || g_hAutoStartTimer != null) return Plugin_Handled;

    int humans = 0;
    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && !IsFakeClient(i)) humans++;

    if (humans >= 1)
    {
        g_iAutoStartSecs = 5;
        PrintToChatAll("%s \x04Premier joueur connecté !\x01  Démarrage dans \x05%ds\x01...",
                       PLUGIN_TAG, g_iAutoStartSecs);
        g_hAutoStartTimer = CreateTimer(1.0, Timer_AutoStartCountdown, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    }
    return Plugin_Handled;
}

public Action Timer_AutoStartCountdown(Handle timer)
{
    g_iAutoStartSecs--;

    if (g_iAutoStartSecs <= 0)
    {
        g_hAutoStartTimer = null;
        StartGame(0);
        return Plugin_Stop;
    }

    if (g_iAutoStartSecs <= 5 || g_iAutoStartSecs == 10)
        PrintToChatAll("%s Démarrage dans \x05%ds\x01...", PLUGIN_TAG, g_iAutoStartSecs);

    return Plugin_Continue;
}

public Action Timer_CheckGameOver(Handle timer)
{
    if (!g_bGameRunning) return Plugin_Handled;
    if (Wave_IsPoolExhausted()) return Plugin_Handled;
    if (Wave_GetCurrent() == 0) return Plugin_Handled;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i)) continue;
        if (g_bJoiningMidGame[i]) continue;
        if (IsPlayerAlive(i) && !Revive_IsDowned(i)) return Plugin_Handled;
    }

    int lastWave = Wave_GetCurrent();
    g_bGameRunning = false;

    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && IsFakeClient(i)) KickClient(i);
    Zombie_QueueReset();

    Wave_Reset();
    PowerUp_Reset();
    RPG_ResetAll();
    Classes_ResetAll();
    KS_ResetAll();
    Stats_ResetAll();
    Revive_ResetAll();
    HUD_GameOver();

    PrintToChatAll("%s \x02GAME OVER\x01 — Survie : \x04%d vagues\x01.  Redémarrage dans \x055s\x01...",
                   PLUGIN_TAG, lastWave);

    if (g_hAutoRestartTimer != null) { delete g_hAutoRestartTimer; g_hAutoRestartTimer = null; }
    g_iAutoRestartSecs  = 5;
    g_hAutoRestartTimer = CreateTimer(1.0, Timer_AutoRestartCountdown, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);

    CS_TerminateRound(5.0, CSRoundEnd_TerroristWin);

    return Plugin_Handled;
}

public Action Timer_AutoRestartCountdown(Handle timer)
{
    if (Wave_CountHumans() == 0)
    {
        g_hAutoRestartTimer = null;
        return Plugin_Stop;
    }

    g_iAutoRestartSecs--;

    if (g_iAutoRestartSecs <= 0)
    {
        g_hAutoRestartTimer = null;
        StartGame(0);
        return Plugin_Stop;
    }

    if (g_iAutoRestartSecs <= 5 || g_iAutoRestartSecs == 10)
        PrintToChatAll("%s Redémarrage dans \x05%ds\x01...", PLUGIN_TAG, g_iAutoRestartSecs);

    return Plugin_Continue;
}

public Action Timer_PutInSpectator(Handle timer, any client)
{
    if (!IsValidClient(client) || IsFakeClient(client)) return Plugin_Handled;
    if (!g_bJoiningMidGame[client]) return Plugin_Handled;
    ChangeClientTeam(client, CS_TEAM_SPECTATOR);
    return Plugin_Handled;
}

public Action Timer_ForceTeamCT(Handle timer, any client)
{
    if (!IsValidClient(client) || IsFakeClient(client)) return Plugin_Handled;
    if (g_bJoiningMidGame[client]) return Plugin_Handled;
    if (GetClientTeam(client) != CS_TEAM_CT) ChangeClientTeam(client, CS_TEAM_CT);
    return Plugin_Handled;
}

public Action Timer_ForceBotTeamT(Handle timer, any userid)
{
    int bot = GetClientOfUserId(userid);
    if (!bot || !IsClientInGame(bot) || !IsFakeClient(bot)) return Plugin_Handled;
    if (GetClientTeam(bot) != CS_TEAM_T) ChangeClientTeam(bot, CS_TEAM_T);
    return Plugin_Handled;
}

public Action Timer_ForceRoundEnd(Handle timer)
{
    CS_TerminateRound(3.0, CSRoundEnd_TerroristWin);
    return Plugin_Handled;
}

public Action Timer_GiveAmmo(Handle timer, any client)
{
    if (!IsValidClient(client) || IsFakeClient(client) || !IsPlayerAlive(client))
        return Plugin_Handled;
    Classes_RefillAmmo(client);
    return Plugin_Handled;
}

public Action Listener_Buy(int client, const char[] command, int args)
{
    if (client < 1 || client > MaxClients) return Plugin_Continue;
    PrintToChat(client, "%s Utilise \x04sm_shop\x01 pour acheter !", PLUGIN_TAG);
    return Plugin_Handled;
}

public Action Listener_Say(int client, const char[] command, int args)
{
    if (client < 1 || client > MaxClients) return Plugin_Continue;

    char text[64];
    GetCmdArg(1, text, sizeof(text));

    if (StrEqual(text, "!rpg", false) || StrEqual(text, "/rpg", false))
    {
        if (!Zombie_IsZombie(client))
            RPG_Open(client);
        return Plugin_Handled;
    }
    if (StrEqual(text, "!pak", false) || StrEqual(text, "/pak", false))
    {
        Cmd_Pak(client, 0);
        return Plugin_Handled;
    }
    if (StrEqual(text, "!shop", false) || StrEqual(text, "/shop", false))
    {
        if (IsPlayerAlive(client) && !Zombie_IsZombie(client))
            Shop_Open(client);
        return Plugin_Handled;
    }
    if (StrEqual(text, "!stats", false) || StrEqual(text, "/stats", false))
    {
        Cmd_Stats(client, 0);
        return Plugin_Handled;
    }

    return Plugin_Continue;
}

public Action Listener_Drop(int client, const char[] command, int args)
{
    if (client < 1 || client > MaxClients) return Plugin_Continue;
    int activeWpn = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    if (activeWpn != -1)
        RequestFrame(Frame_RemoveOrphanWeapon, EntIndexToEntRef(activeWpn));
    return Plugin_Continue;
}

bool IsValidClient(int client)
{
    return (client >= 1 && client <= MaxClients && IsClientInGame(client));
}

public Action Hook_SpawnProtect(int victim, int &attacker, int &inflictor,
                                 float &damage, int &damagetype)
{
    if (!IsValidClient(victim) || Zombie_IsZombie(victim)) return Plugin_Continue;
    if (GetGameTime() < g_fPlayerSpawnEnd[victim])         return Plugin_Handled;
    return Plugin_Continue;
}

void SpawnProtect_DrawPlayerRings()
{
    float now = GetGameTime();
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || Zombie_IsZombie(i)) continue;

        if (g_fPlayerSpawnEnd[i] > 0.0 && now < g_fPlayerSpawnEnd[i])
        {
            SetEntityRenderMode(i, RENDER_TRANSCOLOR);
            SetEntityRenderColor(i, 0, 220, 70, 255);

            if (g_iBeamSprite > 0)
            {
                float pos[3];
                GetEntPropVector(i, Prop_Send, "m_vecOrigin", pos);
                pos[2] += 15.0;

                int color[4] = {0, 255, 90, 220};
                TE_SetupBeamRingPoint(pos, 30.0, 46.0, g_iBeamSprite, g_iBeamSprite,
                    0, 30, 0.5, 5.0, 0.0, color, 0, 0);
                TE_SendToAll();
                TE_SetupBeamRingPoint(pos, 46.0, 62.0, g_iBeamSprite, g_iBeamSprite,
                    0, 30, 0.5, 4.0, 0.0, color, 0, 0);
                TE_SendToAll();
            }
        }
        else if (g_fPlayerSpawnEnd[i] > 0.0)
        {
            g_fPlayerSpawnEnd[i] = 0.0;
            SetEntityRenderMode(i, RENDER_NORMAL);
            SetEntityRenderColor(i, 255, 255, 255, 255);
        }
    }
}

public Action Hook_HumanFromZombie(int victim, int &attacker, int &inflictor,
                                    float &damage, int &damagetype)
{
    if (!IsValidClient(victim) || Zombie_IsZombie(victim)) return Plugin_Continue;
    if (GetGameTime() < g_fPlayerSpawnEnd[victim]) return Plugin_Continue;
    if (!IsValidClient(attacker) || !Zombie_IsZombie(attacker)) return Plugin_Continue;

    bool isBoss = Zombie_IsBossZombie(attacker);
    damage *= isBoss ? 0.45 : 0.65;

    if (isBoss)
    {
        float bossPos[3], victimPos[3], dir[3], vel[3];
        GetEntPropVector(attacker, Prop_Send, "m_vecOrigin", bossPos);
        GetEntPropVector(victim,   Prop_Send, "m_vecOrigin", victimPos);

        SubtractVectors(victimPos, bossPos, dir);
        dir[2] = 0.0;
        NormalizeVector(dir, dir);

        vel[0] = dir[0] * 950.0;
        vel[1] = dir[1] * 950.0;
        vel[2] = 380.0;

        TeleportEntity(victim, NULL_VECTOR, NULL_VECTOR, vel);
    }

    return Plugin_Changed;
}
