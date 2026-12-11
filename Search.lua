local _,FT=...
-- Settings search on the /ft home window: finds pages and individual settings
-- by name or keyword, then opens the page that holds them.
local Search={}
local function profiles() FT:OpenModule("Profiles") end
local index={
    {"Macros","macro builder templates ranks mouseover combo","MacroForge","macros"},
    {"Buff reminders","self buff reminder missing buffs weapon enchant rage mana energy power shout enough","BuffReminder","buffs"},
    {"Group buff reminders","group party raid dungeon buffs missing","BuffGroup","party",find="Group reminders"},
    {"Group reminders: keep in fights","group party blessing buff missing combat fight keep stays","BuffGroup","party",find="Keep in fights"},
    {"Where reminders show","reminder show in open world city cities inn dungeon raid pvp battleground arena condition","BuffReminder","buffs",find="Show in"},
    {"Low-rank alerts","rank downrank low rank buffs trainer","BuffRanks","buffs",find="Low-rank alerts"},
    {"Low-rank marker on action bars","rank downrank marker action bar outdated","BuffRanks","buffs",find="Marker on bars"},
    {"Ignore rank 1","rank one downrank","BuffRanks","buffs",find="Ignore rank 1"},
    {"FPS counter","fps frames framerate counter performance","QualityOfLife","fps"},
    {"Appearance","appearance look fonts colors colours theme","Appearance","skins"},
    {"Fonts","font fonts manager size outline text inter","FontManager","fonts"},
    {"Cooldown numbers","cooldown numbers color grey font","FontManager","fonts"},
    {"Unit frames","unit frames unitframe class colors health bar player target focus","UnitColors","character"},
    {"Buffs on group frames","my own buffs party raid frames icons elvui fortitude blessing who needs buff swipe timer","FrameBuffs","Spell_Holy_PrayerOfFortitude"},
    {"Group frame buffs: corner","where corner bottom right top right icons party raid frame","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Where",sub="Buffs on group frames"},
    {"Group frame buffs: size","icon size small medium large party raid buffs","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Icon size",sub="Buffs on group frames"},
    {"Hide the game's buff icons on group frames","hide blizzard buff icons raid frames party","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Hide game",sub="Buffs on group frames"},
    {"Group frame buffs: party","show my buffs on the raid style party frames","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Party",sub="Buffs on group frames"},
    {"Group frame buffs: raid","show my buffs on the raid frames","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Raid",sub="Buffs on group frames"},
    {"Group frame buffs: most icons","how many buffs show on one frame at most","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Most icons",sub="Buffs on group frames"},
    {"Group frame buffs: time swipe","dark swipe over the icon as the buff runs down timer","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Time swipe",sub="Buffs on group frames"},
    {"Group frame buffs: time numbers","time left numbers countdown on the buff icon","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Time numbers",sub="Buffs on group frames"},
    {"Group frame buffs: move left or right","x position offset nudge horizontal slider party raid buff icons","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Move left or right",sub="Buffs on group frames"},
    {"Group frame buffs: move down or up","y position offset nudge vertical slider party raid buff icons","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Move down or up",sub="Buffs on group frames"},
    {"Group frame buffs: preview","sample icons on group frames preview","FrameBuffs","Spell_Holy_PrayerOfFortitude",find="Preview",sub="Buffs on group frames"},
    {"Mailbox: Alt + click mails all","mail all stacks attach every stack alt click postal send mail","SystemMerchant","INV_Ore_Mithril_02",find="Mailbox: Alt + click"},
    {"Sample roll results","preview sample roll results cards loot","SystemQuests","INV_Misc_Dice_01",find="Sample roll results"},
    {"Roll results","loot roll results who rolled need greed pass winner dice group","SystemQuests","INV_Misc_Dice_01",find="Roll results"},
    {"Game resource bars","personal resources resource display bars health energy rage mana combo points order move swap text percent number duplicate","PersonalResource","Ability_Rogue_SliceDice"},
    {"Druid mana bar","druid mana bar bear cat form shapeshift energy rage third bar player frame","DruidMana","Ability_Racial_BearForm"},
    {"Skins","dark mode darkmode skin border outline action bars buttons buffs debuffs bags micro menu minimap gryphons totem stance xp reputation player target focus frame cast bar swing timer weapon tooltip tooltips dialog npc gossip quest merchant vendor trade mail trainer flight loot popup parchment pvp trinket nearby enemies enemy alert battleground timer unit frames groups","IconStyles","skins"},
    {"Chat","chat social tabs side buttons input box","Chat","chat"},
    {"Chat font","chat font size outline","Chat","chat"},
    {"Clickable chat links","url link links copy web address","Chat","chat",find="Clickable links"},
    {"Tooltip","tooltip target guild health bar position move font","Tooltip","tooltip"},
    {"Targeted by","targeted by who targets me targeting tooltip raid battleground enemies","Tooltip","tooltip"},
    {"Tooltip IDs","spell id item id quest achievement ids","Tooltip","spellID"},
    {"Tooltip layout","tooltip layout order name race class level guild faction target line preview builder","Tooltip","tooltip",find="Layout"},
    {"Faction icon or text","faction icon text horde alliance badge color tooltip","Tooltip","tooltip",find="Faction"},
    {"Faction-colored guild name","guild color horde alliance faction tooltip","Tooltip","tooltip",find="Guild in faction color"},
    {"Guild rank","guild rank officer member tooltip","Tooltip","tooltip"},
    {"Mouse-wheel casting","mouse wheel scroll casting mouseover bindings keybind custom keybinds","CustomKeybinds","keybind"},
    {"System","system settings general merchant","System","generic"},
    {"On-screen info","on-screen screen info hud fps leveling flight timer progress bar minimap quests loot rolls move","SystemDisplay","fps"},
    {"Keybinds","keybinds keys bind binding","Keybinds","keybind"},
    {"Welcome message","welcome login message chat","SystemGeneral","welcome"},
    {"What's new","whats new changelog updates popup","SystemGeneral","welcome"},
    {"Backups and restore","backup backups copy keybinds action bars spell binds restore save undo revert snapshot session history","SystemKeybinds","profiles"},
    {"Spell binds","spell binds bind key keys role interrupt taunt dispel bindpad hidden bar","SpellBinds","INV_Misc_Key_13"},
    {"Totems","totem totems shaman range minimap circle reach left behind forgotten out of range warning pull","Totems","Spell_Nature_StoneSkinTotem"},
    {"Move elements","move elements movers unlock drag frames position anchors","Movers","move"},
    {"Macro guide","macro guide help conditions mouseover focus castsequence modifier shift stance stopcasting startattack examples syntax how to write macros","MacroGuide","INV_Misc_Book_03"},
    {"Move game windows","moveall move anything windows drag character frame spellbook talents calendar quest log social bank vendor mailbox trainer professions reset position blizzard frames world refresh notice shard progress bar","MoveWindows","INV_Misc_Map_01"},
    {"First-time setup","setup wizard preset welcome start","SystemGeneral","INV_Misc_Book_09",find="First-time tour"},
    {"Reset all settings","reset defaults restore clear","SystemGeneral","reset"},
    {"ForeverTools minimap button","minimap icon button","SystemMinimap","map"},
    {"Minimap coordinates","coordinates coords position","SystemMinimap","map"},
    {"Reagent reminder (low on candles, Ankh, runes)","reagent reagents candle candles ankh rune runes teleport portal seed seeds powder poison poisons vendor buy low city inn","BuffItems","buffs",find="Reagents"},
    {"Stealth shadows","stealth prowl shadowmeld vignette shadow dark screen edges hidden rogue druid","SystemStealth","Spell_Shadow_Twilight",find="Shadows while stealthed"},
    {"Poised glow on energy bar","poised energy bar glow ready rogue druid cat cost cheaper opener electric spark","SystemPoised","Spell_Nature_LightningShield"},
    {"Talent point reminder","talent talents points unspent spend level leveling","BuffItems","buffs",find="Talent points"},
    {"Sleeping bag reminder","sleeping bag cozy camp camping well-rested rest bonus xp experience leveling own text","BuffItems","buffs",find="Sleeping bag"},
    {"Tent reminder","tent camp camping campfire rested boosted rest bonus xp experience leveling","BuffItems","buffs",find="Tent:"},
    {"Move elements in the game menu","game menu escape esc button move elements","SystemGeneral","general"},
    {"Rings of addon minimap buttons","minimap ring rings gold dark addon button border","SystemMinimap","map",find="Rings in the group"},
    {"Keep minimap buttons outside the group","minimap keep exclude outside group button journal single","SystemMinimap","map",find="Keep on the minimap"},
    {"Travel points on the world map","map world zeppelin zeppelins boat boats ship tram deeprun portal travel dock dungeon dungeons raid raids entrance entrances instance pins airship flight master flight path taxi","SystemMinimap","map",find="Boats, zeppelins and tram"},
    {"Group minimap buttons","minimap icons collect gather addon buttons menu horizontal vertical row column","SystemMinimap","map"},
    {"Set role when joining a group","role tank healer damage group auto","SystemGameplay","Ability_Warrior_DefensiveStance"},
    {"Interrupt bar","interrupt kick pummel shield bash earth shock counterspell hammer of justice silence spell lock bash cooldown party raid group tracker announce say chat message kicked solo alone party raid battleground when","Interrupts","Ability_Kick"},
    {"Keep chat after reload","chat history keep reload relog log in scroll back earlier messages","Chat","chat"},
    {"Thank for buffs","thank thanks buff emote auto automatic stranger","Chat","Spell_Holy_PowerWordShield"},
    {"Combat logging","combat log logging warcraft logs wcl warcraftlogs raid dungeon advanced combatlog","SystemCombatLog","INV_Misc_Book_11"},
    {"Hide error messages","error errors red text spam out of range not enough rage energy mana moving interrupted ui errors frame","SystemErrors","Ability_Rogue_Disguise"},
    {"Move loot rolls","loot roll need greed position move","SystemQuests","move"},
    {"Flight timer","flight taxi flying countdown timer","FlightTimer","Ability_Mount_Wyvern_01"},
    {"Leveling stats","xp experience per hour time to level kills leveling rested background","Leveling","Spell_ChargePositive"},
    {"Faster looting","fast loot looting auto loot speed quick corpse","SystemMerchant","INV_Misc_Bag_10"},
    {"Soft reserves (custom)","soft reserve sr softres reserves raid loot import guild website /ft sr","SoftRes","INV_Misc_Note_06",find="Soft reserves",guild=true},
    {"Auto-sell grey items","vendor merchant sell junk grey gray","SystemMerchant","INV_Misc_Coin_05"},
    {"Sharpening stone and oil reminder","weapon stone sharpening weightstone oil wizard mana coating main hand off hand missing reminder","BuffReminder","INV_Stone_SharpeningStone_01",find="Main hand",only={WARRIOR=true,PALADIN=true,HUNTER=true,MAGE=true,PRIEST=true,WARLOCK=true,DRUID=true}},
    {"Poison reminder","rogue poison weapon main hand off hand missing reminder","BuffReminder","Ability_Poisons",find="Main hand",only={ROGUE=true,SHAMAN=true}},
    {"Show key when interface is hidden","hide show interface ui alt-z key hint message screenshot","SystemGeneral","INV_Misc_Eye_01"},
    {"Auto-repair","vendor merchant repair durability guild funds","SystemMerchant","Trade_BlackSmithing"},
    {"Show Lua errors","lua errors script errors troubleshooting","SystemGeneral","errors"},
    {"Bug report","bug report error copy issue troubleshooting","SystemGeneral","errors"},
    {"Support page","support help question contact website link krilar","SystemGeneral","support"},
    {"Profiles","profile save load switch copy export import undo restore used by","\001profiles","profiles"},
    {"Short key text","short key keybind text hotkey hotkeys action button shift ctrl mouse s-1 c-6 mouse5 compact","SystemKeybinds","keybind"},
    {"Quick keybind mode","kb /kb keybind keybinds bind hotkey hotkeys action bar keys quick","SystemKeybinds","keybind"},
    {"Export keybinds","keybind keybinds bindings keys export import profile action bar","\001profiles","keybind"},
    {"Rename profile","rename profile name change","\001profiles","profiles"},
    {"Icons for unlearned spells","icon unlearned spell level 1 bars question mark macro","MacroSettings","macros"},
    {"Quest tracker at login","quest objectives tracker collapsed closed open hide hidden login reload","SystemQuests","INV_Misc_Note_01"},
    {"Death glow","death glow ghost dead grey gray screen effect ffxdeath bloom","SystemDeath","Spell_Holy_Resurrection"},
    {"Buff notice look","buff reminder style look icon only icon text bar size color outline transparency pulse own position weakaura","BuffLook","buffs",find="Look"},
    {"Food buff reminder","food well fed eat buff missing xp experience kills leveling reminder","BuffItems","buffs",find="XP food"},
    {"Always-sell marks","mark item always sell autosell auto sell merchant vendor hotkey key coin junk list","SellMarks","INV_Misc_Coin_01"},
    {"Action bars on mouseover","mouseover fade hide action bar bars show hover hidden","ActionFade","Spell_Holy_Heal"},
    {"Trade log","trade trades log history traded items gold player who when record","TradeLog","INV_Misc_Note_02"},
    {"Item locks","lock item protect padlock keep safe delete mail trade sell merchant vendor hotkey key list","ItemLock","INV_Misc_Key_03"},
    {"Show your target on the minimap","minimap target tracking track arrow dot where is my target","SystemMinimap","Ability_Hunter_SniperShot"},
    {"Extra game options","sharpness sharpen sharp grass foliage ground clutter density distance weather rain snow terrain detail lod scenery glow bloom spell queue window cvar console graphics","GameTweaks","INV_Misc_Spyglass_03"},
    {"Update macros (new poisons, mana gems, weapons)","update macros new poison rank mana gem weapon swap equipslot ask automatically sinister strike backstab ambush dagger sword","MacroSettings","macros",find="Update macros"},
    {"Rename a macro (\226\128\166 menu on a macro row)","rename macro name change name under button title","MacroForge","macros"},
    {"Equip an item in a macro","equipslot equip weapon swap switch macro gear item slot","MacroForge","macros"},
    {"Buff reminders in combat","combat fight battle shout remind in combat warrior rage buff notice during combat","BuffReminder","buffs",find="In combat"},
    {"Buff notice timer","hide notice after seconds timer fade reminder","BuffLook","buffs",find="Hide notice after"},
    {"Skin templates","skin template save look preset theme rename delete","IconStyles","skins",find="Apply template to all areas"},
    {"Rare alerts","rare elite spawn alert notice sound vignette","RareAlert","Ability_Hunter_SniperShot"},
    {"Threat meter","threat aggro tank meter percent target portrait damage meter where dungeons raids instance","Threat","Ability_Warrior_DefensiveStance"},
    {"Loot and merchant","merchant vendor sell repair loot","SystemMerchant","INV_Misc_Coin_02"},
    {"Damage meter font","damage meter font text size outline dps","FontManager","fonts",find="Damage meter"},
    {"Combat","combat alerts threat rare totems role spell marks smart alerts","SystemCombat","Ability_Warrior_DefensiveStance"},
    {"PvP","pvp battleground bg arena queue","PvP","INV_BannerPVP_01"},
    {"Bags","bags bag bank banker dialog gossip skip gold money alts characters baganator bank view inventory","BagsHub","INV_Misc_Bag_08"},
    {"Gold tooltip","gold money silver copper alts characters total wealth","BagsGeneral","INV_Misc_Coin_02"},
    {"Quivers and soul bags on their own row","quiver ammo pouch soul bag shard herb reagent special bag row line combined hide","BagsGeneral","INV_Misc_Quiver_02"},
    {"Bank view","bank banker view remote alts other characters bags","BagsGeneral","INV_Misc_Bag_08"},
    {"Item counts","item count counts how many alts bank guild bank warband tooltip inventory","ItemCounts","INV_Misc_Note_04"},
    {"Characters (bags)","characters alts forget remember bags gold","BagsCharacters","character",find="Remember my characters"},
    {"Bag order","bag order sort sorting layout reverse flip direction corner clean up cleanup new items loot backpack last bag","BagsOrder","INV_Misc_Bag_10"},
    {"Enemy alerts","stealth rogue druid prowl vanish shadowmeld invisible enemy alert warning pvp spy gank kill death tracker kd wins losses score","EnemyAlerts","Ability_Stealth"},
    {"Marked players","mark marked kos kill on sight kill-list killlist guild enemy player grudge rival pvp alert by name","EnemyMarks","Ability_Hunter_SniperShot"},
    {"Share enemy marks","share marks guild friends gank toxic kos kill on sight purple alert shared send nudge","EnemyMarks","INV_Letter_15",find="Share my marks"},
    {"Nearby enemies","nearby enemies enemy players list icons pvp radar","EnemyNearby","INV_Misc_Spyglass_02"},
    {"GatherMate in the map menu","gathermate gather mate map filter herbs minerals mining ore fishing treasure nodes world map funnel","SystemMinimap","INV_Misc_Herb_10",find="GatherMate in the map menu"},
    {"Herbs and minerals","herbs minerals herb mining ore find herbs find minerals tracking switch switcher gathering herbalism minimap auto","SystemMinimap","INV_Misc_Flower_02",find="Herbs and minerals"},
    {"Buff times","buff buffs debuff debuffs minutes hours seconds time left duration timer countdown numbers target focus stun well rested sleeping bag tooltip exact","SystemBuffTimes","INV_Misc_PocketWatch_01"},
    {"Targeted alert","targeted target targeting me aggro enemy alliance horde player warning alert gank pvp","TargetAlert","Ability_Hunter_SniperShot"},
    {"PvP stats","pvp stats kills deaths win loss wins losses score record kd k/d total enemy players","EnemyStats","Ability_DualWield"},
    {"Marked group players","mark friendly player ninja looter ninja scammer toxic leaver blacklist shitlist block warn group invite trade share guild","FriendMarks","Ability_Warrior_Disarm"},
    {"Sap tracker","sap sapped quick getaway rogue cc crowd control timer duration break","SapTracker","Ability_Sap"},
    {"Spell marks","spell mark marks glow highlight action bar button uptime buff debuff missing running out refresh slice and dice rupture sunder battle shout weakauras proc ready cooldown border","SpellMarks","Ability_Rogue_SliceDice"},
    {"Smart alerts","smart alert dungeon raid item trinket argent dawn commission seal rune scourgestone stratholme scholomance naxxramas plaguelands onyxia scale cloak blackwing lair equip swap","SmartAlerts","INV_Jewelry_Talisman_07"},
    {"Alert stack","alert stack group alerts one place dynamic weakaura grow anchor cards","AlertStack","Spell_ChargePositive"},
    {"Auto release","auto release spirit repop death dead battleground bg graveyard pvp","AutoRelease","Spell_Holy_Resurrection"},
    {"Trinket menu","trinket trinkets swap equip menu cooldown pvp medallion insignia use","Trinkets","INV_Misc_PocketWatch_01"},
    {"Enemy cooldowns","enemy cooldowns omnicd trinket racial blind vanish ice block divine shield psychic scream fear stun used tracker pvp arena battleground","EnemyCooldowns","Spell_Holy_BorrowedTime"},
    {"Diminishing returns","dr diminishing returns crowd control cc stun fear root silence immune pvp arena target of target tot grow direction","Diminish","Spell_Frost_FrostNova"},
    {"Battleground timer","battleground bg queue pop enter timer countdown time left invitation pvp","QueueTimer","INV_Misc_PocketWatch_01"},
    {"Smart interact key","interact target key restedxp rxp quest item keybind one key","SmartKey","INV_Misc_Key_10"},
    {"Cooldown reminders","cooldown racial trinket reminder use elite rare pull blood fury berserking","CooldownReminder","buffs"},
    {"Leveling stats line up","leveling xp align left right center edge move","Leveling","Spell_ChargePositive",find="Line up"},
    {"Eat & Drink macro","food water eat drink mage conjured macro","MacroForge","macros",find="Eat & Drink"},
    {"Hidden macros","hide macro hidden filter blacklist show again restore","MacroHidden","macros"},
    {"PvP macros","pvp macros focus mouseover sap blind polymorph fear kick interrupt counterspell pummel opener cheap shot stance charge intercept ice block powershift arena battleground","MacroPvP","Ability_Warrior_Challange"},
    {"Make room for macros","make room full macro slots delete add all space","MacroSettings","macros",find="Delete Character macros"},
    {"Macro placements","macro action bar placement slots layout profile save","\001profiles","macros"},
    {"Profile for new characters","new character profile alt","\001profiles","profiles"},
    {"Default settings","default reset blizzard fresh start clean profile","\001profiles","reset"},
    -- Single settings on each page (generated from a sweep that opens every
    -- page and lists every control with a tooltip; re-run before releases).
    {"Alert stack: grow","which way the stack grows when more alerts show grow","AlertStack","Spell_ChargePositive",find="Grow",sub="Alert stack"},
    {"Bank and other characters","right click your bag s portrait to see bank from anywhere view only left it for other characters bags and","BagsGeneral","INV_Misc_Bag_09",find="Bank and other characters",sub="Bags"},
    {"Extra buttons on the bag","bank and character buttons next to the sort button extra on bag","BagsGeneral","INV_Misc_Bag_09",find="Extra buttons on the bag",sub="Bags"},
    {"Item counts in tooltips","item counts on tooltips look appearance in","BagsGeneral","INV_Misc_Bag_09",find="Item counts in tooltips",sub="Bags"},
    {"Skip the banker's dialog","some bankers ask what you want first this opens your bank right away hold shift while clicking the banker to see dialog never skips has skip s","BagsGeneral","INV_Misc_Bag_09",find="Skip the banker's dialog",sub="Bags"},
    {"Group buffs: cities","show group notices here in a cities and inns while resting pick as many places you like","BuffGroup","Spell_Holy_PrayerOfFortitude",find="Cities",sub="Group buffs"},
    {"Group buffs: dungeons","show group notices here in a inside five player dungeons pick as many places you like","BuffGroup","Spell_Holy_PrayerOfFortitude",find="Dungeons",sub="Group buffs"},
    {"Group text color","text color of the notice group","BuffGroup","Spell_Holy_PrayerOfFortitude",find="Group text color",sub="Group buffs"},
    {"Group buffs: open world","show group notices here in a away from dungeons raids battlegrounds and cities pick as many places you like open world","BuffGroup","Spell_Holy_PrayerOfFortitude",find="Open world",sub="Group buffs"},
    {"Group buffs: raids","show group notices here in a inside raids pick as many places you like","BuffGroup","Spell_Holy_PrayerOfFortitude",find="Raids",sub="Group buffs"},
    {"Notice layout","how the self and group notices show several missing buffs a list with row for each or one line notice layout","BuffLook","Spell_Holy_MagicalSentry",find="Layout",sub="Look and position"},
    {"Self text color","text color of the notice self","BuffLook","Spell_Holy_MagicalSentry",find="Self text color",sub="Look and position"},
    {"Low-rank exceptions","spells you downrank on purpose no marker alert low rank exceptions","BuffRanks","INV_Misc_Book_07",find="Exceptions",sub="Low ranks"},
    {"Your buffs: cities","show self buff notices here in cities and inns while resting pick as many places you like","BuffReminder","Spell_Holy_WordFortitude",find="Cities",sub="Your buffs"},
    {"Your buffs: dungeons","show self buff notices here inside five player dungeons pick as many places you like","BuffReminder","Spell_Holy_WordFortitude",find="Dungeons",sub="Your buffs"},
    {"Elemental Attractor","in a dungeon use elemental attractor while it s your bags and its magical awareness buff is missing not fight","BuffItems","Spell_Holy_WordFortitude",find="Elemental Attractor",sub="Food and items"},
    {"Low amounts","when each reagent counts as low shows the reagents your spells need and how many you have amounts","BuffItems","Spell_Holy_WordFortitude",find="Low amounts",sub="Food and items"},
    {"Your buffs: open world","show self buff notices here away from dungeons raids battlegrounds and cities pick as many places you like open world","BuffReminder","Spell_Holy_WordFortitude",find="Open world",sub="Your buffs"},
    {"Your buffs: raids","show self buff notices here inside raids pick as many places you like","BuffReminder","Spell_Holy_WordFortitude",find="Raids",sub="Your buffs"},
    {"Reagent reminder","in a city or inn notice when you are low on reagent your spells need candles ankh runes seeds powders so can buy more before leave rogues reminder","BuffItems","Spell_Holy_WordFortitude",find="Reagents",sub="Food and items"},
    {"Self-buff reminders","a notice when one of your buffs is missing hidden in combat on flights and while dead self buff reminders","BuffReminder","Spell_Holy_WordFortitude",find="Self reminders",sub="Your buffs"},
    {"Sleeping bag refresh","when to remind you use the sleeping bag again so stacks never run out refresh","BuffItems","Spell_Holy_WordFortitude",find="Bag refresh",sub="Food and items"},
    {"Stat food reminder","a notice when you lack stat food buff only while carry such reminder","BuffItems","Spell_Holy_WordFortitude",find="Stat food",sub="Food and items"},
    {"Wait for rage, mana or energy","wait until you have the rage mana or energy to cast buff for","BuffReminder","Spell_Holy_WordFortitude",find="Wait for",sub="Your buffs"},
    {"Weapon reminder","weapon reminder","BuffReminder","Spell_Holy_WordFortitude",find="Main hand",sub="Your buffs"},
    {"When to remind","while leveling stops at max level always keeps reminding when to remind","BuffItems","Spell_Holy_WordFortitude",find="Remind",sub="Food and items"},
    {"Your talent tree","each tree keeps its own buff list automatic follows your talents talent","BuffReminder","Spell_Holy_WordFortitude",find="Talent tree",sub="Your buffs"},
    {"Also my group","also thank group members my","Chat","Interface\\GossipFrame\\GossipGossipIcon",find="Also my group",sub="Chat"},
    {"Chat font size","and change the size click number for game s chat font","Chat","Interface\\GossipFrame\\GossipGossipIcon",find="Size",sub="Chat"},
    {"Chat outline","shadow or outline on chat text","Chat","Interface\\GossipFrame\\GossipGossipIcon",find="Outline",sub="Chat"},
    {"Chat tabs","shown hidden or on mouseover chat tabs","Chat","Interface\\GossipFrame\\GossipGossipIcon",find="Chat tabs",sub="Chat"},
    {"Copy button","a button to copy the chat s text","Chat","Interface\\GossipFrame\\GossipGossipIcon",find="Copy button",sub="Chat"},
    {"Input box border","shown hidden or on mouseover input box border","Chat","Interface\\GossipFrame\\GossipGossipIcon",find="Input box border",sub="Chat"},
    {"Side buttons","shown hidden or on mouseover side buttons","Chat","Interface\\GossipFrame\\GossipGossipIcon",find="Side buttons",sub="Chat"},
    {"Social button","shown hidden or on mouseover social button","Chat","Interface\\GossipFrame\\GossipGossipIcon",find="Social button",sub="Chat"},
    {"Big pulls","when 3 or more enemies fight you needs enemy nameplates on big pulls","CooldownReminder","Spell_Nature_TimeStop",find="Big pulls",sub="Cooldown reminders"},
    {"In trouble","when you lose a third of your health in 5 seconds or have an effect cooldown removes like poison for stoneform trouble","CooldownReminder","Spell_Nature_TimeStop",find="In trouble",sub="Cooldown reminders"},
    {"Remind while leveling","while leveling a quiet reminder after about 8 kills without using ready cooldown at most every 5 minutes remind","CooldownReminder","Spell_Nature_TimeStop",find="Remind while leveling",sub="Cooldown reminders"},
    {"Cooldown reminders: sound","play a soft chime with the reminder sound","CooldownReminder","Spell_Nature_TimeStop",find="Sound",sub="Cooldown reminders"},
    {"Tough targets","when your target is elite rare a boss or 3 levels above you tough targets","CooldownReminder","Spell_Nature_TimeStop",find="Tough targets",sub="Cooldown reminders"},
    {"Cast on friendly NPCs","also cast on vendors and other friendly npcs off the wheel zooms over them","CustomKeybinds","mouseover",find="Friendly NPCs",sub="Mouse-wheel casting"},
    {"Dispels in a fight","out of a fight dispel on the wheel only casts when there is something to remove in game hides debuffs from so it can t check cast dispels","CustomKeybinds","mouseover",find="Dispels in a fight",sub="Mouse-wheel casting"},
    {"Enable mouse-wheel casting","turn wheel casting on or off enable mouse","CustomKeybinds","mouseover",find="Wheel casting",sub="Mouse-wheel casting"},
    {"Diminishing returns: focus","icons by your focus s frame","Diminish","Spell_Frost_FrostNova",find="Focus",sub="Diminishing returns"},
    {"Focus grows","which way this row s icons line up from the first one focus grows","Diminish","Spell_Frost_FrostNova",find="Grow",sub="Diminishing returns"},
    {"Diminishing returns: target","icons by your target s frame","Diminish","Spell_Frost_FrostNova",find="Target",sub="Diminishing returns"},
    {"Target grows","which way this row s icons line up from the first one target grows","Diminish","Spell_Frost_FrostNova",find="Grow",sub="Diminishing returns"},
    {"Target of target","icons by the frame of your target s shown when game is on","Diminish","Spell_Frost_FrostNova",find="Target of target",sub="Diminishing returns"},
    {"Target of target grows","which way this row s icons line up from the first one target of grows","Diminish","Spell_Frost_FrostNova",find="Grow",sub="Diminishing returns"},
    {"Diminishing returns: timer","where the countdown to reset shows timer","Diminish","Spell_Frost_FrostNova",find="Timer",sub="Diminishing returns"},
    {"Diminishing returns: yourself","your own dr by frame yourself","Diminish","Spell_Frost_FrostNova",find="Yourself",sub="Diminishing returns"},
    {"Yourself grows","which way this row s icons line up from the first one yourself grows","Diminish","Spell_Frost_FrostNova",find="Grow",sub="Diminishing returns"},
    {"Also in battlegrounds and arenas","keep alerts and the list on in battlegrounds arenas also","EnemyAlerts","Ability_Stealth",find="Also in battlegrounds and arenas",sub="Enemy alerts"},
    {"Also when a rogue or druid disappears","alert when an enemy rogue or druid disappears without dying vanish stealth prowl shadowmeld out of range drops from view","EnemyAlerts","Ability_Stealth",find="Also when a rogue or druid disappears",sub="Enemy alerts"},
    {"Enemy alerts: kill and death tracker","counts your wins and losses against each enemy player kills by you or group who killed shown on their tooltip in the list ft kd lis kill death tracker","EnemyAlerts","Ability_Stealth",find="Kill and death tracker",sub="Enemy alerts"},
    {"Enemy alerts: marked player alerts","red alert when a player you marked shows up purple guildie or friend them players share my marks alerts","EnemyAlerts","Ability_Stealth",find="Marked player alerts",sub="Enemy alerts"},
    {"Screen-edge flash","the screen edges glow briefly with every alert edge flash","EnemyAlerts","Ability_Stealth",find="Screen-edge flash",sub="Enemy alerts"},
    {"Enemy alerts: sound","play the raid warning sound with every alert","EnemyAlerts","Ability_Stealth",find="Sound",sub="Enemy alerts"},
    {"Stealth alerts","alert when an enemy rogue or druid near you uses stealth vanish prowl anyone shadowmeld the shows spell its icon and who alerts","EnemyAlerts","Ability_Stealth",find="Stealth alerts",sub="Enemy alerts"},
    {"Enemy cooldowns: bar","a movable bar with every enemy s used cooldowns","EnemyCooldowns","Spell_Holy_BorrowedTime",find="Bar",sub="Enemy cooldowns"},
    {"Enemy cooldowns: grow","where new enemies are added the bar itself never moves grow","EnemyCooldowns","Spell_Holy_BorrowedTime",find="Grow",sub="Enemy cooldowns"},
    {"Icons on target frame","also show your target s used cooldowns as icons by the frame on","EnemyCooldowns","Spell_Holy_BorrowedTime",find="Icons on target frame",sub="Enemy cooldowns"},
    {"Enemy cooldowns: name","where the enemy s name shows its size follows icon","EnemyCooldowns","Spell_Holy_BorrowedTime",find="Name",sub="Enemy cooldowns"},
    {"Enemy cooldowns: place","where the icons sit by your target s frame or turn on preview and drag them they follow place","EnemyCooldowns","Spell_Holy_BorrowedTime",find="Place",sub="Enemy cooldowns"},
    {"Enemy cooldowns: track","where enemy cooldowns are tracked track","EnemyCooldowns","Spell_Holy_BorrowedTime",find="Track",sub="Enemy cooldowns"},
    {"Marked players: marked player alerts","red alert when a player you marked shows up alerts","EnemyMarks","Ability_Hunter_SniperShot",find="Marked player alerts",sub="Marked players"},
    {"Marks shared with me","a purple alert when you see player guildie or friend marked with their name and reason needs alerts on the same spot size sound marks from guild friends","EnemyMarks","Ability_Hunter_SniperShot",find="Marks shared with me",sub="Marked players"},
    {"Show the mark in tooltips","show marked and your reason on their tooltip the mark in tooltips","EnemyMarks","Ability_Hunter_SniperShot",find="Show the mark in tooltips",sub="Marked players"},
    {"Nearby enemies: anchor to","which way the list grows it never moves when you pick one anchor to","EnemyNearby","INV_Misc_Spyglass_02",find="Anchor to",sub="Nearby enemies"},
    {"Nearby enemies: keep for","how long a player stays in the list keep for","EnemyNearby","INV_Misc_Spyglass_02",find="Keep for",sub="Nearby enemies"},
    {"Kills and deaths","count your kills and deaths against each player show them when you point at a name in the list same tracker as pvp stats","EnemyNearby","INV_Misc_Spyglass_02",find="Kills and deaths",sub="Nearby enemies"},
    {"Show when no one is near","keep the empty list on screen show when no one is near","EnemyNearby","INV_Misc_Spyglass_02",find="Show when no one is near",sub="Nearby enemies"},
    {"Nearby enemies: title bar","when the title bar shows","EnemyNearby","INV_Misc_Spyglass_02",find="Title bar",sub="Nearby enemies"},
    {"PvP stats: kill and death tracker","count your wins and losses against each enemy player kill death tracker","EnemyStats","Ability_DualWield",find="Kill and death tracker",sub="PvP stats"},
    {"PvP stats: order","how the list is sorted order","EnemyStats","Ability_DualWield",find="Order",sub="PvP stats"},
    {"Honorable kills on the PvP window","honorable kills hk honor total today world battleground statistics pvp window tab count","EnemyStats","Ability_DualWield",find="Show on the PvP window",sub="PvP stats"},
    {"Flight timer: font","the font of flight timer","FlightTimer","generic",find="Font",sub="Flight timer"},
    {"Flight timer: outline","a dark edge so the text stays readable outline","FlightTimer","generic",find="Outline",sub="Flight timer"},
    {"Progress bar","a thin bar under the timer that fills as flight goes on in text color shows when time is known progress","FlightTimer","generic",find="Progress bar",sub="Flight timer"},
    {"Flight timer: text color","the color of flight timer s text and bar your class or a you pick","FlightTimer","generic",find="Text color",sub="Flight timer"},
    {"Font: action bars","key bindings stack counts and macro names on action bars","FontManager","fonts",find="Action bars",sub="Fonts"},
    {"Apply font to all areas","use this font everywhere sizes and outlines stay apply to all areas","FontManager","fonts",find="Apply selected font to all",sub="Fonts"},
    {"Font: main-hand swing","the swing timer s text main hand","FontManager","fonts",find="Main-hand swing",sub="Fonts"},
    {"Font: off-hand swing","the swing timer s text off hand","FontManager","fonts",find="Off-hand swing",sub="Fonts"},
    {"Font: quest objectives","quest tracker titles and objectives","FontManager","fonts",find="Quest objectives",sub="Fonts"},
    {"Font: quest text","quest titles and text","FontManager","fonts",find="Quest text",sub="Fonts"},
    {"Font: ranged swing","the swing timer s text ranged","FontManager","fonts",find="Ranged swing",sub="Fonts"},
    {"Font: RestedXP","the restedxp guide when installed","FontManager","fonts",find="RestedXP",sub="Fonts"},
    {"Font: scrolling combat text","scrolling combat text around you turn it on in game settings","FontManager","fonts",find="Scrolling combat text",sub="Fonts"},
    {"Font: tooltips","tooltip text tooltips","FontManager","fonts",find="Tooltips",sub="Fonts"},
    {"Font: unit frame hits","damage numbers on your player and pet portraits unit frame hits","FontManager","fonts",find="Unit frame hits",sub="Fonts"},
    {"Font: unit frame text","names and numbers on unit frames frame text","FontManager","fonts",find="Unit frame text",sub="Fonts"},
    {"Font: world damage/healing","damage numbers above characters relog after changing world healing","FontManager","fonts",find="World damage/healing",sub="Fonts"},
    {"Marked group players: in the alert stack","on the warning shows with forevertools other alerts screen info alert stack off a card of its own that you move yourself in","FriendMarks","Ability_Warrior_Disarm",find="In the alert stack",sub="Marked group players"},
    {"Share with your group","forevertools users in your group are told about marks on players it reason and note never the player you marked share with","FriendMarks","Ability_Warrior_Disarm",find="Share with your group",sub="Marked group players"},
    {"Share with your guild","forevertools users in your guild are told when they group with invited by or trade a player you marked reason and note share","FriendMarks","Ability_Warrior_Disarm",find="Share with your guild",sub="Marked group players"},
    {"Show on their tooltip","marked the reason and note on their tooltip show","FriendMarks","Ability_Warrior_Disarm",find="Show on their tooltip",sub="Marked group players"},
    {"Warn me about others' marks","a warning when another forevertools user in your group or guild marked the player kept only while you play warn me about others marks","FriendMarks","Ability_Warrior_Disarm",find="Warn me about others' marks",sub="Marked group players"},
    {"When they invite you","a warning when marked player invites you to group before accept they invite","FriendMarks","Ability_Warrior_Disarm",find="When they invite you",sub="Marked group players"},
    {"When they join your group","a warning when marked player is in your group or joins it they join","FriendMarks","Ability_Warrior_Disarm",find="When they join your group",sub="Marked group players"},
    {"When they trade with you","a warning when marked player opens trade with you they","FriendMarks","Ability_Warrior_Disarm",find="When they trade with you",sub="Marked group players"},
    {"Extra game options: camera","camera and screenshot options","GameTweaks","INV_Misc_Spyglass_03",find="Camera",sub="Extra game options"},
    {"Extra game options: distance","show the distance options","GameTweaks","INV_Misc_Spyglass_03",find="Distance",sub="Extra game options"},
    {"Extra game options: graphics","show the graphics options","GameTweaks","INV_Misc_Spyglass_03",find="Graphics",sub="Extra game options"},
    {"Also when alone","show the bar when you are not in a group also alone","Interrupts","Ability_Kick",find="Also when alone",sub="Interrupt bar"},
    {"Interrupt bar: grow","which way new rows are added the bar itself never moves grow","Interrupts","Ability_Kick",find="Grow",sub="Interrupt bar"},
    {"Interrupt bar font","font size and outline of the bar opens fonts interrupt","Interrupts","Ability_Kick",find="Interrupt bar font",sub="Interrupt bar"},
    {"Interrupt bar: message","click to write your own you can use spell interrupt kick target who kicked the stopped fireball example on targ message","Interrupts","Ability_Kick",find="Message",sub="Interrupt bar"},
    {"Say it in chat","when you use your interrupt say so in the chat pick works with or without bar and other forevertools users game holds back addon i it","Interrupts","Ability_Kick",find="Say it in chat",sub="Interrupt bar"},
    {"Interrupt bar: when","pick when it is said alone in a party raid battleground any mix last the list only really stops cast","Interrupts","Ability_Kick",find="When",sub="Interrupt bar"},
    {"When to show","when the bar shows to show","Interrupts","Ability_Kick",find="Show",sub="Interrupt bar"},
    {"Your own row","also show your own interrupt in the bar row","Interrupts","Ability_Kick",find="Your own row",sub="Interrupt bar"},
    {"Bags and bank apart","show where bags bank or worn and apart","ItemCounts","INV_Misc_Gem_01",find="Bags and bank apart",sub="Item counts"},
    {"Empty line before","an empty line before the counts","ItemCounts","INV_Misc_Gem_01",find="Empty line before",sub="Item counts"},
    {"Full character names","first and last names alts need one login full character","ItemCounts","INV_Misc_Gem_01",find="Full character names",sub="Item counts"},
    {"Guild bank","include the guild bank read when you open it","ItemCounts","INV_Misc_Gem_01",find="Guild bank",sub="Item counts"},
    {"Only while Shift is held","show counts only while holding shift is held","ItemCounts","INV_Misc_Gem_01",find="Only while Shift is held",sub="Item counts"},
    {"Item counts: place","where the counts show place","ItemCounts","INV_Misc_Gem_01",find="Place",sub="Item counts"},
    {"Recipes: known by","on recipes patterns plans formulas next to the name a check mark for your characters with that profession who know it cross those don t yet known by","ItemCounts","INV_Misc_Gem_01",find="Known by",sub="Item counts"},
    {"Item counts: show","each character a total or both show","ItemCounts","INV_Misc_Gem_01",find="Show",sub="Item counts"},
    {"This character too","include the character you play this too","ItemCounts","INV_Misc_Gem_01",find="This character too",sub="Item counts"},
    {"Leveling stats: background","a rounded background behind the stats","Leveling","Spell_ChargePositive",find="Background",sub="Leveling stats"},
    {"Leveling stats: background color","background color","Leveling","Spell_ChargePositive",find="Background color",sub="Leveling stats"},
    {"Kills to level","show kills to level example 27","Leveling","Spell_ChargePositive",find="Kills to level",sub="Leveling stats"},
    {"Leveling stats: layout","each stat on its own line or all one layout","Leveling","Spell_ChargePositive",find="Layout",sub="Leveling stats"},
    {"Rested XP","show rested xp example 5 000","Leveling","Spell_ChargePositive",find="Rested XP",sub="Leveling stats"},
    {"Time to level","show time to level example in 42m","Leveling","Spell_ChargePositive",find="Time to level",sub="Leveling stats"},
    {"XP bar tooltip","add your stats to the xp bar tooltip","Leveling","Spell_ChargePositive",find="XP bar tooltip",sub="Leveling stats"},
    {"XP per hour","show xp per hour example 8 2k h","Leveling","Spell_ChargePositive",find="XP per hour",sub="Leveling stats"},
    {"XP progress","show xp progress example 12 340 45 000 27","Leveling","Spell_ChargePositive",find="XP progress",sub="Leveling stats"},
    {"Other classes: class","another class s macros for an alt","MacroOther","classes",find="Class",sub="Other classes"},
    {"Confirm replacing poisons","rogues when a weapon already has poison the game asks if you want to replace it on macros click yes for they get line staticpop confirm replacing poisons","MacroSettings","INV_Misc_Wrench_01",find="Replace poisons without asking",sub="Settings"},
    {"Mouseover for all macros","cast on the unit under your mouse and keep target melee strikes stay also turn mouseover in game s settings for all macros","MacroSettings","INV_Misc_Wrench_01",find="Mouseover for all macros",sub="Settings"},
    {"Save to","character this s tab general shared by all class and race macros go to save","MacroSettings","INV_Misc_Wrench_01",find="Save to",sub="Settings"},
    {"Drag them any time","drag title bars any time without move windows now them","MoveWindows","Ability_Hunter_Pathfinding",find="Drag them any time",sub="Move game windows"},
    {"World refresh notice","a bar on the world refresh in n minutes notice that fills as nears while you move windows an example of shows so can drag it","MoveWindows","Ability_Hunter_Pathfinding",find="World refresh progress bar",sub="Move game windows"},
    {"Game's order","the game s own order","PersonalResource","Ability_Rogue_SliceDice",find="Use the game's order",sub="Game resource bars"},
    {"Game resource bars: text","which text this bar shows","PersonalResource","Ability_Rogue_SliceDice",find="Extra power bar",sub="Game resource bars"},
    {"Line up","which side the counter lines up on line","QualityOfLife","INV_Gizmo_01",find="Line up",sub="FPS counter"},
    {"Battlegrounds: look","bar or text look","QueueTimer","INV_Misc_PocketWatch_01",find="Look",sub="Battlegrounds"},
    {"Wait if I can resurrect myself","don t release when you can come back yourself soulstone reincarnation wait if i resurrect myself","QueueTimer","INV_Misc_PocketWatch_01",find="Wait if I can resurrect myself",sub="Battlegrounds"},
    {"Rare alerts: alert sound","choosing a sound plays it alert","RareAlert","INV_Misc_Head_Dragon_01",find="Soft chime",sub="Rare alerts"},
    {"Rare alerts: glow color","glow color around the notice","RareAlert","INV_Misc_Head_Dragon_01",find="Glow color",sub="Rare alerts"},
    {"Rare alerts: hide after","how long the notice stays click it to dismiss hide after","RareAlert","INV_Misc_Head_Dragon_01",find="Hide after",sub="Rare alerts"},
    {"Rare alerts: sound","also play a sound at your master volume","RareAlert","INV_Misc_Head_Dragon_01",find="Sound",sub="Rare alerts"},
    {"First Sap's marker","click for the next marker right one before first sap s","SapTracker","Ability_Sap",find="First",sub="Sap tracker"},
    {"Sap tracker: in the alert stack","on it shows with forevertools other alerts in one place screen info alert stack at the s size off a card of its own that you move yourself","SapTracker","Ability_Sap",find="In the alert stack",sub="Sap tracker"},
    {"Mark whom you Sap","puts a target marker on the player you sap unless they already have one second at same time gets your group sees it too in mark whom","SapTracker","Ability_Sap",find="Mark whom you Sap",sub="Sap tracker"},
    {"Second Sap's marker (Quick Getaway)","click for the next marker right one before second sap s quick getaway","SapTracker","Ability_Sap",find="Second",sub="Sap tracker"},
    {"Sound when a Sap breaks","a warning sound when sap you can see breaks early","SapTracker","Ability_Sap",find="Sound when a Sap breaks",sub="Sap tracker"},
    {"Sell marked items","sell marked items at merchants","SellMarks","INV_Misc_Coin_01",find="Sell marked items",sub="Always-sell marks"},
    {"Who the marks are for","one list for the account or per character who marks are","SellMarks","INV_Misc_Coin_01",find="Marks are for",sub="Always-sell marks"},
    {"Also in the Plaguelands","the argent dawn trinket alert in western and eastern plaguelands too where scourgestones drop also","SmartAlerts","INV_Jewelry_Talisman_07",find="Also in the Plaguelands",sub="Smart alerts"},
    {"Argent Dawn trinket","in stratholme scholomance and naxxramas when an argent dawn trinket rune of the seal or commission is your bags but not wor","SmartAlerts","INV_Jewelry_Talisman_07",find="Argent Dawn trinket",sub="Smart alerts"},
    {"Smart alerts: in the alert stack","on it shows with forevertools other alerts in one place screen info alert stack at the s size off a card of its own that you move yourself","SmartAlerts","INV_Jewelry_Talisman_07",find="In the alert stack",sub="Smart alerts"},
    {"Onyxia Scale Cloak","in blackwing lair when onyxia scale cloak is your bags but not worn click the card to equip it","SmartAlerts","INV_Jewelry_Talisman_07",find="Onyxia Scale Cloak",sub="Smart alerts"},
    {"Smart alerts: sound","a warning sound when the card shows","SmartAlerts","INV_Jewelry_Talisman_07",find="Sound",sub="Smart alerts"},
    {"Swap back when you leave","after you leave a card to equip what the item replaced when equipped it from alert swap back","SmartAlerts","INV_Jewelry_Talisman_07",find="Swap back when you leave",sub="Smart alerts"},
    {"Ask on new characters","on a new character ask once to use the role keys you set up on your other characters","SpellBinds","INV_Misc_Key_13",find="Ask on new characters",sub="Spell binds"},
    {"Show on screen","a small bar with your role spells keys and cooldowns move it elements show on screen","SpellBinds","INV_Misc_Key_13",find="Show on screen",sub="Spell binds"},
    {"Ask when I add a suggested spell","when you put one of your class s suggested spells on bars like slice and dice ask once whether to mark it i add a spell","SpellMarks","Ability_Rogue_SliceDice",find="Ask when I add a suggested spell",sub="Spell marks"},
    {"Fade in and out","marks fade in when they come on and out go instead of popping","SpellMarks","Ability_Rogue_SliceDice",find="Fade in and out",sub="Spell marks"},
    {"Time left outline","spell marks buff time left outline border shrinks draws back uptime duration running out","SpellMarks","Spell_Holy_BorrowedTime",find="Time left outline",sub="Spell marks"},
    {"Time left outline for one mark","spell mark edit one ability outline time left per mark on off","SpellMarks","Spell_Holy_BorrowedTime",find="Your marks",sub="Spell marks: click a mark"},
    {"Hide while","no marks at all while one of these is true every mark follows this hide","SpellMarks","Ability_Rogue_SliceDice",find="Hide while",sub="Spell marks"},
    {"Targeted alert: background","a dark box behind the text off only and icon background","TargetAlert","Ability_Hunter_SniperShot",find="Background",sub="Targeted alert"},
    {"Targeted alert: color","the color of text and border","TargetAlert","Ability_Hunter_SniperShot",find="Color",sub="Targeted alert"},
    {"Targeted alert: flash","the box s border flashes when someone new targets you flash","TargetAlert","Ability_Hunter_SniperShot",find="Flash when someone new targets you",sub="Targeted alert"},
    {"Targeted alert: in the alert stack","on it shows with forevertools other alerts in one place screen info alert stack at the s size off a box of its own that you move yourself","TargetAlert","Ability_Hunter_SniperShot",find="In the alert stack",sub="Targeted alert"},
    {"Targeted alert: show their names","up to three names in class colors under the count off only a smaller box show their","TargetAlert","Ability_Hunter_SniperShot",find="Show their names",sub="Targeted alert"},
    {"Targeted alert: sound","a warning sound when someone new targets you","TargetAlert","Ability_Hunter_SniperShot",find="Sound",sub="Targeted alert"},
    {"Warn again about the same player","sound and flash only once per player again when they target you after this long without doing it the box always shows who targets now warn about same","TargetAlert","Ability_Hunter_SniperShot",find="Warn again about the same player",sub="Targeted alert"},
    {"Targeted alert: where","open world not in battlegrounds or arenas where everyone targets you everywhere there too","TargetAlert","Ability_Hunter_SniperShot",find="Where",sub="Targeted alert"},
    {"Threat meter: background","a rounded background behind the threat","Threat","Spell_Nature_Reincarnation",find="Background",sub="Threat meter"},
    {"Threat meter: background color","background color","Threat","Spell_Nature_Reincarnation",find="Background color",sub="Threat meter"},
    {"Threat meter: font","the font of threat","Threat","Spell_Nature_Reincarnation",find="Font",sub="Threat meter"},
    {"Threat meter: outline","a dark edge so the text stays readable outline","Threat","Spell_Nature_Reincarnation",find="Outline",sub="Threat meter"},
    {"Threat meter: show","when the meter shows always shown on this page show","Threat","Spell_Nature_Reincarnation",find="Show",sub="Threat meter"},
    {"Threat % above target","your threat above target turns yellow orange and red near aggro","Threat","Spell_Nature_Reincarnation",find="Threat % above target",sub="Threat meter"},
    {"Threat meter font","font of the threat meter opens fonts","Threat","Spell_Nature_Reincarnation",find="Threat meter font",sub="Threat meter"},
    {"Threat meter: updates","how often the meter and threat update at most faster is smoother but uses more of your pc 10 times a second can cause lag in big raids updates","Threat","Spell_Nature_Reincarnation",find="Updates",sub="Threat meter"},
    {"Threat meter: where","where the meter and threat above your target show always shown on this page","Threat","Spell_Nature_Reincarnation",find="Where",sub="Threat meter"},
    {"Name line size","and change the size click number for game s name line","Tooltip","INV_Misc_Note_01",find="Default",sub="Tooltip"},
    {"Other lines size","and change the size click number for game s other lines","Tooltip","INV_Misc_Note_01",find="Default",sub="Tooltip"},
    {"Target line size","and change the size click number for game s target line","Tooltip","INV_Misc_Note_01",find="Default",sub="Tooltip"},
    {"Tooltip health bar","small health bar under unit tooltips tooltip","Tooltip","INV_Misc_Note_01",find="Tooltip health bar",sub="Tooltip"},
    {"Air totem color","the circle color for your air totems totem","Totems","Spell_Nature_StoneSkinTotem",find="Air totem color",sub="Totems"},
    {"Earth totem color","the circle color for your earth totems totem","Totems","Spell_Nature_StoneSkinTotem",find="Earth totem color",sub="Totems"},
    {"Fire totem color","the circle color for your fire totems totem","Totems","Spell_Nature_StoneSkinTotem",find="Fire totem color",sub="Totems"},
    {"Left-behind warning","the totem s icon pulses red when you are too far from it right click to remove left behind warning","Totems","Spell_Nature_StoneSkinTotem",find="Left-behind warning",sub="Totems"},
    {"Totem range on minimap","a circle on the minimap for each totem s 30 yard reach not in dungeons and raids range","Totems","Spell_Nature_StoneSkinTotem",find="Totem range on minimap",sub="Totems"},
    {"Water totem color","the circle color for your water totems totem","Totems","Spell_Nature_StoneSkinTotem",find="Water totem color",sub="Totems"},
    {"Trade window button","a small trade log button just under the trade window on","TradeLog","INV_Misc_Note_02",find="Trade window button",sub="Trade log"},
    {"Trinket menu: grows","which way more buttons add on a second trinket another slot so the first one stays put saved for this character like position grows","Trinkets","generic",find="Grows",sub="Trinket menu"},
    {"Hide empty slots","no button for a slot when you have nothing it worn or in your bags hide empty slots","Trinkets","generic",find="Hide empty slots",sub="Trinket menu"},
    {"Trinket menu: layout","side by or one above the other layout","Trinkets","generic",find="Layout",sub="Trinket menu"},
    {"Show on mouseover","invisible until you point at them they still work show on mouseover","Trinkets","generic",find="Show on mouseover",sub="Trinket menu"},
    {"Trinket menu: slots","which gear gets a button new ones go at the end of row change order below slots","Trinkets","generic",find="Slots",sub="Trinket menu"},
    {"All unit frames","turn all three on or off unit frames","UnitColors","generic",find="Enable all unit frames",sub="Unit frames"},
    {"Focus class colors","color the focus health bar by class colors","UnitColors","generic",find="Focus class colors",sub="Unit frames"},
    {"Party class colors","party and raid colors are set in edit mode click to open it class","UnitColors","generic",find="Party and raid",sub="Unit frames"},
    {"Player class colors","color the player health bar by class colors","UnitColors","generic",find="Player class colors",sub="Unit frames"},
    {"Target class colors","color the target health bar by class colors","UnitColors","generic",find="Target class colors",sub="Unit frames"},
}
-- Every setting on the System pages too, by its own name: opens its page
-- and points at it. Added once, the first time you search.
-- Two names that only differ in case or punctuation are the same entry
-- ("LayerSwap hosting" and "LayerSwap: hosting").
local function norm(label) return (label:lower():gsub("[^%w]","")) end
local function known(label)
    label=norm(label)
    for _,e in ipairs(index) do if norm(e[1])==label then return true end end
