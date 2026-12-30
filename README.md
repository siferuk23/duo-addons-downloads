# Duo Addons for WoW Forever

[**Download R19 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R19-beta1-forever.zip)

**R19 · Beta 1 · English client**

One versioned download contains all five addons and the quick-start guide. Bookmark this page for future versioned downloads.

## What's new in R19

- Duo HUD 7.0.0-beta1: restored the shared party health meter and fixed the full four-teammate render path. Missing main learned buffs (including Mark/Gift of the Wild) are checked independently of harmful aura alerts, outside combat.
- Shield display uses both direct damage-absorb and the native heal-prediction raw total. Secret numeric values may be displayed directly by native widgets. If only an active recognized shield aura is confirmed, a small shield icon and dash replace a guessed amount.
- Horde-inspired original angular engravings and Alliance Roman numerals. The softer combat glow follows only the filled portion when the resource amount or official percentage is readable. Empty areas and out-of-combat runes remain dark.
- Thin glowing white crossed swords overlay the native faction crest. R18 settings and blade geometry are retained.
- Duo Dots 2.1.0-beta1, Duo Supplies 1.5.0-beta1, Duo Auction 4.3.3-beta1 and Duo Talents 1.2.1-beta1 remain unchanged from R18.

Previous version: [R18 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R18-beta1-forever.zip).

## Install or update

1. Close WoW and download the versioned ZIP linked above.
2. Extract it once. Copy the five Duo folders directly into your Forever installation's `Interface/AddOns` folder. Replace existing Duo files when prompted. Keep your `WTF` folder. If already on R18, you only need to replace DuoHUD.
3. If migrating from DruidBuffCheck, follow START-HERE-R19.txt for the optional settings importer. Otherwise skip Upgrade-only.
4. Check each folder has its matching .toc directly inside, e.g. `Interface/AddOns/DuoHUD/DuoHUD.toc`. Start WoW and enable your addons.

Use the **R19 download** above, not GitHub's green Code button. The old generic tester-pack URL is retained for backwards compatibility, but new downloads should use the numbered filename.

## Quick start

| Addon | Command | What to try |
| --- | --- | --- |
| Duo Auction | `/duoauction` | Compare gear, budget upgrades, and supplies. |
| Duo Supplies | `/duosupplies` | Choose buff reminders, cooldowns and consumables. |
| Duo Dots | `/duodots` | Enable enemy nameplates and watch your personal timers. |
| Duo HUD | `/duohud` | Resource blades, faction badge, party cards and levelling tools. |
| Duo Talents | `/duotalents` | Pick a build and talent route. |

Install **Forever Leveling BiS** separately for gear scoring and talent guidance. Auctionator is optional for price history.

## Testing R19

- Join a group of five: all four teammate cards should appear. Outside combat, nearby visible unbuffed recipients with readable data show Need Mark or the appropriate main learned buff.
- `/duohud party` controls the cards; `/duohud clicks` includes missing-buff warnings and the Show all option.
- Receive a shield, then take damage. `/duohud shields` reports direct and prediction API availability plus confirmed shield auras. A dash indicates no verified numeric amount.
- `/duohud test` previews the combat style, faction crest and shield. In real combat use energy, mana or rage and check the glow follows the fill.
- `/duohud resources` (page 2) selects faction crest and art. `/duohud bladelayout` restores stock blade / party geometry without resetting other settings.
- `/duohud unlock` and `/duohud lock` move and lock displays independently.
- Apply a personal DoT, switch targets and check compact timers.

Lua syntax, 87 simulated HUD and timer checks, including the actual four-member card render path, shield provider fallbacks and clipped resource glow, package integrity and unchanged-addon byte comparisons passed. Native in-game rendering and live data availability still require testing on the actual client.

When reporting a bug, include **R19**, class, level, spell or item name and `/duohud debug` output as applicable. Crop private chat from screenshots.

This is an independent addon project. The download includes readable Lua files and no installer.
