
#if !defined _outbreak_included
    #include <outbreak>
#endif

static Handle g_hHudTimer = null;

static char g_sZombieTypeNames[ZOMBIE_COUNT][] = {
    "Classic",
    "Runner",
    "Tank",
    "Exploder",
    "Buffer",
    "Ghost",
    "Screamer",
    "Berserker",
    "Armored"
};

void HUD_Start()
{
    if (g_hHudTimer != null) delete g_hHudTimer;
    g_hHudTimer = CreateTimer(0.5, Timer_HUDUpdate, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void HUD_Stop()
{
    if (g_hHudTimer != null) { delete g_hHudTimer; g_hHudTimer = null; }
}

public Action Timer_HUDUpdate(Handle timer)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || Zombie_IsZombie(i)) continue;
        HUD_UpdateClient(i);
        WeaponPak_RefreshViewModel(i);
    }
    SpawnProtect_DrawPlayerRings();
    return Plugin_Continue;
}

void HUD_UpdateClient(int client)
{
    SetHudTextParams(-1.0, 0.82, 0.6,
        COLOR_WAVE_R, COLOR_WAVE_G, COLOR_WAVE_B, 220);

    if (Wave_IsBossWave())
        ShowHudText(client, 1, "BOSS WAVE %d", Wave_GetCurrent());
    else
        ShowHudText(client, 1, "WAVE %d     %d zombies",
            Wave_GetCurrent(), Wave_GetRemaining());

    if (Revive_IsDowned(client))
    {
        SetHudTextParams(-1.0, 0.87, 0.6, 255, 50, 50, 255);
        ShowHudText(client, 2, "!! A TERRE !!");
    }
    else
    {
        int aimTarget = IsPlayerAlive(client) ? GetClientAimTarget(client, true) : -1;

        if (aimTarget >= 1 && aimTarget <= MaxClients
            && IsClientInGame(aimTarget) && IsPlayerAlive(aimTarget)
            && Zombie_IsZombie(aimTarget))
        {
            int hp    = GetClientHealth(aimTarget);
            int maxHp = Zombie_GetMaxHP(aimTarget);

            char bar[15];
            bar[0] = '[';
            int filled = (maxHp > 0) ? RoundToFloor(float(hp) / float(maxHp) * 12.0) : 0;
            if (filled > 12) filled = 12;
            if (filled < 0)  filled = 0;
            for (int k = 1; k <= 12; k++)
                bar[k] = (k <= filled) ? '|' : '.';
            bar[13] = ']';
            bar[14] = '\0';

            char typeName[16];
            if (aimTarget == Zombie_GetBossClient())
                FormatEx(typeName, sizeof(typeName), "BOSS");
            else
                FormatEx(typeName, sizeof(typeName), "%s",
                    g_sZombieTypeNames[view_as<int>(Zombie_GetType(aimTarget))]);

            int colR = (filled < 6)  ? 255 : RoundToFloor(255.0 * (1.0 - float(filled - 6) / 6.0));
            int colG = (filled >= 6) ? 200 : RoundToFloor(200.0 * float(filled) / 6.0);

            SetHudTextParams(-1.0, 0.87, 0.6, colR, colG, 0, 220);
            ShowHudText(client, 2, ">> %s   %s   %d HP", typeName, bar, hp);
        }
        else
        {
            SetHudTextParams(-1.0, 0.87, 0.6,
                COLOR_CREDITS_R, COLOR_CREDITS_G, COLOR_CREDITS_B, 220);
            ShowHudText(client, 2, "%d $", Economy_GetCredits(client));
        }
    }

    if (Wave_IsBossWave())
    {
        int bossClient = Zombie_GetBossClient();
        int bossMaxHP  = Zombie_GetBossMaxHP();

        if (bossClient != 0 && IsClientInGame(bossClient)
            && IsPlayerAlive(bossClient) && bossMaxHP > 0)
        {
            int hp     = GetClientHealth(bossClient);
            int filled = RoundToFloor(float(hp) / float(bossMaxHP) * 20.0);
            if (filled > 20) filled = 20;
            if (filled < 0)  filled = 0;

            char bar[24];
            bar[0] = '[';
            for (int k = 1; k <= 20; k++)
                bar[k] = (k <= filled) ? '|' : '.';
            bar[21] = ']';
            bar[22] = '\0';

            int r = 255;
            int g = RoundToFloor(float(filled) / 20.0 * 80.0);

            SetHudTextParams(-1.0, 0.92, 0.6, r, g, 0, 255);
            ShowHudText(client, 6, "BOSS  %s  %d HP", bar, hp);
        }
    }

    if (Revive_IsDowned(client))
    {
        int reviver = Revive_GetReviver(client);
        if (reviver != 0 && IsClientInGame(reviver))
        {
            char rName[MAX_NAME_LENGTH];
            GetClientName(reviver, rName, sizeof(rName));
            HUD_ReviveBar(client, Revive_GetProgress(client), REVIVE_TIME, false, rName);
        }
        else
        {
            HUD_DownedStatus(client, Revive_GetElapsed(client), DOWNED_DURATION);
        }
    }
    else
    {
        int dTarget = Revive_GetDownedTarget(client);
        if (dTarget != 0)
        {
            char tName[MAX_NAME_LENGTH];
            GetClientName(dTarget, tName, sizeof(tName));
            HUD_ReviveBar(client, Revive_GetProgress(dTarget), REVIVE_TIME, true, tName);
        }
    }
}

