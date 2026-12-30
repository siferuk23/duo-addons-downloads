# Duo Addons for WoW Forever

[**Download R24 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R24-beta1-forever.zip)

**R24 · Beta 1 · English client**

One versioned download contains all five addons and the quick-start guide. Bookmark this page for future versioned downloads.

## What's new in R24

- Duo HUD 7.4.0-beta1: conflict-aware party buff modifier (Alt, Ctrl or Shift), chat and hover guidance, and explicit teammate targeting without changing the game's self-cast settings. Leave Auto Self Cast enabled if desired. Party CC warnings now ignore unrelated out-of-combat auras. Cooldown bubbles have spell-name tooltips and merge verified identical icon/timing entries.
- Duo Supplies 1.6.0-beta1: circular cooldown shading and Well Fed confirmation, including interrupted eating.
- From R23, replace **DuoHUD and DuoSupplies** only. Saved settings, artwork and the other three addons are unchanged.

Previous version: [R23 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R23-beta1-forever.zip).

## Retained from R23

- Duo HUD 7.3.1-beta1: visible shield/resource drag tabs replace oversized transparent mouse regions. `/duohud shields reset` restores only the shield position.
- Duo Dots 2.1.1-beta1: the actual compact tracker appears in `/duohud test` and `/duohud unlock` at its saved anchor. Drag the tracker or its tab; lock all with `/duohud lock`. Standalone `/duodots move` remains available. Sample effects are never retained as live timers.
- From R22, replace **DuoHUD and DuoDots** only. All saved layouts, artwork and other three addons are unchanged.

## Retained from R22

- The approved slim beveled party design, pointed green health meters, class gems, serif names and percentages, stacked gold buff badges. Saved anchors and card-centre spacing retained.
- Alliance Roman numeral engravings I–IX at exactly 10%–90% of the blade. Same shape, spacing, resource glow, Horde artwork, and faction crest. Right shield numerals remain upright.
- Red pulsing CC borders and class-aware purple curse, green poison, blue magic and amber disease warnings. Native colored combat icons use engine filters without decoding restricted aura data; readable scanning remains as fallback. Health remains green. Alt-click buff targeting from R21 is retained.
- Duo Supplies 1.5.0-beta1, Duo Auction 4.3.3-beta1 and Duo Talents 1.2.1-beta1 unchanged.

Previous version: [R22 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R22-beta1-forever.zip).

## Install or update

1. Close WoW and download the versioned ZIP linked above.
2. Extract it once. Copy the five Duo folders directly into your Forever installation's `Interface/AddOns` folder. Replace existing Duo files when prompted. Keep your `WTF` folder. If already on R23, you only need to replace DuoHUD and DuoSupplies.
3. If migrating from DruidBuffCheck, follow START-HERE-R24.txt for the optional settings importer. Otherwise skip Upgrade-only.
4. Check each folder has its matching .toc directly inside, e.g. `Interface/AddOns/DuoHUD/DuoHUD.toc`. Start WoW and enable your addons.

Use the **R24 download** above, not GitHub's green Code button. The old generic tester-pack URL is retained for backwards compatibility, but new downloads should use the numbered filename.

## Quick start

| Addon | Command | What to try |
| --- | --- | --- |
| Duo Auction | `/duoauction` | Compare gear, budget upgrades, and supplies. |
| Duo Supplies | `/duosupplies` | Choose buff reminders, cooldowns and consumables. |
| Duo Dots | `/duodots` | Enable enemy nameplates and watch your personal timers. |
| Duo HUD | `/duohud` | Resource blades, faction badge, party cards and levelling tools. |
| Duo Talents | `/duotalents` | Pick a build and talent route. |

Install **Forever Leveling BiS** separately for gear scoring and talent guidance. Auctionator is optional for price history.

## Testing R24

- Join a group of five: all four teammate cards should appear. Outside combat, nearby visible unbuffed recipients with readable data show a compact MotW/GotW or other appropriate learned buff badge. Use the modifier shown in the missing badge tooltip while targeting an enemy; the macro explicitly casts on the named teammate. If Alt is assigned to Self Cast, DuoHUD automatically selects a free modifier. Hover for the full spell name. Check CC and removable curse/poison/magic/disease warnings in combat.
- `/duohud party` controls the cards; `/duohud clicks` includes missing-buff warnings and the Show all option.
- Receive a shield, then take damage. `/duohud shields` reports direct and prediction API availability plus confirmed shield auras. A dash indicates no verified numeric amount.
- `/duohud test` previews the new four-card party design, combat style, faction crest and shield. In real combat use energy, mana or rage and check the glow follows the fill.
- `/duohud resources` (page 2) selects faction crest and art. `/duohud bladelayout` restores stock blade / party geometry without resetting other settings.
- `/duohud unlock` displays the real tracker and visible shield/resource drag tabs; `/duohud lock` saves and locks all. `/duohud shields reset` resets the shield position without affecting its size or other displays.
- Apply a personal DoT, switch targets and check compact timers.
- Interrupt a meal before Well Fed is applied; the reminder should remain if suitable food is available. Hover over cooldown bubbles or use `/duohud cooldowns` to identify them.
- Check the circular cooldown shading and normal self-cast behaviour; DuoHUD never changes global self-cast options.

Lua syntax, 115 simulated regression checks (including explicit secure macro targeting, class-aware dispels, native party containers, CC filters, and secret-field handling), party artwork, exact Alliance engraving deciles, shared test/move/live anchors, distinct drag controls, shield-only reset, package integrity and byte-for-byte unchanged other three addons passed. Actual macro targeting, combat visual rendering and live aura access still require in-game testing.

When reporting a bug, include **R24**, class, level, spell or item name and `/duohud debug` output as applicable. Crop private chat from screenshots.

This is an independent addon project. The download includes readable Lua files and no installer.
