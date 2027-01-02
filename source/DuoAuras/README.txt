DUO AURAS   |   1.0.0-beta1   |   WoW Forever

Independent personal buff reminders and enemy effect timers in ONE addon.
Works without Duo HUD, Duo Auction or Duo Talents.

- /duoauras personal settings: class/self buffs, personal consumable and
  weapon buff reminders, pet/stone reminders and early warning settings.
- /duoauras personal on/off: enable or disable this part independently.
- /duoauras personal early 0-300: cap the final-10% renewal warning
  (default cap 120 seconds; 0 disables early warnings).
- /duoauras enemy on/off, move, size, debug: compact enemy effects panel,
  damage/control/debuffs, target/hover indicators and confirmed effects.
- /duoauras status: combined or legacy tracker status.
- The old /duodots and /duosupplies commands are compatibility aliases.

R43: food (including Well Fed renewal) and rest-only personal reminders,
including bag-applied weapon coatings, are hidden during combat, and
reappear if still needed afterwards. Combat-usable class spells and
elixirs retain existing advisory/secure-modifier behaviour where
supported. R42 public aura update logic remains; private data stays
uncertain. Existing personal/party casting restrictions remain.

INSTALLATION / MIGRATION
Fresh installation: install DuoAuras only; do not install DuoDots or
DuoSupplies. If upgrading and want default settings, remove the two old
addon folders (not their SavedVariables) before installing.
To retain existing per-character settings, use the separate R43
migration bridge ZIP BEFORE logging in with the new pack. Merge the
two old-named bridge folders into the AddOns directory; they replace the
old .toc files with data-only stubs, NOT active trackers. Enable both
bridges and Duo Auras, log into each character, /reload or log out to
persist imported data, then remove the two old addon folders after all
characters are migrated. Already saved R43 settings take precedence.
Duo HUD, Duo Auction and Duo Talents keep their existing saved data.
Backing up the WTF directory first is recommended.
If the old live addon folders remain enabled instead of the bridge,
Duo Auras prevents duplicate displays and reports the active legacy
module; use the proper migration workflow to get the new features.
No live game verification claimed; tests use Lua mock client.

See Enemy/README.txt and Personal/README.txt for the individual systems
and their earlier release notes.
