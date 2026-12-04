local _,FT=...
-- Sap tracker (rogues; PvP > Sap tracker; off by default; 1.12.1). A small
-- card while your Sap holds someone: who (class colored), seconds left and a
-- thin bar. With Quick Getaway (Subtlety) you can keep two players sapped:
-- the card lists both. A Sap that breaks early shows "Broke!" for 2 seconds.
--   * The time comes from the Sap on the player itself: nothing hard-coded.
--   * Addons get no combat log in WoW: Forever, so a Sap is seen on players
--     the game lets us look at: your target, focus, mouseover and enemy
--     nameplates. Someone out of sight keeps counting down to the known end;
--     breaking is only noticed while they are in sight.
--   * Costs nothing until it is on, and only rogues see it. While a Sap
--     runs the card counts down five times a second.
--   * Lives in the Alert stack by default (On-screen info > Alert stack).
local T={saps={},order={},dismissed={}}
local SAP_IDS={[6770]=true,[2070]=true,[11297]=true}
local BROKE_HOLD=2
local END_HOLD=2
local ROWS=3
local function now() return GetTime and GetTime() or 0 end
local function plain(v) return v~=nil and not (issecretvalue and issecretvalue(v)) end
local function rogue() local _,c=UnitClass("player"); return c=="ROGUE" end
function T:Settings()
    if type(FT.db.sapTracker)~="table" then FT.db.sapTracker={} end
    local s=FT.db.sapTracker
    if type(s.enabled)~="boolean" then s.enabled=false end
    if type(s.sound)~="boolean" then s.sound=false end
    s.size=math.max(.6,math.min(2,tonumber(s.size) or 1))
    -- Put a target marker on whom you Sap (off by default): the first Sap
    -- gets mark1, a second one at the same time mark2 (1 Star .. 8 Skull).
    if type(s.autoMark)~="boolean" then s.autoMark=false end
    s.mark1=math.floor(tonumber(s.mark1) or 5); if s.mark1<1 or s.mark1>8 then s.mark1=5 end
    s.mark2=math.floor(tonumber(s.mark2) or 1); if s.mark2<1 or s.mark2>8 then s.mark2=1 end
    if type(s.x)~="number" or type(s.y)~="number" then s.x,s.y=nil,nil end
    return s
end
function T:Active() return rogue() and self:Settings().enabled end
local MARK_NAMES={"Star","Circle","Diamond","Triangle","Moon","Square","Cross","Skull"}
function T:MarkIcon(i,size) return "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_"..i..":"..(size or 14).."|t" end
function T:MarkName(i) return _G["RAID_TARGET_"..i] or MARK_NAMES[i] or "?" end
-- Your Sap just landed on your target: give it a marker if it has none.
-- (In a raid only the leader and assistants can mark; then nothing happens.)
function T:AutoMark(guid)
    local s=self:Settings()
    if not s.autoMark or not SetRaidTarget then return end
    local ok,cur=pcall(GetRaidTargetIndex,"target")
    if ok and plain(cur) and cur then return end
    local t=now(); local others=0
    for _,e in ipairs(self.order) do if e.guid~=guid and not e.broke and e.ends and e.ends>t then others=others+1 end end
    pcall(SetRaidTarget,"target",others==0 and s.mark1 or s.mark2)
end
-- Sap's name in the game's language (for auras without a usable spell ID).
function T:SapName()
    if self.sapName then return self.sapName end
    local info=C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo("Sap")
    if info and plain(info.spellID) then SAP_IDS[info.spellID]=true end
    for id in pairs(SAP_IDS) do
        local name=(C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)) or (GetSpellInfo and GetSpellInfo(id))
        if plain(name) and name~="" then self.sapName=name; return name end
    end
    return "Sap"
end
local function isSap(aura,name)
    if not aura then return false end
    local id=aura.spellId
    if plain(id) and SAP_IDS[id] then return true end
    return plain(aura.name) and aura.name==name
