local _,FT=...
-- Roll results (System > Quests and loot rolls > Roll results, on by
-- default): under the game's own loot roll window, a list with every
-- player's choice and roll so far. It belongs to that window,
-- so it goes away with it when you have rolled (1.15: no window of its own).
-- The sample (System page) shows a copy of the roll window with a list.
-- Everything comes from the game's own loot messages in chat (read with the
-- game's own wording, so any language works). Lines the game hides in a fight
-- are skipped. Nothing is clicked or rolled for you.
local R={cards={},order={}}
local WIDTH,HEIGHT=277,67
local ROW=16
local MAX_ROWS=10
local KEEP=8 -- seconds a finished card stays
local MAX_CARDS=4
local TOAST="Interface\\LootFrame\\LootToast"
local ICONS={
    need="Interface\\Buttons\\UI-GroupLoot-Dice-Up",
    greed="Interface\\Buttons\\UI-GroupLoot-Coin-Up",
    de="Interface\\Buttons\\UI-GroupLoot-DE-Up",
    transmog="Interface\\Buttons\\UI-GroupLoot-Coin-Up",
    pass="Interface\\Buttons\\UI-GroupLoot-Pass-Up",
}
local RANK={need=1,greed=2,transmog=3,de=4,pass=5}
local function secret(v) return issecretvalue and issecretvalue(v) end
function R:Settings()
    local s=FT.modules.LootRoll and FT.modules.LootRoll:Settings() or {}
    if type(s.results)~="boolean" then s.results=true end
    return s
end
-- The game's message formats as patterns. Every capture is sorted by what it
-- looks like (an item link, a number or a name), so the order of the words
-- in any language doesn't matter.
-- The game puts a "[Loot]" history link in front of each line ("|HlootHistory:
-- 123|h[Loot]|h: Lars has selected Need for: ..."); its number is no roll.
local function stripHistory(t) return (t:gsub("^|HlootHistory:[^|]*|h.-|h:%s*","")) end
local function toPattern(fmt)
    if type(fmt)~="string" or fmt=="" then return nil end
    local p=fmt:gsub("^|HlootHistory:%%d|h.-|h:%s*","")
    -- Mark the slots first (also %1$s), then make the rest plain text.
    p=p:gsub("%%%d%$([sd])","\001%1"):gsub("%%([sd])","\001%1")
    p=p:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])","%%%1")
    p=p:gsub("\001d","(%%d+)"):gsub("\001s","(.-)")
    return "^"..p.."$"
