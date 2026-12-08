# Contributing to ProjectOutbreak

A Roblox wave-defence game written as a Rojo project. Contributions are welcome.

## Getting set up

```bash
git clone https://github.com/Sleigh-stack/ZombieOutbreak.git
cd ZombieOutbreak
rojo serve
```

Connect Roblox Studio to `127.0.0.1:6587` through the Rojo plugin and start a two-client playtest.

## House rules

1. **The server is authoritative.** Damage, rewards, purchases and wave state are decided on the server.
   Client scripts render and send inputs only.
2. **Numbers belong in `GameConfig`.** If you find yourself writing a literal damage value in a script, move
   it to the configuration module.
3. **Remotes are created in one place.** Add them to `src/ReplicatedStorage/Remotes/init.lua` so names cannot
   drift between server and client.
4. **Typed Luau.** `Types.lua` holds shared types; use them in new public functions.
5. **Test with two clients.** A solo playtest does not exercise replication.
6. **No committed place files.** `rojo build` output stays out of the repository.

## What to work on

- Wave pacing and creature variety.
- Server-side validation and anti-exploit hardening.
- UI clarity: what is happening, what am I earning, what can I afford.
- Map and spawn-point content.

Open an issue before large mechanics changes.

## Commits

Conventional commits: `feat:`, `fix:`, `balance:`, `refactor:`, `docs:`, `chore:`.

`balance:` is used for value-only tuning changes so they are easy to find and revert.
