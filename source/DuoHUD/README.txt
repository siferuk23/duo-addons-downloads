NEW IN R43 (7.6.9-beta1)
Recovery alerts defer food, drink, Scroll of Minor Evocation (213564),
mana recovery scrolls and explicitly rest-only tooltip effects until
out of combat. Usable combat recovery options (including mana gems,
healing/mana potions, Healthstones, bandages and actual Evocation) retain
their prior context/cooldown rules. Existing emergency thresholds,
secure out-of-combat clicks and party buff/CC/dispel cards are unchanged.
Duo Auras now combines the former enemy timer and personal buff addons;
HUD remains independently usable. See START-HERE-R43 for migration.

NEW IN R42 (7.6.8-beta1)
Party buff warnings now also query known and previously observed exact
spell IDs and handle readable helpful UNIT_AURA updates per party unit.
A confirmed applied aura clears the warning on the next visual update
in combat. Unknown or private auras retain advisory question marks.
No automatic cast, no changed secure click bindings, no assumption that
a successful cast reached every party member. Live verification needed.

NEW IN R39
- DuoHUD 7.6.7-beta1: combat-safe class buff clicks on the existing party
  health cards, not on the small missing-buff badges during combat.
  Alt + left-click casts the prepared primary buff; Alt + right-click
  casts a prepared secondary buff. Ctrl or Shift is used if Alt conflicts
  with the game's cast shortcuts. Hover a card for its exact current binds.
  Existing plain left target, dispels and optional Shift Rejuvenation remain.
- Druid: Mark/Gift of the Wild and Thorns. Priest: Fortitude/Prayer and
  Divine Spirit/Prayer. Mage: Arcane Intellect/Brilliance. Paladin: one
  suitable learned blessing (Kings preferred; otherwise Wisdom/Might).
  Warrior: Battle Shout (or supported learned alternative) on yourself to
  buff nearby party members. Other classes have no ordinary targetable
  buff in this list; situational or detrimental effects are not added.
- Spell and target are prepared out of combat regardless of missing auras.
  Group spell selection uses available reagents when prepared. No automatic
  reassignment in combat if reagents, talents or roster change; the tooltip
  shows the actual prepared action. Normal client range, line of sight,
  form, GCD and reagent checks apply. No global self-cast setting changed.
- During combat the small gold badges are visual: L/R indicate the matching
  card click; ? means last confirmed missing, not current confirmation.
  Outside combat the previous clickable warnings still work as before.
  Personal supplies and reactive alerts remain advisory in combat.
- From R38, R37 or R36, replace DuoHUD only. The small R39 HUD patch updates
  only changed files for a working R36-R38 HUD; use the full ZIP for a clean
  installation. No saved-variable reset.
- Lua simulation and regression tests pass; live casting and visual
  behaviour still need verification in the actual Forever client.

NEW IN R36
- DuoHUD 7.6.6-beta1: party names use the client font and a verified public
  roster-name cache; private or empty names fall back to the last confirmed
  identity or a numbered party slot. Roster changes invalidate stale entries.
- Live party resources: blue mana, red rage, yellow energy (other readable
  power types use matching colours; unknown types neutral). No private value
  arithmetic. The existing health and incoming heal meters remain.
- Party missing-buff badges remain visible when fighting. A question mark
  means last observed missing; not confirmed now or clickable in combat.
- Full-card pulsing dispel alerts for readable debuffs. Native type-filtered
  combat aura banners provide an advisory fallback where supported.
  Hover each card for the prepared mouse action; Mage right-click decurses.
  Stable secure bindings and recipient-specific Abolish coverage retained.
- DuoSupplies 1.6.2-beta1: non-clickable combat visual reminders; the secure
  choices are still hidden while fighting. Readable class buffs update in
  combat; other reminders reflect last safe scan, with ? on uncertain cues.
- Updating from R35: replace DuoHUD AND DuoSupplies. No settings reset.
  This combined ZIP has only the five installable addon folders for clean
  installation. Legacy migration helper is still available in R35/source.
- Tested in Lua simulations, not the live WoW Forever client.

