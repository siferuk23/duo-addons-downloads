# Duo Addons for WoW Forever

[**Download R29 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R29-beta1-forever.zip)

**R29 · Beta 1 · English client**

One versioned download contains all five addons and the quick-start guide. Bookmark this page for future versioned downloads.

## What's new in R29

- **Duo HUD 7.5.4-beta1**: restored real combat clicks using the same independently state-driven secure buttons as R25, with native item and spell actions instead of macrotext.
- **Direct (new default)**: the compact personal emergency strip is visible during combat. Only relevant actions light up; click the actual highlighted potion, Healthstone, trinket or class action with the normal left mouse button. Hold **Ctrl+Shift** to reveal the separately prepared party-target actions. No invisible interactive regions.
- **Cooldown stability:** potions, healthstones, healing trinkets and the Transformative Cocoon keep their relevant indicators through GCD, item cooldown and temporary unusability. The fixed buttons display honest countdowns or WAIT and brighten again at readiness. Cocoon is an absorb with self-stun, not a heal.
- **Modes:** `/duohud reactive clicks direct`, `clicks always` (all fixed actions visible in combat), `clicks hold` (all hidden until Ctrl+Shift), `clicks off`. No dynamic protected button changes based on health, class or CC in combat. The large central CC warning remains informational; click the actual highlighted action in the strip.
- Stock Hold configurations migrate to Direct; stock dock position moves nearer the HUD. Explicit Off/Always and custom positions are preserved. From R28, replace **DuoHUD only**. All other addon folders and textures are unchanged.

Previous version: [R28 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R28-beta1-forever.zip).

## Retained from R28

- **Duo HUD 7.5.3-beta1**: a shared all-class dispel-over-time coverage check suppresses repeat prompts on the actual recipient of Abolish Poison, Abolish Disease, or the exact Restorative Potion aura. Includes the item version of Abolish Poison.
- Suppresses only the covered type, whether the effect came from your character or another player. Uncovered debuffs and genuine CC still show. If the effect expires or is removed and the debuff remains, the warning returns automatically.
- Native party icons use separately controlled type-specific visibility wrappers rather than altering protected aura groups or unit/layout bindings during combat. Secret or inaccessible helpful auras do not count as confirmed coverage. Shaman cleansing totems are range-based pulses rather than confirmed persistent recipient buffs; simply dropping one does not suppress all party warnings.
- **Full-card party CC warning:** pulsing red overlay spanning the affected player's card, with actual effect name and live remaining time. Class-independent aura and LossOfControl evidence covers player and NPC CC across all nine classes; the regular health card returns automatically. Native icon fallback and honest unknown times when combat data is private.
- **Dispel cooldowns:** both the party status and contextual emergency cue remain visible for an uncovered actionable debuff during a confirmed cooldown. A dimmed cue shows CD seconds, or CD — for a private active timer; the secure dock shows the same countdown. No protected actions are altered in combat.
- From R27, replace **DuoHUD only**. All four other addons, artwork and saved settings remain unchanged.

Previous version: [R27 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R27-beta1-forever.zip).

## Retained from R27

- **Duo HUD 7.5.2-beta1**: secure combat emergency dock. Hold **Ctrl+Shift** and left-click the desired icon below the party UI; releasing the modifier hides all dock click targets. `/duohud reactive clicks always` keeps the dock visible throughout combat for direct clicks; `clicks hold` restores the fully modifier-gated mode; `clicks off` disables combat clicking. Contextual popups remain visual because WoW does not allow moving/rebinding protected buttons based on arbitrary combat health or CC.
- Separate low-health prompts for each confirmed ready healing potion, Healthstone, genuine self-healing equipped trinket, supported instant-use bag consumable and learned emergency heal. Up to four side cues, with additional options in the dock. Independently query actual cooldowns; the game can share cooldowns and does not guarantee that two items can be used back-to-back.
- Transformative Cocoon is separately marked **ABSORB / SELF-STUN** (five-second self-stun), never a heal. Direct-use tooltip discovery can include new health consumable variants when readable.
- Improved player loss-of-control and cooldown checks. When the actual type or readiness is restricted, show a generic check-your-break-options cue rather than claiming a specific spell is ready. The large central CC cue remains visual; fixed buttons live in the dock.
- Move all three areas with `/duohud unlock`; `/duohud lock` saves and `/duohud reactive reset` restores the three defaults. Saved positions, artwork and all other addons are retained.
- From R26, replace **DuoHUD only**. The four other addon folders and existing artwork are byte-for-byte unchanged.

