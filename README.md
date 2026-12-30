# Duo Addons for WoW Forever

[**Download R20 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R20-beta1-forever.zip)

**R20 · Beta 1 · English client**

One versioned download contains all five addons and the quick-start guide. Bookmark this page for future versioned downloads.

## What's new in R20

- Duo HUD 7.1.0-beta1: native StatusBar clipping for combat runes, including restricted resource values supported by WoW; the glow follows the real fill, without illuminating empty track. Improved combat-event detection.
- Original Horde-inspired angular engravings and Alliance Roman numerals, selectable faction, slightly brighter filled engravings, and thin white crossed swords retained.
- Missing main buffs use familiar abbreviations (MotW/GotW, PW:F/PoF, DS/PoS, AI/AB, BS/CS and blessings), stacked compactly beside each recipient's party card. Alt + left-click a badge to cast the appropriate spell, preferring the learned group version when the correct reagent is available. One spell per hardware click; shortcuts hide during combat. Normal mana/range/form rules apply.
- R19 shield and party fixes, existing saved settings and blade geometry retained.
- Duo Dots 2.1.0-beta1, Duo Supplies 1.5.0-beta1, Duo Auction 4.3.3-beta1 and Duo Talents 1.2.1-beta1 unchanged.

Previous version: [R19 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R19-beta1-forever.zip).

## Install or update

1. Close WoW and download the versioned ZIP linked above.
2. Extract it once. Copy the five Duo folders directly into your Forever installation's `Interface/AddOns` folder. Replace existing Duo files when prompted. Keep your `WTF` folder. If already on R19, you only need to replace DuoHUD.
3. If migrating from DruidBuffCheck, follow START-HERE-R20.txt for the optional settings importer. Otherwise skip Upgrade-only.
4. Check each folder has its matching .toc directly inside, e.g. `Interface/AddOns/DuoHUD/DuoHUD.toc`. Start WoW and enable your addons.

Use the **R20 download** above, not GitHub's green Code button. The old generic tester-pack URL is retained for backwards compatibility, but new downloads should use the numbered filename.

## Quick start

| Addon | Command | What to try |
| --- | --- | --- |
| Duo Auction | `/duoauction` | Compare gear, budget upgrades, and supplies. |
| Duo Supplies | `/duosupplies` | Choose buff reminders, cooldowns and consumables. |
| Duo Dots | `/duodots` | Enable enemy nameplates and watch your personal timers. |
| Duo HUD | `/duohud` | Resource blades, faction badge, party cards and levelling tools. |
| Duo Talents | `/duotalents` | Pick a build and talent route. |

Install **Forever Leveling BiS** separately for gear scoring and talent guidance. Auctionator is optional for price history.

## Testing R20

- Join a group of five: all four teammate cards should appear. Outside combat, nearby visible unbuffed recipients with readable data show a compact MotW/GotW or other appropriate learned buff badge. Alt-click a missing badge to cast; hover for the full spell name.
- `/duohud party` controls the cards; `/duohud clicks` includes missing-buff warnings and the Show all option.
- Receive a shield, then take damage. `/duohud shields` reports direct and prediction API availability plus confirmed shield auras. A dash indicates no verified numeric amount.
- `/duohud test` previews the combat style, faction crest and shield. In real combat use energy, mana or rage and check the glow follows the fill.
- `/duohud resources` (page 2) selects faction crest and art. `/duohud bladelayout` restores stock blade / party geometry without resetting other settings.
- `/duohud unlock` and `/duohud lock` move and lock displays independently.
- Apply a personal DoT, switch targets and check compact timers.

Lua syntax, 98 simulated checks, including secret resource forwarding, nine-class tracking, full-party render, secure stacked Priest badges, ranked group reagent selection, archive integrity and unchanged-addon byte comparisons passed. Actual client combat rendering, secure casts and live aura availability still need in-game testing.

When reporting a bug, include **R20**, class, level, spell or item name and `/duohud debug` output as applicable. Crop private chat from screenshots.

This is an independent addon project. The download includes readable Lua files and no installer.
