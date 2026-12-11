# ForeverTools 1.15.0 (2026-12-11)

## New
- **Time left outline** (Combat → Spell marks): a "Warn before it runs out" mark shows the whole time the buff is on, as a rounded line and glow around the button that the game sweeps away clockwise, full when you cast it and empty when it ends. Gold (or the mark's own color), turning orange then red in the warning seconds. On or off for all marks, and for each mark in its settings.
- **Buffs on group frames** (Appearance → Buffs on group frames, off at first): your class buffs (paladin: your blessings) on each player's party and raid frame, with a time swipe. Corner, size, how many, X/Y position, hide the game's own icons. They stay up through a fight.
- **Roll results**: under the game's loot roll window, everyone's choice (Need, Greed, Disenchant, Pass) and their roll, in the window's own look. The X hides it for that item. Sample in System → Quests and loot rolls.
- **Food and items** page in Buff reminders: food, Sleeping bag and Tent (each with its own switch, look and text; `{min}` shows the minutes left), talent points, Elemental Attractor, reagents.
- **Sharpening stone and oil reminder** for every class but rogue and shaman, for each hand, while you have a stone or oil in your bags.
- **"Show in" for each buff reminder**: for example Righteous Fury only in dungeons.
- **Group reminders: keep in fights**: the group buff notice stays up in a fight (as it was when the fight began), and buffing someone in the fight takes them off it.
- **Honorable kills** on the game's PvP window (under Rank Points) and on PvP → PvP stats: total, today, world and battlegrounds.
- **Exorcism** glows (green) on undead and demons. Mobs are learned from nameplates, mouseover and your own Exorcism, Holy Wrath and Turn Undead casts, so it also works in dungeon fights. Every seal gets a "running out" warning.
- **Rename a macro** (the … menu on a macro row).
- **Trinket menu**: charges on trinkets that have them (bottom right), a place for each character and which way new buttons grow, and one box for two copies of the same trinket.
- **Eat & Drink macro** for every class (best food and drink in your bags).
- **Food and drink macros update** when you start eating something new.
- **Mailbox: Alt + click** a bag item to mail every stack of it.
- **Trade log**: the mouse wheel turns the pages.
- **RestedXP's route lines show on OpenMap's map.**
- **Support page**: https://krilar.no/support/ for help, questions and bug reports. Copy the link from System → General → Support page, the What's new window or `/ft support`.
- `/ft fooddebug`, `/ft markdebug` (also shows a target's creature type).

## Changes
- **Spell marks**: the Glow look is now a thin line with a soft glow, the size of the button's frame. A mark only comes or goes once its state has held for a moment (no flicker), and marks for a buff you just cast go at once. One-of-a-kind buffs (seals, auras, aspects, armors, shields, blessings) stand in for each other. Seals don't glow out of a fight when none is on; in a fight only the seal you used last does.
- **Buff reminders**: a notice waits 0.7 seconds before it shows, so empty buff lists around a fight don't flash "missing". Another blessing of yours (Kings) counts for the whole time it lasts. No reagent warning in a sleeping bag. XP food above your level is skipped. The group notice only counts players in range.
- **Enemy cooldowns**: Lightning Mastery is now 2 minutes (Blizzard hotfix, Dec 7).
- **Mouse-wheel casting** zooms the camera over your own character instead of casting (dispels skip you in a fight).
- **Soft reserves and the raid log** are for the Depression guild (Horde, CAMWOW EU4 Realm 4 PvP) only.
- **Search** finds over 200 more settings.
- Clearer and more natural wording in many places; long names and buttons fit (Marked players list, Bag order, Item counts, Alert stack preview).
- Dispel glow is gone: the game's own dispel highlight on party and raid frames does the same. Old profiles still import.
- Extra game options: Quest navigation is gone. The game no longer shows its quest marker (since early December), so the switch did nothing.

## Fixes
- Party frame skin made frame backgrounds white with class colors (priests).
- Tooltip titles were small after hovering a player.
- Spell IDs were missing on newer buff tooltips.
- Weapon swap macros picked the wrong weapon after swapping a two-hander and a one-hander with a shield.
- Seal of Command's hits restarted its mark; swapping seals kept the old one's glow.
- The Your buffs settings window was too short; notice texts were cut off.

# ForeverTools 1.14.0 (2026-12-04)

## New
- **Raid log** (raids): each raid logs itself: start and end, bosses, members, epic loot, and everyone's flask, elixirs, food, weapon oil and world buffs at ready checks and pull timers. Leaving after a wipe doesn't end it, and coming back within 30 minutes carries on. After the raid you're asked to reload (never by itself, never in a fight) so it uploads to the guild website. `/ft raids` shows the last 20, `/ft raid start|stop` by hand.
- **Round party and raid frames** (Skins → Unit frames → Party / Raid): rounded corners (small, medium, large), a solid border, a soft shadow and a darker background, like your skinned buffs. Your target gets a white ring, aggro a ring in the threat color.
- **Raid frames skin** (Skins → Unit frames → Raid): the same border and shadow as the party frames.
- **Trinket menu: any gear slot.** Pick which slots get a button (trinkets, weapons, rings, cloak...) and put them in your own order. "Hide empty slots" too.
- **Known by** (Bags → Item counts → Recipes: known by, off at first): recipes show a checkmark and the names of your characters who know it, on the tooltip's first line.
- **Hide keybind text** and **Hide macro names** on your action bars (System → Keybind tools).
- **Spell alerts fade in and out** (off at first), and a glow fades as a buff runs out.
- **Threat meter updates:** pick how often it updates, up to 10 times a second (more can lag).
- **Chat from earlier today:** a clock button on each chat window (and `/ft earlier`) opens the chat kept over a reload.
- **`/ft stealthdebug`** for bug reports.

## Changes
- **Spell alerts** know which buffs belong in a fight: Slice and Dice and the like only in combat, long buffs like Fortitude always. Your marks are moved over once.
- **Sap tracker:** left- or right-click closes the card until your next Sap.
- **Soft reserves:** the loot window line shows only in real raids (not UBRS and the like), and the roll buttons only for the loot master.
- **Herbs and minerals / GatherMate:** follows what each character knows: Mining on your miner, Herbalism on your herbalist.
- **Interrupt bar:** shows when someone else in your group has ForeverTools, also when they have no interrupt (like a low druid).
- **Copy chat** keeps the chat's colors.
- **Messages:** "Combat logging enabled/disabled", and the role message is shorter.
- **Flight timer:** Mount Hyjal times and a few more.

## Fixes
- Stealth alert for a druid in plain sight.
- The Sap card stayed after Sap ended in a fight.
- Spell alerts didn't come back after you clicked a buff off in a boss fight.
- Item IDs, counts and other tooltip lines were missing on items on your action bars.
- Reporting a player gave chat errors (the kept chat was put back in the chat window).
- The last bag slots acted up after opening and closing the quiver or reagent bag.

# ForeverTools 1.13.0 (2026-11-29)

## New
- **Alert stack** (On-screen info → Alert stack): the Targeted alert, Sap tracker and marked group player warnings gather in one group that grows up or down, with one place, size and look. Each one can keep its own place instead. Preview a card from its own page and the whole stack shows and moves.
- **Sap tracker** (PvP → Sap tracker, rogues, off at first): who you sapped and for how long, two at once with Quick Getaway, "Broke!" when it breaks and "Gone" when they leave. Can put a target marker on whom you Sap (Moon and Star at first, pick your own), shown in front of the name.
- **Marked group players** (PvP → Marked group players): right-click a party or raid member, portrait or chat name to mark them, with a reason. A warning card when a marked player joins your group, invites you or trades with you. Marks are shared with ForeverTools users in your group and guild, and you're reminded that notes are shared.
- **Share enemy marks** (PvP → Marked players, off at first): the enemy players you mark, with your reason and name, go to ForeverTools users in your guild and on your friends list. They get a purple alert with who marked them and why. Their marks come to you in their own "Shared with you" list. Kept 30 days.
- **PvP stats** (PvP → PvP stats): kills and deaths against every enemy player, totals and per class. Also in the Nearby enemies tooltip ("Kills and deaths" on its page).
- **Interrupt message:** choose when (alone, party, raid, battleground), which chat (group, party, raid, instance, say, yell, emote), only when your interrupt stops a cast, and `{kicked}` for the spell you stopped.
- **Elemental Attractor reminder** (Buff reminders → Your buffs, on): in a dungeon, "Use Elemental Attractor" while it's in your bags and its buff is missing.
- **Low amounts:** turn the reminder on or off for each reagent and poison.
- **`/ft keydebug`** and **`/ft kickdebug`** for bug reports.

## Changes
- **Stealth alerts** only for rogues and druids (Stealth, Vanish, Prowl) and Shadowmeld, with the spell and its icon as the title. Left-click targets them (not in a fight), right-click closes.
- **Alerts fade out** (enemy alert, Targeted alert, Sap tracker).
- **Battleground timer:** a text look like the game's own, placed right below the enter window.
- **Mailbox:** the To: name is selected when you open Send Mail and after sending, so the first letter of an alt replaces it.
- **LayerSwap hosting** is kept off (it now turns itself on after every swap too): "Keep LayerSwap hosting off" in System.
- **Flight timer:** more flight times added.

## Fixes
- Player tooltips lost their level after the game refreshed them.
- Nearby enemies: the tooltip shows the full name; a scrolled Seen before list no longer shifts.
- Smart interact key used Interact instead of RestedXP's quest item.
- Stealth alerts went off for guildies and other players of your own faction.
- Deadly Poison (and other poisons you had none of) showed the wrong icon in Low amounts.
- The combined cure macro used a poultice when you only had a poison.
- RXPGuides' vendor map pins could get stuck in the middle of the screen.
- Hidden quest objectives showed after a reload in a fight.
- Sap timer when the game hides how long Sap lasts.

# ForeverTools 1.12.0 (2026-11-25)

## Fixes
- **Search:** clicking Herbs and minerals, GatherMate in the map menu and other System settings closed the window with a Lua error (since 1.11.0). Every search result now opens its page.
- **Search** no longer lists Eat & Drink and the poison reminder for classes that don't have them.
- **Smart interact key** sometimes ignored RestedXP's quest item until the key was set again.

## Changes
- **Flight timer:** more flight times added.

# ForeverTools 1.11.0 (2026-11-25)

## New
- **Targeted alert** (PvP → Targeted alert, off at first): a small box when an enemy player near you has you as their target, with how many and who (class colors). Sound and a border flash once per player; "Warn again about the same player" sets how soon the same player warns again (30 seconds at first). Choose open world only or everywhere, color, size, background, and move it. Enemy nameplates must be on (V) to see players you haven't targeted yourself.
- **Grenade macro** (Macros → PvP): throws your grenade. One kind in your bags: that one. Several: you pick, with item stats on hover. None: pick one of the usual PvP grenades, and the macro works as soon as you carry it. Targeting circle, or straight at your mouse. `/ft grenade` changes it, and the macro follows your bags.
- **Herbs and minerals** (System → Minimap): switch the minimap between Find Herbs and Find Minerals every 2 seconds to 5 minutes while you travel, or keep one of them on, turned back on after you die or log in. Waits in fights, while casting or fishing and on flights.
- **GatherMate in the map menu** (System → Minimap, on when GatherMate is loaded): herbs, minerals, fishing and treasure in the world map's filter menu, each kind on or off, or single nodes (Copper Vein, Peacebloom…). Uses GatherMate's own settings.
- **Buff times** (Buffs → Buff times): minutes on long buffs ("2h 23m"), the exact time left in the buff tooltip, and seconds on your target's and focus's auras (on).
- **Cure disease and Cure poison+dis macros**, and when you get a cure item you're asked once: separate or combined macros, General or Character.
- **`/ft flighttimes`:** your recorded flight times in a copy box.

## Changes
- **Flight timer:** a flight's time is the sum of the hops the game flies, so routes WoW: Forever changed are right; past the expected time it shows "+m:ss"; Frequent Fliers get their faster times; recorded times are kept after game updates. More recorded times added.
- **Break free** moved to Macros → PvP.
- **Weapon swaps:** the question also comes when the new weapon is another kind (sword to dagger), and the choices show the item's stats on hover. Only weapons the macros put in the same hand are offered (a new thrown weapon never replaces the fishing pole).
- **Item counts** in every item tooltip: auction house, chat links, loot history, quest rewards and action bar macros.
- **Tooltip target line:** a group member being tanked shows with full name in class color, also in fights.
- **Grey on cooldown** also works in dungeons and fights.
- **Shorter combat logging message.**
- **Smoother with many players around** (Nearby enemies), lighter trinket menu and tooltips.

## Fixes
- **Characters missing from item counts and the gold list** after the Nov 20 game update, and a character's last name saved as its realm.
- **Nearby enemies:** clicking a player out of range targeted an old target or a random mob; now it says the player is out of range.
- **Cure macros** made the First Aid item instead of using it.
- **Blocked action** when changing maps with travel points on, and right-click on map points now zooms out.
- **The search highlight** stayed after closing the page.
- **Windows grew a little taller** each time a page opened.
- **"No SR"** showed in party chat outside raids.
- **A Lua error** hovering a mob fighting a group member in a dungeon.

# ForeverTools 1.10.0 (2026-11-21)

## New
- **Trade log** (System → Trade log, on): every trade you finish with another player is kept, with the time, who it was with, where, your character, and the items and gold each of you gave (enchants on the "Will not be traded" slot too). It never opens by itself: use the small Trade log button under the trade window, System → Trade log or `/ft trades`. Search names, items and places; hover a trade for every item, Shift-click to link the items in chat. Cancelled trades are not kept; the newest 500 trades on your account are.
- **Threat: Where** (Combat → Threat meter): show the meter and the threat % everywhere, or only in dungeons and raids, only dungeons or only raids.
- **Mailbox: remember the last name** (an icon in the To: box, off at first): the name you last sent mail to stays in the To: box after sending, and is filled in when you open the mailbox again, so several mails need the name typed once.
- **Cancel a trinket swap:** click the waiting trinket again in the trinket menu, or pick the one you wear in that slot. Works in a fight.

## Changes
- **Target of target in your group's class colors in dungeon fights:** the game hides who the target of target is in a fight; the bar now gets the class color from the game itself, so a mob on your tank shows the tank's color and a mob on you shows yours.
- **Flight timer:** the bar under the timer no longer shifts as the time counts down.
- **Trinket menu:** no hourglass on a waiting swap; the incoming trinket in the corner and the gold pulse show it.

## Fixes
- **Druid mana bar never showed** in 1.9.0, its switch sat alone at the top left of the screen, and the Game resource bars page overlapped for druids.
- **Combat logging didn't start by itself** in raids and dungeons.
- **"Script ran too long"** when the talents or another game window loaded with the Game windows skin on.
- **Trade window:** the other player's portrait ring and the title bar next to it stayed bronze with the Dialogs skin on.
- **Target of target color** kept the last unit's color when a mob switched targets in a fight.
- **`/ft colordebug`** gave a Lua error in a fight.

# ForeverTools 1.9.0 (2026-11-19)

## New
- **Combat logging** (System → Combat logging, off at first): logs your fights to the game's combat log file for Warcraft Logs, with the detailed (advanced) logging the uploader needs. Start it now, or let it start by itself in raids, and in dungeons too if you like. It stops when you leave, but only if ForeverTools started it.
- **Quiet login** (System → General, on): other addons' "loaded" and version lines are left out of chat when you log in or reload. Player and game chat always show. **Still show** picks addons whose lines you still want, and says how many lines each one had hidden. Chat itself is never touched (only the game's print, for 10 seconds), so whispers are safe.
- **LayerSwap hosting off at login** (System → Other addons, off at first): LayerSwap turns hosting on at every login; this turns it off again, quietly, through LayerSwap's own Host switch. Turning the setting on asks whether to turn hosting off right away. Turn it back on in LayerSwap any time.
- **Camera max zoom out** (Extra game options → Camera): scroll the camera further out, up to the game's limit.
- **Nearby enemies: right-click the title for options**, also in a fight: which list, keep for, players shown, title bar, show when empty, move, clear the log, all settings (opens after the fight).
- **All class macros fit:** "Add the missing" with more macros than your Character slots (a druid has 45+) lets you untick ones you don't want, delete old ones, and put the rest in General macros (shared by all your characters). Every step says where each macro goes.
- **Portraits in bag lists:** every character list in bags, the bank, the gold tooltip and Characters shows the character's portrait and full class-colored name. The bank's character menu now looks like the bag's.
- **Battleground icons:** the battleground timer shows the queued battleground's icon (Warsong Gulch, Arathi Basin, Alterac Valley, Eye of the Storm), else your faction's banner.
- **`/ft tipdebug`:** hover a player and a window opens with what the tooltip looked like before and after ForeverTools, ready to paste into a bug report.

## Changes
- **Fewer, clearer pages:** Poised, Stealth shadows and Death glow are one page (Screen effects), Auto release is on the Battlegrounds page, and the druid mana bar is on Game resource bars, each with big headed sections. Old links and search still find them.
- **Quiet while mounted:** buff and cooldown reminders wait while you are mounted or on a flight path.
- **Flight timer on new routes:** a route with no known time is estimated from the hops (marked ~), or counts up with "Recording time to …" instead of "--:--". "Request stop" shows "Stop requested, landing soon". More Forever flight times added (Rog'mar, Undercity–Kargath and more).
- **Cooldown reminder:** several abilities show one per row with their icon, and the notice grows to fit its text.
- **Nearby enemies keep up:** full names, last-seen time when a player leaves view, keep times from 15 seconds to 15 minutes (rows go grey after half), and skull-level players show as "level+".
- **Mail subject:** an attached item names the mail first; the gold amount is only used without items.
- **What's new** groups the small changes into one Adjustments card.

## Fixes
- **Friendly players' level missing in the tooltip** (reported on CurseForge): level, race and class are now built from the player, not from the game's line.
- **Sleeping bag counted as a town:** since Blizzard's hotfix of 2026-11-17 the Cozy Sleeping Bag makes you rest in its area. At a field camp ForeverTools no longer shows "Low on" reagent notices (no vendor there), and buff reminders set to "Open world" keep showing.
- **Greyed cooldown icons flashed in color** on hover (Hearthstone, Sprint); they stay grey now.
- **Cooldown notice text was cut off.**
- **Target of target color** could be wrong in a fight (green, or the last target's color).
- **Trinket menu** no longer has an outline or backing box.
- **Rare and enemy alerts:** right-click no longer opens ForeverTools settings; any click just dismisses the alert.
- **Search showed some settings twice** (LayerSwap); class-only settings only show for that class.

# ForeverTools 1.8.0 (2026-11-17)

## New
- **Stealth shadows** (Combat → Stealth shadows, rogues and druids, off at first): while you are in Stealth, Prowl or Shadowmeld, the edges of your screen sink into a dark shadow, so you always know you are hidden. Light, Medium or Strong; with Drifting shadows the edges slowly breathe in and out. Behind your whole interface, works in combat. Preview at the top of the page.
- **Travel points on the world map** (the map's filter menu, or System → Minimap → World map; off at first): boats, zeppelins, airships and the Deeprun Tram, each saying where it goes, including Forever's new routes (Stormwind Harbor, the Menethil–Southshore–Auberdine loop, Steamwheedle Port–Powderfuse Port, Zephras Isle). Dungeon and raid entrances with their level ranges, the new dungeons included. Flight masters on maps where the game doesn't show them. Only your own faction's.
- **Flight timer in your class color:** the timer and its bar use your class color by default. Text color: Class color or Your color. If you kept the old default color you are moved to class color; a color you picked stays.
- **More flight times:** WoW: Forever's own times added (Rog'mar and more), so more flights show a countdown on the first trip.

## Fixes
- **Talent point reminder never showed.** WoW: Forever's talents work like the newer trees, and the reminder asked the old way. It now asks like the game's own talent button and shows after a level up.
- **Section bars ran past the window** (Your buffs → Weapon poisons, the welcome window). Every section bar now stops where the rows end. A new check covers every page for every class.
- **Search now points at the right setting:** 27 results (Talent point reminder, Low-rank alerts, Food buff reminder...) opened the page without highlighting anything, some on the wrong page. Extra game options also switch to the right tab, and ready-made macros open the Generic page.
- **Extra game options: Lua error** when hovering the reset button of an on/off option (Steady camera).
- **Extra game options: distance defaults** (grass, terrain, horizon, weather...) now follow your graphics setting instead of the engine's numbers.

# ForeverTools 1.7.0 (2026-11-16)

## Changes
- **Alt bags in your bag's place again:** picking another character in your bags shows their bags where yours are, instead of in a window beside it. Your own bag stays open underneath (see-through), so using items is never blocked. Pick yourself, close the view or press B to get yours back.
- **Poison and weapon buff reminders show the weapon:** the weapon's icon is shown beside the reminder's own icon, so you see which hand it is. The poison reminder's own icon is the poison you last put on that weapon (while it is still equipped); until then the usual poison icon.
- **Move between General and Character macros** (Macros, the "..." button on a macro): moves a macro to the other tab, for example to free a Character slot. It stays on your action bars. If it is already in the other tab, you are asked whether to remove the copy instead.
- **Macro list shows the tab:** "Added · General", "Added · Character", or "General and Character" when you have it twice. Adding a class macro that is already in General says so instead of adding a copy. Trinket macros you wrote yourself (/use 13) count as added.
- **Cure bleed** (Macros → Generic): uses your best tourniquet (Woolen Tourniquet...) on the friend under your mouse, your friendly target, or you. Kept up to date as your bags change.
- **Bag-following macros read the reagent bag too:** Bandage, Cure macros, Eat & Drink and the reminders now also look in the reagent bag.
- **Trinket macros** (Macros → PvP, every class): Trinket 1 and Trinket 2 use your top and bottom trinket.
- **Rogue openers pick pockets:** the Ambush, Garrote, Cheap Shot and Sap macros (and the PvP Opener) use Pick Pocket first on the same target, in one press. Add them again (or Add all) to update macros you already have.
- **Talent point reminder** (Buff reminders → Your buffs → Leveling, off at first): a notice while you have talent points to spend. The Camping heading there is now Leveling.
- **Quest navigation** (Extra game options → Camera): turns on the game's hidden quest navigation (distance to your tracked quest on screen). Then click a quest in your quest tracker to navigate to it. Set again at login while on.
- **Poised glow** (Combat → Poised, rogues and druids, off at first): while Poised is up, your energy bar on the player frame gets running sparks and twinkling stars while you target an enemy (the bar itself stays as it is; an option shows it always), so you don't have to look at your buffs. Preview at the top of the page.
- **Search finds more:** every menu page, every Extra game option and the ready-made macros by name ("poised", "navigation", "bleed"...). Clear the search with the X in the box, Escape, a right-click on the box, or a click anywhere else in the window.
- **What's new: Try it.** New settings have a Try it button that turns them on right there; click again to turn them off. New macros have Show me.
- **Automatic role always picks one:** rogues, mages, warlocks and hunters get Damage right away, talents or not. Other classes without a clear talent tree yet get their usual role (priests Healer, the rest Damage). Also set after a login or reload while in a group with no role.

## Fixes
- **Macros: "Add to General" did nothing for class macros.** With a full Character tab (30 of 30), saying yes to "Add to General macros instead?" kept the macro out and asked again. Class and race macros now go to General when you say yes.
- **Spell IDs in a fight:** with Show tooltip IDs on, spell tooltips on your action bars and in your spellbook now show the ID in a fight too. The IDs are read out of a fight and kept; a macro's spell only shows when the tooltip names that spell.
- **XP food reminder sometimes missing:** your bags were read before the game had loaded your food's text, and the reminder then thought you had no XP food until your bags changed. It now reads them again a moment later.
- **Reagent bag icon in the bag opens it again.** A click on the small reagent bag icon in the bag's bottom bar now opens and closes the reagent bag (the game's own bag button does the work). Works in a fight too.
- **Chat page headings:** the section bars (Chat text, History, Links, Thanks) are as wide as the rows under them instead of running past them.

# ForeverTools 1.6.0 (2026-11-16)

## New
- **Guild kill-list** (PvP → Marked players): mark a whole guild and every member counts as marked: red alert when one shows up, first in red in the enemy list, and "Marked: <Guild>" on their tooltip. Mark your target's guild, write a guild's name, or right-click a player's portrait or their row in the enemy list. Guilds have a reason too, and are listed above your marked players.
- **Mark by name** (PvP → Marked players): write a player's name (Name, or Name Surname) to mark them, also when they are not around. A name without a surname matches every player with that name.
- **PvP macros** (Macros → PvP): a new list with the PvP macros your class needs: focus and mouseover crowd control (Polymorph, Fear, Blind, Roots...), interrupts on your focus, Sap the nearest player, stealth openers, stance-dancing Charge/Intercept/Pummel, Ice Block and Powershift. Each has a short explanation; add them like any other macro.
- **Cure macros** (Macros → Generic): **Cure poison** uses your best anti-venom, **Cure all** your best item against curses, diseases and magic (Purification Potion, Restorative Potion), **Break free** your best item against stuns and slows (Living Action, Free Action Potion). One key each instead of one per item; on the friend under your mouse, your friendly target, or you. Kept up to date as your bags change, like the Bandage macro. Items Forever adds are found by their "Use:" text.
- **Kill and death tracker** (PvP → Enemy alerts, off at first): counts your wins and losses against each enemy player, on all your characters. A kill counts when you or your group kill a player the enemy list has seen; a death is read from the game's death recap. Shown on the player's tooltip and their row in the enemy list ("Kills 2 · Deaths 1"), with totals on the PvP menu; `/ft kd` lists the players you met most.
- **Skip the banker's dialog** (Bags, off at first): some bankers ask what you want before opening the bank. This opens your bank right away. Hold Shift while clicking the banker to see the dialog; it never skips while the banker has a quest for you.

## Changes
- **Bandage macro on others:** it now bandages the friend under your mouse or your friendly target, and you otherwise. A Bandage macro you added before is updated by itself (unless you changed its text).
- **Enemy players are found more reliably** (enemy list, marked and stealth alerts): players already on screen after a login, reload or loading screen, a nameplate the game had not named yet, and players who showed up during a fight are no longer missed. Also seen now: your focus, who your group members and your target are targeting, and the game's soft target.
- **Marking a player in a fight** still marks at once; the reason is now asked when the fight ends. The same when a fight starts while the question is open (before, the player was not marked).
- **Marked player alert** goes away when a fight starts and doesn't come up during one (the enemy list still shows them in red). Stealth alerts are unchanged.
- **World refresh notice** ("World refresh in N minutes") can be moved: On-screen info → Move game windows, or drag it while Move elements is on.
- **Buff reminders as a list:** the self and group notices now show every missing buff on its own row (up to 6, then "+N more") instead of one line with "+2" behind it. Buff reminders → Look and position → Layout switches between List and One line.
- **Enemy list in a fight:** you can now switch between Enemies nearby, Seen before and Marked, and scroll, during a fight. The game doesn't let the click-to-target rows change then, so the switched list shows as plain rows (right-click still works); clicking to target comes back when you switch back or the fight ends.
- **Tent reminder** only shows when you have no rested XP at all (it showed for anything below 5% of a level).
- **Tent and sleeping bag reminders** no longer show in dungeons, raids, battlegrounds and arenas, or indoors, where they can't be used.
- **Interrupt bar says it needs other ForeverTools users** (its page, tooltip and tour): the game hides group members' interrupts from addons.
- **Enemies nearby: the row under your mouse keeps its player.** The list sorts by who was seen last, so a row could switch to another player just as you clicked it (you clicked one paladin and got another). While the mouse is on a row the order holds; new players show below, and it sorts again when the mouse leaves.
- **`/ft chatdebug`** shows whether the game's chat is still its own (and who touched it, if not). `/ft blocked` now says the date and version of each line, as the list is kept across reloads; `/ft blocked clear` empties it.
- **Whispers you send no longer get blocked.** "Hide other addons' login messages" is removed: hiding a line meant standing in for the chat window, and the game then treated its chat as ForeverTools' until /reload, so whispers you sent could be blocked. It did this for everyone at login, even with the switch off. The web link filter now only sits on chat while Clickable links is on.
- **Say your interrupts in chat** (Combat → Interrupt bar, off by default): when you use your interrupt, a message of your own goes to raid chat, else party (or party only, raid only, or Say in instances). `{spell}` and `{target}` fill in. Works with the bar off and without other ForeverTools users.
- **Interrupt bar: shamans' shocks.** Flame or Frost Shock puts Earth Shock on cooldown for the group too, and the cooldown sent is the real one (talents like Reverberation count).
- **Interrupt bar shows only what is known:** in a group it shows only when someone else there has ForeverTools too, with their exact interrupts (they share them also when their own bar is off); no more made-up rows for players without it (the game hides most of their casts in fights).
- **Interrupt bar sees group members' kicks in fights:** the game hides which spell a group member casts in a fight. When an enemy's cast breaks off at the moment a group member casts, that member's interrupt now starts its cooldown. A warrior with a shield gets Shield Bash, without one Pummel. `/ft interruptdebug` shows each match.

- **Diminishing returns: each row grows its own way,** and a row for your **target of target** (off by default). The old single Grow choice becomes each row's own.
- **Flight timer: progress bar.** A thin bar under the timer fills as the flight goes on, in the text color (on by default with the flight timer; switch on its page).
- **World refresh notice: progress bar and a stand-in to move.** Move game windows can add a bar to "World refresh in N minutes" that fills as the refresh nears (off by default). While you move windows or elements, the notice gets the same gold box as other elements to drag it by, and when no refresh is coming an example shows where it will appear. A moved notice stays put when other chat notices come and go.

## Fixes
- **When the game blocks something of ForeverTools,** it now says in chat what it was, and `/ft blocked` opens the last ten (with where in ForeverTools it happened) in a box to copy, so it can be fixed. `/ft interruptdebug` also opens its lines in a box to copy when its minute is over.
- **"ForeverTools has been blocked from an action" when using an item from your bags.** ForeverTools opened and closed bag windows itself (the reagent bag, the bag view of your other characters) and moved the reagent slots by writing into the game's own slots. Done by an addon, that makes the game block using items from the bags. It now never opens, closes or rearranges the game's bags or windows itself: the reagent bag's icon in the bag only shows whether it is open (open and close it with the reagent bag on your bag bar), the view of another character's bags opens next to your bag instead of replacing it, and moved windows go back by position only. A release check now fails if any of this comes back.
- **Cooldown reminder covered buff notices** ("Use Blade Flurry" on top of the poison list): it now sits under the lowest buff notice showing, and moves when that list grows or shrinks. `/ft poisondebug` also shows the shared list and each notice with its own look.
- **Reminder list showed a buff twice** (for example "Poison missing (main hand)" two times): when the list got shorter, rows from the longer list stayed on screen. They are now cleared.
- **Item counts: auction house buys go to "mail".** A buyout or a bought stack now counts as in your mail as soon as the purchase goes through, also when the game only reports it as finished. `/ft ahdebug` shows what the auction house reports.
- **Sleeping bag reminder** showed while you had Well-Rested (3 stacks): the buff is now also found by its name.
- **Item and spell IDs in a fight:** with Show tooltip IDs on, item tooltips now show the ID in a fight too (the game hides it there). It is read from the bag slot, action button or equipment slot, or from the IDs your bags and tooltips showed before the fight. Spell IDs too: from the action button, or the ID that spell showed before the fight (or your spellbook). `/ft itemdebug` shows how each one was looked for.
- **Reminders on a boss pull:** tent, sleeping bag, food and other reminders showed when a boss fight started, because the game hides your buffs from addons during one. They now pause for the whole boss fight, like in combat.
- **Close reminders in a fight:** the cooldown reminder ("Use ...") under the buff notice now closes with a click, also in a fight. Buff notices already did.
- **Reagent bag stays open:** with its row in the all-in-one bag, a reagent bag you opened stays open while you close and open your bags (B), until you close it yourself (its icon or the bag on your bag bar).
- **Reagent bag opens in a fight:** its icon in the bag's bottom bar now opens and closes it during a fight too (it said "Leave combat").
- **Reagent bag row greyed out and not clickable** after moving an item with the mouse (until the bag was reopened): clicking in the bag raised the bag's window over the reagent slots. The reagent slots now move into the bag's own window (into a holder that carries the reagent bag's number, so nothing is written into the game's slots and item use is never blocked) while their row is shown (before, they stayed in the reagent bag's hidden window, and after a click in the bag they were drawn faded and let clicks through). `/ft rowdebug` shows what the game does with the row.
- **Enemy list: clicking a player with a surname targeted your last target.** The click now targets "Name Surname", the way the game's own Target menu does. It uses the player's real name, also when a display setting shortens it.
- **Reagent bag row greyed out at the bank.** With the bank open, clicking an item in your bag put the bag's window in front of the reagent row: its slots went grey and could not be clicked. They now stay on top of the bag.
- **Guild names in player tooltips are back.** ForeverTools' tooltip layout hid the guild line for everyone, because the Guild part was saved as off. It is now on, like the game's own tooltip; turn it off in Appearance → Tooltip if you don't want it.

# ForeverTools 1.5.0 (2026-11-13)

## New
- **Reagent reminder** (Buff reminders → Your buffs → Reagents, off at first): in a city or inn, a notice when you are low on a reagent your spells need: Holy and Sacred Candles, Ankh, Runes of Teleportation and Portals, Arcane Powder, Light Feathers, seeds and berries, Symbols, Flash and Blinding Powder and more. It reads which reagents from your spells, so you only hear about the ones you use. Rogues are also reminded about the poisons they use. **Low amounts** sets when each one counts as low (0: never); for example under 3 Ankhs, under 5 runes, under 10 candles. Quiet with the Reagent Economy legacy talent (poisons still count). `/ft reagentdebug` shows what it reads.

- **Update macros** (Macro settings, Ask at first): when a better poison or mana gem is in your bags, ForeverTools asks "Instant Poison III is in your bags. Update 2 macros?" (Update, Not now, Always). Your own macros count too: the old name is swapped for the new one, whole names only. Asked once per new version.
- **New weapons and weapon swaps:** when you equip a weapon none of your swap macros uses in place of one they use, a window shows each group of macros with what they put in your main hand and off hand: for example Sinister Strike (sword in the main hand, dagger in the off hand) and Backstab and Ambush (the other way round). The new weapon is already put in wherever the old one was; change any hand, then Update macros. Asked once per weapon; never in a fight; `/ft weaponswap` opens it any time. Update macros can also be set to Automatically or Off.

- **Settings turn on what they need:** turning on a setting (or picking a choice other than Off) under a main switch that is off now turns that main switch on too, everywhere in ForeverTools: for example XP food or Stat food turns on Self reminders, Also sell white gear turns on Auto-sell, Also my group turns on Thank for buffs. Settings that needed another one are no longer locked while it's off; they stay greyed until you click them. Turning a setting off leaves the main switch as it is.
- **Skins:** changing a group's look (style, colors, transparency, shadow) while none of its parts is skinned turns them all on, so you see the change. If any part is on, your switches are left as they are. The bank keeps its own switch.
- **Quivers and soul bags on their own row** (Bags, off at first): in the all-in-one bag, a quiver, ammo pouch, soul bag or other bag for one kind of item gets its own row at the bottom, instead of being mixed in with your other slots. The bag's small icon in the bag's bottom bar hides or shows it; so does clicking that bag on your bag bar while your bag is open. Remembered per character. Works with Bag order. The reagent bag too: its slots sit in their own row instead of a separate window; its icon (or the bag on your bag bar) opens and closes it.
- **New character: Edit Mode layout.** If you have made Edit Mode layouts of your own, the new character window also asks which one this character uses (yours suggested, the one you use first; or Don't change). Without your own layouts nothing changes.
- **Characters list:** rulesets show their short name ("PvP" instead of "CAMWOW EU4 Realm 4 PvP").
- **Macros: your own macros to General.** New macro now asks General (all your characters), Character or My class, and remembers it. Any generic or own macro's ... menu has "Add to General macros" (or Character) for one click.
- **Macros: icons follow the text.** Your own macros show the icon of what they use (a trinket in slot 13, an item, a spell), and change at once when you swap gear, type or learn a spell.
- **Move elements moves game windows too.** While Move elements is on, open game windows (bags, character, spellbook...) can be dragged by their title bar as well. Nothing extra opens. Turns on Move game windows so they stay where you put them.
- **Tooltip: guild rank** (Tooltip → Extras, off at first): their guild rank right behind the guild name, a little smaller: "<Guild> Officer".
- **New generic macro: Focus.** One button: click to focus your target, click again to clear the focus.
- **Mailbox alt list:** a small arrow next to the "Only my alts" icon lists your characters on this realm and faction, with class icon, class colour and full name. Pick one to fill in the name. The To: box is now as wide as the Subject box, with both buttons just right of it, so full names fit; the postage moves up beside the close button.
- **Mailbox: gold amount as subject** (System → Loot, merchant and mail, off at first): sending only money to one of your alts fills in the subject with the amount ("12g 50s"). Only an empty subject is filled, never for C.O.D. or mail with items; type your own any time.

## Fixes
- **Bandage and Eat & Drink macros** also update while the game's macro window is open (they waited until it was closed), and the Macros page shows their current text.
- **Diminishing returns:** Blind and Confounding Flash were missing; they count as fears and disorients now.
- **Item counts: full character names** are now on for everyone (it was saved as off from before 1.4.0). You can still turn it off in Appearance → Item counts.
- **Item counts: mail to your alts** now counts when you write their full name ("Camping Enthusiast"), not only the first name.
- **Macro icons:** ForeverTools remembers the game's own icon for every spell your characters have seen (learned, coming later in the spellbook, or a talent) and uses it in the macro lists, also in other classes' lists. The Eat & Drink icon was missing. `/ft iconaudit` lists built-in icons that differ from the game's. Forever's new spells (Divine Grace, Contingency Plan, Seal of Fury, Shank, Call of the Elements and others) had a book icon; they, Holy Strike, Devouring Plague, Teleport: Dalaran, Curse of Weakness, Create Soulstone and Create Firestone now use Forever's own icons.
- **Make room** is only as wide as the add list when your Character tab is empty (no empty half).
- **Polymorph: Pig and Turtle** (learned from books) are only listed once you know them; "known" is only shown for spells you know.
- **Weapon swap icons** in the macro editor (Main hand / Off hand) show the chosen weapon instead of an empty slot.
- **Interrupt bar shows your whole group:** a mage's Counterspell, a warrior's Pummel, a rogue's Kick, a shaman's Earth Shock, a paladin's Hammer of Justice, a druid's Bash, and a warlock's Spell Lock (with a Felhunter out) show as soon as they join, even without ForeverTools. Before, they only showed after the game let you see them use it, which it often hides in fights. When someone uses another interrupt (a warrior's Shield Bash), that one replaces the guess.
- **Cooldowns after a loading screen:** leaving a dungeon, a spell on cooldown (Sprint, for example) could look ready on your bars for 10–15 seconds. For a short while after a loading screen, ForeverTools puts the missing cooldown on the button.
- **Interrupt bar:** no "Ready" text; a row only shows the seconds while it cools down.

# ForeverTools 1.4.0 (2026-11-11)

## New
- **Presets on the welcome screen** (first start, or `/ft setup`): "Would you like to use a preset?" Pick one and your screen changes as you click; hover a preset to see what it turns on.
  - **Dark, all set** (recommended): dark skins everywhere (thicker buff borders, no gryphons, dark minimap rings), class-colored health bars, buff reminders, dispel glow, item counts and gold in bags, rare alerts, totem range, flight timer, queue timer, FPS, roll window, chat history and quieter chat buttons, fast loot, auto repair, sell junk, hide error text, grouped minimap buttons and more.
  - **Dark, PvP**: the same, plus nearby enemies, stealth alerts, enemy marks, diminishing returns, enemy cooldowns and the trinket menu.
  - **Dark look only**, **Class colors**, or **No preset**.
  - Then start the tour (the preset's features show as already on) or **Skip the tour**. Either way ForeverTools tells you where to change things later: type /ft or click the ForeverTools button on the minimap.
  - Closing the window without choosing puts everything back. The practice run (`/ft start`) puts it back too when it ends.
  - Soft Shadow is still in Appearance → Skins and the profile templates.
- **Soft reserve rolls for the whole raid** (custom function for the guild website's lists):
  - **The list is shared:** when the loot master, raid leader or an assistant imports a list (/ft sr), everyone in the raid with ForeverTools gets it, and so does anyone who joins later. Raiders see reserves on tooltips, the loot window and in chat without importing or switching anything on, plus one chat line with what they reserved, so they can check it.
  - **Start a roll:** a new dice button next to the shout on the loot window. It sends a raid warning ("[Item] SR x2: A, B - roll now (20 sec)", or "No SR - /roll 100 main spec, /roll 99 off spec").
  - **Roll window for raiders** (on at first; /ft sr → "Roll windows from the loot master"): the item, who reserved it, a 20-second timer and live rolls, best first. Players who reserved the item get **Roll (SR)**; others see that only reservers roll. Items without reserves get **Main spec** (100), **Off spec** (99) and **Pass**. Main spec beats off spec. Rolls from players without the addon count too. Windows only open for rolls started by the group's loot master, leader or an assistant.
  - **Loot master:** **End rolls now**, then **Give to <name>**: the item goes to the winner by master loot, and the raid is told "[Item] goes to Name (91 SR)". A tie gives **Roll again (tie)**. Rolls from players who didn't reserve the item are greyed out. **Cancel** stops the roll.
  - **Live:** every window updates as rolls come in; the one in front is marked, and players who reserved the item but haven't rolled yet are listed in red for the loot master.
  - **Loot master fixes:** click a roll to give the item to that player, take the roll out (misroll), let them roll again, or count a roll the rules wouldn't count (late, wrong range, not reserved). A second roll by the same player is shown, but the first one counts. **+10 sec** adds time. **Give to…** picks anyone in the raid (the winner already has it, disenchant, bank). Raiders' windows follow these changes.
  - **Ties:** only the tied players roll again (10 sec).
  - **Two of the same item:** the warning says "(2 drop)", and after the first winner the window offers **Give next to <name>**.
  - **Given out:** /ft sr lists who got what in this raid.
  - **Works in a fight:** the roll window, Give to…, the roll menus and /ft sr stay open and usable in combat (trash pulls, a boss dying mid-fight).
  - **Demo mode:** /ft sr → **Try it (demo)** (or `/ft srdemo`) practises the rolls on your own, as **loot master** (demo loot with four items: misrolls, a second roll, a late roll, a tie, two copies) or as **raider** (a fake loot master starts a roll you reserved, one others reserved and an open roll). Fake raiders roll and pass; nothing is sent to the raid, no /roll is made and nothing is handed out. Closing the demo or its roll window ends it.
- **Class macros up to level 60:** about 130 abilities added (spell audit against the live Forever ability lists), among them Deadly, Mind-numbing and Wound Poison, Distract and Shank for rogues, all shaman totems, mage portals and teleports, and the paladin, priest, warlock, hunter, druid and warrior spells after level 20. New tracking spells are left out of "Add all class macros".
- **Poison macro icons** show the real poison icons.
- **ForeverTools logo in the game's macro window** (next to its close button): opens the ForeverTools macro editor.
- **Search points at the setting:** the page opens, scrolls to the setting and a gold frame pulses around it for a few seconds. Every setting on the System pages can now be found by its own name.
- **Clearer section headings:** a smooth, rounded gold bar with a gold accent, across the window on section pages.
- `/ft poisondebug`: what the game reports for each weapon, and what the poison notice is doing. Opens a box to copy.
- **Mailbox: only suggest my alts** (System → Loot, merchant and mail, off at first; on in the Dark presets): typing a name in the mailbox's To: box suggests only your own characters on this realm and faction (the game's list of your characters, plus the ones ForeverTools has seen you log in with), so a guildie never comes first. A small people icon at the end of the To: box (lit: only my alts, grey: everyone) suggests guildies and friends again when you need them; it remembers your choice.
- **Item locks** (System → Item locks, next to Always-sell marks, or `/ft lock`; off at first): hover an item in your bags and press your **lock key** (chosen like the mark key), or **Alt + right-click** it; again to unlock. A locked item is taken off a letter or out of the trade window, the delete question closes and the item goes back, and if it is sold to a merchant it is bought back at once. Auto-sell and always-sell marks never sell it (locking removes its sell mark). A padlock shows on the item and "Locked" in its tooltip; the page lists locked items to unlock. Locks are kept for the whole account.
- **Action bars on mouseover** (System → Keybind tools and action bars, off at first): choose bars that stay hidden until your mouse is over them. They show at once and hide right after the mouse leaves, and show while you drag a spell or item onto them, in Edit Mode, in quick keybind mode and, if you like, the whole fight. Hidden bars still work with their keys. A bar that is off in the game's own options is marked; one click turns it on.
- **Macro editor tidied:** the section bars (now **Options** and **Add more**) no longer overlap the buttons under them, the poison switch has more room, and the wording is plainer (**Auto-replace poison**, **Add another spell…**, **Extra lines…**, **Undo my edits**).
- **Nothing spills out of its box:** section bars sit snug around their words and line up with the rows under them, so they no longer cover a dropdown, a row or a note (mouse-wheel casting, spell binds, buff pages, macro editor). Pages with more settings than fit make their window taller instead of running past the bottom. Long names in the sidebar get a size smaller instead of running past the button, and the item count preview fits its names.
- **Item counts show full names** (first and last) by default. Your alts get theirs after one login; switch it off in Bags → Item counts → Full character names.
- **Macros keep up with versions that have their own names:** poisons (Instant Poison II, III…, from your bags) and mage mana gems (Conjure Mana Agate, Jade, Citrine, Ruby, from your spellbook). The macro uses the newest one you have, and the ones you added update by themselves (out of combat). In the macro editor, **Newest** can be switched to an earlier version to keep it. One macro per poison or gem, instead of one per version. A macro whose text you changed is left alone.

## Fixes
- **Less work in the background:** buff skins and buff reminders (with group buffs off) only listen to your own auras, dispel glow skips nameplates, and the buff reminder's safety check runs every 2 seconds instead of every second (buff changes still show at once).
- **Enemy cooldowns: Stormstrike is 8 seconds again** (Blizzard hotfix Nov 10).
- **Cyrillic, Korean and Chinese names no longer show as boxes** in tooltips with a custom name size, or with your own font (Fonts page). Your font is used for Latin letters; other alphabets keep the game's font.
- **Nearby enemies: clicking a name targets them more reliably** (the realm is written the way the game wants it, and names with a space are tried by first name too). Nobody found: your old target stays.
- **New version notice:** only a line in chat now, no pop-up on screen.
- **Reminders no longer come back after every fight** (most noticeable with the rogue poison reminder): a notice that had hidden itself or that you clicked away stays that way after a fight, a loading screen or a short moment the game doesn't report the buff. A buff lost during the fight, or missing again later, still gets a fresh notice. Buffs set to "Also remind in combat" still remind at the pull.
- **Target of target class color** is as bright as on the other frames (it came out pale).
- **Trinket menu:** its icons have the same thin outline as your trinket buttons. A swap waiting for the fight to end shows on the button (the incoming trinket in the corner, a clock and a gold pulse), in the menu (gold frame) and in the tooltip.
- **Nearby enemies, moving the list:** the move button turns into a check mark and the list is dimmed under a gold frame while you move it.
- **Blank reminder after logging in:** a notice with its own look (Bar, Icon and text, Text only) could show without any words when the font was still loading. It now gets room for its text and measures again a moment later.


# ForeverTools 1.3.0 (2026-11-09)

## New
- **Camp items reminder** (Buff reminders → Your buffs → Camping, off at first, only while leveling): a notice to use your **tent** (the Camp Tent, or another "... Tent" in your bags: rested experience worth 5% of a level) when you have less rested experience than that, no Boosted Rest on you and the tent is ready, and to use your **Cozy Sleeping Bag** when Well-Rested is gone or about to run out (Bag refresh: 5 or 10 minutes before, or when it's gone). Only when the item is in your bags and off cooldown, never in an inn or city, and not while you sit at a campfire (Camp Benefits).
- **Shorter tour** (`/ft setup`): one card per menu (Appearance, Buff reminders, Combat, PvP, On-screen info, System, Bags) with that menu's features as switches. Click one to turn it on and see it on your screen; click again to turn it off. Right-click opens its settings. Quick tour about 1 minute, Full tour about 3. A tour paused in an older version starts again at the first menu.
- **Extra game options** in four tabs (Graphics, Distance, Camera, Combat) and more settings: soft shadows, spell effects on the ground, blood and gore, far horizon, cloud detail, small things hidden in the distance, character detail distance, camera ignores small objects (and how big), steady camera, screenshot quality and format (JPG, PNG, TGA), damage numbers size, nameplate distance, nameplate stacking gap and nameplates behind walls. Only settings the game's own menu doesn't have; a setting this game version lacks is not listed.
- **Move elements in the game menu:** the game's own menu (Esc) has a **Move elements** button with the ForeverTools logo, above Macros (System → General: Move elements in the game menu, on at first).
- **Trinket menu, first time:** the buttons show with a "drag here" handle above them and **Lock in place** below, so you can put them where you want without Move elements. The buttons stay clickable meanwhile, also in a fight. A trinket menu you had placed before is left as it is.
- **Minimap: Rings on the minimap** and **Rings in the group** (On-screen info → Minimap): Gold or Dark for each, so buttons you keep on the minimap and buttons in the group can look different. Rings on the minimap is the same choice as Skins → Minimap → Addon rings.
- **Minimap button grouping: Keep on the minimap** (On-screen info → Minimap): pick buttons that stay on the minimap, outside the group (for example one you use a lot). Click one again to put it back in the group.
- **Macros, weapon swap per hand:** More lines... has a Main hand and an Off hand row. Each lists every weapon you carry, worn in either hand or in your bags; weapons that can't go in that hand are greyed with the reason (two-handers for the off hand, one-handers without dual wield), and an unbound weapon says equipping it binds it. Other gear (ranged, trinkets, rings...) has its own row.
- **Macros: Character tab full?** ForeverTools asks whether to add the macro to General macros instead (shared by all your characters). Adding all class macros asks once for every macro that didn't fit.

## Changed
- **Clicked-away reminders stay away:** a notice you click away stays quiet for 10 minutes (Buff reminders → Look and position → Clicked away: 5 or 10 minutes, 30 minutes, 1 hour, or until it changes). A notice whose text counts down or lists names (Well-Rested ends in 4 min, group buffs) no longer came straight back when its text changed.
- **Move elements shows only what you use:** the group buff notice only with group reminders on, the threat % only with the threat meter on.
- **Move elements: name tabs.** Each element's name sits on a small tab you can also drag it by, like the trinket menu's handle.
- **Move elements is pixel exact:** the box on an element while you move it is exactly as big as the element (no outline sticking out past it), a see-through gold fill with a thin line along its own edges, so lining things up by eye lines up their real edges.
- **Save buttons** look the same everywhere: green with a check mark. The macro editor's button says **Save to Character macros** (or **Save changes to your macro** when you already have it); the keybind snapshot Save and Skins' Save new use the same look.
- **Your buffs page** has more room between its sections and rows, and every section heading has an icon.
- **Section headings** across ForeverTools are easier to tell apart from the settings under them: gold, a size bigger, with the section's icon and a faint gold band. Extra game options' tabs have icons.
- **Search** shows the page icon on every result, and finds camp items (tent, sleeping bag), the food reminder, the game menu button and the minimap rings. Buff reminders' Preview also shows a camp notice.
- **Macro editor, adding a spell:** pick a spell in "Add a spell to the text..." and its /cast line goes in right away (no separate Add button).
- **Macro editor:** the buttons are grouped under "This macro" (rank, mouseover) and "Add to the text" (pick a learned spell + Add line, More lines...), with Add to macros at the bottom. Rogue poison macros show **Auto-confirm poison** right there, where mouseover would be (the same switch as in Macro settings).
- **Extra game options sliders** move smoothly: the game's setting is changed when you let go (or stop scrolling), not on every step of a drag.
- **Every ForeverTools question** (pop-ups such as "Add class macros?") has an X in the corner, like the windows; it answers Cancel.

## Fixed
- **Target of target class color:** a mob targeting you (or someone in your group) in a fight now shows that player's class color; the game hides who it is, so it is matched against you and your group. It is also matched when you are tanking your target, and the bar's own fill is kept white under the class color (it was tinted green there, which hid the color). `/ft colordebug` shows what the game tells about the target of target (in a fight it prints a line; type it again after the fight to copy it).
- **Dropdown lists** near the bottom of the screen open upwards instead of sliding over their own dropdown and the buttons around it.
- **Minimap buttons kept outside the group** keep the Skins ring look (dark rings); more kinds of button rings are found. `/ft ringdebug` lists every minimap button's art, for bug reports.
- **Show your target on the minimap:** the switch checks that the game took the change and says so.
- **Cut-off texts:** Auto-confirm poison, Buff reminders' "In combat" and the threat meter's "Resize" choice fit their buttons.
- **Show your target on the minimap:** the game's Target tracking is also found by its name. New `/ft trackdebug` lists the game's minimap tracking types, for bug reports.

# ForeverTools 1.2.0 (2026-11-09)

## New
- **Extra game options** (System → Extra game options): game settings Forever has but its settings menu doesn't show, the ones usually typed with `/console`: sharpening at full render scale and its strength, grass density and distance, weather, far terrain detail, scenery fade distance, the full-screen glow and the spell queue window. They are the game's own settings (saved by the game for this computer, not in your profile); each has a Game default button, and a setting this game version lacks is not listed.
- **New version notice** (System → General, on): ForeverTools copies in your guild and group tell each other their version with a hidden addon message (only the version number). When someone has a newer one, you get one line in chat (and once more at the next login, until you update).
- **Show your target on the minimap** (On-screen info → Minimap): turns the game's own "Target" minimap tracking on or off.
- **Macros:**
  - **Rogue poisons** use the game's way of applying them: cast the poison, left-click puts it on the main hand, right-click on the off hand. New in Macro settings, off at first: **Confirm poison replacing for you** adds `/click StaticPopup1Button1`, which clicks Yes when the game asks to replace a poison already on the weapon.
  - **Ranged attack** (Generic): one button for Throw, Shoot Bow, Shoot Gun, Shoot Crossbow and wands, using the one for the weapon you have equipped.
  - **More lines** is clearer: "Stop casting first" and "Start attacking" say when they are on, Trinket 1 and 2 have their own buttons and every other gear slot is in one list. Stop casting and item uses go before the spell, start attack after it.
  - **Weapon swaps:** the list for a hand also shows the weapon in your other hand, so a dual wielder can swap hands; one-handers are only offered for the off hand if you can dual wield. A warning when both hands name the same item.
- **Interrupt bar:** a new "In instances" choice under Show (dungeons, raids, battlegrounds and arenas).
- **Diminishing returns:** Grow: away from the frame (as before), right, left, up or down.
- **Fonts for other addons:** Expressway (when you put it in Media/Fonts), the bundled fonts and your own font files are handed to LibSharedMedia, so addons that pick fonts from it (ForeverAuras and others) list them too.

## Changed
- **No lag spike when a fight ends:** an action, stance or totem change during a fight no longer redoes every skin afterwards (only that part), and the work that waits for the end of a fight (skins, fonts, chat, minimap buttons, mouse-wheel casting, reminders, dispel glow, loot rolls, totems, unit colors) now runs one piece per frame instead of all in the same frame. Mouse-wheel casting, chat and minimap buttons only redo after a fight if something changed in it.
- **Buff reminders, a look of its own:** set your own text for a buff's notice (for example "Poison MH!") and pick its font from any font in Fonts.
- **Buff reminders:** a left or right click hides a notice and keeps those buffs quiet for 10 minutes. No notices in cities and inns by default (turn it back on under Show in). Right-click no longer opens the settings.
- **Thank for buffs:** only buffs of 5 minutes or longer are thanked, so Renew, Power Word: Shield, paladin auras and other short spells no longer are. Players are also thanked while you are in a group.
- **Mark player:** the player is marked when you press OK (the reason is optional); Cancel leaves them unmarked.
- **Stealth alerts:** a stealthed player stays one alert while their nameplate comes and goes, and the "drops from view" guess is switched off (it also fired when someone just walked out of sight; it can be turned on again).
- **Move elements:** only the elements you use are listed and moved.
- **Trinket menu:** with only one trinket, one button, also while moving (the mover box now sits exactly on the buttons, with one name tag).
- **Opening ForeverTools** after more than 3 minutes starts at the main menu instead of the last page.
- **Skins:** rare and elite dragons on the target frame now darken with the frame (Darken rares / Darken elites, on by default).

## Fixed
- **Class colors:** the target of target gets its class color (the game locks that bar's color, so it is now checked while it shows; `/ft colordebug` prints what the target and target-of-target bars are based on), keeps it in a fight, offline players keep their class color instead of turning grey or green, and mobs in the tooltip's "Targeted by" line are no longer colored like a class.
- **Move loot rolls** stays on when you close the settings to drag the sample (right-click it or click the switch again to lock), and the chosen place is kept: the game's own frame manager no longer moves the rolls back.
- **Buff reminders:** a notice with its own look is as wide as its text (text only cut longer messages short), and while a buff's look panel is open the notice shows that buff, not the next missing one.
- **Food buff reminder:** a tent (or anything that is not food) in your bags no longer counts as XP food.
- **Grey on cooldown** (Fonts → Cooldowns): after a loading screen (leaving a dungeon) the action bars are looked at again for a few seconds, so spells on cooldown turn grey without pointing at them.
- **Item counts:** items bought out on the auction house count as mail straight away.
- **Dropdowns** open in front of the macro editor and other panels.
- **Soft reserves** is labelled as a custom function for the guild website: its lists are ForeverTools strings (FTSR1), not softres.it exports.

# ForeverTools 1.1.0 (2026-11-03)

## New
- **Soft reserves** (System → Loot and merchant → Soft reserves, or `/ft sr`): make the soft reserves on the guild website, copy the ForeverTools string and paste it in. Then:
  - **The list:** the raid, its time and how many have reserved ("18/20 have reserved"). At the top, in red, who has not reserved yet. Then one line per player in their class color with the items they reserved (icon and name). Items more than one player reserved show ×2, ×3. Players who are not in your group are grey, and people in your group without a sign-up are listed at the bottom.
  - **The loot window:** under each item, who reserved it ("SR ×2: Name, Name"), or "No SR" for rare and epic items nobody reserved.
  - **Raid and party chat:** when someone links a reserved item, a line under it (only you see it) says who reserved it.
  - **Item tooltips:** "SR: Name, Name" on reserved items.
  - **Announce:** the shout button on the loot window, or clicking an item in the list, says who reserved it: in raid warning if you lead or assist, otherwise in raid chat.
  - A new import for the same raid replaces the old one; other raids are kept (choose one at the top). Raids older than 30 days are forgotten. The lists stay on your account and are never part of a profile export. Players are matched to your raid by first name.
  - `/ft srdebug` for bug reports.

## Fixed
- **WoW: Forever changes of 3 November:** the Will of the Forsaken and Escape Artist reminders work again (the game now hides what kind of loss of control you have, so it is read from your debuffs), the bag skin's "hide slot art" also hides the new grey bag in empty slots, Totemic Call moves your totem circles to where you stand, the proc roots Entrapment, Improved Wing Clip and Counterattack count as roots for diminishing returns, enemy cooldowns use the new times (all traps 30 s, Stormstrike 6 s, Lightning Mastery added), and spells removed from the game are gone from the macro templates (Salvation, Frost Blast, Lava Burst; "Add all class macros" adds Revoke again). Primal Bite and Shank start auto attack, and Ferocious Bite has 6 ranks.

# ForeverTools 1.0.1 (2026-11-01)

## Changed
- **Smoother in crowds:** Nearby enemies and Stealth alerts do much less work when many players are around (starting zones on launch day, cities, battlegrounds). A burst of sightings redraws the list once, and aura changes that can't be a stealth buff are skipped straight away.
- **Item counts:** the count for the character you play is kept while you point at an item, and counted again as soon as your bags, gear, bank or mail change.
- **Fonts:** changing target during a fight now only redoes the unit frame text after the fight, not every font, so there is no small hitch when a fight ends.
- **Saved settings are written once** instead of twice: a smaller settings file and faster loading.
- **Keep chat after reload:** other characters' chat from an earlier day is dropped (it was cleared at their next login anyway), so it is no longer saved and loaded for nothing.
- **Diminishing returns** keeps nothing for players without a tracked debuff, so long sessions use less memory.
- Less memory used by the threat meter and when a fight starts.

# ForeverTools 1.0.0 (2026-10-23)

## New
- **Enemy cooldowns** (PvP → Enemy cooldowns): when an enemy player uses a big cooldown (PvP trinket, racials, Blind, Vanish, Ice Block, Divine Shield, Psychic Scream, Hammer of Justice, Death Coil and more), it shows with the time left. A movable bar with a group per enemy (class colors, newest first, a limit on enemies): grow down, up, right or left (a column per enemy), or right or left in one line to save height; the name beside, above, below or on the icons, or icons only; the name grows with the icon size; name and timer text sizes of their own. Icons on your target frame are a separate switch (off at first), and can be dragged while previewing. Seen from the casts the game shows you (target, focus, mouseover, nameplates, arena enemies); times are the usual ones. Everywhere, or PvP only (battlegrounds, arenas and duels). More spells: potions and Free Action, Evocation, Last Stand, Holy Shock, Rebirth, Stormstrike, traps (shared cooldown) and more. `/ft enemycd` for bug reports.
- **Preview, the same everywhere:** every page with something on screen has one Preview switch at the top, next to the page's main switch. It shows the element with examples and lets you drag it; click again to lock. It replaces the separate Move and Preview buttons (Rare alerts, Cooldown reminders, Buff reminders, Threat meter, Interrupt bar, Diminishing returns, Enemy alerts, Nearby enemies, Trinket menu, Battleground timer, FPS counter, Leveling stats, Flight timer, Tooltip). Pages no longer start a preview by themselves.
- **Skins → Notices & meters:** dark looks for the buff and cooldown notices and the rare alert, the interrupt and enemy cooldown bars, and the game's damage meter together with the threat meter (only header and background art; bars and numbers keep their colors). Turning a skin part on (or changing its look) shows what it skins for a few seconds. Also the header buttons of both meters.
- **Threat meter:** looks like the damage meter: its class icons, its bars (size and fill copied from the damage meter on screen), numbered rows and the same spacing. Dropped next to the damage meter, it snaps flush against it (side by side or stacked) and takes its height; both outlines flash gold while a drop would snap. Resizing beside it snaps to exactly its height, with the same flash; hold Shift for any height (or to drop it anywhere without snapping). With the Meters skin, its background is as solid as the damage meter's.
- **Unit frame skin:** a darker tone, like the cast bars.
- **Stance / totem skin:** also the totem bar's Call of the elements and Totemic recall buttons.
- **Cast bar skin:** only the outline darkens now (a dark tone, not black); the bar and the spell name plate keep the game's colors.
- **Short key text** (System → Keybind tools, off by default): the keys on your action buttons in a short form: S1 for Shift-1, C6 for Ctrl-6, M5 for mouse button 5, SM5 for Shift + mouse button 5, WU/WD for the mouse wheel. The key text can also be slid left, right, up or down a point at a time for a perfect fit.
- **Targeted by** (Appearance → Tooltip → Extras, on at first): unit tooltips get a line with who has that unit targeted: you, your party or raid, and enemies with a nameplate on screen. Hover yourself to see who targets you. In a fight the game sometimes hides who targets what; those are left out.
- **Mouse-wheel dispels in a fight** (Keybinds → Mouse-wheel casting): the game hides debuffs from the wheel during a fight, so a dispel can't check for something to remove there. A new choice says what it does in a fight: **Cast on anyone** (as before) or **Camera** (the wheel zooms over friends; hostile spells still cast). Out of a fight a dispel still only casts when there is something to remove.
- **Item counts include mail:** items you mail to one of your other characters are counted on them ("mail" in the tooltip) until they open their mailbox; then what is really in it counts. Your own counts are read from your bags as they are now, so every item counts at once, stacked or not. Auctions you win count as mail straight away too.
- **Keep chat after reload** (Appearance → Chat → History, off by default): today's chat comes back after a /reload or logging in again, up to 250 lines per chat window, per character. From the next day it starts fresh; the combat log is not kept.
- **Manage characters in the bag list:** the bag portrait menu → Characters → "Manage characters..." opens the list with a remove button per character. Characters show their full name (first and last), so two with the same first name are easy to tell apart.

## Changed
- **Salvation** (Forever renamed Blessing of Salvation; it is no longer a blessing): its own row in Buff reminders, under Group buffs, with its own group notice ("Salvation missing"); Mass Salvation counts for it. Choices saved under the old name move over by themselves. The macro template is renamed too.
- **Macro templates:** Frost Blast (mage) and Lava Burst (shaman) added; Sense Undead removed (gone from Forever). "Add all class macros" also skips Revoke and Aquatic Form (Sense Undead stays skipped).
- **Tiger's Fury** (removed from Forever druids) is gone from cooldown reminders and the Burst spell bind.
- **Nearby enemies** shows at most 8 players (was up to 20), so the list stays small.
- **New character window:** with a profile already saved, a small window on the right side of the screen: pick a profile or start a new one.
- The addon list no longer says "for WoW: Forever" after the name.
- Bag bar skin (action bar style): the keyring gets its own narrow frame, so its art no longer shows outside the frame.
- Tour start: "Every menu, step by step".

## Fixed
- **Marking a player** no longer shows "Marked player nearby" for that same player right away; the alert comes the next time they show up.
- **Hide other addons' login messages** also hides their "Welcome to …" and "Thanks for using …" greetings (the game's own welcome stays).
- **Text stays in its box:** names on choice rows are kept to one line (cut short if needed), and the slider labels on the Skins page have their own space left of the slider ("Bar slots: Action bars", "Slot transparency").
- **"Cast by" on buffs:** your own buffs say "You"; other players are named in their class color; when the game doesn't say who (an item someone used on you, someone out of range) the line is left out instead of saying "You".
- **Profile import kept Chat and System at defaults** when the profile had Keep chat after reload or a key text nudge (settings new in 1.0.0). They import now, and a single odd value in Chat, System or Unit frames is left out on its own instead of the whole part.
- **"Make room" for macros** opens above the macro window instead of mixing with it.
- **Profiles load completely:** if one part fails while a profile loads, the rest still loads (the error is reported) instead of stopping halfway.
- **Importing and exporting is lighter:** profile strings are read and written faster (exactly the same strings as before; every older string still imports), and the paste box no longer grows thousands of pixels tall.
- **Gold list and item counts in older-style bags and tooltips:** also hooked where the game keeps the money frame by name and has no tooltip data system. `/ft countdebug` shows why they would not appear.
- **Pop-ups take the Dialog windows skin** (destroy an item, confirm a sale and the like).
- **Stealth alerts show the spell's picture** (Stealth, Prowl, Shadowmeld ...) instead of the class icon, on the alert and in Nearby enemies, so a night elf warrior in Shadowmeld is easy to tell from a rogue. The "dropped from view" guess is only for rogues and druids.
- **Nearby enemies can be folded in a fight:** the - / + button folds the list to its title bar (and opens it) in combat too, and it is always there, also when the list is empty. Clicking a name targets that player.
- **Nearby enemies:** someone in view counts up (5s, 6s ...) from when they came into view, instead of always saying "now".
- **Dragging items no longer stutters** with the Bags skin on: picking up an item redrew every skin (about 0.2 s each time); now only the bag bar is redone. `/ft lag` records 20 seconds and shows what took the time, for bug reports about stutter.
- **Bank skin:** the bank's bag slot buttons keep their own fill and get a dark grey outline, so they still look like buttons.
- **Game windows skin:** every window the game opens as a panel is skinned (Forever's Social window, group finder and others), also when first opened later. The tabs on their side (social, group finder, character panel) get a dark outline too; their icons keep their look.
- **Threat meter:** stays below game windows (like the damage meter), and stays away in PvP: in battlegrounds and arenas, and while your target is a player (duels, world PvP).
- **ForeverTools windows stay on top:** previews and move tags no longer show through the settings window.
- `/ft skindebug` and `/ft bagdebug` show their report in a copy window instead of the chat.
- **Macro guide:** the examples are text boxes now: click to select (or mark part), Ctrl+C to copy; it says when it is copied. The Make a macro and Copy buttons are gone.
- **My own macros:** the count in the list no longer counts removed macros, and updates right away.
- **Skins → Minimap & menus:** gold (the game's) or dark rings, chosen separately for addon buttons (ForeverTools' and others', also in the group) and the grouped buttons' gear. All gold unless you pick Dark.
- **/reload in a fight:** skins, fonts, unit colors and minimap buttons came back only after the fight. Now they are put on right away.
- **Move elements:** a window minimized from its title bar stayed collapsed after Done.
- **Macro text:** the up and down arrows move between lines.
- **Cooldown reminders while leveling:** kills are counted from your experience, so the quiet "Ready" nudge after about 8 kills shows again. A racial or trinket used just before a fight counts as on cooldown, so it is never suggested then.
- **Narrower Appearance pages:** Fonts, Game resource bars, Skins, Chat, Tooltip and Item counts take less room. The font list opens beside the window, so the preview stays in view while you pick.
- **Enemy list:** right-click a player in Nearby enemies, Seen before or Marked to mark them (with a reason), change the reason or remove the mark. Seen before keeps today's players only.
- **Tooltip page:** the Preview switch no longer covers the Extras heading.
- **Diminishing returns:** a Lua error with some debuff updates (the game hides parts of them in fights) is fixed. "Where you dragged it" is now called "Custom". `/ft dr` shows a fuller report in a copy window.
- **Stealth alerts:** also for someone you duel from your own faction (they still don't count as an enemy in your lists). New: "Stealthed enemy spotted" when someone in Stealth or Prowl comes close enough for you to see.
- **Group role:** says in chat what it did when you join a group (role set, Feral asks in the dungeon, or why it couldn't). Entering a dungeon already grouped with no role picked also sets it (or asks, for Feral), once per visit.
- **Group buff reminder:** names who is missing the buff (two on the bar, everyone when you hover it).
- **Seen before / Nearby enemies:** players from your own faction (a duel) are no longer counted as enemies.

# ForeverTools 0.90.0 (2026-10-18)

## New: PvP and combat
- **Interrupt bar** (Combat → Interrupt bar): your group's interrupts with their cooldowns, ready ones first. Group members with ForeverTools share theirs exactly. Show in a group, in fights or always; grow up or down; a limit on rows so a battleground never fills the screen; its own font. Preview shows made-up players while you set it up.
- **Trinket menu** (PvP → Trinket menu): two buttons for your trinket slots, usable in combat, with cooldowns. Hover them to see every trinket you carry; click one to put it on (in a fight the swap waits until it ends). Optional: only show on mouseover, hide while you have no trinkets.
- **Diminishing returns** (PvP → Diminishing returns): an icon per kind of crowd control (stuns, fears, roots, silences…) next to your target, focus and, if you like, your own frame; each row on its own side of its frame or dragged anywhere, with timer size and place. Yellow: the next one lasts half; orange: a quarter; red: immune. The swipe counts down to the reset (18.5 s). Tracked from the debuffs you can see and your and your pet's casts (unseen casts are a guess, shown slightly faded); uses the game's own DR data instead when the game sends it. `/ft dr` shows what the game sends.
- **Auto release** (PvP → Auto release): releases your spirit in battlegrounds, but waits when you can come back yourself (soulstone, Reincarnation).
- **Buff reminders in combat for all buffs:** Your buffs → "Also in combat: All buffs" reminds about every self buff during a fight, not only the ones you pick.
- **Wait for rage, mana or energy:** a buff reminder only shows once you can cast the buff.
- **Text only look for buff notices:** besides Bar, Icon and text, and Icon only, a buff's own notice can now be just its words (the gear on a buff → Look).

## New: windows and looks
- **Move game windows** (On-screen info → Move game windows): drag the character panel, spellbook, quest log, map, calendar, social, vendor, bank and other game windows by their title bar; they open there again. "Drag them any time" lets you skip the move mode. Windows Edit Mode can place are left to Edit Mode. Also `/ft moveall`.
- **Game windows skin** (Skins → Windows): character panel, spellbook and talents, quest log, social, guild, group finder, collections and more get a dark frame; their pictures stay.
- **Calendar skin**, **Dialog windows skin** (NPC chat, quests, vendor, mail, trainer, flight map, loot, trade, pop-ups, with optional dark parchment) and **Tooltips skin**.
- **Skins for pets and class bars:** pet frame, party pets, pet cast bar, combo points and other class bars.
- **Skins page in groups:** each group has a switch per part and one shared look.
- **Nine bundled fonts** (Inter, Roboto Condensed, Barlow Condensed, Oswald, Rajdhani, Teko, Fira Sans Condensed, Noto Sans, PT Sans Narrow), plus the game's own fonts this client has.
- **Updated for the new game art:** unit frames, bag bar (two styles, also the reagent bag and keyring), minimap buttons and zone box, main action bar border.

## New: other
- **Macro guide** (Macros → Macro guide): about 50 kinds of macro explained with an example each; Make a macro adds one to My own macros.
- **Game resource bars** (Appearance): order the parts of the game's personal resource display and pick the text on each bar, with a preview in your own bar colors.
- **Chat copy:** a copy button on each chat window, with timestamps (off, hours and minutes, or with seconds).
- **Error messages:** hide the red error text, always or only in a fight.
- **Thank for buffs:** a /thank to whoever buffs you, at most once a minute, never in a fight or dungeon.
- **Quiet login** (hide other addons' login messages) and **no notices while you can't play** (flight path, vehicle, cinematic).
- ForeverTools in the minimap's **addon list**.

## Changed: menus
- **Less to read:** texts and tooltips are shorter everywhere.
- **Clear sections:** pages with several things to set split them under small headings (for example Look, Position, Sound).
- **Right-click any on-screen element** (interrupt bar, battleground timer, FPS counter, leveling stats, flight timer, DR icons…) to open its settings; left clicks still go through to the world.
- **Move elements** only unlocks what you have switched on.
- **Simpler settings:** every on/off setting is a switch; settings with a few options open a list with the value shown; actions look like buttons. Explanations are in the tooltips.
- **Greyed out while off:** settings under a page's main switch are greyed while it is off.
- **See it while you change it:** changing a setting on a page whose element is hidden shows that element for a few seconds.
- **Pages open where the menu was:** move the menu aside and every page opens on the same spot.
- **Back** returns to the page you came from after following a link.
- **Preview is a switch** everywhere (Battleground timer, Rare alerts, Enemy alerts, Nearby enemies, Cooldown reminders, Buff reminders, Interrupt bar): the example stays until you switch it off or close the page. Every example says "preview".
- **Fonts show the element:** editing the threat meter's or the interrupt bar's font shows the meter or bar on screen while you edit.
- **Narrower pages** where there is little to set (Dispel glow, Druid mana bar, Unit frames); the group's list on the left stays where it is.
- **Trinket menu** says plainly when the buttons wait for a trinket.
- **Grouped minimap buttons:** the gear sits in the game's round minimap ring now, and goes dark with Skins > Minimap like the other buttons.
- Quest objectives is now "Quest tracker at login" (Game's default, Collapsed, Open, Always hidden); "Revert to default position" for loot rolls.
- Shaman and druid pages only show on that class. Every page has its own icon. Characters are grouped by ruleset.

## Fixed
- The target's health bar sometimes stayed green with class colors on.
- Dispel glow after a reload or when someone joins mid-fight.
- Skins sliders that would not drag.
- Nearby enemies: picking an anchor no longer moves the list; one window in a fight.
- Text cut off on several pages; profile rows now list every character in their tooltip.
- **Get ready for launch:** until the beta ends, a window once a day reminds you to export your ForeverTools settings and your Edit Mode layout, each one click away (also `/ft launch`). After you close the settings export, the window comes back once for the layout step.
- **Imports never fail on one bad part:** a string from an earlier version imports everything it can; a part that can't be read keeps its defaults and is named after the import. Long strings (all keybinds and action bars) import too.
- **Tour:** new stops for the interrupt bar, trinket menu, auto release, error messages, moving game windows and thanks; one simple counter; Keep it and Start tour stand out; the start screen points returning players to Import profile.
- Buff notices never sit on top of each other: one with its own look moves just below the others.
- **Macros you made yourself count as added:** a macro that casts the same spell (any name, text, rank or conditions, General or Character) shows as added, and Add the missing never adds a second one.
- Lists: no item looks like a button any more ("Open on login", "Morpheus"), and an open list closes when you click elsewhere or switch pages.
- Faster: fewer checks per second for buff reminders, the threat meter, the flight timer and the dispel glow.

# ForeverTools 0.80.0 (2026-10-10)

## New: Bags (main menu → Bags)
- **Gold of all your characters:** hover the gold in your bag to see every character's gold on this ruleset and a total. Each character needs one login.
- **Bank anywhere:** right-click the bag's portrait to look at your bank, laid out like the game's, as it was at your last banker visit.
- **Other characters' bags:** the bag's portrait menu → Characters shows an alt's bags in place of yours. Press B or pick yourself to go back.
- **Item counts** (Appearance → Item counts): item tooltips show how many you have on each character, in bags and bank, and in the guild bank. Inside the tooltip or in a small box above or below; optionally only while Shift is held.
- **Bag order** (Bags → Bag order): put the backpack's first slot in any corner, for example back at the top left like before the October 8 game update. Also where new loot goes and which way Clean Up packs. Game's own leaves your bag untouched.
- **Extra buttons on the bag** (off by default): Bank and a character picker beside the sort button.
- **Bank skin:** Skins → Bank gives the bank the Bag menu's look. Apply to all leaves it alone.

## New: PvP (all off by default)
- **Stealth alert:** a warning with the class icon, name and spell when an enemy player near you goes into stealth, with an edge flash and a sound.
- **Marked players:** mark an enemy (right-click their portrait, `/ft mark`, or the page) and give a reason. When they show up again on any of your characters you get a red alert with the reason, and their tooltip says why you marked them.
- **Nearby enemies:** a small list of enemy players seen in the last 30 seconds, marked ones first. Click a name to target them. Click the title to switch to Seen before (a log of players you met) and Marked. Anchor it to a screen edge, collapse it, show 1–20 players. It works in combat: players first seen in a fight show under the list.

## New
- **Guided tour** (`/ft setup`): instead of the old setup, a tour that shows each feature on your own screen. Pick a look, then Quick (about 3 min) or Full (about 5–10 min). Keep or skip each one, pause and resume later. `/ft start` is a practice run that puts every setting back afterwards.
- **Macros window rebuilt:** pages for My class, My race, Generic, My own macros, Other classes, Hidden and Settings. Every macro shows whether it is in your macros, with Add and a "..." menu; click a macro to open it right there. "+ Add the N missing" adds the rest at once. The window opens to the right of the game's macro window.
- **Eat & Drink** (Macros → My class, mages): one button that eats your conjured food when you are hurt and drinks your conjured water when your mana is low, the best you can use. Out of water or food, it conjures more. Bought and buff food are never used. It keeps working if you rename it.
- **Food reminders split:** **XP food** and **Stat food** are separate switches. Each only reminds while you carry that kind of food.
- **Buff reminders and Profiles** are groups with a sidebar like the rest of the menu. Profiles lists every profile with Use and a "..." menu (copy, rename, export, delete), and earlier versions each have a Restore button.

## Changed
- **No flash when you switch pages** inside a group.
- **Elements may overlap again;** the one you clicked or dragged last is on top.
- **Grouped minimap buttons** open in combat.
- Teleport and Portal spells are no longer in the macro lists.

## Fixed
- The Bandage macro (and Eat & Drink) kept the link when renamed, also with a blank name.
- Buff reminder switches sometimes needed two clicks.
- The character list stayed open after Escape in the bank view.
- Buff reminder text could be blank on the first login of the day.
- The bag's search box got narrower each time a bag setting changed.

# ForeverTools 0.70.0 (2026-10-07)

## New: easier to find your way
- **Sections on the left of every page.** Open Appearance, Combat, PvP, Keybinds, On-screen info or System and that group's pages are listed in a sidebar, each with its current state. One click switches, and the window keeps its size and place.
- **ForeverTools reopens the page you last used**, also after a fight closed it. **Back** and `/ft home` go to the main menu. After a reload or login it starts at the main menu again.
- **The main menu is grouped by what things do:**
  - **Appearance:** Fonts, Unit frames, Dispel glow, Druid mana bar, Skins, Chat, Tooltip.
  - **Combat:** Threat meter, Rare alerts, Totems, Group role, Death glow.
  - **PvP** (new): Battleground timer.
  - **Keybinds:** Keybind tools (Quick keybind, Backups), Spell binds, Mouse-wheel casting, Smart interact key.
  - **On-screen info** (new): FPS counter, Leveling stats, Flight timer, Minimap, Quests and loot rolls, Move elements.
  - **System:** General (now with Show Lua errors and Copy bug report), Loot and merchant, Always-sell marks.

## New
- **Battleground timer** (PvP, off by default): when a queue pops, a bar counts down the time you have left to enter, from green to red. It sits in the middle of the screen, keeps clear of the game's enter window, can be moved, and never takes mouse clicks while you play.
- **Bandage macro** (Macros → Generic → Bandage): stops your attack and bandages you with the best bandage in your bags. It lists the bandages you carry, best first, and is rewritten when your bags change (out of combat). A Bandage macro you edited yourself is left alone.
- **Poison reminder for rogues** (Buff reminders → Your buffs → Weapon poisons): a notice when a weapon has no poison on it, for each hand. Off until you turn it on, and quiet until your rogue can use poisons.
- **Start templates:** a new character can start from **Darkmode**, **Class Colors** or **Soft Shadow**: that look on every skin area, and nothing else turned on.
- **Edit Mode layout** (Export profile → Edit Mode layout, or `/ft editmode`): the game keeps your Edit Mode layout, so a profile string never contains it. Paste your Edit Mode string here to keep it on your account; you are then asked whether to use it in the game now. If the game does not let an addon do that, you are told and can import it in Edit Mode instead.
- **Edit Mode reminder on the last days of the beta** (October 18 to 21): once a day a small window asks you to export your Edit Mode layout, because it does not carry over to the live game. `/ft editmode remind` shows it now.
- **New-character question:** next to New profile and Use selected there are now **Import ForeverTools profile** and **Import Edit Mode profile**. It also appears before you have any saved profile, and greets the character by name. `/ft newchar` shows it again.
- **Show key when interface is hidden** (System → General, off by default): when you hide the interface, a small line says which key brings it back. It fades after a few seconds and stays out of screenshots.
- **Grouped minimap buttons:** the menu fades in and closes by itself a few seconds after your mouse leaves it. New switch: Horizontal or Vertical.
- **Commands:** `/ft setup` (first-time setup), `/ft whatsnew` and `/ft pvp`.

## Fixed
- **Smart interact key did not interact** while RestedXP showed a quest item or target button. It now interacts first when there is someone to talk to or loot, then uses the quest item, then RestedXP's target. The page shows what the key is set to right now.
- **Buff reminders: Frost Armor was missing for mages.** Every class's list was checked, and these are now offered once you have learned them:
  - **Mage:** Frost Armor, Molten Armor, Dampen Magic, Amplify Magic.
  - **Hunter:** Aspect of the Monkey, Wild, Beast, Viper and Dragonhawk, and Trueshot Aura.
  - **Priest:** Divine Spirit, Prayer of Spirit, Shadowform, Touch of Weakness, Shadowguard.
  - **Warlock:** Fel Armor, Soul Link. **Warrior:** Commanding Shout. **Druid:** Omen of Clarity.
  - None is watched until you pick it. Buffs that replace each other count for each other: any armor, any of those aspects, either shield, either shout.
- **Buff reminders said "Assign buffs for: Unassigned"**, and a tree picked there could not be undone. The row is now **Talent tree**: Automatic follows your talents (with only a few points spent, the tree most players of your class level in), or pick a tree yourself.
- **Chat controls set to Mouseover did not appear in combat.**
- **Pasting a long string froze the game** (profile import, Edit Mode layout).
- **The new-character question could vanish unanswered** when the interface was hidden, for example during the opening cutscene. It now waits until the interface is back.
- **Always-sell marks:** remove buttons showed beside empty rows.

## Changed
- **Everything movable is magnetic:** a window opens beside the ones already open, and an element dropped on top of another slides off to the nearest free side.
- **Unitframe colors is now Unit frames**; Dispel glow and Druid mana bar are sections of their own. **Font manager is now Fonts.**
- **Tooltip: Faction is one switch:** Off, Icon (the Horde or Alliance badge, right after the name) or Text (the faction's name in its color). Place it with the arrows like any other part.
- **Equip an item in a macro:** item names show in their quality color.
- **Bag bar skin:** the bag slots use the same soft, rounded frame as the action bars.
- **Icons, texts and tooltips:** icons that match their option, shorter and plainer texts, and a tooltip on every control and sidebar section.
- **What's new is smaller**, and Tooltip, Chat and Mouse-wheel casting have a tighter layout.
- **Importing a profile** warns when the pasted text is not a ForeverTools string, and the import boxes show a blinking typing line.

# ForeverTools 0.60.0 (2026-10-03)

## New
- **Equip an item in a macro** (Macros → the gear button on a macro → Equip an item): pick a gear slot, then an item for it, and the macro gets an equip line (`/equipslot`), for example to swap weapons with the spell it casts. The list shows what you wear in that slot now and soulbound items in your bags that fit it. One item per slot, and as many slots as you like in one macro; pick **None** to take a line out. Works in built-in macros and your own. All gear slots are offered, weapons first: in a fight the game only swaps weapons.
- **Always-sell marks** (System → Merchant → Always-sell marks, off by default): mark the items you always want to sell. Choose a **mark key**, hover an item in your bags and press it: the item gets a small coin and a tooltip line, and every item of that kind is sold when you open a merchant. Press the key on it again to unmark.
  - Nothing is bound for you: you pick the key, and it never takes that key away from what it already does.
  - **Marks are for:** All characters, or This character (each list is kept when you switch).
  - **Marked items** lists everything you have marked, with a button to remove each one.
  - Works with or without Auto-sell grey items. Items without a sell price can't be marked.
  - The marks stay on your account: they are not part of profiles and are never exported.
- **Buff reminders in combat** (Buff reminders → Your buffs → the gear on a buff → **Also remind in combat**, off by default): notices normally hide while you fight. With this on, that one buff's notice also shows during a fight, which is the only time a warrior has the rage for Battle Shout. Set it per buff; everything else stays quiet in combat. In a fight the game can hide your buffs: then ForeverTools goes by when it saw you cast the buff and how long it lasts, so a buff that is removed early can be missed until the fight ends.
- **Food buff reminder** (Buff reminders → Your buffs → Food, off by default): a notice when you don't have a food buff (Well Fed). In WoW: Forever, Well Fed also gives 5% more experience from kills. Works for every class. **Remind: While leveling** stops it at max level; **Always** keeps it going. It follows the same rules as your other buff notices (Show in, hide timer, click to dismiss), and the gear gives it a look of its own: bar, icon and text, or icon only.

## Changed
- **Auto-sell sells at most 12 items per merchant visit** (greys, white gear and marked items together), so everything it sold can be bought back from the Buyback tab. If you carry more, the rest is sold the next time you open a merchant.
- **Auto-sell is silent:** it no longer writes what it sold to chat. Everything it sold is in the merchant's Buyback tab. Repairs still get their one chat line.
- **Macro text box:** drag across text to select it, and double-click a row to select the whole row with its line break, ready to delete or type over. A single click still just places the typing line.
- **Minimap skin** (Appearance → Skins → Minimap) now also covers the ring around the day/night icon, so in dark mode it goes dark with the rest of the minimap. The sun and moon inside keep their colors.
- **Buff reminders** window is a little taller to make room for the Food row. It still keeps one size in every section.
- **Bug report** also lists which macros are saved with your action bars, per class.

## Fixed
- **New characters** no longer start with the look of the character you played before (for example its dark mode) while showing "No profile". A new character now starts from Blizzard's defaults and is asked which profile to use. Closing the question keeps the defaults, also the next time you log in.
- **The new-character question** could be lost: entering a fight closed it for good. It now comes back after the fight, and it is asked again at the next login if a reload closed it before you answered.
- Older characters that never had a profile keep the look they had: it is saved as a profile named after them the next time they log in.
- **Your own macros** got a note icon in the game's macro window when **Icons** (icons for unlearned spells) was on. They now get the automatic icon like every other macro, so the game shows the spell's icon. For a macro you already added, select it in the Macros window and click **Add selected macro** once more.

# ForeverTools 0.50.0 (2026-10-03)

## New
- **Buff notice looks** (Buff reminders → Your buffs → the gear on a buff): give a buff a notice of its own instead of the shared one. Choose **Bar**, **Icon and text** or **Icon only**, then its size, transparency, text color, text outline, icon border and a gentle pulse, and drag it where you want it (while the gear panel is open, or with Move). Until you drag it, it sits where the shared notice sits, in the same size and color, so switching looks never makes it jump. Weapon buffs have a gear too. The default look is unchanged, and Default puts a buff back in the shared notice. While a buff's gear panel is open a sample is always on screen (its own notice, or the shared one when it uses Default), and **Preview** shows the shared notice plus every buff with its own look. Like every reminder, these show out of combat only.
- **Totem left-behind warning** (Combat → Totems, off by default): the totem's own icon under your player frame pulses red once you are farther from the totem than the distance you set (30 yards by default, 20 to 60), so a forgotten totem doesn't pull for you. Outdoors the distance is measured from where you placed it. In dungeons and raids the game hides your position, so it is a guess: the yards you have run out of combat since you placed it.
- **Druid mana bar** (Appearance → Unitframe colors): in bear, cat and other forms that hide your mana, a third bar under your rage or energy shows it. It uses the game's own three-bar player frame art, so it looks like part of the frame, and follows the Player frame skin. Hover the bar for the numbers (or always, with the game's status text option). Off by default; other classes are not affected.
- **Death glow** switch (System → Gameplay): turn off the glowing, washed-out screen while you are dead or a ghost. This is the game's own setting (the same as `/console ffxDeath 0`), so it applies to all your characters.
- **Swing timers** skin area (Appearance → Skins): dark mode and the other presets now also cover Forever's main-hand, off-hand and ranged swing timer bars (the frame and its backing; the moving fill keeps its color). The Dark mode and Full setup presets turn it on with the rest.

## Changed
- **Dispel glow, softer and easier to see:** instead of thin lines around the bars, the frame's own glow (the one the game lights up for aggro) now shows in the debuff's color around the whole frame, on player, target, focus and party frames. **Each debuff type has its own color** (magic, curse, disease, poison) that you can change under Appearance → Unitframe colors; picking a color shows it on your frames for a few seconds, and right-click puts the default back. The default colors are brighter than before. A party shown with raid-style frames now follows the **Party** switch (before, it needed Raid-style on), and the Raid switch is for raid frames only.
- **Mouse-wheel casting skips friendly NPCs:** scrolling over a vendor, quest giver or other friendly NPC now zooms the camera instead of casting your wheel spell on them. A new **Cast on friendly NPCs** switch on the page turns the old behavior back on. Totems and other summoned helpers are always skipped. Players, their pets and enemies are unaffected; in combat the wheel still casts on friendly NPCs and totems, because the game does not allow this to change during a fight.
- **Mouse-wheel dispels only when there is something to remove:** a dispel on the wheel (Cure Poison, Cure Disease, Remove Curse, Dispel Magic, Cleanse and the like) is now only cast when the unit under your mouse has a debuff it removes. With nothing to remove, the wheel zooms the camera. Dispels also no longer fire on a player's character in the world, where a scroll is nearly always meant for the camera: scroll over their unit frame instead. Built in, no switch. Heals and other spells on the wheel are unchanged. The check runs out of combat; in a fight the game does not allow the wheel to change, so it casts as before. Dispels are recognized by their English spell names.
- **Cooldown reminders while leveling** come sooner: after about 8 kills (was 15), at most every 5 minutes (was 10).
- **Buff reminders page, rebuilt:** instead of one very wide window with everything showing, the sections are listed on the left (Your buffs, Group buffs, Low ranks, Look and position, Cooldown reminders), each with its current state, and only the chosen section's options show on the right, like the Macros and Skins pages. Self reminders, Group reminders, Preview and Move sit in a top row. Every option is still there, and the window keeps one size whichever section you open.
- **Also sell white gear** is smarter and needs no input from you. It still only sells white weapons and armor (never potions, food, reagents, quest items, tools, shirts, bags or jewelry), and now keeps what could be useful: gear for an empty slot, gear in an equipment set and, up to level 20, anything better than what you wear in that slot. From level 21 white gear is sold, since quest and dungeon greens have replaced it by then. Armor and weapons your class can't use are always sold. The chat line names the white gear that was sold, so it is easy to buy back.
- **Macros window, tidier:**
  - The **Classes** button is gone. To look at another class's macros (for an alt), right-click **Character** and pick the class; a left-click goes back to your own.
  - **Save to: Character / General** moved to the top row, next to Mouseover and Icons (short for icons on unlearned spells; hover it), so the same choice applies everywhere. Add all and Delete character macros sit on the right. The buttons size themselves to their text, so nothing is cut off. The two save buttons under the macro text are gone, and the text box is taller.
  - A **new macro** now appears at the top of the list (your own macros are listed first, newest on top).
  - **Advanced options** shows every gear slot as its own button instead of a dropdown, with the icon of what you have equipped.
  - The macro text box's scrollbar only shows when the text is longer than the box.
  - **Delete from the list:** each macro row has an **X** next to the hide button (now an eye). Deleted and hidden macros both go to **Hidden**, a list of its own with a **Hidden** part and a **Deleted** part, where one click brings them back. Click Character or Generic to return to the normal list. A macro you made yourself can be deleted for good from Hidden (asks first). This only tidies the ForeverTools list; macros already added to WoW are removed with Delete… in the top row, as before.
  - **Save to** is a dropdown (Character or General, Character by default) and no longer cut off. General is greyed out, with the reason, when the selected macro uses class or racial spells.
  - The macro panel is simpler: **Choose learned spell** and **Add spell** sit at the top, **Advanced options** is a small gear button in front of the macro name, and **Default** only appears once you have changed the macro's text (typing, Add spell or an Advanced line). The text box is as wide as the button below it. **Add selected macro** is the only button below the text box, and bigger. Add spell (a plus) and Add selected macro (a note) have their own icons.
  - **Party GZ** now starts with `#showtooltip GZ`.
  - The macro text box has a blinking gold **typing line**, and clicking anywhere in the text (built-in or your own macros) puts the cursor there.
- **Bug report** (System → Troubleshooting) now includes a line with what the totem tools are tracking, for shamans with them on.
- **Tooltip target line** sits with the unit's own lines, above the beta's "Press F6 to submit an issue" line instead of below it.

## Fixed
- **Cooldown reminders** (for example Blood Fury) could stay silent: in a fight the game hides whether a cooldown is ready, and the reminder waited for an answer that never came. ForeverTools now keeps its own record (the game's answer out of combat, your own casts in a fight), remembers whether your target was tough from before the pull, and looks again for a racial the game had no data for right after login. Hover a cooldown on the Cooldown reminders page to see whether it counts as ready.
- **Totem range circles** no longer stay behind when a totem runs out or is replaced during a fight, and are checked against the game again when the fight ends.
- **Profile import** no longer says "Invalid toggle" for a profile that has Quest objectives set to Collapsed, Open or Hidden.
- No more "Font not set" errors if the addon's font file can't be read (for example when the addon folder is replaced while the game is running); the game's own font is used instead.

# ForeverTools 0.40.0 (2026-09-30)

## Changed
- **Buff and debuff borders** (Appearance → Skins → Buffs / debuffs) are drawn in real screen pixels: 1 px is now a true one-pixel line instead of thick frame art, and 2 to 4 px step up evenly. The icon keeps its full size (before, the rounded frame shrank it and the fill color showed as an extra dark ring). Existing 3 px buff borders become 1 px once.
- **Shadow** (buffs, action bars, stance bars) is now soft and fades out, with new **Shadow size** (1 to 8 px) and **Shadow darkness** sliders.
- Buffs / debuffs no longer show the fill color and fill transparency settings, since buff icons cover them completely.

## Fixed
- **Smoother sliders:** dragging a slider in Skins (for example Buffs / debuffs transparency) no longer makes the game stutter or spike the CPU. While you drag, only that area is recolored; the full update runs once when you let go. Size and transparency sliders for buff reminders, leveling stats, the threat % and the flight timer update at most 20 times a second too, and so do color pickers while you drag the color wheel (skins, reminders, leveling stats, threat %, flight timer, cooldown numbers). Dispel glow checks each unit at most ten times a second in busy groups.

# ForeverTools 0.30.0 (2026-09-30)

## Removed
- **Standing in fire sound** is taken out for now: it also went off on damage over time (bleeds, poisons), not only fire on the ground. It may come back once it can tell them apart.

## Fixed
- **Totem range circles** show up reliably: a new totem, one replacing another of the same element, and several dropped in a row each get their circle where you stood when you cast it. A totem ForeverTools can't place (already down before) no longer keeps an old circle. In combat, when the game hides totem details, circles stay up, totems you drop mid-fight get theirs too, and a totem you click away, that dies or runs out loses its circle.
- **First-time setup** now also shows for players who had another addon called "ForeverTools" installed before (it uses the same folder); its leftover settings are ignored.

# ForeverTools 0.20.0 (2026-09-29)

## New
- **Spell binds** (Keybinds, off by default): bind spells, items and macros straight to keys, without putting them on an action bar. **Role keys** (Interrupt, Taunt, Dispel, Defensive, Heal, Movement, Crowd control, Burst, Slow) pick your class's spell for each job (click a role's icon to choose among the ones you know, like Flash of Light or Holy Light, or drag any spell onto it), so the same key does the same job on every character. Click a bind to open its own small window: set its key (Esc cancels), turn it on or off, clear it or remove it. An optional on-screen bar shows the role spells you gave a key, with short key names (like c-R) and cooldown, matches your action bar skin and font, and can't be clicked by accident while you move it. Turning the bar on while spell binds are off asks to turn them on too, and new characters are asked once whether to use your usual role keys. Spell binds sit on top of your normal key bindings and never change them: keys you don't use here keep working, and a key you clear gets its old action back.
- **Action bars in profiles:** export and import now have three switches: **Keybinds**, **Action bars** (the spell, item or macro in every slot) and **Spell binds**. On import, action bars go back in the same slots on a character of the same class; spells not learned yet and items not in your bags are skipped and listed. Mounts, pets and similar slots are left as they are.
- **Backups and restore** (Keybinds): one list to put things back. It holds full backups (keybinds, action bars and spell binds, saved automatically before an import changes them, and whenever you choose "Save a backup now") and your last keybind sessions (keybinds only; this replaces the separate Restore keybinds). Restoring a full backup backs up your current setup first.
- **Profiles save by themselves:** every change goes straight into the profile you use (when a settings window closes, when you switch profiles, and on logout or reload), so the "Save changes?" question is gone. A character without a profile gets one named after it on its first change. Changes you had kept with "Not now" are moved into your profile once.
- **Profiles page rebuilt:** switch profiles at the top and see which characters use it; New, Copy, Rename and Delete; Export and Import; **Undo** with earlier versions of the profile (saved automatically before your first change each session, before a restore and before default settings); and the profile for new characters. Importing switches you to the new profile. Keybinds start switched off on every export.
- **Move elements from any window:** a move button in the title bar of the main menu and every settings page (it replaces the Move elements bar on the main menu). Open windows shrink to their title bar while you move things and open again when you click Done; a new minimize button does the same any time. The Move elements bar pulses gently while you're editing, and the buff reminder notices get the same outline box as the other elements.

## Fixed
- **Dungeons:** tighter checks everywhere the game can hide information inside instances (target of target, nameplates, threat, dispel glow, rare alerts, cooldown reminders, tooltips), so hidden values are skipped instead of causing errors.
- **Class colors:** no more Lua errors (thousands at a time) on the target-of-target bar when the game hides who that unit is; the bar keeps its color until it can tell.
- **Move elements:** turning an element on or off on its own page while moving now makes it movable (or puts it away) right away, instead of leaving it clickable and stuck.
- **Buff and debuff borders** sit right on the icon again at every thickness (they started 2 px outside the icon, which showed a dark ring at thicker borders).
- **Settings reverting:** settings could jump back to an older value (for example the objectives bar showing again) when the same profile was used or saved on another character.
- **Low-rank marker:** macros that name a spell without a rank (they always cast your best rank) are no longer flagged, even when the game briefly reports rank 1 (seen in Orgrimmar).
- **Totem range circles** stay in place when the map changes (cities, sub-zones, zone borders) and with several totems down, and move smoothly with the map instead of shivering while you walk.
- **Standing in fire** now catches campfires and lava: out of combat, two magic hits up to about 3 seconds apart are enough (world fire can tick slower than the in-combat rule allowed), and hits where the game hides the amount or school count too.

# ForeverTools 0.15.0 (2026-09-28)

## New
- **Totems** (Combat, off by default): shows each totem's 30-yard reach as a circle on the minimap, in its element color (orange fire, sandy brown earth, dark blue water, cyan air by default; pick your own colors and how see-through they are; your arrow stays visible on top), so you can see when you're leaving it or need a new one. Circles appear only for totems you place while it is on. The circle sits where you stood when you placed the totem; after Totemic Projection it hides until you place again, and it isn't drawn in dungeons and raids, where the game hides your position.
- **Cooldown reminders: remind while leveling** (on when cooldown reminders are on): leveling fights are rarely tough enough for the other reminders, so after about 8 kills without using a ready offensive cooldown, the next fight gets a quiet nudge ("Ready: Blood Fury"), slightly see-through, no sound, at most once every 5 minutes (15 kills and 10 minutes before 0.50.0).
- **Move elements** (main menu): one click unlocks the FPS counter, leveling stats, flight timer, threat meter, threat % above target, rare alert, buff and cooldown reminders, loot rolls and tooltip position, so you can drag them all at once. A bar at the top has Settings and Done; entering combat locks everything. Its settings page (also in System → On-screen info) chooses whether elements you don't use show while moving, and resets positions one by one or all at once. Also `/ft move`.
- **Sell white gear too** (System → Merchant, off by default): auto-sell can also sell plain white weapons and armor. Tools and other useful items are never sold (fishing poles, mining picks, skinning knives, blacksmith hammers, shirts, tabards, bags, quivers, rings, necklaces, trinkets and relics). Sold items can be bought back as usual.
- **More skin areas** (Appearance → Skins): **Pet frame**, **Party frames**, **Personal resources** (the personal resource display under your character) and **Cast bars** (yours, your target's and your focus's) now support dark mode and the other templates.

## Changed
- **New look: Classic gold.** Every ForeverTools window, button and list trades the purple for dark brown with a thin gold trim and gold titles; buttons light up gold when you point at them, and switches that are on turn a warm dark gold. Notices, yes/no questions and the rare alert keep the damage meter look.
- **Main menu:** two columns of buttons, each with a short line saying what's inside, plus the Move elements button. The version and "By Krilar" share one quiet line at the bottom.
- **Moving things** (FPS counter, leveling stats, flight timer, loot rolls): the same rounded outline everywhere with room around the text. The name and "Drag to move" keep clear of the screen edge and of the other elements being moved, going above, below, right or left, wherever there is room. Loot rolls show a sample roll inside the box, exactly where rolls will appear. Group reminders show too while moving.
- Removed the troubleshooting commands `/ft cpu`, `/ft probe` and `/ft wheeldebug`.
- Icons across ForeverTools have softly rounded corners (menus, headings, reminders and notices). The main menu is a bit wider and its descriptions can use two lines.
- **Class-colored health bars** now use Blizzard's own white health fill, so they show the true class color, as bright as the party and raid frames, instead of a darker tint of the green bar. The player frame no longer puts its frame artwork over the bar, which made your own bar darker than your target's.
- **Leveling stats** stay hidden until you earn experience, so nothing sits on screen before there is anything to show.
- Removed tooltips that only repeated what a button already says (main menu buttons, Close, Back and a few On/Off switches).
- **Flight timer:** a single tidy line. The countdown sits on the left at a fixed width, then the destination, like "0:24 - Crossroads, The Barrens". Long names are shortened instead of wrapping to a new line.
- **Main menu tooltips** now all list what's inside (for example Appearance: Font manager, Unitframe colors, Skins and Chat). Buttons that open their own settings page say so in their tooltip.
- Sound warnings no longer mention Ctrl+S, since that key can be bound to something else; they say "the game's sound on/off key" instead.

## Fixed
- Low-rank marker now also checks macros: a macro that casts a lower rank (for example `/cast Healing Wave(Rank 3)`) gets the amber corner too.
- Buff reminders: changing the size in Look and position no longer pushes the notices up and off the screen.
- Buff reminder icons sit centered in the notice instead of on its bottom edge.
- First-time setup and What's new no longer disappear for good when combat starts while they are open; they come back after combat until you answer them.
- **Standing in fire** now also counts environmental damage such as campfires and lava, which the game reports without a magic school.

# ForeverTools 0.14.7 (2026-09-27)

## New
- **Threat meter** (Combat, off by default): your group's threat on your target, highest first, styled like the game's own damage meter and placed next to it (above it, or below when there is no room). It uses the damage meter's bar height, spacing and background. Drag its title bar to move it and its bottom-right corner to resize it (the corner shows always or on mouseover), or lock it in place. Reset position and size puts it back. The gear opens its settings and the arrow hides the bars. Show it in combat, in a group or always. In some dungeons and raids the game keeps threat numbers private; the meter still shows them there, but can't sort or color them.
- **Threat % above target:** your threat on your target, just above its portrait, turning yellow, orange and red as you get close to pulling aggro. Choose font, size, outline and an optional background with color and transparency (with a live preview in the settings), and move it where you like.
- **Meter fonts** (Appearance → Fonts): new **Threat meter** and **Damage meter** areas set the font, size and outline of the threat meter and of the game's own damage meter bars. Shortcuts on the threat settings page.
- **Standing in fire sound** (Combat, off by default): a warning sound when you keep taking magic damage in a steady rhythm, like standing in fire, lava or another ground effect. Works without setup; optionally pick one of five game sounds and whether it follows your effects or master volume; choosing either plays the sound, and a warning shows when your volume is very low. Turning game sound off mutes it. It can't tell ground effects from a fast spell cast on you and doesn't catch physical damage.
- **Cooldown reminders** (Buff reminders → Cooldown reminders, off by default): each cooldown has a role. **Offensive** ones (Blood Fury, Berserking, Recklessness, on-use trinkets…) are reminded on tough targets (elite, rare, boss or 3+ levels above you) and big pulls (3+ enemies after a few seconds), at most once per fight and once a minute, and not if you already used one. **Defensive** ones (Shield Wall, Evasion, Ice Block, Stoneform…) only when you're in trouble: a burst of damage, or an effect the spell removes (Stoneform: poison or disease; Will of the Forsaken: fear; curse breakers: curses). Known cooldowns get their role automatically; others start off and you can set them.
- **Smart interact key** (Keybinds, off by default): one key for questing. It uses RestedXP's quest item when the guide shows one, targets RestedXP's target when you have no target, and is Interact with target the rest of the time (always while a dialog is open, so nothing closes). You choose the key yourself and confirm it; nothing is bound on its own. Works in combat.
- `/ft threat` opens the threat settings.
- `/ft cpu`: an optional timing check. Type it, play for a bit, then type it again to see which ForeverTools parts used the most time.

## Changed
- **Tidier settings pages:** explanations moved out of the pages into tooltips, plus an (i) icon in each page's title bar for the page as a whole. Buttons have the same sizes and spacing everywhere (main switches a bit larger). Nothing was removed.
- **Notices and questions** (rare alerts, buff and cooldown reminders, short messages, yes/no questions and the save prompt) use the game's damage meter look, with the game's own buttons; the rare alert keeps its glow.
- **Leveling stats:** moves like the FPS counter (follows the mouse and goes right up to the screen edge) and has a new **Line up** choice (left, center or right); the stats stay anchored on that side. The tilde in "Kills to level: ~12" now sits in the middle of the line.
- The FPS counter now moves and lines up exactly like the leveling stats: right up to the screen edge, with the same **Line up** choice (left, center or right), so the two line up with each other.
- The FPS counter, leveling stats and flight timer now sit behind game windows (like the macro window) instead of on top; they come to the front only while you move them.
- **Menus reorganized:** the main menu gets **Combat** (threat meter, rare alerts, standing in fire) and **Keybinds** (quick keybind, restore, mouse-wheel casting, smart key). System keeps General, Minimap, Gameplay (role, looting, loot rolls, quest objectives), **Merchant** (auto-sell, repair, guild funds), On-screen info and Troubleshooting.
- Performance: much less work in and after combat, and while idle. Buff reminders and the low-rank marker wait until combat ends; class-colored health bars do nothing while they are off; skins only redo the part that changed (target frame, one bag window or bag button, buffs, action or totem buttons, XP bar, which reputation gains now only repaint) and read their settings far less often; looting no longer redoes every skinned area; class-colored health bars only repaint the unit whose health changed, and only when its color changes; mouseover chat controls only check when the mouse moves; quest objective fonts update when quests change instead of every 2 seconds; cooldown number colors react to cooldown changes instead of checking five times a second.

## Fixed
- Tooltip: no more Lua error in combat when a long guild name made the name line too wide.
- Leveling stats could vanish until turned off and on again (for example after zoning).
- Some text showed empty squares where the game font has no arrow character.

# ForeverTools 0.14.6 (2026-09-27)

## New
- **Rare alerts** (Combat, off by default): a notice with a soft gold glow when a rare appears on your minimap or nearby, with an optional sound from the game's own sounds. Click the notice to target the rare (out of combat; the game blocks this in combat). Each rare alerts once, and the settings warn you if your game volume is very low or muted. Choose how long it stays, its size, glow color and position.
- `/ft probe`: an optional test that reports in chat what the game lets addons read during combat (threat and damage taken). It helps plan the upcoming threat meter and "standing in fire" warning.

## Changed
- Profiles: **Rename** now sits with Load, Save and Delete and acts on the profile you chose. It opens a box with that profile's name already filled in, so it is clear what you rename.

# ForeverTools 0.14.5 (2026-09-27)

## New
- **Skin templates:** save your own skin look (every area, with its colors, transparency and borders) as a template in Skins → Everything, and switch between templates any time. Save as new, Update, Rename and Delete, with tooltips on every button. Templates are shared by all your characters and travel with profile exports.

## Changed
- Skins → Bag menu: **Hide window art** and **Hide empty slot art** are now separate, so you can keep the bag window's own background and only remove the empty-slot pictures (slots get the same soft frame as the action buttons, in your border color). New **Slot color** with its own **Slot color transparency** slider (100% shows no color, so the bag window shows through).
- Skins: the border and fill transparency sliders now work the same way (right = more see-through, ends labeled Solid and See-through) and explain themselves on hover.
- Closing ForeverTools because of combat remembers the page you were on; opening it again after the fight brings you straight back there.
- **Class-colored health bars** now keep Blizzard's own health bar art and only recolor it, so they have the same shading and edges as the default green bar, and incoming heals and absorbs look exactly like in the default look.
- **Buff and debuff borders** use the same soft, rounded frame as the action buttons, fully solid instead of see-through, with rounded inner corners; icons reach the border. Border thickness goes up to 4 px (thicker looked off).
- **Leveling stats** read label first on every line, so rows line up: *XP/h: 567*, *Level in: 1h 20m*, *Kills to level: ~12*, *Rested: 3.2k*.

## Fixed
- Buff and debuff borders: no more Lua error when auras change in combat.
- Chat: with the input box border set to Mouseover, the border now also shows while you type (for example after clicking a name to whisper).
- Buff reminders: missing self buffs (for example Lightning Shield or Rockbiter Weapon) show again after combat, a flight or dying. Before, their timer kept running while notices were paused, so they could stay hidden until you toggled reminders.
- Quest objectives set to Hidden no longer pop up in combat (for example after a kill). The tracker turns invisible right away and is hidden fully when combat ends.
- The "Save changes?" prompt no longer appears when you only opened a page without changing anything.
- Tooltip page: the Layout description no longer runs into the first row.
- Target and focus frames (dark mode): the dark edge now reaches the portrait on the right, so the bar's top and bottom edges look the same on both sides.
