# Campaign Stat Archive (XCOM 2 WOTC)

Personal-use War of the Chosen mod. When a **Character Pool** soldier ranks up, it writes an `exec`-ready `.txt` of their **base** stats so you can carry growth into the next campaign.

Restore the same way you do today:

```text
exec Jane_Doe.txt
```

Piece 2 (auto-apply on recruit from the Character Pool) is intentionally out of scope for this MVP.

## What V1 does

- Listens for the game’s `UnitRankUp` event on the strategy layer
- Skips soldiers who are **not** in your Character Pool (configurable)
- Reads **base** stats only (`GetBaseStat`), so gear and temporary buffs are ignored
- Overwrites `First_Last.txt` (apostrophes/spaces sanitized to `_`)
- Writes the same command shape as your manual template, including:

  ```text
  setsoldierstat eStat_HP 10 "Jane Doe" 1
  ...
  rebuildselectedsoldiersclass Ranger 3
  ```

- Duplicate names: last write wins (you manage collisions)

## Canonical modding guide

Use the community wiki as the source of truth for SDK setup, ModBuddy quirks, events/listeners, logging, and troubleshooting:

**[r/xcom2mods WOTC Modding Wiki](https://www.reddit.com/r/xcom2mods/wiki/index/)**

Most relevant sections for this project:

- **ModBuddy + SDK** — First Time Setup, Creating Your First Mod, Known Issues
- **Testing & Debugging** — Logs and Redscreens, Debug Mode
- **Scripting** — Events and Listeners, Configuration Files and Variables, Good Coding Practices
- **Resources** — Commonly Used Folders, Console Commands, Launch Arguments

If something in this README disagrees with the wiki, prefer the wiki.

## What you need

| Tool | Why |
|---|---|
| XCOM 2 + WOTC (Steam) | Game to mod |
| **XCOM 2 Development Tools** (Steam, free) | ModBuddy / WOTC SDK to compile |
| **AML** (Alternative Mod Launcher) | Enable the built mod with your other mods |

This repo cannot be compiled in the cloud — Firaxis’s SDK is Windows-only. You build locally once, then AML loads the packed mod forever after.

## One-time SDK setup

Follow **XCOM 2 SDK First Time Setup** on the wiki above. Short version:

1. In Steam, install **XCOM 2 Development Tools** (same library as XCOM 2).
2. Launch **ModBuddy** from the SDK (not the game).
3. First launch may ask for the game path — point it at your WOTC install.
4. Optional but recommended: in ModBuddy, set Tools → Options so default projects target **War of the Chosen**.

## Build this mod

1. Copy / clone this repo onto your Windows machine.
2. Open `CampaignStatArchive.XCOM_sln` in **ModBuddy**  
   (or open `CampaignStatArchive\CampaignStatArchive.x2proj`).
3. Build the solution (**Build → Build Solution**, or the play/build toolbar button).
4. On success, ModBuddy writes a packed mod under your WOTC Mods folder, typically:

   ```text
   ...\XCOM 2\XCom2-WarOfTheChosen\XComModSDK\...\Mods\CampaignStatArchive
   ```

   or, after install/publish from ModBuddy:

   ```text
   ...\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods\CampaignStatArchive
   ```

5. If AML does not see it automatically, copy the built `CampaignStatArchive` folder into the Mods path AML watches for WOTC.

## Enable in AML

1. Open AML → War of the Chosen.
2. Enable **CampaignStatArchive**.
3. No Highlander dependency. No class overrides. Should sit peacefully with other mods.
4. Launch the game through AML as usual.

## Where the `.txt` files go

`FileWriter` (`FWFT_Log`) can only open under the game **Logs** folder:

```text
Documents\My Games\XCOM2 War of the Chosen\XComGame\Logs\First_Last.txt
```

`exec` looks under the sibling **Binaries** folder:

```text
Documents\My Games\XCOM2 War of the Chosen\Binaries\First_Last.txt
```

**Default:** `OutputPathPrefix` is empty, so archives land in `Logs`. After a promote, copy `First_Last.txt` into `Binaries` (same place as your hand-written exec scripts), then run `exec First_Last.txt`.

Relative escapes such as `..\..\Binaries\` usually fail (`OpenFile` rejects `..`). If a custom prefix fails, the mod auto-falls back to `Logs` and logs a clear `ScriptLog` line — no Documents INI wipe required.

```ini
[CampaignStatArchive.CSA_Settings]
bEnabled=true
bOnlyCharacterPoolSoldiers=true
bIncludeClassRebuildLine=true
OutputPathPrefix=
bDebugLogging=true
```

Check `Launch.log` / the `-log` window for lines starting with `CampaignStatArchive:`.

## How to test

1. Put a soldier in your **Character Pool** (or use one already there).
2. Start or load a campaign and get that soldier into the barracks.
3. Promote them one rank (Armory / after-action).
4. Check `XComGame\Logs\` for `First_Last.txt` — there should be **no** `OpenFile failed` line in `Launch.log`.
5. Copy that file into `Binaries\`, open it — values should match the **base** half of the UI’s `base+item` display, and the last line should rebuild their live class/rank.
6. In a **new** campaign (or after recruiting a fresh copy), select the soldier and run:

   ```text
   exec First_Last.txt
   ```

7. Confirm stats/class stick.

### Mid-campaign pool adds

If you add a barracks soldier to the Character Pool mid-campaign, the mod starts recording on their **next** rank-up (V1 does not dump immediately on “Add to pool”).

## Filename rules

| Soldier name | File |
|---|---|
| Jane Doe | `Jane_Doe.txt` |
| O'Neill | `O_Neill.txt` |
| Jean-Luc Picard | `Jean-Luc_Picard.txt` |

Inside the file, the full name stays quoted so `setsoldierstat` still matches: `"O'Neill"`.

## Future iterations (not in V1)

- End-of-mission / final-mission dump (covers covert-op rewards without a promotion)
- Piece 2: auto-apply archived stats when a Character Pool soldier is recruited
- Smarter duplicate-name handling
- Optional export of more stats / abilities once we confirm clean base-stat sources

## Project layout

```text
CampaignStatArchive.XCOM_sln
CampaignStatArchive/
  CampaignStatArchive.x2proj
  Config/           # engine + mod settings
  Localization/
  Examples/         # sample template.txt (your format)
  Src/CampaignStatArchive/Classes/
    CSA_Settings.uc
    CSA_CharacterPoolUtil.uc
    CSA_StatExporter.uc
    X2EventListener_CampaignStatArchive.uc
    X2DownloadableContentInfo_CampaignStatArchive.uc
```

## Compatibility notes

- Uses a standard `X2EventListenerTemplate` (`UnitRankUp`) — no `ModClassOverrides`
- Does not edit soldier stats itself; it only **reads** base stats and writes text
- Custom classes (e.g. `N7_Biotic`) are written from the soldier’s live class template name
