R43: this component is now part of Duo Auras. Use the bundle's README and START-HERE-R43 for current installation and combat behaviour. Earlier release notes below are historical.

R25: Brighter enemy headings, separate numeric countdowns and native thin
duration strips (where supported). Confirmed personal effects only.
 /duoauras enemy prediction on|off: optional conservative likely-lethal estimate
 based on readable health, absorbs and the actual periodic aura tooltip.
 No estimate is shown if the game hides the data; not a guarantee.
 /duoauras enemy flash 3 or off configures warning; /reload updates native colour.

DUO AURAS — ENEMY EFFECTS | 2.2.0-beta1 | WoW Forever 1.60.1 | /duoauras enemy

R23 LAYOUT FIX
The actual tracker uses the same saved anchor in test, move and live mode.
/duohud unlock moves it together with other HUD displays; /duohud lock
finishes. /duoauras enemy move works independently. Sample rows are shown only
in preview/move mode, never retained as live timers. Visible drag tabs
do not change the actual tracker position when locked.

NEW IN R16
The enemy name is now a small, outlined heading above its icons. Only
active markers occupy space. Long names stay on one line and may be
shortened on screen. The default width is 152 UI units, down from 362.
At most six icons fit on each line. Groups have a five-unit gap.
Teal borders indicate damage, gold control and purple other debuffs.
The default first icon stays clear of the shield. Saved custom anchors
are respected. Type /duoauras enemy reset to restore the default position.
Rows grow with real effects, not attempted casts. No long progress bars.
When the game exposes aura data, timers are individually verified and
near-expiry borders can turn orange. During restricted combat, Blizzard's
native aura widgets provide real duration text and personal filtering.
Native timing/tooltip visibility is controlled by the game; a protected
spell is not reconstructed or guessed.

Enable enemy nameplates (default V). The native pool tracks up to eight
living hostile enemies, with stable slots until a nameplate is lost or
the pool must admit a higher-priority target. The selected enemy uses
the target unit token in its existing slot. A target without a plate has
a separate fallback (only if the target is confirmed hostile and alive).
Friendly buffs such as Boosted Rest are never valid target-fallback
candidates. This is a fix for the reported untargeting issue.
 
Matching names get stable ID numbers when available. The crosshair
indicates your current target, gold pointer mouseover and purple
diamond focus. These can be shown together. Icons are non-clicking;
readable spell icons can show tooltips when the client permits mouse
motion without consuming clicks. Native tooltip behavior depends on
the actual client. The UI does not target or cast spells.

INSTALL
Close WoW. Replace Interface/AddOns/DuoDots with this folder.
Keep your WTF/SavedVariables folders. Your old main tracker position,
category switches and hidden effects are preserved. The three previous
section locations are retained in your saved data, but the new combined
ledger uses only the main tracker position. /duoauras enemy move allows a
single movable handle and /duoauras enemy reset restores the position.

COMMANDS
/duoauras enemy move                Move/lock combined tracker (run twice)
/duoauras enemy reset               Restore main tracker position
/duoauras enemy size 22             Set icon size (16-32); /reload to apply
/duoauras enemy rows 14             Max effects per category per enemy (1-40)
/duoauras enemy damage on/off       Damage effect visibility
/duoauras enemy control on/off      CC visibility
/duoauras enemy debuffs on/off      Other debuffs visibility
/duoauras enemy only                Toggle damage-only mode
/duoauras enemy hover on/off        Mouseover pointer
/duoauras enemy target on/off       Target marker
/duoauras enemy focus on/off        Focus marker
/duoauras enemy ids on/off          Enemy ID numbers
/duoauras enemy flash 3/off         Near-expiry border in readable mode
/duoauras enemy hide NAME           Hide a named effect
/duoauras enemy show NAME           Restore it
/duoauras enemy add NAME            Classify a personal effect as damage
/duoauras enemy off/on              Disable/enable
/duoauras enemy native off/on       Disable/enable protected native mode
/duoauras enemy debug               Version, native status, failures, source checks

The previous Classic/Clear style is superseded by the compact layout.
If the client refuses multi-group containers at login, /duoauras enemy debug
shows "Compact fallback". This compatibility mode uses the same small
headings and icons, but separates damage, control and other debuffs.
An enemy can therefore have one heading per active category. The hostile-target gate applies to
both renderers. No cast estimates are supported, even with older saved
settings. Client restrictions can hide real confirmed effects.

OFFLINE TESTS
Syntax checks and simulated nine-class tests covered source filtering,
same-name enemies, target swaps, non-hostile target, removing targets,
missed casts, category toggles, read/native fallback and slot stability.
Live WoW Forever testing is required for actual native layout and
tooltip behavior. Send /duoauras enemy debug if a timer or the layout fails.
