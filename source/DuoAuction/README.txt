R43: Auction and supplies planning are in this same independent addon.
Its folder and SavedVariables names are unchanged. Personal aura/reminder
warnings are in Duo Auras; party and reactive alerts are in Duo HUD.
Gear scoring and budget algorithms are unchanged in this release.

DUO AUCTION & SUPPLIES   |   4.3.6-beta1   |   WoW Forever   |   /duoauction

Install DuoAuction in _forever_\Interface\AddOns with the .toc immediately
inside DuoAuction. Keep your WTF folder. Select the right spec and weapon
setup in Forever Leveling BiS, or import your own Pawn weights as below. Supplies works independently. Already
saved results can be viewed without it. Auctionator is optional.

CUSTOM WEIGHTS / PAWN (R37 BETA)
1. At https://www.wowsims.com/forever/ simulate your actual gear, spec and
   encounter; copy the Pawn scale export. You can also copy a custom scale
   from Pawn or write a Pawn v1 string with numbers you have calculated.
2. Open /duoauction pawn (or Tools > Gear scoring / Pawn).
3. Choose the matching spec and level. Choose the weight unit explicitly:
   per rating point for raw simulator weights, per 1% for converted
   percentage weights. Check the source: some Pawn scales use per 1%.
4. Paste the string and Import and use. Save up to 30 profiles per
   character; Prev/Next and Use selected profile switch between them.
   Matching name/spec/level replaces the saved profile. FLB remains
   selectable and is the default on existing/new installations.
5. Use Tools > Score shared to score the most recent full auction scan.
   If no gear scan is saved, Scan AH at an auctioneer. Saved scores are
   isolated by profile revision; old shopping/purchase scores cannot
   become virtual baselines for a different source.
   
   Imported weighting works without Pawn or FLB installed. It is a
   linear estimate, not a full gear sim. Unsupported non-zero weights
   are rejected rather than silently discarded. Current level must match
   for actual equipped-gear scoring. Build previews may use the saved
   scale for that level. No dynamic caps, proc/set effects, sockets,
   or full weapon-combination optimisation. English tooltips only.
   Standard static stat coverage; custom weapon restrictions and newer
   expansion stats are not supported. No built-in Duo-generated
   levelling weights are shipped yet; use FLB or a custom scale.
   Combat rating conversions use the Forever simulator's client-data table:
   https://github.com/wowsims/forever/blob/master/assets/db_inputs/basestats-forever/CombatRatings.txt
   Independent original parser/scoring integration; no Pawn code or
   other addon stat-weight table copied. Live-client verification needed.

MAGE SCORING IN R30
With a supported Forever Leveling BiS build and weights, Mage scores are
estimates using the same rules for worn and listed items. Healing-only
power gets zero credit. Shared power counts once. Matching school damage
and other weighted attributes still count. Older APIs without weights
retain external scoring. Existing snapshots keep their old scores until
you run Tools > Score shared or a new scan. No change to healer weights.

FIRST SCAN
At the auctioneer use Scan AH once and leave the AH open until scoring
finishes. Tools > Close after scan defaults to ON for each character
unless you previously switched it off. If the window stays open, close
it manually. Speak to the auctioneer again before comparing or buying.
No rescan is needed. If an occupied slot has no item link, Duo waits
up to five seconds before keeping prior scores. If prompted, use
Tools > Score shared to compare the saved listings once gear loads.
Live buys are paused after a new full scan until
you reopen the AH. Hovering any result shows the full WoW item tooltip with stats and Duo
score details. Type /duoauction tips to switch tooltips off if another addon
causes flicker.

Use /duoauction to browse anywhere. Use Tools > AH dock to place Duo alongside
the AH. The Duo Auction button at the top of the AH toggles the panel.
Drag the title area to reposition it. /duoauction resetpos restores position
when undocked. Use Tools > Save & reload twice to write settings and
results to disk. This reloads the whole game UI. Save a plan first.

GEAR
Choose a gear slot, name, minimum gain and per-item price. Empty level
uses the character's current level. Try 31-35 to plan ahead. Higher-level
gear needs a recent Forever Leveling BiS. Header clicks change the sort.
Upgrade cycles through relative gain, points and points per gold.
Equal displayed scores or savings put the lowest buyout first. The
current sort mode remains primary. The item count includes duplicates at scan time. Named suffixes stay
separate. A high slot score is not a promise of the same increase in DPS.

