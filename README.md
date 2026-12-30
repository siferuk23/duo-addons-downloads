# Duo Addons for WoW Forever

[**Download R26 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R26-beta1-forever.zip)

**R26 · Beta 1 · English client**

One versioned download contains all five addons and the quick-start guide. Bookmark this page for future versioned downloads.

## What's new in R26

- **Duo HUD 7.5.1-beta1**: no combat-entry action grid. Only relevant contextual prompts appear.
- A large central CC-break icon (60px) appears only when a suitable ready break is confirmed, e.g. Will of the Forsaken for Fear. The smaller health (50% default), mana (25%) and dispel alerts appear below the party HUD instead of over the character.
- The clickable actions are available outside combat. During combat these prompts are visual alerts: use your action bar or keybind. The secure buttons are hidden by the combat state driver, so no invisible click targets block the screen. There is no automatic casting.
- Move the two alerts separately with `/duohud unlock`, save with `/duohud lock`; `/duohud reactive reset` restores the two defaults. The old default centre grid is migrated automatically; custom positions remain.
- If updating from R25, replace **DuoHUD only**. The other four addons and all existing artwork are byte-for-byte unchanged.

Previous version: [R25 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R25-beta1-forever.zip).

## Retained from R25

- **Duo HUD 7.5.0-beta1**: optional ten-section resource and shield blades, faction runes or Roman numerals I–X, continuous native clipping and filled-only combat glow. The previous artwork remains available via `/duohud segments off`.
- Class/racial CC breakers, learned dispels, healing and mana potions, Healthstones, verified equipped trinket effects and applicable class defensives. Readiness and aura mechanics must be available; native private-health alpha is attempted. Transformative Cocoon is not treated as healing. R26 replaces the original fixed combat grid.
- **Duo Dots 2.2.0-beta1**: brighter compact headers, distinct countdown numbers, thin remaining-time strips when the native aura API supports them, and an optional conservative `~kill Ns` prediction for normal NPCs using public health, absorbs and verified actual periodic aura tooltip data. Hidden values suppress the hint; prediction is advisory, not guaranteed. Your own confirmed auras only.
- From R24, replace **DuoHUD and DuoDots** only. All other three addon folders and existing artwork are unchanged. Existing saved positions and settings are retained; new features default to enabled.

Previous version: [R24 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R24-beta1-forever.zip).

## Retained from R24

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
2. Extract it once. Copy the five Duo folders directly into your Forever installation's `Interface/AddOns` folder. Replace existing Duo files when prompted. Keep your `WTF` folder. If already on R25, you only need to replace DuoHUD.
3. If migrating from DruidBuffCheck, follow START-HERE-R26.txt for the optional settings importer. Otherwise skip Upgrade-only.
4. Check each folder has its matching .toc directly inside, e.g. `Interface/AddOns/DuoHUD/DuoHUD.toc`. Start WoW and enable your addons.

Use the **R26 download** above, not GitHub's green Code button. The old generic tester-pack URL is retained for backwards compatibility, but new downloads should use the numbered filename.

## Quick start

| Addon | Command | What to try |
| --- | --- | --- |
| Duo Auction | `/duoauction` | Compare gear, budget upgrades, and supplies. |
| Duo Supplies | `/duosupplies` | Choose buff reminders, cooldowns and consumables. |
| Duo Dots | `/duodots` | Enable enemy nameplates and watch your personal timers. |
| Duo HUD | `/duohud` | Resource blades, faction badge, party cards and levelling tools. |
| Duo Talents | `/duotalents` | Pick a build and talent route. |

Install **Forever Leveling BiS** separately for gear scoring and talent guidance. Auctionator is optional for price history.

## Testing R26

- Join a group of five: all four teammate cards should appear. Outside combat, nearby visible unbuffed recipients with readable data show a compact MotW/GotW or other appropriate learned buff badge. Use the modifier shown in the missing badge tooltip while targeting an enemy; the macro explicitly casts on the named teammate. If Alt is assigned to Self Cast, DuoHUD automatically selects a free modifier. Hover for the full spell name. Check CC and removable curse/poison/magic/disease warnings in combat.
- `/duohud party` controls the cards; `/duohud clicks` includes missing-buff warnings and the Show all option.
- Receive a shield, then take damage. `/duohud shields` reports direct and prediction API availability plus confirmed shield auras. A dash indicates no verified numeric amount.
- `/duohud test` previews the new four-card party design, combat style, faction crest and shield. In real combat use energy, mana or rage and check the glow follows the fill.
- `/duohud resources` (page 2) selects faction crest and art. `/duohud bladelayout` restores stock blade / party geometry without resetting other settings.
- `/duohud unlock` displays the real tracker and visible shield/resource drag tabs; `/duohud lock` saves and locks all. `/duohud shields reset` resets the shield position without affecting its size or other displays.
- Apply a personal DoT, switch targets and check bright numeric countdowns and thin duration strips; `/duodots debug` reports native strip availability. `/duodots prediction on|off` controls the advisory kill label.
- Enter combat at full health/mana without CC or dispellable auras: no reactive icons should be visible. Drop below the health threshold, run low on mana, receive a matching CC effect, or have a teammate receive an actionable dispel; check only relevant prompts appear and vanish after the condition clears. `/duohud reactive` reports diagnostics; `/duohud reactive health 50` sets the threshold. Use the action bar/keybind in combat, and click applicable alerts outside combat. `/duohud reactive reset` restores both alert positions.
- `/duohud segments on|off` toggles the segmented blade art without changing shape, saved positions or size.
- Interrupt a meal before Well Fed is applied; the reminder should remain if suitable food is available. Hover over cooldown bubbles or use `/duohud cooldowns` to identify them.
- Check the circular cooldown shading and normal self-cast behaviour; DuoHUD never changes global self-cast options.

Lua syntax, 132 simulated regression checks (including explicit secure macro targeting, class-aware dispels, native party containers, CC filters, and secret-field handling), party artwork, exact Alliance engraving deciles, shared test/move/live anchors, distinct drag controls, shield-only reset, package integrity and byte-for-byte unchanged other four addons passed. Actual macro targeting, combat visual rendering, native thin timer strips, private-health curves, and live aura access still require in-game testing. The kill estimate is deliberately unavailable when required public evidence is missing.

When reporting a bug, include **R26**, class, level, spell or item name and `/duohud debug` output as applicable. Crop private chat from screenshots.

This is an independent addon project. The download includes readable Lua files and no installer.
