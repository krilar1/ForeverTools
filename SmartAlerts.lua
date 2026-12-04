local _,FT=...
-- Smart alerts (Combat > Smart alerts, 1.14.0). A card in the alert stack
-- when a place calls for an item you carry but aren't wearing:
--   * Argent Dawn trinket (Commission, Seal or Rune of the Dawn) in
--     Stratholme, Scholomance and Naxxramas (the Plaguelands too, if you
--     like), so Scourgestones drop and the trinket's effect works.
--   * Onyxia Scale Cloak in Blackwing Lair.
--   * When you leave, a card to put back what the item replaced.
-- Only for items in your bags. Click the card to put it on (out of combat),
-- right-click to hide it until you leave. Nothing runs on a timer: zone,
-- bag and gear changes look once, half a second later.
local A={dismissed={}}
FT.SmartAlerts=A
local function secret(v) return issecretvalue and issecretvalue(v) or false end
local function num(v) if not secret(v) and type(v)=="number" then return v end end
-- Best item first. slots: where it can go.
A.ALERTS={
    {key="argent",label="Argent Dawn trinket",items={19812,13209,12846},slots={13,14},instances={[329]=true,[289]=true,[533]=true},
        maps={[22]=true,[23]=true},mapsKey="plague",where="Stratholme, Scholomance and Naxxramas",
        tip="In Stratholme, Scholomance and Naxxramas: when an Argent Dawn trinket (Rune of the Dawn, Seal of the Dawn or Argent Dawn Commission) is in your bags but not worn."},
    {key="onyxia",label="Onyxia Scale Cloak",items={15138},slots={15},instances={[469]=true},where="Blackwing Lair",
        tip="In Blackwing Lair: when Onyxia Scale Cloak is in your bags but not worn."},
}
function A:Settings()
    if type(FT.db.smartAlerts)~="table" then FT.db.smartAlerts={} end
    local s=FT.db.smartAlerts
    if type(s.enabled)~="boolean" then s.enabled=false end
    for _,a in ipairs(self.ALERTS) do if type(s[a.key])~="boolean" then s[a.key]=true end end
    if type(s.plague)~="boolean" then s.plague=false end
    if type(s.swapBack)~="boolean" then s.swapBack=true end
    if type(s.sound)~="boolean" then s.sound=true end
    s.size=math.max(.6,math.min(2,tonumber(s.size) or 1))
    if type(s.x)~="number" or type(s.y)~="number" then s.x,s.y=nil,nil end
    return s
end
-- What it replaced, per slot (account-wide, not part of a profile).
local function worn()
    if type(FT.db.smartAlertWorn)~="table" then FT.db.smartAlertWorn={} end
    return FT.db.smartAlertWorn
end
local function call(fn,...) if not fn then return end local ok,v=pcall(fn,...); if ok and not secret(v) then return v end end
local function itemName(id)
    local name=call(C_Item and C_Item.GetItemNameByID,id)
    if type(name)~="string" then name=call(GetItemInfo,id) end
    if type(name)~="string" or name=="" then return "item "..id end
    return name
end
local function itemIcon(id)
    local icon=call(C_Item and C_Item.GetItemIconByID,id) or call(GetItemIcon,id)
    return icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end
local function slotItem(slot) local ok,id=pcall(GetInventoryItemID,"player",slot); return ok and num(id) or nil end
local function inBags(id)
    local get=C_Item and C_Item.GetItemCount or GetItemCount
    if not get then return false end
    local ok,n=pcall(get,id)
    return ok and num(n) and n>0 or false
end
local function wearing(alert)
    for _,slot in ipairs(alert.slots) do
        local id=slotItem(slot)
        for _,want in ipairs(alert.items) do if id==want then return true end end
    end
    return false
end
-- Where you are: the instance id, and the map you are on.
function A:Where()
    local instance
    if GetInstanceInfo then local ok,_,_,_,_,_,_,_,id=pcall(GetInstanceInfo); if ok then instance=num(id) end end
    local map
    if C_Map and C_Map.GetBestMapForUnit then local ok,id=pcall(C_Map.GetBestMapForUnit,"player"); if ok then map=num(id) end end
    return instance,map
