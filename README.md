# Outbreak Protocol

**Survivre. S'adapter. Escalader.**

Plugin SourceMod pour Counter-Strike: Source — survival coopératif en vagues de zombies.

Les joueurs s'affrontent à des vagues de zombies de plus en plus difficiles. Entre chaque vague, un temps de préparation permet d'acheter des perks, d'upgrader ses armes via le Pack-a-Punch, et de choisir ou faire évoluer sa classe parmi 15 disponibles réparties en 4 tiers. Toutes les 5 vagues, un boss apparaît — le tuer débloque les tiers suivants et récompense les joueurs en Soul Fragments. Si un coéquipier tombe à terre, il peut être ranimé avant de mourir définitivement.

---

## Prérequis

- Counter-Strike: Source (serveur dédié)
- [MetaMod: Source](https://www.metamodsource.net/) 1.11+
- [SourceMod](https://www.sourcemod.net/) 1.11+

---

## Installation

### 1. Compiler

Depuis `addons/sourcemod/scripting/` :

```bash
spcomp outbreak_protocol.sp -i include/ -o ../plugins/outbreak_protocol.smx
```

> Requiert `spcomp` fourni avec SourceMod 1.11+.

### 2. Déployer

Copier le contenu du dépôt dans le dossier `cstrike/` du serveur :

```
cstrike/
└── addons/
    └── sourcemod/
        ├── plugins/
        │   └── outbreak_protocol.smx   ← plugin compilé
        ├── scripting/                   ← optionnel, sources uniquement
        └── include/
            └── outbreak.inc
```

Copier également les sons custom dans `cstrike/sound/outbreak/`.

### 3. Lancer

Aucune configuration supplémentaire requise. Le plugin applique ses propres convars au chargement de la map (roundtime, autoteambalance, buytime…).

Pour démarrer une partie manuellement :

```
sm_start
```

Le démarrage automatique se déclenche dès qu'un joueur se connecte.

---

## Commandes

### Joueurs

| Commande | Description |
|---|---|
| `!shop` / `sm_shop` | Ouvre le shop inter-vague |
| `!perks` / `sm_perks` | Affiche les perks actifs |
| `!stats` / `sm_stats` | Affiche les stats de la session |
| `!pak` / `sm_pak` | Upgrade l'arme active (Pack-a-Punch) |

### Admins (`ADMFLAG_GENERIC`)

| Commande | Description |
|---|---|
| `sm_start` | Lance le jeu (vague 1) |
| `sm_wave_start <N>` | Force le démarrage de la vague N |
| `sm_wave_reset` | Reset toutes les vagues |
| `sm_give_credits <joueur> <montant>` | Donne des crédits à un joueur |
| `sm_powerup [0-3]` | Spawn un power-up (sans arg = aléatoire) |

---

## Structure

```
addons/sourcemod/
├── scripting/
│   ├── outbreak_protocol.sp    ← entry point
│   └── outbreak/
│       ├── waves.sp            ← gestion des vagues
│       ├── zombies.sp          ← spawn, types, comportements
│       ├── economy.sp          ← crédits (argent in-game natif CSS)
│       ├── classes.sp          ← 15 classes joueur (4 tiers)
│       ├── perks.sp            ← perks achetables
│       ├── shop.sp             ← menu inter-vague
│       ├── hud.sp              ← HUD et feedback visuel
│       ├── revive.sp           ← système de relève
│       ├── killstreak.sp       ← killstreaks et bonus
│       ├── powerups.sp         ← power-ups de map
│       ├── weapons_pak.sp      ← Pack-a-Punch (upgrade armes)
│       ├── stats.sp            ← stats session
│       └── rpg.sp              ← progression RPG
└── include/
    └── outbreak.inc            ← types, constantes, enums partagés
```
