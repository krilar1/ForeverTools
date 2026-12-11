local _,FT=...
-- Your buffs on group frames (Appearance > Buffs on group frames, off by
-- default): small icons of the buffs YOU cast on each player, inside a
-- corner of the raid-style party frames and the raid frames, with a time
-- swipe, like ElvUI. Only your own class buffs, so you see at a glance who still
-- needs Fortitude or a blessing from you.
-- The icons are a plain frame of our own laid over each unit frame: nothing
-- protected is moved or changed, so it works in a fight too. In a fight the
-- game hides what auras are; the icons still show (the game draws them),
-- only the numbers we can't read stay hidden.
local B={holders={},pageWidth=540}
local SIZES={small=14,medium=18,large=22}
local CORNERS={
    {"BOTTOMRIGHT","Bottom right, inside"},{"TOPRIGHT","Top right, inside"},
    {"BOTTOMLEFT","Bottom left, inside"},{"TOPLEFT","Top left, inside"},
}
B.SIZES,B.CORNERS=SIZES,CORNERS
local function secret(v) return issecretvalue and issecretvalue(v) end
function B:Settings()
    if type(FT.db.frameBuffs)~="table" then FT.db.frameBuffs={} end
    local s=FT.db.frameBuffs
    if type(s.enabled)~="boolean" then s.enabled=false end
    if type(s.party)~="boolean" then s.party=true end
    if type(s.raid)~="boolean" then s.raid=true end
    if not SIZES[s.size] then s.size="medium" end
    s.max=math.max(1,math.min(8,math.floor(tonumber(s.max) or 4)))
    local okCorner=false; for _,c in ipairs(CORNERS) do if c[1]==s.corner then okCorner=true end end
    if not okCorner then s.corner="BOTTOMRIGHT" end
    if type(s.swipe)~="boolean" then s.swipe=true end
    if type(s.numbers)~="boolean" then s.numbers=false end
    if type(s.hideGame)~="boolean" then s.hideGame=false end
    -- Nudge from the corner, in pixels (1.15).
    s.x=math.max(-40,math.min(40,math.floor(tonumber(s.x) or 0)))
    s.y=math.max(-40,math.min(40,math.floor(tonumber(s.y) or 0)))
    return s
end
local function unitOf(frame) local u=frame.displayedUnit or frame.unit; if type(u)=="string" and not secret(u) then return u end end
function B:Holder(frame,kind)
    local h=self.holders[frame]
    if h then return h end
    h=CreateFrame("Frame",nil,frame)
    h:SetAllPoints(frame)
    h:SetFrameLevel((frame:GetFrameLevel() or 1)+6)
    h.frame,h.kind,h.icons=frame,kind,{}
    self.holders[frame]=h
    return h
end
function B:Icon(h,i)
    local b=h.icons[i]
    if b then return b end
    b=CreateFrame("Frame",nil,h)
    b.tex=b:CreateTexture(nil,"ARTWORK"); b.tex:SetPoint("TOPLEFT",1,-1); b.tex:SetPoint("BOTTOMRIGHT",-1,1); b.tex:SetTexCoord(.08,.92,.08,.92)
    b.edge=b:CreateTexture(nil,"BACKGROUND"); b.edge:SetAllPoints(); b.edge:SetColorTexture(0,0,0,.85)
    b.cd=CreateFrame("Cooldown",nil,b,"CooldownFrameTemplate"); b.cd:SetAllPoints(b.tex); b.cd:SetReverse(true)
    if b.cd.SetDrawEdge then b.cd:SetDrawEdge(false) end
    b.count=b:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall"); b.count:SetPoint("BOTTOMRIGHT",2,-1)
    h.icons[i]=b
    return b
end
-- Lay out icon i in the chosen corner, growing toward the middle.
function B:Place(h,b,i,size,corner)
    b:SetSize(size,size); b:ClearAllPoints()
    local right=corner:find("RIGHT")~=nil; local top=corner:find("TOP")~=nil
    local s=self:Settings()
    local x=(right and -1 or 1)*(3+(i-1)*(size+1)); local y=top and -3 or 3
    b:SetPoint(corner,h,corner,x+s.x,y+s.y)