end
function A:Here(alert,instance,map)
    local s=self:Settings()
    if instance and alert.instances[instance] then return true end
    if alert.maps and alert.mapsKey and s[alert.mapsKey] and map and alert.maps[map] then return true end
    return false
end
-- The slot an item goes in: an empty one, else one whose item has no
-- "Use:" effect (on-use trinkets stay), else the last one.
local function useEffect(id)
    local get=C_Item and C_Item.GetItemSpell or GetItemSpell
    if not get or not id then return false end
    local ok,spell=pcall(get,id)
    return ok and not secret(spell) and spell~=nil
end
function A:PickSlot(alert)
    for _,slot in ipairs(alert.slots) do if not slotItem(slot) then return slot end end
    for _,slot in ipairs(alert.slots) do if not useEffect(slotItem(slot)) then return slot end end
    return alert.slots[#alert.slots]
end
-- The card to show now, if any: {alert, item, swap=true for "put back"}.
function A:Pending()
    local s=self:Settings()
    if not s.enabled then return end
    local instance,map=self:Where()
    for _,alert in ipairs(self.ALERTS) do
        if s[alert.key] and self:Here(alert,instance,map) and not self.dismissed[alert.key] and not wearing(alert) then
            for _,id in ipairs(alert.items) do if inBags(id) then return {alert=alert,item=id} end end
        end
    end
    -- Left the place: put back what it replaced.
    if s.swapBack then
        local w=worn()
        for _,alert in ipairs(self.ALERTS) do
            if s[alert.key] and not self:Here(alert,instance,map) and not self.dismissed["back:"..alert.key] then
                for _,slot in ipairs(alert.slots) do
                    local now,old=slotItem(slot),num(w[slot])
                    local isAlertItem=false
                    for _,id in ipairs(alert.items) do if now==id then isAlertItem=true end end
                    if isAlertItem and old and inBags(old) then return {alert=alert,item=old,slot=slot,swap=true} end
                end
            end
        end
    end
end
function A:Check()
    if self.preview then return end
    local p=self:Pending()
    self.current=p
    if not p then if self.card and self.card:IsShown() then FT:FadeOut(self.card,.4) end; return end
    local key=(p.swap and "back:" or "")..p.alert.key..":"..p.item
    if self.shownKey~=key then
        self.shownKey=key
        if self:Settings().sound and PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound,SOUNDKIT.RAID_WARNING,"Master") end
    end
    self:Show(p)