end
function Search:AddPageSettings()
    if self.pagesAdded then return end
    self.pagesAdded=true
    -- Every page in the menu groups, by its own title.
    for _,hub in ipairs(FT.hubs or {}) do
        for _,page in ipairs(hub.pages or {}) do
            local module,title,icon=page[1],page[2],page[3]
            if type(title)=="string" and type(module)=="string" and not known(title) then
                index[#index+1]={title,(hub.title or ""):lower(),module,type(icon)=="string" and icon or "generic",sub=hub.title}
            end
        end
    end
    -- Each game option on Extra game options, by its name and help text.
    local G=FT.modules.GameTweaks
    for _,o in ipairs(G and G.options or {}) do
        if type(o.title)=="string" and not known(o.title) then
            index[#index+1]={o.title,((o.tip or "").." "..(o.cvar or "").." game option"):lower(),"GameTweaks",o.icon or "INV_Misc_Spyglass_03",find=o.title,tab=o.section,sub="Extra game options"}
        end
    end
    -- Ready-made macros (Generic), by name: opens Macros.
    local M=FT.modules.MacroForge
    local okG,generic=pcall(function() return M and M:GenericEntries() end)
    for _,e in ipairs(okG and type(generic)=="table" and generic or {}) do
        if type(e.name)=="string" and not known(e.name.." macro") then
            index[#index+1]={e.name.." macro",("macro generic "..(e.note or "")):lower(),"MacroGeneric","macros",find=e.name,sub="Macros"}
        end
    end
    local okP,pvpList=pcall(function() return M and M.PvPSharedEntries and M:PvPSharedEntries() end)
    for _,e in ipairs(okP and type(pvpList)=="table" and pvpList or {}) do
        if type(e.name)=="string" and not known(e.name.." macro") then
            index[#index+1]={e.name.." macro",("macro pvp "..(e.note or "")):lower(),"MacroPvP","macros",find=e.name,sub="Macros"}
        end
    end
    local sys=FT.modules.System
    for _,page in ipairs(sys and sys.pages or {}) do
        for _,item in ipairs(page.items or {}) do
            local label=type(item[2])=="string" and item[2]~="Preview" and item[2]
            -- Another class's setting (Poised on a warrior) is not offered.
            if label and item.only then local _,class=UnitClass("player"); if class and not item.only[class] then label=nil end end
            if label and item.guild and not FT:InGuildPortal() then label=nil end
            if label then
                if not known(label) then index[#index+1]={label,(type(item[4])=="string" and item[4]:lower() or "").." "..(page.title or ""):lower(),page.key,item[3] or "generic",find=label,sub=page.title} end
            end
        end
    end
end
function Search:Results(query)
    self:AddPageSettings()
    query=(query or ""):lower():gsub("^%s+",""):gsub("%s+$","")
    if query=="" then return {} end
    local starts,contains={},{}
    for i,entry in ipairs(index) do
      -- Another class's page never shows (Totems on a warrior), nor another
      -- class's single setting (entries with only={CLASS=true}).
      if FT:ForMyClass(entry[3]) and (not entry.only or entry.only[select(2,UnitClass("player")) or ""]) and (not entry.guild or FT:InGuildPortal()) then
        local label=entry[1]:lower()
        -- The same icon as the page has in its group's list.
        local hub,at=FT:HubOf(entry[3])
        local pageIcon=hub and hub.pages[at] and hub.pages[at][3]
        if type(pageIcon)=="function" then pageIcon=pageIcon() end
        local icon=FT:IconPath(pageIcon or entry[4])
        local item={value=i,label=entry[1],icon=icon,tooltip=entry.sub and ("In "..entry.sub) or nil}
        if label:sub(1,#query)==query then starts[#starts+1]=item
        elseif label:find(query,1,true) or entry[2]:find(query,1,true) then contains[#contains+1]=item end
      end
    end
    for _,item in ipairs(contains) do starts[#starts+1]=item end
    return starts
end
function Search:Open(i)
    local entry=index[i]; if not entry then return end
    self.box:SetText(""); self.box:ClearFocus()
    if entry[3]=="\001profiles" then profiles() else FT:OpenModule(entry[3]) end
    -- Point at the setting itself: scroll to it and flash a gold frame.
    local find=entry.find or entry[1]
    C_Timer.After(.15,function()
        local m=FT.modules[entry[3]]
        local root=(m and m.frame) or (entry[3]=="\001profiles" and FT.modules.Profiles and FT.modules.Profiles.frame)
        if entry.tab and m and m.ShowSection then m:ShowSection(entry.tab) end
        if root and root:IsShown() then FT:FocusSetting(root,find) end
    end)
end
function Search:Show()
    local menu=FT.choiceMenu
    if menu and menu:IsShown() and menu.owner==self.box then menu:Hide() end
    self.results=self:Results(self.box:GetText())
    if #self.results==0 then
        self.none:SetShown(self.box:GetText()~="")
        return
    end
    self.none:Hide()
    FT:ShowChoices(self.box)
end
function Search:Attach(home)
    if self.box then return end
    local box=CreateFrame("EditBox",nil,home)
    self.box=box; box.alwaysIcons=true -- every result shows its page icon, also when they share one
    box:SetSize(220,26); box:SetPoint("TOPLEFT",24,-54)
    box:SetFont(FT.bodyFont,13,""); box:SetAutoFocus(false); box:SetTextInsets(26,24,0,0)
    FT:Panel(box); FT:Paint(box,{0.05,0.04,0.03,1},{0.29,0.24,0.15,1})
    local icon=box:CreateTexture(nil,"ARTWORK"); icon:SetSize(14,14); icon:SetPoint("LEFT",8,0)
    icon:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
    local placeholder=FT:Label(box,"Search settings",13); placeholder:SetPoint("LEFT",26,0); placeholder:SetTextColor(.6,.55,.46)
    self.none=FT:Label(home,"No matches",12); self.none:SetPoint("LEFT",box,"RIGHT",10,0); self.none:SetTextColor(.66,.59,.48); self.none:Hide()
    box.options=function() return self.results or {} end
    box.onSelect=function(value) self:Open(value) end
    box.menuWidth=300
    -- Ways out: the X in the box, Escape, a right-click on the box, or a
    -- click anywhere else in the window.
    local clear=CreateFrame("Button",nil,box); clear:SetSize(18,18); clear:SetPoint("RIGHT",-4,0)
    clear.tex=clear:CreateTexture(nil,"ARTWORK"); clear.tex:SetAllPoints(); clear.tex:SetTexture("Interface\\Buttons\\UI-StopButton")
    clear:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight","ADD")
    clear:Hide()
    function self:Clear()
        local menu=FT.choiceMenu
        if menu and menu:IsShown() and menu.owner==box then menu:Hide() end
        box:SetText(""); box:ClearFocus(); self.none:Hide()
    end
    clear:SetScript("OnClick",function() self:Clear() end)
    FT:Tooltip(clear,"Clear search","Or press Escape, right-click the box, or click anywhere else in the window.")
    box:SetScript("OnMouseUp",function(_,button) if button=="RightButton" then self:Clear() end end)
    home:HookScript("OnMouseDown",function() if box:GetText()~="" then self:Clear() end end)
    box:SetScript("OnTextChanged",function(owner)
        local empty=owner:GetText()==""
        placeholder:SetShown(empty); clear:SetShown(not empty)
        self:Show()
    end)
    box:SetScript("OnEnterPressed",function() if self.results and self.results[1] then if FT.choiceMenu then FT.choiceMenu:Hide() end; self:Open(self.results[1].value) end end)
    box:SetScript("OnEscapePressed",function() self:Clear() end)
    home:HookScript("OnHide",function() box:SetText(""); box:ClearFocus() end)
    FT:Tooltip(box,"Search settings","Type a feature or setting, for example \"dark mode\", \"repair\" or \"xp\". Press Enter to open the first result. Clear it with the X, Escape or a right-click.")
end
FT:RegisterModule("Search",Search)
