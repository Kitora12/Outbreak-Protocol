
#if !defined _outbreak_included
    #include <outbreak>
#endif

void Shop_OpenAll()
{
    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && IsPlayerAlive(i) && !Zombie_IsZombie(i))
            Shop_Open(i);
}

void Shop_Open(int client)
{
    char classLine[48];
    if (Classes_HasClass(client))
    {
        char cname[32];
        Classes_GetClassName(Classes_GetClass(client), cname, sizeof(cname));
        FormatEx(classLine, sizeof(classLine), "Classe: %s", cname);
    }
    else
        strcopy(classLine, sizeof(classLine), "Pas de classe");

    Menu menu = new Menu(Shop_MainHandler);
    menu.SetTitle("=[ OUTBREAK SHOP ]=\nCredits: %d¢  |  %s\n ",
                  Economy_GetCredits(client), classLine);

    menu.AddItem("weapons",  ">> Armes");
    menu.AddItem("class",    ">> Classe");
    menu.AddItem("consumes", ">> Consommables");

    menu.Display(client, RoundToFloor(PREP_TIME));
}

public int Shop_MainHandler(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[16];
        menu.GetItem(param2, info, sizeof(info));

        if      (StrEqual(info, "weapons"))  Shop_OpenWeapons(client);
        else if (StrEqual(info, "class"))    Shop_OpenClasses(client);
        else if (StrEqual(info, "consumes")) Shop_OpenConsumables(client);
    }
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Shop_OpenWeapons(int client)
{
    Menu menu = new Menu(Shop_WeaponsTypeHandler);
    menu.SetTitle("=[ ARMES ]=\nCredits: %d¢\n ", Economy_GetCredits(client));
    menu.ExitBackButton = true;

    menu.AddItem("primary",   ">> Armes Principales  (18 armes)");
    menu.AddItem("secondary", ">> Armes Secondaires  (6 pistolets)");

    menu.Display(client, RoundToFloor(PREP_TIME));
}