NEW IN R35
- Ready contextual warning rows can be left-clicked OUTSIDE combat to use the
  exact displayed item or learned spell on yourself (including mana scrolls,
  milk/water, potions, gems, healing items, and available class/racial actions).
  There is no permanent emergency dock or new keybinding.
- While fighting, reminders remain advisory-only; secure party dispel clicks
  remain unchanged. Separate secure hit regions disappear on combat entry
  and are revalidated on exit. CD, WAIT, unknown/private threshold, preview,
  edit mode and absent items are never made into clickable alerts.
- Shortened the out-of-combat recovery label to Rest. Hover a ready alert
  to see its click hint. Mana remains 30% by default; health 50%, energy/rage
  25%. Replace only DuoHUD from R34. Live client verification is still needed.

RETAINED FROM R34
- Low mana now defaults to 30% (health 50%, energy/rage 25%). Tools page 2
  has separate thresholds; /duohud reactive mana 30 changes mana.
- Exact Forever Scroll of Minor Evocation (213564), standard mana potions
  and gems are recognised even before names/tooltips load. Readable positive
  mana-restoration-over-time consumables are supported; unrelated scrolls
  and damaging or sacrifice effects are excluded.
- Inventory planning retains temporarily unusable items, picks the best
  ready rank in each family and labels unavailable actions WAIT or CD.
  Mana gems first, then free/usable recovery, scrolls and potions; Evocation
  is the fallback when other mana recovery is not ready. Known drinking/
  eating reminders only outside combat. Health and mana recovery alerts
  stop during confirmed recovery effects/channels, then resume if necessary.
- Low energy can warn outside combat; rage can warn before pulling a
  living hostile target but not simply because rage decays while idle.
  Class/racial recovery and dispels retain their out-of-combat support.
  Cooldown, form, skill, target and game usability restrictions still apply.
- Private mana can use a native threshold/alpha curve when the API supports
  it. No private amounts are compared, and unknown effects are not guessed.
- /duohud reactive lists recognised health, mana, resource and racial
  actions with readiness, plus thresholds. Advisory-only; clicks on the
  secure party cards are unchanged. Replace only DuoHUD from R33.

RETAINED FROM R33
- Emergency alerts are warning-only, including outside combat. The old
  emergency dock and Ctrl+Shift / toggle binding have been retired. No
  invisible click targets or permanent emergency action icons.
- Low health (50% default), low resource (25% default), relevant CC and
  self-dispel cues show only when relevant. Healthstones and reusable
  heals are ordered before purchased potions; mana gems are prioritised.
  Evocation is suggested when other known mana recovery is not ready.
  The recommended action's existing visible Blizzard action-bar key is
  shown if it can be matched to an exact spell/item ID. Unknown/macro
  and custom-bar bindings may be omitted. No key binding is changed,
  and no universal priority-casting key is installed.
- Party dispel clicks are ON by default, independent of emergency alerts
  and the optional Druid healing shortcut. Hover the health card for
  the learned spell and click. Normal left-click still targets.
  Druid: right Remove Curse, middle Abolish Poison or Cure Poison.
  Mage: right Remove Lesser Curse. Priest: right Dispel Magic, middle
  Abolish Disease or Cure Disease. Paladin: right Cleanse or Purify.
  Shaman: right Cure Poison, middle Cure Disease, mouse 4 Cleanse Spirit
  if learned. Warlock: right Devour Magic with an appropriate Felhunter.
  The click targets that party unit, not your selected target. Spell
  bindings are set out of combat and do not change with a debuff.
- The card shows the relevant mouse-button hint when the dispel type can
  be read. A cooldown countdown takes precedence; hover still lists
  the fixed action. Unavailable/secret aura data is never guessed.
  Normal range, mana, form, line of sight and pet restrictions apply.
- Added energy/rage recovery cues and better conservative recognition of
  instant self-restoration item tooltips. Mana-for-health runes are not
  misclassified as healing. This is not a complete catalogue of every
  item or spell; unknown effects may be omitted. Transformative Cocoon
  remains an optional absorb/self-stun warning, not a heal.
- /duohud clicks opens the party controls; /duohud reactive lists actions.
  /duohud test previews reminders; /duohud unlock allows repositioning.
  Only DuoHUD changes from R32. Supersedes older dock and shortcut notes.