end
-- How long your Sap lasts, from its tooltip text ("... for up to 45 sec.").
-- Used when the game hides the aura's own times.
function T:SapLength(spellID)
    local ids={}
    if spellID then ids[1]=spellID end
    -- Highest rank first (Sap lasts 25, 35 or 45 s by rank).
    local known={} for id in pairs(SAP_IDS) do known[#known+1]=id end
    table.sort(known,function(a,b) return a>b end)
    for _,id in ipairs(known) do ids[#ids+1]=id end
    for _,id in ipairs(ids) do
        if not IsPlayerSpell or IsPlayerSpell(id) or id==spellID then
            local text=(C_Spell and C_Spell.GetSpellDescription and C_Spell.GetSpellDescription(id)) or (GetSpellDescription and GetSpellDescription(id))
            if plain(text) and type(text)=="string" then
                local n=tonumber(text:match("(%d+%.?%d*)%s*sec")) or (tonumber(text:match("(%d+)%s*min")) and tonumber(text:match("(%d+)%s*min"))*60)
                if n and n>0 then return n end
            end
        end
    end
end
-- Your Sap on this unit, if any: the aura's data.
function T:FindSap(unit)
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return end
    local name=self:SapName()
    for i=1,40 do
        local ok,aura=pcall(C_UnitAuras.GetAuraDataByIndex,unit,i,"HARMFUL|PLAYER")
        if not ok or not aura then return end
        if isSap(aura,name) then return aura end
    end
end
local function fullName(unit)
    local ok,name,surname=pcall(UnitName,unit)
    if not ok or not plain(name) then return nil end
    if plain(surname) and type(surname)=="string" and surname~="" then return name.." "..surname end
    return name
end
-- Is this aura (by its number) still on the unit? Works when the game
-- hides the aura's details in a fight: only whether it is there is read.
function T:HasAura(unit,aid)
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID) then return nil end
    local ok,a=pcall(C_UnitAuras.GetAuraDataByAuraInstanceID,unit,aid)
    if not ok then return nil end
    return a~=nil
end
local function sameUnit(a,b)
    if not a or not b then return false end
    if a==b then return true end
    local ok,same=pcall(UnitIsUnit,a,b)
    return ok and plain(same) and same==true
end
-- The Sap is gone: early means it broke, else it ran out and leaves now.
-- A time the game hid (worked out from the tooltip) gets 5 s of leeway.
function T:Ended(e)
    if e.broke then return end
    local t=now()
    if e.ends and t<e.ends-(e.estimated and 5 or .5) then
        e.broke=t
        if self:Settings().sound and PlaySound and SOUNDKIT then pcall(PlaySound,SOUNDKIT.RAID_WARNING or 8959,"Master") end
    else e.ends=t-.01 end
    self:Update()
end
-- In a fight the game hides who a player is: find the Sap by its
-- nameplate instead and check that its aura is still there.
function T:ScanHidden(unit)
    for _,e in ipairs(self.order) do
        if not e.broke and e.aid and sameUnit(unit,e.plate) then
            if self:HasAura(unit,e.aid)==false then self:Ended(e) end
        end
    end
end
-- The game says auras left this unit: one of them may be a Sap.
function T:Removed(unit,info)
    if #self.order==0 or type(info)~="table" or type(info.removedAuraInstanceIDs)~="table" then return end
    local ok,guid=pcall(UnitGUID,unit)
    local known=ok and plain(guid) and guid or nil
    for _,id in ipairs(info.removedAuraInstanceIDs) do
        if plain(id) then
            for _,e in ipairs(self.order) do
                if e.aid==id and not e.broke and (known==e.guid or (not known and (sameUnit(unit,e.plate) or e.plate==nil))) then self:Ended(e) end
            end
        end
    end
end
-- Look at one unit: start, refresh or end its Sap.
function T:Scan(unit)
    if not self:Active() then return end
    local ok,guid=pcall(UnitGUID,unit)
    if not ok or not plain(guid) or not guid then if #self.order>0 then self:ScanHidden(unit) end return end
    local aura=self:FindSap(unit)
    local e=self.saps[guid]
    local t=now()
    -- Details hidden (a fight), but the Sap's aura is still on them.
    if not aura and e and not e.broke and e.aid and self:HasAura(unit,e.aid) then
        if type(unit)=="string" and unit:find("^nameplate") then e.plate=unit end
        return
    end
    if aura and self.dismissed[guid] then
        -- You clicked it away: only a new Sap on them brings it back.
        local fresh=self.castAt and t-self.castAt<1.5 and self.castGUID==guid
        if not fresh then return end
        self.dismissed[guid]=nil
    elseif not aura then self.dismissed[guid]=nil end
    if aura then
        if not e then
            e={guid=guid,started=t}; self.saps[guid]=e; self.order[#self.order+1]=e
        end
        e.name=fullName(unit) or e.name or "?"
        if plain(aura.auraInstanceID) then e.aid=aura.auraInstanceID end
        if type(unit)=="string" and unit:find("^nameplate") then e.plate=unit end
        local okm,mark=pcall(GetRaidTargetIndex,unit)
        if okm and (mark==nil or plain(mark)) then e.mark=mark end
        local okc,_,class=pcall(UnitClass,unit); if okc and plain(class) then e.class=class end
        local exp,dur=aura.expirationTime,aura.duration
        -- Just cast on this one (a new Sap or a re-Sap): it starts then.
        local fresh=self.castAt and t-self.castAt<1.5 and self.castGUID==guid
        if fresh then self.castAt=nil; e.started=self.castTime; e.ends=nil; self.dismissed[guid]=nil end
        if plain(exp) and type(exp)=="number" and exp>0 and exp<math.huge then e.ends=exp; e.estimated=nil end
        if plain(dur) and type(dur)=="number" and dur>0 then e.duration=dur; self.lastDuration=dur end
        if not e.ends then
            -- The game hides the times: from when you cast it and how long
            -- your Sap lasts (its tooltip), else when it was first seen.
            local length=e.duration or self:SapLength() or self.lastDuration or 45
            e.duration=length; e.ends=e.started+length; e.estimated=true
        end
        e.duration=e.duration or (e.ends-e.started)
        e.broke=nil; e.gone=nil
        self:Update()
    elseif e and not e.broke then
        -- In sight and the Sap is gone: broke early, or ran out.
        self:Ended(e)
    end
end
-- A sapped player can't move: when their nameplate goes and they aren't
-- your target or focus either, the Sap is over (it broke and they left, or
-- they zoned out). The row says "Gone" for a moment, without a sound.
function T:PlateGone(unit)
    for _,e in ipairs(self.order) do
        if e.plate==unit and not e.broke then
            e.plate=nil
            C_Timer.After(.3,function()
                if e.broke or not self.saps[e.guid] then return end
                for _,u in ipairs({"target","focus","mouseover"}) do
                    local ok,g=pcall(UnitGUID,u); if ok and plain(g) and g==e.guid then return end
                end
                e.broke=now(); e.gone=true; self:Update()
            end)
        end
    end
end
function T:ScanAll()
    for _,unit in ipairs({"target","focus","mouseover"}) do if UnitExists(unit) then self:Scan(unit) end end
    if C_NamePlate and C_NamePlate.GetNamePlates then
        local ok,list=pcall(C_NamePlate.GetNamePlates)
        if ok and type(list)=="table" then
            for _,plate in ipairs(list) do
                local unit=plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
                if type(unit)=="string" then self:Scan(unit) end
            end
        end
    end
end
-- Saps that ended or broke a while ago leave.
function T:Prune()
    local t=now()
    for i=#self.order,1,-1 do
        local e=self.order[i]
        local gone=(e.broke and t-e.broke>BROKE_HOLD) or (not e.broke and e.ends and t>e.ends)
        if gone then table.remove(self.order,i); self.saps[e.guid]=nil end
    end
end
-- The card -----------------------------------------------------------------
local ICON="Interface\\Icons\\Ability_Sap"
local WIDTH=170
function T:Card()
    if self.card then return self.card end
    local f=CreateFrame("Frame","ForeverToolsSapTracker",UIParent)
    self.card=f
    f:SetFrameStrata("HIGH"); f:SetClampedToScreen(true); f:SetSize(WIDTH,40)
    f.ftNaturalWidth=WIDTH
    FT:Panel(f); FT:Paint(f,{.05,.035,.02,.9},{.54,.38,.72,.95})
    f.icon=f:CreateTexture(nil,"ARTWORK"); f.icon:SetSize(26,26); f.icon:SetPoint("TOPLEFT",6,-6)
    f.icon:SetTexture(ICON); f.icon:SetTexCoord(.07,.93,.07,.93)
    if FT.RoundIcon then FT:RoundIcon(f.icon) end
    f.title=FT:Label(f,"Sapped",13,true); f.title:SetPoint("TOPLEFT",f.icon,"TOPRIGHT",7,1); f.title:SetJustifyH("LEFT")
    f.title:SetTextColor(.79,.65,.94); f.title:SetShadowColor(0,0,0,1); f.title:SetShadowOffset(1,-1)
    f.rows={}
    for i=1,ROWS do
        local r={}
        r.name=FT:Label(f,"",11); r.name:SetJustifyH("LEFT"); r.name:SetShadowColor(0,0,0,1); r.name:SetShadowOffset(1,-1)
        if r.name.SetWordWrap then r.name:SetWordWrap(false) end
        r.time=FT:Label(f,"",11); r.time:SetJustifyH("RIGHT"); r.time:SetShadowColor(0,0,0,1); r.time:SetShadowOffset(1,-1)
        r.mark=f:CreateTexture(nil,"OVERLAY"); r.mark:SetSize(12,12)
        r.back=f:CreateTexture(nil,"ARTWORK"); r.back:SetColorTexture(0,0,0,.55); r.back:SetHeight(3)
        r.bar=f:CreateTexture(nil,"OVERLAY"); r.bar:SetHeight(3)
        f.rows[i]=r
    end
    f:SetMovable(true); f:RegisterForDrag("LeftButton"); self:Clickable()
    -- Left- or right-click closes the card (not while moving or previewing).
    f:SetScript("OnMouseUp",function(_,button)
        if f.ftDragged then f.ftDragged=nil; return end
        if self.preview or self.moving then return end
        if button=="LeftButton" or button=="RightButton" then self:Dismiss() end
    end)
    f:SetScript("OnDragStart",function() f.ftDragged=true; if FT.AlertStack and FT.AlertStack:DragStart("sap") then return end; if self.moving and not self:InStack() and not InCombatLockdown() then f:StartMoving() end end)
    f:SetScript("OnDragStop",function()
        if FT.AlertStack and FT.AlertStack:DragStop("sap") then return end
        f:StopMovingOrSizing()
        local x,y=f:GetCenter(); local s=self:Settings()
        if x and y then local scale=f:GetScale(); s.x,s.y=x*scale,y*scale end
        self:Position()
    end)
    local elapsed=0
    f:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt; if elapsed<.2 then return end; elapsed=0; self:Update() end)
    f:Hide()
    return f
end
-- Clicks land on the card (no settings page on right-click: that closes it).
function T:Clickable()
    local f=self.card; if not f then return end
    FT:LockedMouse(f,true)
    if not InCombatLockdown() and f.SetPassThroughButtons then pcall(f.SetPassThroughButtons,f) end
end
-- Clicked away: these Saps leave now; a new Sap shows again.
function T:Dismiss()
    for i=#self.order,1,-1 do local e=self.order[i]; self.dismissed[e.guid]=true; self.saps[e.guid]=nil; self.order[i]=nil end
    if self.card then self.hideAt=nil; self.card:Hide() end
end
function T:InStack() return FT.AlertStack and FT.AlertStack:Holds("sap") or false end
function T:Position()
    local f=self:Card(); local s=self:Settings()
    if FT.AlertStack then
        if FT.AlertStack:Place("sap",f) then return end
        FT.AlertStack:Release(f)
    end
    f:SetScale(s.size); f:ClearAllPoints()
    if s.x and s.y then f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",s.x/s.size,s.y/s.size)
    else f:SetPoint("CENTER",UIParent,"CENTER",0,110) end
end
function T:ResetPosition() local s=self:Settings(); s.x,s.y=nil,nil; self:Position() end
local function classColored(name,class)
    local c=class and (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS or {})[class]
    if c and c.r then return string.format("|cff%02x%02x%02x%s|r",c.r*255,c.g*255,c.b*255,name) end
    return name
end
-- Draw the card from a list of {name,class,ends,duration,broke}.
function T:Draw(list)
    local f=self:Card()
    local t=now()
    local n=math.min(#list,ROWS)
    f.title:SetText(n>1 and ("Sapped "..n) or "Sapped")
    local width=f.ftNaturalWidth or WIDTH
    if f:GetParent()~=UIParent and f:GetWidth() then width=math.max(width,f:GetWidth()) end
    local left,right=39,10
    for i=1,ROWS do
        local r=f.rows[i]; local e=list[i]
        local show=i<=n
        for _,part in ipairs({r.name,r.time,r.back,r.bar}) do part:SetShown(show) end
        r.mark:SetShown(show and e.mark~=nil)
        if show then
            local top=-21-(i-1)*17
            -- Their target marker in front of the name.
            local pad=0
            if e.mark then
                r.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_"..e.mark)
                r.mark:ClearAllPoints(); r.mark:SetPoint("TOPLEFT",left,top+1); pad=15
            end
            r.name:ClearAllPoints(); r.name:SetPoint("TOPLEFT",left+pad,top); r.name:SetWidth(width-left-right-34-pad)
            r.time:ClearAllPoints(); r.time:SetPoint("TOPRIGHT",-right,top)
            r.back:ClearAllPoints(); r.back:SetPoint("TOPLEFT",left,top-13); r.back:SetPoint("TOPRIGHT",-right,top-13)
            r.name:SetText(classColored(e.name or "?",e.class))
            local share,color,label
            if e.broke then share,color,label=1,{1,.29,.23},e.gone and "Gone" or "Broke!"
            else
                local left_=math.max(0,(e.ends or t)-t)
                share=e.duration and e.duration>0 and math.min(1,left_/e.duration) or 0
                color=left_<10 and {.88,.69,.25} or {.65,.48,.86}
                label=math.ceil(left_).."s"
            end
            r.time:SetText(label); r.time:SetTextColor(e.broke and 1 or .88,e.broke and .29 or .83,e.broke and .23 or .74)
            r.bar:ClearAllPoints(); r.bar:SetPoint("TOPLEFT",r.back,"TOPLEFT")
            r.bar:SetWidth(math.max(1,(width-left-right)*share)); r.bar:SetColorTexture(color[1],color[2],color[3],1)
        end
    end
    f:SetHeight(26+n*17)
    local anyBroke=false; for i=1,n do if list[i].broke then anyBroke=true end end
    FT:Paint(f,{.05,.035,.02,.9},anyBroke and {1,.29,.23,.95} or {.54,.38,.72,.95})
end
function T:Update()
    if self.preview then return end
    self:Prune()
    local f=self:Card()
    if #self.order==0 then
        if f:IsShown() and not self.hideAt then self.hideAt=now()+END_HOLD end
        if self.hideAt and now()>=self.hideAt then self.hideAt=nil; FT:FadeOut(f,.5) end
        return
    end
    self.hideAt=nil
    FT:Unfade(f)
    self:Draw(self.order)
    if not f:IsShown() then self:Position(); f:Show() end
end
-- Preview: two Saps, one about to end (the card can be dragged meanwhile).
local SAMPLE={{name="Valeria",class="PALADIN",duration=60,mark=5},{name="Thorgrim",class="WARRIOR",duration=60,mark=1}}
function T:SetPreview(on)
    if FT.AlertStack and FT.AlertStack:Grouped("sap",on,function(v) self:ShowPreview(v) end) then self:Refresh(); return end
    self:ShowPreview(on)
end
function T:ShowPreview(on)
    self.preview=on and true or nil
    self.moving=self.preview
    local f=self:Card()
    if self.moving then FT:LockedMouse(f,false) else self:Clickable() end
    if on then
        local t=now(); SAMPLE[1].ends=t+38; SAMPLE[2].ends=t+9
        self:Position(); self:Draw(SAMPLE); f:Show()
    else f:Hide(); self:Update() end
    self:Refresh()
end
function T:SetMoving(on) self:SetPreview(on) end
-- Events: only while it is on, and only for rogues.
function T:Apply()
    local on=self:Active()
    local ev=self.events
    for _,event in ipairs({"UNIT_AURA","NAME_PLATE_UNIT_ADDED","PLAYER_TARGET_CHANGED","PLAYER_FOCUS_CHANGED","UPDATE_MOUSEOVER_UNIT","UNIT_SPELLCAST_SUCCEEDED","RAID_TARGET_UPDATE","NAME_PLATE_UNIT_REMOVED"}) do
        if on then pcall(ev.RegisterEvent,ev,event) else pcall(ev.UnregisterEvent,ev,event) end
    end
    if not on then for k in pairs(self.saps) do self.saps[k]=nil end; for i=#self.order,1,-1 do self.order[i]=nil end; if self.card and not self.preview then self.card:Hide() end end
    if self.card then self:Position() end
    self:Refresh()
end
-- Settings page (PvP > Sap tracker) ----------------------------------------
function T:Refresh()
    if not self.frame then return end
    local s=self:Settings()
    self.toggle.label:SetText("Sap tracker: "..(s.enabled and "On" or "Off")); FT:SetSelected(self.toggle,s.enabled)
    self.soundButton.label:SetText("Sound when a Sap breaks: "..(s.sound and "On" or "Off")); FT:SetSelected(self.soundButton,s.sound)
    self.markButton.label:SetText("Mark whom you Sap: "..(s.autoMark and "On" or "Off")); FT:SetSelected(self.markButton,s.autoMark)
    self.mark1Button.label:SetText("First: "..self:MarkIcon(s.mark1).." "..self:MarkName(s.mark1))
    self.mark2Button.label:SetText("Second: "..self:MarkIcon(s.mark2).." "..self:MarkName(s.mark2))
    self.mark1Button:SetAlpha(s.autoMark and 1 or .5); self.mark2Button:SetAlpha(s.autoMark and 1 or .5)
    local inStack=self:InStack()
    self.stackButton.label:SetText("In the alert stack: "..(inStack and "On" or "Off")); FT:SetSelected(self.stackButton,inStack)
    self.sizeLabel:SetText(string.format("Size: %d%%",math.floor(s.size*100+.5)))
    self.settingSize=true; self.sizeSlider:SetValue(s.size); self.settingSize=false
    self.sizeSlider:SetAlpha(inStack and .5 or 1); self.resetButton:SetAlpha(inStack and .5 or 1)
    for _,b in ipairs(self.subs) do b:SetAlpha(s.enabled and 1 or .5) end
    FT:RefreshPreview(self.frame)
end
-- Any setting on the page also turns the tracker on.
function T:Change(fn) local s=self:Settings(); fn(s); if not s.enabled then s.enabled=true end; self:Apply() end
function T:Open()
    if not self.frame then
        local frame=FT:Window("ForeverToolsSapTrackerPage","Sap tracker",540,470); self.frame=frame
        FT:PageInfo(frame,"Sap tracker","A small card while your Sap holds someone: who, seconds left and a bar. With Quick Getaway you can keep two sapped; both are listed. A Sap that breaks early shows \"Broke!\".\n\nThe game shows Saps only on players you can see (target, focus, mouseover, nameplates): keep enemy nameplates on (V). Someone out of sight keeps counting down.\n\nLeft- or right-click the card to close it.")
        self.toggle=FT:AccentButton(frame,"",492,34,"Ability_Sap"); self.toggle:SetPoint("TOPLEFT",24,-62)
        self.toggle:SetScript("OnClick",function() local s=self:Settings(); s.enabled=not s.enabled; self:Apply() end)
        FT:Tooltip(self.toggle,"Sap tracker","Show who your Sap holds and for how long.")
        self.previewButton=FT:TopPreview(frame,self.toggle,{get=function() return self.preview==true end,set=function(on) self:SetPreview(on) end})
        local y=-118
        local function row(label,icon,tipTitle,tip)
            local b=FT:QuietButton(frame,label,492,32,icon); b:SetPoint("TOPLEFT",24,y); y=y-40
            FT:Tooltip(b,tipTitle,tip)
            return b
        end
        self.soundButton=row("","Spell_Holy_Silence","Sound when a Sap breaks","A warning sound when a Sap you can see breaks early.")
        self.soundButton:SetScript("OnClick",function() self:Change(function(s) s.sound=not s.sound end) end)
        self.markButton=row("","Ability_Hunter_SniperShot","Mark whom you Sap","Puts a target marker on the player you Sap, unless they already have one (the second Sap at the same time gets the second marker). Your group sees it too. In a raid only the leader and assistants can mark.\n\nThe card shows their marker in front of the name.")
        self.markButton:SetScript("OnClick",function() self:Change(function(s) s.autoMark=not s.autoMark end) end)
        -- Two half buttons: click for the next marker, right-click for the one before.
        local function markPick(key,x,label)
            local b=FT:QuietButton(frame,"",243,32); b:SetPoint("TOPLEFT",x,y)
            b:RegisterForClicks("LeftButtonUp","RightButtonUp")
            b:SetScript("OnClick",function(_,button) self:Change(function(s) s.autoMark=true; s[key]=((s[key]-1+(button=="RightButton" and 7 or 1))%8)+1 end) end)
            FT:Tooltip(b,label,"Click for the next marker, right-click for the one before.")
            return b
        end
        self.mark1Button=markPick("mark1",24,"First Sap's marker"); self.mark2Button=markPick("mark2",273,"Second Sap's marker (Quick Getaway)")
        y=y-40
        self.stackButton=row("","Spell_ChargePositive","In the alert stack","On: it shows with ForeverTools' other alerts in one place (On-screen info > Alert stack), at the stack's size. Off: a card of its own that you move yourself.")
        self.stackButton:SetScript("OnClick",function() FT.AlertStack:SetMember("sap",not self:InStack()); self:Position(); self:Refresh() end)
        self.sizeLabel=FT:Label(frame,"",14); self.sizeLabel:SetPoint("TOPLEFT",24,y-6)
        self.sizeSlider=CreateFrame("Slider",nil,frame,"OptionsSliderTemplate"); self.sizeSlider:SetSize(320,18); self.sizeSlider:SetPoint("TOPLEFT",196,y-4)
        self.sizeSlider:SetMinMaxValues(.6,2); self.sizeSlider:SetValueStep(.05); self.sizeSlider:SetObeyStepOnDrag(true)
        self.sizeSlider:SetScript("OnValueChanged",function(_,v) if self.settingSize then return end local s=self:Settings(); s.size=math.floor(v*20+.5)/20; self:Position(); self:Refresh() end)
        FT:Tooltip(self.sizeSlider,"Size","Card size (60% to 200%) when it has its own place. In the alert stack the stack's size is used.")
        y=y-40
        local reset=FT:QuietButton(frame,"Reset position",240,32,"reset"); reset:SetPoint("TOPLEFT",24,y); self.resetButton=reset
        reset:SetScript("OnClick",function() self:ResetPosition(); self:Refresh() end)
        FT:Tooltip(reset,"Reset position","Back above the middle of the screen (own place only).")
        self.subs={self.soundButton,self.markButton}
        FT:Sections(frame,{{"Alert",self.soundButton},{"Target markers",self.markButton},{"Position",self.stackButton}})
        local need=FT.ContentHeight and FT:ContentHeight(frame)
        if need and need>frame:GetHeight() then frame:SetHeight(math.ceil(need)) end
        frame:HookScript("OnHide",function() if self.preview then self:SetPreview(false) end end)
    end
    self:Refresh(); self.frame:Show()
end
FT:RegisterModule("SapTracker",T)
if FT.AlertStack then FT.AlertStack:Register({key="sap",label="Sap tracker",order=30,icon="Ability_Sap",classOnly="ROGUE",
    frame=function() return T:Card() end, moved=function() return T:Settings().x~=nil end,
    used=function() return T:Active() end,
    preview=function(on) if T:Active() or T.preview then T:ShowPreview(on) end end,
    left=function() T:Position() end})
end
T.events=CreateFrame("Frame")
T.events:RegisterEvent("PLAYER_LOGIN")
T.events:SetScript("OnEvent",function(_,event,unit,info,spellID)
    if not FT.dbReady then return end
    if event=="PLAYER_LOGIN" then T:Apply(); return end
    if event=="UNIT_AURA" then
        if unit=="target" or unit=="focus" or unit=="mouseover" or (type(unit)=="string" and unit:find("^nameplate")) then T:Removed(unit,info); T:Scan(unit) end
    elseif event=="NAME_PLATE_UNIT_ADDED" then T:Scan(unit)
    elseif event=="NAME_PLATE_UNIT_REMOVED" then if #T.order>0 then T:PlateGone(unit) end
    elseif event=="RAID_TARGET_UPDATE" then if #T.order>0 then T:ScanAll() end
    elseif event=="PLAYER_TARGET_CHANGED" then if UnitExists("target") then T:Scan("target") end
    elseif event=="PLAYER_FOCUS_CHANGED" then if UnitExists("focus") then T:Scan("focus") end
    elseif event=="UPDATE_MOUSEOVER_UNIT" then if UnitExists("mouseover") then T:Scan("mouseover") end
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then
        -- Your Sap just landed: look at your target right away.
        if unit~="player" or not plain(spellID) or not UnitExists("target") then return end
        local name=C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)
        if SAP_IDS[spellID] or (plain(name) and name==T:SapName()) then
            local ok,guid=pcall(UnitGUID,"target")
            T.castAt=now(); T.castTime=now(); T.castGUID=ok and plain(guid) and guid or nil
            T:AutoMark(T.castGUID)
            T:Scan("target")
        end
    end
end)