end
-- Click: put it on (out of combat only; the game doesn't allow it in a fight).
function A:Equip(p)
    if not p then return end
    if InCombatLockdown() then FT:Toast("After the fight: gear can't change in combat.",3); return end
    local slot=p.slot or self:PickSlot(p.alert)
    if not p.swap then worn()[slot]=slotItem(slot) or false end
    local equip=C_Item and C_Item.EquipItemByName or EquipItemByName
    if equip then pcall(equip,p.item,slot) end
    if p.swap then worn()[slot]=nil end
    FT:Coalesce("smartAlerts",function() if FT.dbReady then A:Check() end end,.6)
end
-- The card ------------------------------------------------------------------
function A:Card()
    if self.card then return self.card end
    local f=CreateFrame("Button","ForeverToolsSmartAlert",UIParent)
    self.card=f
    f:SetFrameStrata("HIGH"); f:SetClampedToScreen(true); f:SetSize(180,38)
    FT:Panel(f); FT:Paint(f,{.05,.035,.02,.88},{1,.82,.3,.9})
    f.icon=f:CreateTexture(nil,"ARTWORK"); f.icon:SetSize(26,26); f.icon:SetPoint("LEFT",6,0); f.icon:SetTexCoord(.07,.93,.07,.93)
    if FT.RoundIcon then FT:RoundIcon(f.icon) end
    f.title=FT:Label(f,"",13,true); f.title:SetPoint("TOPLEFT",f.icon,"TOPRIGHT",7,2); f.title:SetJustifyH("LEFT"); f.title:SetTextColor(1,.82,.3)
    f.title:SetShadowColor(0,0,0,1); f.title:SetShadowOffset(1,-1)
    f.sub=FT:Label(f,"",11); f.sub:SetPoint("TOPLEFT",f.title,"BOTTOMLEFT",0,-1); f.sub:SetJustifyH("LEFT")
    f.sub:SetShadowColor(0,0,0,1); f.sub:SetShadowOffset(1,-1)
    if f.sub.SetWordWrap then f.sub:SetWordWrap(false) end
    f:RegisterForClicks("LeftButtonUp","RightButtonUp")
    f:SetScript("OnClick",function(_,mouse)
        if self.moving then return end
        local p=self.current; if not p then return end
        if mouse=="RightButton" then self.dismissed[(p.swap and "back:" or "")..p.alert.key]=true; self:Check(); return end
        self:Equip(p)
    end)
    f:SetMovable(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function() if FT.AlertStack and FT.AlertStack:DragStart("smartAlert") then return end; if self.moving and not self:InStack() and not InCombatLockdown() then f:StartMoving() end end)
    f:SetScript("OnDragStop",function()
        if FT.AlertStack and FT.AlertStack:DragStop("smartAlert") then return end
        f:StopMovingOrSizing()
        local x,y=f:GetCenter(); local s=self:Settings()
        if x and y then local scale=f:GetScale(); s.x,s.y=x*scale,y*scale end
        self:Position()
    end)
    f:SetScript("OnEnter",function()
        if not GameTooltip or self.moving then return end
        local p=self.current; if not p then return end
        GameTooltip:SetOwner(f,"ANCHOR_TOP")
        GameTooltip:SetText(p.swap and "Swap back" or p.alert.label)
        GameTooltip:AddLine(p.swap and ("You left: equip "..itemName(p.item).." again.") or p.alert.tip,1,1,1,true)
        GameTooltip:AddLine("Click: equip it (not in a fight). Right-click: hide until you leave.",.72,.66,.55,true)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    f:Hide()
    return f
end
function A:InStack() return FT.AlertStack and FT.AlertStack:Holds("smartAlert") or false end
function A:Position()
    local f=self:Card(); local s=self:Settings()
    if FT.AlertStack then
        if FT.AlertStack:Place("smartAlert",f) then return end
        FT.AlertStack:Release(f)
    end
    f:SetScale(s.size); f:ClearAllPoints()
    if s.x and s.y then f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",s.x/s.size,s.y/s.size)
    else f:SetPoint("CENTER",UIParent,"CENTER",0,230) end
end
function A:ResetPosition() local s=self:Settings(); s.x,s.y=nil,nil; self:Position() end
function A:Show(p)
    local f=self:Card()
    FT:Unfade(f)
    f.icon:SetTexture(itemIcon(p.item))
    f.title:SetText("Equip "..itemName(p.item))
    f.sub:SetText(p.swap and "You left · click to swap back" or (p.alert.label.." · click to equip"))
    local width=math.max(f.title:GetStringWidth() or 0,f.sub:GetStringWidth() or 0)
    f.ftNaturalWidth=math.ceil(width)+48
    f:SetSize(f.ftNaturalWidth,38)
    if not f:IsShown() then self:Position(); f:Show()
    elseif self:InStack() then FT.AlertStack:Layout() end
end
-- Preview: an example card (it can be dragged while it shows).
function A:SetPreview(on)
    if FT.AlertStack and FT.AlertStack:Grouped("smartAlert",on,function(v) self:ShowPreview(v) end) then self:Refresh(); return end
    self:ShowPreview(on)
end
function A:ShowPreview(on)
    self.preview=on and true or nil
    self.moving=self.preview
    local f=self:Card()
    if on then self:Position(); self.current=nil; self:Show({alert=self.ALERTS[1],item=self.ALERTS[1].items[2]})
    else f:Hide(); self.shownKey=nil; self:Check() end
    self:Refresh()
end
function A:SetMoving(on) self:SetPreview(on) end
function A:Apply()
    if not FT.dbReady then return end
    local s=self:Settings()
    local ev=self.events
    for _,e in ipairs({"ZONE_CHANGED_NEW_AREA","ZONE_CHANGED","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","PLAYER_REGEN_ENABLED"}) do
        if s.enabled then pcall(ev.RegisterEvent,ev,e) else pcall(ev.UnregisterEvent,ev,e) end
    end
    if self.card then self:Position() end
    if not self.preview then
        if s.enabled then self:Check() elseif self.card then self.card:Hide(); self.current=nil; self.shownKey=nil end
    end
    self:Refresh()
end
A.events=CreateFrame("Frame")
A.events:RegisterEvent("PLAYER_LOGIN")
A.events:RegisterEvent("PLAYER_ENTERING_WORLD")
A.events:SetScript("OnEvent",function(_,event)
    if not FT.dbReady then return end
    if event=="PLAYER_LOGIN" then A:Apply(); return end
    -- A new place: what was hidden there shows again next time.
    if event=="PLAYER_ENTERING_WORLD" or event=="ZONE_CHANGED_NEW_AREA" then for k in pairs(A.dismissed) do A.dismissed[k]=nil end; A.shownKey=nil end
    if not A:Settings().enabled then return end
    FT:Coalesce("smartAlerts",function() if FT.dbReady then A:Check() end end,.5)
end)
-- Settings page (Combat > Smart alerts) -------------------------------------
function A:Refresh()
    if not self.frame then return end
    local s=self:Settings()
    self.toggle.label:SetText("Smart alerts: "..(s.enabled and "On" or "Off")); FT:SetSelected(self.toggle,s.enabled)
    for _,b in ipairs(self.alertButtons) do b.label:SetText(b.alert.label..": "..(s[b.alert.key] and "On" or "Off")); FT:SetSelected(b,s[b.alert.key]) end
    self.plagueButton.label:SetText("Also in the Plaguelands: "..(s.plague and "On" or "Off")); FT:SetSelected(self.plagueButton,s.plague)
    self.backButton.label:SetText("Swap back when you leave: "..(s.swapBack and "On" or "Off")); FT:SetSelected(self.backButton,s.swapBack)
    self.soundButton.label:SetText("Sound: "..(s.sound and "On" or "Off")); FT:SetSelected(self.soundButton,s.sound)
    local inStack=self:InStack()
    self.stackButton.label:SetText("In the alert stack: "..(inStack and "On" or "Off")); FT:SetSelected(self.stackButton,inStack)
    self.sizeSlider:SetAlpha(inStack and .5 or 1); self.resetButton:SetAlpha(inStack and .5 or 1)
    self.sizeLabel:SetText(string.format("Size: %d%%",math.floor(s.size*100+.5)))
    self.settingSize=true; self.sizeSlider:SetValue(s.size); self.settingSize=false
    for _,b in ipairs(self.subs) do b:SetAlpha(s.enabled and 1 or .5) end
    FT:RefreshPreview(self.frame)
end
-- Any setting on the page also turns smart alerts on.
function A:Change(fn)
    local s=self:Settings(); fn(s)
    if not s.enabled then s.enabled=true end
    self:Apply()
end
function A:Open()
    if not self.frame then
        local frame=FT:Window("ForeverToolsSmartAlerts","Smart alerts",540,520); self.frame=frame
        FT:PageInfo(frame,"Smart alerts","A card when a dungeon or raid calls for an item you carry but aren't wearing, like an Argent Dawn trinket in Stratholme. Click the card to equip it (not in a fight), right-click to hide it until you leave.\n\nOnly items in your bags count.")
        self.toggle=FT:AccentButton(frame,"",492,34,"INV_Jewelry_Talisman_07"); self.toggle:SetPoint("TOPLEFT",24,-62)
        self.toggle:SetScript("OnClick",function() local s=self:Settings(); s.enabled=not s.enabled; self:Apply() end)
        FT:Tooltip(self.toggle,"Smart alerts","Remind me to wear the right item where it matters.")
        self.previewButton=FT:TopPreview(frame,self.toggle,{get=function() return self.preview==true end,set=function(on) self:SetPreview(on) end})
        local y=-118
        local function row(text,icon,tipTitle,tip)
            local b=FT:QuietButton(frame,text,492,32,icon); b:SetPoint("TOPLEFT",24,y); y=y-40
            FT:Tooltip(b,tipTitle,tip)
            return b
        end
        self.alertButtons={}
        for _,alert in ipairs(self.ALERTS) do
            local b=row("",nil,alert.label,alert.tip.." Click the card to equip it.")
            b.alert=alert
            b:SetScript("OnClick",function() self:Change(function(s) s[alert.key]=not s[alert.key] end) end)
            self.alertButtons[#self.alertButtons+1]=b
        end
        self.plagueButton=row("","INV_Misc_Bone_HumanSkull_01","Also in the Plaguelands","The Argent Dawn trinket alert in Western and Eastern Plaguelands too, where Scourgestones drop.")
        self.plagueButton:SetScript("OnClick",function() self:Change(function(s) s.plague=not s.plague; if s.plague then s.argent=true end end) end)
        self.backButton=row("","INV_Misc_Bag_09","Swap back when you leave","After you leave, a card to equip what the item replaced (when you equipped it from the alert).")
        self.backButton:SetScript("OnClick",function() self:Change(function(s) s.swapBack=not s.swapBack end) end)
        self.soundButton=row("","Spell_Holy_Silence","Sound","A warning sound when the card shows.")
        self.soundButton:SetScript("OnClick",function() self:Change(function(s) s.sound=not s.sound end) end)
        self.stackButton=row("","Spell_ChargePositive","In the alert stack","On: it shows with ForeverTools' other alerts in one place (On-screen info > Alert stack), at the stack's size. Off: a card of its own that you move yourself.")
        self.stackButton:SetScript("OnClick",function() FT.AlertStack:SetMember("smartAlert",not self:InStack()); self:Position(); self:Refresh() end)
        self.sizeLabel=FT:Label(frame,"",14); self.sizeLabel:SetPoint("TOPLEFT",24,y-6)
        self.sizeSlider=CreateFrame("Slider",nil,frame,"OptionsSliderTemplate"); self.sizeSlider:SetSize(320,18); self.sizeSlider:SetPoint("TOPLEFT",196,y-4)
        self.sizeSlider:SetMinMaxValues(.6,2); self.sizeSlider:SetValueStep(.05); self.sizeSlider:SetObeyStepOnDrag(true)
        self.sizeSlider:SetScript("OnValueChanged",function(_,v) if self.settingSize then return end local s=self:Settings(); s.size=math.floor(v*20+.5)/20; if not s.enabled then s.enabled=true; self:Apply() end; self:Position(); self:Refresh() end)
        FT:Tooltip(self.sizeSlider,"Size","Card size (60% to 200%).")
        y=y-40
        local reset=FT:QuietButton(frame,"Reset position",240,32,"reset"); reset:SetPoint("TOPLEFT",24,y); self.resetButton=reset
        reset:SetScript("OnClick",function() self:ResetPosition(); self:Refresh() end)
        FT:Tooltip(reset,"Reset position","Back above the middle of the screen.")
        self.subs={self.plagueButton,self.backButton,self.soundButton}
        for _,b in ipairs(self.alertButtons) do self.subs[#self.subs+1]=b end
        FT:Sections(frame,{{"Alerts",self.alertButtons[1]},{"Look",self.soundButton}})
        local need=FT.ContentHeight and FT:ContentHeight(frame)
        if need and need>frame:GetHeight() then frame:SetHeight(math.ceil(need)) end
        frame:HookScript("OnHide",function() if self.preview then self:SetPreview(false) end end)
    end
    self:Refresh(); self.frame:Show()
end
FT:RegisterModule("SmartAlerts",A)
if FT.AlertStack then FT.AlertStack:Register({key="smartAlert",label="Smart alerts",order=40,icon="INV_Jewelry_Talisman_07",
    frame=function() return A:Card() end, moved=function() return A:Settings().x~=nil end,
    used=function() return A:Settings().enabled==true end,
    preview=function(on) A:ShowPreview(on) end,
    left=function() A:Position() end})
end