RETAINED FROM R32
- The dark section on a resource blade shows the pending cost of the
  current cast. A pale line marks the projected level for readable costs.
  Interrupt a Fireball to check that the preview clears. Channels and
  instant spells are excluded. The number stays at your actual resource.
- A mint section on the health blade or a party health bar shows incoming
  healing from any healer. Excess healing is clipped at the end of the bar.
  The game must supply the prediction. No heal amount is guessed.
- /duohud test displays example bands. Run it again to exit. After a real
  cast, /duohud forecast reports the last player cost and healing data.
  "Band submitted" means the HUD sent the value to the game for drawing.
  If it stays invisible, include that line and /duohud debug in a report.

RETAINED FROM R31
Wand attacks should no longer flash a grid of cooldown circles or shade
food reminders. Tested with simulated Mage, Priest and Warlock shots.
Real long cooldowns retain their final seconds. Unconfirmed private
cooldowns that appear together during a shot may be omitted.
No settings reset required. Check /duohud cooldowns if a flash recurs.

RETAINED FROM R30
- Poison and other uncovered dispels stay relevant after combat. WAIT means
  range, form or usability needs checking. Active Abolish coverage is per unit.
- Missing party buffs are visible during combat where aura data is readable.
  Outside combat a targeted buff click requires confirmed range. Unknown or
  out-of-range recipients get no cast. Group buffs can also affect you.
- A dark band shows pending cast cost. Mint shows incoming healing on your
  health blade and party cards. Live numbers stay unchanged. No prediction
  for channels or unknown costs. /duohud test shows samples.
- Mana reminders below 25% include known class spells, mana gems, potions
  and eligible racial abilities. Cannibalize requires a nearby Humanoid or
  Undead corpse. The addon cannot verify a suitable corpse or line of sight.
  Read Ley Line and Rapid Regeneration are recovery options. Life Tap is
  suppressed at or below 65% health and when health is unreadable.
- Blink is preferred for stuns. Ice Block is a movement fallback. No claim
  that it can be activated in a stun. Other examples include Will to Survive,
  Shatter Curse, Stoneform, Will of the Forsaken, Vanish and Escape Artist.
  Coverage is limited to supported, learned actions and readable game data.

RETAINED FROM R28 (includes R25–R27 changes)
- Shared all-class dispel-over-time recognition: if the recipient has
  active Abolish Poison (including the item spell), Abolish Disease, or
  the exact Restorative Potion aura, the corresponding repeat dispel
  reminder and native party icon are suppressed. Other types and real CC
  still warn. When the effect is removed or expires, any remaining
  actionable debuff warns again. No reliance on the caster's class or
  cast timers. Unknown/private effects are not guessed.
- Instant-only dispels still warn when the harmful aura remains. Shaman
  cleansing totems pulse in a radius; a totem existing alone is not proof
  a specific recipient is covered, so the addon does not suppress those
  warnings just because a totem was summoned.
- Uncovered actionable dispels stay visible on the party card and
  emergency cue while on cooldown. Readable cooldowns show CD Ns and
  the cue is dimmed until ready; a private active cooldown shows CD —.
  Existing secure combat click rules are unchanged.
- Confirmed CC now covers the entire affected party card in pulsing red,
  with the actual effect name and remaining seconds where the client
  provides them. It uses class-independent aura and LossOfControl
  evidence (including NPC effects). Hard CC takes priority over movement
  slows. The card retains the teammate name and any dispel/cooldown
  information; normal health returns as soon as control ends. Native
  icons remain a fallback when the game restricts names or durations.
  A missing duration is never guessed.
- Ten equal resource and shield sections, with faction engravings in every
  section. Continuous native fill, unchanged shape/spacing/number font.
  /duohud segments off restores the previous uninterrupted style.
- Brighter compact enemy headings, separate timer numbers and 3px duration
  strips. Native timer strips only when the AuraButton API accepts binding;
  numbers remain if it does not. Personal confirmed effects only.
