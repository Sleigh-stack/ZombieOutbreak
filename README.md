# ZombieOutbreak

A server-authoritative, round-based Roblox co-op survival game built with Rojo 7.

## Gameplay

Players defend the center of an abandoned town through endlessly scaling zombie waves. Kills and completed waves award coins; the armory opens during the lobby and intermissions so players can unlock and equip stronger weapons.

Controls:

- Left mouse: fire
- R: reload
- B: toggle armory

## Build and sync

From the repository root:

```bash
rojo serve default.project.json
```

Connect the Rojo Studio plugin to the displayed address. To produce a place file instead:

```bash
rojo build default.project.json --output ZombieOutbreak.rbxlx
```

## Architecture

- `Main.server.lua` is the only server entry script.
- Every other server system is a ModuleScript (`.lua`).
- `Main.client.lua` generates and controls the complete HUD and armory.
- `default.project.json` creates all RemoteEvents and RemoteFunctions as real Roblox instances.
- `MapBuilder.lua` generates the arena, spawn locations, lighting, and zombie container at startup.
- `GameConfig.lua` is the single source of truth for weapon, zombie, wave, economy, and timing balance.

Damage, ammunition, fire rate, purchases, unlock ownership, coins, kills, and wave progression are all validated and mutated on the server. Client requests contain only an aim ray or requested weapon key; clients cannot choose damage or coin values.
