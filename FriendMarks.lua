local _,FT=...
-- Marked group players (1.12.1; PvP > Marked group players). Mark players on
-- your own side you'd rather not group or trade with (a ninja looter, a
-- scammer): a warning card when one joins your group, invites you or opens a
-- trade with you, until you click it away, and a line on their tooltip.
--   * Sharing stays inside your group and your guild, and only between
--     ForeverTools users. When someone joins your group, ForeverTools asks
--     the other users there (and your guild, if you share with it) whether
--     they marked that player; they answer you alone (a whisper only addons
--     read). Nobody is ever told about a mark on themselves, and nothing
--     shows in chat.
--   * What others share is kept only while you play (never saved), and only
--     answers to your own questions are taken.
--   * Your notes are shared too (you are told so when writing one); keep
--     them short and fair.
--   * Light: a question when the group changes (at most every few seconds),
--     nothing on a timer.
local M={shared={},asked={},warned={},replied={},pending={}}
local PREFIX="FTMARKS"
local CATEGORIES={
    {"ninja","Ninja looter","Took loot they shouldn't have."},
    {"toxic","Toxic","Rude, harassing or ruining the group."},
    {"leaver","Leaver / AFK","Left mid-run or stood around."},
    {"scam","Scammer","Tried to trick you in a trade or deal."},
    {"other","Other","Something else: say what in the note."},
}
local CAT_NAME={}; for _,c in ipairs(CATEGORIES) do CAT_NAME[c[1]]=c[2] end
local NOTE_MAX=60
local function now() return GetTime and GetTime() or 0 end
local function stamp() return time and time() or 0 end
local function plain(v) return v~=nil and not (issecretvalue and issecretvalue(v)) end
local function text(v) if plain(v) and type(v)=="string" and v~="" then return v end end
local function clean(s) s=tostring(s or ""):gsub("[|\n\r;]",""):gsub("^%s+",""):gsub("%s+$",""); return s:sub(1,NOTE_MAX) end
function M:Settings()
    if type(FT.db.friendMarks)~="table" then FT.db.friendMarks={} end
    local s=FT.db.friendMarks
    for _,k in ipairs({"enabled","onJoin","onInvite","onTrade","shareGroup","shareGuild","others","tooltip","sound"}) do
        if type(s[k])~="boolean" then s[k]=true end
    end
    if type(s.x)~="number" or type(s.y)~="number" then s.x,s.y=nil,nil end
    return s
end
-- Your marks: account data, on all your characters (not in profiles).
function M:Marks()
    if type(FT.db.friendMarkList)~="table" then FT.db.friendMarkList={} end
    return FT.db.friendMarkList