- /duoauras enemy prediction on|off enables the optional "~kill Ns" estimate.
  Only normal hostile NPCs with public health, absorbs and personal periodic
  aura tooltip evidence. No estimates from casts or guessed ticks. It is
  advisory; regen, immunity, interrupts, dispels and resistance can change it.
- Reactive Alerts (Tools page 2 or /duohud reactive) are contextual,
  advisory-only. Up to four side cues and a large central CC cue.
  /duohud reactive health 50 sets the threshold; on|off|reset also work.
  Use Tools page 2 to configure resource threshold and Cocoon warning.
  Private health uses native visual alpha when available. Readiness and
  exact effect matching depend on data the game makes readable.
- From R28, replace only DuoHUD; no reset required.


DUO HUD   |   7.6.9-beta1   |   WoW Forever   |   /duohud
WoW Forever 1.60.1, English client, all nine classes
With the separate Duo modules enabled, their controls take precedence.
Use /duoauras personal for camera-safe Alt-click buff reminders. Change the
interaction key under Buffs / Elixirs. Use /duoauras enemy for all-class timers and
/duotalents for talent routes. The legacy sections below apply when
you disable the matching module. 
All classes get primary resource, party, PvP, XP and cooldown controls.
Combo points are for Druids and Rogues. Bear warnings and healing shortcuts
are for Druids. The legacy reagent list covers Druid and Rogue supplies.
Enable Duo Auras for all-class spell reminders and the Warlock pet picker.
PARTY BUFFS   /duohud clicks
Missing main buffs and full-party cards are on by default. Compact badges
stack beside each card. Alt + left-click (or the automatically selected
Ctrl/Shift key shown in the tooltip) casts the named buff
on that teammate using an explicit secure party-unit macro (no fallback
to self), or group/class buff if available. Hover for the full
spell name. If the game reserves Alt for Self Cast, the addon picks an
unused modifier and warns once when the warning becomes available. Choose
a preferred modifier in /duohud clicks. No global self-cast, auto-cast,
focus-cast or mouseover-cast setting is changed. MotW/GotW, PW:F/PoF, DS/PoS, AI/AB, BS/CS and BoM/BoW/BoK
(and greater variants) reflect spells you have actually learned.
Group versions are preferred when the correct reagent is in your bags;
otherwise the single-target version is used. One click casts one spell.
The buff disappears once confirmed present; no assumptions from cast events.
Nearby, living party members outside raids. Unknown auras do not
produce warnings. Buff shortcuts hide securely during combat. Party clicks
must be enabled. Normal mana, range, form and reagent rules apply.
Paladin badges prefer Kings, then Wisdom/Might by recipient resource;
one lasting blessing covers a recipient. Warrior shouts affect nearby allies.
No prompts for Thorns, situational resistance or temporary utility buffs,
passive pet auras or totems. Classes with no applicable direct main buff
stay quiet. The existing self-buff and consumable reminders remain separate.

PARTY CONTROL AND DISPEL ALERTS
The new slim beveled party cards use the resource HUD font, class gems,
pointed green health blades and stacked gold buff badges. Saved anchors and
card-centre spacing are retained; cards are slightly wider for names.
Confirmed CC covers the entire affected player card in red, with a large
effect name and live countdown; fear, stun, polymorph, sleep, roots,
silence and all engine-confirmed loss-of-control types are supported.
Actionable poison (green), curse (purple), disease (amber) and magic
(blue) warnings respect learned spells. Health remains green.
The engine-managed, colored combat aura icons use its CROWD_CONTROL and
personal RAID dispel filters, with only learned dispel types. The bordered
icons sit to the left of cards, separate from missing-buff badges.
If full aura information is restricted, the native icons may still render;
the Lua text/flash and sound require a readable confirmation. No guesses.
Unrelated readable effects and unknown town auras are not treated as CC.
Private generic CC alerts require combat evidence; known named CC is
shown even outside combat.
The native provider is isolated from the party frame and falls back to
readable alert scanning if unavailable. /duohud debug reports status.
Use /duohud test to preview four sample party cards and repeat to exit.

