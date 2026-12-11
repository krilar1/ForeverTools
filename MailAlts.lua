local _,FT=...
-- Mailbox: "Only my alts". While typing a name in the To: box, the game
-- suggests everyone it knows (guild, friends, recent players) and often puts
-- a guildie before your own character. With this on, it suggests only your
-- own characters on this realm and faction: the ones the game lists as yours,
-- plus the ones ForeverTools has seen you log in with. A small switch next to
-- the To: box turns it off for a moment when you do want guildies and friends.
-- Setting: System > Loot, merchant and mail > "Mailbox: only suggest my alts".
-- Only the mailbox's own name box is changed, and only while the setting is on.
local Mail={}
local ACCOUNT=Enum and Enum.AutoCompleteEntryFlag and Enum.AutoCompleteEntryFlag.AccountCharacter or 128
local BNET=Enum and Enum.AutoCompleteEntryFlag and Enum.AutoCompleteEntryFlag.Bnet or 1
local SAME_REALM=Enum and Enum.AutoCompletePriority and Enum.AutoCompletePriority.AccountCharacterSameRealm or 6
local function plain(v) return type(v)=="string" and not (issecretvalue and issecretvalue(v)) and v or nil end
function Mail:Settings() return FT.modules.System:Settings() end
function Mail:On() return FT.dbReady and self:Settings().mailAlts==true end
-- The switch in the mailbox (on at first; remembered).
function Mail:AltsOnly() return self:On() and self:Settings().mailAltsOnly~=false end
-- Your characters ForeverTools has seen on this realm and faction (not this one).
-- withData: {name=, c=} entries (class for the alt list) instead of names.
function Mail:KnownAlts(withData)
    local list={}
    local bags=FT.Bags; if not bags or not bags.Store then return list end
    local me=plain(UnitGUID and UnitGUID("player"))
    local realm=bags.Ruleset and select(1,bags:Ruleset())
    local faction=plain(UnitFactionGroup and UnitFactionGroup("player"))
    for guid,c in pairs(bags:Store().chars) do
        if guid~=me and type(c)=="table" and type(c.name)=="string" and c.name~="?" and c.name~=""
            and (not realm or c.realm==realm) and (not faction or not c.faction or c.faction==faction) then
            list[#list+1]=withData and {name=c.name,c=c} or c.name
        end
    end
    if withData then table.sort(list,function(a,b) return a.name<b.name end) else table.sort(list) end
    return list
end
-- The name box's suggestions: alts only, or the game's usual list.
function Mail:Results(original,text,count,cursor,allowFull,include,exclude)
    if not self:AltsOnly() then return original(text,count,cursor,allowFull,include,exclude) end
    local out,seen={},{}
    local ok,game=pcall(original,text,count,cursor,allowFull,ACCOUNT,BNET)
    if ok and type(game)=="table" then
        for _,r in ipairs(game) do
            local name=type(r)=="table" and plain(r.name)
            if name and not seen[name:lower()] then seen[name:lower()]=true; out[#out+1]=r end
        end
    end
    local typed=plain(text); typed=typed and typed:lower() or ""
    for _,name in ipairs(self:KnownAlts()) do
        local key=name:lower()
        if not seen[key] and key:sub(1,#typed)==typed and (allowFull or key~=typed) then
            seen[key]=true; out[#out+1]={name=name,priority=SAME_REALM,bnetID=0}
        end
    end
    while count and #out>count do out[#out]=nil end
    return out
end
function Mail:Hook()
    local box=_G.SendMailNameEditBox
    if not box or box.ftMailAlts then return end
    local original=box.autoCompleteSource
    if type(original)~="function" then return end
    box.ftMailAlts=true; self.box=box
    box.autoCompleteSource=function(...) return Mail:Results(original,...) end
    -- The switch and the alt list sit just right of the To: box. The box is
    -- made as wide as the Subject box (minus the two buttons) so full names
    -- fit, and the postage moves up beside the window's close button.
    local button=CreateFrame("Button",nil,box); button:SetSize(18,18); self.button=button
    button:SetFrameLevel((box:GetFrameLevel() or 1)+3)
    button.icon=button:CreateTexture(nil,"ARTWORK"); button.icon:SetAllPoints(); button.icon:SetTexture("Interface\\Icons\\INV_Misc_GroupNeedMore")
    if FT.RoundIcon then FT:RoundIcon(button.icon) end
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
    -- The alt list: a small arrow left of the switch. Picks one of your
    -- characters on this realm and faction, with class icon and colour.
    local pick=CreateFrame("Button",nil,box); pick:SetSize(16,18); self.pick=pick
    pick:SetPoint("LEFT",box,"RIGHT",4,0); pick:SetFrameLevel((box:GetFrameLevel() or 1)+3)
    button:SetPoint("LEFT",pick,"RIGHT",2,0)
    pick.arrow=pick:CreateTexture(nil,"ARTWORK"); pick.arrow:SetTexture("Interface\\Buttons\\Arrow-Down-Up")
    pick.arrow:SetSize(14,14); pick.arrow:SetPoint("CENTER",0,-3); pick.arrow:SetVertexColor(1,.82,0)
    pick:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
    pick.menuWidth=250; pick.alwaysIcons=true; pick.ftCombatOK=true; pick.noPeek=true; pick.accent=true
    pick.options=function() return self:AltChoices() end
    pick.onSelect=function(name)
        if type(name)~="string" or name=="" then return end
        box:SetText(name); if box.SetCursorPosition then box:SetCursorPosition(#name) end
        local subject=_G.SendMailSubjectEditBox
        if subject and subject.SetFocus then subject:SetFocus() end
        self:GoldSubject()
    end
    pick:SetScript("OnClick",function() pick.value=box:GetText(); FT:ShowChoices(pick) end)
    FT:Tooltip(pick,"Send to an alt","Pick one of your characters on this realm and faction.")
    button:SetScript("OnClick",function()
        local s=self:Settings(); s.mailAltsOnly=not self:AltsOnly(); self:Refresh()
        if GameTooltip:IsOwned(button) and button:GetScript("OnEnter") then button:GetScript("OnEnter")(button) end
        -- Show the new suggestions for what is typed now.
        if box:HasFocus() and AutoComplete_Update then pcall(AutoComplete_Update,box,box:GetText(),box:GetCursorPosition()) end
    end)
    FT:Tooltip(button,function() return self:AltsOnly() and "Only my alts: On" or "Only my alts: Off" end,
        function() return self:AltsOnly() and "Names you type suggest only your own characters on this realm. Click to suggest guildies and friends too."
            or "Names you type suggest everyone, as the game does. Click to suggest only your alts." end)
    self:Refresh()
end
-- The alt list's choices: class icon on the left, name in class colour.
function Mail:AltChoices()
    local out={}
    local bags=FT.Bags
    for _,alt in ipairs(self:KnownAlts(true)) do
        local full=type(alt.c.fullName)=="string" and alt.c.fullName~="" and alt.c.fullName or alt.name
        out[#out+1]={value=full,label=bags and bags.ClassName and bags:ClassName(alt.c,nil,true) or alt.name,
            icon=bags and bags.ClassIcon and bags:ClassIcon(alt.c) or nil,atlas=bags and bags.Portrait and bags:Portrait(alt.c) or nil}
    end
    if #out==0 then
        out[1]={value="",label="No alts seen yet",disabled=true,
            tooltip="Log in once on each of your characters on this realm and faction, and they show up here."}
    end
    return out
end
-- The To: row's layout while the setting is on; the game's own when off.
local SUBJECT_WIDTH=220
function Mail:Layout(on)
    local box=self.box; if not box then return end
    local cost=_G.SendMailCostMoneyFrame
    local middle=_G.SendMailNameEditBoxMiddle
    if not self.original then
        local points={}
        if cost then for i=1,cost:GetNumPoints() do points[i]={cost:GetPoint(i)} end end
        if cost then
            for _,r in ipairs({cost:GetRegions()}) do
                if r.GetObjectType and r:GetObjectType()=="FontString" and r.GetText and r:GetText()==(_G.SEND_MAIL_COST or "Postage:") then self.costLabel=r end
            end
        end
        self.original={width=box:GetWidth(),middle=middle and middle:GetWidth(),cost=points,level=cost and cost:GetFrameLevel()}
    end
    local o=self.original
    if InCombatLockdown() and box.IsProtected and box:IsProtected() then return end
    if on then
        local width=math.max(o.width or 109,SUBJECT_WIDTH-40)
        box:SetWidth(width); if middle then middle:SetWidth(width-9) end
        local close=(_G.MailFrame and (_G.MailFrame.CloseButton or _G.MailFrameCloseButton)) or _G.MailFrameCloseButton
        if cost and close then
            cost:ClearAllPoints(); cost:SetPoint("RIGHT",close,"LEFT",-6,0)
            -- Above the window's title bar, which is drawn over the send page.
            cost:SetFrameLevel((close:GetFrameLevel() or 1)+2)
            -- Only the coins: the "Postage:" word would run into the title.
            -- Pointing at them says what they are.
            if self.costLabel then self.costLabel:Hide() end
            if not cost.ftPostageTip then
                cost.ftPostageTip=true
                if cost.EnableMouse then cost:EnableMouse(true) end
                cost:HookScript("OnEnter",function(owner)
                    if not Mail:On() then return end
                    GameTooltip:SetOwner(owner,"ANCHOR_BOTTOM"); GameTooltip:SetText(_G.SEND_MAIL_COST or "Postage:",1,.82,0); GameTooltip:Show()
                end)
                cost:HookScript("OnLeave",function() GameTooltip:Hide() end)
            end
        end
    else
        if o.width then box:SetWidth(o.width) end
        if middle and o.middle then middle:SetWidth(o.middle) end
        if cost and #o.cost>0 then
            cost:ClearAllPoints()
            for _,pt in ipairs(o.cost) do cost:SetPoint(unpack(pt)) end
            if o.level then cost:SetFrameLevel(o.level) end
            if self.costLabel then self.costLabel:Show() end
        end
    end
end
function Mail:Refresh()
    local r=self.remember
    if r then
        r:ClearAllPoints()
        if self.button and self:On() then r:SetPoint("LEFT",self.button,"RIGHT",2,0) else r:SetPoint("LEFT",self.box or _G.SendMailNameEditBox,"RIGHT",4,0) end
        local on=self:RememberOn()
        r.icon:SetDesaturated(not on); r.icon:SetAlpha(on and 1 or .55)
    end
    if not self.button then return end
    self.button:SetShown(self:On())
    if self.pick then self.pick:SetShown(self:On()) end
    self:Layout(self:On())
    local only=self:AltsOnly()
    self.button.icon:SetDesaturated(not only); self.button.icon:SetAlpha(only and 1 or .55)
end
-- Gold to an alt: when the mail only carries money (no items, not C.O.D.)
-- and goes to one of your characters, the amount becomes the subject
-- ("12g 50s"). Only an empty subject, or one this filled in, is changed.
-- Setting: System > Loot, merchant and mail > "Mailbox: gold amount as subject".
function Mail:GoldOn() return FT.dbReady and self:Settings().mailGold==true end
function Mail:IsAlt(name)
    name=plain(name); if not name then return false end
    name=name:match("^%s*(.-)%s*$"):lower(); if name=="" then return false end
    name=name:match("^([^%-]+)") or name
    for _,alt in ipairs(self:KnownAlts(true)) do
        if alt.name:lower()==name or (type(alt.c.fullName)=="string" and alt.c.fullName:lower()==name) then return true end
    end
    return false
end
local function amountText(copper)
    local g,sv,c=math.floor(copper/10000),math.floor(copper/100)%100,copper%100
    local parts={}
    if g>0 then parts[#parts+1]=g.."g" end
    if sv>0 then parts[#parts+1]=sv.."s" end
    if c>0 then parts[#parts+1]=c.."c" end
    return table.concat(parts," ")
end
-- The first attached item as the game words it ("Linen Cloth (20)"), or nil.
local function firstItem()
    for i=1,(ATTACHMENTS_MAX_SEND or 12) do
        local ok,name,_,_,count=pcall(GetSendMailItem or function() end,i)
        if ok and type(name)=="string" and name~="" then
            count=tonumber(count)
            return (count and count>1) and (name.." ("..count..")") or name
        end
    end
end
function Mail:GoldSubject()
    if not self:GoldOn() then return end
    local subject,box,money=_G.SendMailSubjectEditBox,_G.SendMailNameEditBox,_G.SendMailMoney
    if not (subject and box and money and MoneyInputFrame_GetCopper) then return end
    local current=subject:GetText() or ""
    if current~="" and current~=self.autoSubject then return end
    local ok,copper=pcall(MoneyInputFrame_GetCopper,money)
    copper=ok and tonumber(copper) or 0
    local cod=_G.SendMailCODButton and _G.SendMailCODButton.GetChecked and _G.SendMailCODButton:GetChecked()
    -- An attached item always names the mail, the way the game does it; the
    -- gold amount is only used for a mail with no items. (Filling in the
    -- gold first used to keep the game from putting the item's name in.)
    local item=firstItem()
    local want=""
    if item then want=item
    elseif copper>0 and not cod and self:IsAlt(box:GetText()) then want=amountText(copper) end
    if want==current then return end
    if want=="" and current~=self.autoSubject then return end
    self.filling=true; subject:SetText(want); self.filling=nil
    self.autoSubject=want~="" and want or nil
end
function Mail:HookGold()
    if self.goldHooked then return end
    local subject=_G.SendMailSubjectEditBox
    if not (subject and _G.SendMailMoney and _G.SendMailNameEditBox) then return end
    self.goldHooked=true
    local function later() C_Timer.After(0,function() Mail:GoldSubject() end) end
    for _,name in ipairs({"SendMailMoneyGold","SendMailMoneySilver","SendMailMoneyCopper","SendMailNameEditBox"}) do
        local edit=_G[name]; if edit and edit.HookScript then edit:HookScript("OnTextChanged",later) end
    end
    for _,name in ipairs({"SendMailSendMoneyButton","SendMailCODButton"}) do
        local b=_G[name]; if b and b.HookScript then b:HookScript("OnClick",later) end
    end
    if type(SendMailFrame_Update)=="function" then hooksecurefunc("SendMailFrame_Update",later) end
    -- Typed over by you: yours from then on.
    subject:HookScript("OnTextChanged",function(_,user) if user and not Mail.filling then Mail.autoSubject=nil end end)
end
function Mail:Apply()
    if self:On() then
        self:Hook()
        -- Remember this character for the list (unless remembering characters is off).
        local st=FT.db and FT.db.bagStore
        if FT.Bags and FT.Bags.Record and not (type(st)=="table" and st.off==true) then pcall(FT.Bags.Record,FT.Bags,true) end
    end
    if self:GoldOn() then self:HookGold() end
    self:Refresh()
end
-- Remember the last name: a switch in the mailbox, right of the To: box
-- (after the alt buttons). While on, the name you last sent mail to stays
-- in the To: box after sending, and is filled in when you open the mailbox
-- again, so several mails to one person need it typed once. Only an empty
-- box is filled. Kept per character on this account.
function Mail:RememberOn() return FT.dbReady and self:Settings().mailRemember==true end
function Mail:LastName()
    local guid=plain(UnitGUID and UnitGUID("player"))
    local list=FT.db and FT.db.mailLastTo
    return guid and type(list)=="table" and plain(list[guid]) or nil
end
function Mail:SaveName(name)
    name=plain(name); if not name then return end
    name=name:match("^%s*(.-)%s*$"); if name=="" then return end
    local guid=plain(UnitGUID and UnitGUID("player")); if not guid then return end
    if type(FT.db.mailLastTo)~="table" then FT.db.mailLastTo={} end
    FT.db.mailLastTo[guid]=name
end
function Mail:FillName()
    if not self:RememberOn() then return end
    local box=_G.SendMailNameEditBox; local name=self:LastName()
    if not box or not name or (box.GetText and box:GetText()~="") then return end
    box:SetText(name); if box.SetCursorPosition then box:SetCursorPosition(#name) end
end
-- The To: box ready to type in, its name selected: the first letter you
-- type replaces it (and the game fills in the rest of an alt's name).
function Mail:FocusName()
    local box=_G.SendMailNameEditBox
    local page=_G.SendMailFrame
    if not box or not page or not page:IsVisible() then return end
    box:SetFocus()
    if box.HighlightText then box:HighlightText() end
end
function Mail:HookRemember()
    local box=_G.SendMailNameEditBox
    if not box or self.remember then return end
    -- The name as the mail goes out (the game empties the box after sending).
    if type(SendMail)=="function" then hooksecurefunc("SendMail",function(name) Mail.sending=name end) end
    -- Opening the send page (the Send Mail tab, or the mailbox opening on it).
    if _G.SendMailFrame and _G.SendMailFrame.HookScript then
        _G.SendMailFrame:HookScript("OnShow",function() C_Timer.After(0,function() Mail:FillName(); Mail:FocusName() end) end)
    end
    local b=CreateFrame("Button",nil,box); b:SetSize(18,18); self.remember=b
    b:SetFrameLevel((box:GetFrameLevel() or 1)+3)
    b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetAllPoints(); b.icon:SetTexture("Interface\\Icons\\INV_Letter_15")
    if FT.RoundIcon then FT:RoundIcon(b.icon) end
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
    b:SetScript("OnClick",function()
        local s=self:Settings(); s.mailRemember=not self:RememberOn()
        if s.mailRemember then
            -- A name already typed is the one to keep.
            local typed=plain(box:GetText()); if typed and typed~="" then self:SaveName(typed) else self:FillName() end
        end
        self:Refresh()
        if GameTooltip:IsOwned(b) and b:GetScript("OnEnter") then b:GetScript("OnEnter")(b) end
    end)
    FT:Tooltip(b,function() return self:RememberOn() and "Remember last name: On" or "Remember last name: Off" end,
        function() return self:RememberOn() and "The name you last sent mail to stays in the To: box, ready for the next mail. Click to turn off."
            or "Click to keep the name you last sent mail to in the To: box, for sending several mails." end)
    self:Refresh()
end
-- Alt + click an item in your bags while writing a mail (Ctrl + click is
-- the game's dressing room, so it opened too): every stack of it
-- goes on the letter (10 stacks of Mithril Ore in one click), as many as fit.
-- Soulbound and locked items (Item lock) are left out. Left or right click.
-- Setting: System > Loot, merchant and mail > "Mailbox: Alt + click mails all" (on).
function Mail:AllOn() return FT.dbReady and self:Settings().mailAll~=false end
local function sendOpen() return _G.SendMailFrame and _G.SendMailFrame:IsVisible() end
function Mail:AttachAll(button)
    if not (self:AllOn() and sendOpen()) then return end
    if not (IsAltKeyDown and IsAltKeyDown()) or (IsShiftKeyDown and IsShiftKeyDown()) or (IsControlKeyDown and IsControlKeyDown()) then return end
    if not (C_Container and C_Container.GetContainerItemInfo and C_Container.PickupContainerItem and ClickSendMailItemButton and GetSendMailItem) then return end
    if GetCursorInfo and GetCursorInfo() then return end
    local okB,bag=pcall(button.GetBagID,button); local okS,slot=pcall(button.GetID,button)
    if not (okB and okS and type(bag)=="number" and type(slot)=="number") then return end
    local ok,first=pcall(C_Container.GetContainerItemInfo,bag,slot)
    if not ok or type(first)~="table" or (issecretvalue and issecretvalue(first.itemID)) then return end
    local id=first.itemID; if type(id)~="number" then return end
    local lock=FT.modules.ItemLock
    if lock and lock.On and lock:On() and lock:Has(id) then return end
    if first.isBound then FT:Toast("Soulbound: it can't be mailed.",3); return end
    -- Free places on the letter.
    local free={}
    for i=1,(ATTACHMENTS_MAX_SEND or 12) do
        local okI,name=pcall(GetSendMailItem,i)
        if okI and not name then free[#free+1]=i end
    end
    -- Every stack of it: the clicked one first.
    local stacks={{bag,slot}}
    for b=0,(tonumber(NUM_TOTAL_EQUIPPED_BAG_SLOTS) or tonumber(NUM_BAG_SLOTS) or 4) do
        local okN,n=pcall(C_Container.GetContainerNumSlots,b)
        for s=1,(okN and type(n)=="number" and n or 0) do
            if not (b==bag and s==slot) then
                local okC,info=pcall(C_Container.GetContainerItemInfo,b,s)
                if okC and type(info)=="table" and info.itemID==id and not info.isBound and not info.isLocked then stacks[#stacks+1]={b,s} end
            end
        end
    end
    local added,count=0,0
    for i,place in ipairs(stacks) do
        local at=free[i]; if not at then break end
        local okC,info=pcall(C_Container.GetContainerItemInfo,place[1],place[2])
        if okC and type(info)=="table" and not info.isLocked then
            pcall(C_Container.PickupContainerItem,place[1],place[2])
            pcall(ClickSendMailItemButton,at)
            if GetCursorInfo and GetCursorInfo() then ClearCursor(); break end
            added=added+1; count=count+(tonumber(info.stackCount) or 1)
        end
    end
    local name=first.itemName or (first.hyperlink and first.hyperlink:match("%[(.-)%]")) or "it"
    local left=#stacks-added
    if added==0 then FT:Toast(#free==0 and "The letter is full." or "Nothing could be added.",3)
    else FT:Toast(count.." "..name.." added"..(left>0 and (" ("..left.." stack"..(left==1 and "" or "s").." didn't fit)") or "")..".",3) end
end
local hookedButtons=setmetatable({},{__mode="k"})
function Mail:HookBagButtons()
    local function frame(f)
        -- Closed bags hand out empty slots: only look at open ones.
        if not f or type(f.EnumerateValidItems)~="function" or not f:IsShown() then return end
        for _,b in f:EnumerateValidItems() do
            if type(b)=="table" and not hookedButtons[b] and b.HookScript then
                hookedButtons[b]=true
                b:HookScript("OnClick",function(owner) if Mail:AllOn() and sendOpen() then pcall(Mail.AttachAll,Mail,owner) end end)
            end
        end
    end
    frame(_G.ContainerFrameCombinedBags)
    for i=1,13 do frame(_G["ContainerFrame"..i]) end
    if not self.bagShowHooked then
        self.bagShowHooked=true
        local function watch(f) if f and f.HookScript then f:HookScript("OnShow",function() if Mail:AllOn() and sendOpen() then C_Timer.After(0,function() Mail:HookBagButtons() end) end end) end end
        watch(_G.ContainerFrameCombinedBags)
        for i=1,13 do watch(_G["ContainerFrame"..i]) end
    end
end
FT:RegisterModule("MailAlts",Mail)
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN"); events:RegisterEvent("MAIL_SHOW"); events:RegisterEvent("MAIL_SEND_SUCCESS")
events:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_LOGIN" then C_Timer.After(2,function() if FT.dbReady then Mail:Apply() end end)
    elseif event=="MAIL_SEND_SUCCESS" then
        if Mail.sending then Mail:SaveName(Mail.sending); Mail.sending=nil end
        -- After the game has emptied the send page.
        C_Timer.After(.1,function() Mail:FillName(); Mail:FocusName() end)
    else
        if Mail:On() then Mail:Hook(); Mail:Refresh() end
        if Mail:GoldOn() then Mail:HookGold() end
        if FT.dbReady then Mail:HookRemember(); Mail:FillName(); C_Timer.After(0,function() Mail:FocusName() end) end
        if Mail:AllOn() then Mail:HookBagButtons() end
    end
end)
