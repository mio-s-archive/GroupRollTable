# Group Roll Table

Group Roll Table shows who rolled Need, Greed, or Pass on group loot in WoW Forever. It opens automatically when a group loot roll starts.

**Compact** shows each item's icon, winner, and winning roll. Click **+** beside an item to see each player's choice and number. A gold highlight marks the winner's row when the roll finishes.

**Detailed** shows one item's full roll table at a time. Use **Clear finished rolls** to start fresh for the next dungeon, or enable automatic clearing on dungeon entry. Rolls still in progress stay in the list.

In either view, click **−** beside the close button to minimize the window to its title bar. Rolls on the current item continue while minimized. The next item that meets your minimum rarity restores the window by default. To keep it minimized until you click **+**, uncheck **Restore minimized table on new rolls** in `/rt options`. Escape dismisses the options panel and leaves the roll table on screen. Use **X** to close the table.

## Options

Click the dice on the minimap or type `/rt options`. Drag the dice to move it. You can hide the minimap button, turn automatic opening on or off, and adjust the roll table from 70% to 150% in 5% steps.

Enable **Show only the latest item** to follow a single roll through to its result. The next qualifying item replaces it. Choose a **Minimum item rarity** to filter both views and automatic opening. For example, with **Rare** selected, an Uncommon drop leaves the current item on screen.

## Install

In WowUp, select **WoW Forever**, choose **Install from URL**, and paste this GitHub repository's URL to get release updates.

For a manual install, download the ZIP ending in `-forever.zip` from the [latest release](https://github.com/mio-s-archive/GroupRollTable/releases/latest) and extract the `GroupRollTable` folder into `World of Warcraft/_forever_/Interface/AddOns/`.

## Try it

- `/rt` opens or closes the roll table.
- Login, UI reload, and `/rt version` show the loaded version in chat. If the WowUp **Addon Update Notifications** companion has listed a newer Group Roll Table release, the same line shows its version. WowUp includes pending manual updates in that list and skips add-ons with auto-update enabled.
- `/rt test` previews eight sample items. In Compact, watch the expanded hammer roll as players choose Need or Greed and the winner is highlighted. Run the command again to replay it.
- During the preview, use `/rt test next` to simulate the next drop and see the latest item change.