ENEMY TIMERS   /duohud timers
Damage shows periodic effects such as Rake and Rupture. Control shows
stuns and other crowd control, including Bash, Cheap Shot and Kidney Shot.
Debuffs includes Faerie Fire, Demoralizing Shout, Thunder Clap and other
readable personal effects. Spell visibility depends on the game client.
Up means the effect was seen without a usable expiry. Unknown effects
can land in Debuffs until the client reports periodic damage wording.

Enable enemy nameplates. R16 puts the enemy name above the timer icons.
Each line fits six icons. Border colours show the effect category.
Use /duoauras enemy move to drag the combined tracker and repeat to lock.
Use /duoauras enemy size 22 (16-32) and /reload to resize its icons.
The first Timers page controls categories; the next page controls size,
highlights, maximum effects per category and readable expiry warning.

Only live personal debuffs are shown, including your pet's when visible.
A cast can prompt a new check. It cannot start or extend a timer. If a
debuff is hidden, dispelled, broken or no longer visible, the row clears
on the next check. A real effect can be missing if Forever restricts it.
Use /duoauras enemy debug while an effect is active to check the target slot,
nameplate count and any highlight errors. Native effect counts are private.

INSTALL OR UPDATE
Close the game. Extract the DuoHUD folder into
World of Warcraft\_forever_\Interface\AddOns\
For a first upgrade from the old HUD, follow the pack upgrade guide.
Keep your WTF folder untouched.
The file DuoHUD.toc should be directly inside the addon folder.
Disable any previous HUD import in ForeverAuras to avoid duplicates.
Each player can install a copy. No other addon or party installation is needed.

FIRST SESSION
Type /duohud outside combat. Click the tabs to choose what to show.
Drag the settings window to the side if needed. Preview shows example values.
Type /duohud again to return. Move lets you drag the displays independently.
Click Save positions to finish moving. Entering combat closes preview or move mode.

BLADE RESOURCE AND SHIELD HUD   /duohud resources
Green health, blue mana, gold energy and red rage. Only relevant resource
types appear. Numeric values are aligned in separate lines on the left.
Pointed, parallel blades use native StatusBars and original 256 x 1024
alpha masks. R20 retains the R18 blade shapes, gradient palette,
positions and dimensions. The Horde layout uses original tribal-inspired
angular engravings; Alliance uses Roman numerals. Auto follows the player's
faction; selecting either faction in Bars page 2 also selects its artwork.
The None choice hides the faction emblem but keeps the player's rune style.
Alliance numerals I through IX mark the exact 10% through 90% levels.
The right shield keeps the lettering in its correct direction. Thin widths
may make lettering very small; the curve dimensions remain unchanged.
The engravings stay dark outside combat. During combat a restrained warm
highlight covers only the filled portion, draining/refilling with the
native value, including restricted values supported by WoW's native
StatusBar renderer. No guessed value, glow across the empty track or
Lua arithmetic on secret combat numbers.
Default height is 320 and thickness 9. The right shield mirrors the left.
The 44-unit native faction crest is grey outside combat and shows its native
colour and halo in combat. Thin polished white crossed swords sit over it,
leaving negative space around the emblem. A letter fallback is used if
no supported faction atlas exists. /duohud debug reports the selected data.
All existing blade dimensions, positions and font settings are unchanged.
Height (56-400), thickness (3-14), font size (11-22), number and health
toggles, and faction crest options are in Bars. /duohud bladelayout
restores default blade, shield, party and Bear watch positions. The Tools
combat-only option remains.

A matching icy blue absorb arc is independently movable on the right.
It queries the client's total remaining damage absorption, then the native
heal-prediction calculator's raw total when the direct query is unavailable
or zero. Positive readable totals use the observed shield-cycle maximum.
Restricted numeric values are passed to the native status bar directly,
with a readable observed peak or native maximum health as the scale.
When no shield aura is confirmed, only the true native fill is displayed;
zero draws nothing and no unverified number/track is shown.
When an actual recognized shield aura is present but neither numeric
provider supplies an amount, a small shield icon and dash appear instead
of a guessed bar. No aura points, combat casts or guessed rank values are
treated as remaining absorbs. Hover shows the source limitations.
The indicator disappears when the aura/value is no longer available.
Use /duohud test to preview resources/shield and the actual Duo Auras enemy tracker
tracker at its saved position. /duohud unlock adds visible Move shield and
Move resources tabs; drag the tabs (not the transparent frame around them).
Move enemy timers using its own panel or tab. /duohud lock saves all.
/duohud shields reset restores only the shield position, not its size.
/duohud shields reports the state,
direct API, prediction API and readable shield auras. The shield is on
by default.

