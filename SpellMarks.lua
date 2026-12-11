local _,FT=...
-- Spell marks (Combat > Spell marks, 1.14.0). Your own marks on action bar
-- buttons: a glow, border, corners or tint in your color on the button of a
-- spell, while something about it is true:
--   * Not up: a buff on you (Slice and Dice, Battle Shout) or your debuff
--     on your target (Rupture, Sunder Armor) is missing.
--   * Not up or running out: the same, or under N seconds left.
--   * While up: while the buff or debuff is there (a proc you want to use).
--   * Ready to use: the spell is off cooldown and can be cast.
-- What it watches can be another spell than the button's (mark Eviscerate
-- while Slice and Dice is up, say). Marks are kept per class in the profile.
--   * Only plain frames of ours laid over the buttons: nothing protected is
--     touched, so it works in a fight.
--   * In a fight the game can hide buff and debuff details. What the game
--     shows always wins; when it hides them, our own record decides (the
--     aura we saw is gone, or your cast plus how long it lasted last time).
--     Nothing known at all: the mark keeps its look. A new target in a fight
--     whose debuffs are hidden counts as not having yours.
--   * Off by default. Costs nothing until a mark is on: then only events
--     (your auras, your target's, your casts, bar changes), and one timer for
--     the next mark that runs out.
local M={overlays={},byName={},seen={},readyAt={},procs={},wanted={},last=setmetatable({},{__mode="k"})}
FT.SpellMarks=M
local function secret(v) return issecretvalue and issecretvalue(v) or false end
local function txt(v) if not secret(v) and type(v)=="string" and v~="" then return v end end
local function num(v) if not secret(v) and type(v)=="number" then return v end end
local function now() return GetTime and GetTime() or 0 end
local BARS={"ActionButton","MultiBarBottomLeftButton","MultiBarBottomRightButton","MultiBarRightButton","MultiBarLeftButton","MultiBar5Button","MultiBar6Button","MultiBar7Button"}
local DEFAULT_COLOR={1,.2,.15}
-- Running out (the buff is still on, a few seconds left): always amber, so
-- it can't be mistaken for "missing" in the mark's own color.
local RUNOUT_COLOR={1,.72,.12}
M.RUNOUT_COLOR=RUNOUT_COLOR
M.WHEN={{"missing","Not up","The mark shows while the buff or debuff is missing.","Spell_ChargeNegative"},
    {"refresh","Not up or running out","The mark shows while it is missing (in its own color), or amber while it has less time left than you choose.","INV_Misc_PocketWatch_01"},
    {"up","While up","The mark shows while the buff or debuff is there.","Spell_ChargePositive"},
    {"ready","Ready to use","The mark shows while the spell is off cooldown and you can cast it.","Ability_Rogue_Sprint"},
    {"foe","Ready on undead or demons","Paladins: the mark shows while the spell is ready and your target is undead or a demon (Exorcism, Holy Wrath, Turn Undead).","Spell_Holy_Excorcism_02",class="PALADIN"}}
-- "When" choices for your class (some are for one class only).
function M:WhenChoices()
    local class=self:Class(); local out={}
    for _,c in ipairs(self.WHEN) do if not c.class or c.class==class then out[#out+1]=c end end
    return out
end
-- Marks that wait for a cooldown: "Ready to use" and "Ready on undead or demons".
local function readyKind(when) return when=="ready" or when=="foe" end
M.ReadyKind=readyKind
M.UNITS={{"player","On me","A buff (or anything) on you.","Spell_Holy_PowerWordShield"},{"target","On my target","Your own debuff on your target. Other players' debuffs don't count.","Ability_Hunter_SniperShot"},
    {"mainhand","Main-hand weapon","A weapon enchant you put on: Rockbiter, Flametongue, Windfury, a poison, an oil or a sharpening stone.","INV_Sword_04"},
    {"offhand","Off-hand weapon","The same, on your off-hand weapon.","Ability_DualWield"}}
M.SHOW={{"always","Always","Whenever it is true.","Spell_Holy_MindVision"},{"combat","In combat","Only while you are in a fight.","Ability_DualWield"},{"enemy","With an enemy target","Only while you target an enemy you can attack.","Ability_Hunter_SniperShot"}}
M.STYLES={{"glow","Glow","A soft glow around the button."},{"border","Border","A solid line on the button's edge."},{"corners","Corners","Brackets on the four corners."},{"fill","Tint","The icon tinted in the color, with a thin edge."}}
M.SECS={{1,"1 second"},{2,"2 seconds"},{3,"3 seconds"},{4,"4 seconds"},{5,"5 seconds"},{8,"8 seconds"},{10,"10 seconds"},{15,"15 seconds"},{20,"20 seconds"},{30,"30 seconds"},{45,"45 seconds"},{60,"1 minute"},{90,"1.5 minutes"},{120,"2 minutes"}}
M.STRENGTH={{"soft","Soft","See-through, calm."},{"medium","Medium","Clear but not loud."},{"bright","Bright","Strong neon color."}}
local SCALE={soft=.45,medium=.72,bright=1}
local function label(list,value) for _,c in ipairs(list) do if c[1]==value then return c[2] end end return list[1][2] end
M.Label=label
-- Suggestions per class: only spells you know are offered.
M.SUGGEST={
    ROGUE={{"Slice and Dice","player","refresh",3},{"Rupture","target","missing"},{"Expose Armor","target","missing"}},
    WARRIOR={{"Battle Shout","player","refresh",10},{"Sunder Armor","target","missing"},{"Rend","target","missing"},{"Demoralizing Shout","target","missing"},{"Overpower","player","ready"}},
    PRIEST={{"Inner Fire","player","missing"},{"Power Word: Fortitude","player","missing"},{"Shadow Word: Pain","target","missing"}},
    MAGE={{"Arcane Intellect","player","missing"},{"Frost Armor","player","missing"},{"Ice Armor","player","missing"},{"Mage Armor","player","missing"}},
    WARLOCK={{"Demon Skin","player","missing"},{"Demon Armor","player","missing"},{"Corruption","target","missing"},{"Curse of Agony","target","missing"},{"Immolate","target","missing"}},
    HUNTER={{"Hunter's Mark","target","missing"},{"Serpent Sting","target","missing"},{"Aspect of the Hawk","player","missing"}},
    DRUID={{"Mark of the Wild","player","missing"},{"Thorns","player","missing"},{"Faerie Fire","target","missing"},{"Moonfire","target","missing"},{"Rip","target","missing"}},
    PALADIN={{"Exorcism","target","foe"},{"Seal of Righteousness","player","refresh",3},{"Seal of the Crusader","player","refresh",3},{"Blessing of Might","player","missing"},{"Devotion Aura","player","missing"}},
    SHAMAN={{"Lightning Shield","player","missing"},{"Flame Shock","target","missing"},{"Rockbiter Weapon","mainhand","refresh",30},{"Flametongue Weapon","mainhand","refresh",30},
        {"Frostbrand Weapon","mainhand","refresh",30},{"Windfury Weapon","mainhand","refresh",30}},
}
-- When a mark shows by default: "combat" for what you keep up in a fight
-- (short buffs, debuffs on your target, procs and cooldowns), "always" for
-- what you put up before a fight (long buffs, auras, armors, weapon oils).
-- Spells not listed here go by their tooltip: 5 minutes or longer is
-- "always", shorter is "combat"; anything on your target is "combat".
local PREP={
    -- Priest
    ["Power Word: Fortitude"]=1,["Prayer of Fortitude"]=1,["Inner Fire"]=1,["Divine Spirit"]=1,["Prayer of Spirit"]=1,
    ["Shadow Protection"]=1,["Prayer of Shadow Protection"]=1,["Fear Ward"]=1,["Touch of Weakness"]=1,["Shadowguard"]=1,["Shadowform"]=1,
    -- Mage
    ["Arcane Intellect"]=1,["Arcane Brilliance"]=1,["Frost Armor"]=1,["Ice Armor"]=1,["Mage Armor"]=1,["Molten Armor"]=1,
    ["Dampen Magic"]=1,["Amplify Magic"]=1,
    -- Warlock
    ["Demon Skin"]=1,["Demon Armor"]=1,["Fel Armor"]=1,["Detect Invisibility"]=1,["Detect Lesser Invisibility"]=1,["Unending Breath"]=1,["Soul Link"]=1,
    -- Druid
    ["Mark of the Wild"]=1,["Gift of the Wild"]=1,["Thorns"]=1,["Omen of Clarity"]=1,["Moonkin Form"]=1,
    -- Paladin
    ["Blessing of Might"]=1,["Blessing of Wisdom"]=1,["Blessing of Kings"]=1,["Blessing of Salvation"]=1,["Blessing of Light"]=1,["Blessing of Sanctuary"]=1,
    ["Greater Blessing of Might"]=1,["Greater Blessing of Wisdom"]=1,["Greater Blessing of Kings"]=1,["Greater Blessing of Salvation"]=1,
    ["Greater Blessing of Light"]=1,["Greater Blessing of Sanctuary"]=1,["Righteous Fury"]=1,
    ["Devotion Aura"]=1,["Retribution Aura"]=1,["Concentration Aura"]=1,["Shadow Resistance Aura"]=1,["Frost Resistance Aura"]=1,
    ["Fire Resistance Aura"]=1,["Sanctity Aura"]=1,["Crusader Aura"]=1,
    -- Shaman
    ["Lightning Shield"]=1,["Water Shield"]=1,["Rockbiter Weapon"]=1,["Flametongue Weapon"]=1,["Frostbrand Weapon"]=1,["Windfury Weapon"]=1,["Water Walking"]=1,["Water Breathing"]=1,
    -- Hunter
    ["Trueshot Aura"]=1,["Aspect of the Wild"]=1,
    -- Rogue
    ["Instant Poison"]=1,["Deadly Poison"]=1,["Crippling Poison"]=1,["Mind-numbing Poison"]=1,["Wound Poison"]=1,
}
local FIGHT={
    -- Rogue
    ["Slice and Dice"]=1,["Rupture"]=1,["Expose Armor"]=1,["Garrote"]=1,["Hemorrhage"]=1,["Adrenaline Rush"]=1,["Blade Flurry"]=1,
    ["Evasion"]=1,["Sprint"]=1,["Cold Blood"]=1,["Kidney Shot"]=1,["Riposte"]=1,
    -- Warrior
    ["Battle Shout"]=1,["Commanding Shout"]=1,["Sunder Armor"]=1,["Rend"]=1,["Demoralizing Shout"]=1,["Thunder Clap"]=1,["Hamstring"]=1,
    ["Overpower"]=1,["Revenge"]=1,["Execute"]=1,["Bloodrage"]=1,["Berserker Rage"]=1,["Shield Block"]=1,["Bloodthirst"]=1,["Mortal Strike"]=1,
    ["Shield Slam"]=1,["Recklessness"]=1,["Death Wish"]=1,["Sweeping Strikes"]=1,["Piercing Howl"]=1,["Enrage"]=1,["Flurry"]=1,
    -- Priest
    ["Shadow Word: Pain"]=1,["Vampiric Embrace"]=1,["Devouring Plague"]=1,["Power Word: Shield"]=1,["Renew"]=1,["Inner Focus"]=1,
    ["Holy Fire"]=1,["Mind Flay"]=1,["Hex of Weakness"]=1,["Power Infusion"]=1,["Weakened Soul"]=1,
    -- Mage
    ["Mana Shield"]=1,["Ice Barrier"]=1,["Fire Ward"]=1,["Frost Ward"]=1,["Arcane Power"]=1,["Combustion"]=1,["Presence of Mind"]=1,
    ["Fire Vulnerability"]=1,["Scorch"]=1,["Winter's Chill"]=1,["Icy Veins"]=1,["Clearcasting"]=1,
    -- Warlock
    ["Corruption"]=1,["Curse of Agony"]=1,["Immolate"]=1,["Siphon Life"]=1,["Curse of the Elements"]=1,["Curse of Shadow"]=1,
    ["Curse of Recklessness"]=1,["Curse of Weakness"]=1,["Curse of Tongues"]=1,["Curse of Doom"]=1,["Curse of Exhaustion"]=1,
    ["Shadow Ward"]=1,["Amplify Curse"]=1,["Unstable Affliction"]=1,["Shadow Vulnerability"]=1,["Nightfall"]=1,["Shadow Trance"]=1,
    -- Hunter
    ["Hunter's Mark"]=1,["Serpent Sting"]=1,["Viper Sting"]=1,["Scorpid Sting"]=1,["Wyvern Sting"]=1,["Rapid Fire"]=1,["Mend Pet"]=1,
    ["Aspect of the Hawk"]=1,["Aspect of the Monkey"]=1,["Bestial Wrath"]=1,["Concussive Shot"]=1,["Wing Clip"]=1,["Counterattack"]=1,
    -- Druid
    ["Faerie Fire"]=1,["Faerie Fire (Feral)"]=1,["Moonfire"]=1,["Rip"]=1,["Rake"]=1,["Insect Swarm"]=1,["Demoralizing Roar"]=1,
    ["Tiger's Fury"]=1,["Regrowth"]=1,["Rejuvenation"]=1,["Barkskin"]=1,["Lifebloom"]=1,["Pounce"]=1,["Hurricane"]=1,["Innervate"]=1,
    -- Paladin
    ["Seal of Righteousness"]=1,["Seal of the Crusader"]=1,["Seal of Command"]=1,["Seal of Wisdom"]=1,["Seal of Light"]=1,
    ["Seal of Justice"]=1,["Seal of Vengeance"]=1,["Seal of Blood"]=1,["Judgement of the Crusader"]=1,["Judgement of Light"]=1,
    ["Judgement of Wisdom"]=1,["Judgement of Justice"]=1,["Judgement"]=1,["Holy Shield"]=1,["Divine Favor"]=1,["Divine Protection"]=1,
    ["Vengeance"]=1,["Consecration"]=1,["Exorcism"]=1,["Hammer of Wrath"]=1,
    -- Shaman
    ["Flame Shock"]=1,["Frost Shock"]=1,["Stormstrike"]=1,["Elemental Mastery"]=1,["Nature's Swiftness"]=1,["Focused Casting"]=1,["Shamanistic Focus"]=1,
}
function M:DefaultShow(name,unit,when)
    if PREP[name] then return "always" end
    if FIGHT[name] then return "combat" end
    if when=="foe" then return "enemy" end
    if unit=="target" or readyKind(when) then return "combat" end
    if unit=="mainhand" or unit=="offhand" then return "always" end
    -- From the tooltip: "for 30 min" or "1 hour" means you put it up before a fight.
    local known=self:Known(name)
    local id=known and known.value
    local get=C_Spell and C_Spell.GetSpellDescription or GetSpellDescription
    if num(id) and get then
        local ok,text=pcall(get,id)
        if ok and type(text)=="string" and not secret(text) and text~="" then
            if text:find("%d+%s*hour") then return "always" end
            local mins=tonumber(text:match("(%d+)%s*min"))
            if mins and mins>=5 then return "always" end
            if mins or text:find("%d+%.?%d*%s*sec") then return "combat" end
        end
    end
    return "always"
end
function M:Settings()
    if type(FT.db.spellMarks)~="table" then FT.db.spellMarks={} end
    local s=FT.db.spellMarks
    if type(s.enabled)~="boolean" then s.enabled=false end
    if type(s.marks)~="table" then s.marks={} end
    if type(s.hide)~="table" then s.hide={} end
    if type(s.ask)~="boolean" then s.ask=true end
    if type(s.fade)~="boolean" then s.fade=false end
    if type(s.asked)~="table" then s.asked={} end
    for key,on in pairs({resting=true,flight=true,mounted=false,dead=true}) do if type(s.hide[key])~="boolean" then s.hide[key]=on end end
    return s
end
function M:Class() local _,c=UnitClass("player"); return txt(c) or "NONE" end
function M:List()
    local s=self:Settings(); local c=self:Class()
    if type(s.marks[c])~="table" then s.marks[c]={} end
    return s.marks[c]
end
local valid={strength={soft=true,medium=true,bright=true},when={missing=true,refresh=true,up=true,ready=true,foe=true},unit={player=true,target=true,mainhand=true,offhand=true},show={always=true,combat=true,enemy=true},style={glow=true,border=true,corners=true,fill=true}}
-- A mark with every field in order (old or imported ones too). nil: unusable.
function M:Clean(m)
    if type(m)~="table" or type(m.spell)~="string" or m.spell=="" then return nil end
    if type(m.watch)~="string" or m.watch=="" then m.watch=m.spell end
    if not valid.unit[m.unit] then m.unit="player" end
    if not valid.when[m.when] then m.when="missing" end
    if not valid.show[m.show] then m.show="always" end
    if not valid.style[m.style] then m.style="glow" end
    if not valid.strength[m.strength] then m.strength="bright" end
    m.secs=math.max(1,math.min(120,tonumber(m.secs) or 3))
    if type(m.color)~="table" then m.color={unpack(DEFAULT_COLOR)} end
    for i=1,3 do local v=tonumber(m.color[i]); m.color[i]=(v and v==v) and math.max(0,math.min(1,v)) or DEFAULT_COLOR[i] end
    if type(m.pulse)~="boolean" then m.pulse=false end
    if m.ring~=nil and type(m.ring)~="boolean" then m.ring=nil end
    if type(m.on)~="boolean" then m.on=true end
    if m.id~=nil and type(m.id)~="number" then m.id=nil end
    return m
end
function M:Active()
    local s=self:Settings()
    if not s.enabled then return false end
    for _,m in ipairs(self:List()) do if m.on then return true end end
    return false
end
-- Spells ------------------------------------------------------------------
local function spellName(id)
    if not num(id) then return end
    local ok,name=pcall(function() return C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id) or (GetSpellInfo and GetSpellInfo(id)) end)
    return ok and txt(name) or nil
end
M.SpellName=spellName
function M:Learned()
    local book=FT.modules.CustomKeybinds
    local ok,list=pcall(book.LearnedSpells,book)
    return ok and type(list)=="table" and list or {}
end
-- The spell id you know by that name (highest rank), and its icon.
function M:Known(name)
    local best
    for _,spell in ipairs(self:Learned()) do if spell.name==name then best=spell end end
    return best
end
function M:Icon(m)
    if m.id and C_Spell and C_Spell.GetSpellTexture then
        local ok,tex=pcall(C_Spell.GetSpellTexture,m.id); if ok and not secret(tex) and tex then return tex end
    end
    local known=self:Known(m.spell); if known and known.icon then return known.icon end
    return "Interface\\Icons\\INV_Misc_QuestionMark"
end
-- Buttons -----------------------------------------------------------------
-- Which action bar buttons show which spell (by name, so every rank counts).
-- A button whose slot the game hides keeps what it showed before.
local function slotOf(button)
    local slot=button.action
    if not num(slot) or slot<=0 then
        if button.GetAttribute then local ok,v=pcall(button.GetAttribute,button,"action"); if ok and num(v) then slot=v end end
    end
    if (not num(slot) or slot<=0) and button.CalculateAction then local ok,v=pcall(button.CalculateAction,button); if ok and num(v) then slot=v end end
    if num(slot) and slot>0 then return slot end
end
-- The spell a slot casts: the game's own answer first, then the action
-- (a spell, or a macro's spell). nil: hidden, false: no spell.
local function slotSpell(slot)
    if C_ActionBar and C_ActionBar.GetSpell then
        local ok,id=pcall(C_ActionBar.GetSpell,slot)
        if ok and num(id) and id>0 then local name=spellName(id); if name then return name end end
    end
    if not GetActionInfo then return false end
    local ok,kind,id,sub=pcall(GetActionInfo,slot)
    if not ok or secret(kind) or secret(id) then return nil end
    if kind=="spell" then return spellName(id) or false end
    if kind=="macro" then
        -- Newer clients give a macro's spell straight away; older ones its index.
        if sub=="spell" and spellName(id) then return spellName(id) end
        if GetMacroSpell and num(id) then
            local okM,spell=pcall(GetMacroSpell,id)
            if okM and spellName(spell) then return spellName(spell) end
        end
    end
    return false
end
local function buttonSpell(button)
    local slot=slotOf(button)
    if not slot then return button.ftMarkSpell end
    local name=slotSpell(slot)
    if name==nil then return button.ftMarkSpell end
    return name
end
local function actionTexture(button)
    local slot=slotOf(button)
    if not slot or not GetActionTexture then return end
    local ok,tex=pcall(GetActionTexture,slot)
    if ok and not secret(tex) and tex then return tex end
end
function M:Rescan()
    local byName={}
    -- Buttons the game gives no spell for (a macro with #showtooltip, say)
    -- still count when they show a marked spell's icon.
    local byIcon
    for _,m in ipairs(self:List()) do
        local tex=self:Icon(m)
        if tex and tex~="Interface\\Icons\\INV_Misc_QuestionMark" then byIcon=byIcon or {}; byIcon[tex]=m.spell end
    end
    for _,prefix in ipairs(BARS) do for i=1,12 do
        local b=_G[prefix..i]
        if b then
            b.ftMarkSlot=slotOf(b)
            local name=buttonSpell(b)
            if not name and byIcon then name=byIcon[actionTexture(b) or false] or false end
            b.ftMarkSpell=name
            if name then local list=byName[name]; if not list then list={}; byName[name]=list end; list[#list+1]=b end
        end
    end end
    -- The game's stance bar (paladin auras, warrior stances, druid forms,
    -- stealth): each button is a form, not an action slot.
    if GetShapeshiftFormInfo then
        for i=1,10 do
            local b=_G["StanceButton"..i] or (StanceBar and StanceBar.actionButtons and StanceBar.actionButtons[i])
            if b then
                local ok,_,_,_,id=pcall(GetShapeshiftFormInfo,i)
                local name=ok and spellName(id) or nil
                b.ftMarkSpell=name
                if name then local list=byName[name]; if not list then list={}; byName[name]=list end; list[#list+1]=b end
            end
        end
    end
    self.byName=byName
    -- One-at-a-time buffs (seals, auras, aspects, blessings, armors): every
    -- button of the kind, so a missing one glows on all of them.
    local byFamily={}
    for name,list in pairs(byName) do
        local fam=self:Family(name)
        if fam then local f=byFamily[fam]; if not f then f={}; byFamily[fam]=f end; for _,b in ipairs(list) do f[#f+1]=b end end
    end
    self.byFamily=byFamily
end
-- /ft markdebug: what each bar button holds.
function M:DebugButtons()
    for _,prefix in ipairs(BARS) do for i=1,12 do
        local b=_G[prefix..i]
        if b then
            local slot=slotOf(b)
            if slot then
                local ok,kind,id,sub=pcall(GetActionInfo,slot)
                local okA,api=false,nil
                if C_ActionBar and C_ActionBar.GetSpell then okA,api=pcall(C_ActionBar.GetSpell,slot) end
                if ok and kind then
                    print(prefix..i.." slot "..slot..": "..tostring(secret(kind) and "hidden" or kind).." "..tostring(secret(id) and "hidden" or id).." "..tostring(secret(sub) and "hidden" or sub)
                        .." | api "..tostring(okA and (secret(api) and "hidden" or api) or "-").." | icon "..tostring((actionTexture(b))).." | mark spell: "..tostring(b.ftMarkSpell))
                end
            elseif b.IsShown and b:IsShown() then print(prefix..i..": no slot") end
        end
    end end
end
-- The look laid over a button: built once per button, each style once.
-- (1.15: the glow style uses Media\\MarkRing.tga and MarkRingGlow.tga now)
local function edges(o,parent,size,offset,alpha,list,layer)
    for _,edge in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
        local t=o:CreateTexture(nil,layer or "OVERLAY",nil,7)
        t:SetTexture("Interface\\Buttons\\WHITE8x8")
        if edge=="TOP" or edge=="BOTTOM" then
            t:SetHeight(size)
            local y=edge=="TOP" and offset or -offset
            t:SetPoint(edge.."LEFT",parent,edge.."LEFT",-offset,y); t:SetPoint(edge.."RIGHT",parent,edge.."RIGHT",offset,y)
        else
            t:SetWidth(size)
            local x=edge=="LEFT" and -offset or offset
            t:SetPoint("TOP"..edge,parent,"TOP"..edge,x,offset); t:SetPoint("BOTTOM"..edge,parent,"BOTTOM"..edge,x,-offset)
        end
        t.baseAlpha=alpha; list[#list+1]=t
    end
end
-- Shaped like the action buttons: the game's own icon frame picture
-- (referenced, never bundled), tinted. Square lines only if it is missing.
local FRAME="UI-HUD-ActionBar-IconFrame"
local ROUND="Interface\\AddOns\\"..FT.name.."\\Media\\Rounded.tga"
local function atlasKnown(name) return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name)~=nil end
local function hasFrame() return atlasKnown(FRAME) end
-- The button's hover ring is light all round: in a color it reads like neon.
-- The plain frame (darker, shaded) only if the game has no hover ring.
local CORE
local function core()
    if CORE==nil then CORE=atlasKnown("UI-HUD-ActionBar-IconFrame-Mouseover") and "UI-HUD-ActionBar-IconFrame-Mouseover" or FRAME end
    return CORE
end
-- A copy of the frame picture, grown by "grow" pixels on every side. It is
-- 46/45 as wide as the icon, so its ring sits evenly on the icon's edge.
local function frameCopy(o,grow,alpha,list,add,art)
    local t=o:CreateTexture(nil,"OVERLAY",nil,add and 6 or 7)
    t:SetAtlas(art or core()); t:SetDesaturated(true)
    if add then t:SetBlendMode("ADD") end
    local w=o:GetWidth(); local extra=(type(w)=="number" and not secret(w) and w>0) and w/45 or 1
    t:SetPoint("TOPLEFT",o,"TOPLEFT",-grow,grow); t:SetPoint("BOTTOMRIGHT",o,"BOTTOMRIGHT",extra+grow,-grow)
    t.baseAlpha=alpha; list[#list+1]=t
    return t
end
local builders={
    glow=function(o)
        local list={}
        -- 1.15: the same line and glow as the time-left outline (Lars), the
        -- size of the button's own frame: a thin line on the edge and a soft
        -- glow fading both ways from it.
        do
            local media="Interface\\AddOns\\"..FT.name.."\\Media\\"
            local w=o:GetWidth(); local k=(type(w)=="number" and not secret(w) and w>0) and w/45 or 1
            for _,part in ipairs({{"MarkRingGlow.tga",5,.68,5},{"MarkRing.tga",0,1,7}}) do
                local grow=part[2]-2*k
                local t=o:CreateTexture(nil,"OVERLAY",nil,part[4]); t:SetTexture(media..part[1])
                t:SetPoint("TOPLEFT",o,"TOPLEFT",-grow,grow); t:SetPoint("BOTTOMRIGHT",o,"BOTTOMRIGHT",k+grow,-grow)
                t.baseAlpha=part[3]; list[#list+1]=t
            end
        end
        return list
    end,
    border=function(o)
        local list={}
        if not hasFrame() then edges(o,o,2,0,1,list); return list end
        for _,g in ipairs({-1,0,1}) do frameCopy(o,g,1,list); frameCopy(o,g,1,list,true) end
        return list
    end,
    corners=function(o)
        local list={}
        for _,c in ipairs({{"TOPLEFT",1,-1},{"TOPRIGHT",-1,-1},{"BOTTOMLEFT",1,1},{"BOTTOMRIGHT",-1,1}}) do
            local h=o:CreateTexture(nil,"OVERLAY",nil,7); h:SetTexture("Interface\\Buttons\\WHITE8x8"); h:SetSize(12,3); h:SetPoint(c[1],o,c[1],0,0); h.baseAlpha=1
            local v=o:CreateTexture(nil,"OVERLAY",nil,7); v:SetTexture("Interface\\Buttons\\WHITE8x8"); v:SetSize(3,12); v:SetPoint(c[1],o,c[1],0,0); v.baseAlpha=1
            list[#list+1]=h; list[#list+1]=v
        end
        return list
    end,
    fill=function(o)
        local list={}
        -- A rounded tint over the icon, framed like the button.
        local t=o:CreateTexture(nil,"OVERLAY",nil,5); t:SetTexture(ROUND); t:SetAllPoints(o); t:SetBlendMode("ADD"); t.baseAlpha=.45
        list[1]=t
        if hasFrame() then for _,g in ipairs({0,1}) do frameCopy(o,g,1,list); frameCopy(o,g,1,list,true) end else edges(o,o,1,0,1,list) end
        return list
    end,
}
-- 1.15: time left. A rounded ring in the button's shape (the mark's own
-- look: its color, a glow for the glow style) that the game sweeps away
-- clockwise from 12 o'clock as the time runs down: full when cast, gone when
-- the buff ends. A Cooldown swipe with a ring texture, so the game animates
-- it smoothly with no work for us each frame; only the color changes (orange
-- then red in the warning seconds).
local RING="Interface\\AddOns\\"..FT.name.."\\Media\\MarkRing.tga"
local RING_GLOW="Interface\\AddOns\\"..FT.name.."\\Media\\MarkRingGlow.tga"
local function sweep(o,file,grow,level)
    local cd=CreateFrame("Cooldown",nil,o)
    -- Same placement as the mark's own frame copies (the button frame sits
    -- a pixel right and down of the icon), so ring and glow line up with it.
    -- 1.15: drawn 2 px in from the button's edge (per 45 px), the size of
    -- the outline on the other buttons (Lars).
    local w=o:GetWidth(); local k=(type(w)=="number" and not secret(w) and w>0) and w/45 or 1
    local extra=k; grow=grow-2*k
    cd:SetPoint("TOPLEFT",o,"TOPLEFT",-grow,grow); cd:SetPoint("BOTTOMRIGHT",o,"BOTTOMRIGHT",extra+grow,-grow)
    cd:SetFrameLevel(o:GetFrameLevel()+level)
    cd:SetSwipeTexture(file); cd:SetDrawSwipe(true)
    if cd.SetDrawEdge then cd:SetDrawEdge(false) end
    if cd.SetDrawBling then cd:SetDrawBling(false) end
    if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
    if cd.SetReverse then cd:SetReverse(false) end
    cd.noCooldownCount=true; cd.noOCC=true
    cd:EnableMouse(false); cd:Hide()
    return cd
end
local function drainParts(o)
    if o.drain then return o.drain end
    local d={}
    d.track=o:CreateTexture(nil,"OVERLAY",nil,5); d.track:SetTexture(RING); do local w=o:GetWidth(); local extra=(type(w)=="number" and not secret(w) and w>0) and w/45 or 1; d.track:SetPoint("TOPLEFT",o,"TOPLEFT",2*extra,-2*extra); d.track:SetPoint("BOTTOMRIGHT",o,"BOTTOMRIGHT",extra-2*extra,2*extra) end; d.track:SetVertexColor(0,0,0,.35); d.track:Hide()
    d.glow=sweep(o,RING_GLOW,5,1)
    d.ring=sweep(o,RING,0,2)
    o.drain=d
    return d
end
local function drainShow(o,on)
    local d=on and drainParts(o) or o.drain
    if not d then return end
    d.track:SetShown(on)
    if not on then d.ring:Hide(); d.glow:Hide(); d.start=nil; d.dur=nil; d.c=nil end
end
-- Start the sweep (only when the buff's start or length really changed).
local function drainStart(o,start,dur)
    local d=o.drain; if not d then return end
    if d.start and math.abs(d.start-start)<.25 and math.abs((d.dur or 0)-dur)<.25 then return end
    d.start,d.dur=start,dur
    for _,cd in ipairs({d.ring,d.glow}) do cd:SetCooldown(start,dur); cd:Show() end
end
-- Colors only: the mark's color, turning orange then red in the warning seconds.
local function drainDraw(o,f,left)
    local d=o.drain; if not d then return end
    local cr,cg,cb
    local warn=o.warn or 0
    if left and warn>0 and left<=warn then
        local k=math.max(0,math.min(1,left/warn))
        cr,cg,cb=1,.15+(.72-.15)*k,.1+(.12-.1)*k
    else
        -- The mark's color; the default red becomes a soft gold here (red
        -- reads as "running out", Lars).
        local c=o.ringColor or DEFAULT_COLOR
        if math.abs(c[1]-DEFAULT_COLOR[1])<.01 and math.abs(c[2]-DEFAULT_COLOR[2])<.01 and math.abs(c[3]-DEFAULT_COLOR[3])<.01 then c={1,.82,.35} end
        cr,cg,cb=c[1],c[2],c[3]
    end
    local scale=math.min(1,o.scale or 1)
    -- The glow texture is shaped like the mark's own glow (halos out to
    -- 7 px): full for the glow style, half for tint.
    local glowA=(o.ringStyle=="glow" and .68 or (o.ringStyle=="fill" and .36 or 0))*scale
    local ckey=math.floor(cr*40+.5)..":"..math.floor(cg*40+.5)..":"..math.floor(cb*40+.5)..":"..math.floor(glowA*20)
    if d.c==ckey then return end
    d.c=ckey
    d.ring:SetSwipeColor(cr,cg,cb,scale)
    d.glow:SetSwipeColor(cr,cg,cb,glowA)
    d.glow:SetAlpha(glowA>0 and 1 or 0)
end
M.DrainDraw=drainDraw
-- What's new "Show me": a sample button with the time-left outline,
-- running out over 8 seconds and starting again (gold, then orange and red
-- in the last 3). Works with spell marks off; touches nothing else.
function M:WhatsNewDemo(body,on)
    local d=self.newsDemo
    if not on then
        if d then d.o:SetScript("OnUpdate",nil); drainShow(d.o,false); d:Hide() end
        return
    end
    if not d then
        d=CreateFrame("Frame",nil,body); d:SetSize(216,48)
        d.button=CreateFrame("Frame",nil,d); d.button:SetSize(44,44); d.button:SetPoint("LEFT",4,0)
        d.icon=d.button:CreateTexture(nil,"ARTWORK"); d.icon:SetAllPoints(); d.icon:SetTexture("Interface\\Icons\\Spell_Holy_HolyBolt")
        d.icon:SetTexCoord(.07,.93,.07,.93)
        d.o=CreateFrame("Frame",nil,d.button); d.o:SetAllPoints(d.button); d.o:SetFrameLevel(d.button:GetFrameLevel()+2)
        d.name=FT:Label(d,"A buff you marked",12); d.name:SetPoint("TOPLEFT",d.button,"TOPRIGHT",12,-6)
        d.left=FT:Label(d,"",11); d.left:SetPoint("TOPLEFT",d.name,"BOTTOMLEFT",0,-4); d.left:SetTextColor(.66,.59,.48)
        self.newsDemo=d
    end
    d:SetParent(body); d:ClearAllPoints(); d:SetPoint("TOPLEFT"); d:Show()
    local o,dur=d.o,8
    o.ringColor=DEFAULT_COLOR; o.warn=3; o.ringStyle="glow"; o.scale=1; o.window=dur
    local function start()
        local t=now(); o.endsAt=t+dur
        drainShow(o,true); o.drain.start=nil; o.drain.c=nil; drainStart(o,t,dur)
    end
    start()
    o:SetScript("OnUpdate",function(f)
        local left=f.endsAt-now()
        if left<=-.6 then start(); return end
        left=math.max(0,left)
        drainDraw(f,left/dur,left)
        d.left:SetText(left>0 and string.format("%.0f s left",math.ceil(left)) or "Gone")
    end)
    return 216,48
end
function M:Overlay(button)
    local o=self.overlays[button]
    if o then return o end
    -- A holder for fading in and out (the mark itself pulses on its own).
    local holder=CreateFrame("Frame",nil,button)
    -- On the icon (inside the button's art), so the shape matches it.
    local icon=button.icon or button.Icon or (button.GetName and button:GetName() and _G[button:GetName().."Icon"])
    holder:SetAllPoints(type(icon)=="table" and icon.GetWidth and icon or button)
    holder:SetFrameLevel((button:GetFrameLevel() or 1)+4)
    o=CreateFrame("Frame",nil,holder); o:SetAllPoints(holder); o:SetFrameLevel(holder:GetFrameLevel())
    o.holder=holder
    local fadeIn=holder:CreateAnimationGroup(); local a=fadeIn:CreateAnimation("Alpha"); a:SetFromAlpha(0); a:SetToAlpha(1); a:SetDuration(.35); a:SetSmoothing("OUT")
    fadeIn:SetScript("OnFinished",function() holder:SetAlpha(1) end)
    local fadeOut=holder:CreateAnimationGroup(); local b=fadeOut:CreateAnimation("Alpha"); b:SetFromAlpha(1); b:SetToAlpha(0); b:SetDuration(.35); b:SetSmoothing("IN")
    fadeOut:SetScript("OnFinished",function() holder:SetAlpha(1); o:Hide(); if o.pulse:IsPlaying() then o.pulse:Stop() end; o:SetAlpha(1) end)
    o.fadeIn,o.fadeOut=fadeIn,fadeOut
    o.parts={}
    -- Pulse: worked out each frame (see tick) instead of a looping
    -- animation. The game's bouncing animation showed one frame at full
    -- light each time it turned, so pulsing marks flickered.
    local pulse={}
    pulse.IsPlaying=function() return pulse.start~=nil end
    pulse.Play=function() pulse.start=now(); pulse.a=nil; o:SetScript("OnUpdate",M.MarkTick) end
    pulse.Stop=function() pulse.start=nil; pulse.a=nil; o:SetAlpha(1); if not o.endsAt then o:SetScript("OnUpdate",nil) end end
    o.pulse=pulse
    o:Hide()
    self.overlays[button]=o
    return o
end
local ramp -- below, with UpdateAll
-- /ft markdebug: what changed on the bars in the last 10 seconds (to find
-- flicker). Small ring of entries; costs nothing when nothing changes.
M.log={}; M.updates={}
local function logChange(o,what)
    local t=GetTime and GetTime() or 0
    local b=o and o.holder and o.holder:GetParent()
    local name=b and b.GetName and b:GetName() or "?"
    local log=M.log; log[#log+1]={t,name,what}
    if #log>80 then table.remove(log,1) end
end
function M:Paint(o,m)
    if o.style~=m.style then
        for key,list in pairs(o.parts) do if key~=m.style then for _,t in ipairs(list) do t:Hide() end end end
        if not o.parts[m.style] then o.parts[m.style]=builders[m.style](o) end
        if not o.draining then for _,t in ipairs(o.parts[m.style]) do t:Show() end end
        o.style=m.style; o.paintKey=nil
    end
    local ends=self.ends[m]
    local c=ends and RUNOUT_COLOR or m.color
    local scale=SCALE[m.strength] or 1
    -- Only touch the textures when the look changes: painting the same
    -- look again on every buff/cooldown event made the mark shimmer.
    local key=m.style..":"..c[1]..","..c[2]..","..c[3]..":"..scale..":"..(ends and "r" or "m")
    if o.paintKey~=key then
        logChange(o,"look "..(ends and "running out" or "missing")..(o:IsShown() and "" or " (shown)"))
        o.paintKey=key; o.rampK=nil
        for _,t in ipairs(o.parts[m.style]) do t:SetVertexColor(c[1],c[2],c[3]); t:SetAlpha(math.min(1,t.baseAlpha*scale)) end
    end
    o.scale=scale; o.window=m.secs
    o.ringColor=m.color; o.warn=m.secs or 0; o.ringStyle=m.style
    if ends then o.window=self:Span(m,ends) end
    if ends then
        if not o.draining then
            o.draining=true
            for _,t in ipairs(o.parts[m.style]) do t:Hide() end
            drainShow(o,true)
        end
        if o.endsAt~=ends then o.endsAt=ends end
        drainStart(o,ends-o.window,o.window)
        ramp(o)
        o:SetScript("OnUpdate",M.MarkTick)
    else
        if o.draining then
            o.draining=nil; drainShow(o,false)
            for _,t in ipairs(o.parts[m.style]) do t:Show() end
        end
        if o.endsAt then o.endsAt=nil; o.paintKey=nil; for _,t in ipairs(o.parts[m.style]) do t:SetAlpha(math.min(1,t.baseAlpha*scale)) end end
        if not o.pulse.start then o:SetScript("OnUpdate",nil) end
    end
    -- Fade in (Settings > Fade in and out): only when it was not showing.
    if o.fadeOut:IsPlaying() then o.fadeOut:Stop(); if self:Settings().fade then o.fadeIn:Play() end
    elseif not o:IsShown() and self:Settings().fade and not self.noFade then o.fadeIn:Play() end
    if not o:IsShown() then logChange(o,"on") end
    o:Show()
    if m.pulse then if not o.pulse:IsPlaying() then o.pulse:Play() end
    elseif o.pulse:IsPlaying() then o.pulse:Stop() end
end
function M:Unpaint(o)
    if o:IsShown() and not o.fadeOut:IsPlaying() then logChange(o,"off") end
    o.endsAt=nil; o.rampK=nil; o:SetScript("OnUpdate",nil)
    if o.draining then o.draining=nil; drainShow(o,false); for _,t in ipairs(o.parts[o.style] or {}) do t:Show() end end
    if o.fadeIn:IsPlaying() then o.fadeIn:Stop(); o.holder:SetAlpha(1) end
    if o:IsShown() and self:Settings().fade and not self.noFade then
        if not o.fadeOut:IsPlaying() then o.fadeOut:Play() end
        return
    end
    if o.fadeOut:IsPlaying() then o.fadeOut:Stop(); o.holder:SetAlpha(1) end
    if o.pulse:IsPlaying() then o.pulse:Stop() end
    o:SetAlpha(1); o:Hide()
end
-- What is true right now ----------------------------------------------------
local function fighting() return M.fighting==true or InCombatLockdown() end
local function targetGUID()
    local ok,g=pcall(UnitGUID,"target")
    return ok and txt(g) or nil
end
-- true/false: there or not; nil: the game won't say. Also gives the time it
-- runs out (math.huge: no time) when known.
-- A weapon enchant (Rockbiter Weapon, a poison...): the game says whether the
-- hand has one and how long it lasts, not which one.
function M:Weapon(m)
    if not GetWeaponEnchantInfo then return nil end
    local ok,hasMain,mainMs,_,_,hasOff,offMs=pcall(GetWeaponEnchantInfo)
    if not ok then return nil end
    local has,ms
    if m.unit=="offhand" then has,ms=hasOff,offMs else has,ms=hasMain,mainMs end
    if secret(has) then return nil end
    if not has then self.seen[m.unit..":"..m.watch]=nil; return false end
    local expires=num(ms) and now()+ms/1000 or nil
    if expires then self.seen[m.unit..":"..m.watch]={expires=expires} end
    return true,expires
end
-- Paladin auras sit on the stance bar: which one is on comes from there,
-- also in fights (the buff itself can be hidden, and the game swaps it for a
-- new copy now and then, which looked like it had come off).
-- Returns the active aura's name, false (none on), or nil (can't tell).
function M:ActiveForm()
    if not (GetNumShapeshiftForms and GetShapeshiftFormInfo) then return nil end
    local okN,n=pcall(GetNumShapeshiftForms); n=okN and num(n)
    if not n then return nil end
    for i=1,n do
        local ok,_,active,_,id=pcall(GetShapeshiftFormInfo,i)
        if not ok or secret(active) then return nil end
        if active then return spellName(id) or nil end
    end
    return false
end
function M:Aura(m)
    local unit=m.unit
    if unit=="player" and not (self.fake and self.fake[unit..":"..m.watch]) and self:Class()=="PALADIN" and self:Family(m.watch)=="paladinAura" then
        local form=self:ActiveForm()
        if form~=nil then return form==m.watch,math.huge end
    end
    -- Test mode: a pretend buff that runs out by itself (see M:Test).
    local fake=self.fake and self.fake[unit..":"..m.watch]
    if fake then return fake.expires>now(),fake.expires end
    if unit=="mainhand" or unit=="offhand" then return self:Weapon(m) end
    if unit=="target" then
        local ok,exists=pcall(UnitExists,"target")
        if not ok or secret(exists) then return nil end
        if not exists then return false end
    end
    local key=unit..":"..m.watch
    local rec=self.seen[key]
    -- A record for another target is no record.
    if rec and unit=="target" and rec.guid then
        local g=targetGUID()
        if g and g~=rec.guid then self.seen[key]=nil; rec=nil end
    end
    if C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName then
        local ok,aura=pcall(C_UnitAuras.GetAuraDataBySpellName,unit,m.watch,unit=="target" and "HARMFUL|PLAYER" or "HELPFUL")
        if ok and not secret(aura) then
            if type(aura)=="table" then
                local expires=num(aura.expirationTime)
                local inst=num(aura.auraInstanceID)
                if expires then
                    if expires<=0 then expires=math.huge end
                    local duration=num(aura.duration)
                    if duration and duration>0 then self:Learn(m.watch,duration) end
                end
                rec=rec or {}; self.seen[key]=rec; rec.gone=nil
                rec.inst=inst or rec.inst; rec.guid=unit=="target" and targetGUID() or nil
                -- "No time" from the game while your cast gave one: the game
                -- is hiding it, so the cast's time stays.
                if expires==math.huge and rec.fromCast and rec.expires then expires=nil end
                if expires then rec.expires=expires; rec.fromCast=nil end
                return true,expires or (rec.expires and rec.expires>now() and rec.expires or nil)
            elseif aura==nil and not fighting() then
                self.seen[key]=nil
                return false
            end
        end
    end
    -- The game said the aura came off (clicked off, dispelled, ran out).
    if rec and rec.gone then return false end
    -- Hidden (a fight, a dungeon): the aura we saw, if the game still has it.
    if rec and rec.inst and C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID then
        local ok,data=pcall(C_UnitAuras.GetAuraDataByAuraInstanceID,unit,rec.inst)
        if ok and data==nil then self.seen[key]=nil; return false end
    end
    if rec and rec.expires then return rec.expires>now(),rec.expires end
    -- A target we know nothing about in a fight: your debuff isn't on it.
    if unit=="target" and rec==nil and fighting() then return false end
    return nil
end
-- Auras the game added or took off (UNIT_AURA's update info). Only the
-- aura numbers are read, so this works when a fight hides everything else.
M.added={}
function M:TakeAdded(unit)
    local t=now()
    for i=#self.added,1,-1 do
        local a=self.added[i]
        if t-a.t>1 then table.remove(self.added,i)
        elseif a.unit==unit then table.remove(self.added,i); return a.inst end
    end
end
function M:AuraUpdate(unit,info)
    if secret(info) or type(info)~="table" then return end
    local full=info.isFullUpdate
    if not secret(full) and full==true then return end
    local removed,added=info.removedAuraInstanceIDs,info.addedAuras
    if secret(removed) then removed=nil end
    if secret(added) then added=nil end
    local t=now()
    if type(removed)=="table" then
        for _,id in ipairs(removed) do
            if num(id) then
                for key,rec in pairs(self.seen) do
                    if rec.inst==id and key:sub(1,#unit+1)==unit..":" then self.seen[key]={gone=true,guid=rec.guid} end
                end
            end
        end
    end
    if type(added)=="table" then
        for _,a in ipairs(added) do
            local ok=not secret(a) and type(a)=="table"
            local id=ok and num(a.auraInstanceID)
            local src=ok and a.sourceUnit
            local mine=ok and (src==nil or secret(src) or src=="player")
            if id and mine then
                local w=self.waitInst
                if w and w.unit==unit and t-w.t<1 and self.seen[w.key] and not self.seen[w.key].inst then
                    self.seen[w.key].inst=id; self.waitInst=nil
                else
                    self.added[#self.added+1]={inst=id,unit=unit,t=t}
                    if #self.added>20 then table.remove(self.added,1) end
                end
            end
        end
    end
end
function M:Learn(name,duration)
    if type(FT.db.spellMarkTimes)~="table" then FT.db.spellMarkTimes={} end
    if FT.db.spellMarkTimes[name]~=duration then FT.db.spellMarkTimes[name]=duration end
end
function M:Duration(name)
    local t=type(FT.db.spellMarkTimes)=="table" and FT.db.spellMarkTimes[name]
    return type(t)=="number" and t>0 and t or nil
end
-- How long a spell's buff lasts, read from its description ("for 30 sec",
-- "1 min"): the game can hide aura times even outside a fight. Read once.
M.descTimes={}
function M:DescDuration(id,name)
    if self.descTimes[name]~=nil then return self.descTimes[name] or nil end
    local text
    if num(id) then
        local get=C_Spell and C_Spell.GetSpellDescription or GetSpellDescription
        if get then local ok,v=pcall(get,id); if ok and type(v)=="string" and not secret(v) then text=v end end
    end
    local d
    if text then
        local secs=tonumber(text:match("(%d+%.?%d*)%s*sec"))
        local mins=tonumber(text:match("(%d+)%s*min"))
        d=secs or (mins and mins*60) or nil
    end
    -- An empty description can still be loading: ask again next time.
    if text and text~="" then self.descTimes[name]=d or false end
    return d
end
-- You cast something: what it puts up is up from now (for as long as it
-- lasted last time), and its cooldown runs.
function M:NoteCast(id)
    local name=spellName(id); if not name then return end
    -- 1.15: only spells you cast. Seal of Command's hits are a spell of the
    -- same name that isn't in your spellbook; each hit counted as casting
    -- the seal again and restarted its mark (Lars: spam in fights).
    if IsPlayerSpell then
        local ok,known=pcall(IsPlayerSpell,id)
        if ok and not secret(known) and known==false and not (IsSpellKnown and select(2,pcall(IsSpellKnown,id))==true) then return end
    end
    if M.FOE_SPELLS[name] then self.castTarget=self.targetToken; self:LearnFromCast(name) end
    local t=now(); local changed=false
    local fam=self:Family(name)
    -- A Judgement does not use up your seal in Forever (it keeps its time
    -- and charges), so its mark stays. When the seal does go, the game still
    -- tells which aura went, also in a fight (UNIT_AURA above).
    if fam then
        local d=self:Duration(name) or self:DescDuration(id,name)
        self.familyCast[fam]={name=name,expires=d and t+d or nil}; changed=true
        -- 1.15: the one of that kind you had on is gone now (a new seal
        -- replaces the old one). In a fight the game hides that, and the old
        -- one's "running out" mark kept glowing until its time ended.
        for key,rec in pairs(self.seen) do
            local other=key:match("^player:(.+)$")
            if other and other~=name and self:Family(other)==fam and fam~="blessing" then rec.gone=true; rec.expires=nil end
        end
    end
    for _,m in ipairs(self:List()) do
        if m.on and m.watch==name and not readyKind(m.when) then
            local key=m.unit..":"..name
            local rec={guid=m.unit=="target" and targetGUID() or nil}
            -- Recast on the same unit: the game keeps the aura's number.
            local old=self.seen[key]
            if old and old.inst and old.guid==rec.guid then rec.inst=old.inst end
            -- In a fight the game hides what an aura is, but not its number:
            -- the aura that just came on is the one you cast.
            if not rec.inst then rec.inst=self:TakeAdded(m.unit=="target" and "target" or "player") end
            if not rec.inst and m.unit~="mainhand" and m.unit~="offhand" then self.waitInst={key=key,unit=m.unit=="target" and "target" or "player",t=t} end
            local d=self:Duration(name) or self:DescDuration(id,name)
            rec.expires=d and t+d or nil; rec.fromCast=true
            -- The description can still be loading: try again in a moment.
            if not d then
                local key=m.unit..":"..name
                C_Timer.After(1,function()
                    local later=self:DescDuration(id,name)
                    if later and self.seen[key]==rec and not rec.expires then rec.expires=t+later; self:Queue(.05) end
                end)
            end
            self.seen[key]=rec; changed=true
        end
        if m.on and readyKind(m.when) and m.spell==name then
            local cd=GetSpellBaseCooldown and select(2,pcall(GetSpellBaseCooldown,id))
            if num(cd) and cd>1500 then self.readyAt[name]=t+cd/1000 end
            changed=true
        end
    end
    -- A mark you just answered (cast the seal) goes at once, without the
    -- wait or the fade.
    if changed then self.castAt=t; self:Queue(.02) end
end
function M:Ready(m)
    local id=m.id or (self:Known(m.spell) or {}).value
    local fakeAt=self.fakeReady and self.fakeReady[m.spell]
    if fakeAt then return now()>=fakeAt end
    if self.procs[m.spell] then return true end
    local usable
    if id and C_Spell and C_Spell.IsSpellUsable then
        local ok,can=pcall(C_Spell.IsSpellUsable,id)
        if ok and not secret(can) then usable=can and true or false end
    end
    local ready
    if id and C_Spell and C_Spell.GetSpellCooldown then
        local ok,info=pcall(C_Spell.GetSpellCooldown,id)
        if ok and type(info)=="table" and not secret(info) then
            local start,duration=num(info.startTime),num(info.duration)
            if start and duration then
                ready=start==0 or duration<=1.5 or start+duration<=now()
                self.readyAt[m.spell]=(not ready) and start+duration or nil
            end
        end
    end
    if ready==nil then local at=self.readyAt[m.spell]; ready=not at or now()>=at end
    if usable==false then return false end
    return ready
end
-- Your target is an undead or demon you can attack (Exorcism and friends).
-- 1.15: in dungeons the game can hide a mob's type (and whether you can
-- attack it) from addons. Every type we do read is remembered by the mob's
-- NPC number and name (`FT.db.foeTypes`), so a mob seen once out in the
-- world, or before the game hid it, is known later. A mob we can't tell
-- at all: no glow.
local FOE_TYPES={Undead=true,Demon=true}
local function npcID(guid) return guid and tonumber(guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")) end
-- Read and remember a unit's type (nameplates, mouseover, target). In a
-- fight the game hides it, so mobs are learned while you see them before
-- the pull. Nameplates also keep their own answer, so the target can be
-- matched to its plate in a fight.
M.plateFoe={}
function M:LearnFoe(unit)
    local okT,kind=pcall(UnitCreatureType,unit)
    kind=okT and txt(kind)
    if not kind then return nil end
    if not FOE_TYPES[kind] then
        for _,id in ipairs({6,3}) do
            local okN,info=pcall(C_CreatureInfo and C_CreatureInfo.GetCreatureTypeInfo or function() end,id)
            if okN and type(info)=="table" and info.name==kind then kind=id==6 and "Undead" or "Demon" end
        end
    end
    local yes=FOE_TYPES[kind] and true or false
    FT.db.foeTypes=type(FT.db.foeTypes)=="table" and FT.db.foeTypes or {}
    local okG,g=pcall(UnitGUID,unit); local id=npcID(okG and txt(g))
    local okName,name=pcall(UnitName,unit); name=okName and txt(name)
    if id then FT.db.foeTypes[id]=yes end
    if name then FT.db.foeTypes[name]=yes end
    if unit:find("^nameplate") then self.plateFoe[unit]=yes end
    return yes
end
-- Exorcism, Holy Wrath and Turn Undead only land on undead or demons: a
-- cast that went off proves the target is one, even when the game hides
-- its type. Remembered for next time.
M.FOE_SPELLS={Exorcism=true,["Holy Wrath"]=true,["Turn Undead"]=true}
local FOE_SPELLS=M.FOE_SPELLS
function M:LearnFromCast(name)
    if not FOE_SPELLS[name] then return end
    FT.db.foeTypes=type(FT.db.foeTypes)=="table" and FT.db.foeTypes or {}
    local id=npcID(targetGUID())
    local okName,n=pcall(UnitName,"target"); n=okName and txt(n)
    if id then FT.db.foeTypes[id]=true end
    if n then FT.db.foeTypes[n]=true end
    for plate in pairs(self.plateFoe) do
        local ok,same=pcall(UnitIsUnit,"target",plate)
        if ok and not secret(same) and same then self.plateFoe[plate]=true end
    end
    self.castFoe={guid=targetGUID(),t=now()}
end
function M:Remembered()
    local known=type(FT.db.foeTypes)=="table" and FT.db.foeTypes or {}
    local id=npcID(targetGUID())
    if id and known[id]~=nil then return known[id],"remembered" end
    local okName,name=pcall(UnitName,"target"); name=okName and txt(name)
    if name and known[name]~=nil then return known[name],"remembered" end
    -- You just hit this target with Exorcism (its name and number hidden).
    if self.castFoe and self.castFoe.guid==nil and now()-self.castFoe.t<60 and self.castTarget==self.targetToken then return true,"cast" end
    -- The target's nameplate, seen before the fight.
    for plate,yes in pairs(self.plateFoe) do
        local ok,same=pcall(UnitIsUnit,"target",plate)
        if ok and not secret(same) and same then return yes,"nameplate" end
    end
    return nil,"hidden"
end
function M:FoeKind()
    local yes=self:LearnFoe("target")
    if yes~=nil then return yes,"read" end
    return self:Remembered()
end
function M:Foe()
    if not (UnitExists and UnitExists("target")) then return false end
    local okA,can=pcall(UnitCanAttack,"player","target")
    if okA and not secret(can) and not can then return false end
    local okD,dead=pcall(UnitIsDead,"target"); if okD and not secret(dead) and dead then return false end
    -- Can't tell at all: no glow (a wrong glow on a humanoid is worse).
    return self:FoeKind()==true
end
-- Buffs only one of which can be on you at a time (paladin seals and auras,
-- hunter aspects, mage and warlock armors, shaman shields). With another
-- one of the same kind on, a "missing" or "running out" mark stays off.
local ARMORS={["Frost Armor"]="mageArmor",["Ice Armor"]="mageArmor",["Mage Armor"]="mageArmor",["Molten Armor"]="mageArmor",
    ["Demon Skin"]="lockArmor",["Demon Armor"]="lockArmor",["Fel Armor"]="lockArmor",
    ["Lightning Shield"]="shield",["Water Shield"]="shield"}
function M:Family(name)
    if type(name)~="string" then return nil end
    if ARMORS[name] then return ARMORS[name] end
    if name:find("^Seal of ") then return "seal" end
    if name:find("^Aspect of ") then return "aspect" end
    -- Long blessings: one of yours on a player at a time (Greater ones too).
    local b=name:match("^Greater Blessing of (.+)$") or name:match("^Blessing of (.+)$")
    if b and (b=="Might" or b=="Wisdom" or b=="Kings" or b=="Salvation" or b=="Light" or b=="Sanctuary") then return "blessing" end
    if self:Class()=="PALADIN" and name:find(" Aura$") then return "paladinAura" end
end
M.familyCast={}
-- Another buff of the same kind on you: true, false, or nil (can't tell).
function M:OtherUp(name)
    local fam=self:Family(name); if not fam then return false end
    if fam=="paladinAura" then
        local form=self:ActiveForm()
        if form~=nil then return form~=false and form~=name end
    end
    local hidden=false
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        for i=1,40 do
            local ok,a=pcall(C_UnitAuras.GetAuraDataByIndex,"player",i,"HELPFUL")
            if not ok or secret(a) then hidden=true; break end
            if type(a)~="table" then break end
            local n=txt(a.name)
            if not n then hidden=true
            elseif n~=name and self:Family(n)==fam then
                -- Blessings: only your own count (another paladin's Kings
                -- doesn't stand in for your Might).
                if fam~="blessing" then return true end
                local src=a.sourceUnit
                if secret(src) then hidden=true elseif src=="player" then return true end
            end
        end
    else hidden=true end
    if not hidden then return false end
    -- Hidden (a fight): the last one of that kind you cast, while it lasts.
    local last=self.familyCast[fam]
    if last and last.name~=name and (not last.expires or last.expires>now()) then return true end
    return nil
end
-- Should the mark show? true/false, or nil: keep its look.
-- How long the buff lasts in all (for the outline): its learned length, or
-- the time left when this copy was first seen, whichever is longer.
M.spanFor={}
function M:Span(m,expires)
    local d=self.Duration and self:Duration(m.watch) or nil
    local seen=self.spanFor[m]
    -- A new copy only when the end moved by more than a second (a fresh
    -- cast); small changes are the same buff seen again.
    if not seen or math.abs(seen.e-expires)>1 then seen={e=expires,s=expires-now()}; self.spanFor[m]=seen end
    return math.max(type(d)=="number" and d or 0,seen.s,0.1)
end
function M:State(m)
    if m.when=="ready" then return self:Ready(m) end
    if m.when=="foe" then return self:Foe() and self:Ready(m) or false end
    local present,expires=self:Aura(m)
    if present~=true and m.when~="up" and m.unit=="player" and self:OtherUp(m.watch) then return false end
    if present==nil then return nil end
    if m.when=="up" then return present end
    if m.when=="missing" then return not present end
    -- 1.15: no seal on. Out of a fight, no glow (running around); in one,
    -- only the seal you used last glows (Righteousness if none yet), not all.
    if not present and m.unit=="player" and self:Family(m.watch)=="seal" then
        if not fighting() then return false end
        local last=self.familyCast and self.familyCast.seal and self.familyCast.seal.name
        return m.watch==(last or "Seal of Righteousness")
    end
    if not present then return true end
    -- 1.15: "Time left outline" (on unless turned off): the mark stays on
    -- the whole time the buff is up, as an outline that draws back from full
    -- (just cast) to empty (gone). Otherwise only the last seconds show.
    if m.when=="refresh" and m.ring~=false and expires and expires~=math.huge and self:Settings().timeRing~=false then
        return true,expires
    end
    -- Running out: true, and when it ends (the mark brightens toward then).
    local ending=expires~=nil and expires~=math.huge and expires-now()<=m.secs
    return ending,ending and expires or nil
end
M.HIDE={{"resting","Resting","In cities and inns.","Spell_Nature_Sleep"},{"flight","Flights and vehicles","On a flight path or in a vehicle.","Ability_Mount_Wyvern_01"},{"mounted","Mounted","While you ride.","Ability_Mount_RidingHorse"},{"dead","Dead","While dead or a ghost.","INV_Misc_Bone_HumanSkull_01"}}
local function yes(fn,...) if not fn then return false end local ok,v=pcall(fn,...); return ok and not secret(v) and v and true or false end
-- True while one of the "Hide while" places or states holds.
function M:Hidden()
    local h=self:Settings().hide
    if h.resting and yes(IsResting) then return true end
    if h.flight and (yes(UnitOnTaxi,"player") or yes(UnitInVehicle,"player")) then return true end
    if h.mounted and yes(IsMounted) then return true end
    if h.dead and yes(UnitIsDeadOrGhost,"player") then return true end
    return false
end
-- Why marks don't show right now ("Hide while"), in plain words. nil: they show.
function M:HiddenReason()
    local h=self:Settings().hide
    if h.dead and yes(UnitIsDeadOrGhost,"player") then return "you're dead" end
    if h.flight and yes(UnitOnTaxi,"player") then return "you're on a flight" end
    if h.flight and yes(UnitInVehicle,"player") then return "you're in a vehicle" end
    if h.resting and yes(IsResting) then return "you're resting (inn or city)" end
    if h.mounted and yes(IsMounted) then return "you're mounted" end
end
-- A new mark: show it on its button for a few seconds with an arrow, even
-- where marks are hidden, and say why it won't show there.
function M:Demo(name)
    if not self:ShowArrow(name) then FT:Toast(name.." is marked. Change it in Combat > Spell marks.",4); return end
    self.demoName=name
    self:UpdateAll()
    self.demoToken=(self.demoToken or 0)+1
    local token=self.demoToken
    C_Timer.After(5,function()
        if self.demoToken~=token then return end
        self.demoName=nil; self:HideArrow(); self:UpdateAll()
    end)
end
-- The arrow over a spell's first visible button, with its name (and why
-- marks are hidden here). false: the spell isn't on a visible button.
function M:ShowArrow(name)
    local button
    for _,b in ipairs(self.byName[name] or {}) do if b.IsVisible and b:IsVisible() then button=b; break end end
    if not button then return false end
    local a=self.arrow
    if not a then
        a=CreateFrame("Frame",nil,UIParent); a:SetFrameStrata("TOOLTIP"); a:SetSize(40,40)
        a.tex=a:CreateTexture(nil,"OVERLAY"); a.tex:SetAllPoints(); a.tex:SetVertexColor(1,.82,.2)
        a.text=FT:Label(a,"",13,true); a.text:SetWidth(200)
        a.text:SetShadowColor(0,0,0,1); a.text:SetShadowOffset(1,-1)
        a.bounce=a:CreateAnimationGroup(); a.bounce:SetLooping("BOUNCE")
        a.move=a.bounce:CreateAnimation("Translation"); a.move:SetDuration(.45); a.move:SetSmoothing("IN_OUT")
        a:Hide()
        self.arrow=a
    end
    -- Point at the button from the side with room: from the left for a bar
    -- at the right edge, from the right at the left edge, from below at the
    -- top, else from above.
    local x,y=button:GetCenter()
    local scale=(button:GetEffectiveScale() or 1)/(UIParent:GetEffectiveScale() or 1)
    local w,h=UIParent:GetWidth() or 1920,UIParent:GetHeight() or 1080
    x,y=(x or w/2)*scale,(y or h/2)*scale
    local side
    if x>w-260 then side="left" elseif x<260 then side="right" elseif y>h-120 then side="below" else side="above" end
    local ARROWS={left="Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up",right="Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up",
        below="Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Up",above="Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up"}
    a.tex:SetTexture(ARROWS[side])
    a:ClearAllPoints(); a.text:ClearAllPoints(); a.bounce:Stop()
    if side=="left" then
        a:SetPoint("RIGHT",button,"LEFT",-4,0); a.text:SetPoint("RIGHT",a,"LEFT",-2,0); a.text:SetJustifyH("RIGHT")
    elseif side=="right" then
        a:SetPoint("LEFT",button,"RIGHT",4,0); a.text:SetPoint("LEFT",a,"RIGHT",2,0); a.text:SetJustifyH("LEFT")
    elseif side=="below" then
        a:SetPoint("TOP",button,"BOTTOM",0,-4); a.text:SetPoint("TOP",a,"BOTTOM",0,-2); a.text:SetJustifyH("CENTER")
    else
        a:SetPoint("BOTTOM",button,"TOP",0,4); a.text:SetPoint("BOTTOM",a,"TOP",0,-2); a.text:SetJustifyH("CENTER")
    end
    -- Bounce toward the button.
    if side=="left" then a.move:SetOffset(8,0) elseif side=="right" then a.move:SetOffset(-8,0) elseif side=="below" then a.move:SetOffset(0,8) else a.move:SetOffset(0,-8) end
    local why=self:HiddenReason()
    a.text:SetText(name..(why and ("\n|cffff9966Hidden now: "..why.."|r") or ""))
    a:Show(); a.bounce:Play()
    return true
end
function M:HideArrow()
    if self.arrow then self.arrow.bounce:Stop(); self.arrow:Hide() end
end
-- Test a mark: it acts as if you just cast the spell. A buff: up for the
-- warning time plus 6 seconds, then it runs out (so "running out" and
-- "not up" both show as they will). Ready to use: on cooldown for 6 seconds.
-- Everything else is the normal code; only "Hide while" is skipped. Ends 6
-- seconds after it runs out.
function M:Test(index)
    local m=self:List()[index]; if not m then return end
    self:EndTest()
    local t=now()
    local key=m.unit..":"..m.watch
    local total
    if readyKind(m.when) then
        self.fakeReady={[m.spell]=t+6}; total=12
    else
        local up=(m.when=="refresh" and m.secs or 0)+6
        self.fake={[key]={expires=t+up}}; total=up+6
    end
    self.testing=index
    self:ShowArrow(m.spell)
    if self.arrow and self.arrow:IsShown() then self.arrow.text:SetText(m.spell.."\n|cff99ff99Test running|r") end
    local what=m.when=="foe" and "On cooldown for 6 s, then ready (target an undead or demon)." or m.when=="ready" and "On cooldown for 6 s, then ready." or m.when=="up" and "Up for "..((m.when=="refresh" and m.secs or 0)+6).." s, then gone."
        or m.when=="refresh" and ("Up for "..(m.secs+6).." s: shows "..m.secs.." s before it runs out, and when gone.") or "Up for 6 s, then gone: shows when gone."
    FT:Toast("Testing "..m.spell..". "..what,5)
    self:UpdateAll(); self:RefreshEditor()
    self.testToken=(self.testToken or 0)+1
    local token=self.testToken
    C_Timer.After(total,function() if self.testToken==token then self:EndTest() end end)
end
function M:EndTest()
    if self.testing==nil then return end
    self.testing=nil; self.fake=nil; self.fakeReady=nil
    self.testToken=(self.testToken or 0)+1
    self:HideArrow(); self:UpdateAll(); self:RefreshEditor()
end
-- The line under the marks list: hidden right now, and why.
function M:UpdateStatus()
    if not (self.status and self.frame and self.frame:IsShown()) then return end
    local why=self:Settings().enabled and self:HiddenReason()
    self.status:SetText(why and ("Hidden right now: "..why..".") or "")
end
function M:When(m)
    if m.show=="always" then return true end
    if m.show=="combat" then return fighting() end
    local ok,yes=pcall(function() return UnitExists("target") and UnitCanAttack("player","target") and not UnitIsDeadOrGhost("target") end)
    if not ok or secret(yes) then return true end
    return yes and true or false
end
M.ends={}
-- Running out: faint at first, brighter as the time runs down, fully lit
-- when it is gone. Only runs on marks that are running out.
-- Running out: brightens smoothly (every frame, small steps) toward the end.
ramp=function(o)
    local left=o.endsAt and o.endsAt-now() or 0
    if o.draining then
        drainDraw(o,(o.window and o.window>0) and left/o.window or 0,left)
        if left<=0 then o.endsAt=nil; o.rampK=nil; if not o.pulse.start then o:SetScript("OnUpdate",nil) end end
        return
    end
    local k=1
    if left>0 and o.window and o.window>0 then k=.3+.7*math.max(0,math.min(1,1-left/o.window)) end
    k=math.floor(k*100+.5)/100
    if o.rampK~=k then
        o.rampK=k
        for _,t in ipairs(o.parts[o.style] or {}) do t:SetAlpha(math.min(1,t.baseAlpha*(o.scale or 1)*k)) end
    end
    if left<=0 then o.endsAt=nil; o.rampK=nil; if not o.pulse.start then o:SetScript("OnUpdate",nil) end end
end
-- Every frame while a mark runs out or pulses. Pulse: light 1 down to .35
-- and back up over 1.4 s, eased, so it never jumps.
function M.MarkTick(o)
    if o.endsAt then ramp(o) end
    local p=o.pulse
    if p.start then
        local t=(now()-p.start)%1.4
        local x=t<.7 and t/.7 or (1.4-t)/.7
        x=x*x*(3-2*x)
        local a=math.floor((1-.65*x)*100+.5)/100
        if p.a~=a then p.a=a; o:SetAlpha(a) end
    elseif not o.endsAt then o:SetScript("OnUpdate",nil) end
end
function M:UpdateAll()
    do local u=self.updates; u[#u+1]=now(); if #u>200 then table.remove(u,1) end end
    self.onAt=self.onAt or {}; self.offAt=self.offAt or {}
    local s=self:Settings()
    for k in pairs(self.ends) do self.ends[k]=nil end
    local list=self:List()
    local wanted=self.wanted
    for k in pairs(wanted) do wanted[k]=nil end
    local on=s.enabled and (self.testing~=nil or not self:Hidden())
    for i,m in ipairs(list) do
        local show
        if self.testing==i then
            -- Under test: exactly the real rules (no preview), only "Hide while" is skipped.
            local state,ends=self:State(m)
            show=state==true and self:When(m); self.ends[m]=ends
        elseif self.preview or self.previewIndex==i or (self.demoName and m.spell==self.demoName) then show=true
        elseif on and m.on then
            local state,ends=self:State(m)
            if state==nil then state=self.last[m] end
            self.last[m]=state
            show=state==true and self:When(m); self.ends[m]=ends
        end
        if show then
            for _,b in ipairs(self.byName[m.spell] or {}) do if not wanted[b] then wanted[b]=m end end
            -- Missing (or running out) on you: all buttons of its kind glow.
            local early=self.ends[m] and self.ends[m]-now()>(m.secs or 0)
            if on and m.unit=="player" and (m.when=="missing" or m.when=="refresh") and self.testing~=i and not early then
                local fam=self:Family(m.watch) or self:Family(m.spell)
                for _,b in ipairs(fam and self.byFamily and self.byFamily[fam] or {}) do if not wanted[b] then wanted[b]=m end end
            end
        end
    end
    -- The offer window is open: its ticked spells show on their buttons as
    -- they would look (preview, also where marks are hidden).
    for name,m in pairs(self.askShow or {}) do
        for _,b in ipairs(self.byName[name] or {}) do if not wanted[b] then wanted[b]=m end end
    end
    for name,m in pairs(self.offerShow or {}) do
        for _,b in ipairs(self.byName[name] or {}) do if not wanted[b] then wanted[b]=m end end
    end
    -- A mark only comes or goes once its state has held for a moment: a
    -- buff the game swaps for a new copy, or mana that dips under a spell's
    -- cost for a tick, made marks flash in and out (looked like a fast pulse).
    -- Previews, tests and "Hide while" change at once.
    local t,recheck=now(),false
    local onAt,offAt=self.onAt,self.offAt
    local justCast=self.castAt and t-self.castAt<1.5
    local instant=not on or self.preview or self.previewIndex or self.demoName or self.testing or next(self.askShow or {}) or next(self.offerShow or {})
    for b,o in pairs(self.overlays) do
        if not wanted[b] and b.ftSample~=true then
            onAt[b]=nil
            if justCast and o:IsShown() then offAt[b]=nil; local nf=self.noFade; self.noFade=true; self:Unpaint(o); self.noFade=nf
            elseif instant or not o:IsShown() or o.fadeOut:IsPlaying() then offAt[b]=nil; self:Unpaint(o)
            elseif not offAt[b] then offAt[b]=t; recheck=true
            elseif t-offAt[b]>=.4 then offAt[b]=nil; self:Unpaint(o)
            else recheck=true end
        end
    end
    for b,m in pairs(wanted) do
        local o=self:Overlay(b); offAt[b]=nil
        if instant or (o:IsShown() and not o.fadeOut:IsPlaying()) then onAt[b]=nil; self:Paint(o,m)
        elseif not onAt[b] then onAt[b]=t; recheck=true
        elseif t-onAt[b]>=.3 then onAt[b]=nil; self:Paint(o,m)
        else recheck=true end
    end
    if recheck then FT:Coalesce("spellMarksSettle",function() if FT.dbReady then M:UpdateAll() end end,.35) end
    self:Schedule()
    self:UpdateStatus()
end
-- One timer for the next mark that changes by itself (runs out, or its
-- cooldown ends).
function M:Schedule()
    local t=now(); local next
    local function consider(at) if at and at~=math.huge and at>t and (not next or at<next) then next=at end end
    for _,m in ipairs(self:List()) do
        if m.on then
            if readyKind(m.when) then consider(self.fakeReady and self.fakeReady[m.spell] or self.readyAt[m.spell])
            else
                local rec=self.fake and self.fake[m.unit..":"..m.watch] or self.seen[m.unit..":"..m.watch]
                if rec and rec.expires then consider(rec.expires); if m.when=="refresh" then consider(rec.expires-m.secs) end end
            end
        end
    end
    self.token=(self.token or 0)+1
    if next then local token=self.token; C_Timer.After(math.max(.05,next-t+.02),function() if self.token==token then self:UpdateAll() end end) end
end
function M:Tick() self:UpdateAll() end
function M:Queue(delay) FT:Coalesce("spellMarks",function() if FT.dbReady then M:UpdateAll() end end,delay or .1) end
-- Events: only while a mark is on.
local EVENTS={"ACTIONBAR_SLOT_CHANGED","CURSOR_CHANGED","UPDATE_SHAPESHIFT_FORMS","ACTIONBAR_PAGE_CHANGED","UPDATE_BONUS_ACTIONBAR","UPDATE_SHAPESHIFT_FORM","UPDATE_MACROS","SPELLS_CHANGED","PLAYER_ENTERING_WORLD",
    "WEAPON_ENCHANT_CHANGED","PLAYER_EQUIPMENT_CHANGED","PLAYER_UPDATE_RESTING","PLAYER_CONTROL_LOST","PLAYER_CONTROL_GAINED","PLAYER_MOUNT_DISPLAY_CHANGED","PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST","UNIT_ENTERED_VEHICLE","UNIT_EXITED_VEHICLE",
    "PLAYER_TARGET_CHANGED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","SPELL_UPDATE_COOLDOWN","SPELL_UPDATE_USABLE","SPELL_ACTIVATION_OVERLAY_GLOW_SHOW","SPELL_ACTIVATION_OVERLAY_GLOW_HIDE"}
-- Built-in marks, added once per character when the spell is known
-- (removing one keeps it gone): paladins' Exorcism glows green while it is
-- ready and the target is undead or a demon; seals warn before running out.
-- 1.15: every seal warns 3 seconds before it runs out.
local AUTO={PALADIN={{spell="Exorcism",unit="target",when="foe",color={.25,1,.35},style="glow",strength="bright",show="enemy"},
    {spell="Seal of Righteousness",unit="player",when="refresh"},{spell="Seal of the Crusader",unit="player",when="refresh"},
    {spell="Seal of Light",unit="player",when="refresh"},{spell="Seal of Wisdom",unit="player",when="refresh"},
    {spell="Seal of Justice",unit="player",when="refresh"},{spell="Seal of Command",unit="player",when="refresh"}}}
function M:AutoMarks()
    local auto=AUTO[self:Class()]; if not auto then return end
    local ok,guid=pcall(UnitGUID,"player"); guid=ok and txt(guid); if not guid then return end
    local s=self:Settings()
    if type(s.autoAdded)~="table" then s.autoAdded={} end
    local list=self:List(); local added=false
    for _,a in ipairs(auto) do
        local key=guid..":"..a.spell
        if not s.autoAdded[key] then
            local known=self:Known(a.spell)
            if known then
                s.autoAdded[key]=true
                local has=false; for _,m in ipairs(list) do if m.spell==a.spell then has=true end end
                if not has then
                    local m=self:Clean({spell=a.spell,watch=a.spell,id=known.value,unit=a.unit,when=a.when,secs=3,show=a.show,style=a.style,strength=a.strength,color=a.color and {unpack(a.color)} or nil})
                    if m then list[#list+1]=m; added=true end
                end
            end
        end
    end
    return added
end
function M:Apply()
    if not FT.dbReady then return end
    self:AutoMarks()
    local list=self:List()
    for i=#list,1,-1 do if not self:Clean(list[i]) then table.remove(list,i) end end
    -- With no marks yet, bar changes are still followed when it may ask to mark a spell.
    local s=self:Settings()
    -- Once per class (1.14.0): marks made before "when it shows" had
    -- defaults, still on "Always", move to "In combat" when that fits.
    if type(s.showFixed)~="table" then s.showFixed={} end
    local class=self:Class()
    if not s.showFixed[class] then
        s.showFixed[class]=true
        for _,m in ipairs(list) do
            if m.show=="always" and self:DefaultShow(m.watch,m.unit,m.when)=="combat" then m.show="combat" end
        end
    end
    local on=self:Active() or (s.enabled and s.ask) or self.preview or self.previewIndex
    local ev=self.events
    if on then
        -- Cooldown and usable changes come many times a second: only for "Ready to use" marks.
        local ready=false; for _,m in ipairs(list) do if m.on and readyKind(m.when) then ready=true end end
        for _,e in ipairs(EVENTS) do
            if ready or (e~="SPELL_UPDATE_COOLDOWN" and e~="SPELL_UPDATE_USABLE") then pcall(ev.RegisterEvent,ev,e) else pcall(ev.UnregisterEvent,ev,e) end
        end
        local foe=false; for _,m in ipairs(list) do if m.on and m.when=="foe" then foe=true end end
        for _,e in ipairs({"NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","UPDATE_MOUSEOVER_UNIT"}) do
            if foe then pcall(ev.RegisterEvent,ev,e) else pcall(ev.UnregisterEvent,ev,e) end
        end
        if ev.RegisterUnitEvent then
            pcall(ev.RegisterUnitEvent,ev,"UNIT_AURA","player","target")
            pcall(ev.RegisterUnitEvent,ev,"UNIT_INVENTORY_CHANGED","player")
            pcall(ev.RegisterUnitEvent,ev,"UNIT_SPELLCAST_SUCCEEDED","player")
        end
        self:Rescan()
    else
        for _,e in ipairs(EVENTS) do pcall(ev.UnregisterEvent,ev,e) end
        pcall(ev.UnregisterEvent,ev,"UNIT_AURA"); pcall(ev.UnregisterEvent,ev,"UNIT_SPELLCAST_SUCCEEDED"); pcall(ev.UnregisterEvent,ev,"UNIT_INVENTORY_CHANGED")
        for _,e in ipairs({"NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","UPDATE_MOUSEOVER_UNIT"}) do pcall(ev.UnregisterEvent,ev,e) end
        self.token=(self.token or 0)+1
    end
    self:UpdateAll()
    self:Refresh()
end
M.events=CreateFrame("Frame")
M.events:RegisterEvent("PLAYER_LOGIN")
M.events:SetScript("OnEvent",function(_,event,a,b,c)
    if not FT.dbReady then return end
    if event=="PLAYER_LOGIN" then M:Apply(); C_Timer.After(8,function() if FT.dbReady then M:MaybeOffer() end end); return end
    if event=="NAME_PLATE_UNIT_ADDED" then if type(a)=="string" then M.plateFoe[a]=nil; M:LearnFoe(a) end; return end
    if event=="NAME_PLATE_UNIT_REMOVED" then if type(a)=="string" then M.plateFoe[a]=nil end; return end
    if event=="UPDATE_MOUSEOVER_UNIT" then M:LearnFoe("mouseover"); return end
    if event=="UNIT_SPELLCAST_SUCCEEDED" then if a=="player" and num(c) then M:NoteCast(c) end; return end
    -- A buff or weapon enchant gone or back (also one you click off).
    if event=="UNIT_AURA" then M:AuraUpdate(a,b) end
    if event=="UNIT_AURA" or event=="UNIT_INVENTORY_CHANGED" or event=="WEAPON_ENCHANT_CHANGED" or event=="PLAYER_EQUIPMENT_CHANGED" then M:Queue(.1); return end
    if event=="PLAYER_UPDATE_RESTING" or event=="PLAYER_CONTROL_LOST" or event=="PLAYER_CONTROL_GAINED" or event=="PLAYER_MOUNT_DISPLAY_CHANGED"
        or event=="PLAYER_DEAD" or event=="PLAYER_ALIVE" or event=="PLAYER_UNGHOST" or event=="UNIT_ENTERED_VEHICLE" or event=="UNIT_EXITED_VEHICLE" then M:Queue(.2); return end
    if event=="PLAYER_TARGET_CHANGED" then
        M.targetToken=(M.targetToken or 0)+1
        -- Who the new target is can be hidden: then nothing we saw on the last one counts.
        if not targetGUID() then for key in pairs(M.seen) do if key:sub(1,7)=="target:" then M.seen[key]=nil end end end
        M:UpdateAll(); return
    end
    if event=="PLAYER_REGEN_DISABLED" then M.fighting=true; M:UpdateAll(); M.fighting=nil; return end
    if event=="SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or event=="SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" then
        local name=spellName(a); if name then M.procs[name]=event=="SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or nil end
        M:Queue(.05); return
    end
    if event=="SPELL_UPDATE_COOLDOWN" or event=="SPELL_UPDATE_USABLE" or event=="PLAYER_REGEN_ENABLED" then M:Queue(.15); return end
    -- A spell or macro you put on a bar yourself (one slot, out of a fight).
    -- What the cursor holds: a slot that changes while (or just after) you
    -- carry a spell or macro is one you placed; the game's own updates (a buff
    -- running out, a macro's icon) are not.
    if event=="CURSOR_CHANGED" then
        local ok,kind=pcall(GetCursorInfo)
        if ok and (kind=="spell" or kind=="macro" or kind=="item") then M.carrying=true; M.droppedAt=nil
        elseif M.carrying then M.carrying=nil; M.droppedAt=GetTime() end
        return
    end
    local dragged=M.carrying or (M.droppedAt and GetTime()-M.droppedAt<1)
    if event=="ACTIONBAR_SLOT_CHANGED" and dragged and num(a) and a>0 and not InCombatLockdown() then
        M.placed=M.placed or {}; M.placed[a]=true
    end
    -- Bars changed (a page, stealth, a form, a new spell): find the buttons again.
    if event=="SPELLS_CHANGED" and M:AutoMarks() then M:Apply(); return end
    FT:Coalesce("spellMarksScan",function() if FT.dbReady then M:Rescan(); M:UpdateAll(); M:AskPlaced() end end,.2)
end)
-- You put a spell on your bars that is one of your class's suggestions and
-- has no mark: ask once (per character's class and spell) whether to mark it.
-- Many at once (a profile or bar layout loading) asks nothing.
-- Characters that already have spells on their bars (an alt, or anyone
-- updating the addon): once per character, a small window lists the
-- suggested spells on its bars that have no mark, all ticked. "Mark them"
-- marks the ticked ones, "No thanks" (or closing it) never asks this
-- character again. Only with Spell marks and asking on, out of a fight, not
-- in a dungeon, not while the setup tour runs, a few seconds after login.
function M:OfferChoices()
    local s=self:Settings()
    local class=self:Class()
    local out={}
    for _,sug in ipairs(self.SUGGEST[class] or {}) do
        local name=sug[1]
        local marked=false
        for _,m in ipairs(self:List()) do if m.spell==name or m.watch==name then marked=true end end
        if self.byName[name] and not marked and not s.asked[class..":"..name] then out[#out+1]=sug end
    end
    return out
end
local function charKey() local ok,g=pcall(UnitGUID,"player"); return ok and txt(g) or nil end
function M:MaybeOffer()
    local s=self:Settings()
    if not s.enabled or not s.ask or InCombatLockdown() then return end
    local key=charKey(); if not key then return end
    if type(FT.db.spellMarkOffered)~="table" then FT.db.spellMarkOffered={} end
    if FT.db.spellMarkOffered[key] then return end
    local okI,inside=pcall(IsInInstance); if okI and inside then return end
    local tour=FT.modules.Tour; if tour and tour.running then return end
    self:Rescan()
    local list=self:OfferChoices()
    if #list==0 then return end
    self:ShowOffer(list)
end
function M:ShowOffer(list)
    local f=self.offer
    if not f then
        f=FT:Window("ForeverToolsSpellMarkOffer","Spell marks",420,300); self.offer=f
        f.noSavePrompt=true
        if f.homeButton then f.homeButton:Hide() end
        f.text=FT:Label(f,"",13); f.text:SetPoint("TOPLEFT",24,-56); f.text:SetWidth(316); f.text:SetJustifyH("LEFT")
        -- An example button with the mark on it, as it will look.
        f.sample=CreateFrame("Frame",nil,f); f.sample.ftSample=true; f.sample:SetSize(40,40); f.sample:SetPoint("TOPRIGHT",-30,-52)
        f.sample.icon=f.sample:CreateTexture(nil,"ARTWORK"); f.sample.icon:SetAllPoints(); f.sample.icon:SetTexCoord(.07,.93,.07,.93)
        if FT.RoundIcon then FT:RoundIcon(f.sample.icon) end
        f.rows={}
        f.pulse=FT:QuietButton(f,"",372,30,"Spell_Holy_MagicalSentry")
        f.pulse:SetScript("OnClick",function() f.pulseOn=not f.pulseOn; self:RefreshOffer() end)
        FT:Tooltip(f.pulse,"Pulse","The marks slowly fade in and out. You can change this per mark later.")
        f.yes=FT:AccentButton(f,"Mark them",180,32,"Ability_Rogue_SliceDice")
        f.no=FT:QuietButton(f,"No thanks",180,32,"generic")
        FT:Tooltip(f.yes,"Mark them","Adds a mark for each ticked spell. Change or remove them in Combat > Spell marks.")
        FT:Tooltip(f.no,"No thanks","Not for this character. You can still add marks in Combat > Spell marks.")
        f.yes:SetScript("OnClick",function() self:AcceptOffer(true) end)
        f.no:SetScript("OnClick",function() self:AcceptOffer(false) end)
        -- Closed with the X or Escape: same as No thanks.
        f:HookScript("OnHide",function() if f.pending then self:AcceptOffer(false) end end)
    end
    f.pending=list; f.ticked={}; f.pulseOn=false
    for i in ipairs(list) do f.ticked[i]=true end
    f.text:SetText("Make these buttons glow when you need to recast them?")
    local h=f.text:GetStringHeight(); if type(h)~="number" or h<36 then h=36 end
    local y=-56-h-12
    for _,row in ipairs(f.rows) do row:Hide() end
    for i,sug in ipairs(list) do
        local row=f.rows[i]
        if not row then
            row=FT:QuietButton(f,"",372,30,"generic")
            row:SetScript("OnClick",function(b) f.ticked[b.index]=not f.ticked[b.index]; self:RefreshOffer() end)
            f.rows[i]=row
        end
        row.index=i; row:ClearAllPoints(); row:SetPoint("TOPLEFT",24,y); y=y-34
        local known=self:Known(sug[1]); if known and known.icon then row.icon:SetTexture(known.icon) end
        FT:Tooltip(row,sug[1],(sug[2]=="target" and "Your debuff on your target: " or (sug[2]=="mainhand" or sug[2]=="offhand") and "Your weapon enchant: " or "Your buff: ")..(sug[3]=="refresh" and ("missing or under "..sug[4].." seconds.") or "missing.").."\nClick to tick or untick.")
        row:Show()
    end
    y=y-6; f.pulse:ClearAllPoints(); f.pulse:SetPoint("TOPLEFT",24,y); y=y-46
    f.yes:ClearAllPoints(); f.yes:SetPoint("TOPLEFT",24,y); f.no:ClearAllPoints(); f.no:SetPoint("TOPLEFT",216,y)
    f:SetHeight(-y+52)
    self:RefreshOffer()
    f:ClearAllPoints(); f:SetPoint("CENTER",0,80)
    f:Show()
end
function M:RefreshOffer()
    local f=self.offer; if not f or not f.pending then return end
    local n=0
    for i,sug in ipairs(f.pending) do
        local row=f.rows[i]; local on=f.ticked[i]
        row.label:SetText(sug[1]..": "..(on and "On" or "Off")); FT:SetSelected(row,on)
        if on then n=n+1 end
    end
    f.pulse.label:SetText("Pulse: "..(f.pulseOn and "On" or "Off")); FT:SetSelected(f.pulse,f.pulseOn)
    f.yes:SetAlpha(n>0 and 1 or .5)
    -- Preview: the sample in the window and the ticked spells on your bars.
    local show,first={},nil
    for i,sug in ipairs(f.pending) do
        if f.ticked[i] then
            local m={spell=sug[1],style="glow",strength="bright",color={unpack(DEFAULT_COLOR)},pulse=f.pulseOn}
            show[sug[1]]=m; first=first or sug[1]
        end
    end
    self.offerShow=show
    if first then
        local known=self:Known(first); f.sample.icon:SetTexture(known and known.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        self:Paint(self:Overlay(f.sample),show[first]); f.sample:SetAlpha(1)
    else
        if self.overlays[f.sample] then self:Unpaint(self.overlays[f.sample]) end; f.sample:SetAlpha(.4)
    end
    self:UpdateAll()
end
function M:AcceptOffer(yes)
    local f=self.offer; local list=f and f.pending
    if not list then return end
    f.pending=nil
    self.offerShow=nil
    self:UpdateAll()
    local key=charKey(); if key then FT.db.spellMarkOffered[key]=true end
    local s=self:Settings(); local class=self:Class()
    local added=0
    for i,sug in ipairs(list) do
        s.asked[class..":"..sug[1]]=true
        if yes and f.ticked[i] then
            local index=self:Add(sug[1],sug[2],sug[3],sug[4])
            local m=index and self:List()[index]
            if m then m.pulse=f.pulseOn and true or false; added=added+1 end
        end
    end
    if f:IsShown() then f:Hide() end
    if added>0 then
        self:Apply()
        for i,sug in ipairs(list) do if f.ticked[i] then self:Demo(sug[1]); break end end
    end
end
function M:AskPlaced()
    local placed=self.placed; self.placed=nil
    if not placed then return end
    local s=self:Settings()
    if not s.enabled or not s.ask or InCombatLockdown() then return end
    local names,count={},0
    for _,list in pairs(self.byName) do for _,b in ipairs(list) do
        if placed[b.ftMarkSlot or 0] and b.ftMarkSpell then names[b.ftMarkSpell]=true end
    end end
    for _ in pairs(names) do count=count+1 end
    if count~=1 then return end
    local name=next(names)
    local class=self:Class()
    local key=class..":"..name
    if s.asked[key] then return end
    local sug
    for _,x in ipairs(self.SUGGEST[class] or {}) do if x[1]==name then sug=x end end
    if not sug then return end
    for _,m in ipairs(self:List()) do if m.spell==name or m.watch==name then return end end
    s.asked[key]=true
    local when=sug[3]=="refresh" and "it's missing or about to run out" or "it's missing"
    -- Preview while asking: the mark on its buttons with an arrow, pulsing
    -- when Pulse is ticked. Gone when the question closes.
    local preview={spell=name,style="glow",strength="bright",color={unpack(DEFAULT_COLOR)},pulse=false}
    self.askShow={[name]=preview}; self:ShowArrow(name); self:UpdateAll()
    FT:Confirm("Make "..name.." glow when "..when.."?",function(pulse)
        local i=self:Add(sug[1],sug[2],sug[3],sug[4])
        if i then
            local m=self:List()[i]; if m and pulse then m.pulse=true; self:Apply() end
            self:Demo(sug[1])
        end
    end,false,{yes="Mark it",check={text="Pulse",value=false},
        onCheck=function(on) preview.pulse=on; self:UpdateAll() end,
        onClose=function() self.askShow=nil; self:HideArrow(); self:UpdateAll() end})
end
-- Preview: every mark (or the one being edited) shows on its buttons.
function M:SetPreview(on)
    self.preview=on and true or nil
    self:Apply()
    if on then
        local missing
        for _,m in ipairs(self:List()) do if not self.byName[m.spell] then missing=m.spell end end
        if #self:List()==0 then FT:Toast("Add a mark first.",3)
        elseif missing then FT:Toast(missing.." isn't on your action bars.",3) end
    end
end
-- /ft markdebug: what the game shows for each mark.
function M:Debug()
    local s=self:Settings()
    print("Spell marks: "..(s.enabled and "on" or "off")..", class "..self:Class()..", in combat: "..tostring(fighting()))
    local why=self:HiddenReason(); if why then print("Hidden right now: "..why.." (Combat > Spell marks > Hide while)") end
    for i,m in ipairs(self:List()) do
        local buttons=#(self.byName[m.spell] or {})
        local state=self:State(m)
        local rec=self.seen[m.unit..":"..m.watch]
        local raw="?"
        if C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName then
            local ok,aura=pcall(C_UnitAuras.GetAuraDataBySpellName,m.unit,m.watch,m.unit=="target" and "HARMFUL|PLAYER" or "HELPFUL")
            raw=not ok and "refused" or secret(aura) and "hidden" or aura==nil and "none" or (type(aura)=="table" and (secret(aura.expirationTime) and "there, time hidden" or "there")) or "?"
        end
        print(i..". "..m.spell..(m.watch~=m.spell and (" (watch "..m.watch..")") or "").." | "..m.unit.." "..m.when.." | on "..buttons.." button(s) | game: "..raw
            .." | record: "..(rec and (rec.expires and string.format("%.1f s left",rec.expires-now()) or "seen") or "none")
            .." | mark: "..(state==nil and "unknown (kept)" or tostring(state))..(m.on and "" or " | off"))
    end
    if #self:List()==0 then print("No marks for this class yet.") end
    if UnitExists and UnitExists("target") then
        local yes,how=self:FoeKind()
        local okT,kind=pcall(UnitCreatureType,"target")
        print("Target type: "..((okT and txt(kind)) or (okT and secret(kind) and "hidden by the game") or "none").." | undead or demon: "..tostring(yes).." ("..how..")")
    end
    -- Flicker hunt: how often marks were worked out, and what changed.
    local t=now(); local n=0
    for _,at in ipairs(self.updates) do if t-at<=10 then n=n+1 end end
    print("Last 10 s: marks worked out "..n.." times.")
    local shown=0
    for _,e in ipairs(self.log) do
        if t-e[1]<=10 then shown=shown+1; print(string.format("  -%.1f s  %s  %s",t-e[1],e[2],e[3])) end
    end
    if shown==0 then print("  No mark came, went or changed look.") end
    print("Bar buttons:")
    self:DebugButtons()
end
-- Settings page (Combat > Spell marks) -------------------------------------
local function summary(m)
    if not m.on then return "Off" end
    local w=m.when=="refresh" and ("under "..m.secs.." s") or label(M.WHEN,m.when):lower()
    if m.when=="ready" then return "Ready · "..label(M.STYLES,m.style) end
    if m.when=="foe" then return "Ready on undead or demons · "..label(M.STYLES,m.style) end
    local who=m.unit=="target" and "Target" or m.unit=="mainhand" and "Main hand" or m.unit=="offhand" and "Off hand" or "Me"
    return who.." · "..w.." · "..label(M.STYLES,m.style)
end
M.Summary=summary
function M:Add(name,unit,when,secs)
    local list=self:List()
    for _,m in ipairs(list) do if m.spell==name and m.watch==name and m.unit==(unit or "player") and m.when==(when or "missing") then return end end
    local known=self:Known(name)
    local m=self:Clean({spell=name,watch=name,id=known and known.value or nil,unit=unit or "player",when=when or "missing",secs=secs or 3,
        show=self:DefaultShow(name,unit or "player",when or "missing")})
    list[#list+1]=m
    local s=self:Settings(); if not s.enabled then s.enabled=true end
    self:Apply()
    return #list
end
function M:Remove(index)
    self:EndTest()
    table.remove(self:List(),index)
    self.previewIndex=nil
    self:Apply()
end
function M:Refresh()
    if not self.frame then return end
    local s=self:Settings()
    self.toggle.label:SetText("Spell marks: "..(s.enabled and "On" or "Off")); FT:SetSelected(self.toggle,s.enabled)
    FT:RefreshPreview(self.frame)
    local parts={}; for _,c in ipairs(self.HIDE) do if s.hide[c[1]] then parts[#parts+1]=c[2] end end
    self.hideButton.label:SetText("Hide while: "..(#parts==0 and "Never" or table.concat(parts,", ")))
    self.askButton.label:SetText("Ask when I add a suggested spell: "..(s.ask and "On" or "Off")); FT:SetSelected(self.askButton,s.ask)
    if self.fadeButton then self.fadeButton.label:SetText("Fade in and out: "..(s.fade and "On" or "Off")); FT:SetSelected(self.fadeButton,s.fade) end
    if self.ringButton then self.ringButton.label:SetText("Time left outline: "..(s.timeRing~=false and "On" or "Off")); FT:SetSelected(self.ringButton,s.timeRing~=false) end
    local list=self:List()
    for _,row in ipairs(self.rows) do row:Hide() end
    for i,m in ipairs(list) do
        local row=self.rows[i]
        if not row then
            row=FT:QuietButton(self.list,"",440,30,"generic")
            row.state=FT:Label(row,"",12); row.state:SetPoint("RIGHT",-34,0); row.state:SetJustifyH("RIGHT")
            row.swatch=row:CreateTexture(nil,"ARTWORK"); row.swatch:SetTexture("Interface\\Buttons\\WHITE8X8"); row.swatch:SetSize(14,14); row.swatch:SetPoint("RIGHT",-12,0)
            row.label:SetPoint("RIGHT",row,"RIGHT",-200,0)
            if row.label.SetWordWrap then row.label:SetWordWrap(false) end
            row:SetScript("OnClick",function(owner) self:Edit(owner.index) end)
            FT:Tooltip(row,"Spell mark",function()
                local mark=self:List()[row.index]; if not mark then return "" end
                local where=#(self.byName[mark.spell] or {})
                return mark.spell..(mark.watch~=mark.spell and ("\nWatches: "..mark.watch) or "").."\n"..summary(mark)
                    ..(where==0 and "\n\nNot on your action bars right now." or "").."\n\nClick to change or remove it."
            end)
            self.rows[i]=row
        end
        row.index=i
        row:ClearAllPoints(); row:SetPoint("TOPLEFT",0,-(i-1)*34)
        row.icon:SetTexture(self:Icon(m))
        row.label:SetText(m.spell)
        row.state:SetText(summary(m))
        row.swatch:SetVertexColor(m.color[1],m.color[2],m.color[3])
        FT:SetSelected(row,m.on and s.enabled)
        row:SetAlpha(s.enabled and 1 or .6)
        row:Show()
    end
    self.list:SetHeight(math.max(1,#list*34))
    self.empty:SetShown(#list==0)
    self:UpdateStatus()
    if self.editor and self.editor:IsShown() then self:RefreshEditor() end
end
-- Spells you know that are not passive, for the lists.
function M:SpellChoices()
    local out={}
    for _,spell in ipairs(self:Learned()) do
        out[#out+1]={value=spell.name,label=spell.name,icon=spell.icon}
    end
    -- One row per name (ranks share it).
    local seen,list={},{}
    for _,o in ipairs(out) do if not seen[o.value] then seen[o.value]=true; list[#list+1]=o end end
    table.sort(list,function(a,b) return a.value<b.value end)
    return list
end
function M:SuggestChoices()
    local out={}
    for _,sug in ipairs(self.SUGGEST[self:Class()] or {}) do
        local known=self:Known(sug[1])
        if known then
            local have=false
            for _,m in ipairs(self:List()) do if m.watch==sug[1] and m.unit==sug[2] then have=true end end
            if not have then
                local tip=(sug[2]=="target" and "On your target: " or (sug[2]=="mainhand" or sug[2]=="offhand") and "On your weapon: " or "On you: ")..label(self.WHEN,sug[3])..(sug[3]=="refresh" and (", under "..sug[4].." s") or "").."."
                out[#out+1]={value=sug,label=sug[1],icon=known.icon,tooltip=tip}
            end
        end
    end
    if #out==0 then out[1]={value=false,label="Nothing to suggest",tooltip="Every suggestion for your class is added, or you don't know those spells yet."} end
    return out
end
function M:Open()
    if not self.frame then
        local frame=FT:Window("ForeverToolsSpellMarks","Spell marks",540,560); self.frame=frame
        self.rows={}
        FT:PageInfo(frame,"Spell marks","Your own marks on action bar buttons: a glow, border, corners or tint in your color while a buff or debuff is missing, running out, up, or while the spell is ready.\n\nIn a fight the game can hide buff and debuff times. Then your own casts count, for as long as the buff lasted last time.")
        self.toggle=FT:AccentButton(frame,"",492,34,"Ability_Rogue_SliceDice"); self.toggle:SetPoint("TOPLEFT",24,-62)
        self.toggle:SetScript("OnClick",function() local s=self:Settings(); s.enabled=not s.enabled; self:Apply(); if s.enabled then C_Timer.After(.3,function() self:MaybeOffer() end) end end)
        FT:Tooltip(self.toggle,"Spell marks","Marks on your action bar buttons. Each mark has its own settings below.")
        self.previewButton=FT:TopPreview(frame,self.toggle,{get=function() return self.preview==true end,set=function(on) self:SetPreview(on) end,
            tip="Every mark shows on its action bar buttons, so you can see how it looks.",noDrag=true})
        self.addButton=FT:QuietButton(frame,"Add a mark",240,32,"add"); self.addButton:SetPoint("TOPLEFT",24,-118)
        self.addButton.options=function() return self:SpellChoices() end
        self.addButton.onSelect=function(name) local i=self:Add(name); if i then self:Edit(i) end end
        self.addButton:SetScript("OnClick",function(b) b.menuWidth=260; FT:ShowChoices(b) end)
        FT:Tooltip(self.addButton,"Add a mark","Pick one of your spells. Its buttons get the mark.")
        self.suggestButton=FT:QuietButton(frame,"Suggestions",240,32,"INV_Misc_Note_01"); self.suggestButton:SetPoint("TOPLEFT",276,-118)
        self.suggestButton.options=function() return self:SuggestChoices() end
        self.suggestButton.onSelect=function(sug) if type(sug)=="table" then self:Add(sug[1],sug[2],sug[3],sug[4]) end end
        self.suggestButton:SetScript("OnClick",function(b) b.menuWidth=260; FT:ShowChoices(b) end)
        FT:Tooltip(self.suggestButton,"Suggestions","Common marks for your class, ready to use. Only spells you know are listed.")
        local box=CreateFrame("Frame",nil,frame); box:SetSize(492,300); box:SetPoint("TOPLEFT",24,-160); FT:Panel(box); self.box=box
        local scroll=CreateFrame("ScrollFrame",nil,box,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",8,-8); scroll:SetPoint("BOTTOMRIGHT",-28,28)
        self.list=CreateFrame("Frame",nil,scroll); self.list:SetSize(440,1); scroll:SetScrollChild(self.list)
        self.empty=FT:Label(box,"No marks yet. Add one, or pick a suggestion.",13); self.empty:SetPoint("CENTER")
        self.status=FT:Label(box,"",12); self.status:SetPoint("BOTTOMLEFT",10,8); self.status:SetTextColor(1,.6,.4)
        if FT.AutoHideScrollBar then FT:AutoHideScrollBar(scroll) end
        self.hideButton=FT:QuietButton(frame,"Hide while",492,32,"Spell_Magic_LesserInvisibilty"); self.hideButton:SetPoint("TOPLEFT",24,-472)
        FT:MakeMultiChoice(self.hideButton,self.HIDE,function(key) return self:Settings().hide[key]==true end,function(key)
            local s=self:Settings(); s.hide[key]=not s.hide[key]; self:Apply()
        end)
        FT:Tooltip(self.hideButton,"Hide while","No marks at all while one of these is true. Every mark follows this.")
        self.askButton=FT:QuietButton(frame,"",492,32,"INV_Misc_QuestionMark"); self.askButton:SetPoint("TOPLEFT",24,-512)
        self.askButton:SetScript("OnClick",function() local s=self:Settings(); s.ask=not s.ask; if s.ask then s.enabled=true end; self:Apply() end)
        FT:Tooltip(self.askButton,"Ask when I add a suggested spell","When you put one of your class's suggested spells on your bars (like Slice and Dice), ask once whether to mark it.")
        self.fadeButton=FT:QuietButton(frame,"",492,32,"Spell_Holy_MagicalSentry"); self.fadeButton:SetPoint("TOPLEFT",24,-552)
        self.fadeButton:SetScript("OnClick",function() local s=self:Settings(); s.fade=not s.fade; s.enabled=true; self:Apply() end)
        FT:Tooltip(self.fadeButton,"Fade in and out","Marks fade in when they come on and fade out when they go, instead of popping in and out.")
        self.ringButton=FT:QuietButton(frame,"",492,32,"Spell_Holy_BorrowedTime"); self.ringButton:SetPoint("TOPLEFT",24,-592)
        self.ringButton:SetScript("OnClick",function() local s=self:Settings(); s.timeRing=(s.timeRing==false); s.enabled=true; self:Apply() end)
        FT:Tooltip(self.ringButton,"Time left outline","\"Warn before it runs out\" marks show the whole time the buff is on: an outline in the mark's color that draws back from full to empty as the time runs down, orange then red in the warning seconds. Off: only the warning seconds show.")
        FT:Sections(frame,{{"Your marks",self.addButton},{"Settings",self.hideButton}})
        local need=FT.ContentHeight and FT:ContentHeight(frame)
        if need and need>frame:GetHeight() then frame:SetHeight(math.ceil(need)) end
        frame:HookScript("OnHide",function() if self.editor then self.editor:Hide() end end)
    end
    self:Refresh(); self.frame:Show()
end
-- One mark's settings, in a small window beside the page.
local function choice(button,list,get,set)
    FT:MakeChoice(button,list,get,set)
end
function M:Edit(index)
    if not self:List()[index] then return end
    self.editIndex=index
    if not self.editor then
        local f=FT:Window("ForeverToolsSpellMarkEdit","Spell mark",420,540); self.editor=f
        f.noSavePrompt=true
        if f.homeButton then f.homeButton:Hide() end
        local function mark() return self:List()[self.editIndex] end
        local function change(fn) local m=mark(); if not m then return end; fn(m); m.on=true; local s=self:Settings(); if not s.enabled then s.enabled=true end; self:Apply() end
        local y=-62
        local function row(text,icon,tipTitle,tip,w,x)
            local b=FT:QuietButton(f,text,w or 372,32,icon); b:SetPoint("TOPLEFT",x or 24,y)
            FT:Tooltip(b,tipTitle,tip)
            return b
        end
        f.on=row("","Ability_Rogue_SliceDice","This mark","Turn this mark on or off. It keeps its settings.")
        f.on:SetScript("OnClick",function() local m=mark(); if m then m.on=not m.on; if m.on then local s=self:Settings(); if not s.enabled then s.enabled=true end end; self:Apply() end end)
        y=y-44
        f.spell=row("Button","generic","Button","The spell whose action bar buttons get the mark.")
        f.spell.options=function() return self:SpellChoices() end
        f.spell.onSelect=function(name) change(function(m) local same=m.watch==m.spell; m.spell=name; local k=self:Known(name); m.id=k and k.value or nil; if same then m.watch=name end end) end
        f.spell:SetScript("OnClick",function(b) b.value=(mark() or {}).spell; b.menuWidth=260; FT:ShowChoices(b) end)
        y=y-40
        f.watch=row("Watch","generic","Watch","The buff or debuff the mark follows: the button's own spell, another of your spells, or any buff by name (a proc, a trinket).")
        f.watch.options=function()
            local out={{value="__type",label="Type a name...",tooltip="Any buff or debuff, by its name as the game shows it."}}
            for _,o in ipairs(self:SpellChoices()) do out[#out+1]=o end
            return out
        end
        f.watch.onSelect=function(v)
            if v=="__type" then FT:AskText("Buff or debuff to watch:",(mark() or {}).watch or "",function(text) if text~="" then change(function(m) m.watch=text end) end end,60)
            else change(function(m) m.watch=v end) end
        end
        f.watch:SetScript("OnClick",function(b) b.value=(mark() or {}).watch; b.menuWidth=260; FT:ShowChoices(b) end)
        y=y-40
        f.unit=row("On","INV_Misc_Head_Human_01","On","On you, or your own debuff on your target.")
        choice(f.unit,self.UNITS,function() return (mark() or {}).unit end,function(v) change(function(m) m.unit=v end) end)
        y=y-40
        f.when=row("When","INV_Misc_PocketWatch_01","When","When the mark shows.")
        choice(f.when,function() return self:WhenChoices() end,function() return (mark() or {}).when end,function(v) change(function(m) m.when=v end) end)
        y=y-40
        f.secs=row("Warn before it runs out","INV_Misc_PocketWatch_02","Warn before it runs out","How long before the buff runs out the mark starts to glow (amber). Picking a time also sets When to \"Not up or running out\".")
        choice(f.secs,self.SECS,function() return (mark() or {}).secs end,function(v) change(function(m) m.secs=v; m.when="refresh" end) end)
        -- Only "Not up or running out" uses a time: greyed out otherwise.
        if f.secs.SetMotionScriptsWhileDisabled then f.secs:SetMotionScriptsWhileDisabled(true) end
        y=y-40
        f.ring=row("","Spell_Holy_BorrowedTime","Time left outline","For this mark: show it the whole time the buff is on, as an outline that draws back to empty when it runs out. Picking it also sets When to \"Not up or running out\" and turns the setting on for all marks.")
        f.ring:SetScript("OnClick",function()
            change(function(m) local on=m.ring~=false and m.when=="refresh" and self:Settings().timeRing~=false; m.ring=not on; if m.ring then m.when="refresh"; self:Settings().timeRing=true end end)
        end)
        y=y-40
        f.show=row("Show","Ability_Warrior_DefensiveStance","Show","Always, only in a fight, or only while you target an enemy.")
        choice(f.show,self.SHOW,function() return (mark() or {}).show end,function(v) change(function(m) m.show=v end) end)
        y=y-44
        f.style=row("Look","skins","Look","How the mark looks on the button.")
        choice(f.style,self.STYLES,function() return (mark() or {}).style end,function(v) change(function(m) m.style=v end) end)
        y=y-40
        f.strength=row("Brightness","Spell_Holy_SearingLight","Brightness","How strong the color is: soft and see-through, or bright neon.")
        choice(f.strength,self.STRENGTH,function() return (mark() or {}).strength end,function(v) change(function(m) m.strength=v end) end)
        y=y-40
        f.color=row("Color","fonts","Color","The color while the spell is missing (running out is always amber). Click to change, right-click for the default red.",180)
        f.color.swatch=f.color:CreateTexture(nil,"ARTWORK"); f.color.swatch:SetTexture("Interface\\Buttons\\WHITE8X8"); f.color.swatch:SetSize(18,18); f.color.swatch:SetPoint("RIGHT",-10,0)
        f.color:RegisterForClicks("LeftButtonUp","RightButtonUp")
        f.color:SetScript("OnClick",function(_,mouse)
            local m=mark(); if not m then return end
            local function set(r,g,b) change(function(x) x.color[1],x.color[2],x.color[3]=r,g,b end) end
            if mouse=="RightButton" then set(unpack(DEFAULT_COLOR)); return end
            if not ColorPickerFrame then return end
            local old={m.color[1],m.color[2],m.color[3]}
            local function pick() local r,g,b=ColorPickerFrame:GetColorRGB(); local x=mark(); if x then x.color[1],x.color[2],x.color[3]=r,g,b end; FT:Coalesce("spellMarkColor",function() self:UpdateAll(); self:Refresh() end,.05) end
            local function cancel() set(old[1],old[2],old[3]) end
            if ColorPickerFrame.SetupColorPickerAndShow then FT:TrackColorPicker(); ColorPickerFrame:SetupColorPickerAndShow({r=old[1],g=old[2],b=old[3],hasOpacity=false,swatchFunc=pick,cancelFunc=cancel})
            else ColorPickerFrame:SetColorRGB(unpack(old)); ColorPickerFrame.func=pick; ColorPickerFrame.cancelFunc=cancel; ColorPickerFrame:Show() end
        end)
        f.pulse=row("","Spell_Holy_MagicalSentry","Pulse","Slowly fade the mark in and out.",180,216)
        f.pulse:SetScript("OnClick",function() change(function(m) m.pulse=not m.pulse end) end)
        y=y-44
        f.test=row("","Spell_Holy_MindVision","Test this mark","Acts as if you just cast it, so you see exactly when the mark shows: while it runs out and when it's gone (or on cooldown, then ready). Works in an inn too.",180)
        f.test:SetScript("OnClick",function() if self.testing then self:EndTest() else self:Test(self.editIndex) end end)
        f.remove=row("Delete this mark","delete","Delete this mark","Delete this mark. Its buttons go back to normal.",180,216)
        f.remove:SetScript("OnClick",function() local m=mark(); if not m then return end
            FT:Confirm("Remove the mark on "..m.spell.."?",function() self:Remove(self.editIndex); f:Hide() end) end)
        FT:Sections(f,{{"Spell",f.spell},{"When",f.unit},{"Look",f.style}})
        local need=FT.ContentHeight and FT:ContentHeight(f)
        if need and need>f:GetHeight() then f:SetHeight(math.ceil(need)) end
        f:HookScript("OnHide",function() self.previewIndex=nil; self:EndTest(); self:Apply() end)
    end
    self.previewIndex=index
    self:Apply()
    if FT.PlaceBeside then FT:PlaceBeside(self.editor) end
    self.editor:Show()
    self:RefreshEditor()
end
function M:RefreshEditor()
    local f=self.editor; if not f then return end
    local m=self:List()[self.editIndex]
    if not m then f:Hide(); return end
    f.titleText:SetText("Spell mark: "..m.spell); FT:FitText(f.titleText,330,14)
    f.on.label:SetText("This mark: "..(m.on and "On" or "Off")); FT:SetSelected(f.on,m.on)
    f.on.icon:SetTexture(self:Icon(m))
    f.spell.label:SetText("Button: "..m.spell)
    f.watch.label:SetText("Watch: "..m.watch)
    f.unit.label:SetText("On: "..label(self.UNITS,m.unit))
    f.when.label:SetText("When: "..label(self.WHEN,m.when))
    local secs=m.secs.." seconds"; for _,c in ipairs(self.SECS) do if c[1]==m.secs then secs=c[2] end end
    f.secs.label:SetText("Warn before it runs out: "..secs)
    f.secs:SetEnabled(not readyKind(m.when))
    f.show.label:SetText("Show: "..label(self.SHOW,m.show))
    f.style.label:SetText("Look: "..label(self.STYLES,m.style))
    f.strength.label:SetText("Brightness: "..label(self.STRENGTH,m.strength))
    f.color.swatch:SetVertexColor(m.color[1],m.color[2],m.color[3])
    f.pulse.label:SetText("Pulse: "..(m.pulse and "On" or "Off")); FT:SetSelected(f.pulse,m.pulse)
    local ringOn=m.ring~=false and m.when=="refresh" and self:Settings().timeRing~=false
    f.ring.label:SetText("Time left outline: "..(ringOn and "On" or "Off")); FT:SetSelected(f.ring,ringOn)
    f.test.label:SetText(self.testing and "Stop test" or "Test this mark")
    local aura=not readyKind(m.when)
    f.unit:SetAlpha(aura and 1 or .5); f.watch:SetAlpha(aura and 1 or .5)
    f.secs:SetAlpha(m.when=="refresh" and 1 or .75)
end
FT:RegisterModule("SpellMarks",M)
