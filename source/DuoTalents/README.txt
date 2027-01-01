DUO TALENTS   |   1.2.1-beta1   |   WoW Forever   |   /duotalents

Close WoW. Open the ZIP and copy the DuoTalents folder directly into
_forever_\Interface\AddOns\, replacing the old DuoTalents files.
You should have AddOns\DuoTalents\DuoTalents.toc.
Enable Forever Leveling BiS with GetBuildCard (API 7 or newer).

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

Level PvE follows the order supplied by Forever Leveling BiS. The addon
compares consecutive level cards and uses the level 59 next-talent entry
for point 51 when supplied. If the guide only gives a final build, has
gaps or changes earlier ranks, the display falls back to rank totals.
The order shows the guide's plan. It cannot reconstruct the order you
actually spent your points before installing the addon.

Level PvP uses a complete adapted route toward the API 9 level-60
PvP card when the live tree can be matched. It reads rank caps, tier
requirements and incoming prerequisite edges, then allocates all 51
points once, prioritising early PvP utility and main-tree progression.
It is an independent recommendation, not an official PvP levelling order.
If metadata cannot establish a complete route, it switches to a clearly
labelled complete PvE levelling route (if available), or final goal ranks.
It never mixes point labels from one build with rank labels from another.
PvP 60, Raid and Dungeon intentionally show target ranks rather than
inventing a levelling sequence. Dungeon recommends available utility first.
This addon never spends points or resets talents. Actual talent-tree
validity must still be checked in the live game.

Drag the bottom strip to move the guide. The position and choices are
saved for each character. X hides it. Use /duotalents to bring it back,
 /duotalents reset to centre it at the top or /duotalents off to hide it.
