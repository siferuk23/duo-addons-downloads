R43: this component is now part of Duo Auras. Use the bundle's README and START-HERE-R43 for current installation and combat behaviour. Earlier release notes below are historical.

NEW IN R42 (1.6.5-beta1)
Combat personal buff reminders now try exact learned and last-observed
aura spell IDs as well as names. Readable helpful UNIT_AURA updates can
confirm a buff even when indexed scanning is restricted. The event
triggers the next visual update without waiting for the regular poll.
A confirmed public cast of a supported self-only buff can dismiss a
stale missing advisory while aura access is blocked; this does NOT
invent coverage or an expiry, and confirmed absence can warn again.
Targeted or secret spell successes do not claim the player was buffed.
No change to R40 secure controls or R41 adaptive renewal thresholds.
Unknown/private data still cannot be confirmed. Mock tests passed;
live Forever verification is needed.

NEW IN R41 (1.6.4-beta1)
Adaptive early renewal warnings for maintained personal class buffs and
eligible food, elixirs, scrolls and temporary weapon enchants. Default:
the final 10% of the observed aura duration, capped at 120 seconds.
For a 5m buff this is 30s; 15m is 90s; 30m or longer is 120s.
An amber rim and countdown distinguish expiring from missing buffs.
Refresh clears the warning; it can appear without a new aura event.
Only actual Well Fed counts as food coverage, not the eating animation.
Existing choices, stock, pins, role and conflict rules still apply.
Weapon enchants use the longest observed remaining duration as a lower
bound; if applied before login the warning may be shorter. Unknown or
permanent aura durations do not generate speculative early warnings.
The same readable-timer logic runs in combat. R40 secure personal class
buff modifier clicks are unchanged; consumable reminders are advisory
in combat. /duoauras personal early 0-300 sets the maximum in seconds (0 off);
 /duoauras personal early on restores the default 120s cap.
No save reset. Mocked client tests passed; live confirmation needed.

NEW IN R40 (1.6.3-beta1)
Personal class buff clicks during combat. Hold the configured interaction
modifier (Alt by default) to reveal the pre-bound secure spell controls
at fixed reminder slots. Click the exact displayed spell to cast on
yourself. Missing/confirmed reminders remain visible without the modifier;
holding it briefly reveals all prepared class spells, with covered or
unconfirmed choices dimmed but still visible. Release the key and the
game hides the clickable controls. No permanent action bar or concealed
click targets. The gold rim identifies a missing buff on the click layer.
Includes class-specific Armour, Aspect, Inner Fire, Shield, Shout, Seal,
Blessing, Mark, Thorns and other existing maintained class spell families.
The user-selected spell or active eligible self-buff is preferred; without
a pin an ordinary single-target spell is preferred over a reagent-costing
group version. The exact spell and slot are fixed before combat; no
dynamic cast selection, inventory action, pet summon or weapon coating
is enabled in combat. If several variants exist, choose your preferred
one using the out-of-combat selection menu or the Spells settings.
The configured modifier must be Alt, Ctrl or Shift, distinct from the move
key. Direct/off modes and unavailable visibility drivers retain non-clickable
warnings in combat. Other consumable warnings remain advisory. Private
aura data may retain a question mark; clicking is always the player's
decision. Normal spell range, GCD, form, mana and reagents still apply.
Use /duoauras personal combat outside combat to list the prepared spell names
and report driver availability. No saved settings reset. Tested using a
mocked secure visibility driver; live WoW Forever verification is needed.

NEW IN R36 (1.6.2-beta1)
Non-clickable combat reminder mirror. Maintained class buffs update when aura data is readable; ? means last known missing or an inventory snapshot. Secure item/spell actions and menus remain outside combat only. Existing positions, filters, collapse and item preferences are unchanged.

DUO AURAS — PERSONAL BUFFS   |   1.6.5-beta1   |   WoW Forever   |   /duoauras personal

Short global and wand recovery timers no longer shade reminder icons.

QUICK HIDE / SHOW
Alt + left-click the small minus button above the reminder icons to
hide the entire reminder list. The button becomes a plus. Alt-click
it again to show the current missing reminders. This also works if
you chose a different interaction modifier for the individual icons.
Ordinary mouse presses pass through the toggle. Favourites, hidden
groups and item choices are preserved. The list starts expanded on
login or reload. Like the reminder icons, the toggle hides in combat.

QUICK BUFFS AND SCROLLS   /duoauras personal
Outside combat, hold Alt and left-click the first quick buff. After each
successful buff, click the same spot again. Wait for the game to update
and respect cooldowns. Each action needs a click. If several options
appear, choose one first. Release Alt after the last quick buff to close
the gap above other actions. Use your configured modifier if different.
The gap is for modifier mode. Direct clicking has no release guard.

Learn from use is on by default. In Suggested mode a matching new self
buff and consumption can add that scroll or elixir to your reminders,
even beyond the two automatic role picks. The same item must be in your
bags and the effect missing. Learning is per character and item rank.
Existing favourites, hidden groups, explicit exclusions and conflicting
buffs still apply. Selected only stays manual. To force a pick, open
Items, search its name and switch it on. Clear choices if an old favourite
blocks it. Alt + right-click a reminder to hide its group. Restore in
Groups. Clear learned items forgets learned choices without deleting
other settings. If the game hides item or aura data, select it manually.