DEALS
Listings at least 20% below the median of three or more earlier Duo lows
can appear here. Tools > Auctionator history opts into Auctionator's
historical minimum prices where available. It skips the first sample,
uses up to 14 further samples and needs at least three positive prices.
This depends on Auctionator's internal key and price-history methods.
Simple keys may pool variants. Check the suffix before buying. If the
methods or history are missing, Duo uses its own data. These are asking
prices. Historical data never creates a live listing.

When enabled, Duo can pick up a completed full scan from another addon
while the AH is open. Use Tools > Recover if a snapshot is already in
the client. Neither sends another full scan request. Paged searches,
old Auctionator history and partial results cannot recreate a full scan.
Use Tools > Previous scan to swap saved results. Rescore updates the
comparison against your actual equipment. Score shared uses the latest
account snapshot for a character on the same realm and faction.
Log into each alt once to record its level and equipped gear. Click the
character name to choose a saved character. Build > Auto / main restores
normal scores. Use Build > class > spec to search a different build
without changing talents. The score level can be changed independently
of the required-level filter; the latter defaults to the chosen level.
The selector lists specs and builds exposed by the installed FLB API.
Changing builds reuses the saved full scan, even away from the AH.
Run a fresh scan only to refresh prices or if no full scan was saved.

A configured FLB line on your logged-in character that compares worn
gear uses FLB's exact item-score API. Other selections use estimates
from its public stat-weight API and recorded equipment; they do not
copy the weights. A different class without saved gear shows raw points,
not misleading percentage improvements. Select a saved alt first if
you want to compare its actual equipment. Gear availability is estimated
from standard class equipment limits, level and readable class restrictions.
Some proc, enchant, set, cap, weapon-speed and racial effects are not
modeled in estimates; check weapon proficiency, race, item stats and
requirements before buying. English tooltip data is used for some stats.
Virtual purchased-slot baselines are disabled in build mode. Unscored
shopping entries show -- rather than an unrelated percentage. Credit:
Forever Leveling BiS public API by thunder426.

BUDGET
Enter the total gold and Budget Level, then Best plan. Leave Level blank
for Auto (selected character/build level), enter 35 for up to level 35,
or 31-35 for that range only. All gear, Gear search and Deals all use
this independent Budget Level. The latter sources retain their other
filters. Future gear needs cached future-level scores (Recover or scan
if missing); the filter does not change the build’s scoring weights.
The planner maximises combined score gain.
It handles two-hand conflicts and paired rings and trinkets, excluding
two copies of the same base item from a pair. It cannot check every
unique-equipped group or enchant. Check the final equipment set.
If a plan costing up to 15% extra adds at least 15% more points and
reaches at least one point, Duo offers the cheapest qualifying preview
within your available gold. Click it to compare or go Back to budget.
Save plan adds the displayed rows to Shopping. Your budget never changes.

BUYING
Left-click an available row. Check the selected name, including its
suffix. Click Live price for a fresh search, then review the price and
click Buy once within 10 seconds. Buy spends real in-game gold.
The check uses the returned item batch. If the item, link, ownership,
price or client cannot be verified, use the normal AH search. A missing
match does not prove an item has sold. No queued or unattended buys.
For a manual buy, click the row, Ctrl+C, paste in the AH and use Buyout.
If the spinner stalls, check gold, win messages and mail before retrying.
Close and reopen the AH. Do not repeatedly click Buy.
If it persists, try one scan with only Duo Auction and Forever Leveling
BiS enabled. Next add Auctionator, then your disenchant tooltip addon.
Use an intended purchase only. Record which combination flickers.

Right-click pins or unpins. Alt-click marks bought. Confirmed wins and
bag checks hide matching Shopping entries. Use Shopping > Bought to
undo a mark with Alt-click. A bag or equipped match can still hide it.
Shift-right-click a bought single-slot item to compare as if equipped.
Repeat to clear. Rings, trinkets and paired weapons need actual equipment.
Once equipped, use Rescore. Manual marks use cached prices, not receipts.
A saved alt profile does not redirect purchases. Mail goes to the buyer.

Commands include /duoauction debug, /duoauction tips, /duoauction shared, /duoauction
recover, /duoauction rescore, /duoauction scan and /duoauction resetpos.


