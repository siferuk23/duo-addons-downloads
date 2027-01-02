# Duo Addons for WoW Forever

[**Download R38 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R38-beta1-forever.zip) · [**Duo Talents only (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/DuoTalents-1.3.0-beta1-forever.zip)

**R38 · Beta 1 · English client**

From R37, replace **DuoTalents only** with WoW closed. Keep SavedVariables. [Installation and changes](../source/START-HERE-R38.txt).

## What's new in R38

- **Duo Talents 1.3.0-beta1** has independent world-PvP levelling recommendations for all nine classes and 29 existing build choices, plus a separate **Ambush (Sub)** Rogue build with PvE and PvP variants. 31 complete level-10-to-60 schedules checked against 467 current talent definitions.
- Ambush has Opportunity 5/5 at normal level 14, Improved Ambush **3/3 at 17**, and Remorseless Attacks 2/2 at 19. Premeditation, Initiative, Ghostly Strike, Preparation and Cold Blood follow. Main-hand dagger required. Normal Subtlety remains selectable.
- Level PvP works without FLB. Other PvE, Raid and Dungeon modes still use live FLB API cards, now validated against source rank caps, tier and prerequisites; invalid point orders are withheld. PvP 60 uses a valid FLB goal or clearly labelled Duo levelling endpoint.
- Visible live definitions/rank caps/available tiers and prerequisite edges are checked before displaying the guide. `/duotalents audit` reports data and match status. Existing settings preserved. New characters without FLB use the independent PvP mode by default.
- [Full route audit](../tests/R38/route-audit.txt), [sources](../tests/R38/sources.txt), [automated regression checks](../tests/R38/test.log). All 44 installable addon Lua files parse. All 31 full point routes, synthetic FLB cards and mocked UI/changed-tree checks pass. Recommendations are not proven simulation-optimal, and real client rendering and FLB card behaviour still need live verification.
- Talent metadata adapted under MIT from [WoWSims Forever](https://github.com/wowsims/forever), pinned to 2 January 2027, [license](../source/DuoTalents/WoWSims-LICENSE.txt).

## Previous R37 release

[**Download R37 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R37-beta1-forever.zip) · [**Duo Auction only (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/DuoAuction-4.3.5-beta1-forever.zip)

**R37 · Beta 1 · English client**

From R36, replace **DuoAuction only**, with WoW closed. Keep SavedVariables. [Installation and changes](../source/START-HERE-R37.txt).

## What's new in R37

- **Duo Auction 4.3.5-beta1** adds an independent linear stat-weight engine and Pawn v1 scale imports for all nine classes. Open `/duoauction pawn` or Tools > Gear scoring / Pawn. Neither Pawn nor Forever Leveling BiS is required when using imported weights.
- Save and switch up to 30 scales per character; select the matching spec, level and source rating units. Supports raw rating-point weights or already-converted per-1% weights. FLB remains available and selected by default.
- Existing scans can be rescored without another AH visit. Results, shopping and virtual baselines do not mix imported profile revisions with FLB or other imported weights. Unsupported non-zero weights are rejected explicitly.
- Imported scores are linear estimates, not full character simulations. Dynamic caps, set effects, procs, sockets and full weapon combinations are not modeled. No independent built-in levelling profiles are bundled yet. See [DuoAuction guide](../source/DuoAuction/README.txt).
- [Regression tests](../tests/R37) pass using a Lua runtime (42 addon files parsed). In-game layout, API/stat readings and imported scores still need live verification.

## Previous R36 release

[**Download R36 beta 1 — all five addons (.zip)**](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R36-beta1-forever.zip)

**R36 · Beta 1 · English client**

Copy the five addon folders into Interface/AddOns with WoW closed. From R35 replace **DuoHUD and DuoSupplies** only. Keep your SavedVariables. The ZIP contains only installable addon folders; [installation and changes](../source/START-HERE-R36.txt) and the [legacy migration helper](../source/Upgrade-only) are available separately.

## What's new in R36

- **Duo HUD 7.6.6-beta1** uses the client name font, public roster identity caching and numbered fallback labels. Added slim current mana/rage/energy bars to all four party slots.
- Party buff warnings persist as visual badges in combat. A `?` indicates last observed missing, not confirmed current or clickable. Readable aura data is refreshed.
- Full-card colour-coded pulsing dispel warnings and engine-filtered native fallback banners. Secure click bindings unchanged (Mage right-click Remove Lesser Curse). Mouse actions are bound before combat; use the card rather than the alert icon.
- **Duo Supplies 1.6.2-beta1** shows non-interactive combat buff reminders. Readable class buffs can update; other reminders use the last confirmed eligible inventory snapshot. Clickable item/spell controls remain out of combat. Existing preferences preserved.
- [Regression tests](../tests/R36): 41 Lua files parsed; R35 and R36 simulated tests pass. Native in-game layout and combat behaviour still need verification.

[Previous R35 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R35-beta1-forever.zip)

## Retained from R35

- **Duo HUD 7.6.5-beta1** restores left-clicking ready contextual emergency/recovery warnings **outside combat**. Click the exact displayed drink, Scroll of Minor Evocation, mana potion, gem, healing item, or available learned action. Hover for click guidance.
- In combat, the rows remain visual reminders only. Their separate secure click regions hide on combat entry and stay hidden on exit until revalidated. Cooldown/WAIT, secret alpha, preview, edit mode and unavailable items have no click regions. No permanent emergency dock or binding changes.
- Mana still defaults to 30%. Health and energy/rage thresholds are unchanged. Existing party dispel clicks are untouched. From R34 replace only DuoHUD.
- [Regression tests](../tests/R35) include exact item IDs, explicit self targeting, combat state transitions and disabled/hidden cues. All 39 Lua files parse. Actual game clicks and rendering still need live verification.

[Previous R34 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R34-beta1-forever.zip)

## Retained from R34

- **Duo HUD 7.6.4-beta1** recognises Scroll of Minor Evocation (item 213564), mana gems and standard mana potions even before item names load, plus readable self-recovery effects over time. It keeps items in the plan when temporarily unusable and selects an available rank rather than silently dropping the entire item family.
- **Mana alerts default to 30%.** Health remains 50%, energy/rage 25%; custom settings are retained. Change mana in Tools page 2 or with `/duohud reactive mana 30`.
- Recovery warnings are available in and out of combat. Drinking and eating are suggested out of combat only; recognised active recovery suppresses repeated alerts. Rage cues outside combat require a living hostile target. No permanent action dock or new bindings.
- Evocation remains a fallback when another mana recovery option is actually ready. Mana gems, scrolls, potions and applicable class/racial recovery are checked separately. Native alpha is attempted for restricted mana values.
- Only DuoHUD needs updating from R33. Existing party dispel clicks and all other addons are unchanged. [Regression tests](../tests/R34) pass, with 39 Lua files parsed; live-client verification is still needed. The editable Lua, TOC and documentation are in [source](source).

[Previous R33 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R33-beta1-forever.zip)

## Retained from R33

- **Duo HUD 7.6.3-beta1** removes the full emergency action dock. Health, resource, CC and self-cleanse warnings are advisory-only, and appear when the condition applies. No permanent icons or invisible emergency click targets. Existing action-bar bindings are shown when a visible Blizzard button matches the exact spell/item; unknown bindings, macros and custom bars can be omitted. No universal casting key or keybinding changes.
- Healthstones and reusable heals precede purchased potions. Mana gems precede mana potions; Evocation is a fallback. Added low energy/rage reminders and conservative immediate restoration tooltip checks. Transformative Cocoon is an optional absorb/self-stun warning, not a heal.
- Party dispel clicks are enabled by default. Hover each card: **Druid** right Remove Curse, middle Abolish/Cure Poison; **Mage** right Remove Lesser Curse; **Priest** right Dispel Magic, middle Abolish/Cure Disease; **Paladin** right Cleanse/Purify; **Shaman** right Cure Poison, middle Cure Disease, mouse 4 Cleanse Spirit if learned; **Warlock** right Devour Magic with the appropriate pet. Left-click still targets. The stable actions bind to the exact party member before combat. Ordinary game range, form, mana, pet and line-of-sight restrictions apply. The actual warning shows the matching click when readable; cooldown takes precedence.
- All-class Lua simulations, including four party slots, stale and disabled bindings, old-dock migration, actual action-slot matching, inventory depletion, cooldowns and resource types: [tests](../tests/R33). All 39 Lua files parse and the ZIP passed validation. Actual in-game actions and rendering require live testing. Supported spell/item recognition is not an exhaustive database audit.

R33 supersedes the old dock and Druid-only shortcut instructions below. /duohud clicks configures party controls; /duohud reactive lists checked actions.

[Previous R32 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R32-beta1-forever.zip)

## Retained from R32

- **Duo HUD 7.6.2-beta1** draws a dark pending cost band from the current resource level during a cast. A thin light line marks the expected remaining level when the cost is readable. Actual resource numbers stay live.
- Incoming heals from you and other players extend the green blade and party bars in mint. WoW must provide a prediction. Native bars can display restricted amounts without reading the numbers in Lua.
- Use `/duohud test` to preview and repeat to leave. Try casting and interrupting Fireball. Use `/duohud forecast` after a cast to inspect the last preview status.
- [Preview tests and results](../tests/R32) exercise the drawing code with simulated frames, including interruptions, free casts and overheals. In-game rendering still needs confirmation.

[Previous R31 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R31-beta1-forever.zip)

## Retained from R31

- **Duo HUD 7.6.1-beta1** filters wand and global recovery timers before adding cooldown circles. Unconfirmed private timers that appear together may be omitted. No settings reset is required.
- **Duo Supplies 1.6.1-beta1** filters short shared recovery flashes on food and buff icons. Genuine long cooldowns still count down through their last second.
- [Wand tests and regression results](../tests/R31) include simulated Mage, Priest and Warlock shots alongside a genuine Fire Blast cooldown. Live client confirmation is still needed.

[Previous R30 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R30-beta1-forever.zip)

## Retained from R30

- **Duo HUD 7.6.0-beta1** starts with the emergency buttons hidden. Ready alerts can be clicked outside combat. In combat, use Key Bindings → Duo HUD → **Toggle emergency actions (Hold mode)** and assign a free key. Press it to show or hide the buttons, or hold **Ctrl+Shift**. Left-click a highlighted action. The key controls visibility and never chooses a spell automatically.
- The former Direct setting migrates to Hold once. Use `/duohud reactive clicks direct` to restore the older strip. Always, Off and saved positions are preserved. Use `/duohud reactive` for a list of prepared actions.
- Poison, curse, disease and magic reminders work in and out of combat. A readable effect can still trigger an alert when the personal RAID filter returns no matches. Abolish coverage applies to the affected recipient. Look for WAIT or a cooldown when a cure is unavailable.
- Missing party buffs can appear during combat as reminders. Outside combat, targeted buff clicks need a positive range check and an explicit recipient. A real group buff can also affect the caster. Your self-cast settings stay unchanged.
- Pending resource spending appears as a dark band. Incoming healing appears in mint on your health blade and on party bars. Channel costs are left blank.
- New recovery and escape choices include Cannibalize, Read Ley Line, Rapid Regeneration, Shatter Curse, Will to Survive, mana gems and learned class abilities. Cannibalize still requires a suitable nearby corpse. Blink is the first Mage stun option. See the included guide for conditions and limits.
- **Duo Auction 4.3.4-beta1** uses available Forever Leveling BiS weights for Mage estimates. Pure healing gives no damage credit and shared power counts once. Run **Tools → Score shared** on the Mage or start a fresh scan to update older results.

[Previous R29 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R29-beta1-forever.zip)

## Install or update

1. Close WoW and download the versioned ZIP linked above.
2. Extract it once. Copy the five Duo folders directly into your Forever installation's `Interface/AddOns` folder. Replace existing Duo files when prompted. Keep your `WTF` folder. From R34, R33, R32 or R31, replace DuoHUD only. From R30, replace DuoHUD and DuoSupplies. From R29, also replace DuoAuction.
3. If migrating from DruidBuffCheck, follow START-HERE-R35.txt for the optional settings importer. Otherwise skip Upgrade-only.
4. Check each folder has its matching .toc directly inside, e.g. `Interface/AddOns/DuoHUD/DuoHUD.toc`. Start WoW and enable your addons.

Use the **latest R38 download** above, not GitHub's green Code button. The old generic tester-pack URL is retained for backwards compatibility, but new downloads should use the numbered filename.

## Quick start

| Addon | Command | What to try |
| --- | --- | --- |
| Duo Auction | `/duoauction` | Compare gear, budget upgrades, and supplies. |
| Duo Supplies | `/duosupplies` | Choose buff reminders, cooldowns and consumables. |
| Duo Dots | `/duodots` | Enable enemy nameplates and watch your personal timers. |
| Duo HUD | `/duohud` | Resource blades, faction badge, party cards and levelling tools. |
| Duo Talents | `/duotalents` | Pick a build and talent route. |

Install **Forever Leveling BiS** separately for the existing automatic gear scoring and talent guidance. Imported Pawn profiles in R37 do not require FLB. Auctionator is optional for price history.

## Testing R35

[Lua simulations and test results](../tests/R35) cover reminders, party spell selection, action keys, migration, poison coverage, bar forecasts and Mage scores. These checks cannot verify the live Forever client. Test the party-card clicks on an actual afflicted teammate in and out of combat, including range/form failures, before relying on them in PvP.

Include your release number, class, level, spell or item name and relevant `/duohud debug` output in bug reports. Crop private chat from screenshots.

This is an independent addon project. The download includes readable Lua files and no installer.

## Earlier release notes

## Retained from R28

- **Duo HUD 7.5.3-beta1**: a shared all-class dispel-over-time coverage check suppresses repeat prompts on the actual recipient of Abolish Poison, Abolish Disease, or the exact Restorative Potion aura. Includes the item version of Abolish Poison.
- Suppresses only the covered type, whether the effect came from your character or another player. Uncovered debuffs and genuine CC still show. If the effect expires or is removed and the debuff remains, the warning returns automatically.
- Native party icons use separately controlled type-specific visibility wrappers rather than altering protected aura groups or unit/layout bindings during combat. Secret or inaccessible helpful auras do not count as confirmed coverage. Shaman cleansing totems are range-based pulses rather than confirmed persistent recipient buffs; simply dropping one does not suppress all party warnings.
- **Full-card party CC warning:** pulsing red overlay spanning the affected player's card, with actual effect name and live remaining time. Class-independent aura and LossOfControl evidence covers player and NPC CC across all nine classes; the regular health card returns automatically. Native icon fallback and honest unknown times when combat data is private.
- **Dispel cooldowns:** both the party status and contextual emergency cue remain visible for an uncovered actionable debuff during a confirmed cooldown. A dimmed cue shows CD seconds, or CD — for a private active timer; the secure dock shows the same countdown. No protected actions are altered in combat.
- From R27, replace **DuoHUD only**. All four other addons, artwork and saved settings remain unchanged.

Previous version: [R27 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R27-beta1-forever.zip).

## Retained from R27

- **Duo HUD 7.5.2-beta1**: secure combat emergency dock. Hold **Ctrl+Shift** and left-click the desired icon below the party UI; releasing the modifier hides all dock click targets. `/duohud reactive clicks always` keeps the dock visible throughout combat for direct clicks; `clicks hold` restores the fully modifier-gated mode; `clicks off` disables combat clicking. Contextual popups remain visual because WoW does not allow moving/rebinding protected buttons based on arbitrary combat health or CC.
- Separate low-health prompts for each confirmed ready healing potion, Healthstone, genuine self-healing equipped trinket, supported instant-use bag consumable and learned emergency heal. Up to four side cues, with additional options in the dock. Independently query actual cooldowns; the game can share cooldowns and does not guarantee that two items can be used back-to-back.
- Transformative Cocoon is separately marked **ABSORB / SELF-STUN** (five-second self-stun), never a heal. Direct-use tooltip discovery can include new health consumable variants when readable.
- Improved player loss-of-control and cooldown checks. When the actual type or readiness is restricted, show a generic check-your-break-options cue rather than claiming a specific spell is ready. The large central CC cue remains visual; fixed buttons live in the dock.
- Move all three areas with `/duohud unlock`; `/duohud lock` saves and `/duohud reactive reset` restores the three defaults. Saved positions, artwork and all other addons are retained.
- From R26, replace **DuoHUD only**. The four other addon folders and existing artwork are byte-for-byte unchanged.

Previous version: [R26 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R26-beta1-forever.zip).

## Retained from R25

- **Duo HUD 7.5.0-beta1**: optional ten-section resource and shield blades, faction runes or Roman numerals I–X, continuous native clipping and filled-only combat glow. The previous artwork remains available via `/duohud segments off`.
- Class/racial CC breakers, learned dispels, healing and mana potions, Healthstones, verified equipped trinket effects and applicable class defensives. Readiness and aura mechanics must be available; native private-health alpha is attempted. Transformative Cocoon is not treated as healing. R26 replaces the original fixed combat grid.
- **Duo Dots 2.2.0-beta1**: brighter compact headers, distinct countdown numbers, thin remaining-time strips when the native aura API supports them, and an optional conservative `~kill Ns` prediction for normal NPCs using public health, absorbs and verified actual periodic aura tooltip data. Hidden values suppress the hint; prediction is advisory, not guaranteed. Your own confirmed auras only.
- From R24, replace **DuoHUD and DuoDots** only. All other three addon folders and existing artwork are unchanged. Existing saved positions and settings are retained; new features default to enabled.

Previous version: [R24 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R24-beta1-forever.zip).

## Retained from R24

- Duo HUD 7.4.0-beta1: conflict-aware party buff modifier (Alt, Ctrl or Shift), chat and hover guidance, and explicit teammate targeting without changing the game's self-cast settings. Leave Auto Self Cast enabled if desired. Party CC warnings now ignore unrelated out-of-combat auras. Cooldown bubbles have spell-name tooltips and merge verified identical icon/timing entries.
- Duo Supplies 1.6.0-beta1: circular cooldown shading and Well Fed confirmation, including interrupted eating.
- From R23, replace **DuoHUD and DuoSupplies** only. Saved settings, artwork and the other three addons are unchanged.

Previous version: [R23 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R23-beta1-forever.zip).

## Retained from R23

- Duo HUD 7.3.1-beta1: visible shield/resource drag tabs replace oversized transparent mouse regions. `/duohud shields reset` restores only the shield position.
- Duo Dots 2.1.1-beta1: the actual compact tracker appears in `/duohud test` and `/duohud unlock` at its saved anchor. Drag the tracker or its tab; lock all with `/duohud lock`. Standalone `/duodots move` remains available. Sample effects are never retained as live timers.
- From R22, replace **DuoHUD and DuoDots** only. All saved layouts, artwork and other three addons are unchanged.

## Retained from R22

- The approved slim beveled party design, pointed green health meters, class gems, serif names and percentages, stacked gold buff badges. Saved anchors and card-centre spacing retained.
- Alliance Roman numeral engravings I–IX at exactly 10%–90% of the blade. Same shape, spacing, resource glow, Horde artwork, and faction crest. Right shield numerals remain upright.
- Red pulsing CC borders and class-aware purple curse, green poison, blue magic and amber disease warnings. Native colored combat icons use engine filters without decoding restricted aura data; readable scanning remains as fallback. Health remains green. Alt-click buff targeting from R21 is retained.
- Duo Supplies 1.5.0-beta1, Duo Auction 4.3.3-beta1 and Duo Talents 1.2.1-beta1 unchanged.

Previous version: [R22 beta 1](https://github.com/siferuk23/duo-addons-downloads/raw/d02f6f3e5ff8dd85314c9473e2e2966bea9e50bd/Duo-Addons-R22-beta1-forever.zip).