PETS AND STONES   /duoauras personal
Out of combat, Alt + left-click Pet, then click a learned demon to
summon it and remember it on this character. With no live pet, the next
Alt + left-click summons your saved choice. With a live pet, it opens
the picker. Alt + right-click Pet to change your choice at any time out
of combat. Use your chosen interaction modifier if you changed Alt.
No action-bar keys are changed. Hide Pet under Groups or individual
summons under Spells. Normal shard, spell and cooldown rules apply.
Hunters get Call Pet when absent or Revive Pet for a visible dead pet.

Create Healthstone and Create Soulstone check your bags separately.
An active Soulstone hides Use Soulstone on yourself. You can still see
Create Soulstone if your bags are empty. An amber timer means wait.
Alt-click Use Soulstone to protect yourself. Use bags for an ally.
To check a missing reminder out of combat, type /duoauras personal stones.
If you trained the spells, /duoauras personal stones on re-enables stone
reminders and allows a level-based fallback for undetected ranks.
This cannot teach a spell. /duoauras personal stones auto ends the fallback.
To change individual reminders, open Spells and Groups in /duoauras personal.

ROGUE POISONS
Outside combat, hold Alt and click Main hand or Off hand. Pick a poison
and confirm the weapon if asked. For coated weapons hold Alt to reveal
Swap main hand and Swap off hand. Use your chosen key if you changed Alt.
Direct mode keeps the swap buttons visible. Display only disables swaps.
A star marks the last pick for that hand. Other eligible poisons remain
available. Use the mouse wheel for more than eight choices. Filters,
stock and level still apply. /duoauras personal poisons on enables all previously
seen poisons and both hands without changing your other filters.

BUFF REMINDERS   /duoauras personal
Real Well Fed is required to hide food reminders. Temporary Food and
Nutritious Food eating effects do not count. Eat at least ten seconds;
if interrupted, the reminder remains when suitable stock is available.
Open settings outside combat. Suggested filters food and ranks by role
and shows at most two automatic elixir or scroll groups. Click an item to
include or exclude it. Right-click any row in Items or Spells to hide it.
For auction stock use Selected only, then enable exactly the consumables
you intend to use. Class spells have their own Spells tab. Groups controls
entire categories. Choose All eligible if you want to see alternatives.

Circular reminders dim within the circular artwork, not a square.
A dimmed icon with amber numbers is on cooldown. The timer comes from
the game's own item or spell cooldown, including shared elixir timers.
The selection menu shows a countdown for each choice. Seconds are shown
below one minute, with minutes or hours for longer cooldowns. When a group
has alternatives, the side icon shows the pictured item; open its menu
to see whether another option is ready. Wait until the item is available.

Alt + left-click uses a single choice. If there are alternatives, pick
one in the menu. That choice is remembered on this character. For ordinary consumables, when it
runs out, the addon waits for a refill. Clear choices to change it.
Weapon coatings still ask you to confirm a choice for the indicated hand.
Alt + right-click a reminder to hide its whole group. Unhide groups
restores those groups. Reset filters also clears favourites and exclusions.
Shift + drag moves the reminders. Ordinary clicks pass through by default.
For role selection use /duoauras personal role caster, heal, tank, agility or melee.

Auto highlights a suggested item. Saved means you chose an option from
a menu. Refill means a remembered choice is out of stock. The list keeps
previously seen supplies. Choose a different item to replace a saved pick.
Demon Skin drops from the list once Demon Armor is learned. Active
armour suppresses the reminder. Matching buffs and known stronger ranks
can also suppress a reminder after the last bottle has been consumed.
If click and move use the same key, the choice menu stays available.
Direct mode may block camera input. Use different keys for quick use.

Temporary enchants count as coverage for each weapon. Choose the poison,
oil or stone for the indicated hand. If your client prompts for a weapon,
select that weapon. If macro actions are blocked, apply from the bags.

Learned spell groups include Mark and Thorns, Warrior shouts, Mage armour
and Intellect, Priest Fortitude, Spirit and Inner Fire, Hunter aspects,
Paladin blessings, Shaman shields and Warlock armour and stones.
A Healthstone reminder creates one. It never consumes one for healing.
Soulstone checks your own bags and aura only. A Soulstone choice targets
you. Apply it to a teammate from your bags. Choices still require the
correct form, reagents, cooldowns and permissions. Rogues get separate
main and off-hand reminders. These controls hide in combat.

 /duoauras personal role agility     Other roles are melee, tank, heal and caster
 /duoauras personal settings         Choose items and buff groups
 /duoauras personal restore          Restore Suggested and clear choices
 /duoauras personal unpin            Clear favourite choices
 /duoauras personal reset            Reset position
 /duoauras personal click alt        Hold Alt to interact (default)
 /duoauras personal click ctrl       Hold Ctrl to interact
 /duoauras personal click shift      Hold Shift to interact
 /duoauras personal click direct     Normal clickable icons
 /duoauras personal click off        Display only (movement separate)
 /duoauras personal move shift       Hold Shift to move (default)
 /duoauras personal move ctrl        Hold Ctrl instead
 /duoauras personal move alt         Hold Alt instead
 /duoauras personal move locked      Disable dragging
 /duoauras personal off              Disable reminders
 /duoauras personal on               Enable reminders

Duo HUD hands its reminders over to this addon. Disable Duo
Supplies on the character screen to restore the original reminder style.


Research: Forever spell data for Lesser Troll's Blood (3222) and Minor
Troll's Blood (3219), and Forever consumable stacking guidance:
https://www.wowhead.com/forever/spell=3222/lesser-trolls-blood-elixir
https://www.wowhead.com/forever/spell=3219/minor-trolls-blood-elixir
https://www.wowhead.com/forever/guide/consumables-elixirs-stacking-overview-guide
English text and readable player aura data are required. The live game
may reject or change an effect; this beta does not model every interaction.
