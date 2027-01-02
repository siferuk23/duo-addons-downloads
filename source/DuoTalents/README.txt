DUO TALENTS   |   1.3.0-beta1   |   WoW Forever   |   /duotalents

Close WoW. Open the ZIP and copy the DuoTalents folder directly into
_forever_\Interface\AddOns\, replacing the old DuoTalents files.
You should have AddOns\DuoTalents\DuoTalents.toc.
Level PvP works without Forever Leveling BiS. For FLB-based PvE, Raid
and Dungeon, use current Forever Leveling BiS (v1.24.2 on 2027-01-02).

Open Talents. Pick your spec and activity. The third menu chooses how
the numbers above each icon are displayed.

  Point order     1–2 means spend your first two points here.
                  3–5 means spend the next three points here.
  Char. levels    Those same ranges become 10–11 and 12–14.
  Ranks           1/3 means one rank taken out of a goal of three.

The ranges stay the same as you spend points. A comma marks separate
visits. For example, 3,8–9 means point 3, then points 8 and 9. Longer
sequences show the first range with an ellipsis; hover the talent and
the guide's lower line displays the complete point/level list. There
is no "Split" label. Character levels use the normal level 10 first
point; legacy talents granting earlier access may shift your actual levels.

Grey shows completed goals, gold shows later goals and mint highlights
the guide's current suggestion. Earlier step means your existing build
skipped a point in the guide. Extra invested points outside this goal
are reported separately, so you won't see misleading 4/3 rank badges.
You can keep your build and read ahead; moving points may need a respec.
The highlight does not guarantee you have a spare point or qualify for
that talent. WoW checks the requirements when you spend a point.
Next only keeps the completed labels and one suggestion visible.

R38 TALENT REVIEW — 2 JANUARY 2027
Level PvP now uses original Duo world-PvP levelling recommendations rather
than reordering a level-60 FLB card. All nine classes, 29 existing build
choices, plus a separate Ambush (Sub) Rogue choice. Each route has a full
51-point schedule and was checked against all 467 talent definitions in
the current WoWSims Forever tree data. Ambush has distinct PvP and PvE
routes (31 total schedules including the additional PvE variant).
The aim is useful questing damage, sustain, survival, mobility, control
and key milestone abilities as they become available. Tanking/healing
choices are useful for duo/group play but may level more slowly solo.
These are curated recommendations, not verified simulation-optimal builds.

AMBUSH (SUB) — requires main-hand dagger
- Opportunity 5/5: normal levels 10-14.
- Improved Ambush 3/3: levels 15-17 (ready before learning Ambush at 18).
- Remorseless Attacks 2/2: levels 18-19.
- Premeditation: 22. Initiative 3/3: 23-25. Ghostly Strike: 27.
- Preparation: 32. Both variants also reach Death Mark and Cold Blood.
Level PvE prioritises questing damage and kill chains; Level PvP prioritises
stealth/control and escape. Normal Subtlety remains a separate control
build, so an existing Subtlety player's saved selection is not changed.
These routes deliberately take Cold Blood late (level 60) to keep
the core Subtlety levelling abilities available sooner.

Level PvE (other than Ambush) uses FLB's public level cards. Duo checks
the full point order and final rank totals against the current definition,
rank cap, tree-tier gate and prerequisite data. If an order cannot be
validated but the level-60 FLB goal can, rank goals only are shown.
Invalid cards do not receive misleading step numbers.
PvP 60 uses a legal current FLB PvP target when available; if none is
available, it clearly labels the rank-only endpoint of the Duo PvP route.
Ambush PvP 60 shows its Duo endpoint. Raid and Dungeon use validated
level-60 FLB goals; Dungeon suggests current utility among those goals.
For Ambush in Raid/Dungeon, the label refers to FLB Subtlety.
Existing saved mode/spec choices are preserved. New characters default
to PvE/Raid with FLB enabled, otherwise Level PvP/PvP 60.

All displayed goals are matched by live TraitDefinition ID, not only
talent name. Visible rank caps and available tree tiers/edges/conditions
are cross-checked. If the live tree contradicts the pinned data, the
guide withholds numbered badges instead of silently inventing steps.
Partial talent data is reported in /duotalents audit. This read-only guide
does not spend points or reset talents, and no live-client test is claimed.

Data: https://github.com/wowsims/forever (MIT; see WoWSims-LICENSE.txt)
Tree snapshot 42da3818032aaf12d4391e0f897b075db0ad0c19, 2 Jan 2027.
Full route audit and reproducible generator in tests/R38 of Duo's GitHub.
Review: official Forever class deep dives and December hotfixes,
current Talentsmith PvP/levelling guidance, Method and Icy Veins Rogue
levelling guides, and contemporary Forever talent reference pages. Our
route priorities are original; no other addon's build tables are copied.

Drag the bottom strip to move the guide. The position and choices are
saved for each character. X hides it. Use /duotalents to bring it back,
 /duotalents reset to centre it at the top or /duotalents off to hide it.
