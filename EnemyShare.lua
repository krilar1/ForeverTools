-- Shared enemy marks (1.12.1): the enemy players you mark go to the
-- ForeverTools users in your guild and on your friends list (only if you
-- turn sharing on). When one of them sees that player they get the enemy
-- alert in purple, with your name and your reason.
--
-- What is sent: the player's name, surname, class, level and your reason.
-- Nothing else, and only as addon messages to your guild or to online
-- friends. What others share is kept in its own list: it never goes into
-- your own marks, your seen list or your PvP stats.
local _,FT=...
local S={queue={},replied={},roster={},friends={}}
local PREFIX="FTEMARKS"
local KEEP=30*24*3600      -- a shared mark is forgotten after 30 days unless sent again
local SYNC_MAX=50          -- marks sent back when someone logs in (newest first)
local NOTE_MAX=60
local function now() return GetTime and GetTime() or 0 end
local function stamp() return time and time() or 0 end
local function plain(v) return v~=nil and not (issecretvalue and issecretvalue(v)) end
local function text(v) if plain(v) and type(v)=="string" and v~="" then return v end end
local function clean(s,max) s=tostring(s or ""):gsub("[|\n\r]",""):gsub("^%s+",""):gsub("%s+$",""); return s:sub(1,max or NOTE_MAX) end
local function short(sender) return Ambiguate and Ambiguate(sender,"none") or (tostring(sender):match("^[^-]+")) end
local CLASSES={WARRIOR=1,PALADIN=1,HUNTER=1,ROGUE=1,PRIEST=1,SHAMAN=1,MAGE=1,WARLOCK=1,DRUID=1}
local function E() return FT.Enemies end
-- Settings live with the other enemy settings (FT.db.enemies):
-- shareGuild / shareFriends (off) and shared (marks from others, on).
function S:Settings() return E():Settings() end
-- Marks others shared with you: {[key]={name,realm,class,level,note,by,via,at,seen,hidden}}.
function S:List()
    if type(FT.db.enemyShared)~="table" then FT.db.enemyShared={} end
    return FT.db.enemyShared
end
function S:Sharing() local s=self:Settings(); return s.shareGuild or s.shareFriends end
local function keyOf(name,realm)
    if not name then return end
    if realm and realm~="" then return name.."-"..realm end
    return "~"..name:lower()
end
-- A shared mark for this player (none when hidden, too old, or turned off).
function S:Find(info)
    if not info or not info.name then return end
    local s=self:Settings()
    if not s.shared then return end
    local list=self:List()
    local e=E()
    local m=list[e:Key(info)] or list["~"..info.name:lower()]
    if not m or m.hidden then return end
    if stamp()-(m.at or 0)>KEEP then return end
    return m
end
-- "Krilar: Camped me in Duskwood" (or just "Marked by Krilar").
function S:Reason(m)
    if not m then return end
    if m.note then return (m.by or "?")..": "..m.note end
    return "Marked by "..(m.by or "?")
end
function S:ViaText(m) return m and m.via=="friend" and "friend" or "guild" end
-- Sending ------------------------------------------------------------------
-- A few messages a second, so a big list or many friends never trip the
-- game's limit on addon messages.
local function pump()
    local item=table.remove(S.queue,1)
    if item and C_ChatInfo and C_ChatInfo.SendAddonMessage then pcall(C_ChatInfo.SendAddonMessage,PREFIX,item[1],item[2],item[3]) end
    if #S.queue>0 then C_Timer.After(.25,pump) else S.pumping=nil end
