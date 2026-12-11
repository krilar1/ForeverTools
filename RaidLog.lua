local _,FT=...
-- Raid log for the Depression guild portal (FTRA1). One line per raid:
--   FTRA1|uid|zone|startUnix|endUnix|leader|bosses|members|loot|consumables
-- bosses      Name@unix;...                      (max 40)
-- members     Full Name:Class:minutes;...        (max 80)
-- loot        itemId:Winner:unix:Item name;...   (epic and better, max 200)
-- consumables N#Full Name:flask:elixir:food:weapon:wb;...  (left out when N=0)
-- Starts when you enter a raid instance in a raid group, stops when you
-- leave it (back within 30 minutes: the same raid, the same uid). Also
-- /ft raid start and /ft raid stop. Finished lines are kept as plain strings
-- in FT.db.raidLog (newest first, last 20), which the portal's uploader reads
-- from ForeverTools.lua; /ft raids shows them to copy.
-- Cheap: the roster is read on GROUP_ROSTER_UPDATE (gathered up), a ticker
-- once a minute only while a raid is open, and buffs only at ready checks
-- and pull timers, never in a fight.
local L={}
FT.RaidLog=L
local KEEP=20
local RESUME=30*60
local MAX_LENGTH=12*3600
local CLASSES={WARRIOR="Warrior",PALADIN="Paladin",HUNTER="Hunter",ROGUE="Rogue",PRIEST="Priest",SHAMAN="Shaman",MAGE="Mage",WARLOCK="Warlock",DRUID="Druid"}
-- Consumables by spell ID (any language). Add new ones to the right list.
L.CONSUMABLES={
    flask={17626,17627,17628,17629},
    -- Battle and guardian elixirs (a flask also counts as an elixir).
    elixir={17538,11405,17539,11474,3593,11348,11349,26276,21920,11334,11328,11396,17537,11390,11371,24363,24361,17535,
        3164,3166,3220,7844,2367,2374,8212,11389,11406},
    -- Food buffs ("Well Fed" and the special ones). Any buff with the food
    -- buff's icon counts too, so new foods need no entry here.
    food={19705,19706,19708,19709,19710,19711,24799,18192,18193,18194,18222,22730,25661,24870,18125,18141,18191,
        5004,5005,5006,5007,10256,10257,18229,18230,18231,18232,18233,18234,24800,25660,25888,25941,22789,23697,18124},
    -- World buffs.
    wb={22888,16609,15366,24425,22817,22818,22820,23735,23736,23737,23738,23766,23767,23768,23769},
}
local FOOD_ICONS={[136000]=true,["Interface\\Icons\\Spell_Misc_Food"]=true}
local KINDS={"flask","elixir","food","weapon","wb"}
local lookup={}
for kind,ids in pairs(L.CONSUMABLES) do for _,id in ipairs(ids) do lookup[id]=kind end end
L.lookup=lookup
-- Helpers -----------------------------------------------------------------------
local function plain(v) return v~=nil and not (issecretvalue and issecretvalue(v)) end
local function text(v) if plain(v) and type(v)=="string" and v~="" then return v end end
local function now() return time() end
-- No "|", ";" or control characters in any text; ":" too where asked.
local function clean(s,colon)
    s=tostring(s or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("[|;%c]","")
    if colon then s=s:gsub(":","") end
    return (s:gsub("%s+"," "):match("^%s*(.-)%s*$"))
end
L.Clean=clean
-- A unit's full name ("Krilar Kriminell": in WoW: Forever the second part
-- of UnitName is the last name), or nil when the game hides it.
local function fullName(unit)
    local ok,first,last=pcall(UnitName,unit)
    first=ok and text(first); if not first or first==UNKNOWNOBJECT then return nil end
    last=text(last)
    return clean((last and last~="" and first.." "..last) or first,true)
end
local function classOf(unit)
    local ok,_,token=pcall(UnitClass,unit)
    return ok and text(token) and CLASSES[token] or nil
end
local function inRaidInstance()
    local ok,inside,kind=pcall(IsInInstance)
    return ok and inside and kind=="raid"
end
local function instanceInfo()
    local ok,name,_,_,_,_,_,_,id=pcall(GetInstanceInfo)
    if not ok then return nil end
    return text(name),plain(id) and id or nil