end
-- "Name-Surname" (WoW: Forever's second name), else "Name-ruleset".
local function ruleset() local B=FT.Bags; return (B and B.Ruleset and B:Ruleset()) or text(GetRealmName and GetRealmName()) or "?" end
function M:Key(name,surname)
    if not text(name) then return nil end
    return name.."-"..(text(surname) or ruleset())
end
function M:Full(m) return (m.name or "?")..((text(m.surname) and (" "..m.surname)) or "") end
function M:Read(unit)
    if type(unit)~="string" or not UnitExists(unit) then return nil end
    local okp,isPlayer=pcall(UnitIsPlayer,unit); if not okp or not plain(isPlayer) or not isPlayer then return nil end
    local okf,friend=pcall(UnitIsFriend,"player",unit); if not okf or not plain(friend) or not friend then return nil end
    local ok,name,surname=pcall(UnitName,unit); if not ok or not text(name) then return nil end
    if UnitIsUnit and UnitIsUnit(unit,"player") then return nil end
    local _,class=UnitClass(unit); local level=UnitLevel and UnitLevel(unit)
    local guild=GetGuildInfo and GetGuildInfo(unit)
    return {name=name,surname=text(surname),class=plain(class) and class or nil,level=plain(level) and level or nil,guild=text(guild)}
end
-- A mark for this name: yours, or what others in your group/guild shared.
-- Invites only give a first name: then any surname matches.
function M:Find(name,surname)
    local marks=self:Marks()
    local key=surname~="*" and self:Key(name,surname)
    local own=key and marks[key]
    if not own and (surname=="*" or not surname) then
        for _,m in pairs(marks) do if type(m)=="table" and m.name==name then own=m; break end end
    end
    local shared=key and self.shared[key]
    if not shared and (surname=="*" or not surname) then
        for k,v in pairs(self.shared) do if k:match("^(.-)%-")==name then shared=v; break end end
    end
    return own,shared
end
-- Marking ----------------------------------------------------------------
function M:Mark(info,cat,note)
    local key=self:Key(info.name,info.surname); if not key then return end
    local marks=self:Marks()
    local m=marks[key] or {added=stamp()}
    marks[key]=m
    m.name=info.name; m.surname=info.surname; m.class=info.class or m.class; m.level=info.level or m.level; m.guild=info.guild or m.guild
    m.cat=CAT_NAME[cat] and cat or "other"; m.note=(note and note~="") and clean(note) or nil
    -- You are with them now: no warning for this group.
    self.warned["join:"..key]=true
    self:RefreshPage()
    FT:Toast("Marked "..self:Full(m)..": "..CAT_NAME[m.cat]..".",3)
    return key
end
function M:Unmark(key) self:Marks()[key]=nil; self:RefreshPage() end
-- The mark window: a reason (one click) and a short note.
function M:Dialog()
    if self.dialog then return self.dialog end
    local f=CreateFrame("Frame","ForeverToolsFriendMark",UIParent)
    self.dialog=f
    f:SetSize(380,300); f:SetPoint("CENTER",0,120); f:SetFrameStrata("FULLSCREEN_DIALOG"); f:SetToplevel(true)
    f:EnableMouse(true); f:SetClampedToScreen(true); f:SetMovable(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
    FT:Panel(f); FT:MeterSkin(f,32)
    f.title=f:CreateFontString(nil,"OVERLAY","GameFontNormalMed1"); f.title:SetPoint("TOPLEFT",12,-9); f.title:SetText("Mark player")
    f.who=FT:Label(f,"",15,true); f.who:SetPoint("TOPLEFT",16,-44)
    f.cats={}
    for i,c in ipairs(CATEGORIES) do
        local b=FT:QuietButton(f,c[2],170,28)
        b:SetPoint("TOPLEFT",16+((i-1)%2)*178,-70-math.floor((i-1)/2)*32)
        b:SetScript("OnClick",function() f.cat=c[1]; self:PaintDialog() end)
        FT:Tooltip(b,c[2],c[3])
        f.cats[i]=b; b.cat=c[1]
    end
    local noteLabel=FT:Label(f,"Note (optional):",12); noteLabel:SetPoint("TOPLEFT",16,-172)
    f.note=CreateFrame("EditBox",nil,f,"InputBoxTemplate"); f.note:SetSize(340,26); f.note:SetPoint("TOPLEFT",22,-190)
    f.note:SetAutoFocus(false); f.note:SetMaxLetters(NOTE_MAX); if f.note.SetFont then f.note:SetFont(FT.bodyFont,13,"") end
    f.note:SetScript("OnEscapePressed",function(box) box:ClearFocus() end)
    f.warn=FT:Label(f,"Your reason and note are shared with ForeverTools users in your group and guild (when sharing is on). Keep it short and fair.",11)
    f.warn:SetPoint("TOPLEFT",16,-222); f.warn:SetWidth(348); f.warn:SetJustifyH("LEFT"); f.warn:SetTextColor(1,.75,.35)
    f.save=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); f.save:SetSize(160,26); f.save:SetText("Mark")
    f.cancel=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); f.cancel:SetSize(160,26); f.cancel:SetText(CANCEL or "Cancel")
    f.save:SetPoint("BOTTOMRIGHT",f,"BOTTOM",-6,14); f.cancel:SetPoint("BOTTOMLEFT",f,"BOTTOM",6,14)
    f.save:SetScript("OnClick",function()
        if not f.cat then FT:Toast("Pick a reason first.",2); return end
        self:Mark(f.info,f.cat,f.note:GetText()); f:Hide()
    end)
    f.cancel:SetScript("OnClick",function() f:Hide() end)
    FT:AddClose(f,function() f:Hide() end,2)
    if UISpecialFrames then table.insert(UISpecialFrames,"ForeverToolsFriendMark") end
    f:Hide()
    return f
end
function M:PaintDialog()
    local f=self.dialog
    for _,b in ipairs(f.cats) do FT:SetSelected(b,b.cat==f.cat) end
    local s=self:Settings()
    f.warn:SetShown(s.shareGroup or s.shareGuild)
end
function M:Ask(info)
    if not info or not info.name then return end
    if InCombatLockdown() then FT:Toast("Mark them after the fight.",3); return end
    local f=self:Dialog()
    f.info=info
    local m=self:Marks()[self:Key(info.name,info.surname)]
    f.cat=m and m.cat or nil
    f.who:SetText(self:Full(info)); f.title:SetText(m and "Change mark" or "Mark player")
    f.note:SetText(m and m.note or "")
    self:PaintDialog(); f:Show()
end
function M:MarkUnit(unit)
    local info=self:Read(unit)
    if not info then FT:Toast("Target a player on your side to mark them.",3); return end
    self:Ask(info)
