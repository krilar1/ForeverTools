local _,FT=...
-- Trinket menu (PvP, off by default). Two buttons that use your top and
-- bottom trinket (click, or bind a key to them with /click), each showing
-- the trinket's cooldown. Point at either one and a menu lists every trinket
-- you carry, worn or in your bags, with its cooldown. Click one to put it in
-- that slot: left-click for the slot you pointed at, right-click for the
-- other one. In a fight the game does not allow equipping, so the swap waits
-- (the incoming trinket shows on the button) and happens the moment the fight ends.
--   * The two buttons are the game's own secure buttons running "/use 13"
--     and "/use 14", so they work in combat. They are made, shown, hidden and moved
--     out of combat only, as the game requires.
--   * The menu is a plain frame of ours: it opens and shows cooldowns in
--     combat too.
--   * Nothing runs while the feature is off; with it on, cooldown text only
--     ticks while a cooldown is running.
-- Any gear (1.14.0): pick which slots get a button (Slots) and their order
-- (Order). Each one uses and swaps the gear in that slot, the same way.
local T={queue={}}
local SLOTS={13,14}
-- Every slot that can get a button: name, icon, what fits in it, and the
-- slot it pairs with (right-click in the menu puts it there).
local GEAR={
    {1,"Head","INV_Helmet_03",{INVTYPE_HEAD=1}},{2,"Neck","INV_Jewelry_Necklace_07",{INVTYPE_NECK=1}},
    {3,"Shoulders","INV_Shoulder_02",{INVTYPE_SHOULDER=1}},{15,"Back","INV_Misc_Cape_02",{INVTYPE_CLOAK=1}},
    {5,"Chest","INV_Chest_Cloth_17",{INVTYPE_CHEST=1,INVTYPE_ROBE=1}},{4,"Shirt","INV_Shirt_White_01",{INVTYPE_BODY=1}},
    {19,"Tabard","INV_Shirt_GuildTabard_01",{INVTYPE_TABARD=1}},{9,"Wrists","INV_Bracer_07",{INVTYPE_WRIST=1}},
    {10,"Hands","INV_Gauntlets_04",{INVTYPE_HAND=1}},{6,"Waist","INV_Belt_03",{INVTYPE_WAIST=1}},
    {7,"Legs","INV_Pants_02",{INVTYPE_LEGS=1}},{8,"Feet","INV_Boots_02",{INVTYPE_FEET=1}},
    {11,"Ring 1","INV_Jewelry_Ring_03",{INVTYPE_FINGER=1},12},{12,"Ring 2","INV_Jewelry_Ring_03",{INVTYPE_FINGER=1},11},
    {13,"Trinket 1","INV_Jewelry_Talisman_07",{INVTYPE_TRINKET=1},14},{14,"Trinket 2","INV_Jewelry_Talisman_07",{INVTYPE_TRINKET=1},13},
    {16,"Main hand","INV_Sword_04",{INVTYPE_WEAPON=1,INVTYPE_2HWEAPON=1,INVTYPE_WEAPONMAINHAND=1},17},
    {17,"Off hand","INV_Shield_04",{INVTYPE_WEAPON=1,INVTYPE_WEAPONOFFHAND=1,INVTYPE_SHIELD=1,INVTYPE_HOLDABLE=1},16},
    {18,"Ranged","INV_Weapon_Bow_02",{INVTYPE_RANGED=1,INVTYPE_RANGEDRIGHT=1,INVTYPE_THROWN=1,INVTYPE_RELIC=1}},
}
local INFO={}
for _,g in ipairs(GEAR) do INFO[g[1]]={slot=g[1],name=g[2],icon=g[3],fits=g[4],pair=g[5]} end
T.GEAR,T.INFO=GEAR,INFO
local SHORT={[11]="1",[12]="2",[13]="1",[14]="2",[16]="MH",[17]="OH"}
local SIZE,GAP,MENU_COLS=36,4,4
local function plain(v) return not (issecretvalue and issecretvalue(v)) end
local function num(v) if plain(v) and type(v)=="number" then return v end end
local function busy() return InCombatLockdown and InCombatLockdown() end
function T:Settings()
    if type(FT.db.trinkets)~="table" then FT.db.trinkets={} end
    local s=FT.db.trinkets
    if type(s.enabled)~="boolean" then s.enabled=false end
    if type(s.vertical)~="boolean" then s.vertical=false end
    if type(s.numbers)~="boolean" then s.numbers=true end
    if type(s.mouseover)~="boolean" then s.mouseover=false end
    -- No trinket worn or in your bags: no buttons, until you get one.
    if type(s.hideEmpty)~="boolean" then s.hideEmpty=true end
    s.size=math.max(.7,math.min(1.5,tonumber(s.size) or 1))
    if type(s.x)~="number" or type(s.y)~="number" then s.x,s.y=nil,nil end
    -- Placed before 1.3.0 (a saved spot): counts as locked, no first-time button.
    if s.locked==nil and s.x then s.locked=true end
    if type(s.locked)~="boolean" then s.locked=nil end
    -- The buttons, in order (slot numbers). Before 1.14.0: the two trinkets.
    local slots,seen={},{}
    if type(s.slots)=="table" then for _,v in ipairs(s.slots) do if INFO[v] and not seen[v] then seen[v]=true; slots[#slots+1]=v end end end
    if #slots==0 then slots={13,14} end
    s.slots=slots
    -- Where the buttons sit, per character (since 1.15.0): {x,y,grow,asked}.
    -- A character without one keeps the shared spot (s.x, s.y) from before.
    if type(s.places)~="table" then s.places={} end
    return s
end
local function charKey() local ok,g=pcall(UnitGUID,"player"); return ok and plain(g) and type(g)=="string" and g or nil end
-- This character's place (made on first use), or nil before login.
function T:MyPlace(make)
    local s=self:Settings(); local key=charKey(); if not key then return nil end
    local p=s.places[key]
    if type(p)~="table" then
        if not make then return nil end
        p={}; s.places[key]=p
    end
    return p
end
-- Which way more buttons add on: "start" (right, or down when vertical),
-- "end" (left, or up) or "center" (both ways). Spots saved before this
-- choice grow both ways, as they always did.
local GROW_POINT={h={start="LEFT",["end"]="RIGHT",center="CENTER"},v={start="TOP",["end"]="BOTTOM",center="CENTER"}}
function T:Grow()
    local p=self:MyPlace(); local g=p and p.grow
    return (g=="start" or g=="end") and g or "center"
end
function T:GrowLabel(g,vertical)
    if vertical==nil then vertical=self:Settings().vertical end
    g=g or self:Grow()
    if g=="center" then return "Both sides" end
    if vertical then return g=="start" and "Down" or "Up" end
    return g=="start" and "Right" or "Left"
end
local function pointXY(f,point)
    if point=="LEFT" then local x,y=f:GetLeft(),select(2,f:GetCenter()); return x,y
    elseif point=="RIGHT" then local x,y=f:GetRight(),select(2,f:GetCenter()); return x,y
    elseif point=="TOP" then local x=f:GetCenter(); return x,f:GetTop()
    elseif point=="BOTTOM" then local x=f:GetCenter(); return x,f:GetBottom() end
    return f:GetCenter()
end
-- Cooldown of a worn slot or of an item ID: start, duration (or nil).
local function slotCooldown(slot)
    if not GetInventoryItemCooldown then return end
    local ok,start,duration,enable=pcall(GetInventoryItemCooldown,"player",slot)
    if ok then start,duration=num(start),num(duration) end
    if ok and start and duration and duration>1.5 and enable~=0 then return start,duration end
end
local function itemCooldown(id)
    local get=(C_Container and C_Container.GetItemCooldown) or GetItemCooldown
    if not get or not id then return end
    local ok,start,duration,enable=pcall(get,id)
    if ok then start,duration=num(start),num(duration) end
    if ok and start and duration and duration>1.5 and enable~=0 and enable~=false then return start,duration end
end
local function short(left)
    if left>=3600 then return math.floor(left/3600+.5).."h" end
    if left>=60 then return math.floor(left/60+.5).."m" end
    return tostring(math.floor(left+.5))
end
-- Does this item go in a slot of this kind (a set of INVTYPE_ names)?
local function fits(id,set)
    if not id then return false end
    local get=(C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not get then return false end
    local ok,_,_,_,equipLoc=pcall(get,id)
    return ok and plain(equipLoc) and set[equipLoc]==1
end
-- The slot and the one it pairs with (trinkets, rings, weapons).
local function family(slot)
    local i=INFO[slot] or INFO[13]
    return i.pair and {i.slot,i.pair} or {i.slot},i
end
-- Everything for one slot you carry: what you wear there (and in the slot
-- it pairs with), then what fits from your bags. Trinkets by default.
function T:List(forSlot)
    local out={}
    local slots,info=family(forSlot or 13)
    local set={}
    for _,sl in ipairs(slots) do for k in pairs(INFO[sl].fits) do set[k]=1 end end
    for _,slot in ipairs(slots) do
        local id=GetInventoryItemID and num(GetInventoryItemID("player",slot))
        if id then
            local link=GetInventoryItemLink and GetInventoryItemLink("player",slot)
            out[#out+1]={id=id,slot=slot,link=plain(link) and link or nil,icon=GetInventoryItemTexture and GetInventoryItemTexture("player",slot)}
        end
    end
    local slots=(C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local info=C_Container and C_Container.GetContainerItemInfo
    -- Only the item id per slot (no table from the game); the full info is
    -- read for trinkets only.
    local idOf=C_Container and C_Container.GetContainerItemID
    if slots and info then
        for bag=0,4 do
            local ok,n=pcall(slots,bag); n=ok and num(n) or 0
            for i=1,n do
                local quick
                if idOf then local okI,v=pcall(idOf,bag,i); quick=okI and num(v) or nil end
                if not idOf or (quick and fits(quick,set)) then
                    local found,item=pcall(info,bag,i)
                    if found and type(item)=="table" and plain(item) then
                        local id=num(item.itemID)
                        if id and fits(id,set) then out[#out+1]={id=id,bag=bag,index=i,link=plain(item.hyperlink) and item.hyperlink or nil,icon=item.iconFileID} end
                    end
                end
            end
        end
    end
    return out
end
-- Anything at all for your buttons (worn or in your bags)?
function T:HasAny()
    for _,slot in ipairs(self:Settings().slots) do if #self:List(slot)>0 then return true end end
    return false
end
-- Something worn in one of your buttons' slots right now.
function T:Worn()
    for _,slot in ipairs(self:Settings().slots) do
        local id=GetInventoryItemID and GetInventoryItemID("player",slot)
        if issecretvalue and issecretvalue(id) then return true end
        if id then return true end
    end
    return false
end
-- Should the buttons show right now?
function T:Wanted()
    local s=self:Settings()
    if self.moving then return true end
    if not s.enabled then return false end
    return not s.hideEmpty or self:HasAny()
end
-- Cooldown swipe and the time left on one button.
local function paintCooldown(button,start,duration,numbers)
    if start then
        if button.cooldown and button.cooldown.SetCooldown then button.cooldown:SetCooldown(start,duration) end
        button.until_=start+duration
    else
        if button.cooldown and button.cooldown.Clear then button.cooldown:Clear() elseif button.cooldown and button.cooldown.Hide then button.cooldown:Hide() end
        button.until_=nil
    end
    if button.time then
        local left=button.until_ and button.until_-GetTime()
        button.time:SetText((numbers and left and left>0) and short(left) or "")
    end
end
-- 1.15: charges of a trinket that has them (bottom right, like the action
-- bars). The game counts uses with GetItemCount(id,false,true); more uses
-- than items means it has charges. Remembered per item, so the last charge
-- still shows.
local function itemCount(id,uses)
    local get=(C_Item and C_Item.GetItemCount) or GetItemCount
    if not get or not id then return nil end
    local ok,n=pcall(get,id,false,uses)
    if ok and type(n)=="number" and not (issecretvalue and issecretvalue(n)) then return n end
end
function T:Charges(id)
    if not id then return nil end
    local items,uses=itemCount(id,false),itemCount(id,true)
    if not (items and uses) then return nil end
    FT.db.trinketCharged=FT.db.trinketCharged or {}
    if uses>items then FT.db.trinketCharged[id]=true end
    if FT.db.trinketCharged[id] then return uses end
end
local function paintCharges(b,id)
    if not b.charges then return end
    local n=T:Charges(id)
    b.charges:SetText(n and n>0 and tostring(n) or "")
end
local function makeIcon(parent,name,secure)
    local b
    if secure then
        local ok,made=pcall(CreateFrame,"Button",name,parent,"SecureActionButtonTemplate")
        b=ok and made or CreateFrame("Button",name,parent)
    else b=CreateFrame("Button",name,parent) end
    b:SetSize(SIZE,SIZE)
    b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetAllPoints(); b.icon:SetTexCoord(.07,.93,.07,.93)
    local ok,cd=pcall(CreateFrame,"Cooldown",nil,b,"CooldownFrameTemplate")
    if ok and cd then cd:SetAllPoints(b.icon); if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end; b.cooldown=cd end
    b.time=b:CreateFontString(nil,"OVERLAY","NumberFontNormal"); b.time:SetPoint("CENTER",0,0)
    b.charges=b:CreateFontString(nil,"OVERLAY","NumberFontNormal"); b.charges:SetPoint("BOTTOMRIGHT",-2,2); b.charges:SetJustifyH("RIGHT")
    local hi=b:CreateTexture(nil,"HIGHLIGHT"); hi:SetAllPoints(b.icon); hi:SetColorTexture(1,1,1,.15)
    return b
end
-- The two buttons. Made out of combat only (secure buttons).
function T:Bar()
    if self.bar then return self.bar end
    if busy() then return end
    local f=CreateFrame("Frame","ForeverToolsTrinkets",UIParent)
    f:SetFrameStrata("MEDIUM"); f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(false)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function() if self.moving and not busy() then f:StartMoving() end end)
    f:SetScript("OnDragStop",function() f:StopMovingOrSizing(); self:SavePlace() end)
    -- The same mover as every other element: rounded outline, its name
    -- above and "Drag to move" below, shown only while moving.
    FT:MoverBox(f,6)
    for _,t in ipairs(f.fillTextures) do t:Hide() end; for _,t in ipairs(f.borderTextures) do t:Hide() end
    f.name=FT:Label(f,"Trinket menu",12); FT:Caption(f.name,f,"above",6); f.name:Hide()
    f.hint=FT:Label(f,"Drag to move",12); FT:Caption(f.hint,f,"below",6); f.hint:Hide()
    f.buttons={}; f.bySlot={}
    self.bar=f
    for _,slot in ipairs(self:Settings().slots) do self:SlotButton(slot) end
    -- First time on: the bar waits where it is, movable, with a button to
    -- lock it there (no trip to Move elements needed).
    -- A drag handle above the buttons (they stay clickable, also in a fight)
    -- and the Lock in place button below them.
    local handle=CreateFrame("Frame",nil,UIParent); f.dragHandle=handle
    handle:SetSize(150,20); handle:SetPoint("BOTTOM",f,"TOP",0,6); handle:SetFrameStrata("HIGH")
    handle:EnableMouse(true); handle:RegisterForDrag("LeftButton"); FT:Panel(handle)
    handle.text=FT:Label(handle,"Trinket menu: drag here",11); handle.text:SetPoint("CENTER")
    handle:SetScript("OnDragStart",function() if not busy() then f:StartMoving() end end)
    handle:SetScript("OnDragStop",function() f:StopMovingOrSizing(); self:SavePlace() end)
    handle:Hide()
    local lock=FT:QuietButton(UIParent,"Lock in place",150,28,"confirm"); f.lockHere=lock
    lock:SetFrameStrata("HIGH"); lock:SetPoint("TOP",f,"BOTTOM",0,-8); lock:Hide()
    FT:SaveButton(lock)
    lock:SetScript("OnClick",function() self:LockHere() end)
    FT:Tooltip(lock,"Lock in place","Drag the trinket buttons where you want them, then click to lock. Move them later with Move elements or the Trinket menu page.")
    f:Hide()
    self:Layout()
    return f
end
-- One slot's button (secure: made out of combat only). The trinket ones
-- keep their old names, so /click ForeverToolsTrinket1 and 2 still work.
function T:SlotButton(slot)
    local f=self.bar; if not f then return end
    if f.bySlot[slot] then return f.bySlot[slot] end
    if busy() then return end
    do
        local name=slot==13 and "ForeverToolsTrinket1" or slot==14 and "ForeverToolsTrinket2" or ("ForeverToolsGear"..slot)
        local b=makeIcon(f,name,true)
        b:RegisterForClicks("AnyUp","AnyDown")
        -- "/use 13" uses whatever trinket is in that slot. (The game's own
        -- "item" button type looked the item up by name and errored on a
        -- bare slot number in Forever.)
        b:SetAttribute("type","macro"); b:SetAttribute("macrotext","/use "..slot)
        b.slot=slot
        -- Waiting swap: the incoming trinket small in the corner and a slow
        -- gold pulse (plain textures: fine in combat).
        b.next=b:CreateTexture(nil,"OVERLAY",nil,3); b.next:SetSize(SIZE*.45,SIZE*.45); b.next:SetPoint("BOTTOMLEFT",-3,-3); b.next:Hide()
        b.nextRim=b:CreateTexture(nil,"OVERLAY",nil,2); b.nextRim:SetPoint("TOPLEFT",b.next,"TOPLEFT",-1,1); b.nextRim:SetPoint("BOTTOMRIGHT",b.next,"BOTTOMRIGHT",1,-1)
        b.nextRim:SetColorTexture(1,.82,.2,1); b.nextRim:Hide()
        b.glow=b:CreateTexture(nil,"OVERLAY",nil,1); b.glow:SetPoint("TOPLEFT",-3,3); b.glow:SetPoint("BOTTOMRIGHT",3,-3)
        b.glow:SetTexture("Interface\\Buttons\\CheckButtonHilight"); b.glow:SetBlendMode("ADD"); b.glow:SetVertexColor(1,.82,.2); b.glow:Hide()
        local pulse=b.glow:CreateAnimationGroup(); pulse:SetLooping("BOUNCE")
        local fade=pulse:CreateAnimation("Alpha"); fade:SetFromAlpha(.25); fade:SetToAlpha(1); fade:SetDuration(.7)
        b.pulse=pulse
        b:HookScript("OnEnter",function(owner)
            if GameTooltip then
                GameTooltip:SetOwner(owner,"ANCHOR_TOP"); if GameTooltip.SetInventoryItem then GameTooltip:SetInventoryItem("player",slot) end
                local q=self.queue[slot]
                if q then
                    GameTooltip:AddLine(" "); GameTooltip:AddLine("Swaps after the fight: "..(plain(q.link) and q.link or "the item you picked"),1,.82,.2)
                    GameTooltip:AddLine("To cancel: click it again in the menu, or pick the one you wear now.",.72,.66,.55,true)
                end
                GameTooltip:Show()
            end
            self:OpenMenu(owner)
        end)
        b:HookScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end; self:MenuLeft() end)
        b:Hide()
        if self.moving then b:EnableMouse(false) end
        f.buttons[#f.buttons+1]=b; f.bySlot[slot]=b
        local skins=FT.modules.IconStyles
        if skins and skins.Track then pcall(skins.Track,skins,b,"trinkets") end
        return b
    end
end
-- Is this the first time the bar shows (never placed or locked)?
function T:FirstPlace()
    local s=self:Settings()
    return s.enabled and s.locked~=true
end
function T:LockHere()
    if busy() then return end
    local s=self:Settings(); s.locked=true
    if self.bar and self.bar.lockHere then self.bar.lockHere:Hide(); self.bar.dragHandle:Hide() end
    FT:Toast("Trinket menu locked. Move it later with Move elements.",3)
end
-- Which slots get a button, in your order. "Hide empty slots" leaves out a
-- slot with nothing worn or in your bags for it; of a pair (two trinkets,
-- two rings) with a single item between them, only one button shows.
function T:ShownSlots()
    -- Moving shows the same buttons as playing, so the box sits exactly
    -- where they are.
    local s=self:Settings()
    local chosen={}; for _,slot in ipairs(s.slots) do chosen[slot]=true end
    local out,lists={},{}
    for _,slot in ipairs(s.slots) do
        local list=lists[slot] or self:List(slot)
        local pair=INFO[slot].pair
        if pair then lists[pair]=list end
        local show=true
        if s.hideEmpty and #list==0 then show=false end
        -- One item for a chosen pair: only the slot it is in (or the first).
        -- Two copies of the same trinket count as one: most are
        -- Unique-Equipped, so the second slot could never hold it.
        local kinds=0; do local seen={}; for _,e in ipairs(list) do if e.id and not seen[e.id] then seen[e.id]=true; kinds=kinds+1 end end end
        if show and pair and chosen[pair] and kinds==1 then
            local where=list[1].slot
            if where then show=where==slot else show=self:FirstOf(slot,pair) end
        end
        if show then out[#out+1]=slot end
    end
    return out,#out
end
-- The first of two slots in your order.
function T:FirstOf(a,b)
    for _,slot in ipairs(self:Settings().slots) do if slot==a then return true elseif slot==b then return false end end
    return true
end
function T:Layout()
    local f=self.bar; if not f or busy() then return end
    local s=self:Settings()
    f:SetScale(s.size)
    local shown,count=self:ShownSlots()
    local on={}
    for i,slot in ipairs(shown) do
        local b=self:SlotButton(slot)
        if b then
            on[b]=true
            b:ClearAllPoints(); b:Show()
            if s.vertical then b:SetPoint("TOP",f,"TOP",0,-(i-1)*(SIZE+GAP)) else b:SetPoint("LEFT",f,"LEFT",(i-1)*(SIZE+GAP),0) end
        end
    end
    for _,b in ipairs(f.buttons) do if not on[b] then b:ClearAllPoints(); b:Hide() end end
    count=math.max(1,count)
    self.shownCount=table.concat(shown,",")
    if s.vertical then f:SetSize(SIZE,SIZE*count+GAP*(count-1)) else f:SetSize(SIZE*count+GAP*(count-1),SIZE) end
    self:Place()
end
-- Where it is: this character's spot (held at the side it grows from),
-- else the shared spot from before 1.15.0 (its center), else a spot near
-- the middle of the screen, a little below and to the right of you.
function T:Place()
    local f=self.bar; if not f or busy() then return end
    local s=self:Settings(); local scale=f:GetScale() or 1
    local p=self:MyPlace()
    f:ClearAllPoints()
    if p and num(p.x) and num(p.y) then
        local point=GROW_POINT[s.vertical and "v" or "h"][self:Grow()]
        f:SetPoint(point,UIParent,"BOTTOMLEFT",p.x/scale,p.y/scale)
    elseif not (p and p.reset) and s.x and s.y then f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",s.x/scale,s.y/scale)
    else f:SetPoint("CENTER",UIParent,"CENTER",140/scale,-120/scale) end
end
-- Saves where the buttons are now, for this character only.
function T:SavePlace(ask)
    local f=self.bar; if not f then return end
    local p=self:MyPlace(true); if not p then return end
    local s=self:Settings()
    local point=GROW_POINT[s.vertical and "v" or "h"][self:Grow()]
    local x,y=pointXY(f,point)
    if not (num(x) and num(y)) then return end
    local scale=f:GetScale() or 1
    p.x,p.y=x*scale,y*scale; p.reset=nil
    if not busy() then self:Place() end
    if ask~=false then self:AskGrow() end
end
-- Change the grow side without the buttons moving.
function T:SetGrow(g)
    local p=self:MyPlace(true); if not p or busy() then return end
    local f=self.bar
    p.grow=g; p.asked=true
    if f and f:GetCenter() then self:SavePlace(false) end
    self:Refresh()
end
-- The first time a character moves the buttons: which way should more add on?
function T:AskGrow()
    local p=self:MyPlace(); if not p or p.asked or busy() then return end
    p.asked=true
    local v=self:Settings().vertical
    StaticPopupDialogs.FOREVERTOOLS_TRINKET_GROW={
        text="Where should new trinket buttons go?\n\nWhen you get another trinket, a new button shows up next to this one.",
        button1=self:GrowLabel("start",v),button2=self:GrowLabel("end",v),button3="Both sides",
        OnAccept=function() T:SetGrow("start") end,OnCancel=function(_,_,why) if why~="timeout" then T:SetGrow("end") end end,
        OnAlt=function() T:SetGrow("center") end,
        timeout=0,whileDead=true,hideOnEscape=false,preferredIndex=3,showAlert=false}
    if FT.ShowPopup then FT:ShowPopup("FOREVERTOOLS_TRINKET_GROW") else StaticPopup_Show("FOREVERTOOLS_TRINKET_GROW") end
end
function T:ResetPosition()
    local p=self:MyPlace(true); if not p then return end
    p.x,p.y=nil,nil; p.reset=true; self:Place()
end
-- Icons and cooldowns of the two buttons.
function T:Update()
    local f=self.bar; if not f then return end
    local s=self:Settings()
    local running=false
    for _,b in ipairs(f.buttons) do
        local icon=GetInventoryItemTexture and GetInventoryItemTexture("player",b.slot)
        b.icon:SetTexture(plain(icon) and icon or ("Interface\\Icons\\"..(INFO[b.slot] and INFO[b.slot].icon or "INV_Misc_QuestionMark")))
        b.icon:SetDesaturated(not (plain(icon) and icon))
        local start,duration=slotCooldown(b.slot)
        paintCooldown(b,start,duration,s.numbers)
        if start then running=true end
        local wornID=GetInventoryItemID and GetInventoryItemID("player",b.slot)
        paintCharges(b,(type(wornID)=="number" and not (issecretvalue and issecretvalue(wornID))) and wornID or nil)
        local q=self.queue[b.slot]
        b.next:SetShown(q~=nil); b.nextRim:SetShown(q~=nil); b.glow:SetShown(q~=nil)
        if q then
            b.next:SetTexture(plain(q.icon) and q.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            if not b.pulse:IsPlaying() then b.pulse:Play() end
        elseif b.pulse:IsPlaying() then b.pulse:Stop() end
    end
    if self.menu and self.menu:IsShown() then running=self:FillMenu() or running end
    self:Tick(running)
end
-- The countdown text: updated twice a second, only while something cools down.
function T:Tick(on)
    if not self.ticker then
        self.ticker=CreateFrame("Frame"); self.ticker.wait=0
        self.ticker:SetScript("OnUpdate",function(t,dt)
            t.wait=t.wait+dt; if t.wait<.5 then return end; t.wait=0
            local s=self:Settings(); local any=false
            local function step(b)
                if b.until_ then
                    local left=b.until_-GetTime()
                    if left>0 then any=true; b.time:SetText(s.numbers and short(left) or "") else b.until_=nil; b.time:SetText("") end
                end
            end
            if self.bar then for _,b in ipairs(self.bar.buttons) do step(b) end end
            if self.menu and self.menu:IsShown() then for _,b in ipairs(self.menu.items) do if b:IsShown() then step(b) end end end
            if not any then t:Hide() end
        end)
    end
    self.ticker:SetShown(on and true or false)
end
-- The menu -----------------------------------------------------------------
function T:Menu()
    if self.menu then return self.menu end
    -- No box at all: just the icons, like the bar they open from.
    local m=CreateFrame("Frame","ForeverToolsTrinketMenu",UIParent)
    m:SetFrameStrata("DIALOG"); m:SetClampedToScreen(true); m:EnableMouse(true); m:Hide()
    m.items={}
    m:SetScript("OnEnter",function() self.menuOver=true end)
    m:SetScript("OnLeave",function() self.menuOver=false; self:MenuLeft() end)
    m.empty=m:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); m.empty:SetPoint("CENTER"); m.empty:SetText("Nothing for this slot in your bags")
    self.menu=m
    return m
end
-- Same trinket (bag spot, link or item id).
local function same(a,b)
    if not a or not b then return false end
    if a.bag and b.bag then return a.bag==b.bag and a.index==b.index end
    if a.link and b.link then return a.link==b.link end
    return a.id~=nil and a.id==b.id
end
local function menuItem(self,m,i)
    local b=m.items[i]
    if b then return b end
    b=makeIcon(m,nil,false)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b.worn=b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); b.worn:SetPoint("TOPLEFT",2,-2)
    b.waitRim=b:CreateTexture(nil,"OVERLAY",nil,2); b.waitRim:SetPoint("TOPLEFT",-2,2); b.waitRim:SetPoint("BOTTOMRIGHT",2,-2)
    b.waitRim:SetTexture("Interface\\Buttons\\CheckButtonHilight"); b.waitRim:SetBlendMode("ADD"); b.waitRim:SetVertexColor(1,.82,.2); b.waitRim:Hide()
    b:SetScript("OnEnter",function(owner)
        self.menuOver=true
        if not GameTooltip then return end
        GameTooltip:SetOwner(owner,"ANCHOR_RIGHT")
        local e=owner.entry
        if e and e.slot and GameTooltip.SetInventoryItem then GameTooltip:SetInventoryItem("player",e.slot)
        elseif e and e.bag and GameTooltip.SetBagItem then GameTooltip:SetBagItem(e.bag,e.index)
        elseif e and e.link and GameTooltip.SetHyperlink then GameTooltip:SetHyperlink(e.link) end
        GameTooltip:AddLine(" ")
        local slot=self.menuFor and self.menuFor.slot
        local waiting
        for _,q in pairs(self.queue) do if same(q,e) then waiting=true end end
        if waiting then GameTooltip:AddLine("Waiting to swap in after the fight. Click again to cancel.",1,.82,.2,true)
        elseif e and slot and e.slot==slot and self.queue[slot] then GameTooltip:AddLine("Click to keep it and cancel the waiting swap.",1,.82,.2,true)
        else
            local pair=slot and INFO[slot] and INFO[slot].pair
            GameTooltip:AddLine((pair and "Left-click: this slot. Right-click: "..INFO[pair].name.."." or "Click to put it on.")..(busy() and " In a fight it waits until the fight ends." or ""),.72,.66,.55,true)
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end; self.menuOver=false; self:MenuLeft() end)
    b:SetScript("OnClick",function(owner,mouse)
        local target=self.menuFor and self.menuFor.slot or 13
        local pair=INFO[target] and INFO[target].pair
        if mouse=="RightButton" and pair then target=pair end
        -- Already waiting to swap in (for either slot): cancel that instead.
        for slot,q in pairs(self.queue) do if same(q,owner.entry) then self:Unqueue(slot); return end end
        self:Equip(owner.entry,target)
    end)
    m.items[i]=b
    return b
end
-- Room around the menu's icons: just enough for their rims.
local PAD=5
-- Fill the menu; returns true when a listed trinket is cooling down.
function T:FillMenu()
    local m=self:Menu(); local s=self:Settings()
    local list=self:List(self.menuFor and self.menuFor.slot); local running=false
    local per=MENU_COLS
    for i,e in ipairs(list) do
        local b=menuItem(self,m,i)
        b.entry=e
        b.icon:SetTexture(plain(e.icon) and e.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        local start,duration
        if e.slot then start,duration=slotCooldown(e.slot) else start,duration=itemCooldown(e.id) end
        paintCooldown(b,start,duration,s.numbers)
        if start then running=true end
        paintCharges(b,e.id)
        b.worn:SetText(e.slot and (SHORT[e.slot] or "•") or "")
        local row,col=math.floor((i-1)/per),(i-1)%per
        b:ClearAllPoints(); b:SetPoint("TOPLEFT",m,"TOPLEFT",PAD+col*(SIZE+GAP),-PAD-row*(SIZE+GAP))
        b:Show()
        -- Waiting to go on after the fight: gold frame.
        local waiting=false
        for _,q in pairs(self.queue) do if q==e or (q.id==e.id and q.bag==e.bag and q.index==e.index) then waiting=true end end
        b.waitRim:SetShown(waiting)
    end
    for i=#list+1,#m.items do m.items[i]:Hide(); m.items[i].entry=nil end
    self:PaintSkin()
    local n=math.max(1,#list); local cols=math.min(per,n); local rows=math.ceil(n/per)
    m:SetSize(PAD*2+cols*SIZE+(cols-1)*GAP,PAD*2+rows*SIZE+(rows-1)*GAP)
    m.empty:SetShown(#list==0)
    if #list==0 then m:SetSize(200,40) end
    return running
end
function T:OpenMenu(owner)
    local m=self:Menu()
    self.menuFor=owner; self.menuOver=true
    m:SetScale(self:Settings().size)
    m:ClearAllPoints()
    local bar=self.bar
    local s=self:Settings()
    if s.vertical then m:SetPoint("LEFT",bar,"RIGHT",4,0) else m:SetPoint("BOTTOMLEFT",bar,"TOPLEFT",-8,4) end
    local running=self:FillMenu()
    m:Show()
    self:Tick(running or (self.ticker and self.ticker:IsShown()))
end
-- Close shortly after the mouse leaves the buttons and the menu.
function T:MenuLeft()
    self.menuOver=false
    local token={}; self.leaveToken=token
    C_Timer.After(.4,function()
        if self.leaveToken~=token or not self.menu then return end
        local over=self.menu:IsMouseOver()
        if self.bar then for _,b in ipairs(self.bar.buttons) do if b:IsMouseOver() then over=true end end end
        if not over then self.menu:Hide() end
    end)
end
-- Equip now, or after the fight.
-- Cancel the swap waiting for a slot (nothing happens after the fight).
function T:Unqueue(slot)
    if not self.queue[slot] then return end
    self.queue[slot]=nil
    FT:Toast("Swap cancelled.",2)
    self:Update()
end
function T:Equip(entry,slot)
    if not entry or not slot then return end
    -- Picking the trinket already in that slot, or the one already waiting
    -- for it, cancels the waiting swap.
    if entry.slot==slot or (self.queue[slot] and same(self.queue[slot],entry)) then self:Unqueue(slot); return end
    if busy() then
        self.queue[slot]=entry
        FT:Toast("Swaps when the fight ends.",2)
        self:Update(); return
    end
    local item=entry.link or entry.id
    local equip=(C_Item and C_Item.EquipItemByName) or EquipItemByName
    if equip and item then pcall(equip,item,slot) end
    self.queue[slot]=nil
    C_Timer.After(.3,function() self:Update() end)
end
function T:RunQueue()
    if busy() then return end
    local slots={}; for slot in pairs(self.queue) do slots[#slots+1]=slot end; table.sort(slots)
    for _,slot in ipairs(slots) do
        local e=self.queue[slot]
        if e then self.queue[slot]=nil; self:Equip(e,slot) end
    end
    self:Update()
end
-- "Show on mouseover": the buttons stay invisible until you point at them
-- (or the menu is open, or you are moving them). Only their alpha changes,
-- which the game allows in combat too, so they stay clickable.
function T:Fade()
    local f=self.bar; if not f then return end
    local s=self:Settings()
    local watch=s.enabled and s.mouseover and not self.moving
    if not watch then
        if self.fader then self.fader:Hide() end
        f:SetAlpha(1); return
    end
    if not self.fader then
        self.fader=CreateFrame("Frame"); self.fader.wait=0
        self.fader:SetScript("OnUpdate",function(t,dt)
            t.wait=t.wait+dt; if t.wait<.1 then return end; t.wait=0
            local bar=self.bar; if not bar then return end
            local over=bar:IsMouseOver() or (self.menu and self.menu:IsShown() and self.menu:IsMouseOver())
            local want=over and 1 or 0
            if bar:GetAlpha()~=want then bar:SetAlpha(want) end
        end)
    end
    f:SetAlpha(f:IsMouseOver() and 1 or 0)
    self.fader:Show()
end
-- On / off, out of combat (secure buttons cannot be shown or hidden in a fight).
function T:Apply()
    if not FT.dbReady then return end
    local s=self:Settings()
    if busy() then self.pending=true; return end
    self.pending=nil
    if not s.enabled and not self.bar then self:SetEvents(false); self:Refresh(); return end
    local f=self:Bar(); if not f then self.pending=true; return end
    self:Layout()
    f:SetShown(self:Wanted())
    if not f:IsShown() and self.menu then self.menu:Hide() end
    -- First time: movable with its Lock in place button.
    local first=f:IsShown() and self:Settings().enabled and self:Settings().locked~=true and not self.moving
    if f.lockHere then f.lockHere:SetShown(first and true or false); f.dragHandle:SetShown(first and true or false) end
    self:SetEvents(s.enabled)
    local skins=FT.modules.IconStyles
    if skins and skins.Track then for _,b in ipairs(f.buttons) do pcall(skins.Track,skins,b,"trinkets") end end
    self:PaintSkin()
    if s.enabled then self:Update() end
    self:Fade()
    self:Refresh()
end
-- Skins > PvP > Trinket menu: a rounded rim in the border color around
-- each button and menu icon (the icon itself rounds to match). Only plain
-- textures, so it is safe in combat. Off: the plain square icons.
local ROUNDED="Interface\\AddOns\\"..FT.name.."\\Media\\Rounded.tga"
function T:PaintSkin()
    local skins=FT.modules.IconStyles
    if not skins or not skins.Area or not FT.dbReady then return end
    local on=skins:Settings().trinkets==true
    local s=on and skins:Area("trinkets")
    local function paint(b)
        if not b or not b.icon then return end
        if on and not b.rim then
            b.rim=b:CreateTexture(nil,"BACKGROUND",nil,-6); b.rim:SetTexture(ROUNDED)
            FT:RoundIcon(b.icon); b.rounded=b.icon.roundMask~=nil
        end
        if not b.rim then return end
        local mask=b.icon.roundMask
        if on then
            local out=(skins.OnePixel and skins.OnePixel(b) or 1)*(tonumber(s.thickness) or 2)
            b.rim:ClearAllPoints(); b.rim:SetPoint("TOPLEFT",b.icon,"TOPLEFT",-out,out); b.rim:SetPoint("BOTTOMRIGHT",b.icon,"BOTTOMRIGHT",out,-out)
            b.rim:SetVertexColor(s.borderColor[1],s.borderColor[2],s.borderColor[3],s.borderOpacity); b.rim:Show()
            if mask and not b.rounded then b.icon:AddMaskTexture(mask); b.rounded=true end
        else
            b.rim:Hide()
            if mask and b.rounded then b.icon:RemoveMaskTexture(mask); b.rounded=false end
        end
    end
    if self.bar then for _,b in ipairs(self.bar.buttons) do paint(b) end end
    if self.menu then for _,b in ipairs(self.menu.items) do paint(b) end end
end
function T:SetEvents(on)
    if self.listening==on then return end
    self.listening=on
    for _,event in ipairs({"PLAYER_EQUIPMENT_CHANGED","BAG_UPDATE_COOLDOWN","BAG_UPDATE_DELAYED","SPELL_UPDATE_COOLDOWN"}) do
        if on then pcall(self.events.RegisterEvent,self.events,event) else pcall(self.events.UnregisterEvent,self.events,event) end
    end
    -- A charge used up on a worn trinket (charges count).
    if on and self.events.RegisterUnitEvent then pcall(self.events.RegisterUnitEvent,self.events,"UNIT_INVENTORY_CHANGED","player")
    elseif not on then pcall(self.events.UnregisterEvent,self.events,"UNIT_INVENTORY_CHANGED")
    end
end
function T:SetMoving(on)
    if busy() then return end
    self.moving=on and true or false
    local f=self:Bar(); if not f then return end
    f:EnableMouse(self.moving)
    for _,b in ipairs(f.buttons) do b:EnableMouse(not self.moving) end
    for _,t in ipairs(f.fillTextures) do t:SetShown(self.moving) end
    for _,t in ipairs(f.borderTextures) do t:SetShown(self.moving) end
    -- "Move elements" puts its own name tag on it: not a second one.
    local movers=FT.modules.Movers
    f.name:SetShown(self.moving and not (movers and movers.active)); f.hint:SetShown(self.moving)
    f:SetFrameStrata(self.moving and "HIGH" or "MEDIUM")
    self:Layout()
    f:SetShown(self:Wanted())
    if f.lockHere then local first=f:IsShown() and self:FirstPlace() and not self.moving; f.lockHere:SetShown(first); f.dragHandle:SetShown(first) end
    if self.moving then self:Update() end
    self:Fade()
    self:Refresh()
end
-- Settings page (PvP > Trinket menu) ----------------------------------------
-- Move a slot one place (-1 left / up, 1 right / down) in the row.
function T:MoveSlot(slot,step)
    local list=self:Settings().slots
    for i,v in ipairs(list) do
        if v==slot then
            local j=i+step
            if j>=1 and j<=#list then list[i],list[j]=list[j],list[i]; self:Apply() end
            return
        end
    end
end
-- The Order row: one icon per button, in order.
function T:RefreshOrder()
    if not self.orderIcons then return end
    local s=self:Settings()
    for i,slot in ipairs(s.slots) do
        local b=self.orderIcons[i]
        if not b then
            b=CreateFrame("Button",nil,self.frame); b:SetSize(30,30)
            b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetAllPoints(); FT:RoundIcon(b.icon)
            b.num=b:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall"); b.num:SetPoint("BOTTOMRIGHT",-1,1)
            local hi=b:CreateTexture(nil,"HIGHLIGHT"); hi:SetAllPoints(); hi:SetColorTexture(1,1,1,.15)
            b:RegisterForClicks("LeftButtonUp","RightButtonUp")
            b:SetScript("OnClick",function(owner,mouse) self:MoveSlot(owner.slot,mouse=="RightButton" and 1 or -1) end)
            b:SetScript("OnEnter",function(owner)
                if not GameTooltip then return end
                GameTooltip:SetOwner(owner,"ANCHOR_TOP"); GameTooltip:SetText(INFO[owner.slot].name)
                GameTooltip:AddLine("Click: move "..(self:Settings().vertical and "up" or "left")..". Right-click: move "..(self:Settings().vertical and "down" or "right")..".",.72,.66,.55,true)
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
            self.orderIcons[i]=b
        end
        b.slot=slot
        local worn=GetInventoryItemTexture and GetInventoryItemTexture("player",slot)
        b.icon:SetTexture(plain(worn) and worn or ("Interface\\Icons\\"..INFO[slot].icon))
        b.num:SetText(i)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT",self.frame,"TOPLEFT",100+((i-1)%12)*34,-218-math.floor((i-1)/12)*34)
        b:Show()
    end
    for i=#s.slots+1,#self.orderIcons do self.orderIcons[i]:Hide() end
end
function T:Refresh()
    if not self.frame then return end
    local s=self:Settings()
    self.toggle.label:SetText("Trinket menu: "..(s.enabled and "On" or "Off")); FT:SetSelected(self.toggle,s.enabled)
    self.layout.label:SetText("Layout: "..(s.vertical and "Vertical" or "Side by side"))
    self.numbers.label:SetText("Cooldown numbers: "..(s.numbers and "On" or "Off")); FT:SetSelected(self.numbers,s.numbers)
    self.mouseover.label:SetText("Show on mouseover: "..(s.mouseover and "On" or "Off")); FT:SetSelected(self.mouseover,s.mouseover)
    self.sizeLabel:SetText(string.format("Size: %d%%",math.floor(s.size*100+.5)))
    self.settingSize=true; self.sizeSlider:SetValue(s.size); self.settingSize=false
    FT:RefreshPreview(self.frame)
    self.hideEmpty.label:SetText("Hide empty slots: "..(s.hideEmpty and "On" or "Off")); FT:SetSelected(self.hideEmpty,s.hideEmpty)
    self.growButton.label:SetText("Grows: "..self:GrowLabel())
    local names={}; for _,slot in ipairs(s.slots) do names[#names+1]=INFO[slot].name end
    self.slotsButton.label:SetText("Slots: "..table.concat(names,", "))
    self:RefreshOrder()
    self.note:SetText(self.pending and "Saved. Changes after the fight." or "")
    -- On, but nothing to show yet: say so plainly.
    local worn=self:Worn()
    local say
    if s.enabled and not self.moving and not worn then
        if not self:HasAny() then
            say="The buttons show once you have something for your slots."
        else
            say="Nothing worn in your slots. Point at a button to pick from your bags."
        end
    end
    self.callout:Say(say)
    if FT.RefreshDock then FT:RefreshDock(self.frame) end
end
function T:Open()
    if not self.frame then
        local frame=FT:Window("ForeverToolsTrinketPage","Trinket menu",540,500); self.frame=frame
        FT:PageInfo(frame,"Trinket menu","Buttons for your trinkets (or any gear you pick under Slots), with cooldowns. Point at one to see everything you carry for that slot; left-click puts it in that slot, right-click in the other one of a pair (trinkets, rings, weapons).\n\nIn a fight the swap waits until the fight ends. Key: a macro with /click ForeverToolsTrinket1 (or 2). Other slots: /click ForeverToolsGear plus the slot number (ForeverToolsGear2 for your neck).")
        local hint=FT:Label(frame,"Use and swap trinkets, or any gear, from a row of buttons.",12); hint:SetPoint("TOPLEFT",24,-64); hint:SetWidth(492); hint:SetTextColor(.66,.59,.48)
        self.toggle=FT:AccentButton(frame,"",492,34,FT:FactionIcon()); self.toggle:SetPoint("TOPLEFT",24,-90)
        self.previewButton=FT:TopPreview(frame,self.toggle,{get=function() return self.moving==true end,set=function(on) self:SetMoving(on) end,
            tip="Not in a fight."})
        self.toggle:SetScript("OnClick",function() local s=self:Settings(); s.enabled=not s.enabled; self:Apply() end)
        FT:Tooltip(self.toggle,"Trinket menu","A row of buttons for your trinkets, or any gear you pick under Slots.")
        self.layout=FT:QuietButton(frame,"",240,32,"move"); self.layout:SetPoint("TOPLEFT",24,-136)
        FT:MakeChoice(self.layout,{{false,"Side by side"},{true,"Vertical","One above the other."}},function() return self:Settings().vertical==true end,function(v)
            -- The buttons stay where they are; only the row turns.
            local f=self.bar; local cx,cy
            if f and not busy() and f:IsShown() then cx,cy=f:GetCenter() end
            self:Settings().vertical=v; self:Apply()
            local p=self:MyPlace()
            if cx and p and num(p.x) and not busy() then f:ClearAllPoints(); f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",cx,cy); self:SavePlace(false) end
        end)
        FT:Tooltip(self.layout,"Layout","Side by side, or one above the other.")
        self.numbers=FT:QuietButton(frame,"",240,32,"INV_Misc_PocketWatch_01"); self.numbers:SetPoint("TOPLEFT",276,-136)
        self.numbers:SetScript("OnClick",function() local s=self:Settings(); s.numbers=not s.numbers; self:Update(); self:Refresh() end)
        FT:Tooltip(self.numbers,"Cooldown numbers","Show the time left as a number.")
        -- Which slots get a button (added at the end of the row).
        self.slotsButton=FT:QuietButton(frame,"",492,32,"INV_Chest_Cloth_17"); self.slotsButton:SetPoint("TOPLEFT",24,-176)
        local choices={}
        for _,g in ipairs(GEAR) do choices[#choices+1]={g[1],g[2],nil,g[3]} end
        FT:MakeMultiChoice(self.slotsButton,choices,function(slot) for _,v in ipairs(self:Settings().slots) do if v==slot then return true end end end,function(slot)
            local s=self:Settings()
            for i,v in ipairs(s.slots) do if v==slot then
                -- Keep at least one.
                if #s.slots>1 then table.remove(s.slots,i); self.queue[slot]=nil end
                self:Apply(); return
            end end
            s.slots[#s.slots+1]=slot; s.enabled=true; self:Apply()
        end)
        FT:Tooltip(self.slotsButton,"Slots","Which gear gets a button. New ones go at the end of the row; change the order below.")
        -- The order: the buttons as icons. Click moves one left (up), right-click right (down).
        self.orderLabel=FT:Label(frame,"Order",14); self.orderLabel:SetPoint("TOPLEFT",24,-226)
        self.orderIcons={}
        self.sizeLabel=FT:Label(frame,"",14); self.sizeLabel:SetPoint("TOPLEFT",24,-274)
        self.sizeSlider=CreateFrame("Slider",nil,frame,"OptionsSliderTemplate"); self.sizeSlider:SetSize(320,18); self.sizeSlider:SetPoint("TOPLEFT",196,-272)
        self.sizeSlider:SetMinMaxValues(.7,1.5); self.sizeSlider:SetValueStep(.05); self.sizeSlider:SetObeyStepOnDrag(true)
        self.sizeSlider:SetScript("OnValueChanged",function(_,v) if self.settingSize then return end; self:Settings().size=math.floor(v*20+.5)/20; FT:Coalesce("trinketSize",function() self:Apply() end,.1) end)
        FT:Tooltip(self.sizeSlider,"Size","Button size (70% to 150%).")
        local reset=FT:QuietButton(frame,"Reset position",240,32,"reset"); reset:SetPoint("TOPLEFT",24,-352)
        reset:SetScript("OnClick",function() if not busy() then self:ResetPosition() end end)
        FT:Tooltip(reset,"Reset position","Put the buttons back near the middle of the screen. Each character has its own position.")
        self.growButton=FT:QuietButton(frame,"",240,32,"Ability_Rogue_Sprint"); self.growButton:SetPoint("TOPLEFT",276,-352)
        FT:MakeChoice(self.growButton,function() return {{"start",self:GrowLabel("start")},{"end",self:GrowLabel("end")},{"center","Both sides","Buttons are added on both sides, from the middle."}} end,function() return self:Grow() end,function(v) if not busy() then self:SetGrow(v) end end)
        FT:Tooltip(self.growButton,"Grows","Where new buttons go when you get another trinket. The first button stays where it is. Saved for each character.")
        self.mouseover=FT:QuietButton(frame,"",240,32,"INV_Misc_Spyglass_02"); self.mouseover:SetPoint("TOPLEFT",24,-312)
        self.mouseover:SetScript("OnClick",function() local s=self:Settings(); s.mouseover=not s.mouseover; self:Fade(); self:Refresh() end)
        FT:Tooltip(self.mouseover,"Show on mouseover","Invisible until you point at them. They still work.")
        self.hideEmpty=FT:QuietButton(frame,"",240,32,"INV_Misc_Bag_08"); self.hideEmpty:SetPoint("TOPLEFT",276,-312)
        self.hideEmpty:SetScript("OnClick",function() local s=self:Settings(); s.hideEmpty=not s.hideEmpty; self:Apply() end)
        FT:Tooltip(self.hideEmpty,"Hide empty slots","No button for a slot when you have nothing for it, worn or in your bags.")
        self.note=FT:Label(frame,"",12); self.note:SetPoint("TOPLEFT",24,-396); self.note:SetWidth(492); self.note:SetTextColor(.66,.59,.48)
        self.callout=FT:Callout(frame,492,"INV_Jewelry_Talisman_07"); self.callout:SetPoint("TOPLEFT",24,-418)
        -- Equipping or looting a trinket changes what the box says.
        FT:Sections(frame,{{"Buttons",self.layout},{"Position",reset}})
        frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED"); frame:RegisterEvent("BAG_UPDATE_DELAYED")
        frame:SetScript("OnEvent",function() if frame:IsShown() then FT:Coalesce("trinketPage",function() self:Refresh() end,.2) end end)
        frame:HookScript("OnHide",function() if self.moving then self:SetMoving(false) end end)
    end
    self:Refresh(); self.frame:Show()
end
FT:RegisterModule("Trinkets",T)
T.events=CreateFrame("Frame")
T.events:RegisterEvent("PLAYER_LOGIN"); T.events:RegisterEvent("PLAYER_REGEN_ENABLED")
T.events:SetScript("OnEvent",function(_,event)
    if not FT.dbReady then return end
    if event=="PLAYER_LOGIN" then T:Apply()
    elseif event=="PLAYER_REGEN_ENABLED" then
        if T.pending then T:Apply() end
        if next(T.queue) then T:RunQueue() end
    else FT:Coalesce("trinkets",function()
        T:Update()
        -- A trinket came or went: show or hide the buttons (after the fight
        -- if in one; secure buttons can't be shown or hidden then).
        if T.bar and (event=="BAG_UPDATE_DELAYED" or event=="PLAYER_EQUIPMENT_CHANGED") then
            local shown=T:ShownSlots()
            if T.bar:IsShown()~=T:Wanted() or table.concat(shown,",")~=T.shownCount then T:Apply() end
        end
    end,.1) end
end)
