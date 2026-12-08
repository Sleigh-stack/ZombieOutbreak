<div align="center">

<img src="assets/banner.svg" alt="ProjectOutbreak — a Roblox wave-defense game built with Rojo" width="100%">

**Hold the town. Survive the waves. Spend what you earn before the next one.**

[![License](https://img.shields.io/badge/license-not%20selected-6b7280.svg)](#license)
[![Roblox](https://img.shields.io/badge/Roblox-Studio-00a2ff?logo=roblox&logoColor=white)](https://create.roblox.com/)
[![Rojo](https://img.shields.io/badge/Rojo-7.x-ff6b6b)](https://rojo.space/)
[![Luau](https://img.shields.io/badge/Luau-typed-4f8ef7)](https://luau.org/)
[![Architecture](https://img.shields.io/badge/server-authoritative-84cc16)](#architecture)

</div>

---

## Overview

ProjectOutbreak is a multiplayer wave-defence game for Roblox, written as a proper Rojo project rather than a
place file: source lives on disk, syncs into Studio, and can be reviewed in a diff.

Players defend a small town against escalating waves of infected. Coins earned from kills fund better
equipment, equipment changes the tempo of a run, and every tuning value lives in one configuration module so
balance work never touches game logic.

> **IMPORTANT**
> Game state is server-authoritative. Clients send inputs and receive replicated state; they never decide
> damage, rewards or purchases. Anything that breaks that rule will be rejected in review.

---

## Table of contents

- [Features](#features)
- [Architecture](#architecture)
- [Requirements](#requirements)
- [Installation](#installation)
- [Running the game](#running-the-game)
- [Configuration and balancing](#configuration-and-balancing)
- [Extending the game](#extending-the-game)
- [Project structure](#project-structure)
- [Dependencies](#dependencies)
- [Contributing](#contributing)
- [Roadmap](#roadmap)
- [License](#license)

---

## Features

**Wave loop**

- Intermission, lobby countdown, wave start delay and per-wave creature scaling.
- Wave size grows by five creatures per wave; health scales by a 1.1 multiplier per wave.
- Swift infected begin appearing at wave 3, heavy infected at wave 5.
- Concurrent-creature cap (50) protects the server from runaway spawns.

**Creatures**

| Type | Speed | Health | Damage | Reward |
|---|---|---|---|---|
| Standard Infected | 12 | 30 | 10 | 10 |
| Swift Infected | 24 | 20 | 6 | 15 |
| Heavy Infected | 7 | 80 | 20 | 25 |

Creature AI uses pathfinding with a configurable search radius, attack range, path recalculation interval and
lost-target timeout.

**Economy and equipment**

| Equipment | Cost | Damage | Fire rate | Ammo | Reload |
|---|---|---|---|---|---|
| Basic Blaster | 0 | 15 | 0.5 s | 30 | 2.0 s |
| Rapid Blaster | 250 | 8 | 0.15 s | 50 | 2.5 s |
| Heavy Blaster | 500 | 40 | 1.2 s | 15 | 3.5 s |

Kill rewards, a 50-coin wave completion bonus, per-player data (coins, owned equipment) and purchase
validation on the server.

**Interface**

- `MainUI.rbxmx` screen GUI with HUD and shop wiring.
- Client controllers for UI updates, equipment/firing and shop interaction.

---

## Architecture

```mermaid
flowchart TB
  subgraph Shared["ReplicatedStorage — shared"]
    Config["GameConfig.lua<br/>all balance values"]
    Creatures["CreatureConfigs.lua<br/>creature definitions"]
    Constants["Constants.lua"]
    Types["Types.lua<br/>Luau type definitions"]
    Utility["Utility.lua"]
    Remotes["Remotes/init.lua<br/>CreatureHit · ShopPurchase · UpdateCoins"]
  end

  subgraph Server["ServerScriptService — authoritative"]
    Main["Main.server.lua<br/>bootstrap"]
    Waves["WaveManager<br/>intermission · scaling"]
    Spawner["CreatureSpawner<br/>spawn points"]
    AI["CreatureAI<br/>pathfinding · attack"]
    Economy["Economy<br/>rewards · bonus"]
    Shop["ShopManager<br/>purchase validation"]
    Data["PlayerData<br/>coins · inventory"]
  end

  subgraph Client["StarterPlayerScripts — presentation"]
    UI["UIController"]
    Equip["EquipmentController<br/>firing · ammo"]
    ShopUI["ShopController"]
  end

  Main --> Waves
  Waves --> Spawner
  Spawner --> AI
  AI --> Economy
  Economy --> Data
  Shop --> Data
  Config --> Waves
  Config --> AI
  Config --> Economy
  Config --> Shop
  Creatures --> Spawner
  Server --> Remotes
  Remotes --> Client
  Client --> Remotes
```

Server scripts own truth; client scripts own presentation and input. The `Remotes` module creates every
remote in one place so names cannot drift between server and client.

---

## Requirements

| Requirement | Version |
|---|---|
| Roblox Studio | Current release |
| Rojo | 7.x or newer |
| Aftman or Foreman | Optional, for toolchain pinning |

### Installing Rojo

```bash
# Aftman (recommended)
aftman add rojo-rbx/rojo

# or Foreman
foreman add rojo-rbx/rojo
```

Manual installs are available from [Rojo releases](https://github.com/rojo-rbx/rojo/releases); put the binary
on your `PATH` and verify with `rojo --version`.

---

## Installation

```bash
git clone https://github.com/Sleigh-stack/ZombieOutbreak.git
cd ZombieOutbreak
```

The repository is the source of truth — there is no committed `.rbxl` place file.

---

## Running the game

### Live sync (development)

```bash
rojo serve
```

1. Open Roblox Studio and create a **Baseplate** place.
2. In the **Plugins** tab choose **Rojo → Connect** (`127.0.0.1:6587`).
3. Files on disk sync into Studio as you edit.

### One-time build

```bash
rojo build default.project.json --output ProjectOutbreak.rbxlx
```

Open the generated place file directly.

> **TIP**
> Test with **two** Studio clients (Test → Clients: 2). Coins, purchases and wave state are per-player and
> replicated; a solo playtest hides most integration bugs.

---

## Configuration and balancing

All tunables live in `src/ReplicatedStorage/Shared/GameConfig.lua`:

| Group | Keys |
|---|---|
| Round flow | `IntermissionDuration`, `LobbyCountdown`, `WaveStartDelay` |
| Wave scaling | `BaseCreatureCount`, `CreatureIncreasePerWave`, `SwiftWaveInterval`, `HeavyWaveInterval`, `MaxConcurrentCreatures` |
| Creature AI | `CreatureSearchRadius`, `CreatureAttackRange`, `CreaturePathRecalcInterval`, `CreatureLostTargetTimeout` |
| Economy | `CoinReward`, `WaveCompletionBonus`, `StartingCoins` |
| Equipment | `Equipment` table (cost, damage, fire rate, ammo, reload) |
| Players | `PlayerHealth`, `PlayerRespawnTime` |

> **NOTE**
> `CreatureConfigs.lua` and `GameConfig.CreatureStats` both describe creatures. When adding a type, update
> both until the duplication is removed — see the roadmap.

---

## Extending the game

**Add a creature type**

1. Add an entry to `src/ReplicatedStorage/Assets/CreatureConfigs.lua`.
2. Add matching stats and a `CoinReward` entry in `GameConfig.lua`.
3. Optionally schedule it in `WaveManager`'s wave-building logic.

**Add equipment**

1. Add an entry under `GameConfig.Equipment`.
2. The shop lists it automatically; `EquipmentController` reads its stats from config.

**Add a spawn point**

Insert a `Part` into `Workspace/CreatureSpawns` in Studio. The spawner discovers all parts in that folder at
runtime — no code change required.

**Add a map**

Build the map as a single `Model`, export it as `.rbxmx`, place it in `src/Workspace/Map/`, and confirm
`default.project.json` points at the folder.

---

## Project structure

```
ZombieOutbreak/
├── assets/
│   └── banner.svg
├── default.project.json          # Rojo project definition
├── src/
│   ├── ReplicatedStorage/
│   │   ├── Assets/CreatureConfigs.lua
│   │   ├── Remotes/init.lua      # every RemoteEvent, created once
│   │   └── Shared/               # Constants · GameConfig · Types · Utility
│   ├── ServerScriptService/      # Main · WaveManager · CreatureSpawner
│   │                             # CreatureAI · Economy · ShopManager · PlayerData
│   ├── StarterPlayer/StarterPlayerScripts/
│   │   ├── EquipmentController.client.lua
│   │   ├── ShopController.client.lua
│   │   └── UIController.client.lua
│   ├── StarterGui/MainUI.rbxmx
│   └── Workspace/
│       ├── CreatureSpawns/SpawnPoint1.rbxmx
│       └── Map/TownMap.rbxmx
├── README.md
└── .gitignore
```

---

## Dependencies

- **Roblox Studio** — the runtime and editor.
- **Rojo 7.x** — file-system to Studio sync and place building.
- **Luau** — Roblox's typed Lua dialect; `Types.lua` carries the shared type definitions.

No package manager, no third-party runtime libraries.

---

## Contributing

Read [`CONTRIBUTING.md`](CONTRIBUTING.md). The short version: keep logic server-side, put numbers in
`GameConfig`, and test with two clients before opening a pull request.

> **WARNING**
> Never move damage calculation, reward granting or purchase validation to a client script. Exploits in
> Roblox games almost always start with a client that was trusted.

---

## Roadmap

- [ ] Remove the duplication between `CreatureConfigs.lua` and `GameConfig.CreatureStats`
- [ ] Server-side rate limiting on `CreatureHit` and `ShopPurchase`
- [ ] Equipment upgrades and a persistent profile store (DataStore)
- [ ] Round results screen with per-player statistics
- [ ] Ranged creature variants and a boss wave every tenth round

---

## License

No license has been selected for this repository, so all rights are reserved. Open an issue if you need a
specific license for reuse.

---

<div align="center">
<sub>Source on disk, logic on the server, numbers in one file.</sub>
</div>