end
function M:AskName()
    FT:AskText("Mark a player on your side by name (Name, or Name Surname):","",function(value)
        local name,surname=tostring(value or ""):match("^%s*(%S+)%s*(.-)%s*$")
        if not text(name) or name:find("[|;]") then FT:Toast("Write one player name.",3); return end
        self:Ask({name=name,surname=text(surname)})
    end,60)
end
-- The warning card ---------------------------------------------------------
local ROWS=4
local WIDTH=230
function M:Card()
    if self.card then return self.card end
    local f=CreateFrame("Button","ForeverToolsFriendMarkAlert",UIParent)
    self.card=f
    f:SetFrameStrata("HIGH"); f:SetClampedToScreen(true); f:SetSize(WIDTH,40); f.ftNaturalWidth=WIDTH
    FT:Panel(f); FT:Paint(f,{.05,.035,.02,.92},{1,.55,.15,.95})
    f.icon=f:CreateTexture(nil,"ARTWORK"); f.icon:SetSize(26,26); f.icon:SetPoint("TOPLEFT",6,-6)
    f.icon:SetTexture("Interface\\Icons\\Ability_Warrior_Disarm"); f.icon:SetTexCoord(.07,.93,.07,.93)
    if FT.RoundIcon then FT:RoundIcon(f.icon) end
    f.title=FT:Label(f,"",13,true); f.title:SetPoint("TOPLEFT",f.icon,"TOPRIGHT",7,1); f.title:SetJustifyH("LEFT"); f.title:SetTextColor(1,.65,.25)
    f.title:SetShadowColor(0,0,0,1); f.title:SetShadowOffset(1,-1)
    f.hint=FT:Label(f,"Click to close",10); f.hint:SetPoint("TOPRIGHT",-8,-8); f.hint:SetTextColor(.6,.55,.45)
    f.lines={}
    for i=1,ROWS*2 do
        local l=FT:Label(f,"",11); l:SetJustifyH("LEFT"); l:SetShadowColor(0,0,0,1); l:SetShadowOffset(1,-1)
        if l.SetWordWrap then l:SetWordWrap(false) end
        f.lines[i]=l
    end
    f:RegisterForClicks("LeftButtonUp","RightButtonUp")
    f:SetScript("OnClick",function() if not self.moving then self.list={}; f:Hide() end end)
    f:SetMovable(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function() if FT.AlertStack and FT.AlertStack:DragStart("friendMark") then return end; if self.moving and not self:InStack() and not InCombatLockdown() then f:StartMoving() end end)
    f:SetScript("OnDragStop",function()
        if FT.AlertStack and FT.AlertStack:DragStop("friendMark") then return end
        f:StopMovingOrSizing()
        local x,y=f:GetCenter(); local s=self:Settings()
        if x and y then s.x,s.y=x,y end
        self:Position()
    end)
    f:Hide()
    return f
end
function M:InStack() return FT.AlertStack and FT.AlertStack:Holds("friendMark") or false end
function M:Position()
    local f=self:Card(); local s=self:Settings()
    if FT.AlertStack then
        if FT.AlertStack:Place("friendMark",f) then return end
        FT.AlertStack:Release(f)
    end
    f:SetScale(1); f:ClearAllPoints()
    if s.x and s.y then f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",s.x,s.y) else f:SetPoint("CENTER",UIParent,"CENTER",0,230) end
end
function M:ResetPosition() local s=self:Settings(); s.x,s.y=nil,nil; self:Position() end
local function classColored(name,class)
    local c=class and (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS or {})[class]
    if c and c.r then return string.format("|cff%02x%02x%02x%s|r",c.r*255,c.g*255,c.b*255,name) end
    return name
