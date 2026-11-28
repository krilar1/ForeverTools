local _,FT=...
-- Alert stack (1.12.1): ForeverTools' small alert cards share one place on
-- screen, like a dynamic group. Only cards with something to show appear;
-- they stack under (or above) one anchor in a fixed order, the stack is as
-- wide as its widest card, and it closes up when a card goes.
--   * Each alert keeps its own settings and its own switch "In the alert
--     stack". Out of the stack it is a box of its own again, where it was.
--   * An alert that was already moved somewhere keeps that place until its
--     switch is turned on (decided once, the first time it is seen).
--   * Nothing runs on a timer: the stack is laid out again only when a card
--     shows, hides or changes size. Plain frames, so it works in a fight.
local S={cards={},order={}}
local GAP=4
local MIN_WIDTH=150
function S:Settings()
    if type(FT.db.alertStack)~="table" then FT.db.alertStack={} end
    local s=FT.db.alertStack
    if s.grow~="down" and s.grow~="up" then s.grow="down" end
    s.size=math.max(.6,math.min(2,tonumber(s.size) or 1))
    if type(s.x)~="number" or type(s.y)~="number" then s.x,s.y=nil,nil end
    if type(s.members)~="table" then s.members={} end
    return s
end
-- A card joins: key, label (menus), order (lower = higher in the stack),
-- frame() gives its frame, moved() says whether the player moved its own box
-- (then it stays out until switched on), relayout(on) lets the card put
-- itself back where it was when it leaves the stack.
function S:Register(card)
    if self.cards[card.key] then return end
    self.cards[card.key]=card
    self.order[#self.order+1]=card
    table.sort(self.order,function(a,b) return a.order<b.order end)
end
function S:Holds(key)
    local card=self.cards[key]; if not card then return false end
    local m=self:Settings().members
    if m[key]==nil then m[key]=not (card.moved and card.moved()) end
    return m[key]==true
end
function S:SetMember(key,on)
    self:Settings().members[key]=on and true or false
    local card=self.cards[key]
    if card and card.left and not on then card.left() end
    self:Layout()
    if card and card.left and on then card.left() end
end
function S:Anchor()
    if self.anchor then return self.anchor end
    local f=CreateFrame("Frame","ForeverToolsAlertStack",UIParent)
    self.anchor=f
    f:SetSize(MIN_WIDTH,1); f:SetFrameStrata("HIGH"); f:SetClampedToScreen(true)
    f:SetMovable(true); f:RegisterForDrag("LeftButton"); f:EnableMouse(false)
    f.box=CreateFrame("Frame",nil,f); f.box:SetPoint("TOP"); f.box:SetSize(MIN_WIDTH,38)
    FT:Panel(f.box); FT:Paint(f.box,{.05,.035,.02,.6},{.85,.66,.25,.9})
    f.box.label=FT:Label(f.box,"Alert stack",13,true); f.box.label:SetPoint("CENTER"); f.box.label:SetTextColor(1,.82,.4)
    f.box:Hide()
    f:SetScript("OnDragStart",function() if self.moving and not InCombatLockdown() then f:StartMoving() end end)
    f:SetScript("OnDragStop",function()
        f:StopMovingOrSizing()
        local s=self:Settings(); local scale=f:GetScale()
        local x,top=f:GetCenter(),f:GetTop(); local bottom=f:GetBottom()
        if x then s.x=x*scale; s.y=(s.grow=="up" and bottom or top)*scale end
        self:Position()
    end)
    return f
end
-- The anchor is the stack's top edge (growing down) or bottom edge (up).
function S:Position()
    local f=self:Anchor(); local s=self:Settings()
    f:SetScale(s.size); f:ClearAllPoints()
    local point=s.grow=="up" and "BOTTOM" or "TOP"
    if s.x and s.y then f:SetPoint(point,UIParent,"BOTTOMLEFT",s.x/s.size,s.y/s.size)
    else f:SetPoint(point,UIParent,"CENTER",0,s.grow=="up" and 110 or 190) end
    f.box:ClearAllPoints(); f.box:SetPoint(point)
    self:Layout()
end
function S:ResetPosition() local s=self:Settings(); s.x,s.y=nil,nil; self:Position() end
-- A card shows, hides or resizes: lay the stack out again.
function S:Watch(frame)
    if not frame or frame.ftStackWatched then return end
    frame.ftStackWatched=true
    frame:HookScript("OnShow",function() self:Layout() end)
    frame:HookScript("OnHide",function() self:Layout() end)
end
-- Called by a card instead of placing itself. True: the stack placed it.
function S:Place(key,frame)
    if not self:Holds(key) then return false end
    self:Watch(frame)
    self:Layout()
    return true
end
function S:Layout()
    if self.laying then return end
    self.laying=true
    local f=self:Anchor(); local s=self:Settings()
    local up=s.grow=="up"
    local shown={}
    local width=MIN_WIDTH
    for _,card in ipairs(self.order) do
        local frame=card.frame and card.frame()
        if frame and self:Holds(card.key) then
            self:Watch(frame)
            if frame:IsShown() then
                shown[#shown+1]=frame
                width=math.max(width,frame.ftNaturalWidth or frame:GetWidth() or 0)
            end
        end
    end
    local prev
    for _,frame in ipairs(shown) do
        frame:SetScale(1)
        frame:SetParent(f)
        frame:ClearAllPoints()
        if not prev then frame:SetPoint(up and "BOTTOM" or "TOP",f,up and "BOTTOM" or "TOP",0,0)
        elseif up then frame:SetPoint("BOTTOM",prev,"TOP",0,GAP)
        else frame:SetPoint("TOP",prev,"BOTTOM",0,-GAP) end
        -- Every card as wide as the widest (their text is left-aligned).
        frame:SetWidth(math.ceil(width))
        prev=frame
    end
    f:SetWidth(math.ceil(width))
    if self.moving then f.box:SetWidth(math.ceil(width)); f.box:SetShown(#shown==0) end
    self.laying=nil
end
-- A card leaving the stack goes back to UIParent; its own Position() puts it.
function S:Release(frame)
    if frame and frame:GetParent()==self.anchor then frame:SetParent(UIParent); frame:SetScale(1) end
end
-- Moving: the anchor can be dragged; every card in the stack shows an example.
function S:SetMoving(on)
    self.moving=on and true or nil
    local f=self:Anchor()
    f:EnableMouse(self.moving==true)
    local was=self.settingMove; self.settingMove=true
    for _,card in ipairs(self.order) do
        if self:Holds(card.key) and card.preview then card.preview(self.moving==true) end
    end
    self.settingMove=was
    f.box:SetShown(self.moving==true)
    self:Position()
    self:Refresh()
end
function S:SetPreview(on) self:SetMoving(on) end
-- A card's own preview (its page's Preview / Move button) while it is in
-- the stack: the whole stack shows, with the other cards in it, and moves
-- as one. own(on) shows that card's own sample. true = handled here.
function S:Grouped(key,on,own)
    if self.settingMove or not self:Holds(key) then return false end
    self.settingMove=true; own(on); self.settingMove=nil
    self:SetMoving(on)
    return true
end
-- Dragging a card that is in the stack drags the whole stack.
function S:DragStart(key)
    if not self:Holds(key) then return false end
    if self.moving and not InCombatLockdown() then self.dragging=true; self:Anchor():StartMoving() end
    return true
end
function S:DragStop(key)
    if self.dragging then self.dragging=nil; local f=self:Anchor(); f:GetScript("OnDragStop")(f); return true end
    return self:Holds(key)
end
function S:AnyHeld()
    for _,card in ipairs(self.order) do if card.used and card.used() and self:Holds(card.key) then return true end end
    return false
end
function S:Apply() self:Settings(); self:Position() end
-- Settings page (On-screen info > Alert stack) --------------------------
local GROW_LIST={{"down","Down","New cards go under the ones already there. The anchor is the stack's top edge."},{"up","Up","New cards go above. The anchor is the stack's bottom edge: good above your action bars."}}
function S:Refresh()
    if not self.frame then return end
    local s=self:Settings()
    self.growButton.label:SetText("Grow: "..(s.grow=="up" and "Up" or "Down"))
    self.sizeLabel:SetText(string.format("Size: %d%%",math.floor(s.size*100+.5)))
    self.settingSize=true; self.sizeSlider:SetValue(s.size); self.settingSize=false
    for _,b in ipairs(self.memberButtons or {}) do
        local on=self:Holds(b.key)
        b.label:SetText(b.cardLabel..": "..(on and "In the stack" or "Own place")); FT:SetSelected(b,on)
    end
    FT:RefreshPreview(self.frame)
end
function S:Open()
    if not self.frame then
        local frame=FT:Window("ForeverToolsAlertStackPage","Alert stack",540,560); self.frame=frame
        FT:PageInfo(frame,"Alert stack","ForeverTools' small alerts share one place on screen. Only alerts with something to show appear, stacked in a fixed order; the stack closes up when one goes.\n\nEach alert keeps its own settings. Take one out of the stack and it gets its own place again.")
        local intro=FT:Label(frame,"Alerts in one place, resized to fit what shows.",14); intro:SetPoint("TOPLEFT",24,-68); intro:SetWidth(380)
        self.previewButton=FT:TopPreview(frame,intro,{get=function() return self.moving==true end,set=function(on) self:SetMoving(on) end})
        local y=-110
        self.memberButtons={}
        for _,card in ipairs(self.order) do
            if not card.classOnly or select(2,UnitClass("player"))==card.classOnly then
                local b=FT:QuietButton(frame,"",492,32,card.icon); b:SetPoint("TOPLEFT",24,y); y=y-40
                b.key=card.key; b.cardLabel=card.label
                b:SetScript("OnClick",function() self:SetMember(card.key,not self:Holds(card.key)); self:Refresh() end)
                FT:Tooltip(b,card.label,"In the stack: it shows with the other alerts. Own place: a box of its own, moved on its own.")
                self.memberButtons[#self.memberButtons+1]=b
            end
        end
        local first=self.memberButtons[1]
        y=y-10
        self.growButton=FT:QuietButton(frame,"",240,32,"Spell_ChargePositive"); self.growButton:SetPoint("TOPLEFT",24,y)
        FT:MakeChoice(self.growButton,GROW_LIST,function() return self:Settings().grow end,function(v)
            local s=self:Settings()
            -- Keep the stack where it is on screen: the anchor moves to the other edge.
            if s.x and s.y and s.grow~=v then local f=self:Anchor(); local scale=f:GetScale(); local edge=v=="up" and f:GetBottom() or f:GetTop(); if edge then s.y=edge*scale end end
            s.grow=v; self:Position(); self:Refresh()
        end)
        FT:Tooltip(self.growButton,"Grow","Which way the stack grows when more alerts show.")
        y=y-44
        self.sizeLabel=FT:Label(frame,"",14); self.sizeLabel:SetPoint("TOPLEFT",24,y-6)
        self.sizeSlider=CreateFrame("Slider",nil,frame,"OptionsSliderTemplate"); self.sizeSlider:SetSize(320,18); self.sizeSlider:SetPoint("TOPLEFT",196,y-4)
        self.sizeSlider:SetMinMaxValues(.6,2); self.sizeSlider:SetValueStep(.05); self.sizeSlider:SetObeyStepOnDrag(true)
        self.sizeSlider:SetScript("OnValueChanged",function(_,v) if self.settingSize then return end local s=self:Settings(); s.size=math.floor(v*20+.5)/20; self:Position(); self:Refresh() end)
        FT:Tooltip(self.sizeSlider,"Size","Size of every alert in the stack (60% to 200%). Alerts in their own place keep their own size.")
        y=y-40
        local reset=FT:QuietButton(frame,"Reset position",240,32,"reset"); reset:SetPoint("TOPLEFT",24,y)
        reset:SetScript("OnClick",function() self:ResetPosition(); self:Refresh() end)
        FT:Tooltip(reset,"Reset position","Back above the middle of the screen.")
        FT:Sections(frame,{{"Alerts",first},{"Look",self.growButton},{"Position",reset}})
        local need=FT.ContentHeight and FT:ContentHeight(frame)
        if need and need>frame:GetHeight() then frame:SetHeight(math.ceil(need)) end
        frame:HookScript("OnHide",function() if self.moving then self:SetMoving(false) end end)
    end
    self:Refresh(); self.frame:Show()
end
FT:RegisterModule("AlertStack",S)
FT.AlertStack=S
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent",function() if FT.dbReady then S:Apply() end end)
