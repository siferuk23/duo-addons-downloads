# Duo Addons for WoW Forever

**R43 beta 1 · English client**

## Download

- [**Latest complete pack — four addons**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-latest.zip) — recommended. 
- [**Migration bridge for existing DuoDots / DuoSupplies settings**](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoAuras-R43-migration-only.zip) — temporary; use alongside the full pack if keeping existing settings.
- [Versioned R43 pack](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/Duo-Addons-R43-beta1-forever.zip) · [Duo Auras only](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoAuras-1.0.0-beta1-forever.zip) · [Duo Auction & Supplies only](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoAuction-4.3.6-beta1-forever.zip) · [Duo Talents only](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/downloads/DuoTalents-1.3.0-beta1-forever.zip)
- [Previous versions](archive/README.md) · [Full installation and release notes](source/START-HERE-R43.txt)

## The four independent addons

| Addon | Version | Purpose |
| --- | --- | --- |
| Duo HUD | 7.6.9-beta1 | Resource and shield HUD, party frames, CC, dispels, party buff warnings, recovery alerts |
| Duo Auras | 1.0.0-beta1 | Personal buff reminders, personal multi-target DoT, debuff and control timers |
| Duo Auction & Supplies | 4.3.6-beta1 | Gear upgrades, Pawn-format weights, consumable and enchant recommendations, shopping and budget planning |
| Duo Talents | 1.3.0-beta1 | All-class levelling, raid and PvP talent routes, including Ambush |

Choose any combination via WoW's AddOns screen. Within Duo Auras, the personal reminders and enemy tracker can also be enabled individually. Party buff/CC/dispel warnings remain in the HUD, without requiring Duo Auras. The existing Auction scoring and talent routes are unchanged.

## What's new in R43

- Duo Dots and personal Duo Supplies are combined into Duo Auras. Existing personal and enemy settings can be migrated, including positions; no separate active legacy addons are required.
- Recovery alerts no longer recommend food, water, Scroll of Minor Evocation (213564), other mana-restoration scrolls, or items explicitly marked rest-only while in combat. Missing/expiring food buffs and bag-applied weapon coating recommendations also wait until combat ends.
- Combat-usable potions, healthstones, mana gems, bandages and learned spells such as actual Evocation retain their threshold and cooldown rules. After combat, rest-only suggestions return if still needed.
- R42's public aura update handling, R41's length-dependent early warnings (last 10%, capped at 120s), R40's prepared modifier-click self-buffs and R39's prepared party buff clicks are preserved. WoW combat lockdown still applies.

## Installation

**Fresh install / defaults:** close WoW; remove or move any old `DuoDots` and `DuoSupplies` folders out of `Interface/AddOns`; extract the full pack there. Enable your preferred addons.

**Upgrade with existing settings:** close WoW, back up the WTF directory and extract both the full pack and the migration ZIP into `Interface/AddOns`, overwriting the old TOCs. Enable both migration bridges and Duo Auras. Log into each character you want to migrate and type `/reload` or log out to persist the new settings. Once every character is migrated, close WoW and remove the two old addon folders. Do not delete WTF or SavedVariables. Bridges are data-only; no duplicate trackers. Already saved R43 settings take precedence. If live legacy addons are still enabled, Duo Auras avoids duplicating their UI until the appropriate migration or clean install.

Commands: `/duohud`, `/duoauras`, `/duoauction`, `/duotalents`. Within Duo Auras: `/duoauras personal settings`, `/duoauras personal on/off`, `/duoauras enemy on/off`, `/duoauras status`. Older `/duodots` and `/duosupplies` commands remain aliases.

## Testing and source

Lua syntax, [R35–R43 regression checks](tests/R43/test.log), settings migration, combined module load, and rest-only combat gating passed in a mocked client. Live WoW Forever play and saved-settings persistence still need verification. [Source](source/) · [Tests](tests/) · [R42 release notes](source/START-HERE-R42.txt) · [Earlier release history](archive/CHANGELOG-through-R38.md).

The [legacy Tester Pack link](https://github.com/siferuk23/duo-addons-downloads/raw/refs/heads/main/Duo-Addons-Tester-Pack.zip) points to the latest complete pack. Older versioned ZIPs are preserved in the archive; previous update-only patches are for their corresponding older builds, not R43.