end
local TITLES={join="Marked player in your group",invite="Marked player invites you",trade="Marked player wants to trade"}
-- entry: {name,surname,class,cat,note,by={names}|nil (you), why=join|invite|trade}
function M:Draw()
    local f=self:Card()
    local list=self.list or {}
    local n=math.min(#list,ROWS)
    local why=list[1] and list[1].why or "join"
    local same=true; for i=2,n do if list[i].why~=why then same=false end end
    f.title:SetText(same and (TITLES[why]..(n>1 and (" ("..n..")") or "")) or ("Marked players ("..n..")"))
    local width=math.max(WIDTH,f:GetWidth() or WIDTH)
    local y=-24
    for i=1,ROWS*2 do f.lines[i]:Hide() end
    for i=1,n do
        local e=list[i]
        local a,b=f.lines[i*2-1],f.lines[i*2]
        a:ClearAllPoints(); a:SetPoint("TOPLEFT",39,y); a:SetWidth(width-48)
        a:SetText(classColored(self:Full(e),e.class).."  |cffff8c4a"..(CAT_NAME[e.cat] or "Marked").."|r"); a:Show()
        local by=e.by and ("by "..table.concat(e.by,", ")) or ("by you"..(e.alsoBy and (", "..table.concat(e.alsoBy,", ")) or ""))
        b:ClearAllPoints(); b:SetPoint("TOPLEFT",39,y-13); b:SetWidth(width-48)
        b:SetText((e.note and ("|cffe0d4bd\""..e.note.."\"|r  ") or "").."|cff9a8f7c"..by..(why~=e.why and (" · "..(e.why=="invite" and "invite" or e.why=="trade" and "trade" or "group")) or "").."|r"); b:Show()
        y=y-30
    end
    -- Wide enough for the longest line (a long note, several "by" names):
    -- nothing is cut off. Never narrower than before.
    local widest=f.title.GetUnboundedStringWidth and f.title:GetUnboundedStringWidth() or f.title:GetStringWidth() or 0
    for i=1,n*2 do
        local l=f.lines[i]
        local w=l.GetUnboundedStringWidth and l:GetUnboundedStringWidth() or l:GetStringWidth()
        if type(w)=="number" and w>widest then widest=w end
    end
    local fit=math.max(WIDTH,math.min(460,math.ceil(widest)+48))
    for i=1,n*2 do f.lines[i]:SetWidth(fit-48) end
    f:SetWidth(fit); f.ftNaturalWidth=fit
    f:SetHeight(-y+6)
    if FT.AlertStack and FT.AlertStack.Layout and f:IsShown() then pcall(FT.AlertStack.Layout,FT.AlertStack) end
end
function M:Warn(entry)
    self.list=self.list or {}
    for _,e in ipairs(self.list) do if e.key==entry.key and e.why==entry.why then e.by=entry.by or e.by; e.note=entry.note or e.note; self:Draw(); return end end
    table.insert(self.list,1,entry)
    while #self.list>ROWS do table.remove(self.list) end
    self:Draw()
    local f=self:Card()
    if not f:IsShown() then self:Position(); f:Show() elseif self:InStack() then FT.AlertStack:Layout() end
    if self:Settings().sound and PlaySound and SOUNDKIT then pcall(PlaySound,SOUNDKIT.RAID_WARNING or 8959,"Master") end
end
-- Whether to warn about this player now, and what to show.
function M:Consider(info,why)
    local s=self:Settings()
    if not s.enabled then return end
    if (why=="join" and not s.onJoin) or (why=="invite" and not s.onInvite) or (why=="trade" and not s.onTrade) then return end
    local own,shared=self:Find(info.name,info.surname)
    if shared and not s.others then shared=nil end
    if not own and not shared then return end
    local key=self:Key(info.name,info.surname~="*" and info.surname or nil)
    local tag=why..":"..(key or info.name)
    -- Group joins once per group; invites and trades at most once a minute.
    local last=self.warned[tag]
    if last and (why=="join" or (type(last)=="number" and now()-last<60)) then
        if not (shared and not self.warned[tag..":shared"]) then return end
    end
    self.warned[tag]=why=="join" and true or now()
    if shared then self.warned[tag..":shared"]=true end
    local entry={key=key,why=why,name=info.name,surname=info.surname~="*" and info.surname or (own and own.surname),class=info.class or (own and own.class)}
    if own then entry.cat=own.cat; entry.note=own.note end
    if shared then
        local names={}
        for who,v in pairs(shared) do names[#names+1]=who; if not own then entry.cat=entry.cat or v.cat; entry.note=entry.note or v.note end end
        table.sort(names)
        entry.by=own and nil or names
        if own then entry.by=nil; entry.alsoBy=names end
    end
    self:Warn(entry)
end
-- Your group --------------------------------------------------------------
function M:GroupUnits()
    local out={}
    local raid=IsInRaid and IsInRaid()
    local n=GetNumGroupMembers and GetNumGroupMembers() or 0
    if not plain(n) or type(n)~="number" then return out end
    for i=1,math.min(raid and n or n-1,40) do out[#out+1]=(raid and "raid" or "party")..i end
    return out
end
function M:CheckGroup()
    if not self:Settings().enabled then return end
    if not (IsInGroup and IsInGroup()) then
        -- Left the group: next time everyone is new again.
        for k in pairs(self.warned) do if k:find("^join:") then self.warned[k]=nil end end
        self.members=nil
        return
    end
    local members,new={},{}
    for _,unit in ipairs(self:GroupUnits()) do
        local info=self:Read(unit)
        if info then
            local key=self:Key(info.name,info.surname)
            members[key]=info
            if not (self.members and self.members[key]) then new[#new+1]=key end
            self:Consider(info,"join")
        end
    end
    self.members=members
    if #new>0 then self:Query(new) end
end
-- Sharing -----------------------------------------------------------------
local function groupChannel()
    if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and not (LE_PARTY_CATEGORY_HOME and IsInGroup(LE_PARTY_CATEGORY_HOME)) then return "INSTANCE_CHAT" end
    if IsInRaid and IsInRaid() then return "RAID" end
    if IsInGroup and IsInGroup() then return "PARTY" end
end
local function send(msg,channel,target)
    if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) or not channel then return end
    pcall(C_ChatInfo.SendAddonMessage,PREFIX,msg,channel,target)
end
-- Ask the other ForeverTools users (group, and guild when shared) about
-- these players. Answers come back to you alone.
function M:Query(keys)
    local s=self:Settings()
    if not s.others then return end
    local t=now()
    for _,k in ipairs(keys) do self.pending[k]=t end
    if self.queryAt and t-self.queryAt<3 then
        -- Many joins at once: one question a few seconds later.
        if not self.queryLater then self.queryLater=true; C_Timer.After(3,function() self.queryLater=nil; self:SendQuery() end) end
        return
    end
    self:SendQuery()
end
function M:SendQuery()
    local keys={}
    local t=now()
    for k,at in pairs(self.pending) do if t-at<10 then keys[#keys+1]=k end; self.pending[k]=nil end
    if #keys==0 then return end
    self.queryAt=t
    local chunk={}
    local function flush()
        if #chunk==0 then return end
        local msg="Q|"..table.concat(chunk,";")
        local g=groupChannel(); if g then send(msg,g) end
        if IsInGuild and IsInGuild() then send(msg,"GUILD") end
        chunk={}
    end
    for _,k in ipairs(keys) do
        self.asked[k]=t
        if #table.concat(chunk,";")+#k>220 then flush() end
        chunk[#chunk+1]=k
    end
    flush()
end
local function short(sender) return Ambiguate and Ambiguate(sender,"none") or (tostring(sender):match("^[^-]+")) end
function M:OnMessage(msg,channel,sender)
    if type(msg)~="string" or not text(sender) then return end
    local who=short(sender)
    local me=UnitName("player"); if who==me then return end
    local s=self:Settings()
    if not s.enabled then return end
    local kind,rest=msg:match("^(%u)|(.*)$")
    if kind=="Q" then
        local guild=channel=="GUILD"
        if (guild and not s.shareGuild) or (not guild and not s.shareGroup) then return end
        local marks=self:Marks()
        local t=now()
        for key in rest:gmatch("[^;]+") do
            local m=marks[key]
            if not m and key:sub(-2)=="-*" then local name=key:sub(1,-3); for _,v in pairs(marks) do if type(v)=="table" and v.name==name then m=v; break end end end
            -- Never tell anyone about a mark on themselves.
            local name=key:match("^(.-)%-")
            if m and name~=who then
                local tag=who.."|"..key
                if not self.replied[tag] or t-self.replied[tag]>60 then
                    self.replied[tag]=t
                    send("M|"..key.."|"..(m.cat or "other").."|"..(m.note or ""),"WHISPER",sender)
                end
            end
        end
    elseif kind=="M" and channel=="WHISPER" then
        if not s.others then return end
        local key,cat,note=rest:match("^([^|]+)|([^|]*)|?(.*)$")
        if not key then return end
        -- Only answers to our own questions.
        local asked=self.asked[key]
        if not asked or now()-asked>120 then return end
        self.shared[key]=self.shared[key] or {}
        self.shared[key][who]={cat=CAT_NAME[cat] and cat or "other",note=(note~="" and clean(note)) or nil}
        -- Warn now if they are here (group, trade) or just invited you.
        local name,surname=key:match("^(.-)%-(.*)$")
        local info=self.members and self.members[key]
        if info then self:Consider(info,"join")
        elseif self.inviteFrom and (self.inviteFrom==name) then self:Consider({name=name,surname="*"},"invite")
        elseif self.tradeWith and self.tradeWith==key then self:Consider({name=name,surname=surname~="*" and surname or nil},"trade") end
    end
end
-- Invites and trades ------------------------------------------------------
function M:Invited(inviter)
    if not text(inviter) then return end
    local name=short(inviter)
    self.inviteFrom=name
    self:Consider({name=name,surname="*"},"invite")
    -- Your guild may know them (you are not grouped with them yet).
    local s=self:Settings()
    if s.others and IsInGuild and IsInGuild() then
        local key=name.."-*"; self.asked[key]=now(); send("Q|"..key,"GUILD")
    end
end
function M:Trade()
    local info=self:Read("npc") or self:Read("NPC")
    if not info then return end
    local key=self:Key(info.name,info.surname)
    self.tradeWith=key
    self:Consider(info,"trade")
    if not (self.members and self.members[key]) then self:Query({key}) end
end
-- Tooltip line --------------------------------------------------------------
function M:TooltipLine(tip)
    local s=self:Settings()
    if not s.enabled or not s.tooltip or tip~=GameTooltip then return end
    local ok,_,unit=pcall(tip.GetUnit,tip)
    if not ok or not plain(unit) or type(unit)~="string" then return end
    local info=self:Read(unit); if not info then return end
    local own,shared=self:Find(info.name,info.surname)
    if shared and not s.others then shared=nil end
    if own then tip:AddLine("Marked: "..(CAT_NAME[own.cat] or "Marked")..(own.note and (" · "..own.note) or ""),1,.55,.15,true)
    elseif shared then
        local names={}; local first
        for who,v in pairs(shared) do names[#names+1]=who; first=first or v end
        tip:AddLine("Marked by "..table.concat(names,", ")..": "..(CAT_NAME[first.cat] or "Marked")..(first.note and (" · "..first.note) or ""),1,.55,.15,true)
    else return end
    tip:Show()
end
-- Right-click menus: "Mark player" on players of your own side.
function M:HookMenus()
    if self.menusHooked or not Menu or not Menu.ModifyMenu then return end
    self.menusHooked=true
    for _,tag in ipairs({"MENU_UNIT_PARTY","MENU_UNIT_RAID_PLAYER","MENU_UNIT_PLAYER","MENU_UNIT_TARGET","MENU_UNIT_FOCUS","MENU_UNIT_FRIEND"}) do
        pcall(Menu.ModifyMenu,tag,function(_,root,context)
            if not self:Settings().enabled then return end
            local info
            local unit=context and context.unit
            if plain(unit) and type(unit)=="string" then info=self:Read(unit)
            elseif context and text(context.name) then
                local name,surname=context.name:match("^(%S+)%s*(.-)$")
                info={name=name,surname=text(surname)}
            end
            if not info or not info.name then return end
            local key=self:Key(info.name,info.surname); local marked=self:Marks()[key]~=nil
            root:CreateDivider()
            root:CreateButton(marked and "Change or remove mark (ForeverTools)" or "Mark player (ForeverTools)",function()
                if marked and IsShiftKeyDown and IsShiftKeyDown() then self:Unmark(key) else self:Ask(info) end
            end)
        end)
    end
end
-- Preview -----------------------------------------------------------------
function M:SetPreview(on)
    if FT.AlertStack and FT.AlertStack:Grouped("friendMark",on,function(v) self:ShowPreview(v) end) then self:RefreshPage(); return end
    self:ShowPreview(on)
end
function M:ShowPreview(on)
    self.preview=on and true or nil
    self.moving=self.preview
    local f=self:Card()
    if on then
        self.saved=self.list
        self.list={{key="a",why="join",name="Big",surname="Tonka",class="WARRIOR",cat="ninja",note="Rolled need on everything in RFC"},{key="b",why="join",name="Shady",surname="Dealer",class="ROGUE",cat="scam",by={"Krilar","Mira"}}}
        self:Draw(); self:Position(); f:Show()
    else
        self.list=self.saved; self.saved=nil
        f:Hide(); if self.list and #self.list>0 then self:Draw(); self:Position(); f:Show() end
    end
    self:RefreshPage()
end
function M:SetMoving(on) self:SetPreview(on) end
function M:Apply()
    local s=self:Settings()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix and not self.prefixed then self.prefixed=true; pcall(C_ChatInfo.RegisterAddonMessagePrefix,PREFIX) end
    local ev=self.events
    for _,event in ipairs({"GROUP_ROSTER_UPDATE","PARTY_INVITE_REQUEST","TRADE_SHOW","TRADE_CLOSED","CHAT_MSG_ADDON"}) do
        if s.enabled then pcall(ev.RegisterEvent,ev,event) else pcall(ev.UnregisterEvent,ev,event) end
    end
    if s.enabled then self:HookMenus(); self:CheckGroup() elseif self.card and not self.preview then self.list={}; self.card:Hide() end
    if self.card then self:Position() end
    self:RefreshPage()
end
-- Settings page (PvP > Marked group players) ------------------------------
local page={}
M.page=page
local ROW=44
function M:RefreshPage()
    local p=self.page
    if not p or not p.frame then return end
    local s=self:Settings()
    p.toggle.label:SetText("Warnings about marked group players: "..(s.enabled and "On" or "Off")); FT:SetSelected(p.toggle,s.enabled)
    local function on(b,label,v) b.label:SetText(label..": "..(v and "On" or "Off")); FT:SetSelected(b,v); b:SetAlpha(s.enabled and 1 or .5) end
    on(p.join,"When they join your group",s.onJoin); on(p.invite,"When they invite you",s.onInvite); on(p.trade,"When they trade with you",s.onTrade)
    on(p.shareGroup,"Share with your group",s.shareGroup); on(p.shareGuild,"Share with your guild",s.shareGuild)
    on(p.others,"Warn me about others' marks",s.others); on(p.tipButton,"Show on their tooltip",s.tooltip)
    local inStack=self:InStack()
    on(p.stack,"In the alert stack",inStack)
    local keys={}
    for key,m in pairs(self:Marks()) do if type(m)=="table" then keys[#keys+1]=key end end
    table.sort(keys,function(a,b) return (self:Marks()[a].added or 0)>(self:Marks()[b].added or 0) end)
    local w=p.content:GetWidth()
    for i,key in ipairs(keys) do
        local m=self:Marks()[key]
        local r=p.rows[i]
        if not r then
            r=CreateFrame("Frame",nil,p.content); r:SetSize(w,ROW-4); p.rows[i]=r
            r.icon=r:CreateTexture(nil,"ARTWORK"); r.icon:SetSize(28,28); r.icon:SetPoint("LEFT",4,0); if FT.RoundIcon then FT:RoundIcon(r.icon) end
            r.name=FT:Label(r,"",14); r.name:SetPoint("TOPLEFT",40,-3); r.name:SetWidth(w-250); r.name:SetJustifyH("LEFT")
            r.meta=FT:Label(r,"",11); r.meta:SetPoint("TOPLEFT",40,-21); r.meta:SetWidth(w-250); r.meta:SetJustifyH("LEFT"); r.meta:SetTextColor(.72,.66,.55)
            if r.meta.SetWordWrap then r.meta:SetWordWrap(false); r.name:SetWordWrap(false) end
            r.remove=FT:QuietButton(r,"Remove",108,28,"delete"); r.remove:SetPoint("RIGHT",-2,0)
            FT:Tooltip(r.remove,"Remove mark","No more warnings about this player.")
            r.edit=FT:QuietButton(r,"Change",96,28,"INV_Misc_Note_01"); r.edit:SetPoint("RIGHT",r.remove,"LEFT",-6,0)
            FT:Tooltip(r.edit,"Change","Change the reason or note.")
        end
        r:ClearAllPoints(); r:SetPoint("TOPLEFT",0,-(i-1)*ROW)
        r.icon:SetTexture(m.class and ("Interface\\Icons\\ClassIcon_"..m.class:sub(1,1)..m.class:sub(2):lower()) or "Interface\\Icons\\INV_Misc_QuestionMark")
        r.name:SetText(classColored(self:Full(m),m.class).."  |cffff8c4a"..(CAT_NAME[m.cat] or "Marked").."|r")
        local B=FT.Bags
        r.meta:SetText((m.note and ("\""..m.note.."\" · ") or "").."marked "..(B and B.Ago and B:Ago(m.added) or "").." ago")
        r.remove:SetScript("OnClick",function() self:Unmark(key) end)
        r.edit:SetScript("OnClick",function() self:Ask({name=m.name,surname=m.surname,class=m.class}) end)
        r:Show()
    end
    for i=#keys+1,#p.rows do p.rows[i]:Hide() end
    p.content:SetHeight(math.max(1,#keys*ROW))
    p.none:SetShown(#keys==0)
    FT:RefreshPreview(p.frame)
end
function M:Refresh() self:RefreshPage() end
function M:Change(fn) local s=self:Settings(); fn(s); if not s.enabled then s.enabled=true end; self:Apply() end
function page:Open()
    if not self.frame then
        local hub=FT.HubOf and FT:HubOf("FriendMarks")
        local w=hub and hub.width or 540
        local frame=FT:Window("ForeverToolsFriendMarks","Marked group players",w,640); self.frame=frame
        FT:PageInfo(frame,"Marked group players","Players on your side you'd rather not group or trade with (a ninja looter, a scammer). You get a warning card when one joins your group, invites you or opens a trade, until you click it away.\n\nShared only with ForeverTools users in your group and your guild, never with the player you marked. Marks others share are kept only while you play.\n\nMark: right-click a player (portrait, party or raid frame, a name in chat), Mark my target, or Mark by name. These are not your enemy marks (Marked players).")
        self.toggle=FT:AccentButton(frame,"",w-48,32,"Ability_Warrior_Disarm"); self.toggle:SetPoint("TOPLEFT",24,-62)
        self.toggle:SetScript("OnClick",function() local s=M:Settings(); s.enabled=not s.enabled; M:Apply() end)
        FT:Tooltip(self.toggle,"Marked group players","Warn me when a player I or my group/guild marked joins, invites me or trades with me.")
        self.previewButton=FT:TopPreview(frame,self.toggle,{get=function() return M.preview==true end,set=function(on) M:SetPreview(on) end})
        local half=(w-54)/2
        local y=-102
        local function pair(a,b)
            a:SetPoint("TOPLEFT",24,y); if b then b:SetPoint("LEFT",a,"RIGHT",6,0) end; y=y-36
        end
        local function toggle(icon,title,tip,key)
            local b=FT:QuietButton(frame,"",half,30,icon)
            b:SetScript("OnClick",function() M:Change(function(s) s[key]=not s[key] end) end)
            FT:Tooltip(b,title,tip)
            return b
        end
        self.join=toggle("Spell_Holy_PrayerOfHealing","When they join your group","A warning when a marked player is in your group or joins it.","onJoin")
        self.invite=toggle("INV_Letter_15","When they invite you","A warning when a marked player invites you to a group, before you accept.","onInvite")
        pair(self.join,self.invite)
        self.trade=toggle("INV_Misc_Coin_02","When they trade with you","A warning when a marked player opens a trade with you.","onTrade")
        self.tipButton=toggle("tooltip","Show on their tooltip","\"Marked\", the reason and the note on their tooltip.","tooltip")
        pair(self.trade,self.tipButton)
        self.shareGroup=toggle("Spell_Holy_PrayerOfHealing02","Share with your group","ForeverTools users in your group are told about your marks on players in it (reason and note). Never the player you marked.","shareGroup")
        self.shareGuild=toggle("INV_Shirt_GuildTabard_01","Share with your guild","ForeverTools users in your guild are told when they group with, are invited by or trade with a player you marked (reason and note).","shareGuild")
        pair(self.shareGroup,self.shareGuild)
        self.others=toggle("Spell_Holy_SearingLight","Warn me about others' marks","A warning when another ForeverTools user in your group or guild marked the player. Kept only while you play.","others")
        self.stack=FT:QuietButton(frame,"",half,30,"Spell_ChargePositive")
        self.stack:SetScript("OnClick",function() FT.AlertStack:SetMember("friendMark",not M:InStack()); M:Position(); M:RefreshPage() end)
        FT:Tooltip(self.stack,"In the alert stack","On: the warning shows with ForeverTools' other alerts (On-screen info > Alert stack). Off: a card of its own that you move yourself.")
        pair(self.others,self.stack)
        local mark=FT:QuietButton(frame,"Mark my target",half,32,"add")
        mark:SetScript("OnClick",function() M:MarkUnit("target") end)
        FT:Tooltip(mark,"Mark my target","Mark the player on your side you are targeting.")
        local byName=FT:QuietButton(frame,"Mark by name",half,32,"INV_Misc_Note_04")
        byName:SetScript("OnClick",function() M:AskName() end)
        FT:Tooltip(byName,"Mark by name","Write a player's name to mark them, also when they are not here.")
        y=y-6; pair(mark,byName)
        local scroll=CreateFrame("ScrollFrame","ForeverToolsFriendMarksScroll",frame,"UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT",24,y-4); scroll:SetPoint("BOTTOMRIGHT",-40,20)
        self.content=CreateFrame("Frame",nil,scroll); self.content:SetSize(w-72,1); scroll:SetScrollChild(self.content)
        if FT.AutoHideScrollBar then FT:AutoHideScrollBar(scroll) end
        self.rows={}
        self.none=FT:Label(frame,"No marked group players yet.",12); self.none:SetPoint("TOPLEFT",24,y-10); self.none:SetTextColor(.66,.59,.48)
        FT:Sections(frame,{{"Warn me",self.join},{"Sharing",self.shareGroup},{"Your marks",mark}})
        frame:HookScript("OnHide",function() if M.preview then M:SetPreview(false) end end)
    end
    M:RefreshPage(); self.frame:Show()
end
function page:Refresh() M:RefreshPage() end
function page:Settings() return M:Settings() end
function page:Apply() M:Apply() end
FT:RegisterModule("FriendMarks",page)
FT.FriendMarks=M
if FT.AlertStack then FT.AlertStack:Register({key="friendMark",label="Marked group players",order=5,icon="Ability_Warrior_Disarm",
    frame=function() return M:Card() end, moved=function() return M:Settings().x~=nil end,
    used=function() return M:Settings().enabled end,
    preview=function(on) M:ShowPreview(on) end,
    left=function() M:Position() end})
end
M.events=CreateFrame("Frame")
M.events:RegisterEvent("PLAYER_LOGIN")
M.events:SetScript("OnEvent",function(_,event,a,b,c,d)
    if not FT.dbReady then return end
    if event=="PLAYER_LOGIN" then
        M:Apply()
        if TooltipDataProcessor and Enum and Enum.TooltipDataType then TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit,function(tip) M:TooltipLine(tip) end) end
        return
    end
    if event=="GROUP_ROSTER_UPDATE" then FT:Coalesce("friendMarksRoster",function() M:CheckGroup() end,.5)
    elseif event=="PARTY_INVITE_REQUEST" then M:Invited(a)
    elseif event=="TRADE_SHOW" then M:Trade()
    elseif event=="TRADE_CLOSED" then M.tradeWith=nil
    elseif event=="CHAT_MSG_ADDON" then if a==PREFIX then M:OnMessage(b,c,d) end end
end)