end
-- Only your class's buffs that you put on others (1.15: Lars, a paladin:
-- "only my blessings"). Not procs, food, mounts or short spell effects.
local CLASS_BUFFS={
    PALADIN={"Salvation"},
    PRIEST={"Power Word: Fortitude","Prayer of Fortitude","Divine Spirit","Prayer of Spirit","Shadow Protection","Prayer of Shadow Protection","Fear Ward"},
    MAGE={"Arcane Intellect","Arcane Brilliance","Dampen Magic","Amplify Magic"},
    DRUID={"Mark of the Wild","Gift of the Wild","Thorns"},
    WARLOCK={"Unending Breath","Detect Invisibility","Detect Greater Invisibility","Detect Lesser Invisibility"},
    WARRIOR={"Battle Shout","Commanding Shout"},
    SHAMAN={"Water Walking","Water Breathing"},
    HUNTER={"Trueshot Aura"},
}
B.CLASS_BUFFS=CLASS_BUFFS
local function myClass() local ok,_,c=pcall(UnitClass,"player"); if ok and not secret(c) then return c end end
function B:IsClassBuff(name)
    if type(name)~="string" or secret(name) then return false end
    local class=myClass()
    -- Every blessing, also the greater ones and new ones the game adds.
    if class=="PALADIN" and (name:find("^Blessing of ") or name:find("^Greater Blessing of ")) then return true end
    for _,n in ipairs(CLASS_BUFFS[class or ""] or {}) do if n==name then return true end end
    return false