end
local KINDS={
    -- Your own first: "You passed on" must not read as a player called "You".
    {"LOOT_ROLL_YOU_WON","won",true},{"LOOT_ROLL_NEED_SELF","need",true},{"LOOT_ROLL_GREED_SELF","greed",true},
    {"LOOT_ROLL_DISENCHANT_SELF","de",true},{"LOOT_ROLL_TRANSMOG_SELF","transmog",true},
    {"LOOT_ROLL_PASSED_SELF_AUTO","pass",true},{"LOOT_ROLL_PASSED_SELF","pass",true},
    {"LOOT_ROLL_ROLLED_NEED_ROLE_BONUS","need"},{"LOOT_ROLL_ROLLED_NEED","need"},{"LOOT_ROLL_ROLLED_GREED","greed"},
    {"LOOT_ROLL_ROLLED_DE","de"},{"LOOT_ROLL_ROLLED_TRANSMOG","transmog"},
    {"LOOT_ROLL_ALL_PASSED","allpass"},
    {"LOOT_ROLL_PASSED_AUTO_FEMALE","pass"},{"LOOT_ROLL_PASSED_AUTO","pass"},
    {"LOOT_ROLL_NEED","need"},{"LOOT_ROLL_GREED","greed"},{"LOOT_ROLL_DISENCHANT","de"},{"LOOT_ROLL_TRANSMOG","transmog"},
    {"LOOT_ROLL_PASSED","pass"},{"LOOT_ROLL_WON","won"},
}
function R:Patterns()
    if self.patterns then return self.patterns end
    local list={}
    for _,k in ipairs(KINDS) do
        local pat=toPattern(rawget(_G,k[1]))
        if pat then list[#list+1]={pat=pat,kind=k[2],self=k[3]} end
    end
    self.patterns=list
    return list
end
-- One loot message: kind, player, item link, roll (or nil).
function R:Parse(msg)
    if type(msg)~="string" or secret(msg) then return end
    msg=stripHistory(msg)
    for _,p in ipairs(self:Patterns()) do
        local caps={msg:match(p.pat)}
        if #caps>0 then
            local item,roll,player
            for _,c in ipairs(caps) do
                if c:find("|H",1,true) or c:find("%[") then item=item or c
                elseif c:match("^%d+$") then roll=roll or tonumber(c)
                elseif c~="" then player=player or c end
            end
            if item then
                if p.self then player=UnitName and UnitName("player") end
                return p.kind,player,item,roll
            end
        end
    end
end
local function itemName(link) return type(link)=="string" and (link:match("%[(.-)%]") or link) or nil end
-- Class colors for the players in your group.
function R:ClassOf(name)
    if type(name)~="string" then return end
    local short=name:match("^([^%-]+)") or name
    local units={"player"}
    if IsInRaid and IsInRaid() then for i=1,40 do units[#units+1]="raid"..i end
    else for i=1,4 do units[#units+1]="party"..i end end
    for _,u in ipairs(units) do
        local ok,n=pcall(UnitName,u)
        if ok and not secret(n) and n==short then
            local ok2,_,class=pcall(UnitClass,u)
            if ok2 and not secret(class) then return class end
        end
    end
end
local function qualityColor(q)
    local cm=rawget(_G,"ColorManager")
    if cm and cm.GetColorDataForItemQuality then
        local ok,c=pcall(cm.GetColorDataForItemQuality,q)
        if ok and type(c)=="table" and c.r then return c.r,c.g,c.b end
    end
    local c=ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if c then return c.r,c.g,c.b end
    return 1,1,1
end
local function borderAtlas(t,q)
    local cm=rawget(_G,"ColorManager")
    if cm and cm.GetAtlasDataForLootBorderItemQuality then
        local ok,a=pcall(cm.GetAtlasDataForLootBorderItemQuality,q)
        if ok and a and pcall(t.SetAtlas,t,a) then return end
    end
    local names={[2]="green",[3]="blue",[4]="purple",[5]="orange"}
    if not pcall(t.SetAtlas,t,"loottoast-itemborder-"..(names[q] or "green")) then t:SetTexture(nil) end
end
-- Where the cards sit: just left of the game's loot rolls (they follow when
-- you move those), stacking upward.
function R:Holder()
    if self.holder then return self.holder end
    local h=CreateFrame("Frame","ForeverToolsRollResults",UIParent)
    h:SetSize(WIDTH,10); h:SetFrameStrata("DIALOG")
    self.holder=h
    self:Anchor()
    return h
end
function R:Anchor()
    local h=self.holder; if not h then return end
    h:ClearAllPoints()
    if self.demoAnchor then h:SetFrameStrata("FULLSCREEN_DIALOG"); h:SetPoint("BOTTOMLEFT",self.demoAnchor,"BOTTOMLEFT",0,0); return end
    h:SetFrameStrata("DIALOG")
    local container=GroupLootContainer
    if container and container.GetLeft and container:GetLeft() then h:SetPoint("BOTTOMRIGHT",container,"BOTTOMLEFT",-12,0)
    else h:SetPoint("BOTTOM",UIParent,"BOTTOM",-(WIDTH/2+12),200) end
end
function R:NewCard()
    local f=CreateFrame("Button",nil,self:Holder())
    f:SetSize(WIDTH,HEIGHT)
    -- The game's loot roll frame: its background and border from the same picture.
    f.bg=f:CreateTexture(nil,"BACKGROUND"); f.bg:SetTexture(TOAST); f.bg:SetTexCoord(0.28222656,0.55273438,0.30859375,0.57031250)
    f.bg:SetPoint("TOPLEFT"); f.bg:SetSize(WIDTH,HEIGHT)
    f.border=f:CreateTexture(nil,"BORDER"); f.border:SetTexture(TOAST); f.border:SetTexCoord(0.00097656,0.28027344,0.4375,0.734375)
    f.border:SetSize(286,76); f.border:SetPoint("CENTER",f.bg,"CENTER")
    f.icon=f:CreateTexture(nil,"ARTWORK"); f.icon:SetSize(34,34); f.icon:SetPoint("TOPLEFT",f.bg,"TOPLEFT",10,-11)
    f.iconBorder=f:CreateTexture(nil,"OVERLAY"); f.iconBorder:SetSize(42,42); f.iconBorder:SetPoint("CENTER",f.icon,"CENTER",0,-2)
    f.name=f:CreateFontString(nil,"ARTWORK","GameFontNormal"); f.name:SetSize(140,30); f.name:SetJustifyH("LEFT"); f.name:SetJustifyV("MIDDLE")
    f.name:SetPoint("TOPLEFT",f.bg,"TOPLEFT",60,-9)
    if f.name.SetWordWrap then f.name:SetWordWrap(true) end
    -- Right side: who leads (or won) and with what.
    f.lead=f:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall"); f.lead:SetPoint("TOPRIGHT",f.bg,"TOPRIGHT",-12,-14); f.lead:SetWidth(76); f.lead:SetJustifyH("RIGHT")
    f.leadIcon=f:CreateTexture(nil,"ARTWORK"); f.leadIcon:SetSize(22,22); f.leadIcon:SetPoint("TOPRIGHT",f.lead,"BOTTOMRIGHT",0,-2)
    f.leadRoll=f:CreateFontString(nil,"ARTWORK","GameFontNormalLarge"); f.leadRoll:SetPoint("RIGHT",f.leadIcon,"LEFT",-4,0)
    -- The game's timer bar, yellow on black, along the bottom.
    f.timer=CreateFrame("StatusBar",nil,f); f.timer:SetSize(190,8); f.timer:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",3,2)
    f.timer:SetStatusBarTexture("Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar"); f.timer:SetStatusBarColor(1,1,0)
    local tbg=f.timer:CreateTexture(nil,"BACKGROUND"); tbg:SetAllPoints(); tbg:SetColorTexture(0,0,0,1)
    f.timer:SetMinMaxValues(0,1); f.timer:SetValue(0)
    -- Everyone's choice and roll, under the card.
    f.list=CreateFrame("Frame",nil,f); f.list:SetPoint("TOPLEFT",f,"BOTTOMLEFT",6,2); f.list:SetPoint("TOPRIGHT",f,"BOTTOMRIGHT",-6,2)
    f.list.bg=f.list:CreateTexture(nil,"BACKGROUND"); f.list.bg:SetAllPoints(); f.list.bg:SetColorTexture(0,0,0,.72)
    f.list.line=f.list:CreateTexture(nil,"BORDER"); f.list.line:SetHeight(1); f.list.line:SetPoint("BOTTOMLEFT"); f.list.line:SetPoint("BOTTOMRIGHT")
    f.rows={}
    f:SetScript("OnEnter",function(owner)
        if not owner.link then return end
        GameTooltip:SetOwner(owner,"ANCHOR_RIGHT"); pcall(GameTooltip.SetHyperlink,GameTooltip,owner.link); GameTooltip:Show()
    end)
    f:SetScript("OnLeave",function() GameTooltip:Hide() end)
    f:RegisterForClicks("LeftButtonUp","RightButtonUp")
    f:SetScript("OnClick",function(owner,button)
        if button=="RightButton" then R:Remove(owner.key); return end
        if owner.link and HandleModifiedItemClick then pcall(HandleModifiedItemClick,owner.link) end
    end)
    f:SetScript("OnUpdate",function(owner)
        if owner.ends then
            local left=owner.ends-(GetTime and GetTime() or 0)
            owner.timer:SetValue(math.max(0,left))
            if left<=0 then owner.ends=owner.loop and (GetTime and GetTime() or 0)+owner.loop or nil end
        end
    end)
    local fade=f:CreateAnimationGroup(); local a=fade:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0); a:SetDuration(.6)
    fade:SetScript("OnFinished",function() R:Remove(f.key) end)
    f.fade=fade
    return f
end
function R:Row(f,i)
    local r=f.rows[i]
    if r then return r end
    r={}
    r.icon=f.list:CreateTexture(nil,"ARTWORK"); r.icon:SetSize(14,14)
    r.name=f.list:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall"); r.name:SetJustifyH("LEFT"); r.name:SetWidth(170)
    if r.name.SetWordWrap then r.name:SetWordWrap(false) end
    r.roll=f.list:CreateFontString(nil,"ARTWORK","GameFontNormalSmall"); r.roll:SetJustifyH("RIGHT"); r.roll:SetWidth(40)
    r.hi=f.list:CreateTexture(nil,"BACKGROUND",nil,1); r.hi:SetColorTexture(1,.82,0,.14); r.hi:SetHeight(ROW)
    f.rows[i]=r
    return r
end
-- The card for an item (made when its roll starts, or at the first message).
function R:Card(link,rollID)
    local key=itemName(link); if not key then return end
    local f=self.cards[key]
    if not f then
        -- Too many: the oldest finished one goes first, else the oldest.
        if #self.order>=MAX_CARDS then
            local drop=self.order[1]
            for _,k in ipairs(self.order) do if self.cards[k] and self.cards[k].done then drop=k; break end end
            self:Remove(drop)
        end
        f=table.remove(self.pool or {}) or self:NewCard()
        f.key=key; f.rolls={}; f.done=nil; f.winner=nil; f.ends=nil; f.rollID=nil; f.allPassed=nil; f.link=nil; f.doneToken=nil
        f:SetAlpha(1); f.fade:Stop()
        self.cards[key]=f; self.order[#self.order+1]=key
    end
    f.link=link or f.link
    if rollID then f.rollID=rollID end
    self:Fill(f)
    return f
end
function R:Fill(f)
    local name,icon,quality,count
    if f.rollID and GetLootRollItemInfo then
        local ok,tex,n,c,q=pcall(GetLootRollItemInfo,f.rollID)
        if ok and not secret(n) and n then icon,name,count,quality=tex,n,c,q end
    end
    if not name and f.link then
        name=itemName(f.link)
        local get=C_Item and C_Item.GetItemInfo or GetItemInfo
        if get then local ok,_,_,q,_,_,_,_,_,_,tex=pcall(get,f.link); if ok then quality=quality or q; icon=icon or tex end end
        if not icon and C_Item and C_Item.GetItemIconByID then local id=tonumber(f.link:match("item:(%d+)")); if id then icon=C_Item.GetItemIconByID(id) end end
    end
    if f.preview then name,icon,quality=f.preview.name,f.preview.icon,f.preview.quality end
    quality=tonumber(quality) or 2
    f.icon:SetTexture(icon or 134400)
    borderAtlas(f.iconBorder,quality)
    local r,g,b=qualityColor(quality)
    f.name:SetText((name or "?")..((count and count>1) and (" x"..count) or "")); f.name:SetTextColor(r,g,b)
    f.border:SetVertexColor(r,g,b); f.list.line:SetColorTexture(r,g,b,.6)
end
-- Rows: need first (highest roll on top), then greed, disenchant, passes.
function R:Draw(f)
    local list={}
    for player,v in pairs(f.rolls) do list[#list+1]={player=player,choice=v.choice,roll=v.roll} end
    table.sort(list,function(a,b)
        if (a.player==f.winner)~=(b.player==f.winner) then return a.player==f.winner end
        local ra,rb=RANK[a.choice] or 9,RANK[b.choice] or 9
        if ra~=rb then return ra<rb end
        if (a.roll or -1)~=(b.roll or -1) then return (a.roll or -1)>(b.roll or -1) end
        return a.player<b.player
    end)
    -- Beside the game's window: the best 4, and how many more.
    local most=f.side and 8 or MAX_ROWS
    local shown=math.min(#list,most)
    for i,r in ipairs(f.rows) do if i>shown then r.icon:Hide(); r.name:Hide(); r.roll:Hide(); r.hi:Hide() end end
    for i=1,shown do
        local e=list[i]; local r=self:Row(f,i)
        local y=-4-(i-1)*ROW
        if f.side then y=-8-(i-1)*(ROW+2) end
        r.icon:ClearAllPoints(); r.icon:SetPoint("TOPLEFT",f.list,"TOPLEFT",f.side and 10 or 6,y-1); r.icon:SetTexture(ICONS[e.choice] or ICONS.pass); r.icon:Show()
        r.icon:SetDesaturated(e.choice=="pass")
        r.name:ClearAllPoints(); r.name:SetPoint("LEFT",r.icon,"RIGHT",6,0); r.name:SetWidth(f.side and math.max(140,((f.owner and f.owner:GetWidth()) or 260)-100) or 170)
        local class=self:ClassOf(e.player); local c=class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        local short=e.player:match("^([^%-]+)") or e.player
        r.name:SetText(short..(e.player==f.winner and "  |cffffd100won|r" or "")); r.name:SetTextColor(c and c.r or .9,c and c.g or .9,c and c.b or .9); r.name:Show()
        r.roll:ClearAllPoints(); r.roll:SetPoint("TOPRIGHT",f.list,"TOPRIGHT",f.side and -26 or -8,y); r.roll:SetText(e.roll and tostring(e.roll) or (e.choice=="pass" and "Pass" or "")); r.roll:Show()
        r.roll:SetTextColor(e.choice=="pass" and .5 or 1,e.choice=="pass" and .5 or .82,e.choice=="pass" and .5 or 0)
        r.hi:ClearAllPoints(); r.hi:SetPoint("TOPLEFT",f.list,"TOPLEFT",0,y+1); r.hi:SetPoint("TOPRIGHT",f.list,"TOPRIGHT",0,y+1); r.hi:SetShown(e.player==f.winner)
    end
    if f.side then
        local extra=#list-shown
        f.list.more:SetText(extra>0 and ("+"..extra.." more") or "")
        f.list:SetHeight(shown>0 and (shown*(ROW+2)+14+(extra>0 and 12 or 0)) or 1)
        f.has=shown>0
        f.list:SetShown(f.has and not f.closed or false)
        return
    end
    f.list:SetHeight(shown>0 and (shown*ROW+8) or 1); f.list:SetShown(shown>0)
    -- The lead on the card: the winner, else the best roll so far.
    local lead=list[1]
    if lead and lead.choice~="pass" then
        local short=lead.player:match("^([^%-]+)") or lead.player
        f.lead:SetText(f.winner and ("|cffffd100"..short.."|r") or short); f.leadIcon:SetTexture(ICONS[lead.choice]); f.leadIcon:Show()
        f.leadRoll:SetText(lead.roll and tostring(lead.roll) or "")
    elseif f.allPassed then f.lead:SetText("|cff9d9d9dAll passed|r"); f.leadIcon:Hide(); f.leadRoll:SetText("")
    else f.lead:SetText(""); f.leadIcon:Hide(); f.leadRoll:SetText("") end
    self:Layout()
end
function R:Layout()
    local y=0
    for i=#self.order,1,-1 do
        local f=self.cards[self.order[i]]
        -- Only once someone has chosen: before that the game's own roll
        -- window shows the same item, and an empty copy beside it confused.
        if f and not (next(f.rolls or {}) or f.allPassed or f.preview) then f:Hide()
        elseif f then
            f:ClearAllPoints(); f:SetPoint("BOTTOMLEFT",self:Holder(),"BOTTOMLEFT",0,y+((f.list:IsShown() and f.list:GetHeight()) or 0)); f:Show()
            y=y+HEIGHT+((f.list:IsShown() and f.list:GetHeight()) or 0)+8
        end
    end
end
function R:Remove(key)
    local f=key and self.cards[key]; if not f then return end
    self.cards[key]=nil
    for i,k in ipairs(self.order) do if k==key then table.remove(self.order,i); break end end
    f:Hide(); f.fade:Stop(); f.preview=nil; f.loop=nil
    self.pool=self.pool or {}; self.pool[#self.pool+1]=f
    self:Layout()
end
function R:Finish(f)
    f.done=true; f.ends=nil; f.timer:SetValue(0)
    local token={}; f.doneToken=token
    C_Timer.After(KEEP,function() if f.doneToken==token and self.cards[f.key]==f then f.fade:Play() end end)
end
-- The rolls of each item, by item name (also before its window opens).
R.items={}
function R:Item(link)
    local key=itemName(link); if not key then return end
    local it=self.items[key]
    if not it then it={rolls={},link=link}; self.items[key]=it end
    return it,key
end
-- The game's roll window showing this roll, if one is open.
function R:GameFrame(rollID)
    if not rollID then return end
    for i=1,4 do
        local f=_G["GroupLootFrame"..i]
        if f and f.rollID==rollID and f:IsShown() then return f end
    end
end
-- The list beside a roll window (made once per window, shown with it).
local sideLists=setmetatable({},{__mode="k"})
function R:SideList(owner)
    if sideLists[owner] then return sideLists[owner] end
    -- 1.15: under the game's window, in its look (dark slate inside a
    -- border in the item's quality color). Always there once someone has
    -- chosen; the X hides it for this roll.
    local f={rows={},owner=owner}
    f.list=CreateFrame("Frame",nil,owner,BackdropTemplateMixin and "BackdropTemplate" or nil)
    f.list:SetPoint("TOPLEFT",owner,"BOTTOMLEFT",4,1); f.list:SetPoint("TOPRIGHT",owner,"BOTTOMRIGHT",-4,1)
    if f.list.SetBackdrop then
        f.list:SetBackdrop({bgFile="Interface\\Tooltips\\UI-Tooltip-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
        f.list:SetBackdropColor(.06,.06,.08,.94)
    end
    f.list.more=f.list:CreateFontString(nil,"ARTWORK","GameFontDisableSmall"); f.list.more:SetPoint("BOTTOMRIGHT",-12,6)
    local okX,x=pcall(CreateFrame,"Button",nil,f.list,"UIPanelCloseButton")
    if not okX or not x then x=CreateFrame("Button",nil,f.list) end
    x:SetSize(20,20); x:SetPoint("TOPRIGHT",0,0)
    x:SetScript("OnClick",function() f.closed=true; f.list:Hide() end)
    if FT.Tooltip then FT:Tooltip(x,"Hide","Hide the rolls for this item.") end
    f.list.close=x
    f.side=true
    sideLists[owner]=f
    -- The window is used again for the next item: show that item's rolls.
    owner:HookScript("OnShow",function(w) f.closed=nil; R:Paint(w) end)
    return f
end
-- Draw the rolls of the item this window is showing.
function R:Paint(owner,it)
    if not owner then return end
    if not it then
        local ok,link=pcall(GetLootRollItemLink,owner.rollID)
        if not ok or secret(link) or not link then if sideLists[owner] then sideLists[owner].list:Hide() end; return end
        it=self.items[itemName(link)]
    end
    local f=self:SideList(owner)
    if not (it and next(it.rolls)) or not self:Settings().results then f.list:Hide(); return end
    f.rolls,f.winner=it.rolls,it.winner
    if f.list.SetBackdropBorderColor then
        local ok,_,_,_,q=pcall(GetLootRollItemInfo,owner.rollID)
        local rr,gg,bb=qualityColor((ok and type(q)=="number" and not secret(q)) and q or 2)
        f.list:SetBackdropBorderColor(rr,gg,bb,1)
    end
    self:Draw(f)
end
function R:OnLoot(msg)
    if not self:Settings().results then return end
    local kind,player,link,roll=self:Parse(msg); if not kind then return end
    local it=self:Item(link); if not it then return end
    if kind=="allpass" then it.allPassed=true
    elseif kind=="won" then if player then it.winner=player; it.rolls[player]=it.rolls[player] or {choice="need"} end
    elseif player then
        local v=it.rolls[player] or {}; it.rolls[player]=v
        v.choice=kind; if roll then v.roll=roll end
    end
    -- Over: forget it in a minute (the window is gone by then anyway).
    if kind=="won" or kind=="allpass" then local key=itemName(link); C_Timer.After(60,function() if R.items[key]==it then R.items[key]=nil end end) end
    self:Paint(self:GameFrame(it.rollID),it)
    -- The sample shows the same list.
end
function R:OnStart(rollID,rollTime)
    if not self:Settings().results or not GetLootRollItemLink then return end
    local ok,link=pcall(GetLootRollItemLink,rollID); if not ok or secret(link) or not link then return end
    local it=self:Item(link); if not it then return end
    it.rollID=rollID
    -- The game opens its window in the same moment: paint once it's there.
    C_Timer.After(0,function() R:Paint(R:GameFrame(rollID),it) end)
end
-- Sample cards to see the look and place (System page button): one roll
-- still going, one won, one everyone passed. They stay until you turn the
-- sample off.
local SAMPLES={
    {key="[Sample roll]",name="Blade of the Sample",icon="Interface\\Icons\\INV_Sword_27",quality=3,
        rolls=function(me) return {[me]={choice="need",roll=87},["Lasthing"]={choice="need",roll=42},["Mordak"]={choice="greed",roll=96},["Sylvie"]={choice="pass"},["Brann"]={choice="greed"}} end},
}
function R:Preview(on)
    if on==nil then on=not self.previewOn end
    for _,sample in ipairs(SAMPLES) do self:Remove(itemName(sample.key)) end
    self.previewOn=on and true or nil
    if not on then return end
    self:Anchor()
    local me=UnitName and UnitName("player") or "You"
    for i=#SAMPLES,1,-1 do
        local sample=SAMPLES[i]
        local f=self:Card(sample.key)
        if f then
            f.preview=sample; f.rolls={}; f.winner=nil; f.allPassed=nil
            local side=self:SideList(f); side.closed=nil; side.rolls=sample.rolls(me); side.winner=sample.winner and me or nil
            if side.list.SetBackdropBorderColor then side.list:SetBackdropBorderColor(qualityColor(sample.quality or 3)) end
            if sample.winner or sample.allPassed then f.done=true; f.ends=nil; f.timer:SetValue(0)
            else f.timer:SetMinMaxValues(0,60); f.ends=(GetTime and GetTime() or 0)+42; f.loop=60 end
            self:Fill(f); self:Draw(f); self:Draw(side)
        end
    end
end
-- What's new "Show me": the sample roll inside the What's new box.
function R:WhatsNewDemo(body,on)
    self.demoAnchor=on and body or nil
    self:Holder(); self:Anchor()
    self:Preview(on and true or false)
    return WIDTH,HEIGHT+104
end
function R:Apply()
    if not self:Settings().results then
        self.previewOn=nil; self.items={}
        for i=1,4 do local w=_G["GroupLootFrame"..i]; if w and sideLists[w] then sideLists[w].list:Hide() end end
    end
    if not self:Settings().results then for _,k in ipairs({unpack(self.order)}) do self:Remove(k) end end
end
FT.RollResults=R
local events=CreateFrame("Frame")
for _,e in ipairs({"CHAT_MSG_LOOT","START_LOOT_ROLL"}) do pcall(events.RegisterEvent,events,e) end
events:SetScript("OnEvent",function(_,event,a,b)
    if not FT.dbReady then return end
    if event=="CHAT_MSG_LOOT" then pcall(R.OnLoot,R,a)
    elseif event=="START_LOOT_ROLL" then pcall(R.OnStart,R,a,b) end
end)
