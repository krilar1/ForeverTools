local _, KT = ...

local MacroForge = {
    selectedRank = "max",
    selectedMacro = nil,
    scope = "character",
    filter = "mine",
    mouseover = false,
}

-- Add future utilities as their own module files; Macro Forge owns only macro data and UI.
local classMacros = {
    Druid = {
        {"Healing Touch", 11, "friendly", "spell_nature_healingtouch"}, {"Rejuvenation", 11, "friendly", "spell_nature_rejuvenation"}, {"Regrowth", 9, "friendly", "spell_nature_resistnature"}, {"Moonfire", 12, nil, "spell_nature_starfall"}, {"Entangling Roots", 6, nil, "spell_nature_stranglevines"}, {"Faerie Fire", 4, nil, "spell_nature_faeriefire"}, {"Bash", 3, "startattack", "ability_druid_bash"}, {"Maul", 9, "startattack", "ability_druid_maul"}, {"Swipe", 5, "startattack", "inv_misc_monsterclaw_03"}, {"Rake", 4, "startattack", "ability_druid_disembowel"}, {"Rip", 6, "startattack", "ability_ghoulfrenzy"}, {"Shred", 6, "startattack", "spell_shadow_vampiricaura"}, {"Ferocious Bite", 6, "startattack", "ability_druid_ferociousbite"}, {"Bear Form", 1, "self", "ability_racial_bearform"}, {"Cat Form", 1, "self", "ability_druid_catform"}, {"Travel Form", 1, "self", "ability_druid_travelform"}, {"Prowl", 3, "self", "ability_druid_disembowel"},
    },
    Hunter = {
        {"Arcane Shot", 8, nil, "ability_impalingbolt"}, {"Aimed Shot", 6, nil, "inv_spear_07"}, {"Serpent Sting", 9, nil, "ability_hunter_quickshot"}, {"Concussive Shot", 1, nil, "spell_frost_stun"}, {"Multi-Shot", 5, nil, "ability_upgrademoonglaive"}, {"Freezing Trap", 3, nil, "spell_frost_chainsofice"}, {"Wing Clip", 3, "startattack", "ability_rogue_trip"}, {"Raptor Strike", 8, "startattack", "ability_meleedamage"}, {"Mongoose Bite", 4, "startattack", "ability_hunter_swiftstrike"}, {"Aspect of the Hawk", 1, "self", "spell_nature_ravenform"}, {"Aspect of the Cheetah", 1, "self", "ability_mount_jungletiger"}, {"Aspect of the Pack", 1, "self", "ability_mount_jungletiger"}, {"Pet Attack", 1, "self", "ability_hunter_beastcall"},
    },
    Mage = {
        {"Fireball", 12, nil, "spell_fire_fireball02"}, {"Frostbolt", 11, nil, "spell_frost_frostbolt02"}, {"Arcane Missiles", 8, nil, "spell_nature_starfall"}, {"Polymorph", 4, nil, "spell_nature_polymorph"}, {"Counterspell", 1, nil, "spell_frost_iceshock"}, {"Fire Blast", 7, nil, "spell_fire_fireball"}, {"Scorch", 7, nil, "spell_fire_soulburn"}, {"Blink", 1, "self", "spell_arcane_blink"}, {"Frost Nova", 4, nil, "spell_frost_frostnova"}, {"Ice Block", 1, "self", "spell_frost_frost"}, {"Mana Shield", 6, "self", "spell_shadow_detectlesserinvisibility"},
    },
    Paladin = {
        {"Holy Light", 11, "friendly", "spell_holy_holybolt"}, {"Flash of Light", 7, "friendly", "spell_holy_flashheal"}, {"Blessing of Might", 7, "friendly", "spell_holy_fistofjustice"}, {"Blessing of Wisdom", 6, "friendly", "spell_holy_sealofwisdom"}, {"Blessing of Protection", 3, "friendly", "spell_holy_sealofprotection"}, {"Blessing of Freedom", 1, "friendly", "spell_holy_sealofvalor"}, {"Blessing of Kings", 1, "friendly", "spell_magic_magearmor"}, {"Blessing of Sacrifice", 1, "friendly", "spell_holy_sealofsacrifice"}, {"Purify", 1, "friendly", "spell_holy_purify"}, {"Cleanse", 1, "friendly", "spell_holy_renew"}, {"Lay on Hands", 3, "friendly", "spell_holy_layonhands"}, {"Redemption", 5, "friendly", "spell_holy_resurrection"}, {"Judgement", 6, "startattack", "spell_holy_righteousfury"}, {"Hammer of Justice", 4, "startattack", "spell_holy_sealofmight"}, {"Holy Strike", 1, "startattack", "classicon_paladin"}, {"Seal of Righteousness", 8, "self", "ability_thunderbolt"}, {"Seal of Command", 5, "self", "ability_warrior_innerrage"}, {"Seal of Wisdom", 5, "self", "spell_holy_sealofwisdom"}, {"Seal of Light", 4, "self", "spell_holy_healingaura"}, {"Consecration", 5, nil, "spell_holy_innerfire"}, {"Divine Shield", 2, "self", "spell_holy_divineshield"}, {"Divine Intervention", 1, "friendly", "spell_holy_divineintervention"},
    },
    Priest = {
        {"Lesser Heal", 3, "friendly", "spell_holy_lesserheal"}, {"Heal", 4, "friendly", "spell_holy_heal"}, {"Flash Heal", 7, "friendly", "spell_holy_flashheal"}, {"Renew", 10, "friendly", "spell_holy_renew"}, {"Power Word: Shield", 10, "friendly", "spell_holy_powerwordshield"}, {"Dispel Magic", 2, "friendly", "spell_holy_dispelmagic"}, {"Cure Disease", 1, "friendly", "spell_holy_nullifydisease"}, {"Levitate", 1, "friendly", "spell_holy_layonhands"}, {"Resurrection", 5, "friendly", "spell_holy_resurrection"}, {"Mind Blast", 9, nil, "spell_shadow_unholyfrenzy"}, {"Shadow Word: Pain", 8, nil, "spell_shadow_shadowwordpain"}, {"Mind Flay", 6, nil, "spell_shadow_siphonmana"}, {"Psychic Scream", 4, nil, "spell_shadow_psychicscream"}, {"Silence", 1, nil, "spell_shadow_impphaseshift"},
    },
    Rogue = {
        {"Sinister Strike", 9, "startattack", "spell_shadow_ritualofsacrifice"}, {"Backstab", 9, "startattack", "ability_backstab"}, {"Eviscerate", 9, "startattack", "ability_rogue_eviscerate"}, {"Kick", 1, "startattack", "ability_kick"}, {"Gouge", 5, nil, "ability_gouge"}, {"Sap", 3, nil, "ability_sap"}, {"Blind", 1, nil, "spell_shadow_mindsteal"}, {"Vanish", 3, "self", "ability_vanish"}, {"Garrote", 6, nil, "ability_rogue_garrote"}, {"Rupture", 6, "startattack", "ability_rogue_rupture"}, {"Ambush", 6, nil, "ability_rogue_ambush"}, {"Cheap Shot", 1, nil, "ability_cheapshot"}, {"Kidney Shot", 2, "startattack", "ability_rogue_kidneyshot"}, {"Stealth", 4, "self", "ability_stealth"}, {"Sprint", 3, "self", "ability_rogue_sprint"}, {"Evasion", 1, "self", "spell_shadow_shadowward"},
    },
    Shaman = {
        {"Lightning Bolt", 10, nil, "spell_nature_lightning"}, {"Chain Lightning", 6, nil, "spell_nature_chainlightning"}, {"Earth Shock", 7, nil, "spell_nature_earthshock"}, {"Flame Shock", 6, nil, "spell_fire_flameshock"}, {"Frost Shock", 7, nil, "spell_frost_frostshock"}, {"Healing Wave", 10, "friendly", "spell_nature_magicimmunity"}, {"Lesser Healing Wave", 6, "friendly", "spell_nature_healingwavelesser"}, {"Purge", 2, nil, "spell_nature_purge"}, {"Chain Heal", 3, "friendly", "spell_nature_healingwavegreater"}, {"Ghost Wolf", 1, "self", "spell_nature_spiritwolf"}, {"Lightning Shield", 7, "self", "spell_nature_lightningshield"}, {"Windfury Weapon", 3, "self", "spell_nature_cyclone"}, {"Stormstrike", 1, "startattack", "ability_shaman_stormstrike"},
    },
    Warlock = {
        {"Shadow Bolt", 11, nil, "spell_shadow_shadowbolt"}, {"Corruption", 7, nil, "spell_shadow_abominationexplosion"}, {"Bane of Agony", 6, nil, "spell_shadow_curseofsargeras"}, {"Fear", 3, nil, "spell_shadow_possession"}, {"Drain Life", 6, nil, "spell_shadow_lifedrain02"}, {"Immolate", 8, nil, "spell_fire_immolation"}, {"Life Tap", 6, "self", "spell_shadow_burningspirit"}, {"Howl of Terror", 2, nil, "spell_shadow_deathscream"}, {"Death Coil", 4, nil, "spell_shadow_deathcoil"}, {"Banish", 2, nil, "spell_shadow_cripple"}, {"Shadow Ward", 4, "self", "spell_shadow_antishadow"},
    },
    Warrior = {
        {"Heroic Strike", 9, "startattack", "ability_rogue_ambush"}, {"Sunder Armor", 5, "startattack", "ability_warrior_sunder"}, {"Overpower", 4, "startattack", "ability_meleedamage"}, {"Charge", 3, "startattack", "ability_warrior_charge"}, {"Pummel", 1, "startattack", "inv_gauntlets_04"}, {"Thunder Clap", 7, "startattack", "ability_thunderclap"}, {"Cleave", 6, "startattack", "ability_warrior_cleave"}, {"Rend", 8, "startattack", "ability_gouge"}, {"Mocking Blow", 5, "startattack", "ability_warrior_punishingblow"}, {"Disarm", 1, "startattack", "ability_warrior_disarm"}, {"Revenge", 6, "startattack", "ability_warrior_revenge"}, {"Slam", 6, "startattack", "ability_warrior_decisivestrike"}, {"Intercept", 3, "startattack", "ability_rogue_sprint"}, {"Mortal Strike", 4, "startattack", "ability_warrior_savageblow"}, {"Bloodthirst", 6, "startattack", "spell_nature_bloodlust"}, {"Execute", 6, "startattack", "inv_sword_48"}, {"Hamstring", 4, "startattack", "ability_shockwave"}, {"Shield Bash", 1, "startattack", "ability_warrior_shieldbash"},
    },
}