end
-- Your class buffs on a unit: {icon,exp,dur}. In a fight the game hides
-- what auras are (the call comes back empty or unreadable): then the icons
-- seen before the fight stay, each until its own time runs out.
function B:Read(unit,h)
    local t=GetTime and GetTime() or 0
    local list,hidden={},false
    local ok,auras=false,nil
    if C_UnitAuras and C_UnitAuras.GetUnitAuras then ok,auras=pcall(C_UnitAuras.GetUnitAuras,unit,"HELPFUL|PLAYER") end
    if not ok or type(auras)~="table" then hidden=true
    else
        for _,aura in ipairs(auras) do
            local name=aura.name
            if secret(name) then hidden=true
            elseif self:IsClassBuff(name) then
                local dur,exp=aura.duration,aura.expirationTime
                if secret(dur) or type(dur)~="number" then dur=nil end
                if secret(exp) or type(exp)~="number" or exp==0 then exp=nil end
                local icon=aura.icon; if secret(icon) then icon=(C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(name)) or 134400 end
                list[#list+1]={name=name,icon=icon,exp=exp,dur=dur}
            end
        end
    end
    local okF,fight=pcall(UnitAffectingCombat,"player"); fight=okF and not secret(fight) and fight==true
    if not fight and InCombatLockdown and InCombatLockdown() then fight=true end
    -- Another player in this frame now: what was seen was someone else's.
    if h.lastUnit~=unit then h.last=nil; h.lastUnit=unit end
    if hidden or (fight and #list==0 and h.last and #h.last>0) then
        -- Keep what was seen, minus what has run out since.
        local kept={}
        for _,e in ipairs(h.last or {}) do if not e.exp or e.exp>t then kept[#kept+1]=e end end
        h.last=kept; self.frozen=true
        return kept
    end
    h.last=list
    return list
end
function B:Update(h)
    local s=self:Settings()
    local unit=unitOf(h.frame)
    local on=s.enabled and s[h.kind] and unit and h.frame:IsShown()
    local shown=0
    local size=SIZES[s.size] or 18
    if on and self.preview then
        local sample={"Interface\\Icons\\Spell_Holy_WordFortitude","Interface\\Icons\\Spell_Holy_FistOfJustice","Interface\\Icons\\Spell_Nature_Regeneration"}
        for i=1,math.min(s.max,#sample) do
            local b=self:Icon(h,i); self:Place(h,b,i,size,s.corner)
            b.tex:SetTexture(sample[i]); b.count:SetText(""); b.cd:Clear(); b:Show(); shown=i
        end
    elseif on then
        local list=self:Read(unit,h)
        local t=GetTime and GetTime() or 0
        for _,e in ipairs(list) do
            if shown>=s.max then break end
            shown=shown+1
            local b=self:Icon(h,shown); self:Place(h,b,shown,size,s.corner)
            if not pcall(b.tex.SetTexture,b.tex,e.icon) then b.tex:SetTexture(134400) end
            b.count:SetText("")
            b.cd:SetHideCountdownNumbers(not s.numbers)
            if s.swipe and e.exp and e.dur and e.dur>0 and e.exp>t then b.cd:SetCooldown(e.exp-e.dur,e.dur) else b.cd:Clear() end
            b:Show()
        end
    end
    for i=shown+1,#h.icons do h.icons[i]:Hide() end
    h:SetShown(shown>0)
    self:GameBuffs(h.frame,on and s.hideGame)
end
-- The game's own buff icons on that frame: see-through while ours show (only
-- their look; they keep working).
function B:GameBuffs(frame,hide)
    local list=frame.buffFrames
    if type(list)~="table" then return end
    for _,f in ipairs(list) do if f and f.SetAlpha then f:SetAlpha(hide and 0 or 1) end end
end
function B:Collect()
    for i=1,5 do local f=_G["CompactPartyFrameMember"..i]; if f then self:Holder(f,"party") end end
    for i=1,40 do local f=_G["CompactRaidFrame"..i]; if f then self:Holder(f,"raid") end end
    for g=1,8 do for m=1,5 do local f=_G["CompactRaidGroup"..g.."Member"..m]; if f then self:Holder(f,"raid") end end end
end
function B:UpdateAll() for _,h in pairs(self.holders) do self:Update(h) end end
function B:UpdateUnit(unit)
    for _,h in pairs(self.holders) do if unitOf(h.frame)==unit then self:Update(h) end end
end
function B:Apply()
    if not FT.dbReady then return end
    local s=self:Settings()
    if s.enabled then self:Collect() end
    self:UpdateAll()
    if s.hideGame and s.enabled and not self.hooked and hooksecurefunc and type(CompactUnitFrame_UpdateAuras)=="function" then
        self.hooked=true
        -- The game shows its icons again on every aura change: hide them again.
        hooksecurefunc("CompactUnitFrame_UpdateAuras",function(frame)
            local st=B:Settings()
            if st.enabled and st.hideGame and B.holders[frame] then B:GameBuffs(frame,true) end
        end)
    end
    self:SetEvents(s.enabled)
end
function B:SetEvents(on)
    if self.listening==on then return end
    self.listening=on
    -- While icons are kept through a fight, take off the ones whose time is up.
    if on and not self.ticker and C_Timer and C_Timer.NewTicker then
        self.ticker=C_Timer.NewTicker(1,function() if B.frozen and B.listening then B:UpdateAll() end end)
    end
    for _,e in ipairs({"UNIT_AURA","GROUP_ROSTER_UPDATE","PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED"}) do
        if on then self.events:RegisterEvent(e) else self.events:UnregisterEvent(e) end
    end
end
-- What's new "Show me": two sample party frames with your buffs in the
-- corner (the size and corner you picked). Works with the feature off.
function B:WhatsNewDemo(body,on)
    local d=self.newsDemo
    if not on then if d then d:Hide() end; return end
    local st=self:Settings()
    local size=SIZES[st.size] or 18
    if not d then
        d=CreateFrame("Frame",nil,body); d:SetSize(216,96); d.frames={}
        local people={{"Lasthing",{.96,.55,.73},.85},{"Mordak",{.78,.61,.43},.55}}
        local icons={"Interface\\Icons\\Spell_Holy_WordFortitude","Interface\\Icons\\Spell_Holy_FistOfJustice","Interface\\Icons\\Spell_Nature_Regeneration"}
        for i,who in ipairs(people) do
            local f=CreateFrame("Frame",nil,d); f:SetSize(150,44); f:SetPoint("TOPLEFT",0,-(i-1)*50)
            f.bg=f:CreateTexture(nil,"BACKGROUND"); f.bg:SetAllPoints(); f.bg:SetColorTexture(0,0,0,.8)
            f.hp=f:CreateTexture(nil,"BORDER"); f.hp:SetPoint("TOPLEFT",1,-1); f.hp:SetPoint("BOTTOMLEFT",1,1); f.hp:SetWidth(148*who[3])
            f.hp:SetColorTexture(who[2][1],who[2][2],who[2][3],.9)
            f.name=FT:Label(f,who[1],11); f.name:SetPoint("TOPLEFT",4,-4); f.name:SetTextColor(1,1,1)
            f.icons={}
            for k=1,3 do local t=f:CreateTexture(nil,"OVERLAY"); t:SetTexture(icons[k]); t:SetTexCoord(.07,.93,.07,.93); f.icons[k]=t end
            -- Only the first two have all your buffs: one is missing on the second.
            f.count=i==1 and 3 or 2
            d.frames[i]=f
        end
        self.newsDemo=d
    end
    for _,f in ipairs(d.frames) do
        for k,t in ipairs(f.icons) do
            t:ClearAllPoints(); t:SetSize(size,size)
            local corner=st.corner or "BOTTOMRIGHT"
            local right=corner:find("RIGHT")~=nil
            t:SetPoint(corner,f,corner,(right and -1 or 1)*(2+(k-1)*(size+1)),corner:find("TOP") and -2 or 2)
            t:SetShown(k<=math.min(f.count,st.max or 3))
        end
    end
    d:SetParent(body); d:ClearAllPoints(); d:SetPoint("TOPLEFT"); d:Show()
    return 216,96
end
function B:SetPreview(on)
    self.preview=on and true or nil
    self:Apply()
    if on then
        local s=self:Settings()
        if not next(self.holders) then FT:Toast("No raid-style group frames on screen. Join a group, or turn on raid-style party frames in Edit Mode.",5) end
    end
end
-- Settings page (Appearance > Buffs on group frames).
local function label(list,v) for _,c in ipairs(list) do if c[1]==v then return c[2] end end return "" end
function B:Refresh()
    local p=self.page; if not p then return end
    local s=self:Settings()
    p.toggle.label:SetText("Buffs on frames: "..(s.enabled and "On" or "Off")); FT:SetSelected(p.toggle,s.enabled)
    p.party.label:SetText("Party: "..(s.party and "On" or "Off")); FT:SetSelected(p.party,s.party)
    p.raid.label:SetText("Raid: "..(s.raid and "On" or "Off")); FT:SetSelected(p.raid,s.raid)
    p.size.label:SetText("Icon size: "..label(self.sizeList,s.size))
    p.max.label:SetText("Most icons: "..s.max)
    p.corner.label:SetText("Where: "..label(CORNERS,s.corner))
    p.swipe.label:SetText("Time swipe: "..(s.swipe and "On" or "Off")); FT:SetSelected(p.swipe,s.swipe)
    p.numbers.label:SetText("Time numbers: "..(s.numbers and "On" or "Off")); FT:SetSelected(p.numbers,s.numbers)
    p.hideGame.label:SetText("Hide game's buff icons: "..(s.hideGame and "On" or "Off")); FT:SetSelected(p.hideGame,s.hideGame)
    self.settingSlider=true; p.x:SetValue(s.x); p.y:SetValue(s.y); self.settingSlider=false
    p.xText:SetText("Move left or right: "..s.x); p.yText:SetText("Move down or up: "..s.y)
    p.preview.label:SetText("Preview: "..(self.preview and "On" or "Off")); FT:SetSelected(p.preview,self.preview==true)
    for _,b in ipairs(p.rows) do b:SetAlpha(s.enabled and 1 or .5) end
end
B.sizeList={{"small","Small"},{"medium","Medium"},{"large","Large"}}
function B:Open()
    if not self.frame then
        local frame=FT:Window("ForeverToolsFrameBuffs","Buffs on group frames",540,520); self.frame=frame
        local p={rows={}}; self.page=p
        FT:PageInfo(frame,"Buffs on group frames","Small icons of your class buffs (blessings, Fortitude, Arcane Intellect...) that you put on each player, on the party and raid frames (raid-style frames), with a time swipe. You see at a glance who still needs one from you. In a fight they stay until their time runs out.")
        local hint=FT:Label(frame,"Your class buffs on each player's party and raid frame.",12); hint:SetPoint("TOPLEFT",24,-66); hint:SetWidth(492); hint:SetTextColor(.66,.59,.48)
        -- Changing any option here also turns the feature on.
        local function apply() self:Settings().enabled=true; self:Apply(); self:Refresh() end
        p.toggle=FT:AccentButton(frame,"",240,34,"Spell_Holy_PrayerOfFortitude"); p.toggle:SetPoint("TOPLEFT",24,-94)
        p.toggle:SetScript("OnClick",function() local s=self:Settings(); s.enabled=not s.enabled; self:Apply(); self:Refresh() end)
        FT:Tooltip(p.toggle,"Your buffs on group frames","Icons of your class buffs that you put on each player (a paladin's blessings, a priest's Fortitude), on the raid-style party frames and the raid frames.")
        local function row(x,y,w,icon,title,tip)
            local b=FT:QuietButton(frame,"",w,32,icon); b:SetPoint("TOPLEFT",x,y); FT:Tooltip(b,title,tip); p.rows[#p.rows+1]=b; return b
        end
        local h1=FT:Label(frame,"Show on",15,true); h1:SetPoint("TOPLEFT",24,-146); FT:SectionHeading(h1,"INV_Misc_Head_Human_01",300)
        p.party=row(24,-174,240,"Spell_Holy_PrayerOfFortitude","Party frames","The raid-style party frames (Edit Mode > Party frames > Use raid-style frames).")
        p.party:SetScript("OnClick",function() local s=self:Settings(); s.party=not s.party; apply() end)
        p.raid=row(276,-174,240,"Spell_Holy_PrayerOfSpirit","Raid frames","The raid frames.")
        p.raid:SetScript("OnClick",function() local s=self:Settings(); s.raid=not s.raid; apply() end)
        local h2=FT:Label(frame,"Look",15,true); h2:SetPoint("TOPLEFT",24,-226); FT:SectionHeading(h2,"Spell_Holy_MagicalSentry",300)
        p.size=row(24,-254,240,"Spell_Holy_MagicalSentry","Icon size","Small (14), Medium (18) or Large (22).")
        FT:MakeChoice(p.size,self.sizeList,function() return self:Settings().size end,function(v) self:Settings().size=v; apply() end)
        p.max=row(276,-254,240,"INV_Misc_Note_01","Most icons","How many of your buffs show on one frame at most.")
        local maxList={}; for n=1,8 do maxList[n]={n,n..(n==1 and " icon" or " icons")} end
        FT:MakeChoice(p.max,maxList,function() return self:Settings().max end,function(v) self:Settings().max=v; apply() end)
        p.corner=row(24,-294,240,"Ability_Rogue_Sprint","Where","Which corner of the frame the icons sit in. They grow toward the middle.")
        FT:MakeChoice(p.corner,CORNERS,function() return self:Settings().corner end,function(v) self:Settings().corner=v; apply() end)
        p.swipe=row(276,-294,240,"INV_Misc_PocketWatch_01","Time swipe","A dark swipe over the icon as the buff runs down.")
        p.swipe:SetScript("OnClick",function() local s=self:Settings(); s.swipe=not s.swipe; apply() end)
        p.numbers=row(24,-334,240,"INV_Misc_PocketWatch_02","Time numbers","The time left as numbers on the icon (with Time swipe on).")
        p.numbers:SetScript("OnClick",function() local s=self:Settings(); s.numbers=not s.numbers; apply() end)
        p.hideGame=row(276,-334,240,"INV_Misc_Eye_01","Hide the game's buff icons","Hides the game's own buff icons on these frames while yours show, so the corner isn't crowded. Only their look: the game keeps them.")
        p.hideGame:SetScript("OnClick",function() local s=self:Settings(); s.hideGame=not s.hideGame; apply() end)
        -- Move from the corner: left/right and down/up, in pixels.
        local function slider(key,x,title,tip)
            local text=FT:Label(frame,"",13); text:SetPoint("TOPLEFT",x,-374)
            local c=CreateFrame("Slider",nil,frame,"OptionsSliderTemplate"); c:SetSize(232,18); c:SetPoint("TOPLEFT",x+4,-396)
            c:SetMinMaxValues(-40,40); c:SetValueStep(1); c:SetObeyStepOnDrag(true)
            local lo=c.Low or (c.GetName and c:GetName() and _G[c:GetName().."Low"]); local hi=c.High or (c.GetName and c:GetName() and _G[c:GetName().."High"])
            if lo and lo.SetText then lo:SetText("-40") end; if hi and hi.SetText then hi:SetText("40") end
            c:SetScript("OnValueChanged",function(_,v)
                if self.settingSlider then return end
                self:Settings()[key]=math.floor(v+.5); self:Settings().enabled=true; text:SetText(title..": "..self:Settings()[key])
                FT:Coalesce("frameBuffsMove",function() self:UpdateAll() end,.05)
            end)
            c:SetScript("OnMouseUp",function(_,button) if button=="RightButton" then self:Settings()[key]=0; self:Refresh(); self:UpdateAll() end end)
            FT:Tooltip(c,title,tip.." Right-click: back to 0.")
            p.rows[#p.rows+1]=c
            return text,c
        end
        p.xText,p.x=slider("x",24,"Move left or right","Moves the icons from their corner: minus is left, plus is right.")
        p.yText,p.y=slider("y",276,"Move down or up","Moves the icons from their corner: minus is down, plus is up.")
        -- Preview sits at the top, beside the switch, like on every page.
        p.preview=row(276,-95,240,"Spell_Holy_MindVision","Preview","Sample icons on every group frame on screen, to see the size and corner.")
        p.preview:SetScript("OnClick",function() if not self.preview then self:Settings().enabled=true end; self:SetPreview(not self.preview); self:Refresh() end)
        frame:HookScript("OnHide",function() if self.preview then self:SetPreview(false) end end)
    end
    self:Refresh(); self.frame:Show()
end
FT:RegisterModule("FrameBuffs",B)
B.due={}
function B.Flush() for unit in pairs(B.due) do B.due[unit]=nil; B:UpdateUnit(unit) end end
B.events=CreateFrame("Frame")
B.events:RegisterEvent("PLAYER_LOGIN")
B.events:SetScript("OnEvent",function(_,event,unit)
    if not FT.dbReady then return end
    if event=="UNIT_AURA" then
        if type(unit)=="string" and not secret(unit) and (unit=="player" or unit:sub(1,4)=="raid" or unit:sub(1,5)=="party") and not B.due[unit] then
            B.due[unit]=true; FT:Coalesce("frameBuffs",B.Flush,.1)
        end
    elseif event=="PLAYER_REGEN_ENABLED" then B.frozen=nil; C_Timer.After(.5,function() B:UpdateAll() end)
    elseif event=="PLAYER_LOGIN" then B:Apply()
    else C_Timer.After(.3,function() B:Apply() end) end
end)
