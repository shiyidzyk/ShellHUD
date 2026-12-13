# ShellHUD — ammo stats & sequence reveal

![License](https://img.shields.io/badge/license-GPL--3.0-blue)
![Version](https://img.shields.io/badge/version-1.1.2-green)
![Requires](https://img.shields.io/badge/requires-ShellMods%20API%20v1-3A70FF)
![Game](https://img.shields.io/badge/Buckshot%20Roulette-2.2.0.6-lightgrey)

Compatible with Buckshot Roulette **2.2.0.6** (Steam / Windows) · Engine: Godot 4.1.1
License: **GPL-3.0** · **Unofficial**, not affiliated with the game's developer.

[简体中文](README.md)　｜　English

> This is a mod for the [ShellMods](https://github.com/shiyidzyk/ShellMods) framework and cannot be installed on its own. `mod.json` declares ShellMods API v1; the framework (ModCore 1.2.0+) has to load it.
>
> The standalone 1.0.0 that needs no framework is kept in the [`v1.0.0`](https://github.com/shiyidzyk/ShellHUD/tree/v1.0.0) tag and on [Nexus Mods](https://www.nexusmods.com/buckshotroulette/mods/16). **Do not install both** — you get two HUDs drawn on top of each other.

---

## Disclaimer

- Third-party, unofficial, unauthorized work. No affiliation, partnership or endorsement with Mike Klubnika (developer of Buckshot Roulette), its publisher or Steam. Game names and trademarks belong to their respective owners and are mentioned only to state compatibility.
- Reads fields in the running game's memory, read-only; it does not modify saves or game logic. It is still an injected mod and may cause crashes, freezes, conflicts with other mods, or be judged as cheating in a match. You bear the consequences.
- In multiplayer it exposes information other players at the table do not have. Use it with their informed consent, or only in single-player and games with friends.
- Provided as is, without any express or implied warranty.

---

## Requirements

Capabilities declared in `mod.json`:

```json
"api_version": 1,
"requires": ["health", "shell", "item"]
```

| Capability | Used for |
| --- | --- |
| `health` | Both players' health (hit detection, health changes) |
| `shell` | Chamber size and sequence (live / blanks / remaining, reveal) |
| `item` | Item events (beer eject count, inverter) |

Multiplayer additionally uses `mp_read`, which is not listed in `requires`: it is optional, and when unavailable the HUD simply shows local data and still loads.

If a required capability is missing, the mod is not loaded and the reason is written to `last_session.json`; loading is retried once the capability appears.

The inverter counter relies on the framework's `item_count()`; only builds that provide it (v1.2.0 and later) can count by item quantity. On an older framework it falls back to the previous check (whether shell 0 flipped), where handcuffs or the hand saw — both reorder the chamber — could be miscounted as one inverter.

## Installation

1. Install the framework first, following [ShellMods](https://github.com/shiyidzyk/ShellMods#readme) (run its `install.cmd`).
2. Put `hud.gd`, `mod.json` and `mod.api.json` into `_shellmods\mods\shellhud\`, or import this repository's zip in the manager.
3. Launch the game, or open the manager (`_shellmods\manager\manager.cmd`) and check that ShellHUD reads "enabled · running fine".

```
Buckshot Roulette_windows\
├─ Buckshot Roulette.exe
├─ override.cfg                       ← one ModCore= line, written by ShellMods' install.cmd
└─ _shellmods\
   ├─ core.gd  api.gd  mods.json  modcore.log
   ├─ mods\
   │  └─ shellhud\
   │     ├─ hud.gd
   │     ├─ mod.json                  ← id, version, entry, requires
   │     ├─ mod.api.json              ← declares ShellMods API
   │     └─ shell_hud_config.cfg      ← created on first run, stores the mode
   └─ manager\                        ← optional manager UI
```

**Migrating from standalone 1.0.0:** delete the `ShellHUD\` folder in the game directory and run ShellMods' `install.cmd` again (it removes the old `ShellHUD=` line from `override.cfg`).

## Features

**Stats line (always on)**

`Chamber  live 3  blank 1  total 4` — remaining live rounds, blanks and total.

**Cumulative line (always on)**

`Fired live5/blank4`, `You hit 2`, `Dealer hit 1`, `Inverter 1`, `Beer 2`; in multiplayer "Dealer hit" reads "Opponent hit".

The inverter counter increments when the player's inverter count drops by one. Actions that only reorder the chamber, such as handcuffs or the hand saw, no longer count.

**Language and font**: follows the game's current language live, no restart; covers the 15 languages the game ships, unknown locales fall back to English.

**Reset timing**: normal mode counts from the first chamber load of round 1 until you die or win; Double or Nothing counts until death; nothing is kept between sessions.

**Reveal line (per mode)**

| Mode | Shows | Single-player | MP host | MP client |
| --- | --- | --- | --- | --- |
| OFF | nothing | √ | √ | √ |
| PROB | `Next live chance 75%` | always | always | always |
| NEXT | `Next: live` / `Next: blank` | `F`, 3 s, unlimited | `F`, 3 s, 3 per match | always; answers when shell 0 is known, otherwise "unknown", no allowance used |
| FULL | the whole chamber as squares | always | always | always; known filled/hollow, unknown as dotted frames |

```
┌┐
│■│ □ ■ □ □     ← the gold-framed one is "next"
└┘
■ filled = live　□ hollow = blank　· dotted = unknown (MP client only)
```

The panel width follows the longest of the three lines and takes about 200×45 px in the bottom-left corner over 24% black.

## Keys

| Key | Action |
| --- | --- |
| `F7` | cycle OFF → PROB → NEXT → FULL → OFF |
| `F8` / `F9` / `F10` / `F11` | switch directly to OFF / PROB / NEXT / FULL |
| `F` | reveal once in NEXT mode (free for MP clients) |
| `F5` | cursor rescue: reset the game's custom cursor and force it visible |
| `F6` | toggle the whole HUD (counters keep running) |

The mode is stored in `shell_hud_config.cfg` next to the mod and kept across launches; in multiplayer the `F` allowance resets to 3 each match.
If a hotkey collides with another mod, ShellMods records it under `hotkey_conflicts` in `last_session.json`.

## Logs & troubleshooting

- Unified log: `_shellmods\modcore.log`, this mod's lines prefixed `[shellhud]`; the manager can tail and filter it.
- Last session snapshot: `_shellmods\last_session.json` — versions, capability map, per-mod load result and reason, hotkey conflicts.
- If a game update removes a field, the HUD does not crash the game: it shows a one-time "game structure changed" notice and logs the missing field, while the matching capability turns `false` in `last_session.json`.

## Known limitations

- Pinned to 2.2.0.6 + Godot 4.1.1; after a game update, ShellMods' `api.gd` has to be adapted first.
- Multiplayer shows local data only; other players' chambers are not in the local process.
- The MP client's sequence is partial: only magnifier, inverter, burnt phone and already-fired shells can be known; the rest stays unknown because the real order lives in the host process.
- The MP client's counts are inferred from events; a severe stutter that skips a whole interaction can be off by one and is corrected on the next shot via the length anchor.

## Related

- [ShellMods](https://github.com/shiyidzyk/ShellMods) — the framework this mod requires.
- [ShellHUD Trainer](https://github.com/shiyidzyk/ShellHUD-Trainer) — a debug trainer by the same author.

## Feedback

Use [Issues](https://github.com/shiyidzyk/ShellHUD/issues) — bug and feature templates are available. Please include the last ~30 lines of `_shellmods\modcore.log`, the game version, single- or multiplayer (host/client), and the HUD mode and game language at the time.

## License

GPL-3.0-only; the full text is in [`LICENSE`](LICENSE). If you distribute a modified version, you must keep GPL-3.0, provide the complete corresponding source, keep the copyright and license notices, and state what you changed and when.