XP starts at the top centre unless you already moved it. XP + kit restores
the top anchor without changing your other positions.
Small round reminders stack on the right, up to eight per column. Change
their diameter in Buffs. Labels and quantities can be switched off separately.
Previously moved positions are kept. Tools > Side layout resets power and shield,
reminders, reagent icons and the bleed list to the side layout. It keeps your other
choices. Each character saves its own setup.

ROGUE
Log in and energy and combo points work without changing modes. Mark, Thorns,
mana, Bear watch and Druid ratings stay hidden. MH and OH are reminders for
main-hand and off-hand weapons. With stock checks on, carry Instant, Deadly,
Wound, Crippling or Mind-numbing Poison. Each hand checks for any temporary
enchant. It cannot tell you whether you chose the right poison.

BEAR WATCH
Tools > Bear threat watch cycles Warnings, Summary and Off. This is for
Bear and Dire Bear in PvE combat outside raids. It leaves ThreatPlates alone.
Turn on enemy nameplates. The selected target can also supply threat data.
* Off you means a mob is targeting a party member and you are below tank status.
* Targeting party means only the target was readable. Some enemies cast at
  other people even while you hold threat. Check before using Growl.
* Contested means you are tanking but another unit has more threat.
* Summary also shows a count of secure threats when there is no alert.
One alert type shows at a time. Higher urgency takes priority. Counts depend
on readable units. Silence never guarantees that you hold the whole pack.
Choose Off if another player is tanking.

DAMAGE AND ROTATIONS
After a pull type /duohud damage. Current and Overall are the game's own
meter segments. If empty, check the built-in meter, wait until out of combat
and press Refresh. The addon reads your own positive spell damage on request.
Ranks with the same English name are grouped. The percentage is a share of
the displayed total. Use Next page to see the remaining abilities.

If the meter supplies a duration, Current offers Pin fight. Try one change
on similar mobs, then reopen Damage. Compare overall DPS at the bottom and
the change in DPS beside each ability in the new fight. A pin lasts until
you replace or clear it, reload or log out. Keep buffs, partner and mob
type similar. Repeat a few times because misses and criticals vary.
For example, compare frontal Claw pulls with Shred from behind while your
partner holds the target. The advice uses ability names and sometimes time.
It cannot recover your cast order, resource costs or a perfect rotation
from damage totals. Only try abilities you have learned. No auto-casting.

CAT LAB    /    Optional local analysis for English combat logs
Open CatLab.html inside the addon folder in Edge or Chrome. No installation,
website, account access or upload is required. Select the files yourself.
1. Type /combatlog before your test. Type it again afterwards to stop.
2. Enter Cat out of combat with normal gear and no temporary cost buffs.
   Type /reload. This saves a snapshot of readable spell costs if Damage
   review is enabled. Type /combatlog only when you want to toggle logging.
3. In Cat Lab enter your character name. Select WoWCombatLog*.txt files
   under _forever_\Logs. Avoid overlapping copies. For costs also select
   _forever_\WTF\Account\<account>\<realm>\<character>\SavedVariables\DuoHUD.lua
   The saved variables file is different from the addon source. Supply costs
   by hand if needed. Avoid combining different talents, gear or patches.
4. Choose players or NPCs. Compare the same opponents and similar pull
   lengths. Try the under-12-second filter and the longer-contact filter.
5. Look at avoided attempts, damage per listed energy and Rip ticks. Keep
   combo points consistent when comparing finishers. Recommendations start
   after 15 attempts per option. This is a sample threshold, not a guarantee.
The reader recognises common English Cat attacks, openers and finishers.
It uses cast successes and matching impact events to estimate attempts.
Damage rows with unfamiliar layouts are skipped. Missing events can bias
results. Melee swings contribute contact time only. It cannot recover actual
energy spent, combo points at every finisher, refunds or missed opportunities.