void HUD_ReviveBar(int client, float progress, float total, bool isReviver, const char[] otherName)
{
    char bar[13];
    bar[0] = '[';
    int filled = RoundToFloor(progress / total * 10.0);
    if (filled > 10) filled = 10;
    for (int k = 1; k <= 10; k++)
        bar[k] = (k <= filled) ? '=' : '-';
    bar[11] = ']';
    bar[12] = '\0';

    int secsLeft = RoundToCeil(total - progress);
    if (secsLeft < 0) secsLeft = 0;

    if (isReviver)
    {
        SetHudTextParams(-1.0, 0.74, 0.65, 80, 255, 120, 255);
        ShowHudText(client, 5, "%s  %ds\nRanimer %s", bar, secsLeft, otherName);
    }
    else
    {
        SetHudTextParams(-1.0, 0.74, 0.65, 255, 200, 50, 255);
        ShowHudText(client, 5, "%s  %ds\n%s te ranime...", bar, secsLeft, otherName);
    }
}

void HUD_DownedStatus(int client, float elapsed, float maxTime)
{
    int secsLeft = RoundToFloor(maxTime - elapsed);
    if (secsLeft < 0) secsLeft = 0;

    SetHudTextParams(-1.0, 0.74, 0.65, 255, 55, 55, 255);
    ShowHudText(client, 5, "!! A TERRE !!  %ds\nAttends un coequipier...", secsLeft);
}

void HUD_WaveAnnounce(int wave)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || Zombie_IsZombie(i)) continue;

        if (wave % 5 == 0)
        {
            SetHudTextParams(-1.0, 0.36, 4.0, 220, 0, 0, 255, 2, 0.4, 0.6, 1.0);
            ShowHudText(i, 3, "!! BOSS WAVE %d !!\nELIMINEZ LE BOSS !", wave);
        }
        else
        {
            SetHudTextParams(-1.0, 0.36, 3.5,
                COLOR_WAVE_R, COLOR_WAVE_G, COLOR_WAVE_B,
                255, 2, 0.3, 0.5, 0.8);
            ShowHudText(i, 3, "— WAVE %d —", wave);
        }
    }
}

void HUD_WaveEndAnnounce()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || Zombie_IsZombie(i)) continue;

        SetHudTextParams(-1.0, 0.36, 3.0, 80, 255, 80, 255, 1, 0.3, 0.5, 0.5);
        ShowHudText(i, 3, "Wave Complete!\n+%d$ bonus", REWARD_WAVE_SURVIVE);
    }
}

void HUD_DamageFlash(int client)
{
    SetHudTextParams(-1.0, -1.0, 0.15,
        COLOR_DANGER_R, COLOR_DANGER_G, COLOR_DANGER_B, 120);
    ShowHudText(client, 4, " ");
}

void HUD_DamageNumber(int client, int damage)
{
    int r, g;
    if (damage >= 80)       { r = 255; g = 30;  }
    else if (damage >= 40)  { r = 255; g = 120; }
    else                    { r = 255; g = 200; }

    SetHudTextParams(-1.0, 0.43, 0.55, r, g, 0, 220, 0, 0.0, 0.1, 0.35);
    ShowHudText(client, 7, "-%d", damage);
}

void HUD_Countdown(int secs)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i)) continue;

        if (secs <= 0)
        {
            SetHudTextParams(-1.0, 0.38, 1.5, 255, 200, 0, 255, 1, 0.2, 0.4, 0.8);
            ShowHudText(i, 3, "GO !");
        }
        else if (secs <= 3)
        {
            SetHudTextParams(-1.0, 0.38, 1.1, 255, 60, 0, 255, 2, 0.1, 0.3, 0.8);
            ShowHudText(i, 3, "%d", secs);
        }
        else
        {
            SetHudTextParams(-1.0, 0.38, 1.1, 255, 200, 0, 200, 1, 0.1, 0.4, 0.6);
            ShowHudText(i, 3, "%d", secs);
        }
    }
}

void HUD_GameOver()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i)) continue;

        SetHudTextParams(-1.0, 0.38, 6.0,
            COLOR_DANGER_R, COLOR_DANGER_G, COLOR_DANGER_B,
            255, 2, 0.5, 1.0, 1.0);
        ShowHudText(i, 3, "GAME OVER\nSurvie : %d vagues", Wave_GetCurrent());
    }
}
