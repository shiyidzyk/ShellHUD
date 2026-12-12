# ShellHUD — Buckshot Roulette ammo HUD & sequence reveal

![License](https://img.shields.io/badge/license-GPL--3.0-blue)
![Version](https://img.shields.io/badge/version-1.1.1-green)
![Requires](https://img.shields.io/badge/requires-ShellMods%20API%20v1-3A70FF)
![Game](https://img.shields.io/badge/Buckshot%20Roulette-2.2.0.6-lightgrey)

Compatible with Buckshot Roulette **v2.2.0.6** (Steam / Windows) · Engine: Godot 4.1.1
Licensed under **GPL-3.0** · **Unofficial**, not affiliated with the game's developer.

[简体中文](README.md)　｜　English

> **This is a mod for the [ShellMods](https://github.com/shiyidzyk/ShellMods) framework — it cannot be installed on its own.**
> It declares a dependency on ShellMods API v1 and is only loaded by the framework (ModCore 1.1.0 or newer).
>
> Want the standalone 1.0.0 that needs no framework? It is kept in the [`v1.0.0`](https://github.com/shiyidzyk/ShellHUD/tree/v1.0.0) tag and on [Nexus Mods](https://www.nexusmods.com/buckshotroulette/mods/16). **Do not install both** — you would get two HUDs drawn on top of each other.

---

## 0. Disclaimer (read before use)

This is a **third-party, unofficial, unauthorized** game mod. Downloading, installing or using it means you have read and accept all of the following.

**1. Not affiliated with the game.** This project is written independently by an individual developer and has **no affiliation, partnership, sponsorship or endorsement** with Mike Klubnika (the developer of Buckshot Roulette), its publisher, or Steam. Game names and related trademarks belong to their respective owners; they are mentioned here only to state compatibility.

**2. No game files, no game source code.** The repository contains only the project's own scripts and documentation. It contains **no** game executable, art, audio, text or save data, and **no** code decompiled, unpacked or extracted from the game. You must own a legitimately purchased copy of the game.

**3. You bear all risk.** The mod works by reading data inside the running game process, read-only, but it is still an injected mod and may (without limitation) cause crashes or freezes, corrupted saves, conflicts with other mods, detection by anti-cheat systems, being reported as cheating in multiplayer, or account restrictions and bans. **The author accepts no responsibility for any of these consequences, including data loss, account loss, or loss of time and money.**

**4. No warranty.** Provided "as is", without any express or implied warranty, including merchantability, fitness for a particular purpose and non-infringement. The author does not promise continued maintenance, compatibility with future game versions, or fixes for any defect.

**5. Be fair in multiplayer.** In a multiplayer lobby this tool exposes information other players do not have. **Use it only with the informed consent of the other players at the table, or in single-player, private rooms and games with friends.**

**6. Legal compliance.** If the laws of your country or region, or your agreements with the platform, do not permit modifications of this kind, do not download, install, use or redistribute this project.

**7. Full terms.** The above is a plain-language summary of [GPL-3.0 sections 15 and 16](https://www.gnu.org/licenses/gpl-3.0.html#section15). Where it conflicts with the English text in the `LICENSE` file, the `LICENSE` file governs.

---

## 1. What this version is

Since 1.1.0, ShellHUD stopped being a standalone autoload script that writes its own `override.cfg` and became a mod under the ShellMods framework:

| | v1.0.0 standalone | v1.1.x (this branch) |
| --- | --- | --- |
| Install | Drop the folder into the game directory, run `install.cmd` | Install ShellMods, put the mod in `_shellmods\mods\shellhud\` (or import it in the manager) |
| Game internals | Finds nodes and reads fields itself | Everything goes through ShellMods API; no game node names in this repo |
| Log | `ShellHUD\shell_hud_debug.log` | `_shellmods\modcore.log` |
| Enable / disable | Delete the folder | A switch in the manager, written to `mods.json` |
| When a field disappears | The HUD warns by itself | The framework reports "load failed + reason" in `last_session.json` |

The upside: when the game changes its internals, only ShellMods' `api.gd` needs fixing and the HUD itself stays untouched. The downside: one prerequisite.

## 2. Dependency & installation

**Requires ShellMods (ModCore 1.1.0+ / ShellMods API v1) to be installed first.**

The mod declares the three API capabilities it actually uses:

```json
"api_version": 1,
"requires": ["health", "shell", "item"]
```

- `health` — both players' health (hit detection, health readout)
- `shell` — chamber size and sequence (live/blanks/remaining, reveal modes)
- `item` — item events (beer eject counter, inverter)

The framework checks these before loading: a missing capability does not crash, but is recorded in `last_session.json` as "load failed + reason". Multiplayer additionally uses `mp_read`, which is optional — without it the HUD simply shows only local data and still loads.

**Install**

1. Install the framework first, following [ShellMods](https://github.com/shiyidzyk/ShellMods#readme) (run its `install.cmd`).
2. Copy these three files into `_shellmods\mods\shellhud\`: `hud.gd`, `mod.json`, `mod.api.json`.
3. Launch the game once, or open the manager (`_shellmods\manager\manager.cmd`) and check that ShellHUD shows "enabled · running fine".

```
Buckshot Roulette_windows\
├─ Buckshot Roulette.exe
├─ override.cfg                       ← written by ShellMods' install.cmd: one ModCore= line
└─ _shellmods\
   ├─ core.gd  api.gd  mods.json  modcore.log
   ├─ mods\
   │  └─ shellhud\                    ← this mod
   │     ├─ hud.gd
   │     ├─ mod.json                  ← id, version, entry, requires
   │     ├─ mod.api.json              ← declares ShellMods API
   │     └─ shell_hud_config.cfg      ← created on first run, stores the mode
   └─ manager\                        ← optional manager UI
```

**Migrating from the standalone version:** delete the `ShellHUD\` folder in the game directory, then run ShellMods' `install.cmd` again (it removes the old `ShellHUD=` autoload line from `override.cfg`). Running both gives you two HUDs.

## 3. Features

**Stats line (always on)**
- `Chamber  live 3  blank 1  total 4` — remaining live rounds / blanks / total

**Cumulative line (always on)**
- `Fired live5/blank4`, `You hit 2`, `Dealer hit 1`, `Inverter 1`, `Beer 2` (in multiplayer "Dealer hit" becomes "Opponent hit")

**Language and font**: follows the game's current language live (changing language in-game takes effect immediately, no restart), covering all 16 languages the game ships; unknown locales fall back to English. Fonts prefer the theme font the game is already using, then the matching per-language font, then a system font.

Reset timing: normal mode starts counting at the first chamber load of round 1 and stops when you die or win; Double or Nothing until death; nothing is saved between sessions.

**Reveal line (mode-dependent)**

| Mode | Shows | Single-player | MP host | MP client |
|---|---|---|---|---|
| OFF | nothing | √ | √ | √ |
| PROB | `Next live chance 75%` | always | always | always |
| NEXT | `Next: live` / `Next: blank` | `F`, 3 s, unlimited | `F`, 3 s, **3 per match** | always, answers when shell 0 is known, otherwise "unknown", **no cost** |
| FULL | the whole chamber as squares | always | always | always; known positions filled, unknown as dotted frames |

```
┌┐
│■│ □ ■ □ □     ← the first one, gold-framed, is "next"
└┘
■ filled = live　□ hollow = blank　· dotted = unknown (MP client only)
```

The panel width shrinks to the longest of the three lines; it occupies a small patch (~200×45 px) in the bottom-left corner over 24% black.

## 4. Keys

| Key | Action |
|---|---|
| `F7` | cycle OFF → PROB → NEXT → FULL → OFF |
| `F8` | switch to OFF |
| `F9` | switch to PROB |
| `F10` | switch to NEXT |
| `F11` | switch to FULL |
| `F` | reveal once in NEXT mode (free for MP clients) |
| `F5` | cursor rescue: reset the game's custom cursor and force it visible |
| `F6` | toggle the whole HUD (counters keep running) |

The mode is stored in `shell_hud_config.cfg` next to the mod and remembered across launches; in multiplayer the `F` allowance resets to 3 each match.

If a hotkey collides with another mod, ShellMods records it in `last_session.json` (`hotkey_conflicts`) and the manager surfaces it.

## 5. Logs & troubleshooting

- Unified log: `_shellmods\modcore.log` (HUD lines are prefixed `[shellhud]`); the manager can tail and filter it.
- Last session snapshot: `_shellmods\last_session.json` — versions, capability map (`features`), per-mod load result and reason, hotkey conflicts.
- Structure changes: if the API cannot find a field after a game update, the HUD will not crash the game; it shows a one-time "game structure changed" notice and logs which field is missing, while the matching capability turns `false` in `last_session.json`.

## 6. Known limitations

- Pinned to v2.2.0.6 + Godot 4.1.1; after a game update, ShellMods' `api.gd` has to be adapted first.
- Multiplayer shows only your own data (the other three players' chambers are not in the local process).
- The MP client's sequence is **partial**: only magnifier, inverter, burnt phone and already-fired shells can be known; the rest stays unknown — the game keeps the real order in the host process by design.
- The MP client's counts are inferred from events; a severe stutter that skips a whole interaction can be off by one, corrected on the next shot via the length anchor.
- Read-only: it neither modifies saves nor game logic.

## 7. Feedback

Use [Issues](https://github.com/shiyidzyk/ShellHUD/issues) — there are bug and feature templates. Please include: the last ~30 lines of `_shellmods\modcore.log`, the game version, whether you were in single-player or multiplayer (host/client), and the HUD mode and game language at the time. Requests about the game itself, cracks or activators are not handled.

## 8. License

Released under the **GNU General Public License v3.0** (SPDX: `GPL-3.0-only`); the full text is in [`LICENSE`](LICENSE). Copyright stays with the author; the license grants rights, it does not transfer copyright.

**You may** use, copy, modify and redistribute it, including for a fee (without adding further restrictions downstream).

**If you distribute a modified version** (GitHub, zip, mod pack, sale — all count), you must: keep it GPL-3.0; provide the complete corresponding source, including all your changes; keep the original copyright and license notices with the full `LICENSE`; and state clearly what you changed and when.

Using it locally without distributing it carries none of those obligations. GPL-3.0 section 11 contains an express patent grant and terminates it if you sue over the project; sections 15 and 16 are the warranty and liability limits; the grant is **irrevocable**.

**Attribution request (not a license term):** if you build on this, a line linking back to this repository in your README is appreciated.

---

## 中文

见 [README.md](README.md)。
