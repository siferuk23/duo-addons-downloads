# Duo Addons for WoW Forever

[**Download R18 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R18-beta1-forever.zip)

**R18 · Beta 1 · English client**

One versioned download contains all five addons and the quick-start guide. Bookmark this page for future versioned downloads.

## What's new in R18

- Duo HUD 6.9.1-beta1: larger, dark engraved runes while idle and bright amber-gold runes in combat, on resources and the mirrored shield. Fill colours, geometry and font are unchanged.
- Larger (44-unit) native Forever faction crest. Grey when idle, bright native faction colour with a matching glow in combat. Smaller crossed swords now sit above the crest instead of obscuring it. Auto/Horde/Alliance/None remain configurable, with a visible letter fallback if the atlas is unavailable.
- All R17 settings and default blade positions and dimensions are retained.
- Duo Dots 2.1.0-beta1, Duo Supplies 1.5.0-beta1, Duo Auction 4.3.3-beta1 and Duo Talents 1.2.1-beta1 are unchanged from R17.

Previous version: [R17 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R17-beta1-forever.zip).

## Install or update

1. Close WoW and download the versioned ZIP linked above.
2. Extract it once. Copy the five Duo folders directly into your Forever installation's `Interface/AddOns` folder. Replace existing Duo files when prompted. Keep your `WTF` folder.
3. If migrating from DruidBuffCheck, follow the included START-HERE-R18.txt instructions for the optional settings importer. Otherwise skip Upgrade-only.
4. Check each folder has its matching .toc directly inside, e.g. `Interface/AddOns/DuoHUD/DuoHUD.toc`. Start WoW and enable your addons.

Use the **R18 download** above, not GitHub's green Code button. The old generic tester-pack URL is retained for backwards compatibility, but new downloads should use the numbered filename.

## Quick start

| Addon | Command | What to try |
| --- | --- | --- |
| Duo Auction | `/duoauction` | Compare gear, budget upgrades, and supplies. |
| Duo Supplies | `/duosupplies` | Choose buff reminders, cooldowns and consumables. |
| Duo Dots | `/duodots` | Enable enemy nameplates and watch your personal timers. |
| Duo HUD | `/duohud` | Resource blades, faction badge, party cards and levelling tools. |
| Duo Talents | `/duotalents` | Pick a build and talent route. |

Install **Forever Leveling BiS** separately for gear scoring and talent guidance. Auctionator is optional for price history.

## Testing R18

- `/duohud test` previews the resources, shield and combat crest; repeat to exit.
- Enter / leave combat to check the crest, crossed swords and glowing rune transitions. `/duohud debug` reports the faction atlas or letter fallback.
- `/duohud resources` (page 2) selects the crest and font size. `/duohud bladelayout` restores stock blade / party geometry without resetting other settings.
- `/duohud unlock` and `/duohud lock` move and lock displays independently.
- Receive a shield and check `/duohud shields`. No guessed absorb amounts are shown.
- Apply a personal DoT, switch targets and check the compact timers.

Lua syntax, 86 simulated HUD and timer checks, package integrity and unchanged-addon byte comparisons passed. The faction atlas names have been checked against Forever's unit-frame source. Native game rendering and live combat behavior still require in-client testing.

When reporting a bug, include **R18**, class, level, the item or spell name and steps to reproduce. Crop private chat from screenshots.

This is an independent addon project. The download includes readable Lua files and no installer.
