# Duo Addons for WoW Forever

**R42 beta 1 · English client**

## Download

- [**Latest complete pack — all five addons**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-latest.zip) — recommended for a new install. This link always points to the latest published pack.
- [**R42 combat buff update only**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/Duo-CombatBuffs-R42-update-only.zip) — small update patch for users with R41 already installed.
- [**R39 HUD update only**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoHUD-R39-update-only.zip) — small update patch for users with R36, R37 or R38 already installed.
- [Versioned R42 complete pack](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/Duo-Addons-R42-beta1-forever.zip) · [Duo Auction only](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoAuction-4.3.5-beta1-forever.zip) · [Duo Talents only](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoTalents-1.3.0-beta1-forever.zip)
- [Previous versions](archive/README.md) · [Installation and release notes](source/START-HERE-R42.txt)

## What's new in R42

**Duo Supplies 1.6.5-beta1 and Duo HUD 7.6.8-beta1**: improved combat buff updates using exact learned/observed spell IDs in addition to names and readable helpful UNIT_AURA changes for personal buffs and individual party members. Confirmed applied buffs clear their warning without waiting for combat to end. A confirmed public cast of a supported self-only spell can dismiss a stale missing advisory when aura access is blocked; this does not assert coverage or invent timing. Targetable or secret cast results do not imply delivery. Unknown or private auras remain uncertain. Existing secure clicks and adaptive renewal thresholds are unchanged.

## Retained from R41

**Duo Supplies 1.6.4-beta1** warns when maintained personal buffs enter the last 10% of their actual duration, capped at 120 seconds by default. A 5-minute buff warns at 30s, a 15-minute buff at 90s, a 30-minute buff at 2m. Amber icons and countdowns distinguish renewal from missing buffs; refresh clears the warning. Class buffs, eligible food (actual Well Fed), elixirs, scrolls and weapon coatings respect the existing role, stock and selection rules. Weapon enchant timing uses the observed remaining duration as a lower bound. Unknown or permanent timings are not guessed.

Readable timers update in and out of combat without waiting for an aura event. R40's modifier-click controls are unchanged; consumable reminders remain advisory in combat. Set the maximum warning time using `/duosupplies early 0-300` (0 disables early warnings), or `/duosupplies early on` to restore the default.

## Retained from R40

**Duo Supplies 1.6.3-beta1**: personal class buffs can now be refreshed in combat using preconfigured secure spell buttons. Hold Alt (or the configured Ctrl/Shift interaction modifier) to reveal the prepared controls in the same fixed reminder slots, then left-click Frost Armor, Inner Fire, Demon Armor, Thorns, or another displayed learned spell. Release the modifier to hide the controls again. Normally only missing buffs show; covered/uncertain choices are dimmed briefly while you hold the modifier. No permanent action bar or concealed click targets.

Spell choices are fixed before combat. A pinned spell or active eligible self-buff is preferred; ordinary personal spells are preferred over group spells when no choice was made. Bags, weapon coatings, pet/stone actions and selection menus remain outside combat. Direct/off mode or conflicting modifier keys retain visual-only combat warnings. Run `/duosupplies combat` outside combat to see which spells are prepared. Live modifier visibility and casting still need verification in Forever.

## Retained from R39

**Duo HUD 7.6.7-beta1** adds fixed, combat-safe party buff clicks without a permanent action bar. On the existing party health card, use the configured modifier (Alt by default) + left-click for the primary buff or right-click for the secondary buff. Hover the card for exact prepared spells and controls. The gold warning badges stay visible during combat but are advisory; use the card itself to cast.

| Class | Primary | Secondary |
| --- | --- | --- |
| Druid | Mark / Gift of the Wild | Thorns |
| Priest | Fortitude / Prayer | Divine Spirit / Prayer |
| Mage | Arcane Intellect / Brilliance | — |
| Paladin | Appropriate learned blessing | — |
| Warrior | Learned group shout | — |

Existing targeting, dispel clicks and optional Shift + Rejuvenation are retained. Alt is replaced with a free Ctrl/Shift modifier when needed; global self-cast settings are untouched. The game enforces spell range, form, cooldown and reagent rules. Buff spell choices are prepared out of combat; they do not reassign automatically during a fight. A question mark still indicates uncertain aura information. Emergency and non-class supply reminders remain advisory in combat.

## The five addons

| Addon | Version | Purpose |
| --- | --- | --- |
| Duo HUD | 7.6.8-beta1 | Resources, shield, party HUD, dispel and buff warnings |
| Duo Dots | 2.2.0-beta1 | Personal multi-target damage, debuff and control timers |
| Duo Supplies | 1.6.5-beta1 | Consumables, class buff and weapon reminders |
| Duo Auction | 4.3.5-beta1 | AH upgrades and optional Pawn-format stat weights |
| Duo Talents | 1.3.0-beta1 | Talent routes, including independent world-PvP and Ambush |

## Installation

Close the game. Extract the complete ZIP into `Interface/AddOns`. Enable the modules you want on the game's AddOns screen. The HUD-only R39 patch contains just six changed DuoHUD files for the identical R36–R38 HUD: merge its DuoHUD folder into your existing one and overwrite those files. The R42 combat buff patch updates nine files from R41; merge both DuoHUD and DuoSupplies into your existing folders. If using an earlier release, use the full pack. Do not delete the WTF folder or SavedVariables. Users on older builds should use the full pack.

In game: `/duohud clicks` for party controls; `/duodots`, `/duosupplies`, `/duoauction`, `/duotalents` for the other addon settings.

## Testing and source

All 44 Lua files parse and [R35–R42 regression checks](tests/R42/test.log) passed, including restricted aura lookup, targeted per-member aura events, adaptive thresholds, actual UI renewal and refresh, food confirmation, combat visibility, and prior party and personal buff binding tests in a mocked client. In-game behaviour still needs testing on WoW Forever. [Source](source/) · [Tests](tests/) · [Earlier release notes](archive/CHANGELOG-through-R38.md).

[Legacy Tester Pack link](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-Tester-Pack.zip) is maintained as an alias to the latest complete pack. Older versioned ZIPs have moved to the archive without changes.