end
local function groupUnits()
    local list={}
    if IsInRaid and IsInRaid() then
        for i=1,(GetNumGroupMembers and GetNumGroupMembers() or 0) do list[#list+1]="raid"..i end
    else
        list[1]="player"
        if IsInGroup and IsInGroup() then for i=1,4 do list[#list+1]="party"..i end end
    end
    return list
end
local function say(msg) print("|cffffd100ForeverTools raid log:|r "..msg) end
-- Saved data ----------------------------------------------------------------------
function L:Lines()
    if type(FT.db.raidLog)~="table" then FT.db.raidLog={} end
    local list=FT.db.raidLog
    for i=#list,1,-1 do if type(list[i])~="string" or not list[i]:find("^FTRA1|") then table.remove(list,i) end end
    return list
end
-- The open raid (also across /reload and logout): FT.db.raidOpen.
function L:Open() return type(FT.db.raidOpen)=="table" and FT.db.raidOpen or nil end
-- The last finished raid, which re-entering within 30 minutes continues.
function L:Recent() return type(FT.db.raidRecent)=="table" and FT.db.raidRecent or nil end
-- Members ---------------------------------------------------------------------------
-- Everyone in the group now: their time runs; anyone gone: theirs stops.
function L:Roster(r)
    r=r or self:Open(); if not r or r.paused then return end
    local t=now(); r.seen=t
    local here={}
    for _,unit in ipairs(groupUnits()) do
        local ok,exists=pcall(UnitExists,unit)
        if ok and exists==true then
            local name=fullName(unit)
            if name then
                here[name]=true
                local m=r.members[name]
                if not m then m={secs=0}; r.members[name]=m; r.order=r.order or {}; r.order[#r.order+1]=name end
                m.class=classOf(unit) or m.class
                if not m.since then m.since=t end
                local okL,lead=pcall(UnitIsGroupLeader,unit)
                if okL and lead==true then r.lastLeader=name; if not r.leader then r.leader=name end end
            elseif unit~="player" then
                -- Hidden for a moment: keep their time running.
                return
            end
        end
    end
    for name,m in pairs(r.members) do
        if m.since and not here[name] then m.secs=m.secs+math.max(0,t-m.since); m.since=nil end
    end
end
-- Every running time stops at `at` (leaving, a gap while logged out).
function L:Pause(r,at)
    for _,m in pairs(r.members) do if m.since then m.secs=m.secs+math.max(0,at-m.since); m.since=nil end end
end
-- Start, stop, continue -----------------------------------------------------------
function L:Start(manual)
    if self:Open() then return self:Open() end
    if not FT:InGuildPortal() then return nil end
    local zone,id=instanceInfo()
    if not inRaidInstance() then zone=text(GetRealZoneText and GetRealZoneText()) or zone end
    local t=now()
    local r={start=t,seen=t,zone=clean(zone or "Unknown"):sub(1,60),instance=id,members={},order={},bosses={},loot={},
        checks={n=0,players={}},manual=manual and true or nil}
    FT.db.raidOpen=r
    self:Roster(r)
    local leader=(r.leader or fullName("player") or "Unknown")
    r.leader=leader
    r.uid=self:MakeUid(leader,t)
    self:Watch()
    say("started: "..r.zone..".")
    return r
end
function L:MakeUid(leader,t)
    local id=(clean(leader,true):gsub("[^A-Za-z0-9_.-]",""))
    if #id<2 then id="raid" end
    return (id:sub(1,60).."-"..t)
end
-- Continue the last raid (same instance, back within 30 minutes).
function L:Resume(rec)
    local r=rec.raid
    r.paused=nil; r.manual=nil
    FT.db.raidOpen=r; FT.db.raidRecent=nil
    self:Roster(r)
    self:Watch()
    say("continued: "..r.zone..".")
end
-- Finish: the line is saved (a raid saved before with the same uid is
-- replaced), and you're asked to reload so it uploads.
function L:Finish(at,manual)
    local r=self:Open(); if not r then return end
    at=at or now()
    self:Pause(r,at)
    r.ends=math.max(r.start,math.min(at,r.start+MAX_LENGTH))
    self:Save(r)
    FT.db.raidOpen=nil
    -- Leaving the instance: back within 30 minutes continues this raid.
    if not manual then FT.db.raidRecent={raid=r,left=at} else FT.db.raidRecent=nil end
    self:Watch()
    say("saved: "..r.zone.." ("..math.floor((r.ends-r.start)/60).." min). /ft raids shows it.")
    self:AskReload()
end
function L:Save(r)
    local line=self:Line(r)
    local list=self:Lines()
    local head="FTRA1|"..r.uid.."|"
    for i=#list,1,-1 do if list[i]:sub(1,#head)==head then table.remove(list,i) end end
    table.insert(list,1,line)
    while #list>KEEP do table.remove(list) end
    return line
end
-- The line ---------------------------------------------------------------------------
function L:Line(r)
    local start,ends=r.start,r.ends or now()
    ends=math.max(start,math.min(ends,start+MAX_LENGTH))
    local bosses={}
    for i,b in ipairs(r.bosses) do if i>40 then break end; bosses[#bosses+1]=clean(b.name)..'@'..b.at end
    -- Members, longest first, at most 80; open times counted to the end.
    local list={}
    for name,m in pairs(r.members) do
        local secs=m.secs+(m.since and math.max(0,ends-m.since) or 0)
        list[#list+1]={name=name,class=m.class or "Warrior",min=math.max(0,math.min(720,math.floor(secs/60+.5)))}
    end
    table.sort(list,function(a,b) if a.min~=b.min then return a.min>b.min end return a.name<b.name end)
    local members={}
    for i,m in ipairs(list) do if i>80 then break end; members[#members+1]=m.name..":"..m.class..":"..m.min end
    local loot={}
    for i,l in ipairs(r.loot) do if i>200 then break end; loot[#loot+1]=l.id..":"..clean(l.winner,true)..":"..l.at..":"..clean(l.name) end
    local fields={"FTRA1",r.uid,clean(r.zone):sub(1,60),tostring(start),tostring(ends),clean(r.leader or ""),
        table.concat(bosses,";"),table.concat(members,";"),table.concat(loot,";")}
    local c=r.checks
    if c and c.n>0 then
        local rows={}
        local names={}; for name in pairs(c.players) do names[#names+1]=name end
        table.sort(names)
        for _,name in ipairs(names) do
            local p=c.players[name]
            rows[#rows+1]=name..":"..(p.flask or 0)..":"..(p.elixir or 0)..":"..(p.food or 0)..":"..(p.weapon or 0)..":"..(p.wb or 0)
        end
        fields[#fields+1]=c.n.."#"..table.concat(rows,";")
    end
    return (table.concat(fields,"|"):gsub("[%c]",""))
end
-- Bosses and loot -------------------------------------------------------------------
function L:Boss(name)
    local r=self:Open(); name=text(name); if not r or not name then return end
    local t=now()
    -- ENCOUNTER_END and BOSS_KILL both fire for one kill.
    for _,b in ipairs(r.bosses) do if b.name==clean(name) and t-b.at<120 then return end end
    if #r.bosses<40 then r.bosses[#r.bosses+1]={name=clean(name),at=t} end
end
-- "X receives loot: [item]." patterns from the game's own strings.
local function pattern(s)
    if type(s)~="string" then return nil end
    s=s:gsub("([%(%)%.%+%-%*%?%[%]%^%$])","%%%1"):gsub("%%s","(.+)"):gsub("%%d","(%%d+)")
    return "^"..s.."$"
end
local LOOT_OTHER={pattern(LOOT_ITEM_MULTIPLE),pattern(LOOT_ITEM)}
local LOOT_SELF={pattern(LOOT_ITEM_SELF_MULTIPLE),pattern(LOOT_ITEM_SELF)}
local function quality(id,link)
    if C_Item and C_Item.GetItemQualityByID then local ok,q=pcall(C_Item.GetItemQualityByID,id); if ok and plain(q) and type(q)=="number" then return q end end
    local color=link:match("|c(%x%x%x%x%x%x%x%x)")
    color=color and color:lower()
    if color=="ffa335ee" then return 4 elseif color=="ffff8000" then return 5 elseif color=="ffe6cc80" then return 6 end
    return 0
end
-- A first name from chat ("Krilar") as the member's full name.
function L:Member(r,name)
    name=clean(name,true); if name=="" then return nil end
    if r.members[name] then return name end
    local first=name:match("^(%S+)")
    local found
    for full in pairs(r.members) do
        if full:match("^(%S+)")==first then if found then return name end; found=full end
    end
    return found or name
end
function L:Loot(msg)
    local r=self:Open(); if not r or not text(msg) then return end
    local who,link
    for _,p in ipairs(LOOT_SELF) do if p then link=msg:match(p); if link then who=fullName("player"); break end end end
    if not link then for _,p in ipairs(LOOT_OTHER) do if p then who,link=msg:match(p); if link then break end end end end
    if not link or not who then return end
    local id=tonumber(link:match("|Hitem:(%d+)")); if not id then return end
    if quality(id,link)<4 then return end
    local name=link:match("|h%[(.-)%]|h") or ("Item "..id)
    if #r.loot<200 then r.loot[#r.loot+1]={id=id,winner=self:Member(r,who) or who,at=now(),name=clean(name)} end
end
-- Consumables (ready checks and pull timers, out of combat) ---------------------------
function L:Check()
    local r=self:Open(); if not r then return end
    if InCombatLockdown() or (UnitAffectingCombat and UnitAffectingCombat("player")) then return end
    -- A pull timer right after a ready check is the same check.
    local t=now(); if r.checks.at and t-r.checks.at<60 then return end
    local players,any=r.checks.players,false
    local get=C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if not get then return end
    for _,unit in ipairs(groupUnits()) do
        local okE,exists=pcall(UnitExists,unit)
        local name=okE and exists==true and fullName(unit)
        local okC,online=pcall(UnitIsConnected,unit)
        local okV,visible=pcall(UnitIsVisible,unit)
        if name and okC and online==true and okV and visible==true then
            local had,secret={},false
            for i=1,40 do
                local ok,a=pcall(get,unit,i,"HELPFUL")
                if not ok or a==nil then break end
                if not plain(a) or not plain(a.spellId) then secret=true; break end
                local kind=lookup[a.spellId]
                if kind then had[kind]=true
                elseif plain(a.icon) and FOOD_ICONS[a.icon] then had.food=true end
            end
            if not secret then
                if had.flask then had.elixir=true end
                if UnitIsUnit and UnitIsUnit(unit,"player") and GetWeaponEnchantInfo then
                    local ok,mh,_,_,_,oh=pcall(GetWeaponEnchantInfo)
                    if ok and ((plain(mh) and mh) or (plain(oh) and oh)) then had.weapon=true end
                end
                local p=players[name]; if not p then p={}; players[name]=p end
                for _,k in ipairs(KINDS) do if had[k] then p[k]=(p[k] or 0)+1 end end
                any=true
            end
        end
    end
    if any then r.checks.n=r.checks.n+1; r.checks.at=t end
end
-- Pull timers from DBM and BigWigs.
local PULL={D4=function(m) return m:find("^PT\t") end,D5=function(m) return m:find("PT\t") end,BigWigs=function(m) return m:find("^P%^Pull") end}
-- Reload popup ----------------------------------------------------------------------
function L:AskReload()
    if InCombatLockdown() then self.askAfterFight=true; return end
    self.askAfterFight=nil
    FT:Confirm("Raid log saved. Reload now so it uploads to the portal?",function() if not InCombatLockdown() then ReloadUI() end end,false,{yes="Reload",no="Later"})
end
-- Watching ------------------------------------------------------------------------------
local events=CreateFrame("Frame")
local RAID_EVENTS={"GROUP_ROSTER_UPDATE","ENCOUNTER_END","BOSS_KILL","CHAT_MSG_LOOT","READY_CHECK","CHAT_MSG_ADDON","PLAYER_REGEN_ENABLED"}
function L:Watch()
    local on=self:Open()~=nil
    if on==self.watching then return end
    self.watching=on
    for _,e in ipairs(RAID_EVENTS) do if on then events:RegisterEvent(e) else events:UnregisterEvent(e) end end
    if on and not self.ticker and C_Timer and C_Timer.NewTicker then
        self.ticker=C_Timer.NewTicker(60,function()
            local r=L:Open(); if not r then return end
            r.seen=now()
            -- Outside as a ghost: finished once alive outside, or after 30 minutes.
            if r.outside then
                local okD,dead=pcall(UnitIsDeadOrGhost,"player")
                if not (okD and dead==true) or now()-r.outside>RESUME then L:Place(); if L:Open() and now()-r.outside>RESUME then L:Finish(r.outside) end end
            end
        end)
    elseif not on and self.ticker then self.ticker:Cancel(); self.ticker=nil end
    if on and C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        for prefix in pairs(PULL) do pcall(C_ChatInfo.RegisterAddonMessagePrefix,prefix) end
    end
    -- After a fight: the popup that waited, even with no raid open.
    if self.askAfterFight then events:RegisterEvent("PLAYER_REGEN_ENABLED") end
end
-- Where you are now: start, continue or finish.
function L:Place()
    if not FT.dbReady then return end
    -- Only Depression members log raids; a log already open ends normally.
    if not self:Open() and not FT:InGuildPortal() then return end
    local r=self:Open()
    local inside=inRaidInstance()
    local _,id=instanceInfo()
    if r then
        if r.manual then return end
        if inside then r.outside=nil; return end
        -- Out as a ghost (released after a wipe): the raid goes on. It ends
        -- if you're alive and still outside, or after 30 minutes.
        local okD,dead=pcall(UnitIsDeadOrGhost,"player")
        if okD and dead==true then r.outside=r.outside or now(); return end
        self:Finish(r.outside or now())
        return
    end
    if inside and IsInRaid and IsInRaid() then
        local rec=self:Recent()
        if rec and type(rec.raid)=="table" and rec.raid.instance==id and now()-(rec.left or 0)<=RESUME then self:Resume(rec) else self:Start() end
    end
end
-- Login or reload: a raid left open picks up again, or is finished at the
-- last time it was seen (logged out for over 30 minutes).
function L:Login()
    self.loggedIn=true
    local r=self:Open()
    if r then
        local seen=tonumber(r.seen) or r.start
        if now()-seen>RESUME then
            self:Pause(r,seen)
            r.ends=math.max(r.start,math.min(seen,r.start+MAX_LENGTH))
            self:Save(r); FT.db.raidOpen=nil; FT.db.raidRecent=nil
            say("finished a raid left open: "..r.zone..". /ft raids shows it.")
        else
            -- Times stop at the last minute seen, and start again now.
            self:Pause(r,seen)
        end
    end
    self:Watch()
    self:Place()
    if self:Open() then self:Roster() end
end
-- /ft raid start | stop, /ft raids
function L:Command(arg)
    arg=(arg or ""):lower():match("^%s*(%S*)")
    if arg=="start" then
        if self:Open() then say("a raid is already open: "..self:Open().zone..".") return end
        self:Start(true)
    elseif arg=="stop" then
        if not self:Open() then say("no raid is open.") return end
        self:Finish(now(),true)
    else
        local r=self:Open()
        say(r and ("open: "..r.zone..", "..math.floor((now()-r.start)/60).." min, "..#r.bosses.." bosses, "..#r.loot.." items. /ft raid stop to finish.") or "no raid open. /ft raid start, /ft raid stop, /ft raids.")
    end
end
function L:Show()
    local list=self:Lines()
    local open=self:Open()
    if #list==0 and not open then say("no raids saved yet.") return end
    local out={}
    for _,line in ipairs(list) do out[#out+1]=line end
    local hint="Newest first. These upload to the portal by themselves after a /reload or logout. To paste by hand: click in the box, Ctrl+A, Ctrl+C."
    if open then hint="A raid is still open ("..open.zone.."): it shows here once it's finished. "..hint end
    FT:CopyBox("Raid logs",(table.concat(out,"\n"):gsub("|","||")),hint,true)
end
events:SetScript("OnEvent",function(_,event,a,b,c,d,e)
    if event=="GROUP_ROSTER_UPDATE" then FT:Coalesce("raidLogRoster",function() L:Roster() end,1)
    elseif event=="ENCOUNTER_END" then if plain(e) and e==1 then L:Boss(b) end
    elseif event=="BOSS_KILL" then L:Boss(b)
    elseif event=="CHAT_MSG_LOOT" then if plain(a) then L:Loot(a) end
    elseif event=="READY_CHECK" then L:Check()
    elseif event=="CHAT_MSG_ADDON" then
        local test=plain(a) and PULL[a]
        if test and plain(b) and type(b)=="string" and test(b) then L:Check() end
    elseif event=="PLAYER_REGEN_ENABLED" then
        if L.askAfterFight then C_Timer.After(1,function() if L.askAfterFight then L:AskReload() end end) end
    end
end)
local zone=CreateFrame("Frame")
zone:RegisterEvent("PLAYER_ENTERING_WORLD")
zone:RegisterEvent("ZONE_CHANGED_NEW_AREA")
zone:RegisterEvent("PLAYER_LOGIN")
zone:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_LOGIN" then C_Timer.After(2,function() L:Login() end); return end
    if not L.loggedIn then return end
    FT:Coalesce("raidLogPlace",function() L:Place() end,2)
end)
