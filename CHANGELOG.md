# Group Roll Table changelog

## 0.9.2

- The character window now appears in front of the roll table when they overlap. This applies to Compact, Detailed, and the minimized title bar.

## 0.9.1

- **Escape keeps the roll table open.** Press Escape to dismiss the options panel while keeping Compact, Detailed, or the minimized title bar on screen. Click **X** to close the table.
- **New loot can restore a minimized table.** By default, the next item that meets your minimum rarity restores the table in your current view. If you minimize it during a roll, it stays collapsed while players roll on that item.
- To keep the table minimized across items, open `/rt options` and turn off **Window → Restore minimized table on new rolls**. This setting is separate from automatic opening when the table is closed.

To try it, run `/rt test` with **All rarities** selected, minimize the table, then run `/rt test next`.

## 0.9.0

- Added an options panel and a draggable dice button on the minimap. Click the dice or use `/rt options` to change settings.
- Added **Show only the latest item** and a colour-coded minimum rarity. The next qualifying drop replaces the current item, and Compact expands its player list.
- Added roll table scaling from 70% to 150% in 5% steps. The options panel also controls automatic opening, clearing finished rolls on dungeon entry, and minimap button visibility.

## 0.8.4

- Added a gold minus button to minimize either view to its title bar. Roll tracking continues while minimized. Click the plus to restore the window.

## 0.8.3

- The version message reports an available update when WowUp's in-game notification data lists a newer release.

## 0.8.2

- The addon prints its installed version in chat on login and UI reload.

## 0.8.1

- Added `/rt version` to check the loaded addon version in chat.

## 0.8.0

- First public release for WoW Forever. Compact shows item icons, winners, roll choices, and numbers. Detailed shows one item's rolls at a time and lets you clear finished rolls between dungeons.
- Added a simulated group roll preview at `/rt test`.