SUPPLIES (NEW BETA)
Open /duoauction supplies or click the fifth tab. Gear and supplies share a
single full scan. Old gear-only snapshots cannot provide supply prices;
use Tools > Recover at the AH if a full client snapshot is available,
or Scan AH once the cooldown allows. No additional scan is sent.
Use /duoauction while travelling to browse the latest saved supply scan.

1. Choose character or Build > class/spec. Auto role uses the selected
   spec (or class fallback); choose a role manually if needed.
2. Choose Levelling, Dungeons, Raids or PvP and a category.
3. Leave level blank for Auto, or enter 1-60 for a future level.
   Set session hours (0.25-8) and budget in gold. Enter or Refresh to apply.
4. Explore sorts estimated role usefulness per gold, effect or lot cost.
   Hover a row for the complete tooltip and actual stack breakdown.
5. Budget kit suggests compatible items costing no more than your budget.
   Save kit stores quantities; right-click rows to save/remove individually.
   Saved is separate from gear Shopping; refresh to account for current bags.
6. Click a row, Ctrl+C, then manually search the AH. Verify the full stack,
   quantities, requirements and current price. Fresh scan? Close and reopen
   the AH before buying, as with Gear. No automatic supply purchasing.

Why prices differ: Each From is the cheapest observed per-unit price
(rounded up to copper for display); Lot Cost is the cheapest combination
of actually observed whole stacks to cover the target quantity minus the
logged-in character's bag stock. Another character's bags are unknown.
Equal displayed role scores put the smallest whole-stack purchase cost
first, then the lowest unit price. Refresh repairs incomplete cached
item names, icons and links using loaded item information; it does not
request a new AH scan. If data is still loading, refresh again.
Cached prices are asking prices, not live availability or sale prices.
Saved rows may be unavailable or ineligible after changing filters/level.

Role scores are independent estimates, not FLB gear scores or a simulator.
Well Fed is prioritised for XP below 60 while levelling. The kit conservatively
avoids known overlapping stats and selects at most one food, flask, potion
reserve, temporary weapon buff and utility type. Potion/utility quantity is
a planning allowance of 3 per hour; durations use readable tooltips or
estimates. Deaths, raid-specific requirements, profession/weapon restrictions,
unparsed effects and current buffs are not fully modeled. Check tooltips.
Items with detected class/skill requirements are excluded from automatic kits.
Food without a verified buff is not presented as XP food; ordinary recovery
food may appear under Utility. English tooltips are required for scoring.
Only recognised items with readable effects and required levels are ranked.
A few item data entries may be unavailable until Refresh.

Enchant category includes recognised auctionable enhancements (e.g. armor
kits/scopes) and role guidance. Choose Enchant explicitly for a budget kit
of enhancements; ordinary consumable kits exclude them. It does not yet
price enchant services, components, apply/remove enchants, check all item
eligibility, or offer complete level-by-level enchant routes. Actual vendor,
crafted and service costs are not inferred from auction price history.
This beta has not yet been verified in the live Forever client.

In All supplies or Food, Best food combines a built-in shortlist with
scored listings regardless of the budget, favouring cheaper equal-effect
listings. Click to copy its name. The budget
calculation stays separate. A shared secondary crit bonus only scores
once. Matching primary buffs and their recognised alternatives compete.
Unpriced services need an enchanter quote.

References for food and stacking
https://rankedboost.com/world-of-warcraft/forever/buffs/food/
https://www.wowhead.com/forever/guide/consumables-elixirs-stacking-overview-guide
Research references (accessed 28 December 2026; some Wowhead guides cover
a newer 1.60.2 patch, so the actual client tooltip takes precedence):
https://www.wowhead.com/forever/guide/classes/druid/feral/dps-leveling-tips
https://www.wowhead.com/forever/guide/classes/druid/feral/enchants-consumables-pve-tank
https://www.wowhead.com/forever/guide/classes/rogue/combat/dps-leveling-tips
https://www.wowhead.com/forever/guide/classes/warrior/arms/enchants-consumables-pve-dps
https://www.wowhead.com/forever/guide/classes/mage/fire/enchants-consumables-pve-dps
The role heuristics and code are independently implemented; no guide or
third-party scoring dataset is bundled.