TALENT NOTES
Tools > Talent priorities chooses PvP, Cat or Bear. Open the built-in
talent page. PICK identifies a priority among visible unfinished talents.
Great and Good flag other useful choices. Hover to see the reason above.
These are curated priorities. The game decides which ranks you can buy.
If the client hides the talent buttons only the focus text can appear.
Use /duohud talents for a short list. No points are spent automatically.

REAGENTS AND COOLDOWNS
XP + kit controls the low-stock threshold, initially 3. This uses the
highest learned Rebirth and Gift of the Wild ranks or Rogue Vanish and
Blind. It checks carried stock outside combat. Use /duohud reagents to
see counts even above the threshold. Nothing is bought automatically.
Low stock appears in a small circle above your buff column. Hover for the
item, spell rank, carried count and top-up amount. Red means zero left.
Move mode lets you drag these icons separately from the buff column.

COOLDOWN BAR   /duohud cooldowns
Enabled by default for every class. Existing hidden choices are preserved.
Use /duohud kit to change the size or switch the bar on or off. In
/duohud timers, click Next page to control individual entries.
Hover the cooldown circles (mouse clicks still pass through) for spell
names and remaining time. Identical artwork with the exact same public
cooldown start and duration uses one circle; hover lists every spell.
Use /duohud cooldowns to check the bar, active names and hidden count. Warlocks also
get a Soulstone status. Add on or off to change the bar. Use
/duohud cooldowns all to turn it on and clear every hidden cooldown.

The bar shows active player spell cooldowns and readable charge recovery.
It skips the global cooldown and hides while mounted, on a taxi or dead.
Version 6.5.1 rejects secret zero-span timers (previously a full grid
could flash briefly in combat). A hidden time is only displayed when the
client confirms a currently active cooldown excluding the GCD via its
duration object or public flags at the cooldown update event.
If a restricted cooldown cannot be confirmed, its icon is omitted rather
than shown with a false 0. The stone timers retain their existing rules.
New spells can be discovered after a cast. Client restrictions, missing
spellbook data and unreadable timers can limit coverage. This is not a
catalogue of pet actions or every item in your bags.

Soulstone and Healthstone mean using the item. Creating a stone is separate.
No DuoSupplies setting is needed for the bottom bar. A gold ~ marks an
estimated stone timer after use when the live cooldown is unavailable.
Estimates assume 30 minutes for Soulstone and 2 minutes for Healthstone.
They may miss early resets. If you updated after using a stone, the HUD
may need the next use to start tracking it.

BLEEDS
DuoDots handles the combined enemy ledger. If it is disabled, the HUD's
Druid and Rogue fallback only shows confirmed bleeds. Enable enemy
nameplates to see other enemies. Keep DuoDots enabled for all classes.

POINTS
The five claw marks fill from bottom to top, ending in a different colour at
five. Try the Gem style if you prefer diamonds. With a living enemy targeted
in Cat Form or on a Rogue, choose Right or Left and adjust the distance and vertical offset.
The anchor uses the nameplate frame. Custom plates can have different sizes.
Centre uses the movable position. It also serves as the fallback if the
nameplate is absent. Move mode always edits that fallback position.

BUFFS
Shows missing buffs between fights. The amber timer warns when a buff has 30
seconds left. Set this to zero to see only missing buffs. Alerts are visual.
The addon never uses an item, casts a spell or changes your target.
* Mark also accepts Gift of the Wild. Thorns accepts any rank.
* Food covers Well Fed. The icon represents the category. Food items are
  recognised through English Well Fed wording in their bag tooltips.
* A matching main-hand weightstone or sharpening stone is checked by weapon
  type. A temporary enchant with no readable ID is treated as covered.
* Empty supplies hide their own reminders by default. Quantities count
  level-appropriate items in your bags, excluding the bank.
* Strength and Agility cover grouped elixir ranks. The Elixirs tab also
  remembers other elixirs found in your bags. Click to enable individual
  effects or turn on automatic tracking for new ones. Effects that do not
  match the item's use spell can be missed. Disable those rows individually.
* After changing bags allow a couple of seconds out of combat to update.
  The game can restrict aura information. No private combat data is read.