-- Additional verified beta templates are maintained separately from the
-- original catalogue. Live spellbook discovery below fills future gaps.
for class,entries in pairs(KT.verifiedMacros or {}) do
    local names={};for _,entry in ipairs(classMacros[class] or {}) do names[entry[1]]=true end
    for _,entry in ipairs(entries) do
        if not names[entry[1]] then classMacros[class][#classMacros[class]+1]=entry end
    end
end

-- Eat & Drink (FoodWater.lua): eats when hurt, drinks when mana is low. Its
-- text follows your health, mana and bags, so it keeps its own name.
-- Every class has it; mages get the conjured version.
for class,entries in pairs(classMacros) do
    local mage=class=="Mage"
    table.insert(entries,1,{"Eat & Drink",1,"generic","inv_misc_food_73cinnamonroll",
        function() return KT.modules.FoodWater and KT.modules.FoodWater:Body() or "#showtooltip" end,nil,
        mage and "One button for conjured food and water: eats when hurt, drinks when low on mana, conjures more when you run out. Kept up to date, also if renamed. Edit it yourself and it is left alone."
        or "One button for food and water: eats when hurt, drinks when low on mana. Uses the best food and drink in your bags (mage-made first, never buff food). Kept up to date, also if renamed. Edit it yourself and it is left alone.",named=true})
end
-- Teleports and portals are spells you click from the spellbook once in a
-- while; they never need a macro, so the list leaves them out.
local function isTravelSpell(name) return type(name)=="string" and (name:find("^Teleport") or name:find("^Portal")) ~= nil end
for _,entries in pairs(classMacros) do
    for i=#entries,1,-1 do if isTravelSpell(entries[i][1]) then table.remove(entries,i) end end
end

local racials = {
    Human = {{"Will to Survive", 1, "self", "spell_shadow_charm"}, {"Perception", 1, "self", "spell_nature_sleep"}},
    Dwarf = {{"Stoneform", 1, "self", "spell_shadow_unholystrength"}, {"Find Treasure", 1, "self", "inv_misc_bag_10"}},
    ["Night Elf"] = {{"Elune's Light", 1, "self", "spell_holy_elunesgrace"}, {"Shadowmeld", 1, "self", "ability_stealth"}},
    Gnome = {{"Escape Artist", 1, "self", "ability_rogue_trip"}, {"Eureka", 1, "self", "inv_misc_enggizmos_27"}},
    Orc = {{"Blood Fury", 1, "self", "racial_orc_berserkerstrength"}, {"Shatter Curse", 1, "self", "spell_shadow_unholyfrenzy"}},
    Undead = {{"Will of the Forsaken", 1, "self", "spell_shadow_raisedead"}, {"Cannibalize", 1, "self", "ability_racial_cannibalize"}},
    Tauren = {{"War Stomp", 1, nil, "ability_warstomp"}, {"Cultivation", 1, "self", "spell_nature_natureblessing"}},
    Troll = {{"Berserking", 1, "self", "racial_troll_berserk"}, {"Rapid Regeneration", 1, "self", "spell_nature_reincarnation"}},
    ["Skyborne (Alliance)"] = {{"Walk on Air", 1, "self", "spell_frost_windwalkon"}, {"Read Ley Line", 1, "self", "spell_arcane_arcane01"}},
    ["Skyborne (Horde)"] = {{"Walk on Air", 1, "self", "spell_frost_windwalkon"}, {"Skysight", 1, "self", "spell_nature_farsight"}},
}

-- One button for every ranged weapon: Throw, Shoot Bow, Shoot Gun, Shoot
-- Crossbow and Shoot (wands), picked by what you have equipped, so swapping
-- a bow for a thrown weapon needs no new button. A clause for a weapon you
-- don't use (or a spell you don't know) is simply skipped by the game.
local RANGED = {{"Thrown", "Throw"}, {"Bows", "Shoot Bow"}, {"Guns", "Shoot Gun"}, {"Crossbows", "Shoot Crossbow"}, {"Wands", "Shoot"}}
local function rangedBody()
    local parts = {}
    for _, r in ipairs(RANGED) do parts[#parts + 1] = "[equipped:" .. r[1] .. "] " .. r[2] end
    return "#showtooltip\n/cast " .. table.concat(parts, "; ")
end
MacroForge.RangedBody = rangedBody
-- Rogue poisons: cast the poison, then click the weapon (left-click: main
-- hand, right-click: off hand) and confirm replacing the old one.
local function isPoison(entry) return entry and entry.class == "Rogue" and type(entry.name) == "string" and entry.name:find(" Poison$") ~= nil end
MacroForge.IsPoison = isPoison
-- Rank families: abilities whose better versions have names of their own.
--   * Poisons (items made with the Poisons skill): "Instant Poison",
--     "Instant Poison II" ... "VI". The macro uses the best one in your bags.
--   * Mage mana gems (spells): Conjure Mana Agate, Jade, Citrine, Ruby. The
--     macro casts the best one you know.
-- Macros you added follow by themselves when you get a better one (out of
-- combat), unless you picked an earlier one in the macro editor. A macro
-- whose text you changed yourself is never touched.
local ROMAN = {"", " II", " III", " IV", " V", " VI"}
local FAMILIES = {}
local familyOf = {}
local function addFamily(head, kind, members)
    local fam = {head = head, kind = kind, members = members}
    FAMILIES[#FAMILIES + 1] = fam
    for i, name in ipairs(members) do familyOf[name:lower()] = fam end
end
for _, base in ipairs({"Instant Poison", "Deadly Poison", "Crippling Poison", "Mind-numbing Poison", "Wound Poison"}) do
    local members = {}
    for i, suffix in ipairs(ROMAN) do members[i] = base .. suffix end
    addFamily(base, "item", members)
end
addFamily("Conjure Mana Agate", "spell", {"Conjure Mana Agate", "Conjure Mana Jade", "Conjure Mana Citrine", "Conjure Mana Ruby"})
MacroForge.FAMILIES = FAMILIES
function MacroForge:Family(name) return type(name) == "string" and familyOf[name:lower()] or nil end
-- Members you have now, worst first, by the names the game uses.
function MacroForge:FamilyAvailable(fam)
    local have, out = {}, {}
    if fam.kind == "item" then
        if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
            for bag = 0, (NUM_BAG_SLOTS or 4) do
                local ok, n = pcall(C_Container.GetContainerNumSlots, bag)
                for slot = 1, (ok and type(n) == "number" and n or 0) do
                    local okInfo, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
                    local link = okInfo and type(info) == "table" and info.hyperlink
                    local name = type(link) == "string" and not (issecretvalue and issecretvalue(link)) and link:match("%[(.-)%]")
                    if name then have[name:lower()] = name end
                end
            end
        end
    else
        local book = KT.modules.CustomKeybinds
        local ok, spells = pcall(book and book.LearnedSpells or function() end, book)
        for _, spell in ipairs(ok and type(spells) == "table" and spells or {}) do
            if type(spell.name) == "string" then have[spell.name:lower()] = spell.name end
        end
    end
    for i, name in ipairs(fam.members) do
        local real = have[name:lower()]
        if real then out[#out + 1] = {name = real, rank = i} end
    end
    return out
end
function MacroForge:FamilyBest(fam)
    local list = self:FamilyAvailable(fam)
    local top = list[#list]
    return top and top.name, top and top.rank
end
-- What the macro uses: your pick in the editor, or the best you have.
function MacroForge:FamilyPick(fam)
    local picks = type(KT.db.macroFamilyPick) == "table" and KT.db.macroFamilyPick or nil
    return picks and picks[fam.head] or nil
end
function MacroForge:SetFamilyPick(fam, name)
    if type(KT.db.macroFamilyPick) ~= "table" then KT.db.macroFamilyPick = {} end
    KT.db.macroFamilyPick[fam.head] = name
end
function MacroForge:FamilyChoice(fam)
    return self:FamilyPick(fam) or self:FamilyBest(fam) or fam.head
end
-- Kept for the poison checks.
function MacroForge:BestPoison(base)
    local fam = self:Family(base); if not fam then return end
    return self:FamilyBest(fam)
end
local function poisonBody(name) return "#showtooltip " .. name .. "\n/cast " .. name .. "\n/use [btn:2] 17; 16" .. (KT.db.macroPoisonConfirm == true and "\n/click StaticPopup1Button1" or "") end
-- Rewrite added macros to the version they should use now (out of combat).
-- Only macros that still have the text ForeverTools made are changed.
function MacroForge:UpdateFamilyMacros()
    if not (GetNumMacros and GetMacroInfo and EditMacro) or InCombatLockdown() then return 0 end
    local want = {}
    for _, fam in ipairs(FAMILIES) do
        local target = self:FamilyPick(fam) or self:FamilyBest(fam)
        if target then want[fam] = target end
    end
    if not next(want) then return 0 end
    local changed = 0
    local account, character = GetNumMacros()
    local first = (MAX_ACCOUNT_MACROS or 120) + 1
    local function check(index)
        local _, _, body = GetMacroInfo(index)
        if type(body) ~= "string" then return end
        local text = body:gsub("\r\n", "\n"):gsub("\n+$", "")
        local used = text:match("^#showtooltip ([^\n]+)\n")
        local fam = used and self:Family(used)
        local target = fam and want[fam]
        if not target or target == used then return end
        local new
        if fam.kind == "item" then
            local confirm = text:find("/click StaticPopup1Button1", 1, true) and "\n/click StaticPopup1Button1" or ""
            if text == "#showtooltip " .. used .. "\n/cast " .. used .. "\n/use [btn:2] 17; 16" .. confirm then
                new = "#showtooltip " .. target .. "\n/cast " .. target .. "\n/use [btn:2] 17; 16" .. confirm
            end
        elseif text == "#showtooltip " .. used .. "\n/cast " .. used then
            new = "#showtooltip " .. target .. "\n/cast " .. target
        end
        if new and pcall(EditMacro, index, nil, nil, new) then changed = changed + 1 end
    end
    for i = 1, account or 0 do check(i) end
    for i = first, first + (character or 0) - 1 do check(i) end
    return changed
end
MacroForge.UpdatePoisonMacros = MacroForge.UpdateFamilyMacros
do
    local watch = CreateFrame("Frame")
    for _, e in ipairs({"BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "PLAYER_LOGIN", "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB"}) do pcall(watch.RegisterEvent, watch, e) end
    -- New versions in your bags or spellbook: MacroWatch.lua asks before
    -- changing your macros (or does it by itself, as you chose).
    watch:SetScript("OnEvent", function()
        if not KT.dbReady then return end
        local _, class = UnitClass("player"); if class ~= "ROGUE" and class ~= "MAGE" then watch:UnregisterAllEvents(); return end
        if KT.MacroWatch then KT:Coalesce("familyMacros", function() KT.MacroWatch:CheckFamilies() end, 1) end
    end)
end
local POISON_NOTE = "Left-click puts it on your main hand, right-click on your off hand (a key bind counts as a left-click). It uses the newest version in your bags. When you get a better one, ForeverTools asks to update your macros (Macro settings > Update macros), or pick an earlier one. If the weapon already has a poison, the game asks first, unless Auto-replace poison is on."

-- PvP macros per class (Macros > PvP): the ones PvP guides for Classic
-- agree on, written for Forever's spells. Names fit the game's 16 letters.
-- Focus first, then mouseover, then your target, so crowd control and
-- interrupts can hit a second enemy while you keep your target.
local function pvp(name, icon, body, note) return {name, 1, nil, icon, body, nil, note} end
local FOCUS = "[@focus,harm,nodead]"
local FOCUS_MO = "[@focus,harm,nodead][@mouseover,harm,nodead][]"
local pvpMacros = {
    Rogue = {
        pvp("Sap player", "ability_sap", "#showtooltip Sap\n/cleartarget\n/targetenemyplayer\n/cast Sap", "Targets the nearest enemy player and saps them. Use it from stealth on someone who isn't in combat."),
        {"Opener", 1, nil, "ability_stealth", "#showtooltip\n/cast [stealth] Pick Pocket\n/cast [stealth] Cheap Shot; Stealth", "#showtooltip\n/cast [stealth] Cheap Shot; Stealth", "Stealth, then Pick Pocket and Cheap Shot on the same key."},
        pvp("Kick focus", "ability_kick", "#showtooltip Kick\n/cast " .. FOCUS .. "[] Kick", "Kicks your focus, or your target without a focus."),
        pvp("Blind focus", "spell_shadow_mindsteal", "#showtooltip Blind\n/stopattack\n/cast " .. FOCUS_MO .. " Blind", "Blinds your focus, the enemy under the mouse, or your target."),
        pvp("Gouge", "ability_gouge", "#showtooltip Gouge\n/cast Gouge\n/stopattack", "Gouge and stop attacking, so your swings don't break it."),
        pvp("Vanish", "ability_vanish", "#showtooltip Vanish\n/stopattack\n/cast Vanish", "Stops attacking first, so you stay in stealth."),
    },
    Warrior = {
        pvp("Charge", "ability_warrior_charge", "#showtooltip Charge\n/cast [stance:1] Charge; Battle Stance", "In Battle Stance: Charge. In another stance: switches to Battle Stance (press again)."),
        pvp("Intercept", "ability_rogue_sprint", "#showtooltip Intercept\n/cast [stance:3] Intercept; Berserker Stance", "In Berserker Stance: Intercept. Otherwise switches to it (press again)."),
        pvp("Pummel focus", "inv_gauntlets_04", "#showtooltip Pummel\n/cast [stance:3," .. "@focus,harm,nodead][stance:3] Pummel; Berserker Stance", "Pummels your focus or target; switches to Berserker Stance first if needed."),
        pvp("Hamstring", "ability_shockwave", "#showtooltip Hamstring\n/startattack\n/cast Hamstring", "Slows your target and keeps you swinging."),
        pvp("Disarm", "ability_warrior_disarm", "#showtooltip Disarm\n/cast [stance:2] Disarm; Defensive Stance", "In Defensive Stance: Disarm. Otherwise switches to it (press again)."),
        pvp("Fear", "ability_golemthunderclap", "#showtooltip Intimidating Shout\n/cast Intimidating Shout", "Intimidating Shout."),
    },
    Mage = {
        pvp("Poly focus", "spell_nature_polymorph", "#showtooltip Polymorph\n/stopcasting\n/cast " .. FOCUS_MO .. " Polymorph", "Polymorphs your focus, the enemy under the mouse, or your target."),
        pvp("Counterspell", "spell_frost_iceshock", "#showtooltip Counterspell\n/stopcasting\n/cast " .. FOCUS .. "[] Counterspell", "Stops your own cast and counters your focus or target."),
        pvp("Frost Nova", "spell_frost_frostnova", "#showtooltip Frost Nova\n/stopcasting\n/cast Frost Nova", "Stops your cast and roots everyone near you."),
        pvp("Blink", "spell_arcane_blink", "#showtooltip Blink\n/stopcasting\n/cast Blink", "Stops your cast and blinks."),
        pvp("Ice Block", "spell_frost_frost", "#showtooltip Ice Block\n/stopcasting\n/cancelaura Ice Block\n/cast Ice Block", "Press: Ice Block. Press again: ends it early."),
    },
    Priest = {
        pvp("Scream", "spell_shadow_psychicscream", "#showtooltip Psychic Scream\n/stopcasting\n/cast Psychic Scream", "Stops your cast and fears everyone near you."),
        pvp("Silence focus", "spell_shadow_impphaseshift", "#showtooltip Silence\n/stopcasting\n/cast " .. FOCUS .. "[] Silence", "Silences your focus or target."),
        pvp("Dispel enemy", "spell_holy_dispelmagic", "#showtooltip Dispel Magic\n/cast [@mouseover,harm,nodead][harm,nodead] Dispel Magic", "Takes a buff off the enemy under the mouse, or your target."),
        pvp("Shield me", "spell_holy_powerwordshield", "#showtooltip Power Word: Shield\n/cast [@player] Power Word: Shield", "Shields yourself without losing your target."),
        pvp("Mana Burn", "spell_shadow_manaburn", "#showtooltip Mana Burn\n/cast " .. FOCUS .. "[] Mana Burn", "Burns your focus's mana, or your target's."),
    },
    Warlock = {
        pvp("Fear focus", "spell_shadow_possession", "#showtooltip Fear\n/stopcasting\n/cast " .. FOCUS_MO .. " Fear", "Fears your focus, the enemy under the mouse, or your target."),
        pvp("Death Coil", "spell_shadow_deathcoil", "#showtooltip Death Coil\n/stopcasting\n/cast " .. FOCUS .. "[] Death Coil", "Stops your cast and coils your focus or target."),
        pvp("Howl", "spell_shadow_deathscream", "#showtooltip Howl of Terror\n/stopcasting\n/cast Howl of Terror", "Stops your cast and fears everyone near you."),
        pvp("Spell Lock", "spell_shadow_mindrot", "#showtooltip Spell Lock\n/cast " .. FOCUS .. "[] Spell Lock", "Felhunter: interrupts your focus or target."),
        pvp("Devour Magic", "spell_nature_purge", "#showtooltip Devour Magic\n/cast [@mouseover,help,nodead][@player] Devour Magic", "Felhunter: removes a debuff from the friend under the mouse, or you."),
        pvp("Seduce focus", "spell_shadow_mindsteal", "#showtooltip Seduction\n/cast " .. FOCUS_MO .. " Seduction", "Succubus: seduces your focus, the enemy under the mouse, or your target."),
    },
    Druid = {
        pvp("Roots focus", "spell_nature_stranglevines", "#showtooltip Entangling Roots\n/cast " .. FOCUS_MO .. " Entangling Roots", "Roots your focus, the enemy under the mouse, or your target."),
        pvp("Powershift", "ability_druid_catform", "#showtooltip\n/cancelform\n/cast Cat Form", "Leaves and enters Cat Form again: breaks roots and slows."),
        pvp("Bash focus", "ability_druid_bash", "#showtooltip Bash\n/cast " .. FOCUS .. "[] Bash", "Bashes your focus or target (Bear Form)."),
        pvp("Hibernate", "spell_nature_sleep", "#showtooltip Hibernate\n/cast " .. FOCUS_MO .. " Hibernate", "Puts a druid in an animal form or a hunter pet to sleep: focus, mouseover or target."),
        pvp("Pounce", "ability_druid_supriseattack", "#showtooltip\n/cast [stealth] Pounce; Prowl", "Prowl, then Pounce on the same key (Cat Form)."),
        pvp("Innervate me", "spell_nature_lightning", "#showtooltip Innervate\n/cast [@player] Innervate", "Innervates yourself without losing your target."),
    },
    Hunter = {
        pvp("Scatter focus", "ability_golemstormbolt", "#showtooltip Scatter Shot\n/cast " .. FOCUS .. "[] Scatter Shot", "Scatters your focus or target."),
        pvp("Wyvern focus", "inv_spear_02", "#showtooltip Wyvern Sting\n/cast " .. FOCUS .. "[] Wyvern Sting", "Puts your focus or target to sleep."),
        pvp("Feign Death", "ability_rogue_feigndeath", "#showtooltip Feign Death\n/stopattack\n/petfollow\n/cast Feign Death", "Stops attacking, calls your pet back and feigns: drops you out of a fight for a trap."),
        pvp("Viper Sting", "ability_hunter_aimedshot", "#showtooltip Viper Sting\n/cast [@mouseover,harm,nodead][] Viper Sting", "Drains the mana of the enemy under the mouse, or your target."),
        pvp("Pet focus", "ability_hunter_snipershot", "#showtooltip\n/petattack " .. FOCUS .. "[]", "Sends your pet at your focus, or your target."),
    },
    Paladin = {
        pvp("HoJ focus", "spell_holy_sealofmight", "#showtooltip Hammer of Justice\n/cast " .. FOCUS .. "[] Hammer of Justice", "Stuns your focus or target."),
        pvp("Freedom", "spell_holy_sealofvalor", "#showtooltip Blessing of Freedom\n/cast [@mouseover,help,nodead][@player] Blessing of Freedom", "Frees the friend under the mouse, or you."),
        pvp("BoP", "spell_holy_sealofprotection", "#showtooltip Blessing of Protection\n/cast [@mouseover,help,nodead][@player] Blessing of Protection", "Protects the friend under the mouse, or you."),
        pvp("Bubble", "spell_holy_divineintervention", "#showtooltip Divine Shield\n/stopcasting\n/cast Divine Shield", "Stops your cast and shields you."),
        pvp("Cleanse me", "spell_holy_renew", "#showtooltip Cleanse\n/cast [@player] Cleanse", "Cleanses yourself without losing your target."),
    },
    Shaman = {
        pvp("Shock focus", "spell_nature_earthshock", "#showtooltip Earth Shock\n/stopcasting\n/cast " .. FOCUS .. "[] Earth Shock(Rank 1)", "Rank 1 Earth Shock: a cheap interrupt on your focus or target."),
        pvp("Purge", "spell_nature_purge", "#showtooltip Purge\n/cast [@mouseover,harm,nodead][] Purge", "Purges the enemy under the mouse, or your target."),
        pvp("Grounding", "spell_nature_groundingtotem", "#showtooltip Grounding Totem\n/stopcasting\n/cast Grounding Totem", "Stops your cast and drops Grounding Totem."),
        pvp("Tremor", "spell_nature_tremortotem", "#showtooltip Tremor Totem\n/cast Tremor Totem", "Tremor Totem against fears."),
    },
}
-- In every class's PvP list: your two trinket slots.
local pvpShared = {
    pvp("Trinket 1", "inv_jewelry_trinketpvp_01", "#showtooltip 13\n/use 13", "Uses your top trinket (slot 13)."),
    pvp("Trinket 2", "inv_jewelry_trinketpvp_02", "#showtooltip 14\n/use 14", "Uses your bottom trinket (slot 14)."),
    -- From your bags, kept up to date (Grenades.lua, Cures.lua).
    {"Grenade", 1, "generic", "inv_misc_bomb_08", function() return KT.modules.Grenades and KT.modules.Grenades:Body() or "#showtooltip" end, nil,
        "Throws your grenade (targeting circle, or straight at your mouse). One kind in your bags: that one. Several: you pick. None: pick one of the PvP grenades. /ft grenade changes it.",
        prepare = function(entry, go) local g = KT.modules.Grenades; if not g then return true end; return g:Prepare(go) end},
    {"Break free", 1, "generic", "inv_potion_04", function() return KT.modules.Cures and KT.modules.Cures:Body("free") or "#showtooltip" end, nil,
        "Uses your best item that frees you from stuns and slows (Living Action Potion, Free Action Potion). Kept up to date as your bags change."},
}
local genericMacros = {
    {"1-shot combo", 1, "generic", "spell_nature_bloodlust", "#showtooltip"},
    {"Start attack", 1, "generic", "inv_sword_04", "#showtooltip\n/startattack"},
    {"Stop casting", 1, "generic", "spell_shadow_teleport", "#showtooltip\n/stopcasting"},
    {"Focus mouseover", 1, "generic", "ability_hunter_snipershot", "#showtooltip\n/focus [@mouseover,exists]"},
    -- One button: with a focus it clears it ("none" focuses nothing), else
    -- it focuses your target. One line, so both checks see the same state.
    {"Focus", 1, "generic", "spell_holy_mindvision", "#showtooltip\n/focus [@focus,exists] none; [@target,exists] target", nil,
        "Click: focus your target. Click again: clear the focus."},
    {"Role Poll", 1, "generic", "spell_holy_powerwordshield", "#showtooltip\n/run InitiateRolePoll()"},
    {"Party GZ", 1, "generic", "inv_misc_rabbit", "#showtooltip GZ\n/P GZ!!!\n/P (\\ /)\n/P (^_^)\n/p (*(\")(\")", "#showtooltip\n/P GZ!!!\n/P (\\ /)\n/P (^_^)\n/p (*(\")(\")"},
    {"Target nearest enemy", 1, "generic", "ability_hunter_assassinate2", "#showtooltip\n/targetenemy [noharm][dead]\n/startattack"},
    {"Ranged attack", 1, "generic", "ability_throw", rangedBody, nil,
        "One button for Throw, Shoot Bow, Shoot Gun, Shoot Crossbow and wands: uses the one for the ranged weapon you have equipped, so a weapon swap needs no new button."},
    -- Text and note from Bandage.lua: it follows the bandages in your bags.
    {"Bandage", 1, "generic", "inv_misc_bandage_12", function() return KT.modules.Bandage and KT.modules.Bandage:Body() or "#showtooltip\n/stopattack" end, nil,
        "Stops your attack and bandages the friend under your mouse, your friendly target, or you, with your best bandage. Kept up to date as your bags change. Edit it yourself and it is left alone."},
    -- Cures.lua: one key per kind of cure (poison, curse/disease/magic, stuns and slows).
    {"Cure poison", 1, "generic", "inv_drink_14", function() return KT.modules.Cures and KT.modules.Cures:Body("poison") or "#showtooltip" end, nil,
        "Uses your best item that cures poison (Anti-Venom, Strong and Powerful Anti-Venom...) on the friend under your mouse, your friendly target, or you. Kept up to date as your bags change."},
    {"Cure disease", 1, "generic", "spell_nature_nullifydisease", function() return KT.modules.Cures and KT.modules.Cures:Body("disease") or "#showtooltip" end, nil,
        "Uses your best poultice. Kept up to date as your bags change."},
    {"Cure poison+dis", 1, "generic", "inv_drink_14", function() return KT.modules.Cures and KT.modules.Cures:Body("pd") or "#showtooltip" end, nil,
        "One macro for poison and disease: uses the cure you need, anti-venom or poultice. Kept up to date as your bags change."},
    {"Cure all", 1, "generic", "inv_potion_26", function() return KT.modules.Cures and KT.modules.Cures:Body("all") or "#showtooltip" end, nil,
        "Uses your best item that removes curses, diseases or magic (Purification Potion, Restorative Potion...). Kept up to date as your bags change."},
    {"Cure bleed", 1, "generic", "inv_misc_bandage_15", function() return KT.modules.Cures and KT.modules.Cures:Body("bleed") or "#showtooltip" end, nil,
        "Uses your best item that stops bleeding (Woolen Tourniquet...) on the friend under your mouse, your friendly target, or you. Kept up to date as your bags change."},
}

local function raceKey()
    local _, englishRace = UnitRace("player")
    if englishRace == "Skyborne" then
        local faction = UnitFactionGroup("player")
        return faction == "Horde" and "Skyborne (Horde)" or "Skyborne (Alliance)"
    end
    local aliases = { NightElf = "Night Elf", Scourge = "Undead" }
    return aliases[englishRace] or englishRace or "Human"
end

local function classKey()
    local _, englishClass = UnitClass("player")
    for name in pairs(classMacros) do
        if string.upper(name) == englishClass then return name end
    end
    return englishClass or "Warrior"
end

local function addEntries(destination, entries, className, raceName, category)
    for _, data in ipairs(entries or {}) do
        local code = data[5]
        -- A text that follows the game (the Bandage macro) is built when listed.
        if type(code) == "function" then code = code() end
        local entry = { name = data[1], ranks = data[2], kind = data[3], icon = data[4], code = code, old = data[6], note = data[7], class = className, race = raceName, category = category, named = data.named, fixedIcon = data.fixedIcon,
            prepare = data.prepare, rebuild = type(data[5]) == "function" and data[5] or nil }
        if not entry.note and isPoison(entry) then entry.note = POISON_NOTE end
        -- One macro per rank family: the later versions are picked inside it.
        local fam = familyOf[tostring(entry.name):lower()]
        if not fam or fam.head == entry.name then destination[#destination + 1] = entry end
    end
end

local noUnitTarget = {
    ["Consecration"] = true, ["Freezing Trap"] = true, ["Frost Nova"] = true,
    ["Psychic Scream"] = true, ["Howl of Terror"] = true, ["Thunder Clap"] = true,
    ["War Stomp"] = true, ["Swipe"] = true, ["Whirlwind"] = true,
    -- Queued next-swing attacks use the current melee target, not a mouseover unit.
    ["Heroic Strike"] = true, ["Cleave"] = true, ["Maul"] = true, ["Raptor Strike"] = true,
}
-- Melee abilities that may appear later from the spellbook (talents, higher
-- levels). Like the class templates, they start auto attack by default.
-- Stealth openers and CC that damage would break never do.
local learnedMelee = {
    ["Stormstrike"] = true, ["Crusader Strike"] = true, ["Riposte"] = true, ["Ghostly Strike"] = true,
    ["Hemorrhage"] = true, ["Shield Slam"] = true, ["Whirlwind"] = true, ["Mangle"] = true,
    ["Lacerate"] = true, ["Counterattack"] = true, ["Devastate"] = true,
    ["Primal Bite"] = true, ["Shank"] = true,
}
-- Pressing these again while stealthed would drop stealth; the macro only
-- enters stealth, it never leaves it by accident.
local stealthOnly = { ["Stealth"] = true, ["Prowl"] = true }
-- Rogue openers used from stealth: Pick Pocket first, on the same target
-- (it has no global cooldown, so one press does both).
local pickFirst = { ["Ambush"] = true, ["Garrote"] = true, ["Cheap Shot"] = true, ["Sap"] = true }
-- Mouseover audit (see SPELL_AUDIT.md). Every spell you cast at a unit can
-- use mouseover: hit an enemy beside you while keeping your target, heal or
-- dispel a party member, dot or crowd-control an add. Left out: melee strikes
-- that start auto attack (auto attack stays on your target and combo points
-- would land on the wrong enemy), apart from the ones meant for a second
-- enemy below; Auto Shot (a toggle); self buffs, ground effects, next-swing
-- attacks.
local mainTarget = { ["Auto Shot"] = true }
-- Melee abilities that are aimed at a second enemy: interrupts, taunts,
-- stuns, and debuffs you spread on adds.
local meleeMouseover = {
    ["Kick"] = true, ["Pummel"] = true, ["Shield Bash"] = true, ["Taunt"] = true, ["Growl"] = true,
    ["Mocking Blow"] = true, ["Hammer of Justice"] = true, ["Bash"] = true, ["Sunder Armor"] = true,
    ["Rend"] = true, ["Hamstring"] = true, ["Wing Clip"] = true, ["Disarm"] = true,
}
function MacroForge:CanMouseover(entry)
    if not entry or entry.category == "generic" or entry.code or entry.kind == "self" or noUnitTarget[entry.name] then return false end
    if mainTarget[entry.name] then return false end
    if entry.kind == "startattack" then return meleeMouseover[entry.name] == true end
    return true
end
function MacroForge:BuildMacro(entry)
    if entry.code then return entry.code end
    local spell = entry.name
    -- A rank family (poisons, mana gems): the version picked, or the best you have.
    local fam = self:Family(entry.name)
    if fam then spell = self:FamilyChoice(fam)
    elseif self.selectedRank ~= "max" and entry.ranks and entry.ranks > 1 then spell = spell .. "(Rank " .. self.selectedRank .. ")" end
    if isPoison(entry) then
        -- "Replace the poison on this weapon?" is clicked for you only with
        -- Macro settings > Replace poisons without asking (off at first).
        return poisonBody(spell)
    end
    local lines = {"#showtooltip " .. spell}
    if entry.kind == "startattack" then lines[#lines + 1] = "/startattack" end
    if entry.name=="Dispel Magic" then
        lines[#lines+1]="/cast "..(self.mouseover and "[@mouseover,exists,nodead][] " or "")..spell
    elseif entry.name=="Redemption" or entry.name=="Resurrection" or entry.name=="Revive" or entry.name=="Rebirth" or entry.name=="Ancestral Spirit" then
        lines[#lines+1]="/cast "..(self.mouseover and "[@mouseover,help,dead][@target,help,dead] " or "[@target,help,dead] ")..spell
    elseif stealthOnly[entry.name] then
        lines[#lines + 1] = "/cast [nostealth] " .. spell
    elseif entry.kind == "friendly" then
        local target = self.mouseover and "[@mouseover,help,nodead][@target,help,nodead][@player]" or "[@target,help,nodead][@player]"
        lines[#lines + 1] = "/cast " .. target .. " " .. spell
    else
        local target = self.mouseover and self:CanMouseover(entry) and "[@mouseover,harm,nodead][harm,nodead] " or ""
        if pickFirst[entry.name] and entry.class == "Rogue" then lines[#lines + 1] = "/cast " .. target .. "Pick Pocket" end
        lines[#lines + 1] = "/cast " .. target .. spell
    end
    return table.concat(lines, "\n")
end

local classIcons = {
    Druid = "ClassIcon_Druid", Hunter = "ClassIcon_Hunter", Mage = "ClassIcon_Mage",
    Paladin = "ClassIcon_Paladin", Priest = "ClassIcon_Priest", Rogue = "ClassIcon_Rogue",
    Shaman = "ClassIcon_Shaman", Warlock = "ClassIcon_Warlock", Warrior = "ClassIcon_Warrior",
}
-- Spells that "Add all class macros" never adds (utility, tracking and
-- teleports). They still appear in the list and can be added one by one.
local bulkExcluded = {
    Druid = {"Nature's Grasp", "Teleport: Moonglade", "Aquatic Form"},
    Hunter = {"Track Beasts", "Track Undead", "Track Hidden", "Track Elementals", "Track Demons", "Track Giants", "Track Dragonkin"},
    Warlock = {"Sense Demons"},
    Mage = {},
    Paladin = {},
    Priest = {"Confounding Flash", "Hex of Weakness", "Fade", "Touch of Weakness", "Elune's Grace", "Shadowguard"},
}
local excludedSet = {}
for class, names in pairs(bulkExcluded) do
    excludedSet[class] = {}
    for _, name in ipairs(names) do excludedSet[class][name] = true end
end
function MacroForge:IsBulkExcluded(className, name)
    -- Eat & Drink: added by "Add all" for mages only; other classes add it themselves.
    if name == "Eat & Drink" and className ~= "Mage" then return true end
    return excludedSet[className] and excludedSet[className][name] == true
end
function MacroForge:AddLearnedEntries(entries,className,includeGeneral)
    if className~=classKey() then return end
    local book=KT.modules.CustomKeybinds
    if not book then return end
    local ok,spells=pcall(book.LearnedSpells,book)
    if not ok or type(spells)~="table" then return end
    local known={};for _,entry in ipairs(entries) do known[entry.name]=entry end
    for _,spell in ipairs(spells) do
        -- The first spellbook line is General (Attack, racials, professions);
        -- those are not class spells and are only listed for clean-up.
        if type(spell.name)=="string" and (includeGeneral or spell.line~=1) and not isTravelSpell(spell.name) then
            local rank=tonumber((spell.rank or ""):match("(%d+)")) or 1
            local fam = familyOf[spell.name:lower()]
            if fam and fam.head ~= spell.name then
                -- A later version of a family macro (Instant Poison II): picked inside it.
            elseif not known[spell.name] then
                -- Unknown targeting stays a plain cast; never guess help/harm.
                local entry={name=spell.name,ranks=rank,class=className,category="class",liveIcon=spell.icon,kind=learnedMelee[spell.name] and "startattack" or "self",fromSpellbook=true}
                if isPoison(entry) then entry.note=POISON_NOTE end
                entries[#entries+1]=entry;known[spell.name]=entry
            else known[spell.name].ranks=math.max(known[spell.name].ranks or 1,rank);known[spell.name].liveIcon=spell.icon end
        end
    end
end
-- The list only changes with the filter, the browsed class, the spellbook or
-- your custom macros, so typing in the search box reuses it.
function MacroForge:AllEntries()
    local book = KT.modules.CustomKeybinds
    local custom = KT.db.customMacros
    local spells = book and book.LearnedSpells and select(2, pcall(book.LearnedSpells, book))
    local key = tostring(self.filter) .. "|" .. tostring(self.browsedClass) .. "|" .. tostring(spells) .. "|" .. tostring(custom) .. "|" .. (type(custom) == "table" and #custom or 0)
    if self.entriesKey == key and self.entriesCache then return self.entriesCache end
    local entries = self:BuildEntries()
    self.entriesKey, self.entriesCache = key, entries
    return entries
end
function MacroForge:BuildEntries()
    local entries, playerClass, playerRace = {}, classKey(), raceKey()
    -- Your own macros come first, newest on top, so a new one is easy to find.
    local customs=type(KT.db.customMacros)=="table" and KT.db.customMacros or {}
    for i=#customs,1,-1 do
        local entry=customs[i]
        if type(entry)=="table" and type(entry.name)=="string" and type(entry.code)=="string" and #entry.name>0 and #entry.name<=16 then
            if (self.filter=="mine" and entry.class==playerClass)
                or (self.filter=="class" and entry.class==self.browsedClass)
                or (self.filter=="generic" and not entry.class) then entries[#entries+1]=entry end
        end
    end
    if self.filter == "class" then
        if self.browsedClass and classMacros[self.browsedClass] then
            addEntries(entries, classMacros[self.browsedClass], self.browsedClass, nil, "class")
        else
            local names = {}
            for name in pairs(classMacros) do names[#names + 1] = name end
            table.sort(names)
            for _, name in ipairs(names) do
                entries[#entries + 1] = {name = name, class = name, category = "classPicker", icon = classIcons[name]}
            end
        end
    elseif self.filter == "mine" then
        addEntries(entries, classMacros[playerClass], playerClass, nil, "class")
        addEntries(entries, racials[playerRace], nil, playerRace, "racial")
    elseif self.filter == "generic" then
        addEntries(entries, genericMacros, nil, nil, "generic")
    end
    if self.filter=="mine" or (self.filter=="class" and self.browsedClass==playerClass) then self:AddLearnedEntries(entries,playerClass) end
    return entries
end
function MacroForge:CreateCustom(name,forClass)
    name=type(name)=="string" and name:match("^%s*(.-)%s*$") or ""
    if name=="" or #name>16 then self:Status("Enter a macro name of 1–16 characters.",true);return end
    local class=forClass and classKey() or nil
    for _,entry in ipairs(type(KT.db.customMacros)=="table" and KT.db.customMacros or {}) do
        if entry.name==name and entry.class==class then self:Status("That custom macro name already exists here.",true);return end
    end
    local catalogue=class and classMacros[class] or genericMacros
    for _,entry in ipairs(catalogue or {}) do if entry[1]==name then self:Status("That name already belongs to a built-in macro.",true);return end end
    KT.db.customMacros=type(KT.db.customMacros)=="table" and KT.db.customMacros or {}
    local entry={name=name,code="#showtooltip",class=class,category="custom",icon="INV_Misc_Note_01",kind="custom"}
    KT.db.customMacros[#KT.db.customMacros+1]=entry
    self.filter=class and "mine" or "generic"
    self.browsedClass=nil; self.showHidden=false
    self.newPanel:Hide();self:Select(entry)
    if self.listScroll and self.listScroll.SetVerticalScroll then self.listScroll:SetVerticalScroll(0) end
    self:Status("Macro created at the top. Add spells or edit it, then Add.")
end
function MacroForge:RefreshNewPanel()
    local general=not self.newClass and self.newScope=="account"
    if self.newGeneral then KT:SetSelected(self.newGeneral,general) end
    KT:SetSelected(self.newGeneric,not self.newClass and not general)
    KT:SetSelected(self.newClassButton,self.newClass==true)
end

-- Icon name -> the game's file ID, or nil when the game has no such icon.
-- Macros need the file ID (a path makes an invisible icon), and checking
-- means a wrong name can never show as an empty square.
local iconIDs = {}
local function iconFile(name)
    -- A number is the icon's file ID (new Forever icons have no name yet).
    if type(name) == "string" and name:match("^%d+$") then return tonumber(name) end
    if type(name) ~= "string" or name == "" or not GetFileIDFromPath then return nil end
    local key = name:lower()
    if iconIDs[key] == nil then
        local ok, id = pcall(GetFileIDFromPath, "Interface\\Icons\\" .. name)
        iconIDs[key] = ok and type(id) == "number" and id > 0 and id or false
    end
    return iconIDs[key] or nil
end
-- Where a macro goes: class and race macros to Character; your own macros
-- where you put them (General or Character); the rest by Settings > Save to.
function MacroForge:ScopeFor(entry)
    -- Asked to go to General (Character tab full, you said yes): always.
    if entry.toGeneral then return "account" end
    if entry.class or entry.characterOnly or entry.category == "racial" then return "character" end
    if entry.saveTo == "account" or entry.saveTo == "character" then return entry.saveTo end
    return self.scope == "account" and "account" or "character"
end
-- The icon a macro's text shows, the way the game picks it: #showtooltip's
-- spell or item, else the first /cast or /use. Gear slots (13, 14), bag
-- slots, item IDs, items and spells by name. Nil when it can't tell yet.
local function plainTexture(t) if t == nil or (issecretvalue and issecretvalue(t)) then return nil end return t end
local function firstOption(rest)
    rest = rest:gsub("%b[]", " ")
    for part in (rest .. ";"):gmatch("([^;]*);") do
        part = part:gsub("^%s*reset=%S+%s*", ""):match("^%s*(.-)%s*$")
        part = part:match("^([^,]+)") or part
        part = part and part:match("^%s*!?(.-)%s*$")
        if part and part ~= "" then return part end
    end
end
local function actionIcon(what, preferItem)
    if not what or what == "" then return nil end
    local slot = tonumber(what)
    if slot and slot >= 1 and slot <= 19 then return plainTexture(GetInventoryItemTexture and GetInventoryItemTexture("player", slot)) end
    local bag, bagSlot = what:match("^(%d+)%s+(%d+)$")
    if bag and C_Container and C_Container.GetContainerItemInfo then
        local ok, info = pcall(C_Container.GetContainerItemInfo, tonumber(bag), tonumber(bagSlot))
        return ok and type(info) == "table" and plainTexture(info.iconFileID) or nil
    end
    local id = what:match("^item:(%d+)")
    local function item()
        local key = id and tonumber(id) or what
        if C_Item and C_Item.GetItemIconByID then local ok, t = pcall(C_Item.GetItemIconByID, key); t = ok and plainTexture(t); if t then return t end end
        if GetItemIcon then local ok, t = pcall(GetItemIcon, key); return ok and plainTexture(t) or nil end
    end
    local function spell()
        if id then return nil end
        if C_Spell and C_Spell.GetSpellTexture then local ok, t = pcall(C_Spell.GetSpellTexture, what); return ok and plainTexture(t) or nil end
        if GetSpellTexture then local ok, t = pcall(GetSpellTexture, what); return ok and plainTexture(t) or nil end
    end
    if preferItem then return item() or spell() end
    return spell() or item()
end
function MacroForge:BodyIcon(body)
    if type(body) ~= "string" or body == "" then return nil end
    local shown
    for line in (body .. "\n"):gmatch("([^\n]*)\n") do
        local cmd, rest = line:match("^%s*([#/][%a]+)%s*(.-)%s*$")
        cmd = cmd and cmd:lower()
        if cmd == "#showtooltip" or cmd == "#show" then
            if rest ~= "" then shown = firstOption(rest); if shown then return actionIcon(shown, false) end end
        elseif cmd == "/use" or cmd == "/equip" or cmd == "/equipslot" then
            local what = firstOption(rest)
            if cmd == "/equipslot" and what then what = what:match("^%d+%s+(.+)$") or what end
            if what then return actionIcon(what, true) end
        elseif cmd == "/cast" or cmd == "/castsequence" or cmd == "/castrandom" then
            local what = firstOption(rest); if what then return actionIcon(what, false) end
        end
    end
end
function MacroForge:IconForEntry(entry)
    if entry.category == "custom" then
        local body = KT:MacroBody(entry, self:DefaultBody(entry))
        local live = self:BodyIcon(body)
        if live then return live end
    end
    -- PvP macros: the icon of the spell they show, once you know it.
    if entry.category == "pvp" then
        local live = self:BodyIcon(entry.code or "")
        if live then return live end
        return "Interface\\Icons\\" .. (entry.icon or "INV_MISC_QUESTIONMARK")
    end
    if entry.category == "classPicker" or entry.category == "generic" then return "Interface\\Icons\\" .. (entry.icon or "INV_MISC_QUESTIONMARK") end
    if entry.fixedIcon and iconFile(entry.icon) then return iconFile(entry.icon) end
    local texture
    if C_Spell and C_Spell.GetSpellTexture then texture = C_Spell.GetSpellTexture(entry.name)
    elseif GetSpellTexture then texture = GetSpellTexture(entry.name) end
    if issecretvalue and issecretvalue(texture) then texture = nil end
    -- The generic book is what the game reports for some class skills: a
    -- named icon from the list is better.
    if texture and texture == iconFile("INV_Misc_Book_09") and iconFile(entry.icon) and entry.icon:lower() ~= "inv_misc_book_09" then texture = nil end
    return texture or entry.liveIcon or (self.futureIcons and self.futureIcons[entry.name]) or self:SeenIcon(entry.class, entry.name) or iconFile(entry.icon) or iconFile("INV_Misc_Book_09") or 134400
end
function MacroForge:ClassIcon(className)
    return "Interface\\Icons\\" .. (classIcons[className] or "INV_Misc_QuestionMark")
end
function MacroForge:MacroName(entry)
    -- Renamed in the list (1.15): that name, also when it is added again.
    local names=KT.db and type(KT.db.macroNames)=="table" and KT.db.macroNames
    local own=names and KT.MacroKey and names[KT:MacroKey(entry)]
    if type(own)=="string" and own~="" then return string.sub(own,1,16) end
    if entry.named then return string.sub(entry.name, 1, 16) end
    return (entry.class or entry.characterOnly) and " " or string.sub(entry.name, 1, 16)
end

local function normalizeBody(body) return (body or ""):gsub("\r\n", "\n"):gsub("\n+$", "") end
-- Other default texts a Character macro may still have for this template:
-- the other mouseover setting, the pre-0.14.4 mouseover rule (every hostile
-- spell) and the pre-0.14.4 auto attack / stealth texts. Such a macro counts
-- as this macro, so Add all updates it in place instead of adding a copy.
-- Macros the player changed never match and are never touched.
local changedTemplates = {
    ["Cheap Shot"] = true, ["Ambush"] = true, ["Garrote"] = true, ["Gouge"] = true,
    ["Claw"] = true, ["Growl"] = true, ["Taunt"] = true, ["Victory Rush"] = true,
    ["Expose Armor"] = true, ["Stealth"] = true, ["Prowl"] = true,
}
local oldHostile = "[@mouseover,harm,nodead][harm,nodead] "
function MacroForge:LegacyBodies(entry, body)
    -- A built-in text macro whose text changed: its previous text still counts as ours.
    if entry and entry.code and entry.old then return {entry.old} end
    if type(body) ~= "string" or not entry or entry.code then return {} end
    local bases = {body}
    -- The same macro with mouseover switched the other way.
    local mouseover = self.mouseover
    self.mouseover = not mouseover
    local ok, other = pcall(self.BuildMacro, self, entry)
    self.mouseover = mouseover
    if ok and other and other ~= body then bases[#bases + 1] = other end
    -- Old rule: every hostile spell got mouseover.
    if entry.kind ~= "self" and entry.kind ~= "friendly" and not noUnitTarget[entry.name] and not body:find("@mouseover", 1, true) then
        local plain = body:gsub("\n/cast ", "\n/cast " .. oldHostile, 1)
        if plain ~= body then bases[#bases + 1] = plain end
    end
    -- Before Pick Pocket was added to the openers.
    for i = 1, #bases do
        local without = bases[i]:gsub("\n/cast [^\n]*Pick Pocket\n", "\n", 1)
        if without ~= bases[i] then bases[#bases + 1] = without end
    end
    local list = {}
    for i = 2, #bases do list[#list + 1] = bases[i] end
    if changedTemplates[entry.name] then
        for _, base in ipairs(bases) do
            if base:find("\n/startattack\n", 1, true) then list[#list + 1] = (base:gsub("\n/startattack\n", "\n", 1))
            else
                local head, rest = base:match("^(#showtooltip[^\n]*)\n(.*)$")
                if head then list[#list + 1] = head .. "\n/startattack\n" .. rest end
            end
            if base:find("[nostealth] ", 1, true) then list[#list + 1] = (base:gsub("%[nostealth%] ", "", 1)) end
        end
    end
    return list
end
-- The spells (and items) a macro casts, whatever its conditions, ranks,
-- tooltip line or extra lines like /startattack: "/cast [@mouseover,harm]
-- [] Lightning Bolt(Rank 3)" and "/cast Lightning Bolt" both cast
-- {lightning bolt}. Slot numbers (/use 13) don't count.
local CAST = {cast = true, use = true, castsequence = true, castrandom = true}
local function castSpells(body)
    local set, count = {}, 0
    for line in ((body or "") .. "\n"):gmatch("([^\n]*)\n") do
        local command, rest = line:match("^%s*/(%a+)%s*(.*)$")
        if command and CAST[command:lower()] then
            command = command:lower()
            if command == "castsequence" then rest = rest:gsub("reset=%S+%s*", "") end
            for option in rest:gmatch("[^;]+") do
                option = option:gsub("%b[]", "")
                -- Only sequences and random casts list several spells with commas
                -- (an item name may have a comma of its own).
                local pattern = (command == "castsequence" or command == "castrandom") and "[^,]+" or ".+"
                for spell in option:gmatch(pattern) do
                    spell = spell:gsub("^%s*!?%s*", ""):gsub("%s*%([^%)]*%)%s*$", ""):gsub("%s+$", "")
                    if spell ~= "" and not spell:match("^%d+%s*%d*$") and not set[spell:lower()] then set[spell:lower()] = true; count = count + 1 end
                end
            end
        end
    end
    return set, count
end
MacroForge.CastSpells = castSpells
-- A macro of yours (General or Character, any name) that casts exactly what
-- this template casts: it counts as this macro, even with your own text.
-- Returns its index. Never used to change a macro, only to know it is there.
function MacroForge:SameAction(entry, body)
    if not GetNumMacros or not GetMacroInfo or entry.name == "1-shot combo" then return nil end
    local wanted, count = castSpells(body)
    local account, character = GetNumMacros()
    if count == 0 then
        -- A slot macro (/use 13): any macro of yours that uses the same slots and nothing else.
        local function slots(text)
            local list = {}
            for line in ((text or "") .. "\n"):gmatch("([^\n]*)\n") do
                local n = line:match("^%s*/use%s+%b[]%s*(%d+)%s*$") or line:match("^%s*/use%s+(%d+)%s*$")
                if n then list[#list + 1] = n end
            end
            table.sort(list); return table.concat(list, ",")
        end
        local want = slots(body)
        if want == "" then return nil end
        local first = (MAX_ACCOUNT_MACROS or 120) + 1
        for _, range in ipairs({{1, account or 0}, {first, first + (character or 0) - 1}}) do
            for index = range[1], range[2] do
                local _, _, existing = GetMacroInfo(index)
                if type(existing) == "string" and not (issecretvalue and issecretvalue(existing)) and slots(existing) == want and select(2, castSpells(existing)) == 0 then return index end
            end
        end
        return nil
    end
    local first = (MAX_ACCOUNT_MACROS or 120) + 1
    local ranges = {{1, account or 0}, {first, first + (character or 0) - 1}}
    for _, range in ipairs(ranges) do
        for index = range[1], range[2] do
            local _, _, existing = GetMacroInfo(index)
            if type(existing) == "string" and not (issecretvalue and issecretvalue(existing)) then
                local have, n = castSpells(existing)
                if n == count then
                    local same = true
                    for spell in pairs(wanted) do if not have[spell] then same = false; break end end
                    if same then return index end
                end
            end
        end
    end
    return nil
end
function MacroForge:EntryExists(entry, body)
    if entry.name=="1-shot combo" then
        local account,character=GetNumMacros()
        local scope=self.scope=="account" and "account" or "character"
        local first=scope=="account" and 1 or (MAX_ACCOUNT_MACROS or 120)+1
        local count=scope=="account" and account or character
        for index=first,first+count-1 do
            local name,_,existing=GetMacroInfo(index)
            if name==self:MacroName(entry) and existing and normalizeBody(existing)==normalizeBody(body) then return true,index end
        end
        return false
    end
    if entry.named or (not entry.class and not entry.characterOnly) then return (GetMacroIndexByName(self:MacroName(entry)) or 0) > 0 end
    local _, count = GetNumMacros()
    local wanted = normalizeBody(body)
    local legacy = {}
    for _, old in ipairs(self:LegacyBodies(entry, body)) do legacy[normalizeBody(old)] = true end
    local legacyIndex
    for index = (MAX_ACCOUNT_MACROS or 120) + 1, (MAX_ACCOUNT_MACROS or 120) + count do
        local _, _, existing = GetMacroInfo(index)
        if existing then
            local text = normalizeBody(existing)
            if text == wanted then return true, index end
            if legacy[text] and not legacyIndex then legacyIndex = index end
        end
    end
    if legacyIndex then return true, legacyIndex end
    -- Moved to General (or put there yourself): it counts as added.
    local account = GetNumMacros()
    for index = 1, account or 0 do
        local _, _, existing = GetMacroInfo(index)
        if existing then
            local text = normalizeBody(existing)
            if text == wanted or legacy[text] then return true, index end
        end
    end
    return false
end
-- Which tab a macro is in: "General" or "Character" (nil: not found).
function MacroForge:TabOf(index)
    if type(index) ~= "number" or index < 1 then return nil end
    return index > (MAX_ACCOUNT_MACROS or 120) and "Character" or "General"
end

function MacroForge:Status(message, isError)
    if self.statusHover and not self.bulkAdding then self.statusHover:Hide() end
    -- Asked from a pop-up after the window closed: nothing to write in.
    if not self.status then return end
    self.status:SetText(message)
    self.status:SetTextColor(isError and 1 or 0.46, isError and 0.42 or 1, isError and 0.42 or 0.76)
end

function MacroForge:ClassNames()
    local names = {}; for name in pairs(classMacros) do names[#names + 1] = name end
    table.sort(names); return names
end
function MacroForge:RaceEntries()
    local entries = {}; addEntries(entries, racials[raceKey()], nil, raceKey(), "racial"); return entries
end
-- Grenade, Break free and the trinkets (every class's PvP list).
function MacroForge:PvPSharedEntries()
    local entries = {}; addEntries(entries, pvpShared, classKey(), nil, "pvp"); return entries
end
function MacroForge:GenericEntries()
    local entries = {}; addEntries(entries, genericMacros, nil, nil, "generic"); return entries
end
function MacroForge:PlayerClass() return classKey() end
function MacroForge:BulkClass() return self.filter == "class" and self.browsedClass or classKey() end
function MacroForge:CreateEntry(entry, confirmed)
    if InCombatLockdown() then self:Status("Leave combat before adding or changing macros.", true); return false end
    -- Macros that ask first (Grenade: which one). "Add all" doesn't ask.
    if entry.prepare and not entry.prepared and not self.bulkAdding then
        local go = function()
            local copy = {}
            for key, value in pairs(entry) do copy[key] = value end
            copy.prepared = true
            if copy.rebuild then local ok, code = pcall(copy.rebuild); if ok then copy.code = code end end
            self:CreateEntry(copy, confirmed)
            if self.Refresh then pcall(self.Refresh, self) end
        end
        if entry.prepare(entry, go) == false then return false end
        if entry.rebuild then local ok, code = pcall(entry.rebuild); if ok then entry.code = code end end
    end
    if entry.class and entry.class ~= classKey() and not confirmed then
        local snapshot = {}
        for key, value in pairs(entry) do snapshot[key] = value end
        snapshot.code = self:BuildMacro(entry)
        self.pendingEntry = snapshot
        StaticPopupDialogs.FOREVERTOOLS_FOREIGN_SINGLE.text = "This is a " .. entry.class .. " macro, but you are a " .. classKey() .. ". Add it to Character macros anyway?"
        KT:ShowPopup("FOREVERTOOLS_FOREIGN_SINGLE")
        return false
    end
    local body = self:BuildMacro(entry)
    local icon = self:MacroIcon(entry)
    if #body > 255 then self.skipReason = "long"; self:Status("Too long for WoW's 255-character limit.", true); return false end
    local name = self:MacroName(entry)
    local exists, existingIndex = self:EntryExists(entry, body)
    -- You already have your own macro for it (another text or name): keep
    -- yours, never add a second one.
    -- (Adding one macro yourself still adds it: you asked for that one.)
    if not exists and self.bulkAdding and self:SameAction(entry, body) then
        self.skipReason = "exists"
        self:Status(entry.name .. " is already in your macros (your own version).")
        return false
    end
    if exists and existingIndex and self:TabOf(existingIndex) == "General" and (entry.class or entry.characterOnly) then
        self.skipReason = "exists"
        self:Status(entry.name .. " is already in your General macros.")
        if not self.bulkAdding then KT:Toast(entry.name .. " is already in General macros") end
        return false
    end
    if exists then
        if entry.class and existingIndex then
            EditMacro(existingIndex, " ", icon, body)
            self:Status(entry.name .. " already exists; blank name and automatic icon applied.")
        else self:Status(entry.name .. " already exists, skipped so it isn't overwritten.", true) end
        self.skipReason = "exists"
        return false
    end
    local scope = self:ScopeFor(entry)
    local accountCount, characterCount = GetNumMacros()
    -- The client is authoritative. Some beta builds expose stale slot constants;
    -- do not reject a valid creation merely because a guessed limit was reached.
    local ok,macroIndex = pcall(CreateMacro,name,icon,body,scope=="character")
    if scope == "character" and not (ok and type(macroIndex)=="number" and macroIndex>0) then
        -- Character tab full: offer the General tab instead (asked, never
        -- done on its own: General macros show on every character).
        local snapshot = {}
        for key, value in pairs(entry) do snapshot[key] = value end
        snapshot.code = body; snapshot.toGeneral = true
        self.skipReason = "full"
        if self.bulkAdding then
            self.overflow = self.overflow or {}
            self.overflow[#self.overflow + 1] = snapshot
        else
            self:OfferGeneral({snapshot})
        end
        return false
    end
    if ok and type(macroIndex)=="number" and macroIndex>0 then
        local destination = scope == "character" and "Character" or "General"
        self:Status("Added " .. entry.name .. " to " .. destination .. " macros.")
        if not self.bulkAdding then KT:Toast("Added to " .. string.lower(destination) .. " macros") end
        -- Macros that follow the game (Bandage, Eat & Drink) catch up at once.
        for _,key in ipairs({"Bandage","FoodWater","Cures"}) do
            local follow=KT.modules[key]; if follow and follow.Update then C_Timer.After(0,function() follow.best=nil; pcall(follow.Update,follow) end) end
        end
        return true
    end
    self.skipReason = "full"
    self:Status("WoW couldn't create the macro. Is the tab full?", true)
    return false
end

-- Macro icon. Normally the question mark, so WoW shows the spell's own icon
-- (#showtooltip). With "Icons for unlearned spells" on, a spell you have not
-- learned yet gets its real icon right away (from your spellbook's upcoming
-- spells, or the template), so bars can be set up from level 1.
function MacroForge:MacroIcon(entry)
    if KT.db.macroUnlearnedIcons ~= true or not entry.class then return 134400 end
    -- Your own macros are named by you, not after a spell: the spell is the
    -- one the macro text shows or casts first.
    local spellName = entry.name
    local custom = entry.kind == "custom" or entry.category == "custom"
    if custom then
        local text = "\n" .. (self:BuildMacro(entry) or "")
        spellName = text:match("\n#showtooltip[ \t]+([^\n]+)") or text:match("\n/cast[ \t]+([^\n]+)") or text:match("\n/use[ \t]+([^\n]+)")
        if spellName then spellName = spellName:gsub("^%b[]%s*", ""):gsub("%s*%(.-%)%s*$", ""):gsub("%s+$", "") end
        if not spellName or spellName == "" then return 134400 end
    end
    local book = KT.modules.CustomKeybinds
    local ok, spells = pcall(book.LearnedSpells, book)
    if ok and type(spells) == "table" then
        local wanted = spellName:lower()
        for _, spell in ipairs(spells) do if type(spell.name) == "string" and spell.name:lower() == wanted then return 134400 end end
    end
    -- One spellbook scan per spellbook change, not one per macro.
    if self.futureFor ~= spells or not self.futureIcons then self:LearnLevels(); self.futureFor = spells end
    local future = self.futureIcons and self.futureIcons[spellName]
    if type(future) == "number" then return future end
    -- A placeholder (the note icon of your own macros) is never used as the
    -- macro's icon: the question mark lets the game show the spell's icon.
    if custom then return 134400 end
    return iconFile(entry.icon) or iconFile("INV_Misc_Book_09") or 134400
end
-- Level each spell is learned at, from your own spellbook (it also lists
-- spells you have not learned yet). Spells you already know count as level 0.
function MacroForge:LearnLevels()
    local levels, icons = {}, {}
    self.futureIcons = icons
    if not (C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and C_SpellBook.GetSpellBookItemInfo) then return levels end
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    local future = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.FutureSpell or 2
    local ok = pcall(function()
        for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
            local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
            if info and not info.offSpecID or (info and info.offSpecID == 0) then
                for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                    local item = C_SpellBook.GetSpellBookItemInfo(slot, bank)
                    if item and type(item.name) == "string" then
                        local level = 0
                        if item.itemType == future then
                            if item.iconID and not (issecretvalue and issecretvalue(item.iconID)) then icons[item.name] = item.iconID end
                            level = C_SpellBook.GetSpellBookItemLevelLearned and C_SpellBook.GetSpellBookItemLevelLearned(slot, bank) or 99
                            if type(level) ~= "number" or (issecretvalue and issecretvalue(level)) then level = 99 end
                        end
                        if levels[item.name] == nil or level < levels[item.name] then levels[item.name] = level end
                    end
                end
            end
        end
    end)
    -- Talent spells (Stormstrike and the like) are not in the spellbook until
    -- learned; the talent list has their icons.
    if type(GetNumTalentTabs) == "function" and type(GetNumTalents) == "function" and type(GetTalentInfo) == "function" then
        pcall(function()
            for tab = 1, math.min(GetNumTalentTabs() or 0, 4) do
                for index = 1, math.min(GetNumTalents(tab) or 0, 60) do
                    local name, icon = GetTalentInfo(tab, index)
                    if type(name) == "string" and not (issecretvalue and (issecretvalue(name) or issecretvalue(icon))) and icons[name] == nil then
                        if type(icon) == "number" then icons[name] = icon
                        elseif type(icon) == "string" and GetFileIDFromPath then
                            local id = GetFileIDFromPath(icon); if type(id) == "number" and id > 0 then icons[name] = id end
                        end
                    end
                end
            end
        end)
    end
    self:RememberIcons(icons)
    return ok and levels or {}
end
-- The game's own icon for every spell a character has seen (learned, in the
-- spellbook for later, or a talent), kept per class for the whole account.
-- Lists use it before the built-in icon names, so a spell shows its real
-- icon on every character and in other classes' lists once seen anywhere.
function MacroForge:RememberIcons(future)
    local class = classKey(); if not class or not KT.dbReady then return end
    if type(KT.db.spellIcons) ~= "table" then KT.db.spellIcons = {} end
    local store = KT.db.spellIcons[class]; if type(store) ~= "table" then store = {}; KT.db.spellIcons[class] = store end
    -- The generic book (what the game shows for some class skills) is never kept.
    local bookIcon = iconFile("INV_Misc_Book_09")
    for name, id in pairs(future or {}) do if type(id) == "number" and id > 0 and id ~= bookIcon then store[name] = id end end
    local book = KT.modules.CustomKeybinds
    local ok, spells = pcall(book and book.LearnedSpells or function() end, book)
    if ok and type(spells) == "table" then
        for _, spell in ipairs(spells) do
            if type(spell.name) == "string" and type(spell.icon) == "number" and spell.icon > 0 and not (issecretvalue and issecretvalue(spell.icon)) and spell.icon ~= bookIcon then store[spell.name] = spell.icon end
        end
    end
end
function MacroForge:SeenIcon(className, name)
    local all = KT.db and KT.db.spellIcons
    local store = type(all) == "table" and all[className]
    local id = type(store) == "table" and store[name]
    return type(id) == "number" and id > 0 and id or nil
end
-- /ft iconaudit: your class's macros whose built-in icon differs from the
-- game's. Kept in your saved settings too, so the list can be fixed.
function MacroForge:IconAudit()
    local class = classKey(); if not class then return end
    self:LearnLevels()
    local lines, wrong = {}, {}
    local book = KT.modules.CustomKeybinds
    for _, entry in ipairs(self:BulkEntries(class)) do
        if entry.icon and not entry.fixedIcon and entry.category ~= "generic" then
            local listed = iconFile(entry.icon)
            local game = entry.liveIcon or (self.futureIcons and self.futureIcons[entry.name]) or self:SeenIcon(class, entry.name)
            if game == iconFile("INV_Misc_Book_09") then game = nil end
            if not listed then
                lines[#lines + 1] = entry.name .. ": built-in icon " .. entry.icon .. " doesn't exist" .. (game and (", game uses " .. game) or "")
                wrong[entry.name] = {listed = entry.icon, game = game or false}
            elseif game and game ~= listed then
                lines[#lines + 1] = entry.name .. ": built-in " .. entry.icon .. " (" .. listed .. "), game uses " .. game
                wrong[entry.name] = {listed = entry.icon, game = game}
            end
        end
    end
    if type(KT.db.iconAudit) ~= "table" then KT.db.iconAudit = {} end
    KT.db.iconAudit[class] = wrong
    print("|cffffd100ForeverTools icon audit (" .. class .. "):|r " .. (#lines == 0 and "every icon matches the game." or (#lines .. " differ:")))
    for _, l in ipairs(lines) do print("  " .. l) end
end
-- Learned from a book, not a trainer: listed for your own class only once
-- you know them (plain Polymorph is always there).
local BOOK_SPELLS = {["Polymorph: Pig"] = true, ["Polymorph: Turtle"] = true}
MacroForge.BOOK_SPELLS = BOOK_SPELLS
function MacroForge:BulkEntries(className)
    className = className or self:BulkClass()
    local entries = {}
    addEntries(entries, classMacros[className], className, nil, "class")
    self:AddLearnedEntries(entries,className)
    if className == classKey() then
        local levels = self:LearnLevels()
        for i = #entries, 1, -1 do
            local name = entries[i].name
            if BOOK_SPELLS[name] and levels[name] ~= 0 and not entries[i].fromSpellbook then table.remove(entries, i) end
        end
    end
    -- Your own class: spells you know first, then by the level you learn them,
    -- so running out of macro slots only affects spells for later levels.
    if className == classKey() then
        local levels = self:LearnLevels()
        if next(levels) then
            for i, entry in ipairs(entries) do
                entry.sortIndex = i
                entry.learnLevel = levels[entry.name]
            end
            table.sort(entries, function(a, b)
                local la, lb = a.learnLevel or 100, b.learnLevel or 100
                if la ~= lb then return la < lb end
                return a.sortIndex < b.sortIndex
            end)
        end
    end
    return entries
end

-- Names in a readable list: "A, B, C and 3 more".
local function nameList(names, limit)
    limit = limit or 12
    local shown = {}
    for i = 1, math.min(#names, limit) do shown[i] = names[i] end
    local text = table.concat(shown, ", ")
    if #names > limit then text = text .. " and " .. (#names - limit) .. " more" end
    return text
end
-- Macros the player hid from the list (per account). Hidden macros are
-- also never added by Add all; the Hidden filter shows them again.
function MacroForge:HiddenKey(entry) return (entry.class or entry.race or "Generic") .. "|" .. entry.name end
-- A stored value of true means hidden, "deleted" means deleted; both live
-- in the Hidden view and can be brought back from there.
function MacroForge:HiddenState(entry)
    local value = type(KT.db.hiddenMacros) == "table" and KT.db.hiddenMacros[self:HiddenKey(entry)]
    if value == "deleted" then return "deleted" end
    return value and "hidden" or nil
end
function MacroForge:IsHidden(entry) return self:HiddenState(entry) ~= nil end
function MacroForge:SetHidden(entry, hidden, deleted)
    self.counts = nil
    if type(KT.db.hiddenMacros) ~= "table" then KT.db.hiddenMacros = {} end
    KT.db.hiddenMacros[self:HiddenKey(entry)] = hidden and (deleted and "deleted" or true) or nil
    local count = 0; for _ in pairs(KT.db.hiddenMacros) do count = count + 1 end
    if count == 0 then self.showHidden = false end
    self:RenderList()
    if KT.RefreshDock and self.frame then KT:RefreshDock(self.frame) end
    if hidden then KT:Toast(entry.name .. (deleted and " deleted." or " hidden.") .. " Open Hidden to bring it back.", 3)
    else KT:Toast(entry.name .. " is back in the list.", 2) end
end
-- The X on a row. In the list it moves the macro to Hidden as deleted (it
-- can come back). In the Hidden view, a macro you made yourself is removed
-- for good, after asking.
function MacroForge:DeleteEntry(entry)
    if not entry then return end
    if not (self.showHidden and entry.category == "custom") then self:SetHidden(entry, true, true); return end
    KT:Confirm("Delete your macro \"" .. entry.name .. "\" for good? This cannot be undone.", function()
        local list = type(KT.db.customMacros) == "table" and KT.db.customMacros or {}
        for index = #list, 1, -1 do if list[index] == entry then table.remove(list, index) end end
        if type(KT.db.hiddenMacros) == "table" then KT.db.hiddenMacros[self:HiddenKey(entry)] = nil end
        if type(KT.db.macroHistory) == "table" then KT.db.macroHistory[KT:MacroKey(entry)] = nil end
        if type(KT.db.macroMouseover) == "table" then KT.db.macroMouseover[KT:MacroKey(entry)] = nil end
        self.entriesCache, self.entriesKey = nil, nil
        if self:HiddenCount() == 0 then self.showHidden = false end
        if self.selectedMacro == entry then self.selectedMacro = nil; self:Select(self:AllEntries()[1])
        else self:RenderList() end
        if KT.RefreshDock and self.frame then KT:RefreshDock(self.frame) end
        KT:Toast(entry.name .. " deleted.", 2)
    end)
end
-- Everything hidden or deleted, wherever it came from: this character's
-- list, Generic and the other classes' lists. Hidden ones first.
function MacroForge:HiddenEntries()
    local filter, browsed = self.filter, self.browsedClass
    local seen, hidden, deleted = {}, {}, {}
    local function collect()
        for _, entry in ipairs(self:BuildEntries()) do
            if entry.category ~= "classPicker" then
                local key, state = self:HiddenKey(entry), self:HiddenState(entry)
                if state and not seen[key] then
                    seen[key] = true
                    local list = state == "deleted" and deleted or hidden
                    list[#list + 1] = entry
                end
            end
        end
    end
    self.filter, self.browsedClass = "mine", nil; collect()
    self.filter = "generic"; collect()
    for _, name in ipairs(self:ClassNames()) do
        if name ~= classKey() then self.filter, self.browsedClass = "class", name; collect() end
    end
    self.filter, self.browsedClass = filter, browsed
    return hidden, deleted
end
function MacroForge:HiddenCount()
    local count = 0; for _ in pairs(type(KT.db.hiddenMacros) == "table" and KT.db.hiddenMacros or {}) do count = count + 1 end
    return count
end
function MacroForge:AddableEntries(className)
    className = className or self:BulkClass()
    local list = {}
    for _, entry in ipairs(self:BulkEntries(className)) do
        if not self:IsBulkExcluded(className, entry.name) and not self:IsHidden(entry) then list[#list + 1] = entry end
    end
    return list
end
-- Mouseover for one macro: your own choice for it (the Mouseover button on
-- that macro), otherwise the Bulk Mouseover setting.
function MacroForge:EntryMouseover(entry)
    if type(KT.db.macroMouseover) == "table" then
        local key = KT:MacroKey(entry)
        local own = KT.db.macroMouseover[key]
        -- An exception equal to the row setting is no exception: forget it.
        if own == (self.bulkMouseover == true) then KT.db.macroMouseover[key] = nil
        elseif type(own) == "boolean" then return own end
    end
    return self.bulkMouseover == true
end
-- Character macros are full: ask whether these go to General macros.
function MacroForge:OfferGeneral(list)
    if type(list) ~= "table" or #list == 0 then return end
    local accountCount = GetNumMacros()
    local room = math.max(0, (MAX_ACCOUNT_MACROS or 120) - (accountCount or 0))
    self.pendingGeneral = list
    local what = #list == 1 and (list[1].name or "this macro") or (#list .. " macros")
    local text = "Your Character macros are full.\n\nAdd " .. what .. " to General macros instead? General macros are shared by all your characters."
    if room < #list then text = text .. "\n\n|cffff6b6bGeneral has room for " .. room .. ".|r" end
    StaticPopupDialogs.FOREVERTOOLS_CHAR_FULL = StaticPopupDialogs.FOREVERTOOLS_CHAR_FULL or {button1 = "Add to General", button2 = "Cancel", timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
        OnAccept = function() MacroForge:AddPendingGeneral() end,
        OnCancel = function() MacroForge.pendingGeneral = nil end}
    StaticPopupDialogs.FOREVERTOOLS_CHAR_FULL.text = text
    KT:ShowPopup("FOREVERTOOLS_CHAR_FULL")
end
function MacroForge:AddPendingGeneral()
    local list = self.pendingGeneral; self.pendingGeneral = nil
    if type(list) ~= "table" then return 0 end
    local added = 0
    for _, entry in ipairs(list) do
        self.skipReason = nil
        local quiet = self.bulkAdding; self.bulkAdding = #list > 1 or nil
        if self:CreateEntry(entry, true) then added = added + 1 end
        self.bulkAdding = quiet
    end
    if #list > 1 then
        self:Status(string.format("%d macros added to General macros.", added), added < #list)
        if added > 0 then KT:Toast(string.format("Added %d general macros", added)) end
    end
    if self.Changed then self:Changed() end
    if self.UpdateBulkInfo then self:UpdateBulkInfo() end
    return added
end
function MacroForge:CreateBulk(className, chosen)
    if InCombatLockdown() then self:Status("Leave combat before adding macros.", true); return end
    local entries = chosen or self:AddableEntries(className)
    local rank, mouseover = self.selectedRank, self.mouseover
    self.selectedRank, self.mouseover = "max", self.bulkMouseover == true
    local created = 0; self.bulkAdding = true; self.overflow = nil
    local skipped = {exists = {}, full = {}, long = {}}
    for _, entry in ipairs(entries) do
        self.skipReason = nil
        self.mouseover = self:EntryMouseover(entry)
        if self:CreateEntry(entry, true) then created = created + 1
        else
            local list = skipped[self.skipReason or "full"] or skipped.full
            list[#list + 1] = entry.name .. ((entry.learnLevel or 0) > 0 and entry.learnLevel < 99 and (" (level " .. entry.learnLevel .. ")") or "")
        end
    end
    self.bulkAdding = nil; self.selectedRank, self.mouseover = rank, mouseover
    local total = #skipped.exists + #skipped.full + #skipped.long
    -- Keep the list so the status line can show it on hover.
    local lines = {}
    if #skipped.full > 0 then lines[#lines + 1] = "|cffff6b6bNo room:|r " .. nameList(skipped.full, 40) end
    if #skipped.exists > 0 then lines[#lines + 1] = "|cffffd100Already in your macros:|r " .. nameList(skipped.exists, 40) end
    if #skipped.long > 0 then lines[#lines + 1] = "|cffff6b6bToo long for WoW:|r " .. nameList(skipped.long, 40) end
    self.skippedText = total > 0 and table.concat(lines, "\n\n") or nil
    if total == 0 then
        self:Status(string.format("%d class macros added to Character.", created))
    else
        self:Status(string.format("%d class macros added; %d skipped. Hover to see which.", created, total), #skipped.full + #skipped.long > 0)
    end
    self.statusHover:SetShown(total > 0)
    if created > 0 then KT:Toast(string.format("Added %d character macros", created)) end
    self:UpdateBulkInfo()
    local overflow = self.overflow; self.overflow = nil
    if overflow and #overflow > 0 then self:OfferGeneral(overflow) end
end

local function sameEntry(a, b)
    return a and b and a.name == b.name and a.class == b.class and a.race == b.race
end

function MacroForge:Select(entry)
    KT:FlushMacroRevision(self.selectedMacro)
    self.selectedMacro, self.selectedRank, self.mouseover = entry, "max", self:EntryMouseover(entry)
    self.quickSpell=nil
    if self.spellChoice then
        self.spellChoice.value=nil;self.spellChoice.label:SetText("Add another spell…")
        self.spellChoice.icon:SetTexture("Interface\\Icons\\"..KT.icons.add)
    end
    if self.historyPanel then self.historyPanel:Hide() end
    if self.advancedPanel then self.advancedPanel:Hide() end
    self:UpdatePreview()
    self:RenderList()
end
-- A saved text that is only a default (the other mouseover setting, another
-- default version) is not an edit: drop it so the preview shows what Add
-- would actually create.
function MacroForge:ForgetDefaultBody(entry)
    local record = KT.db.macroHistory and KT.db.macroHistory[KT:MacroKey(entry)]
    if not record or type(record.body) ~= "string" or entry.code then return end
    local current = self:BuildMacro(entry)
    local saved = normalizeBody(record.body)
    -- false (not nil): nil would bring back the last saved version.
    if saved == normalizeBody(current) then record.body = false; record.dirty = nil; return end
    for _, old in ipairs(self:LegacyBodies(entry, current)) do
        if saved == normalizeBody(old) then record.body = false; record.dirty = nil; return end
    end
end
function MacroForge:LearnedSpellChoices()
    local book=KT.modules.CustomKeybinds
    if not book or not book.LearnedSpells then return {} end
    local ok,spells=pcall(book.LearnedSpells,book)
    if not ok or type(spells)~="table" then return {} end
    local choices={}
    for _,spell in ipairs(spells) do
        if type(spell.name)=="string" and (not issecretvalue or not issecretvalue(spell.name)) then
            choices[#choices+1]={value=spell.value,label=spell.label or spell.name,icon=spell.icon,name=spell.name}
        end
    end
    return choices
end
function MacroForge:EditQuickLine(line)
    if not self.selectedMacro then return end
    local old=self.preview:GetText() or ""
    local rows,found={},false
    for row in (old.."\n"):gmatch("(.-)\n") do
        if row==line then found=true else rows[#rows+1]=row end
    end
    while #rows>0 and rows[#rows]=="" do table.remove(rows) end
    if not found then
        -- Stop casting and item uses go before the spell (after the # lines
        -- and equip lines), so they happen first; start attack goes last.
        local at=#rows+1
        if line=="/stopcasting" or line:match("^/use %d+$") then
            at=1
            while rows[at] and (rows[at]:sub(1,1)=="#" or rows[at]:match("^/equipslot") or (line~="/stopcasting" and (rows[at]=="/stopcasting" or rows[at]:match("^/use %d+$")))) do at=at+1 end
        end
        table.insert(rows,at,line)
    end
    local body=table.concat(rows,"\n")
    if #body>255 then self:Status("Too long for a WoW macro (255 bytes).",true);return end
    self.preview:SetText(body)
    KT:StoreMacroBody(self.selectedMacro, body)
    self:RefreshQuickButtons(); self:UpdateDefaultButton()
end
function MacroForge:AddQuickSpell()
    if not self.selectedMacro or not self.quickSpell then self:Status("Choose a learned spell first.",true);return end
    local choice
    for _,spell in ipairs(self:LearnedSpellChoices()) do if spell.value==self.quickSpell then choice=spell;break end end
    if not choice then self:Status("That spell is no longer learned.",true);return end
    local old=self.preview:GetText() or ""
    local line="/cast "..choice.label
    if old:find(line,1,true) then self:Status("That spell is already in the macro.");return end
    local body=old:gsub("%s+$","")
    if body=="#showtooltip" then body=body.." "..choice.label end
    body=body..(body~="" and "\n" or "")..line
    if #body>255 then self:Status("Too long for a WoW macro (255 bytes).",true);return end
    self.preview:SetText(body)
    KT:StoreMacroBody(self.selectedMacro, body)
    self:UpdateDefaultButton()
    self:Status("Added "..choice.name.." to this macro.")
end
function MacroForge:RefreshQuickButtons()
    if not self.quickButtons or not self.preview then return end
    local body="\n"..(self.preview:GetText() or "").."\n"
    for _,entry in ipairs(self.quickButtons) do
        local on=body:find("\n"..entry.line.."\n",1,true)~=nil
        KT:SetSelected(entry.button,on)
        if entry.name then entry.button.label:SetText(entry.name..(on and ": On" or "")) end
    end
    if self.otherGear then
        local n=0
        for row in body:gmatch("[^\n]+") do local slot=row:match("^/use (%d+)$"); if slot and slot~="13" and slot~="14" then n=n+1 end end
        self.otherGear.label:SetText(n>0 and ("Other gear: "..n) or "Other gear...")
        KT:SetSelected(self.otherGear,n>0)
    end
    self:RefreshEquip()
end
-- Equip lines: "/equipslot <slot> <item name>" puts a chosen item in a gear
-- slot, for example a weapon swap that goes with the macro's spell.
-- Which slots an item fits, by the game's own equip-location names.
local EQUIP_FITS={
    INVTYPE_HEAD={1},INVTYPE_NECK={2},INVTYPE_SHOULDER={3},INVTYPE_BODY={4},INVTYPE_CHEST={5},INVTYPE_ROBE={5},
    INVTYPE_WAIST={6},INVTYPE_LEGS={7},INVTYPE_FEET={8},INVTYPE_WRIST={9},INVTYPE_HAND={10},
    INVTYPE_FINGER={11,12},INVTYPE_TRINKET={13,14},INVTYPE_CLOAK={15},
    INVTYPE_WEAPON={16,17},INVTYPE_WEAPONMAINHAND={16},INVTYPE_2HWEAPON={16},
    INVTYPE_WEAPONOFFHAND={17},INVTYPE_SHIELD={17},INVTYPE_HOLDABLE={17},
    -- Ranged weapons sit in the ranged slot where the game has one, else in the main hand.
    INVTYPE_RANGED={18,16},INVTYPE_RANGEDRIGHT={18,16},INVTYPE_THROWN={18},INVTYPE_RELIC={18},
    INVTYPE_TABARD={19},
}
-- Weapons first: those are the swaps the game also allows in a fight.
MacroForge.equipSlots={{18,"Ranged"},{13,"Trinket 1"},{14,"Trinket 2"},{11,"Ring 1"},{12,"Ring 2"},
    {1,"Head"},{2,"Neck"},{3,"Shoulders"},{15,"Back"},{5,"Chest"},{4,"Shirt"},{19,"Tabard"},{9,"Wrist"},{10,"Hands"},{6,"Waist"},{7,"Legs"},{8,"Feet"}}
local function plain(v) return (not issecretvalue or not issecretvalue(v)) and v~=nil end
local function linkName(link)
    if not plain(link) or type(link)~="string" then return end
    return link:match("%[(.-)%]")
end
local function fits(item,slot)
    local instant=(C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not instant or item==nil then return false end
    local ok,_,_,_,equipLoc=pcall(instant,item)
    if not ok or not plain(equipLoc) then return false end
    -- A one-hand weapon only goes in the off hand if you can dual wield.
    if slot==17 and equipLoc=="INVTYPE_WEAPON" and CanDualWield then
        local okDual,dual=pcall(CanDualWield)
        if okDual and plain(dual) and not dual then return false end
    end
    for _,candidate in ipairs(EQUIP_FITS[equipLoc] or {}) do if candidate==slot then return true end end
    return false
end
MacroForge.Fits=fits
-- Worn slots whose item can also go in another slot (the other hand, the
-- other ring or trinket).
local PAIRED={[16]={17,18},[17]={16},[18]={16},[11]={12},[12]={11},[13]={14},[14]={13}}
local SLOT_NAMES={[16]="main hand",[17]="off hand",[18]="ranged slot",[11]="ring 1",[12]="ring 2",[13]="trinket 1",[14]="trinket 2"}
-- The item this macro equips in a slot, read from its text (nil if none).
function MacroForge:EquipLine(slot,text)
    text=text or (self.preview and self.preview:GetText()) or ""
    for row in (text.."\n"):gmatch("(.-)\n") do
        local number,name=row:match("^/equipslot%s+(%d+)%s+(.-)%s*$")
        if tonumber(number)==slot and name~="" then return (name:gsub('^"(.*)"$',"%1")) end
    end
end
-- The game's own color for an item quality (grey, white, green, blue,
-- purple, orange), as a color code; nil when it is not known.
local function qualityCode(quality)
    if not plain(quality) or type(quality)~="number" then return nil end
    local r,g,b
    local entry=type(ITEM_QUALITY_COLORS)=="table" and ITEM_QUALITY_COLORS[quality]
    if type(entry)=="table" and type(entry.r)=="number" then r,g,b=entry.r,entry.g,entry.b
    else
        local get=(C_Item and C_Item.GetItemQualityColor) or GetItemQualityColor
        if get then local ok,cr,cg,cb=pcall(get,quality); if ok and type(cr)=="number" and type(cg)=="number" and type(cb)=="number" then r,g,b=cr,cg,cb end end
    end
    if not r then return nil end
    return string.format("|cff%02x%02x%02x",math.floor(r*255+.5),math.floor(g*255+.5),math.floor(b*255+.5))
end
-- The quality of an item by name: what you wear in that slot, else what the
-- game knows about the name (items in your bags).
function MacroForge:EquipQuality(slot,name)
    if type(name)~="string" or name=="" then return nil end
    if GetInventoryItemLink and GetInventoryItemQuality then
        local ok,link=pcall(GetInventoryItemLink,"player",slot)
        if ok and linkName(link)==name then
            local okQuality,quality=pcall(GetInventoryItemQuality,"player",slot)
            if okQuality and plain(quality) and type(quality)=="number" then return quality end
        end
    end
    local get=(C_Item and C_Item.GetItemInfo) or GetItemInfo
    if get then
        local ok,_,_,quality=pcall(get,name)
        if ok and plain(quality) and type(quality)=="number" then return quality end
    end
end
-- An item name in its quality color, like the game shows it.
function MacroForge:ColoredItem(name,quality)
    local code=qualityCode(quality)
    return code and (code..name.."|r") or name
end
-- What can go in this slot: what you wear there now, then soulbound items in
-- your bags that fit it. Read when the menu opens, never while playing.
function MacroForge:EquipChoices(slot)
    local list={{value="",label="None (remove from macro)",icon="Interface\\Icons\\INV_Misc_QuestionMark"}}
    local seen={}
    local function add(name,icon,suffix,quality)
        if type(name)~="string" or name=="" or seen[name] then return end
        seen[name]=true
        if quality==nil then quality=self:EquipQuality(slot,name) end
        list[#list+1]={value=name,label=self:ColoredItem(name,quality)..(suffix or ""),icon=plain(icon) and icon or nil,tooltipTitle=name}
    end
    if GetInventoryItemLink then
        local ok,link=pcall(GetInventoryItemLink,"player",slot)
        if ok then
            local icon; if GetInventoryItemTexture then local okIcon,texture=pcall(GetInventoryItemTexture,"player",slot); if okIcon then icon=texture end end
            add(linkName(link),icon," (equipped)")
        end
        -- Worn in the other hand (or the other ring or trinket slot) and fits
        -- here too: a dual wielder can swap hands.
        for _,other in ipairs(PAIRED[slot] or {}) do
            local okOther,otherLink=pcall(GetInventoryItemLink,"player",other)
            local id=okOther and plain(otherLink) and type(otherLink)=="string" and tonumber(otherLink:match("item:(%d+)"))
            if id and fits(id,slot) then
                local icon; if GetInventoryItemTexture then local okIcon,texture=pcall(GetInventoryItemTexture,"player",other); if okIcon then icon=texture end end
                add(linkName(otherLink),icon," (in your "..SLOT_NAMES[other]..")")
            end
        end
    end
    if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
        for bag=0,(tonumber(NUM_TOTAL_EQUIPPED_BAG_SLOTS) or tonumber(NUM_BAG_SLOTS) or 4) do
            local okCount,count=pcall(C_Container.GetContainerNumSlots,bag)
            for index=1,(okCount and plain(count) and type(count)=="number" and count or 0) do
                local ok,info=pcall(C_Container.GetContainerItemInfo,bag,index)
                if ok and type(info)=="table" and plain(info.isBound) and info.isBound and plain(info.itemID) and fits(info.itemID,slot) then
                    add((plain(info.itemName) and type(info.itemName)=="string" and info.itemName) or linkName(info.hyperlink),info.iconFileID,nil,
                        plain(info.quality) and type(info.quality)=="number" and info.quality or nil)
                end
            end
        end
    end
    -- An item the macro names that you no longer carry stays in the list.
    local current=self:EquipLine(slot)
    if current and not seen[current] then add(current,nil," (not in your bags)") end
    return list
end
-- Every weapon you carry (worn in either hand or the ranged slot, or in
-- your bags) for one hand. Weapons that can't go in that hand stay in the
-- list, greyed, with the reason (a two-hander for the off hand, a one-hander
-- for the off hand without dual wield). Unbound items are marked: equipping
-- one binds it (the game asks first).
local WEAPON_LOCS={INVTYPE_WEAPON="One-hand",INVTYPE_WEAPONMAINHAND="Main hand",INVTYPE_2HWEAPON="Two-hand",INVTYPE_WEAPONOFFHAND="Off hand",
    INVTYPE_SHIELD="Shield",INVTYPE_HOLDABLE="Held in off hand",INVTYPE_RANGED="Ranged",INVTYPE_RANGEDRIGHT="Ranged",INVTYPE_THROWN="Thrown"}
function MacroForge:WeaponChoices(slot)
    local list={{value="",label="None (no swap)",icon="Interface\\Icons\\INV_Misc_QuestionMark"}}
    local seen={}
    local instant=(C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local function loc(item)
        if not instant or item==nil then return end
        local ok,_,_,_,equipLoc=pcall(instant,item)
        if ok and plain(equipLoc) then return equipLoc end
    end
    local function add(name,id,icon,where,quality,unbound,link)
        if type(name)~="string" or name=="" or seen[name] then return end
        local equipLoc=loc(id or name); local kind=equipLoc and WEAPON_LOCS[equipLoc]
        if not kind then return end
        seen[name]=true
        local ok=fits(id or name,slot)
        local why
        if not ok then
            if equipLoc=="INVTYPE_2HWEAPON" then why="Two-handed: only the main hand."
            elseif equipLoc=="INVTYPE_WEAPON" and slot==17 then why="You can't dual wield yet."
            elseif slot==16 then why="Only goes in the off hand."
            else why="Doesn't go in this hand." end
        end
        if quality==nil then quality=self:EquipQuality(slot,name) end
        local tip=kind..(where and (", "..where) or "")..(unbound and ". Not bound yet: equipping it binds it to you (the game asks first)." or ".")..(why and ("\n"..why) or "")
        list[#list+1]={value=name,label=self:ColoredItem(name,quality).."  |cff9a8f7a"..kind..(where and (", "..where) or "").."|r",icon=plain(icon) and icon or nil,
            tooltipTitle=name,tooltip=tip,disabled=not ok,hyperlink=plain(link) and type(link)=="string" and link or nil}
    end
    if GetInventoryItemLink then
        for _,worn in ipairs({16,17,18}) do
            local okL,link=pcall(GetInventoryItemLink,"player",worn)
            local id=okL and plain(link) and type(link)=="string" and tonumber(link:match("item:(%d+)"))
            if id then
                local icon; if GetInventoryItemTexture then local okIcon,texture=pcall(GetInventoryItemTexture,"player",worn); if okIcon then icon=texture end end
                add(linkName(link),id,icon,"worn in your "..SLOT_NAMES[worn],nil,nil,link)
            end
        end
    end
    if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
        for bag=0,(tonumber(NUM_TOTAL_EQUIPPED_BAG_SLOTS) or tonumber(NUM_BAG_SLOTS) or 4) do
            local okCount,count=pcall(C_Container.GetContainerNumSlots,bag)
            for index=1,(okCount and plain(count) and type(count)=="number" and count or 0) do
                local ok,info=pcall(C_Container.GetContainerItemInfo,bag,index)
                if ok and type(info)=="table" and plain(info.itemID) and info.itemID then
                    local name=(plain(info.itemName) and type(info.itemName)=="string" and info.itemName) or linkName(info.hyperlink)
                    add(name,info.itemID,info.iconFileID,"in your bags",plain(info.quality) and type(info.quality)=="number" and info.quality or nil,plain(info.isBound) and info.isBound==false,info.hyperlink)
                end
            end
        end
    end
    local current=self:EquipLine(slot)
    if current and not seen[current] then
        seen[current]=true
        list[#list+1]={value=current,label=current.."  |cff9a8f7anot in your bags|r",tooltipTitle=current,tooltip="This macro names it, but you don't carry it now."}
    end
    return list
end
-- Set, replace or remove (name "" or nil) the equip line for a slot. Equip
-- lines sit right under the # lines, so the swap comes before the cast.
function MacroForge:SetEquipLine(slot,name)
    if not self.selectedMacro or not self.preview then return end
    local old=self.preview:GetText() or ""
    local head,equips,rest={},{},{}
    for row in (old.."\n"):gmatch("(.-)\n") do
        local number=row:match("^/equipslot%s+(%d+)%s")
        if number then
            if tonumber(number)~=slot then equips[#equips+1]=row end
        elseif row:sub(1,1)=="#" and #rest==0 and #equips==0 then head[#head+1]=row
        else rest[#rest+1]=row end
    end
    if type(name)=="string" and name~="" then equips[#equips+1]="/equipslot "..slot.." "..name end
    local rows={}
    for _,group in ipairs({head,equips,rest}) do for _,row in ipairs(group) do rows[#rows+1]=row end end
    while #rows>0 and rows[#rows]=="" do table.remove(rows) end
    local body=table.concat(rows,"\n")
    if #body>255 then self:Status("Too long for a WoW macro (255 bytes).",true); return end
    if body==old then return end
    self.preview:SetText(body)
    KT:StoreMacroBody(self.selectedMacro, body)
    self:RefreshQuickButtons(); self:UpdateDefaultButton()
    if type(name)=="string" and name~="" then
        local other=(slot==16 and 17) or (slot==17 and 16) or (slot==11 and 12) or (slot==12 and 11) or (slot==13 and 14) or (slot==14 and 13)
        if other and self:EquipLine(other,body)==name then
            self:Status("Both slots name "..name..": with two of the same, the game can move the same one twice.",true)
        else self:Status("This macro now equips "..name..".") end
    end
end
-- The icon of an item a macro equips: from what you wear and carry, else
-- the game's item data; nil when unknown.
function MacroForge:EquipIcon(slot,name)
    if not name or name=="" then return nil end
    local list=(slot==16 or slot==17) and self:WeaponChoices(slot) or (self.EquipChoices and self:EquipChoices(slot)) or {}
    for _,entry in ipairs(list) do if entry.value==name and entry.icon then return entry.icon end end
    local instant=(C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if instant then local ok,_,_,_,_,icon=pcall(instant,name); if ok and plain(icon) and icon then return icon end end
end
local HAND_ART={[16]="Interface\\PaperDoll\\UI-PaperDoll-Slot-MainHand",[17]="Interface\\PaperDoll\\UI-PaperDoll-Slot-SecondaryHand"}
function MacroForge:RefreshEquip()
    for slot,drop in pairs(self.handDrops or {}) do
        local current=self:EquipLine(slot)
        drop.value=current or ""
        drop.label:SetText(current and self:ColoredItem(current,self:EquipQuality(slot,current)) or "No swap")
        -- The chosen weapon's icon; the empty hand when there is no swap.
        if drop.icon then drop.icon:SetTexture(self:EquipIcon(slot,current) or HAND_ART[slot]) end
        KT:SetSelected(drop,current~=nil)
    end
    if not self.equipSlot or not self.equipItem then return end
    local slot=self.equipSlotValue or 16
    local label="Slot"
    for _,entry in ipairs(self.equipSlots) do if entry[1]==slot then label=entry[2] end end
    -- Slots this macro already equips are marked in the slot list.
    self.equipSlot.value=slot; self.equipSlot.label:SetText(label)
    local current=self:EquipLine(slot)
    self.equipItem.value=current or ""
    self.equipItem.label:SetText(current and self:ColoredItem(current,self:EquipQuality(slot,current)) or "Choose an item")
    if self.equipItem.icon then self.equipItem.icon:SetTexture(self:EquipIcon(slot,current) or "Interface\\Icons\\Trade_Engineering") end
end
function MacroForge:RenderHistory()
    if not self.historyPanel or not self.selectedMacro then return end
    local versions=KT:MacroRecord(self.selectedMacro).versions
    local pages=math.max(1,math.ceil(#versions/4))
    self.historyPage=math.max(1,math.min(pages,self.historyPage or 1))
    self.historyTitle:SetText("Saved versions: "..#versions)
    self.historyPageLabel:SetText(self.historyPage.." / "..pages)
    for row,button in ipairs(self.historyRows) do
        local index=#versions-(self.historyPage-1)*4-row+1
        local version=versions[index]
        button:SetShown(version~=nil);button.historyIndex=index
        if version then button.label:SetText("v"..index.."  "..date("%d %b %H:%M",version.time).."  "..version.kind) end
    end
end
function MacroForge:RestoreDefault()
    if not self.selectedMacro then return end
    KT:FlushMacroRevision(self.selectedMacro)
    local body = self:BuildMacro(self.selectedMacro)
    self.loadingPreview = true; self.preview:SetText(body); self.loadingPreview = false
    KT:StoreMacroBody(self.selectedMacro, body); KT:FlushMacroRevision(self.selectedMacro)
    self:UpdateDefaultButton()
end
function MacroForge:StepRank(delta)
    local maximum = self.selectedMacro and self.selectedMacro.ranks or 1
    if maximum <= 1 then return end
    local value = (self.selectedRank == "max" and maximum or tonumber(self.selectedRank)) + delta
    if value > maximum then value = 1 elseif value < 1 then value = maximum end
    self.selectedRank = value == maximum and "max" or tostring(value)
    KT:StoreMacroBody(self.selectedMacro, self:BuildMacro(self.selectedMacro))
    self:UpdatePreview()
end
function MacroForge:ChooseScope(scope)
    if self.selectedMacro and (self.selectedMacro.class or self.selectedMacro.characterOnly) then self:UpdatePreview(); return end
    self.scope = scope
    KT.db.macroScope = scope
    self:UpdateScopeButton()
    self:UpdatePreview()
end
function MacroForge:ConfirmBulk()
    local needed, free = self:UpdateBulkInfo()
    local className = self:BulkClass()
    local foreign = className ~= classKey()
    if needed <= free and not foreign then self:CreateBulk(className); return end
    -- Not enough room: let the player pick what to delete and what to add.
    if needed > free then self:OpenMakeRoom(className); return end
    self.pendingBulkClass = className
    StaticPopupDialogs.FOREVERTOOLS_BULK.text = "WARNING: You are a " .. classKey() .. ", not a " .. className .. ".\n\n" .. string.format("Add all %s macros to Character macros?", className)
    KT:ShowPopup("FOREVERTOOLS_BULK")
end
-- The window and its pages are built in MacroHub.lua from these.
MacroForge.data = {classMacros = classMacros, pvpMacros = pvpMacros, pvpShared = pvpShared, racials = racials, genericMacros = genericMacros, addEntries = addEntries,
    classKey = classKey, raceKey = raceKey, classIcons = classIcons, nameList = nameList, sameEntry = sameEntry, normalizeBody = normalizeBody}
KT:RegisterModule("MacroForge", MacroForge)


local spellsChanged=CreateFrame("Frame")
spellsChanged:RegisterEvent("SPELLS_CHANGED")
spellsChanged:SetScript("OnEvent",function()
    if KT.dbReady and MacroForge.frame and MacroForge.frame:IsShown() and not InCombatLockdown() then
        MacroForge:RenderList();MacroForge:UpdateBulkInfo()
    end
end)