Previous version: [R26 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-R26-beta1-forever.zip).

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
2. Extract it once. Copy the five Duo folders directly into your Forever installation's `Interface/AddOns` folder. Replace existing Duo files when prompted. Keep your `WTF` folder. If already on R28, you only need to replace DuoHUD.
3. If migrating from DruidBuffCheck, follow START-HERE-R29.txt for the optional settings importer. Otherwise skip Upgrade-only.
4. Check each folder has its matching .toc directly inside, e.g. `Interface/AddOns/DuoHUD/DuoHUD.toc`. Start WoW and enable your addons.

Use the **R29 download** above, not GitHub's green Code button. The old generic tester-pack URL is retained for backwards compatibility, but new downloads should use the numbered filename.

## Quick start

| Addon | Command | What to try |
| --- | --- | --- |
| Duo Auction | `/duoauction` | Compare gear, budget upgrades, and supplies. |
| Duo Supplies | `/duosupplies` | Choose buff reminders, cooldowns and consumables. |
| Duo Dots | `/duodots` | Enable enemy nameplates and watch your personal timers. |
| Duo HUD | `/duohud` | Resource blades, faction badge, party cards and levelling tools. |
| Duo Talents | `/duotalents` | Pick a build and talent route. |

Install **Forever Leveling BiS** separately for gear scoring and talent guidance. Auctionator is optional for price history.

## Testing R29

- Poison two party members; apply Abolish Poison to only one. Only that recipient's poison reminder/native poison icon should disappear. Any simultaneous curse or CC must remain; after expiration, a still-present poison warns again. Repeat with Abolish Disease and Restorative Potion. Check both cooldown cues and uncovered party status persist until ready. In restricted combat, an unreadable cleansing aura cannot be guessed.

- Join a group of five: all four teammate cards should appear. Outside combat, nearby visible unbuffed recipients with readable data show a compact MotW/GotW or other appropriate learned buff badge. Use the modifier shown in the missing badge tooltip while targeting an enemy; the macro explicitly casts on the named teammate. If Alt is assigned to Self Cast, DuoHUD automatically selects a free modifier. Hover for the full spell name. Check CC and removable curse/poison/magic/disease warnings in combat.
- `/duohud party` controls the cards; `/duohud clicks` includes missing-buff warnings and the Show all option.
- Receive a shield, then take damage. `/duohud shields` reports direct and prediction API availability plus confirmed shield auras. A dash indicates no verified numeric amount.
- `/duohud test` previews the new four-card party design, combat style, faction crest and shield. In real combat use energy, mana or rage and check the glow follows the fill.
- `/duohud resources` (page 2) selects faction crest and art. `/duohud bladelayout` restores stock blade / party geometry without resetting other settings.
- `/duohud unlock` displays the real tracker and visible shield/resource drag tabs; `/duohud lock` saves and locks all. `/duohud shields reset` resets the shield position without affecting its size or other displays.
- Apply a personal DoT, switch targets and check bright numeric countdowns and thin duration strips; `/duodots debug` reports native strip availability. `/duodots prediction on|off` controls the advisory kill label.
- Enter normal combat at full health/mana: the fixed personal action strip is visible but muted. Drop below 50% and left-click the actual highlighted potion, Healthstone or trinket. Use an unrelated spell and check the trinket remains visible while the GCD passes. Hold Ctrl+Shift for party dispels. Test a suitable CC break and explicit teammate spell target. `/duohud reactive` reports prepared click buttons, health and CC data. Always mode allows all fixed actions without a modifier; Hold hides the dock until the modifier is pressed.
- `/duohud segments on|off` toggles the segmented blade art without changing shape, saved positions or size.
- Interrupt a meal before Well Fed is applied; the reminder should remain if suitable food is available. Hover over cooldown bubbles or use `/duohud cooldowns` to identify them.
- Check the circular cooldown shading and normal self-cast behaviour; DuoHUD never changes global self-cast options.

R29 passed Lua syntax checks for all packaged addons, 15 targeted simulated checks (including nine classes, 7 simulated native click dispatches, mode visibility, cooldown stability and saved-position migration), package integrity and unchanged four addon folders. Client combat clicks still need an in-game test. R28 previously passed 159 simulated regression checks (including explicit secure macro targeting, class-aware dispels, native party containers, CC filters, and secret-field handling), party artwork, exact Alliance engraving deciles, shared test/move/live anchors, distinct drag controls, shield-only reset, package integrity and byte-for-byte unchanged other four addons passed. Actual macro targeting, combat visual rendering, native thin timer strips, private-health curves, and live aura access still require in-game testing. The kill estimate is deliberately unavailable when required public evidence is missing.

When reporting a bug, include **R29**, class, level, spell or item name and `/duohud debug` output as applicable. Crop private chat from screenshots.

This is an independent addon project. The download includes readable Lua files and no installer.