PVP & DUO
Use /duohud party to hide or show each of up to four teammates by name.
Left-click the on-screen health card to target that player.
Use /duohud clicks to configure all-class dispel clicks (on by default).
Hover each card for the exact spell and mouse button. Separate fixed
shortcuts are listed at the top of this guide. Druid Shift + left-click
for Rejuvenation is optional and off by default. No modifier is required
for the dispel shortcuts. Each uses the clicked party unit.
Clicks do nothing in Move or Preview. Lock the layout before a pull.
New members and layout changes may have to wait until combat ends.
The coloured dot shows the class. CC replaces the affected card with a
red pulsing full-width warning, effect name and live countdown. The normal
card returns immediately after the CC ends. Enable the optional CC sound under /duohud clicks.
The sound is limited to once every two seconds. Poison and curse text can
appear alongside the control warning when the data is available.
These describe the effect. Your current form, level and resources determine
whether you can remove it. Outside combat, nearby allies can also show
missing Mark (or the relevant learned main class buff). Blank status does not prove that no effect is present.
Each computer runs independently. No sync messages or other installation
are needed. The pinned partner still controls the specific PvP alert.

A two-person party automatically uses your partner. In a larger non-raid
party, target the player and choose Use current target. Unpin to return to
automatic pairing. A pinned name takes priority until you unpin it.
Same and Split refer to both of you having attackable targets. The partner
strip also shows health. Target comparison can be unavailable in combat.
The warning watches targetable enemy players on visible nameplates and
your selected target. It reports who they are targeting, not necessarily
who they will attack. It cannot find hidden players. Leave enemy plates on.
Sound is optional and rate-limited. Cast shows the target's cast or channel
name when supplied by WoW. Cycle between Players, All enemies and Off with
the bottom button. It does not promise that a cast is interruptible.
Auto hides levelling info while targeting a hostile player, in a battleground,
or briefly after a targeting warning. PvP keeps the levelling strip hidden.
Level disables targeting warnings. Use the separate Cast control in any mode.
No chat, party data sync or tracking of names beyond a manually pinned buddy.

LEVELLING
Gold is energy, red is rage, blue is mana. Drag the bars in Move mode.
XP + kit selects the rate and ETA basis. Base subtracts English rested
bonus messages. If none arrive, it estimates half of the rested bar spent.
Actual counts all XP. Half divides all gains by two, including quests, for
a flat 2x rate only. Other XP buffs cannot reliably be separated. Reset
with /duohud xp, New session or Restart. XP rate includes breaks. The ETA starts after a minute
and is only an estimate. Rested is a percentage of your current level.
The bag warning counts normal bag slots. The strip hides while mounted, in
combat, in PvP mode, on a flight or dead. New session resets the XP counters.
The bottom Labels button toggles buff captions. Settings are per character.

QUICK COMMANDS
/duohud                   Options (also /duobuff)
/duohud party             Party frames and effect toggles
/duohud clicks            Targeting, Druid shortcuts, CC sound and hover hints
/duohud kit               XP, reagents and cooldowns
/duohud timers            Enemy icons and spell selection
/duohud resources         Curved bars, shield and thickness
/duohud crest auto|horde|alliance|none   Select faction emblem
/duohud shields           Absorb availability or on/off
/duohud shields reset     Restore only the shield position
/duohud reagents          Check carried supply counts
/duohud tools             Layout, tank, talent and review options
/duohud talents           Enable talent hints and print priorities
/duohud damage            Review your own damage outside combat
/duohud left              Left of the target plate
/duohud right             Right of the target plate
/duohud centre            Fixed point display
/duohud lift 8            Set vertical offset
/duohud test              Toggle preview
/duohud unlock            Move displays
/duohud lock              Finish moving
/duohud auto              Automatic mode
/duohud pvp               PvP mode
/duohud level             Levelling mode
/duohud xp                Start a new XP session
/duohud toggle food       Example individual toggle
/duohud debug             Show any recorded module errors
/duohud reset             Restore ALL defaults including the elixir list

This is a standalone update. The separate v1 ForeverAuras import has not
been updated. Tested with simulated Lua game events, not the live game.
