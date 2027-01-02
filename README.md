# Duo Addons for WoW Forever

**R39 beta 1 · English client**

## Download

- [**Latest complete pack — all five addons**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-latest.zip) — recommended for a new install. This link always points to the latest published pack.
- [**R39 HUD update only**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoHUD-R39-update-only.zip) — small update patch for users with R36, R37 or R38 already installed.
- [Versioned R39 complete pack](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/Duo-Addons-R39-beta1-forever.zip) · [Duo Auction only](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoAuction-4.3.5-beta1-forever.zip) · [Duo Talents only](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoTalents-1.3.0-beta1-forever.zip)
- [Previous versions](archive/README.md) · [Installation and release notes](source/START-HERE-R39.txt)

## What's new in R39

**Duo HUD 7.6.7-beta1** adds fixed, combat-safe party buff clicks without a permanent action bar. On the existing party health card, use the configured modifier (Alt by default) + left-click for the primary buff or right-click for the secondary buff. Hover the card for exact prepared spells and controls. The gold warning badges stay visible during combat but are advisory; use the card itself to cast.

| Class | Primary | Secondary |
| --- | --- | --- |
| Druid | Mark / Gift of the Wild | Thorns |
| Priest | Fortitude / Prayer | Divine Spirit / Prayer |
| Mage | Arcane Intellect / Brilliance | — |
| Paladin | Appropriate learned blessing | — |
| Warrior | Learned group shout | — |

Existing targeting, dispel clicks and optional Shift + Rejuvenation are retained. Alt is replaced with a free Ctrl/Shift modifier when needed; global self-cast settings are untouched. The game enforces spell range, form, cooldown and reagent rules. Buff spell choices are prepared out of combat; they do not reassign automatically during a fight. A question mark still indicates uncertain aura information. Personal supply and emergency reminders remain advisory in combat.

## The five addons

| Addon | Version | Purpose |
| --- | --- | --- |
| Duo HUD | 7.6.7-beta1 | Resources, shield, party HUD, dispel and buff warnings |
| Duo Dots | 2.2.0-beta1 | Personal multi-target damage, debuff and control timers |
| Duo Supplies | 1.6.2-beta1 | Consumables, class buff and weapon reminders |
| Duo Auction | 4.3.5-beta1 | AH upgrades and optional Pawn-format stat weights |
| Duo Talents | 1.3.0-beta1 | Talent routes, including independent world-PvP and Ambush |

## Installation

Close the game. Extract the complete ZIP into `Interface/AddOns`. Enable the modules you want on the game's AddOns screen. The HUD-only R39 patch contains just six changed DuoHUD files for the identical R36–R38 HUD: merge its DuoHUD folder into your existing one and overwrite those files. Do not delete the WTF folder or SavedVariables. Users on older builds should use the full pack.

In game: `/duohud clicks` for party controls; `/duodots`, `/duosupplies`, `/duoauction`, `/duotalents` for the other addon settings.

## Testing and source

All 44 Lua files parse and [R35–R39 regression checks](tests/R39/test.log) passed, including the new class-aware secure buff plan and simultaneous dispel/target/heal bindings. In-game behaviour still needs testing on WoW Forever. [Source](source/) · [Tests](tests/) · [Earlier release notes](archive/CHANGELOG-through-R38.md).

[Legacy Tester Pack link](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-Tester-Pack.zip) is maintained as an alias to the latest complete pack. Older versioned ZIPs have moved to the archive without changes.