end
local function send(msg,channel,target)
    if not channel then return end
    S.queue[#S.queue+1]={msg,channel,target}
    if not S.pumping then S.pumping=true; C_Timer.After(0,pump) end
end
-- Online friends (characters on your friends list).
function S:OnlineFriends()
    local out={}
    local F=C_FriendList
    local n=F and F.GetNumFriends and F.GetNumFriends() or 0
    for i=1,n do
        local ok,info=pcall(F.GetFriendInfoByIndex,i)
        if ok and type(info)=="table" and info.connected and text(info.name) then out[#out+1]=info.name end
    end
    return out
end
function S:IsFriend(who)
    local F=C_FriendList
    if F and F.IsFriend and text(who) then
        local ok,yes=pcall(F.IsFriend,who); if ok and yes then return true end
    end
    for _,name in ipairs(self:OnlineFriends()) do if short(name)==who then return true end end
    return false
end
-- Guild members by name; read again at most every 30 s.
function S:IsGuildmate(who)
    if not (IsInGuild and IsInGuild()) then return false end
    if not self.rosterAt or now()-self.rosterAt>30 then
        self.rosterAt=now(); self.roster={}
        local n=GetNumGuildMembers and GetNumGuildMembers() or 0
        for i=1,n do local name=GetGuildRosterInfo and GetGuildRosterInfo(i); if text(name) then self.roster[short(name)]=true end end
    end
    return self.roster[who]==true
end
-- Where to send to: guild, and each online friend (once, not twice for a
-- friend who is also in the guild).
function S:Broadcast(msg)
    local s=self:Settings()
    local guild=s.shareGuild and IsInGuild and IsInGuild()
    if guild then send(msg,"GUILD") end
    if s.shareFriends then
        for _,name in ipairs(self:OnlineFriends()) do
            local who=short(name)
            if not (guild and self:IsGuildmate(who)) then send(msg,"WHISPER",name) end
        end
    end
end
local function markMessage(m)
    return "A|"..(m.name or "").."|"..(m.realm or "").."|"..(m.class or "").."|"..(tonumber(m.level) or 0).."|"..clean(m.note)
end
-- One of your marks was added, changed or removed (called by the marks code).
function S:Changed(key)
    if not FT.dbReady or not self:Sharing() then return end
    FT:Coalesce("enemyShare:"..tostring(key),function()
        local m=E():Marks()[key]
        if m and m.name then self:Broadcast(markMessage(m))
        else
            local name,realm=tostring(key):match("^(.-)%-(.*)$")
            if not name then name=tostring(key):match("^~(.+)$"); realm="" end
            if name then self:Broadcast("R|"..name.."|"..(realm or "")) end
        end
    end,1)
end
-- Ask for the marks of guildies and friends (on login, and when you turn
-- the list on). They answer with a whisper each.
function S:RequestSync()
    if not FT.dbReady or not self:Settings().shared then return end
    if self.syncAt and now()-self.syncAt<60 then return end
    self.syncAt=now()
    if IsInGuild and IsInGuild() then send("S","GUILD") end
    for _,name in ipairs(self:OnlineFriends()) do send("S","WHISPER",name) end
end
-- Your marks to one person, newest first.
function S:SendAll(target)
    local list={}
    for _,m in pairs(E():Marks()) do if type(m)=="table" and m.name then list[#list+1]=m end end
    table.sort(list,function(a,b) return (a.added or 0)>(b.added or 0) end)
    for i=1,math.min(#list,SYNC_MAX) do send(markMessage(list[i]),"WHISPER",target) end
end
-- Receiving ----------------------------------------------------------------
function S:OnMessage(msg,channel,sender)
    if type(msg)~="string" or not text(sender) then return end
    local who=short(sender)
    if who==UnitName("player") then return end
    local s=self:Settings()
    -- Who is it: guild (guild channel, or a guildie whispering) or a friend.
    local via
    if channel=="GUILD" then via="guild"
    elseif channel=="WHISPER" then
        if self:IsGuildmate(who) then via="guild" elseif self:IsFriend(who) then via="friend" end
    end
    if not via then return end
    local kind,rest=msg:match("^(%u)|?(.*)$")
    if kind=="S" then
        -- Answer only where you share, and once per person every 5 minutes.
        if not ((via=="guild" and s.shareGuild) or (via=="friend" and s.shareFriends)) then return end
        local last=self.replied[who]
        if last and now()-last<300 then return end
        self.replied[who]=now()
        self:SendAll(sender)
    elseif kind=="A" then
        if not s.shared then return end
        local name,realm,class,level,note=rest:match("^([^|]*)|([^|]*)|([^|]*)|([^|]*)|?(.*)$")
        name=name and clean(name,24)
        if not name or name=="" or name:find("[%s<>]") then return end
        realm=clean(realm,24)
        -- Never a mark on yourself.
        if name==UnitName("player") then return end
        local key=keyOf(name,realm)
        local list=self:List()
        local m=list[key] or {}
        -- A mark you hid stays hidden (also when sent again).
        local first=list[key]==nil
        m.name=name; m.realm=realm~="" and realm or nil
        m.class=CLASSES[class] and class or m.class
        m.level=tonumber(level) and tonumber(level)>0 and tonumber(level) or m.level
        note=clean(note); m.note=note~="" and note or nil
        m.by=who; m.via=via; m.at=stamp()
        list[key]=m
        if first then self:Prune() end
        if E().RefreshMarks then E():RefreshMarks() end
    elseif kind=="R" then
        local name,realm=rest:match("^([^|]*)|?(.*)$")
        local key=name and keyOf(clean(name,24),clean(realm,24))
        local list=self:List()
        -- Only the one who sent it can take it back.
        if key and list[key] and list[key].by==who then list[key]=nil; if E().RefreshMarks then E():RefreshMarks() end end
    end
end
-- Old shared marks go (30 days without being sent again).
function S:Prune()
    local t=stamp()
    for key,m in pairs(self:List()) do if type(m)~="table" or t-(m.at or 0)>KEEP then self:List()[key]=nil end end
end
function S:Hide(key) local m=self:List()[key]; if m then m.hidden=true end; E():RefreshMarks(); E():UpdateStrip() end
function S:Entries()
    local out={}
    local t=stamp()
    for key,m in pairs(self:List()) do
        if type(m)=="table" and not m.hidden and t-(m.at or 0)<=KEEP then out[#out+1]={key=key,m=m} end
    end
    table.sort(out,function(a,b) return (a.m.at or 0)>(b.m.at or 0) end)
    return out
end
function S:Apply()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix and not self.prefixed then self.prefixed=true; pcall(C_ChatInfo.RegisterAddonMessagePrefix,PREFIX) end
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("CHAT_MSG_ADDON")
events:SetScript("OnEvent",function(_,event,a,b,c,d)
    if event=="PLAYER_LOGIN" then
        S:Apply()
        -- The guild roster and friends list need a moment after logging in.
        C_Timer.After(15,function() if FT.dbReady then S:Prune(); S:RequestSync() end end)
    elseif event=="CHAT_MSG_ADDON" then
        if a==PREFIX and FT.dbReady then pcall(S.OnMessage,S,b,c,d) end
    end
end)
FT.EnemyShare=S