public int Shop_WeaponsTypeHandler(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[16];
        menu.GetItem(param2, info, sizeof(info));
        if (StrEqual(info, "primary"))   Shop_OpenWeaponsPrimary(client);
        else                             Shop_OpenWeaponsSecondary(client);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        Shop_Open(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Shop_OpenWeaponsPrimary(int client)
{
    Menu menu = new Menu(Shop_PrimaryHandler);
    menu.SetTitle("=[ ARMES PRINCIPALES ]=\nCredits: %d¢\nRemplace ton arme principale\n ",
                  Economy_GetCredits(client));
    menu.ExitBackButton = true;

    char label[64], name[32];

    for (int i = 0; i < WEAPON_COUNT; i++)
    {
        if (Classes_GetWpnSlot(i) != 0) continue;

        Classes_GetWpnName(i, name, sizeof(name));
        bool equipped = Classes_IsWpnEquipped(client, i);

        if (equipped)
            FormatEx(label, sizeof(label), "[EQUIPE] %s", name);
        else
            FormatEx(label, sizeof(label), "%s  —  %d¢", name, Classes_GetWpnCost(i));

        char id[4];
        IntToString(i, id, sizeof(id));
        menu.AddItem(id, label, equipped ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
    }

    menu.Display(client, RoundToFloor(PREP_TIME));
}

public int Shop_PrimaryHandler(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[4];
        menu.GetItem(param2, info, sizeof(info));
        Classes_BuyWeapon(client, StringToInt(info));
        Shop_OpenWeaponsPrimary(client);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        Shop_OpenWeapons(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Shop_OpenWeaponsSecondary(int client)
{
    Menu menu = new Menu(Shop_SecondaryHandler);
    menu.SetTitle("=[ ARMES SECONDAIRES ]=\nCredits: %d¢\nRemplace ton pistolet\n ",
                  Economy_GetCredits(client));
    menu.ExitBackButton = true;

    char label[64], name[32];

    for (int i = 0; i < WEAPON_COUNT; i++)
    {
        if (Classes_GetWpnSlot(i) != 1) continue;

        Classes_GetWpnName(i, name, sizeof(name));
        bool equipped = Classes_IsWpnEquipped(client, i);

        if (equipped)
            FormatEx(label, sizeof(label), "[EQUIPE] %s", name);
        else
            FormatEx(label, sizeof(label), "%s  —  %d¢", name, Classes_GetWpnCost(i));

        char id[4];
        IntToString(i, id, sizeof(id));
        menu.AddItem(id, label, equipped ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
    }

    menu.Display(client, RoundToFloor(PREP_TIME));
}

public int Shop_SecondaryHandler(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[4];
        menu.GetItem(param2, info, sizeof(info));
        Classes_BuyWeapon(client, StringToInt(info));
        Shop_OpenWeaponsSecondary(client);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        Shop_OpenWeapons(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Shop_OpenClasses(int client)
{
    bool hasClass = Classes_HasClass(client);
    char currentClass[32];

    if (hasClass)
    {
        Classes_GetClassName(Classes_GetClass(client), currentClass, sizeof(currentClass));
        FormatEx(currentClass, sizeof(currentClass), "Classe: %s", currentClass);
    }
    else
        strcopy(currentClass, sizeof(currentClass), "Aucune classe");

    Menu menu = new Menu(Shop_ClassesHandler);
    menu.SetTitle("=[ CLASSE ]=\nCredits: %d¢  |  %s\n1 seule classe par partie\n ",
                  Economy_GetCredits(client), currentClass);
    menu.ExitBackButton = true;

    char label[96], name[32], desc[64];

    for (int i = 0; i < CLASS_COUNT; i++)
    {
        Classes_GetClassName(i, name, sizeof(name));
        Classes_GetClassDesc(i, desc, sizeof(desc));
        bool isOwned = hasClass && Classes_GetClass(client) == i;

        if (isOwned)
            FormatEx(label, sizeof(label), "[ACTIVE] %s  |  %s", name, desc);
        else if (hasClass)
            FormatEx(label, sizeof(label), "%s — %d¢  (classe déjà prise)", name, Classes_GetClassCost(i));
        else
            FormatEx(label, sizeof(label), "%s — %d¢  |  %s", name, Classes_GetClassCost(i), desc);

        char id[4];
        IntToString(i, id, sizeof(id));

        int draw = ITEMDRAW_DEFAULT;
        if (isOwned || (hasClass && !isOwned)) draw = ITEMDRAW_DISABLED;

        menu.AddItem(id, label, draw);
    }

    menu.Display(client, RoundToFloor(PREP_TIME));
}

public int Shop_ClassesHandler(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[4];
        menu.GetItem(param2, info, sizeof(info));
        Classes_Buy(client, view_as<ClassType>(StringToInt(info)));
        Shop_OpenClasses(client);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        Shop_Open(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Shop_OpenConsumables(int client)
{
    Menu menu = new Menu(Shop_ConsumablesHandler);
    menu.SetTitle("=[ CONSOMMABLES ]=\nCredits: %d¢\n ",
                  Economy_GetCredits(client));
    menu.ExitBackButton = true;

    char label[64];

    FormatEx(label, sizeof(label), "Kit médical (+50 HP)  —  %d¢", COST_HEALTH_KIT);
    menu.AddItem("health", label);

    FormatEx(label, sizeof(label), "Munitions (refill complet)  —  %d¢", COST_AMMO);
    menu.AddItem("ammo", label);

    FormatEx(label, sizeof(label), "Grenades x2 (HE)  —  %d¢", COST_GRENADES);
    menu.AddItem("grenades", label);

    FormatEx(label, sizeof(label), "Armure complète (kevlar+casque)  —  %d¢", COST_ARMOR);
    menu.AddItem("armor", label);

    menu.Display(client, RoundToFloor(PREP_TIME));
}

public int Shop_ConsumablesHandler(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[16];
        menu.GetItem(param2, info, sizeof(info));

        if (StrEqual(info, "health"))
        {
            if (Economy_Spend(client, COST_HEALTH_KIT))
            {
                int maxhp = Classes_GetMaxHP(client);
                int hp    = GetClientHealth(client);
                int gain  = (hp + 50 > maxhp) ? (maxhp - hp) : 50;
                if (gain > 0) SetEntityHealth(client, hp + gain);
                PrintToChat(client, "%s \x04Kit médical\x01 +%d HP  (total: %d/%d)",
                            PLUGIN_TAG, gain, hp + gain, maxhp);
            }
        }
        else if (StrEqual(info, "ammo"))
        {
            if (Economy_Spend(client, COST_AMMO))
            {
                Classes_RefillAmmo(client);
                PrintToChat(client, "%s \x04Munitions\x01 rechargées !", PLUGIN_TAG);
            }
        }
        else if (StrEqual(info, "grenades"))
        {
            if (Economy_Spend(client, COST_GRENADES))
            {
                GivePlayerItem(client, "weapon_hegrenade");
                GivePlayerItem(client, "weapon_hegrenade");
                PrintToChat(client, "%s \x04x2 grenades HE\x01 !", PLUGIN_TAG);
            }
        }
        else if (StrEqual(info, "armor"))
        {
            if (Economy_Spend(client, COST_ARMOR))
            {
                GivePlayerItem(client, "item_assaultsuit");
                PrintToChat(client, "%s \x04Armure\x01 équipée !", PLUGIN_TAG);
            }
        }

        Shop_OpenConsumables(client);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        Shop_Open(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}
