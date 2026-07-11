# ZombieOutbreak

A server-authoritative, round-based Roblox co-op survival game built with Rojo 7.

## Gameplay

Players defend the plaza of a procedurally generated abandoned town — roads, brick buildings, wrecked cars, crates, dead trees, and streetlights — through endlessly scaling zombie waves. Kills and completed waves award coins spent in the armory on stronger weapons.

- Zombie classes: Walker, Runner, Brute, and an Abomination boss every 5 waves
- Weapons: Ranger pistol (issued), Viper SMG, Judge shotgun, Longeye rifle, and Breaker LMG — each with damage, fire rate, magazine, reload, spread, price, and wave unlock requirements
- Health/damage scale each wave; wave clears grant a coin bonus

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
