# Duo Addons for WoW Forever

[**Download R21 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R21-beta1-forever.zip)

**R21 · Beta 1 · English client**

One versioned download contains all five addons and the quick-start guide. Bookmark this page for future versioned downloads.

## What's new in R21

- Duo HUD 7.2.0-beta1: Alt-click missing buffs use an explicit secure party-member macro with no fallback to self; group-vs-single reagent selection remains.
- Alliance Roman numeral engravings I–IX at exactly 10%–90% of the blade. Same shape, spacing, resource glow, Horde artwork, and faction crest. Right shield numerals remain upright.
- Existing party cards now use the client's crowd-control and personal-dispel filters plus a learned-spell check. Red CC alerts and class-aware curse, poison, magic, and disease warnings. Native colored combat icons use those filters without decoding restricted aura data. If the native provider cannot initialize, the readable scanner remains available. No redesign of the card artwork yet; awaiting preview approval.
- Duo Dots 2.1.0-beta1, Duo Supplies 1.5.0-beta1, Duo Auction 4.3.3-beta1 and Duo Talents 1.2.1-beta1 unchanged.

Previous version: [R20 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R20-beta1-forever.zip).

## Install or update

1. Close WoW and download the versioned ZIP linked above.
2. Extract it once. Copy the five Duo folders directly into your Forever installation's `Interface/AddOns` folder. Replace existing Duo files when prompted. Keep your `WTF` folder. If already on R20, you only need to replace DuoHUD.
3. If migrating from DruidBuffCheck, follow START-HERE-R21.txt for the optional settings importer. Otherwise skip Upgrade-only.
4. Check each folder has its matching .toc directly inside, e.g. `Interface/AddOns/DuoHUD/DuoHUD.toc`. Start WoW and enable your addons.

Use the **R21 download** above, not GitHub's green Code button. The old generic tester-pack URL is retained for backwards compatibility, but new downloads should use the numbered filename.

## Quick start

| Addon | Command | What to try |
| --- | --- | --- |
| Duo Auction | `/duoauction` | Compare gear, budget upgrades, and supplies. |
| Duo Supplies | `/duosupplies` | Choose buff reminders, cooldowns and consumables. |
| Duo Dots | `/duodots` | Enable enemy nameplates and watch your personal timers. |
| Duo HUD | `/duohud` | Resource blades, faction badge, party cards and levelling tools. |
| Duo Talents | `/duotalents` | Pick a build and talent route. |

Install **Forever Leveling BiS** separately for gear scoring and talent guidance. Auctionator is optional for price history.

## Testing R21

- Join a group of five: all four teammate cards should appear. Outside combat, nearby visible unbuffed recipients with readable data show a compact MotW/GotW or other appropriate learned buff badge. Alt-click a missing badge while targeting an enemy; the macro explicitly casts on the named teammate. Hover for the full spell name. Check CC and removable curse/poison/magic/disease warnings in combat.
- `/duohud party` controls the cards; `/duohud clicks` includes missing-buff warnings and the Show all option.
- Receive a shield, then take damage. `/duohud shields` reports direct and prediction API availability plus confirmed shield auras. A dash indicates no verified numeric amount.
- `/duohud test` previews the combat style, faction crest and shield. In real combat use energy, mana or rage and check the glow follows the fill.
- `/duohud resources` (page 2) selects faction crest and art. `/duohud bladelayout` restores stock blade / party geometry without resetting other settings.
- `/duohud unlock` and `/duohud lock` move and lock displays independently.
- Apply a personal DoT, switch targets and check compact timers.

Lua syntax, 100 simulated regression checks (including explicit secure macro targeting, class-aware dispels, native party containers, CC filters, and secret-field handling), exact Alliance engraving deciles, package integrity and byte-for-byte unchanged other addons passed. Actual macro targeting, combat visual rendering and live aura access still require in-game testing.

When reporting a bug, include **R21**, class, level, spell or item name and `/duohud debug` output as applicable. Crop private chat from screenshots.

This is an independent addon project. The download includes readable Lua files and no installer.
