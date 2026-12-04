local _, FT = ...
local Profiles = {}
function Profiles:Character()
    return UnitGUID("player")
end
function Profiles:Remember(name)
    FT.db.profileCharacters=FT.db.profileCharacters or {}
    local guid=self:Character()
    if guid then FT.db.profileCharacters[guid]=name or false end
    if name then
        FT.db.lastProfile=name; self:Answered()
        if guid and type(FT.db.profileClean)=="table" then FT.db.profileClean[guid]=nil end
    end
    self.active=name
    self:RefreshIndicators()
end
local function shortName(name,limit)
    if #name<=limit then return name end
    return name:sub(1,limit-3).."..."
end
function Profiles:IndicatorHelp()
    if self.active then return "Using profile: "..self.active..". Changes save by themselves. Click to switch." end
    return "No profile yet. Your first change makes one. Click to choose."
end
function Profiles:RefreshIndicators()
    local name=self.active and self:Store()[self.active] and self.active or nil
    for _,module in pairs(FT.modules) do
        local badge=module.frame and module.frame.profileBadge
        if badge then
            badge.label:SetText(name and shortName(name,15) or "No profile")
            if badge.label.SetWordWrap then badge.label:SetWordWrap(false) end
            FT:SetSelected(badge,name~=nil)
        end
    end
    if FT.home and FT.home.profileStatus then
        FT.home.profileStatus:SetText(name and shortName("Profile: "..name,27) or "No profile")
        FT.home.profileStatus:SetTextColor(name and .85 or .66,name and .72 or .59,name and .42 or .48)
    end
end
function Profiles:ShowSwitcher(owner)
    local list={}
    for name,profile in pairs(self:Store()) do
        if type(name)=="string" and type(profile)=="table" then
            list[#list+1]={value=name,label=name,icon="Interface\\Icons\\INV_Misc_Book_09"}
        end
    end
    table.sort(list,function(a,b) return a.label<b.label end)
    list[#list+1]={value="\001manage",label="Manage profiles...",icon="Interface\\Icons\\INV_Misc_Book_09"}
    owner.options=function() return list end
    owner.menuWidth=300
    owner.value=self.active
    owner.onSelect=function(value)
        if value=="\001manage" then FT:OpenModule("Profiles");return end
        if value==self.active then return end
        self:Load(value,true)
    end
    FT:ShowChoices(owner)
end
-- Only preferences are copied. Macro history and installed WoW macros belong to
-- the character and are never rewritten by loading an appearance profile.
local keys={"fps","fonts","unitColors","iconStyles","welcome","minimapEnabled","minimapAngle","minimapCollectorAngle","macroScope","macroUnlearnedIcons","macroBulkMouseover","macroPoisonConfirm","macroUpdates","chat","system","customKeybinds","customFonts","lootRoll","tooltip","buffReminder","customMacros","flightTimer","leveling","dispelGlow","actionMacros","rareAlert","threat","fireAlert","smartKey","totems","movers","queueTimer","trinkets","autoRelease","personal","interrupts","thanks","moveWindows","bags","enemies","diminish","enemyCooldowns","actionFade","tradeLog","targetAlert","alertStack","sapTracker","friendMarks","spellMarks","smartAlerts"}
-- Every module that must redraw after settings change (load, login, reset).
local applyModules={"QualityOfLife","FontManager","UnitColors","IconStyles","Chat","System","CustomKeybinds","LootRoll","BuffReminder","FlightTimer","Leveling","DispelGlow","QuestTracker","MinimapIcons","RareAlert","Threat","CooldownReminder","SmartKey","Totems","DruidMana","SellMarks","QueueTimer","Trinkets","AutoRelease","PersonalResource","Interrupts","Bags","Enemies","Diminish","EnemyCooldowns","MapPins","TradeLog","TargetAlert","AlertStack","SapTracker","FriendMarks","SpellMarks","SmartAlerts"}
local function copy(value)
    if type(value) ~= "table" then return value end
    local result={}; for k,v in pairs(value) do result[k]=copy(v) end; return result
end
-- Values the addon keeps up to date by itself (a font's resolved file path)
-- are not user changes, and positions re-clamped to the screen move by a
-- fraction of a pixel; neither should count as "unsaved changes".
local derived={path=true,pathFor=true}
-- A missing table and an empty one mean the same (pages create their empty
-- lists when first opened; that alone is not a change).
local function blank(v) return v==nil or (type(v)=="table" and next(v)==nil) end
local function same(a,b)
    if a==b then return true end
    if blank(a) and blank(b) then return true end
    if type(a)=="number" and type(b)=="number" then return math.abs(a-b)<0.5 end
    if type(a)~="table" or type(b)~="table" then return false end
    for k,v in pairs(a) do if not derived[k] and not same(v,b[k]) then return false end end
    for k in pairs(b) do if a[k]==nil and not derived[k] then return false end end
    return true
end
-- Setting-by-setting differences: {set=value}, {del=true} or {sub={key=diff}}.
local function diff(now,base)
    if same(now,base) then return nil end
    if type(now)=="table" and type(base)=="table" then
        local subs={}
        for k,v in pairs(now) do if not derived[k] then subs[k]=diff(v,base[k]) end end
        for k in pairs(base) do if now[k]==nil and not derived[k] and not blank(base[k]) then subs[k]={del=true} end end
        return next(subs) and {sub=subs} or nil
    end
    if now==nil then return {del=true} end
    return {set=copy(now)}
end
local function merge(base,change)
    if type(change)~="table" then return base end
    if change.del then return nil end
    if change.set~=nil then return copy(change.set) end
    if type(change.sub)=="table" then
        base=type(base)=="table" and base or {}
        for k,c in pairs(change.sub) do base[k]=merge(base[k],c) end
    end
    return base
end
function Profiles:Store()
    if type(FT.db.profiles) ~= "table" then FT.db.profiles={} end
    if type(FT.db.profileVault)=="table" then
        for name,profile in pairs(FT.db.profileVault) do
            if FT.db.profiles[name]==nil and type(profile)=="table" then FT.db.profiles[name]=copy(profile) end
        end
    else FT.db.profileVault={} end
    for name,profile in pairs(FT.db.profiles) do
        if FT.db.profileVault[name]==nil and type(profile)=="table" then FT.db.profileVault[name]=copy(profile) end
    end
    return FT.db.profiles
end
Profiles.keys=keys
-- Put settings back from a Snapshot() (the practice tour uses this).
function Profiles:RestoreSnapshot(snapshot)
    if type(snapshot)~="table" then return end
    for _,key in ipairs(keys) do FT.db[key]=copy(snapshot[key]) end
    FT.minimapDragAngle=nil
    for _,module in ipairs(applyModules) do
        local object=FT.modules[module]; if object then pcall(object.Apply,object) end
    end
    if FT.UpdateMinimap then FT:UpdateMinimap() end
    self:RefreshIndicators()
end
function Profiles:Snapshot()
    local result={}
    for _,key in ipairs(keys) do result[key]=copy(FT.db[key]) end
    for _,entry in ipairs(type(result.customMacros)=="table" and result.customMacros or {}) do
        if type(entry)=="table" and type(entry.name)=="string" then entry.savedBody=FT:MacroBody(entry,entry.code) end
    end
    return result
end
function Profiles:Save(name, overwrite, quiet)
    name=type(name)=="string" and name:match("^%s*(.-)%s*$") or ""
    if name=="" or #name>120 then FT:Toast("Enter a profile name (1–120 characters)."); return false end
    if self:Store()[name] and not overwrite then FT:Toast("That profile name already exists."); return false end

    self:Archive(name)
    -- Remember where this class's macros sit on the action bars.
    self:CaptureActionMacros()
    self:Store()[name]=self:Snapshot(); FT.db.profileVault[name]=copy(self:Store()[name]); self.selected=name
    self:Remember(name)
    self:Checkpoint(); self:Refresh(); if not quiet then FT:Toast("Profile saved: "..name) end; return true
end
-- Content the player made (custom macros, font files, macro destination) is
-- carried into a new profile; every setting starts from its default.
local content={customMacros=true,customFonts=true,macroScope=true,macroUnlearnedIcons=true,macroBulkMouseover=true,macroPoisonConfirm=true}
function Profiles:Create(name)
    if InCombatLockdown() then FT:Toast("Create profiles outside combat."); return false end
    name=type(name)=="string" and name:match("^%s*(.-)%s*$") or ""
    if name=="" or #name>120 then FT:Toast("Enter a profile name (1–120 characters)."); return false end
    if self:Store()[name] then FT:Toast("That profile name already exists."); return false end
    local fresh={}
    for key in pairs(content) do fresh[key]=copy(FT.db[key]) end
    for _,entry in ipairs(type(fresh.customMacros)=="table" and fresh.customMacros or {}) do
        if type(entry)=="table" and type(entry.name)=="string" then entry.savedBody=FT:MacroBody(entry,entry.code) end
    end
    self:Store()[name]=fresh; FT.db.profileVault[name]=copy(fresh)
    if not self:Load(name,false,true) then return false end
    self:Refresh()
    FT:Toast('Profile "'..name..'" created with default settings.',3)
    return true
end
function Profiles:Load(name,stayPage,silent)
    if InCombatLockdown() then FT:Toast("Load profiles outside combat."); return false end
    local saved=self:Store()[name]; if type(saved)~="table" then FT:Toast("That profile is unavailable."); return false end
    -- The profile you leave keeps everything you changed.
    if self.active~=name then self:AutoSave(true) end
    saved=copy(self:Store()[name]) -- detached before any settings callbacks run
    local qol=FT.modules.QualityOfLife
    if qol and qol.moving then qol:SetMoving(false) end

    for _,key in ipairs(keys) do FT.db[key]=copy(saved[key]) end
    for _,entry in ipairs(type(FT.db.customMacros)=="table" and FT.db.customMacros or {}) do
        if type(entry)=="table" and type(entry.name)=="string" and type(entry.savedBody)=="string" then
            FT:MacroRecord(entry).body=entry.savedBody
        end
    end
    FT.minimapDragAngle=nil
    self.selected=name
    self:Remember(name)
    -- Every part applies even if one of them fails (the error is still
    -- reported), so a profile is never left half loaded.
    for _,module in ipairs(applyModules) do
        local object=FT.modules[module]
        if object then local ok,err=pcall(object.Apply,object); if not ok and geterrorhandler then geterrorhandler()(err) end end
    end
    FT:UpdateMinimap()
    local macros=FT.modules.MacroForge
    if macros then macros.scope=FT.db.macroScope=="account" and "account" or "character" end
    local page
    if stayPage then
        for moduleName,module in pairs(FT.modules) do
            if module.frame and module.frame:IsShown() then page=moduleName;break end
        end
    end
    self:Checkpoint()
    self:RefreshIndicators()
    self:OfferActionMacros(name)
    if silent then return true end
    if page then FT:OpenModule(page) else FT:OpenHome() end
    FT:Toast("Profile loaded: "..name); return true
end
-- Macro placements on the action bars, saved per class inside a profile:
-- actionMacros[CLASS][slot] = {name=, icon=, body=}. Saving on a Druid
-- updates only the Druid layout; other classes' layouts stay in the profile.
local function macroText(body) return type(body)=="string" and body:gsub("\r\n","\n"):gsub("\n+$","") or "" end
local function playerClass() local _,class=UnitClass("player"); return type(class)=="string" and class or nil end
function Profiles:CaptureActionMacros()
    if InCombatLockdown() or type(GetActionInfo)~="function" or type(GetMacroInfo)~="function" then return end
    local class=playerClass(); if not class then return end
    local layout,count={},0
    for slot=1,180 do
        local ok,kind,id=pcall(GetActionInfo,slot)
        if ok and kind=="macro" and type(id)=="number" then
            local name,icon,body=GetMacroInfo(id)
            -- Check against the button's own label; fall back to a unique name match.
            local label=GetActionText and GetActionText(slot)
            if label and name~=label and GetMacroIndexByName then
                local other=GetMacroIndexByName(label)
                if other and other>0 then name,icon,body=GetMacroInfo(other) end
            end
            if type(name)=="string" and type(body)=="string" then
                layout[slot]={name=name,icon=(type(icon)=="number" or type(icon)=="string") and icon or 134400,body=body}
                count=count+1
            end
        end
    end
    if type(FT.db.actionMacros)~="table" then FT.db.actionMacros={} end
    FT.db.actionMacros[class]=count>0 and layout or nil
end
-- For the bug report: which macros are saved with the action bars, per class
-- (the settings in use, and the profile in use). Names only.
function Profiles:PlacementReport()
    local function describe(all)
        local parts={}
        for class,layout in pairs(type(all)=="table" and all or {}) do
            if type(class)=="string" and type(layout)=="table" then
                local count,names,seen=0,{},{}
                for _,entry in pairs(layout) do
                    count=count+1
                    local name=type(entry)=="table" and type(entry.name)=="string" and entry.name:match("%S") and entry.name or nil
                    if name and not seen[name] and #names<4 then seen[name]=true; names[#names+1]=name end
                end
                parts[#parts+1]=class.." "..count..(#names>0 and (" ["..table.concat(names,", ").."]") or "")
            end
        end
        table.sort(parts)
        return #parts>0 and table.concat(parts,"; ") or "none"
    end
    local line="Macros saved with action bars: in use "..describe(FT.db.actionMacros)
    local profile=self.active and self:Store()[self.active]
    if type(profile)=="table" then line=line.." · profile "..describe(profile.actionMacros) end
    return line
end
function Profiles:FindMacro(entry)
    local global,character=GetNumMacros()
    local accountMax=MAX_ACCOUNT_MACROS or 120
    local wanted=macroText(entry.body)
    local best
    for index=1,accountMax+(character or 0) do
        if index<=(global or 0) or index>accountMax then
            local name,_,body=GetMacroInfo(index)
            if name and macroText(body)==wanted then
                if name==entry.name then return index end
                best=best or index
            end
        end
    end
    return best
end
function Profiles:PlaceActionMacros(layout)
    if InCombatLockdown() then FT:Toast("Action bars can only change outside combat."); return end
    if type(PickupMacro)~="function" or type(PlaceAction)~="function" then return end
    local placed,missing=0,{}
    local slots={}; for slot in pairs(layout) do slots[#slots+1]=slot end
    table.sort(slots)
    for _,slot in ipairs(slots) do
        local entry=layout[slot]
        local index=self:FindMacro(entry)
        if not index then
            -- Not on this character yet: add it to Character macros.
            local ok,created=pcall(CreateMacro,entry.name,entry.icon or 134400,entry.body,true)
            if ok and type(created)=="number" and created>0 then index=self:FindMacro(entry) end
        end
        if index then
            local kind,id=GetActionInfo(slot)
            if not (kind=="macro" and id==index) then
                ClearCursor(); PickupMacro(index); PlaceAction(slot); ClearCursor()
            end
            placed=placed+1
        else missing[#missing+1]=(entry.name~="" and entry.name~=" ") and entry.name or ("slot "..slot) end
    end
    FT:Toast(placed.." macros placed on your action bars."..(#missing>0 and (" "..#missing.." did not fit in your Character macros.") or ""),4)
end
function Profiles:OfferActionMacros(name)
    local profile=self:Store()[name]; local class=playerClass()
    local layout=type(profile)=="table" and type(profile.actionMacros)=="table" and class and profile.actionMacros[class]
    if type(layout)~="table" or not next(layout) then return end
    local count=0; for _ in pairs(layout) do count=count+1 end
    local label=(LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class]) or class
    C_Timer.After(.3,function()
        FT:Confirm(string.format('Profile "%s" has %d %s macros saved on the action bars.\n\nPut them in the same slots now? Macros you are missing are added to your Character macros. Other slots are not changed.',name,count,label),function()
            self:PlaceActionMacros(layout)
        end)
    end)
end
function Profiles:Rename(old,new)
    new=type(new)=="string" and new:match("^%s*(.-)%s*$") or ""
    local store=self:Store()
    if type(old)~="string" or type(store[old])~="table" then FT:Toast("Choose a profile to rename first."); return false end
    if new=="" or #new>120 then FT:Toast("Type the new name (1–120 characters)."); return false end
    if new==old then return false end
    if store[new] then FT:Toast("A profile with that name already exists."); return false end
    store[new]=store[old]; store[old]=nil
    FT.db.profileVault=FT.db.profileVault or {}
    FT.db.profileVault[new]=copy(store[new]); FT.db.profileVault[old]=nil
    if FT.db.profileBackups and FT.db.profileBackups[old] then FT.db.profileBackups[new]=FT.db.profileBackups[old]; FT.db.profileBackups[old]=nil end
    -- Keep every reference pointing at the renamed profile.
    if FT.db.newCharacterProfile==old then FT.db.newCharacterProfile=new end
    if FT.db.lastProfile==old then FT.db.lastProfile=new end
    for guid,profile in pairs(FT.db.profileCharacters or {}) do if profile==old then FT.db.profileCharacters[guid]=new end end
    if self.active==old then self.active=new end
    if self.selected==old then self.selected=new end
    self:Refresh()
    FT:Toast('Profile renamed to "'..new..'".',3)
    return true
end
function Profiles:Delete(name)
    self:Archive(name)
    -- Other characters using this profile go back to default settings the
    -- next time they log in. This character keeps its current settings.
    local me=self:Character()
    FT.db.profileResets=FT.db.profileResets or {}
    for guid,profile in pairs(FT.db.profileCharacters or {}) do
        if profile==name and guid~=me then
            FT.db.profileResets[guid]=true
            if FT.db.profileDrafts then FT.db.profileDrafts[guid]=nil end
        end
    end
    self:Store()[name]=nil
    FT.db.profileVault[name]=nil
    if self.selected==name then self.selected=nil end
    if self.active==name then self:Remember(nil) end
    if FT.db.newCharacterProfile==name then FT.db.newCharacterProfile=nil end
    if FT.db.lastProfile==name then FT.db.lastProfile=nil end
    for guid,profile in pairs(FT.db.profileCharacters or {}) do if profile==name then FT.db.profileCharacters[guid]=false end end
    self:Refresh(); FT:Toast("Profile deleted")
end
-- Characters using a profile, by the names they had when they last logged in.
function Profiles:UsedBy(name)
    local names,others={},0
    local known=type(FT.db.characterNames)=="table" and FT.db.characterNames or {}
    for guid,profile in pairs(FT.db.profileCharacters or {}) do
        if profile==name then
            local full=known[guid]
            if type(full)=="string" then names[#names+1]=full:match("^[^%-]+") or full else others=others+1 end
        end
    end
    table.sort(names)
    return names,others
end
function Profiles:Refresh()
    self:RefreshIndicators()
    if not self.uiReady then return end
    self:RenderPage()
    if self.frame and FT.RefreshDock then FT:RefreshDock(self.frame) end
end
Profiles.ownDockRefresh=true
function Profiles:RestoreChoices()
    local list={}
    local history=self.active and FT.db.profileBackups and FT.db.profileBackups[self.active] or {}
    for i=#history,1,-1 do
        local entry=history[i]
        if type(entry)=="table" and type(entry.settings)=="table" then
            list[#list+1]={value=i,label=date("%d %b %H:%M",entry.time or 0).." · "..(entry.label or "Earlier version"),
                icon="Interface\\Icons\\"..FT.icons.reset,tooltipTitle=entry.label or "Earlier version",
                tooltip="Put the profile back to this version. Can be undone."}
        end
    end
    return list
end
function Profiles:RestoreVersion(index)
    local name=self.active; local history=name and FT.db.profileBackups and FT.db.profileBackups[name]
    local entry=type(history)=="table" and history[index]
    if type(entry)~="table" or type(entry.settings)~="table" then return end
    if InCombatLockdown() then FT:Toast("Change profiles outside combat."); return end
    FT:Confirm('Put profile "'..name..'" back to '..date("%d %b %H:%M",entry.time or 0)..'?\n\nYour current version is kept, so you can go back to it.',function()
        local settings=copy(entry.settings)
        self:AutoSave(); self:Archive(name,"Before restore")
        self:Store()[name]=settings; FT.db.profileVault[name]=copy(settings)
        self:Load(name,true,true); self:Refresh()
        FT:Toast('Profile "'..name..'" restored.',3)
    end)
end
function Profiles:CopyProfile(from)
    from=from or self.active; if not from or not self:Store()[from] then return end
    FT:AskText('Copy "'..from..'" as a new profile named:',from.." copy",function(new)
        new=new:match("^%s*(.-)%s*$")
        if new=="" or #new>120 then FT:Toast("Use 1–120 characters."); return end
        if self:Store()[new] then FT:Toast("A profile with that name already exists."); return end
        self:AutoSave(true)
        self:Store()[new]=copy(self:Store()[from]); FT.db.profileVault[new]=copy(self:Store()[new])
        if self:Load(new,true,true) then FT:Toast('Copied to "'..new..'" and switched to it.',3) end
        self:Refresh()
    end)
end
-- Profiles is a group like the rest of ForeverTools (0.80.0): Profiles (a
-- list with Use and a ... menu), Export and import, Earlier versions, New
-- characters and Default settings in the sidebar. All are pages of one
-- window, so switching between them never flickers.
local PW,PH=520,560
local CW=472 -- content width
local MUTED={.66,.59,.48}
local GREEN={.45,.86,.55}
Profiles.pages={list="Profiles",share="ProfilesShare",undo="ProfilesUndo",new="ProfilesNew",reset="ProfilesReset"}
local pageTitles={list="Profiles",share="Export and import",undo="Earlier versions",new="New characters",reset="Default settings"}
function Profiles:TogglePanel() FT:OpenModule("Profiles") end
function Profiles:Open() self:ShowPage("list") end
function Profiles:ShowPage(page)
    self:Attach(FT.home)
    self.page=page
    self:Refresh()
    self.panel:Show()
end
-- The state of a section, for the sidebar.
function Profiles:SidebarStatus(key)
    local store=self:Store()
    local active=self.active and type(store[self.active])=="table" and self.active or nil
    if key=="list" then
        local n=#self:ProfileList()
        if n==0 then return "No profile yet" end
        return (active and ("Using "..active) or "None in use").." · "..n.." in all"
    elseif key=="undo" then
        local history=active and FT.db.profileBackups and FT.db.profileBackups[active]
        local count=type(history)=="table" and #history or 0
        return count==0 and "None yet" or (count.." saved")
    elseif key=="new" then
        local chosen=FT.db.newCharacterProfile
        if type(chosen)=="string" and type(store[chosen])=="table" then return chosen end
        return "Last used profile"
    end
    return ""
end
local function rowButton(parent,width)
    local row=FT:QuietButton(parent,"",width,54); row.label:Hide()
    row.icon=row:CreateTexture(nil,"ARTWORK"); row.icon:SetSize(34,34); row.icon:SetPoint("LEFT",10,0); FT:RoundIcon(row.icon)
    row.title=FT:Label(row,"",15); row.title:SetPoint("TOPLEFT",56,-8); row.title:SetWidth(width-56-170)
    row.meta=FT:Label(row,"",12); row.meta:SetPoint("TOPLEFT",56,-29); row.meta:SetWidth(width-56-170)
    for _,label in ipairs({row.title,row.meta}) do if label.SetWordWrap then label:SetWordWrap(false) end; label:SetJustifyH("LEFT") end
    row.more=FT:QuietButton(row,"...",38,32); row.more:SetPoint("RIGHT",-10,0)
    row.more.label:ClearAllPoints(); row.more.label:SetPoint("CENTER",0,3)
    if row.more.icon then row.more.icon:Hide() end
    row.action=FT:QuietButton(row,"",104,32); row.action:SetPoint("RIGHT",row.more,"LEFT",-6,0)
    if row.action.icon then row.action.icon:Hide() end
    row.action.label:ClearAllPoints(); row.action.label:SetPoint("CENTER",0,0)
    if row.action.SetMotionScriptsWhileDisabled then row.action:SetMotionScriptsWhileDisabled(true) end
    return row
end
-- "Used by Krilar, Alt and 2 more" (or nobody).
function Profiles:UsedByText(name)
    local names,others=self:UsedBy(name)
    local text=table.concat(names,", ")
    if others>0 then text=text..(text~="" and " and " or "")..others.." more" end
    return text
end
-- The ... menu on a profile.
function Profiles:ProfileMenu(owner,name)
    local active=name==self.active
    local list={
        {value="copy",label="Copy",icon="Interface\\Icons\\INV_Misc_Note_02",tooltip="A copy of this profile, and switch to it."},
        {value="rename",label="Rename",icon="Interface\\Icons\\"..FT.icons.fonts,tooltip="Rename this profile."},
    }
    if active then list[#list+1]={value="export",label="Export",icon="Interface\\Icons\\INV_Misc_Note_01",tooltip="Text to keep as a backup or move your setup."} end
    list[#list+1]={value="delete",label="Delete",icon="Interface\\RaidFrame\\ReadyCheck-NotReady",tooltip="Delete this profile. Asks first."}
    owner.options=function() return list end
    owner.value=nil; owner.menuWidth=220
    owner.onSelect=function(value)
        if value=="copy" then self:CopyProfile(name)
        elseif value=="rename" then self:AskRename(name)
        elseif value=="export" then self:AutoSave(true); self:Transfer(false)
        elseif value=="delete" then self:AskDelete(name) end
    end
    FT:ShowChoices(owner)
end
function Profiles:AskRename(old)
    if not old or not self:Store()[old] then return end
    FT:AskText('Rename profile "'..old..'" to:',old,function(new)
        if new=="" or new==old then return end
        if #new>120 then FT:Toast("Use at most 120 characters."); return end
        if self:Store()[new] then FT:Toast("A profile with that name already exists."); return end
        self:Rename(old,new)
    end)
end
function Profiles:AskDelete(name)
    self.pendingDelete=name; if not name then return end
    StaticPopupDialogs.FOREVERTOOLS_PROFILE_DELETE.text='Delete profile "'..name..'"?\n\n'..(name==self.active and "This character keeps its current settings. " or "")..'Characters using it go back to default settings.'
    FT:ShowPopup("FOREVERTOOLS_PROFILE_DELETE")
end
function Profiles:Use(name)
    if not name or name==self.active then return end
    self:Load(name,true); self:Refresh()
end
-- Draw the open page.
function Profiles:RenderPage()
    local page=self.page or "list"
    local store=self:Store()
    local active=self.active and type(store[self.active])=="table" and self.active or nil
    self.frame.titleText:SetText(pageTitles[page] or "Profiles")
    for key,pane in pairs(self.panes) do pane:SetShown(key==page) end
    if page=="list" then
        local list=self:ProfileList()
        -- The one in use first.
        table.sort(list,function(a,b) if (a.value==active)~=(b.value==active) then return a.value==active end return a.label<b.label end)
        local y=0
        for i,entry in ipairs(list) do
            local row=self.rows[i]
            if not row then
                row=rowButton(self.list,CW); self.rows[i]=row
                row.action:SetScript("OnClick",function() self:Use(row.name) end)
                row.more:SetScript("OnClick",function(owner) if row.name then self:ProfileMenu(owner,row.name) end end)
                row:SetScript("OnClick",function() if row.name then self:ProfileMenu(row.more,row.name) end end)
                FT:Tooltip(row.action,"Use this profile","Use this profile on this character.")
                FT:Tooltip(row.more,"More","Copy, rename, export or delete this profile.")
                FT:Tooltip(row,function() return row.name or "Profile" end,function() return (row.usedBy and row.usedBy~="" and ("Used by: "..row.usedBy.."\n\n") or "").."Click for copy, rename, export and delete." end)
            end
            local name=entry.value; local inUse=name==active
            row.name=name
            row:ClearAllPoints(); row:SetPoint("TOPLEFT",self.list,"TOPLEFT",0,-y)
            row.icon:SetTexture(inUse and "Interface\\Icons\\INV_Misc_Book_09" or "Interface\\Icons\\INV_Misc_Book_11")
            row.title:SetText(name)
            -- The line names one character, or says how many; every name is
            -- in the row's tooltip (a long list never gets cut off).
            local names,others=self:UsedBy(name)
            local total=#names+others
            local used=total==0 and "" or (total==1 and (names[1] or "1 character") or (total.." characters"))
            row.usedBy=self:UsedByText(name)
            if inUse then
                row.meta:SetText("\226\156\147 In use"..(used~="" and (" · "..used) or "")); row.meta:SetTextColor(GREEN[1],GREEN[2],GREEN[3])
            else
                row.meta:SetText(used~="" and ("Used by "..used) or "Not used by any character"); row.meta:SetTextColor(MUTED[1],MUTED[2],MUTED[3])
            end
            row.action.label:SetText(inUse and "In use" or "Use")
            row.action:SetEnabled(not inUse)
            row.action.label:SetTextColor(inUse and .6 or .95,inUse and .56 or .90,inUse and .48 or .81)
            FT:SetSelected(row,inUse)
            if inUse then row.title:SetTextColor(1,.86,.55) else row.title:SetTextColor(.95,.90,.81) end
            row:Show()
            y=y+58
        end
        for i=#list+1,#self.rows do self.rows[i]:Hide(); self.rows[i].name=nil end
        self.list:SetHeight(math.max(1,y))
        self.empty:SetShown(#list==0)
        self.listHint:SetText(active and "Changes save by themselves. Keybinds and action bars stay with each character."
            or "Your first change makes a profile for this character.")
    elseif page=="share" then
        self.export:SetEnabled(active~=nil); self.export:SetAlpha(active and 1 or .45)
        self.export.label:SetText(active and ('Export "'..active..'"') or "Export (no profile yet)")
    elseif page=="undo" then
        local choices=active and self:RestoreChoices() or {}
        local y=0
        for i,entry in ipairs(choices) do
            local row=self.versionRows[i]
            if not row then
                row=rowButton(self.versions,CW); self.versionRows[i]=row
                row.more:Hide(); row.action:ClearAllPoints(); row.action:SetPoint("RIGHT",-10,0)
                row.action:SetScript("OnClick",function() if row.index then self:RestoreVersion(row.index) end end)
                row:SetScript("OnClick",function() if row.index then self:RestoreVersion(row.index) end end)
                FT:Tooltip(row.action,"Restore","Put the profile back to this version. Can be undone. Asks first.")
            end
            row.index=entry.value
            local when,label=entry.label:match("^(.-) · (.*)$")
            row.title:SetText(label or entry.label); row.meta:SetText(when or ""); row.meta:SetTextColor(MUTED[1],MUTED[2],MUTED[3])
            row.icon:SetTexture("Interface\\Icons\\"..FT.icons.reset)
            row.action.label:SetText("Restore")
            row:ClearAllPoints(); row:SetPoint("TOPLEFT",self.versions,"TOPLEFT",0,-y); row:Show()
            y=y+58
        end
        for i=#choices+1,#self.versionRows do self.versionRows[i]:Hide(); self.versionRows[i].index=nil end
        self.versions:SetHeight(math.max(1,y))
        self.noVersions:SetShown(#choices==0)
        self.noVersions:SetText(active and ('No earlier versions of "'..active..'" yet.') or "No profile in use yet.")
        self.versionsHint:ClearAllPoints(); self.versionsHint:SetPoint("TOPLEFT",self.panes.undo,"TOPLEFT",24,-(66+math.max(y,30)+10))
    elseif page=="new" then
        local hasProfiles=self:AnyProfile()~=nil
        local chosen=FT.db.newCharacterProfile
        if type(chosen)~="string" or type(store[chosen])~="table" then chosen=nil end
        self.newCharacter.value=chosen or "\001last"
        local last=self:NewCharacterProfile()
        self.newCharacter.label:SetText(chosen or ("Last used"..(last and (" ("..last..")") or "")))
        self.newCharacter:SetEnabled(hasProfiles); self.newCharacter:SetAlpha(hasProfiles and 1 or .45)
    end
end
function Profiles:Attach(home)
    if self.uiReady then self:Refresh(); return end
    local window=FT:Window("ForeverToolsProfiles","Profiles",PW,PH)
    window.noSavePrompt=true -- this page saves by itself
    self.panel=window; self.frame=window
    for _,name in pairs(self.pages) do if FT.modules[name] then FT.modules[name].frame=window end end
    FT:PageInfo(window,"Profiles","A profile is your ForeverTools setup, shared by the characters that use it. Changes save by themselves.\n\nKeybinds and action bars stay with each character; they travel only in an export.")
    self.panes={}
    for key in pairs(self.pages) do local pane=CreateFrame("Frame",nil,window); pane:SetAllPoints(); pane:Hide(); self.panes[key]=pane end
    local function hint(parent,anchor,text,gap)
        local l=FT:Label(parent,text,12); l:SetPoint("TOPLEFT",anchor,"BOTTOMLEFT",2,-(gap or 6)); l:SetWidth(CW-4); l:SetJustifyH("LEFT")
        l:SetTextColor(MUTED[1],MUTED[2],MUTED[3]); if l.SetWordWrap then l:SetWordWrap(true) end
        return l
    end
    StaticPopupDialogs.FOREVERTOOLS_PROFILE_DELETE={text="",button1="Delete",button2="Cancel",timeout=0,whileDead=true,hideOnEscape=true,OnAccept=function() if self.pendingDelete then self:Delete(self.pendingDelete); self.pendingDelete=nil end end}
    -- Profiles: + New profile, then one row per profile.
    local list=self.panes.list
    self.newButton=FT:AccentButton(list,"+ New profile",232,30,"add"); self.newButton:SetPoint("TOPLEFT",24,-62)
    self.newButton:SetScript("OnClick",function() FT:AskText("Name for the new profile:","",function(name) self:Create(name) end) end)
    FT:Tooltip(self.newButton,"New profile","A new profile with everything off. Your macros and fonts come along.")
    local scroll=CreateFrame("ScrollFrame",nil,list,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",24,-104); scroll:SetPoint("BOTTOMRIGHT",-24,62); self.listScroll=scroll
    self.list=CreateFrame("Frame",nil,scroll); self.list:SetWidth(CW); scroll:SetScrollChild(self.list)
    FT:AutoHideScrollBar(scroll)
    self.rows={}
    self.empty=FT:Label(self.list,"No profiles yet.",14); self.empty:SetPoint("TOPLEFT",6,-8)
    self.listHint=FT:Label(list,"",12); self.listHint:SetPoint("BOTTOMLEFT",26,20); self.listHint:SetWidth(CW-4); self.listHint:SetJustifyH("LEFT")
    self.listHint:SetTextColor(MUTED[1],MUTED[2],MUTED[3]); if self.listHint.SetWordWrap then self.listHint:SetWordWrap(true) end
    self.usedBy=self.listHint
    -- Export and import.
    local share=self.panes.share
    self.export=FT:QuietButton(share,"Export",CW,34,"INV_Misc_Note_01"); self.export:SetPoint("TOPLEFT",24,-66)
    self.export:SetScript("OnClick",function() self:AutoSave(true); self:Transfer(false) end)
    FT:Tooltip(self.export,"Export","Text to keep as a backup or move your setup to another computer.")
    hint(share,self.export,"Your profile as text: a backup, or to move your setup.")
    self.import=FT:QuietButton(share,"Import",CW,34,"INV_Misc_Note_03"); self.import:SetPoint("TOPLEFT",24,-168)
    self.import:SetScript("OnClick",function() self:Transfer(true) end)
    FT:Tooltip(self.import,"Import","Paste an export string. It becomes a new profile in use. Your keybinds and bars are backed up first.")
    hint(share,self.import,"Paste an export string. It becomes a new profile in use.")
    -- Earlier versions: one row each, with Restore.
    local undo=self.panes.undo
    self.versions=CreateFrame("Frame",nil,undo); self.versions:SetPoint("TOPLEFT",24,-66); self.versions:SetSize(CW,1)
    self.versionRows={}
    self.noVersions=FT:Label(self.versions,"",14); self.noVersions:SetPoint("TOPLEFT",6,-8)
    self.versionsHint=FT:Label(undo,"Saved by themselves before changes, restores and resets. The last 3 are kept.",12)
    self.versionsHint:SetWidth(CW-4); self.versionsHint:SetJustifyH("LEFT"); self.versionsHint:SetTextColor(MUTED[1],MUTED[2],MUTED[3])
    if self.versionsHint.SetWordWrap then self.versionsHint:SetWordWrap(true) end
    -- New characters.
    local new=self.panes.new
    self.newCharacter=FT:Dropdown(new,CW,function()
        local choices={{value="\001last",label="Last used profile",icon="Interface\\Icons\\INV_Misc_Book_09"}}
        for _,entry in ipairs(self:ProfileList()) do choices[#choices+1]=entry end
        return choices
    end,function(value) FT.db.newCharacterProfile=value~="\001last" and value or nil; self:Refresh() end,"character")
    self.newCharacter:SetPoint("TOPLEFT",24,-66); self.newCharacter:SetHeight(34); self.newCharacter.menuWidth=CW
    FT:Tooltip(self.newCharacter,"Profile for new characters","The profile a new character starts with.")
    hint(new,self.newCharacter,"The profile a new character starts with.")
    -- Default settings.
    local reset=self.panes.reset
    self.defaults=FT:QuietButton(reset,"Default settings",CW,34,"reset"); self.defaults:SetPoint("TOPLEFT",24,-66)
    self.defaults.outline=true; FT:UpdateButton(self.defaults); self.defaults.label:SetTextColor(1,.86,.55)
    self.defaults:SetScript("OnClick",function() self:DefaultSettings() end)
    FT:Tooltip(self.defaults,"Default settings","Everything back to the game's defaults. A copy is kept under Earlier versions; macros, other profiles and flight times stay. Reloads.")
    hint(reset,self.defaults,"Everything ForeverTools changes goes back to the game's defaults. A copy is kept under Earlier versions. Reloads.")
    self.choice=true -- older code checks this to know the window is built
    self.uiReady=true
    self:Refresh()
end
FT:RegisterModule("Profiles",Profiles)
for key,name in pairs(Profiles.pages) do
    if key~="list" then
        FT:RegisterModule(name,{Open=function(page) Profiles:ShowPage(key); page.frame=Profiles.frame end,Refresh=function() Profiles:Refresh() end})
    end
end
function Profiles:WelcomeCharacter()
    local guid=self:Character(); if not guid then return end
    FT.db.profileCharacters=FT.db.profileCharacters or {}
    -- Names for "Used by" on the Profiles page.
    FT.db.characterNames=type(FT.db.characterNames)=="table" and FT.db.characterNames or {}
    FT.db.characterNames[guid]=self:CharacterName()
    local previous=FT.db.profileCharacters[guid]
    if FT.db.profileResets and FT.db.profileResets[guid] then
        -- The profile this character used was deleted on another character.
        FT.db.profileResets[guid]=nil
        self:DefaultsForCharacter()
        FT.db.profileClean=type(FT.db.profileClean)=="table" and FT.db.profileClean or {}
        FT.db.profileClean[guid]=true; FT.db.liveOwner=guid
        FT:Toast("Your profile was deleted on another character. Default settings are used.",5)
        return
    end
    local draft=FT.db.profileDrafts and FT.db.profileDrafts[guid]
    if type(draft)=="table" or (previous and self:Store()[previous]) then
        -- Restore the character's working copy without replacing a named snapshot.
        local profile=previous and self:Store()[previous]
        if type(draft)=="table" and draft.changesOnly==2 and type(profile)=="table" then
            -- The profile as saved, plus only what this character changed.
            local changes=type(draft.changes)=="table" and draft.changes or {}
            for _,key in ipairs(keys) do FT.db[key]=merge(copy(profile[key]),changes[key]) end
        else
            local source=type(draft)=="table" and draft or profile
            for _,key in ipairs(keys) do FT.db[key]=copy(source[key]) end
        end
        local assigned=previous and self:Store()[previous] and previous or nil
        self.active,self.selected=assigned,assigned
        if type(draft)=="table" then
            -- One-time move from 0.15: changes that were never saved ("Not
            -- now") go into the profile now, since profiles save by themselves.
            FT.db.profileDrafts[guid]=nil
            local store=self:Store()
            local name=assigned
            if not name then
                local base=self:CharacterName(); name=base; local n=2
                while store[name] do name=base.." "..n; n=n+1 end
                self.selected=name; self:Remember(name)
            else self:Archive(name,"Before update") end
            store[name]=self:Snapshot(); FT.db.profileVault[name]=copy(store[name])
        end
        for _,name in ipairs(applyModules) do
            local module=FT.modules[name]; if module then module:Apply() end
        end
        FT:UpdateMinimap()
    elseif previous==nil then
        -- A new character: ask whether to use a saved profile or start a new
        -- one. Closing the question keeps Blizzard's defaults.
        local others=false
        for other in pairs(FT.db.profileCharacters) do if other~=guid then others=true; break end end
        FT.db.profileCharacters[guid]=false
        local saved=self:NewCharacterProfile() or self:AnyProfile()
        if saved or others then
            -- Settings are saved for the whole account, so what is in use
            -- right now is the look of the character played before. With no
            -- saved profile that look stays (nothing to start from instead).
            if saved and others then self:StartClean(guid) end
            FT.db.profileAsk=type(FT.db.profileAsk)=="table" and FT.db.profileAsk or {}
            FT.db.profileAsk[guid]=true
            C_Timer.After(3,function() self:AskNewCharacter() end)
        end
    elseif previous==false then
        -- No profile. A character that started clean stays on Blizzard's
        -- defaults until it gets a profile, whoever was played before it.
        if type(FT.db.profileClean)=="table" and FT.db.profileClean[guid] and FT.db.liveOwner~=guid then self:StartClean(guid) end
        if type(FT.db.profileAsk)=="table" and FT.db.profileAsk[guid] then
            -- The question never got an answer (a reload closed it): ask again.
            C_Timer.After(3,function() self:AskNewCharacter() end)
        end
    end
    -- Whose settings are in use from here on.
    FT.db.liveOwner=guid
end
-- Put this character on Blizzard's defaults and remember that it has no look
-- of its own, so it never picks up another character's settings later.
function Profiles:StartClean(guid)
    self:KeepForOthers(guid)
    self:DefaultsForCharacter()
    FT.db.profileClean=type(FT.db.profileClean)=="table" and FT.db.profileClean or {}
    FT.db.profileClean[guid]=true
end
-- Before a character is put on defaults: older characters that have no
-- profile (and so only ever had the settings in use) get those settings as
-- their own working copy, restored (and saved as a profile named after them)
-- the next time they log in. Nobody loses a look because a new character
-- was made.
function Profiles:KeepForOthers(guid)
    local store=self:Store(); local snapshot
    local clean=type(FT.db.profileClean)=="table" and FT.db.profileClean or {}
    for other,profile in pairs(FT.db.profileCharacters or {}) do
        if other~=guid and not clean[other] and not (type(profile)=="string" and type(store[profile])=="table") then
            FT.db.profileDrafts=type(FT.db.profileDrafts)=="table" and FT.db.profileDrafts or {}
            if FT.db.profileDrafts[other]==nil then snapshot=snapshot or self:Snapshot(); FT.db.profileDrafts[other]=copy(snapshot) end
        end
    end
end
-- The new-character question was answered (a choice, or closed by the player).
function Profiles:Answered()
    local guid=self:Character()
    if guid and type(FT.db.profileAsk)=="table" then FT.db.profileAsk[guid]=nil end
end
function Profiles:AnyProfile()
    for name,profile in pairs(self:Store()) do if type(name)=="string" and type(profile)=="table" then return name end end
end
function Profiles:ProfileList()
    local list={}
    for name,profile in pairs(self:Store()) do
        if type(name)=="string" and type(profile)=="table" then list[#list+1]={value=name,label=name,icon="Interface\\Icons\\INV_Misc_Book_09"} end
    end
    table.sort(list,function(a,b) return a.label<b.label end)
    return list
end
-- First and last name as the player knows them ("Krilar Xcvi").
function Profiles:DisplayName()
    local name,last
    if UnitFullName then name,last=UnitFullName("player") end
    if not name and UnitName then name=UnitName("player") end
    name=type(name)=="string" and name~="" and name or "this character"
    if type(last)=="string" and last~="" then return name.." "..last end
    return name
end
-- Built-in templates: a new profile from default settings plus one look.
-- Nothing else is turned on; the player adjusts the rest.
Profiles.templates={
    {key="dark",label="Darkmode",preset="dark",text="Dark skins everywhere. Nothing else is turned on."},
    {key="class",label="Class Colors",preset="class",colors=true,text="Class-colored skins and health bars. Nothing else is turned on."},
    {key="soft",label="Soft Shadow",preset="soft",text="Soft see-through skins with a shadow. Nothing else is turned on."},
}
local TEMPLATE="template:"
-- The Edit Mode choices for a new character: your own layouts (the active
-- one first when it is yours), then "Keep the game's". Empty without any.
local KEEP_LAYOUT="\001keep"
function Profiles:LayoutChoices()
    local layoutModule=FT.modules.EditModeLayout
    if not (layoutModule and layoutModule.Custom) then return {} end
    local list,active=layoutModule:Custom()
    if #list==0 then return {} end
    table.sort(list,function(a,b) if a.index==active then return true elseif b.index==active then return false end return a.index<b.index end)
    local out={}
    for _,l in ipairs(list) do out[#out+1]={value=l.index,label=l.name} end
    out[#out+1]={value=KEEP_LAYOUT,label="Don't change"}
    return out
end
function Profiles:LayoutLabel(value)
    for _,o in ipairs(self:LayoutChoices()) do if o.value==value then return o.label end end
    return "Don't change"
end
function Profiles:UseChosenLayout()
    local frame=self.newCharacterFrame
    local index=frame and frame.layoutPick and frame.layoutPick:IsShown() and frame.layoutChoice
    if type(index)~="number" then return end
    local layoutModule=FT.modules.EditModeLayout
    if layoutModule and layoutModule.Use then
        local ok,why=layoutModule:Use(index)
        if not ok and why then FT:Toast("Edit Mode layout: "..why,4) end
    end
end
function Profiles:ChoiceLabel(value)
    local t=self:Template(value); return t and (t.label.." (template)") or tostring(value or "")
end
function Profiles:Template(value)
    if type(value)~="string" or value:sub(1,#TEMPLATE)~=TEMPLATE then return nil end
    local key=value:sub(#TEMPLATE+1)
    for _,t in ipairs(self.templates) do if t.key==key then return t end end
end
-- Templates first, then the player's own profiles (for the new-character question).
function Profiles:ChoiceList()
    local list={}
    for _,t in ipairs(self.templates) do list[#list+1]={value=TEMPLATE..t.key,label=t.label.." (template)",icon="Interface\\Icons\\"..FT.icons.skins,tooltip=t.text} end
    for _,entry in ipairs(self:ProfileList()) do list[#list+1]=entry end
    return list
end
function Profiles:UseTemplate(key)
    local t=self:Template(TEMPLATE..tostring(key)); if not t then return false end
    if InCombatLockdown() then FT:Toast("Choose a template outside combat."); return false end
    local name,n=t.label,2
    while self:Store()[name] do name=t.label.." "..n; n=n+1 end
    if not self:Create(name) then return false end
    FT.modules.IconStyles:ApplyPresetToAll(t.preset)
    if t.colors then
        local colors=FT.modules.UnitColors:Settings()
        for _,unit in ipairs({"player","target","focus"}) do colors[unit]=true end
        FT.modules.UnitColors:Apply()
    end
    self:Save(name,true,true)
    FT:Toast('Using the "'..t.label..'" template as profile "'..name..'".',4)
    return true
end
function Profiles:AskNewCharacter()
    if InCombatLockdown() then self.askAfterCombat=true; return end
    self.askAfterCombat=nil
    -- A new character often starts with a cutscene or a hidden interface: wait
    -- until it is back (up to two minutes) so the question is really seen.
    if UIParent and UIParent.IsShown and not UIParent:IsShown() then
        self.askWaits=(self.askWaits or 0)+1
        if self.askWaits<=60 then C_Timer.After(2,function() self:AskNewCharacter() end) end
        return
    end
    self.askWaits=nil
    if not self.newCharacterFrame then
        local frame=FT:Window("ForeverToolsNewCharacter","New character",560,304); self.newCharacterFrame=frame
        frame.noSavePrompt=true
        -- A fight only puts the question away for a moment; it comes back
        -- afterwards and counts as answered only when you close it yourself.
        frame.keepAfterCombat=true
        frame:HookScript("OnHide",function()
            -- Still "shown" means the interface above it was hidden (cutscene,
            -- Alt+Z): that is not an answer.
            if frame:IsShown() then return end
            if not FT.hidingForCombat and not InCombatLockdown() then self:Answered() end
        end)
        frame:SetFrameStrata("FULLSCREEN_DIALOG"); frame.homeButton:Hide()
        local text=FT:Label(frame,"",14); text:SetPoint("TOPLEFT",24,-60); text:SetWidth(512); frame.text=text
        local pick=FT:Dropdown(frame,512,function() return self:ChoiceList() end,function(value) frame.choice=value; frame.pick.value=value; frame.pick.label:SetText(self:ChoiceLabel(value)) end,"profiles")
        pick:SetPoint("TOPLEFT",24,-104); pick:SetHeight(34); pick.menuWidth=300; frame.pick=pick
        FT:Tooltip(pick,"Template or profile","A look to start from, or one of your profiles.")
        -- Your own Edit Mode layouts (only when you have made one): the one
        -- to use on this character too.
        local layoutText=FT:Label(frame,"Edit Mode layout:",14); frame.layoutText=layoutText
        local layoutPick=FT:Dropdown(frame,512,function() return self:LayoutChoices() end,function(value)
            frame.layoutChoice=value; frame.layoutPick.value=value; frame.layoutPick.label:SetText(self:LayoutLabel(value))
        end,"INV_Misc_Spyglass_03")
        layoutPick:SetHeight(34); layoutPick.menuWidth=260; frame.layoutPick=layoutPick
        FT:Tooltip(layoutPick,"Edit Mode layout","Where your bars and frames sit. Your own layouts; the game's Modern and Classic are left out.")
        local note=FT:Label(frame,"",12)
        note:SetPoint("TOPLEFT",24,-150); note:SetWidth(512); note:SetTextColor(.66,.59,.48); frame.note=note
        local new=FT:QuietButton(frame,"New profile",252,34,"add"); new:SetPoint("BOTTOMLEFT",24,22)
        new:SetScript("OnClick",function()
            local base=self:CharacterName(); local name,n=base,2
            while self:Store()[name] do name=base.." "..n; n=n+1 end
            self:UseChosenLayout(); frame:Hide()
            if self:Create(name) and FT.modules.Onboarding then FT.modules.Onboarding:ShowSetup(false) end
        end)
        FT:Tooltip(new,"New profile","A new profile with everything off, then a short setup.")
        local import=FT:QuietButton(frame,"Import ForeverTools profile",252,34,"INV_Misc_Note_03"); import:SetPoint("BOTTOMLEFT",24,64)
        import:SetScript("OnClick",function()
            self:Transfer(true,function(name)
                self:UseChosenLayout(); frame:Hide()
                if self:Load(name,false,true) then FT:Toast('Profile "'..name..'" imported and in use.',4) end
            end)
        end)
        FT:Tooltip(import,"Import ForeverTools profile","Paste a ForeverTools export string.")
        local importEdit=FT:QuietButton(frame,"Import Edit Mode profile",252,34,"INV_Misc_Note_03"); importEdit:SetPoint("BOTTOMLEFT",284,64); frame.importEdit=importEdit
        importEdit:SetScript("OnClick",function() if FT.modules.EditModeLayout then FT.modules.EditModeLayout:Show() end end)
        FT:Tooltip(importEdit,"Import Edit Mode profile","Paste an Edit Mode string. Separate from the ForeverTools string.")
        local use=FT:AccentButton(frame,"Use selected",252,34,"INV_Scroll_03"); use:SetPoint("BOTTOMLEFT",284,22)
        use:SetScript("OnClick",function()
            local name=frame.choice
            local template=self:Template(name)
            if template then self:UseChosenLayout(); frame:Hide(); self:UseTemplate(template.key); return end
            if not name or not self:Store()[name] then return end
            self:UseChosenLayout(); frame:Hide()
            if self:Load(name,false,true) then FT:Toast('Using profile "'..name..'".',3) end
        end)
        FT:Tooltip(use,"Use","Use it on this character.")
        use.primary=true; FT:UpdateButton(use)
        frame.use=use; frame.new=new; frame.import=import
    end
    local frame=self.newCharacterFrame
    local name=self:NewCharacterProfile() or self:AnyProfile()
    local choice=name or (TEMPLATE..self.templates[1].key)
    frame.choice=choice; frame.pick.value=choice; frame.pick.label:SetText(self:ChoiceLabel(choice))
    frame.pick:SetShown(true); frame.use:SetShown(true)
    local who=self:DisplayName()
    -- With profiles already made: a small window, pick one or start new.
    -- Without: the full window with looks and imports.
    local compact=name and true or false
    local W=compact and 360 or 560
    frame:SetSize(W,compact and 180 or 304)
    frame.text:SetWidth(W-48); frame.pick:SetWidth(W-48); frame.note:SetWidth(W-48)
    frame.import:SetShown(not compact); frame.importEdit:SetShown(not compact)
    local half=compact and math.floor((W-56)/2) or 252
    frame.new:SetWidth(half); frame.use:SetWidth(half)
    frame.new:ClearAllPoints(); frame.new:SetPoint("BOTTOMLEFT",24,22)
    frame.use:ClearAllPoints(); frame.use:SetPoint("BOTTOMRIGHT",-24,22)
    frame.use.label:SetText(compact and "Use profile" or "Use selected")
    if compact then
        frame.text:SetText("Profile for "..who..":")
        frame.note:SetText("")
    else
        frame.text:SetText("Which settings should "..who.." use? Pick a look, start new, or import.")
        frame.note:SetText("Closing keeps your current settings. Change it any time in /ft > Profiles.")
    end
    frame.pick:ClearAllPoints(); frame.pick:SetPoint("TOPLEFT",24,compact and -84 or -104)
    -- Edit Mode layout: only with layouts of your own; yours is suggested.
    local layouts=self:LayoutChoices()
    local withLayout=#layouts>1
    local extra=withLayout and 72 or 0
    frame.layoutText:SetShown(withLayout); frame.layoutPick:SetShown(withLayout)
    frame.layoutChoice=withLayout and layouts[1].value or nil
    if withLayout then
        frame.layoutPick.value=frame.layoutChoice; frame.layoutPick.label:SetText(self:LayoutLabel(frame.layoutChoice))
        frame.layoutPick:SetWidth(W-48)
        local top=compact and -128 or -148
        frame.layoutText:ClearAllPoints(); frame.layoutText:SetPoint("TOPLEFT",24,top)
        frame.layoutPick:ClearAllPoints(); frame.layoutPick:SetPoint("TOPLEFT",24,top-24)
    end
    frame:SetHeight((compact and 180 or 304)+extra)
    frame.note:ClearAllPoints(); frame.note:SetPoint("TOPLEFT",24,-150-extra)
    -- On the right side of the screen: other addons often ask their own
    -- first-login questions in the middle.
    frame:ClearAllPoints(); frame:SetPoint("RIGHT",UIParent,"RIGHT",-80,60); frame:Show()
end
-- The explicit choice, else the most recently used profile, if it still exists.
function Profiles:NewCharacterProfile()
    local store=self:Store()
    local chosen=FT.db.newCharacterProfile
    if type(chosen)=="string" and type(store[chosen])=="table" then return chosen end
    local last=FT.db.lastProfile
    if type(last)=="string" and type(store[last])=="table" then return last end
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN"); events:RegisterEvent("PLAYER_LOGOUT"); events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent",function(_,event)
    if not FT.dbReady then return end
    if event=="PLAYER_REGEN_ENABLED" then
        if Profiles.askAfterCombat then C_Timer.After(1,function() Profiles:AskNewCharacter() end) end
    elseif event=="PLAYER_LOGIN" then C_Timer.After(0,function()
        -- Each step runs even if an earlier one fails (the error is still
        -- reported), so one problem can't leave a character without its profile.
        local function step(name) local ok,err=pcall(Profiles[name],Profiles); if not ok and geterrorhandler then geterrorhandler()(err) end end
        step("TrimBackups"); step("WelcomeCharacter"); step("Checkpoint")
        FT.profilesReady=true; if FT.modules.MinimapIcons then FT.modules.MinimapIcons:Apply() end
    end)
    elseif event=="PLAYER_LOGOUT" then
        if Profiles.resetting then return end
        Profiles:AutoSave(true)
    end
end)

-- Settings only: saved profiles, custom macros/fonts, learned flight routes,
-- rank knowledge and macro history are kept. A reload re-applies native UI.
local resettable={"fps","fonts","unitColors","iconStyles","welcome","minimapEnabled","minimapAngle","minimapCollectorAngle","chat","system","customKeybinds","lootRoll","tooltip","buffReminder","flightTimer","leveling","vendor","dispelGlow","rareAlert","threat","fireAlert","smartKey","totems","movers","queueTimer","trinkets","autoRelease","personal","interrupts","thanks","moveWindows","bags","enemies","diminish","enemyCooldowns","actionFade","tradeLog","targetAlert"}
function Profiles:DefaultsForCharacter()
    for _,key in ipairs(resettable) do FT.db[key]=nil end
    self.active,self.selected=nil,nil
    local guid=self:Character()
    if guid then FT.db.profileCharacters=FT.db.profileCharacters or {}; FT.db.profileCharacters[guid]=false end
    for _,name in ipairs(applyModules) do local module=FT.modules[name]; if module and module.Apply then pcall(module.Apply,module) end end
    FT:UpdateMinimap()
    self:Checkpoint()
end
-- Game options ForeverTools can change on the player's behalf, returned to the
-- client's own defaults so the game looks as if the addon was never installed.
local function restoreGameOptions()
    local get=(C_CVar and C_CVar.GetCVarDefault) or GetCVarDefault
    local set=(C_CVar and C_CVar.SetCVar) or SetCVar
    if not get or not set then return end
    for _,name in ipairs({"scriptErrors","minimapShowPlayerCoords","ffxDeath"}) do
        local ok,value=pcall(get,name)
        if ok and type(value)=="string" then pcall(set,name,value) end
    end
end
-- Clears every setting (content such as custom macros and fonts, other
-- profiles, flight times and rank knowledge stay) and reloads, so every
-- Blizzard frame, font, binding and color is rebuilt untouched.
function Profiles:ApplyDefaults(profileName)
    for _,key in ipairs(resettable) do FT.db[key]=nil end
    restoreGameOptions()
    local guid=self:Character()
    if guid then
        if FT.db.profileDrafts then FT.db.profileDrafts[guid]=nil end
        FT.db.profileCharacters=FT.db.profileCharacters or {}
        FT.db.profileCharacters[guid]=profileName or false
    end
    if profileName and type(self:Store()[profileName])=="table" then
        self:Archive(profileName,"Before default settings")
        local stored=self:Store()[profileName]
        for _,key in ipairs(resettable) do stored[key]=nil end
        if type(FT.db.profileVault)=="table" then FT.db.profileVault[profileName]=copy(stored) end
    end
    self.resetting=true
    ReloadUI()
end
function Profiles:ResetSettings()
    if InCombatLockdown() then FT:Toast("Reset settings outside combat."); return end
    FT:Confirm("Reset all ForeverTools settings?\n\nProfiles, macros and flight times are kept. Your interface reloads.",function()
        self:ApplyDefaults(nil)
    end)
end
function Profiles:DefaultSettings()
    if InCombatLockdown() then FT:Toast("Reset settings outside combat."); return end
    local name=self.active and self:Store()[self.active] and self.active or nil
    local target=name and ('profile "'..name..'"') or "your current settings"
    FT:Confirm("Reset "..target.." to default settings?\n\nEverything goes back to the game's defaults. Macros, other profiles and flight times are kept. Your interface reloads.",function()
        self:ApplyDefaults(name)
    end)
end
-- Safety copies of a profile from before it was overwritten or deleted.
-- Three per profile is plenty; older saved data kept ten.
local backupLimit=3
function Profiles:TrimBackups()
    for _,history in pairs(type(FT.db.profileBackups)=="table" and FT.db.profileBackups or {}) do
        if type(history)=="table" then while #history>backupLimit do table.remove(history,1) end end
    end
end
function Profiles:Archive(name,label)
    if type(self:Store()[name])~="table" then return end
    FT.db.profileBackups=FT.db.profileBackups or {}
    local history=FT.db.profileBackups[name] or {}; FT.db.profileBackups[name]=history
    -- Nothing changed since the last backup: no need for another copy.
    local last=history[#history]
    if type(last)=="table" and same(last.settings,self:Store()[name]) then return end
    history[#history+1]={time=time(),label=label,settings=copy(self:Store()[name])}
    while #history>backupLimit do table.remove(history,1) end
end
-- Fill every module's defaults up front. Defaults are written lazily when a
-- module first reads its settings, which must never look like a user change.
function Profiles:Normalize()
    -- Every module fills in its defaults first, so opening a page for the
    -- first time never counts as a change.
    for _,name in ipairs({"LootRoll","System","Tooltip","QualityOfLife","FlightTimer","BuffReminder","CooldownReminder","Leveling","UnitColors","Chat","CustomKeybinds","IconStyles","DispelGlow","RareAlert","Threat","SmartKey","Totems","Movers","QueueTimer","Trinkets","AutoRelease","PersonalResource","Interrupts","Bags","Enemies","Diminish","EnemyCooldowns","TradeLog"}) do
        local module=FT.modules[name]
        if module and module.Settings then pcall(module.Settings,module) end
    end
    local skins=FT.modules.IconStyles
    if skins then
        pcall(skins.Area,skins,"actions"); pcall(skins.Area,skins,"buffs")
        for _,entry in ipairs(skins.extraOptions or {}) do pcall(skins.Area,skins,entry[1]) end
    end
    local fonts=FT.modules.FontManager
    if fonts then for _,id in ipairs(fonts.order or {"general"}) do pcall(fonts.Settings,fonts,id) end end
end
-- Compare the settings with the last saved or loaded state directly. (This
-- used to build a whole export string each time a window closed.)
function Profiles:HasChanges()
    local baseline=self.baseline
    if type(baseline)~="table" then return false end
    for _,key in ipairs(keys) do if not same(FT.db[key],baseline[key]) then return true end end
    return false
end
-- Changes go straight into the profile this character uses: written when a
-- ForeverTools window closes, before switching profiles, and on logout or
-- reload (never on every click). Before the first change of a session the
-- profile is backed up once, so Profiles > Undo can put it back.
-- A character without a profile gets one named after it on its first change.
function Profiles:AutoSave(full)
    if not FT.dbReady or not self.baseline or self.resetting then return end
    if full then self:CaptureActionMacros() end
    self:Normalize()
    if not self:HasChanges() then return end
    local store=self:Store()
    local name=self.active and type(store[self.active])=="table" and self.active or nil
    if not name then
        local base=self:CharacterName(); name=base; local n=2
        while store[name] do name=base.." "..n; n=n+1 end
        self.selected=name; self:Remember(name)
    end
    self.sessionBackups=self.sessionBackups or {}
    if not self.sessionBackups[name] then self.sessionBackups[name]=true; self:Archive(name,"Before this session") end
    store[name]=self:Snapshot(); FT.db.profileVault[name]=copy(store[name])
    self:Checkpoint(); self:Refresh()
end
-- Older name, still called by a few places.
function Profiles:SaveDraft() self:AutoSave() end
function Profiles:Checkpoint()
    self:Normalize()
    FT.db.profileSchema=2
    local baseline={}
    for _,key in ipairs(keys) do baseline[key]=copy(FT.db[key]) end
    self.baseline=baseline
    local guid=self:Character()
    if guid and FT.db.profileDrafts then FT.db.profileDrafts[guid]=nil end
end
function Profiles:CharacterName()
    local name,realm
    if UnitFullName then name,realm=UnitFullName("player") elseif UnitName then name=UnitName("player") end
    if not (realm and realm~="") and GetRealmName then realm=GetRealmName() end
    -- The game can leave the realm empty (since Nov 20): the one the bags remember.
    if not (type(realm)=="string" and realm~="") and FT.Bags and FT.Bags.Ruleset then local _,shown=FT.Bags:Ruleset(); if shown~="?" then realm=shown end end
    realm=type(realm)=="string" and realm~="" and realm or "Realm"
    return (name or "Character").."-"..realm
end
-- Key bindings travel only inside an export string, never inside saved
-- settings: WoW keeps bindings itself. Import applies them on request, out of
-- combat, through the game's own binding API into the current binding set.
function Profiles:CaptureBindings()
    if type(GetNumBindings)~="function" or type(GetBinding)~="function" then return nil end
    local map,count={},0
    for i=1,GetNumBindings() do
        local info={GetBinding(i)}
        local action=info[1]
        if type(action)=="string" and action~="" then
            for k=3,#info do
                local key=info[k]
                if type(key)=="string" and key~="" and not map[key] then map[key]=action; count=count+1 end
            end
        end
    end
    return count>0 and map or nil
end
function Profiles:ValidBindings(map)
    if type(map)~="table" then return nil end
    local count=0
    -- A key that can't be read is left out; the others still count.
    local clean={}
    for key,action in pairs(map) do
        if type(key)=="string" and type(action)=="string" and #key<=64 and #action<=256 and key~="" and action~="" then
            clean[key]=action; count=count+1; if count>3000 then break end
        end
    end
    return count>0 and clean or nil
end
function Profiles:ApplyBindings(map,noSave,quiet)
    if InCombatLockdown() then FT:Toast("Keybinds can only change outside combat."); return false end
    if type(SetBinding)~="function" or type(SaveBindings)~="function" then FT:Toast("Keybinds cannot be changed in this game version."); return false end
    -- Clear the current keys first so the result matches the exported layout
    -- exactly, then bind every imported key. Unknown actions are skipped.
    local current=self:CaptureBindings() or {}
    for key in pairs(current) do SetBinding(key) end
    local applied,skipped=0,0
    for key,action in pairs(map) do
        local ok,result=pcall(SetBinding,key,action)
        if ok and result~=false then applied=applied+1 else skipped=skipped+1 end
    end
    if applied==0 then
        -- Nothing matched this client: put the previous bindings back untouched.
        for key,action in pairs(current) do SetBinding(key,action) end
        if not quiet then FT:Toast("None of these keybinds work here. Yours are unchanged.",4) end
        return false
    end
    if not noSave then
        local set=GetCurrentBindingSet and GetCurrentBindingSet() or 1
        SaveBindings(set)
    end
    if not quiet then FT:Toast(applied.." keybinds applied"..(skipped>0 and (" ("..skipped.." not available here)") or "")..".",4) end
    return true
end
-- The extra parts an export string can carry besides settings.
Profiles.transferParts={
    {key="keys",data="bindings",export="exportBindings",label="Keybinds",icon="keybind",
        exportTip="Put all your current keybinds in the string.",
        importTip="Replace your keybinds with the ones in this string. Yours are backed up first."},
    {key="bars",data="actionBars",export="exportBars",label="Action bars",icon="macros",
        exportTip="Include what sits in each action bar slot.",
        importTip="Put spells, items and macros back in the same slots (same class). Your bars are backed up first."},
    {key="spellBinds",data="spellBinds",export="exportSpellBinds",label="Spell binds",icon="keybind",
        exportTip="Include your spell binds and role keys.",
        importTip="Use the spell binds and role keys in this string. Yours are backed up first."},
}
function Profiles:Transfer(importing,onImported)
    if not self.transfer then
        local frame=FT:Window("ForeverToolsProfileTransfer","Profile transfer",600,430); self.transfer=frame
        frame.noSavePrompt=true
        frame:SetFrameStrata("FULLSCREEN_DIALOG")
        if frame.homeButton then frame.homeButton:Hide() end
        -- Plain answers to "will my string still work later?"
        local about=FT:Info(frame,"Will my string keep working?","Yes, also after updates.\n\n• New settings start at their defaults.\n• Keybinds for removed actions are skipped.\n• Action bars need the same class; unlearned spells are skipped.\n• Custom fonts need the same font file.\n\nExport again after big changes.")
        about:SetPoint("RIGHT",frame.closeButton,"LEFT",-8,0)
        local info=FT:Label(frame,"",13); info:SetPoint("TOPLEFT",24,-66); info:SetSize(550,45); frame.info=info
        local scroll=CreateFrame("ScrollFrame",nil,frame,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",24,-150); scroll:SetSize(528,160); FT:Panel(scroll)
        local box=CreateFrame("EditBox",nil,scroll); box:SetMultiLine(true); box:SetFont(FT.bodyFont,12,""); box:SetSize(520,160); box:SetAutoFocus(false); scroll:SetScrollChild(box); frame.box=box
        box:SetTextInsets(6,6,6,6)
        -- No length limit: a full export with keybinds and action bars is long.
        if box.SetMaxLetters then box:SetMaxLetters(0) end
        if box.SetMaxBytes then box:SetMaxBytes(0) end
        local pasteHint=FT:Label(box,"Paste string here",13);pasteHint:SetPoint("TOPLEFT",box,10,-10);frame.pasteHint=pasteHint
        box:SetScript("OnTextChanged",function(_,user)
            -- The box grows with the text, but not without end: a whole profile
            -- is hundreds of thousands of characters, and a box tens of
            -- thousands of pixels tall made pasting stutter. Select all and
            -- copy still take the whole text.
            local n=#box:GetText(); box:SetHeight(math.max(160,math.min(4000,math.ceil(n/65)*16)));pasteHint:SetShown(n==0)
            if frame.importing and user then
                -- A string from Edit Mode (or anything else) is not a profile.
                local wrong=n>0 and not box:GetText():match("^%s*FT1:")
                frame.info:SetText(wrong and "Not a ForeverTools string. Edit Mode layouts go in /ft editmode." or frame.infoText)
                if wrong then frame.info:SetTextColor(1,.6,.45) else frame.info:SetTextColor(.95,.90,.81) end
                local data=n>0 and FT:DecodeProfile(box:GetText())
                for _,part in ipairs(self.transferParts) do
                    frame.has[part.key]=type(data)=="table" and data[part.data]~=nil
                    frame.apply[part.key]=frame.has[part.key]
                end
                self:RefreshTransfer()
            end
        end)
        local name=CreateFrame("EditBox",nil,frame,"InputBoxTemplate"); name:SetSize(540,28); name:SetPoint("TOPLEFT",30,-114); name:SetFont(FT.bodyFont,14,""); name:SetAutoFocus(false); frame.name=name
        name:SetTextInsets(8,8,0,0)
        local nameHint=FT:Label(name,"Add profile name here",13);nameHint:SetPoint("LEFT",8,0);frame.nameHint=nameHint
        name:SetScript("OnTextChanged",function() nameHint:SetShown(name:GetText()=="") end)
        -- The game gives these boxes no blinking cursor of their own here.
        FT:TextCaret(box,6,{light=true})
        FT:TextCaret(name,8,{insetY=5,single=true})
        FT:Tooltip(name,"Imported profile name","A new name. Importing never replaces a profile.")
        local button=FT:QuietButton(frame,"Import profile",220,32,"INV_Misc_Note_03"); button:SetPoint("BOTTOMLEFT",24,25); frame.import=button
        -- Edit Mode layouts are never part of this string; say so, and point to the how-to.
        local layout=FT:QuietButton(frame,"Edit Mode layout",220,32,"INV_Misc_Note_02"); layout:SetPoint("BOTTOMRIGHT",-24,25); frame.layout=layout
        layout:SetScript("OnClick",function() if FT.modules.EditModeLayout then FT.modules.EditModeLayout:Show() end end)
        FT:Tooltip(layout,"Edit Mode layout","Your Edit Mode layout has its own string. Click to export or import it.")
        button:SetScript("OnClick",function()
            local data,err=FT:DecodeProfile(box:GetText())
            if not data then FT:Toast(err); return end
            local profileName=name:GetText():match("^%s*(.-)%s*$")
            if profileName=="" or #profileName>120 or self:Store()[profileName] then FT:Toast("Choose a new profile name (1–120 characters)."); return end
            local clean,skippedAreas=self:ValidateImport(data.settings)
            if not clean then FT:Toast(skippedAreas); return end
            local bindings=data.bindings~=nil and self:ValidBindings(data.bindings)
            -- Broken keybinds never stop the rest: they are left out.
            if data.bindings~=nil and not bindings then skippedAreas[#skippedAreas+1]="Keybinds" end
            local backups=FT.modules.Backups
            local bars=frame.apply.bars and backups and backups:ValidBars(data.actionBars)
            local spellBinds=frame.apply.spellBinds and backups and backups:ValidSpellBinds(data.spellBinds)
            local useKeys=bindings and frame.apply.keys
            if (useKeys or bars or spellBinds) and InCombatLockdown() then FT:Toast("Import keybinds and action bars outside combat."); return end
            self:Store()[profileName]=clean; FT.db.profileVault[profileName]=copy(clean); self.selected=profileName; self:Refresh(); frame:Hide()
            -- A copy of what you have now comes first, so it can be put back
            -- (Keybinds > Backups).
            if (useKeys or bars or spellBinds) and backups then backups:Take("Before import",true) end
            if useKeys then self:ApplyBindings(bindings,false,true) end
            local skipped,otherClass
            if bars then
                local _,class=UnitClass("player")
                if bars.class and bars.class~=class then otherClass=true else local _,missing=backups:ApplyBars(bars); skipped=missing end
            end
            if spellBinds then backups:ApplySpellBinds(spellBinds) end
            self:ImportSkinTemplates(data.skinTemplates)
            local parts={}
            if useKeys then parts[#parts+1]="keybinds" end
            if bars and not otherClass then parts[#parts+1]="action bars" end
            if spellBinds then parts[#parts+1]="spell binds" end
            if #parts>0 then
                FT:Toast("Applied "..table.concat(parts,", ")..". Your old setup is in Keybinds > Backups and restore."..
                    (skipped and #skipped>0 and ("\nSkipped (not learned or not in bags): "..table.concat(skipped,", ",1,math.min(#skipped,6))..(#skipped>6 and "…" or "")) or "")..
                    (otherClass and "\nAction bars are from another class and were not changed." or ""),8)
            end
            if #skippedAreas>0 then
                FT:Toast("Imported. Could not be read (kept at defaults): "..table.concat(skippedAreas,", ")..".",10)
            end
            local callback=self.onImported; self.onImported=nil
            if callback then callback(profileName)
            elseif self:Load(profileName,true,true) and #parts==0 then FT:Toast('Profile "'..profileName..'" imported and in use.',3) end
            self:Refresh()
        end)
        -- Three toggles, two meanings: what goes into an export, or which parts
        -- of a pasted string to apply. On import, only parts in the string show.
        frame.toggles={}
        for i,part in ipairs(self.transferParts) do
            local b=FT:QuietButton(frame,"",176,32,part.icon); b:SetPoint("BOTTOMLEFT",24+(i-1)*188,68); frame.toggles[part.key]=b
            b:SetScript("OnClick",function()
                if frame.importing then frame.apply[part.key]=not frame.apply[part.key]
                else FT.db[part.export]=not FT.db[part.export]; self:FillExport() end
                self:RefreshTransfer()
            end)
            FT:Tooltip(b,part.label,function() return frame.importing and part.importTip or part.exportTip end)
        end
    end
    local frame=self.transfer
    self.onImported=importing and onImported or nil
    -- Keybinds start off on every export: they are rarely wanted on another
    -- computer, and turning them on is one click.
    if not importing then FT.db.exportBindings=nil end
    frame.importing=importing; frame.has={}; frame.apply={}
    frame.titleText:SetText(importing and "Import profile" or "Export profile")
    frame.import:SetShown(importing); frame.name:SetShown(importing);frame.nameHint:SetShown(importing); frame.layout:SetShown(not importing)
    frame.infoText=importing and "Paste the string, name it, then click Import profile." or "Press Ctrl+C and keep it somewhere safe. Your Edit Mode layout has its own string."
    frame.info:SetText(frame.infoText); frame.info:SetTextColor(.95,.90,.81)
    if importing then frame.box:SetText("") else self:FillExport() end
    frame.name:SetText(""); self:RefreshTransfer(); FT:PlaceBeside(frame); frame:Show()
    if frame.box.SetFocus then frame.box:SetFocus() end
end
-- Skin templates travel with an export. On import they are added; a name
-- already in use gets " (imported)". Each one is checked like a profile's skins.
function Profiles:ImportSkinTemplates(list)
    if type(list)~="table" then return end
    if type(FT.db.skinTemplates)~="table" then FT.db.skinTemplates={} end
    for name,template in pairs(list) do
        if type(name)=="string" and #name>0 and #name<=40 and type(template)=="table" then
            local clean=self:ValidateImport({iconStyles=template})
            if clean and type(clean.iconStyles)=="table" then
                local target=name
                if FT.db.skinTemplates[target] then target=(name:sub(1,29)).." (imported)" end
                if not FT.db.skinTemplates[target] then FT.db.skinTemplates[target]=clean.iconStyles end
            end
        end
    end
end
function Profiles:FillExport()
    local frame=self.transfer
    local data={format=1,addonVersion=FT.version,settings=self:Snapshot()}
    if FT.db.exportBindings then data.bindings=self:CaptureBindings() end
    local backups=FT.modules.Backups
    if FT.db.exportBars and backups then data.actionBars=backups:CaptureBars() end
    if FT.db.exportSpellBinds and backups then data.spellBinds=backups:CaptureSpellBinds() end
    if type(FT.db.skinTemplates)=="table" and next(FT.db.skinTemplates) then data.skinTemplates=copy(FT.db.skinTemplates) end
    frame.box:SetText(FT:EncodeProfile(data))
    if frame.box.HighlightText then frame.box:HighlightText() end
end
function Profiles:RefreshTransfer()
    local frame=self.transfer; if not frame then return end
    for _,part in ipairs(self.transferParts) do
        local b=frame.toggles[part.key]
        if frame.importing then
            b:SetShown(frame.has[part.key]==true)
            b.label:SetText(part.label..": "..(frame.apply[part.key] and "On" or "Off")); FT:SetSelected(b,frame.apply[part.key])
        else
            b:Show()
            b.label:SetText(part.label..": "..(FT.db[part.export] and "On" or "Off")); FT:SetSelected(b,FT.db[part.export]==true)
        end
    end
end
-- Import only supported preference keys. Reject mismatched types before any
-- consumer sees data; never merge executable data or addon-owned frame state.
-- An import must never be refused because one part is wrong: a string made
-- by an earlier (or later) version must still bring everything it can. Each
-- setting area that fails the checks is left out (it keeps its defaults) and
-- named in skipped; the rest is imported.
local areaNames={fps="FPS counter",fonts="Fonts",unitColors="Unit frames",iconStyles="Skins",chat="Chat",system="System settings",customKeybinds="Mouse-wheel casting",customFonts="Your font files",lootRoll="Loot rolls",tooltip="Tooltip",buffReminder="Buff reminders",customMacros="Your macros",flightTimer="Flight timer",leveling="Leveling stats",dispelGlow="Dispel glow",actionMacros="Macro places",rareAlert="Rare alerts",threat="Threat meter",fireAlert="Fire alert",smartKey="Smart key",totems="Totems",movers="Element positions",queueTimer="Battleground timer",trinkets="Trinket menu",autoRelease="Auto release",personal="Game resource bars",interrupts="Interrupt bar",thanks="Thanks",moveWindows="Game window places",bags="Bags",enemies="Enemy alerts",diminish="Diminishing returns",enemyCooldowns="Enemy cooldowns",actionFade="Action bars on mouseover",tradeLog="Trade log",targetAlert="Targeted alert",alertStack="Alert stack",sapTracker="Sap tracker",friendMarks="Marked group players",spellMarks="Spell marks",smartAlerts="Smart alerts"}
function Profiles:ValidateImport(data)
    if type(data)~="table" then return nil,"Invalid or unsupported profile." end
    local result=self:StrictImport(data)
    if result then return result,{} end
    local kept,skipped={},{}
    for _,key in ipairs(keys) do
        if data[key]~=nil then
            if self:StrictImport({[key]=data[key]}) then kept[key]=data[key]
            else skipped[#skipped+1]=areaNames[key] or key end
        end
    end
    result=self:StrictImport(kept)
    if not result then return nil,"Invalid or unsupported profile." end
    return result,skipped
end
function Profiles:StrictImport(data)
    local result={}; local scalar={welcome="boolean",minimapEnabled="boolean",minimapAngle="number",minimapCollectorAngle="number",macroScope="string",macroUnlearnedIcons="boolean",macroBulkMouseover="boolean",macroPoisonConfirm="boolean",macroUpdates="string"}
    for _,key in ipairs(keys) do
        local v=data[key]
        if v~=nil then
            if type(v)~=(scalar[key] or "table") then return nil,"Invalid setting: "..key end
            result[key]=copy(v)
        end
    end
    local function check(t,types)
        for k,v in pairs(t or {}) do if types[k] and type(v)~=types[k] then return false end end; return true
    end
    if not check(result.fps,{enabled="boolean",fontSize="number",x="number",y="number",screenWidth="number",screenHeight="number",align="string",anchorX="number",anchorY="number",anchorWidth="number",anchorHeight="number"}) then return nil,"Invalid FPS settings." end
    if not check(result.queueTimer,{enabled="boolean",size="number",x="number",y="number",style="string"}) then return nil,"Invalid battleground timer settings." end
    if not check(result.diminish,{enabled="boolean",target="boolean",focus="boolean",self="boolean",tot="boolean",side="string",size="number",places="table",fontSize="number",text="string"}) then return nil,"Invalid diminishing returns settings." end
    if not check(result.enemyCooldowns,{enabled="boolean",bar="boolean",targetIcons="boolean",where="string",grow="string",name="string",side="string",icon="number",rows="number",targetSize="number",timeScale="number",nameScale="number",tx="number",ty="number",x="number",y="number"}) then return nil,"Invalid enemy cooldown settings." end
    if not check(result.autoRelease,{enabled="boolean",keepSelfRes="boolean"}) then return nil,"Invalid auto release settings." end
    if not check(result.alertStack,{grow="string",size="number",x="number",y="number",members="table"}) then return nil,"Invalid alert stack settings." end
    if not check(result.sapTracker,{enabled="boolean",sound="boolean",size="number",x="number",y="number",autoMark="boolean",mark1="number",mark2="number"}) then return nil,"Invalid Sap tracker settings." end
    if not check(result.friendMarks,{enabled="boolean",onJoin="boolean",onInvite="boolean",onTrade="boolean",shareGroup="boolean",shareGuild="boolean",others="boolean",tooltip="boolean",sound="boolean",x="number",y="number"}) then return nil,"Invalid marked group player settings." end
    if not check(result.spellMarks,{enabled="boolean",marks="table",hide="table",ask="boolean",asked="table",fade="boolean",showFixed="table"}) then return nil,"Invalid spell mark settings." end
    if type(result.spellMarks)=="table" and type(result.spellMarks.marks)=="table" then
        for class,list in pairs(result.spellMarks.marks) do
            if type(class)~="string" or type(list)~="table" then return nil,"Invalid spell mark settings." end
            for _,m in pairs(list) do
                if type(m)~="table" or type(m.spell)~="string" or not check(m,{spell="string",watch="string",id="number",unit="string",when="string",secs="number",show="string",style="string",strength="string",color="table",pulse="boolean",on="boolean"}) then return nil,"Invalid spell mark." end
                for i=1,3 do local v=m.color and m.color[i]; if v~=nil and (type(v)~="number" or v<0 or v>1) then return nil,"Invalid spell mark color." end end
            end
        end
    end
    if type(result.spellMarks)=="table" and type(result.spellMarks.hide)=="table" then
        for k,v in pairs(result.spellMarks.hide) do if type(k)~="string" or type(v)~="boolean" then return nil,"Invalid spell mark settings." end end
    end
    if not check(result.smartAlerts,{enabled="boolean",argent="boolean",onyxia="boolean",plague="boolean",swapBack="boolean",sound="boolean",size="number",x="number",y="number"}) then return nil,"Invalid smart alert settings." end
    if not check(result.personal,{order="table",text="table",preview="table"}) then return nil,"Invalid personal resource settings." end
    if not check(result.interrupts,{enabled="boolean",when="string",self="boolean",solo="boolean",say="boolean",sayChat="string",sayWhen="table",sayIn="string",sayOnlyHit="boolean",sayText="string",width="number",size="number",x="number",y="number",dock="string",grow="string",rows="number"}) then return nil,"Invalid interrupt bar settings." end
    if not check(result.thanks,{enabled="boolean",group="boolean"}) then return nil,"Invalid thanks settings." end
    if not check(result.moveWindows,{enabled="boolean",anytime="boolean",frames="table",refreshBar="boolean"}) then return nil,"Invalid window settings." end
    if type(result.moveWindows)=="table" and type(result.moveWindows.frames)=="table" then
        for name,p in pairs(result.moveWindows.frames) do
            if type(name)~="string" or #name>80 or type(p)~="table" or type(p.x)~="number" or type(p.y)~="number" then return nil,"Invalid window settings." end
        end
    end
    if type(result.personal)=="table" then
        for _,field in ipairs({"order","text","preview"}) do
            for k,v in pairs(result.personal[field] or {}) do
                if field=="order" and (type(k)~="number" or type(v)~="string") then return nil,"Invalid personal resource settings." end
                if field=="text" and (type(k)~="string" or type(v)~="string") then return nil,"Invalid personal resource settings." end
                if field=="preview" and (type(k)~="string" or type(v)~="boolean") then return nil,"Invalid personal resource settings." end
            end
        end
    end
    if not check(result.trinkets,{enabled="boolean",vertical="boolean",numbers="boolean",mouseover="boolean",hideEmpty="boolean",size="number",x="number",y="number",locked="boolean",slots="table"}) then return nil,"Invalid trinket menu settings." end
    if result.trinkets and result.trinkets.slots then for _,v in pairs(result.trinkets.slots) do if type(v)~="number" or v<1 or v>19 then return nil,"Invalid trinket menu slots." end end end
    if not check(result.tradeLog,{enabled="boolean",button="boolean"}) then return nil,"Invalid trade log settings." end
    if not check(result.targetAlert,{enabled="boolean",sound="boolean",names="boolean",background="boolean",flash="boolean",color="string",where="string",again="number",size="number",x="number",y="number"}) then return nil,"Invalid targeted alert settings." end
    if not check(result.bags,{countRecipes="boolean",skipBank="boolean",rows="boolean",gold="boolean",view="boolean",counts="boolean",locked="boolean",buttons="boolean",countSplit="boolean",countSelf="boolean",countGuild="boolean",countShift="boolean",countSpacer="boolean",countFullNames="boolean",fullNamesOn="boolean",countStyle="string",countPlace="string",bagX="number",bagY="number",bankX="number",bankY="number",order="string",insert="string",cleanup="string"}) then return nil,"Invalid bag settings." end
    if not check(result.enemies,{kd="boolean",stealth="boolean",fade="boolean",marks="boolean",nearby="boolean",instances="boolean",sound="boolean",flash="boolean",markTooltip="boolean",size="number",nearSize="number",nearTime="number",x="number",y="number",nearX="number",nearY="number",nearDock="string",nearCollapsed="boolean",nearShowEmpty="boolean",nearAlong="number",nearCorner="string",nearRows="number",nearFade="boolean",statsSort="string",shareGuild="boolean",shareFriends="boolean",shared="boolean"}) then return nil,"Invalid enemy alert settings." end
    if not check(result.flightTimer,{enabled="boolean",font="string",size="number",outline="string",color="table",x="number",y="number",bar="boolean",classColor="boolean"}) then return nil,"Invalid flight timer settings." end
    if not check(result.lootRoll,{x="number",y="number",custom="boolean"}) then return nil,"Invalid loot-roll position." end
    if not check(result.leveling,{enabled="boolean",progress="boolean",rested="boolean",perHour="boolean",timeToLevel="boolean",kills="boolean",tooltip="boolean",fontSize="number",x="number",y="number",screenWidth="number",screenHeight="number",layout="string",order="table",background="boolean",backgroundColor="table",backgroundAlpha="number",align="string"}) then return nil,"Invalid leveling settings." end
    if result.leveling and result.leveling.backgroundColor then
        for i=1,3 do local v=result.leveling.backgroundColor[i]; if type(v)~="number" or v<0 or v>1 then return nil,"Invalid leveling background color." end end
    end
    for _,key in ipairs(result.leveling and type(result.leveling.order)=="table" and result.leveling.order or {}) do
        if type(key)~="string" then return nil,"Invalid leveling order." end
    end
    for _,pref in pairs(result.fonts or {}) do
        if type(pref)~="table" or not check(pref,{enabled="boolean",font="string",size="number",outline="string",greyCooldowns="boolean",numberColor="table",path="string",pathFor="string"}) then return nil,"Invalid font settings." end
    end
    for _,pref in pairs(result.fonts or {}) do
        if pref.numberColor then for i=1,3 do local v=pref.numberColor[i]; if type(v)~="number" or v<0 or v>1 then return nil,"Invalid font color." end end end
    end
    for _,pref in pairs(result.customKeybinds or {}) do
        if type(pref)~="table" or not check(pref,{enabled="boolean",up="table",down="table",npcs="boolean",fightDispel="string"}) then return nil,"Invalid bindings." end
        for _,dir in ipairs({"up","down"}) do if not check(pref[dir],{spellID="number",friendly="string",hostile="string"}) then return nil,"Invalid spell." end end
    end
    if not check(result.dispelGlow,{enabled="boolean",player="boolean",target="boolean",focus="boolean",party="boolean",raid="boolean",strength="string",pulse="boolean",colors="table"}) then return nil,"Invalid dispel glow settings." end
    for name,color in pairs(result.dispelGlow and result.dispelGlow.colors or {}) do
        if type(name)~="string" or type(color)~="table" then return nil,"Invalid dispel glow color." end
        for i=1,3 do local v=color[i]; if type(v)~="number" or v<0 or v>1 then return nil,"Invalid dispel glow color." end end
    end
    if result.dispelGlow and result.dispelGlow.strength and not FT.modules.DispelGlow.strengths[result.dispelGlow.strength] then return nil,"Invalid glow strength." end
    for class,layout in pairs(result.actionMacros or {}) do
        if type(class)~="string" or type(layout)~="table" then return nil,"Invalid macro placements." end
        for slot,entry in pairs(layout) do
            if type(slot)~="number" or slot<1 or slot>180 or slot%1~=0 or type(entry)~="table" or type(entry.name)~="string" or #entry.name>16
                or type(entry.body)~="string" or #entry.body>255 or (entry.icon~=nil and type(entry.icon)~="number" and type(entry.icon)~="string") then
                return nil,"Invalid macro placement."
            end
        end
    end
    -- Chat, System and Unit frames hold many small settings: one value that
    -- isn't what it should be is left out (kept at its default) instead of
    -- the whole part being refused.
    if type(result.chat)=="table" then
        local c=result.chat
        local bools={copyColors=true,copySeconds=true,history=true}
        for k,v in pairs(c) do
            if type(k)~="string" then c[k]=nil
            elseif bools[k] then if type(v)~="boolean" then c[k]=nil end
            elseif k=="copyTime" then if v~="off" and v~="hm" and v~="hms" then c[k]=nil end
            elseif v~="show" and v~="hide" and v~="hover" then c[k]=nil end
        end
    end
    local objectiveModes={collapsed=true,open=true,hidden=true}
    local stealthStrengths={light=true,medium=true,strong=true}
    -- Key text nudge (System > Keybind tools): points left/right and up/down.
    local systemNumbers={keyX=true,keyY=true}
    for _,key in ipairs({"unitColors","system"}) do
        local t=result[key]
        if type(t)=="table" then
            for name,v in pairs(t) do
                -- Quest objectives is the one choice (not a switch) stored with the system toggles.
                if key=="system" and name=="objectives" then if not objectiveModes[v] then t[name]=nil end
                elseif key=="system" and name=="stealthStrength" then if not stealthStrengths[v] then t[name]=nil end
                elseif key=="system" and systemNumbers[name] then if type(v)~="number" or v~=v or math.abs(v)>12 then t[name]=nil end
                elseif type(v)~="boolean" then t[name]=nil end
            end
        end
    end
    if not check(result.tooltip,{guildOn160="boolean",guildFactionColor="boolean",guildRank="boolean",guildFactionIcon="boolean",target="boolean",guild="boolean",healthBar="boolean",position="string",order="string",offsetX="number",offsetY="number",x="number",y="number",screenWidth="number",screenHeight="number",name="number",details="number",targetSize="number",targetedBy="boolean",layout="table",factionIcon="string",guildIconPosition="string",faction="string",factionHome="number"}) then return nil,"Invalid tooltip settings." end
    if result.tooltip and result.tooltip.factionIcon and not FT.modules.Tooltip.iconPlaces[result.tooltip.factionIcon] then return nil,"Invalid faction icon place." end
    if result.tooltip and result.tooltip.faction and not FT.modules.Tooltip.factionModes[result.tooltip.faction] then return nil,"Invalid faction setting." end
    for _,entry in ipairs(result.tooltip and result.tooltip.layout or {}) do
        if type(entry)~="table" or type(entry.key)~="string" or not FT.modules.Tooltip.partLabels[entry.key] or (entry.show~=nil and type(entry.show)~="boolean") or (entry.join~=nil and type(entry.join)~="boolean") then return nil,"Invalid tooltip layout." end
    end
    if type(result.system)=="table" and result.system.objectives~=nil and result.system.objectives~="collapsed" and result.system.objectives~="open" and result.system.objectives~="hidden" then result.system.objectives=nil end
    if not check(result.threat,{rate="number",enabled="boolean",show="string",rows="number",collapsed="boolean",x="number",y="number",text="boolean",font="string",size="number",outline="string",background="boolean",backgroundColor="table",backgroundAlpha="number",textX="number",textY="number",width="number",height="number",locked="boolean",grip="string",where="string"}) then return nil,"Invalid threat settings." end
    local cooldowns=nil; if type(result.buffReminder)=="table" then cooldowns=result.buffReminder.cooldowns end
    if cooldowns~=nil then
        if type(cooldowns)~="table" or not check(cooldowns,{enabled="boolean",sound="boolean",tough="boolean",pulls="boolean",defensive="boolean",leveling="boolean",chosen="table",roles="table"}) then return nil,"Invalid cooldown reminders." end
        for k,v in pairs(cooldowns.chosen or {}) do if type(k)~="string" or type(v)~="boolean" then return nil,"Invalid cooldown reminders." end end
        for k,v in pairs(cooldowns.roles or {}) do if type(k)~="string" or (v~="offensive" and v~="defensive" and v~="off") then return nil,"Invalid cooldown reminders." end end
    end
    if not check(result.totems,{range="boolean",opacity="number",colors="table",defaults="number",leftBehind="boolean",leftRange="number"}) then return nil,"Invalid totem settings." end
    if not check(result.smartKey,{enabled="boolean",key="string",confirmed="boolean"}) then return nil,"Invalid smart key settings." end
    if not check(result.fireAlert,{sound="string",channel="string"}) then return nil,"Invalid standing-in-fire settings." end
    if not check(result.rareAlert,{enabled="boolean",sound="boolean",soundKey="string",duration="number",size="number",glow="table",x="number",y="number"}) then return nil,"Invalid rare alert settings." end
    if not check(result.buffReminder,{noticeLayout="string",enabled="boolean",combatAll="boolean",selected="table",mainEnchant="string",offEnchant="string",mainPoison="boolean",offPoison="boolean",manualSpec="table",rankMarker="boolean",ignoredRanks="table",selfWhere="table",groupWhere="table",chosenSpec="table",hideAfter="number",styles="table",food="boolean",foodWhen="string",foodStat="boolean",camp="boolean",talents="boolean",attractor="boolean",campRefresh="number",reagents="boolean",reagentLow="table",reagentLowPrev="table",clickQuiet="number",powerReady="boolean",combat="table"}) then return nil,"Invalid buff reminders." end
    for name,on in pairs(result.buffReminder and result.buffReminder.combat or {}) do
        if type(name)~="string" or #name>80 or on~=true then return nil,"Invalid combat reminder." end
    end
    for key,n in pairs(result.buffReminder and type(result.buffReminder.reagentLow)=="table" and result.buffReminder.reagentLow or {}) do
        if (type(key)~="number" and type(key)~="string") or type(n)~="number" then result.buffReminder.reagentLow[key]=nil end
    end
    if result.buffReminder and result.buffReminder.foodWhen~=nil and result.buffReminder.foodWhen~="leveling" and result.buffReminder.foodWhen~="always" then return nil,"Invalid food reminder." end
    -- Per-buff notice looks: a table per buff name; each value is checked again when it is used.
    for name,style in pairs(result.buffReminder and result.buffReminder.styles or {}) do
        if type(name)~="string" or #name>60 or type(style)~="table" or type(style.mode)~="string" then return nil,"Invalid buff notice look." end
        if (style.text~=nil and (type(style.text)~="string" or #style.text>80)) or (style.font~=nil and type(style.font)~="string") then return nil,"Invalid buff notice look." end
    end
    for _,field in ipairs({"chosenSpec","manualSpec"}) do
        for class,tree in pairs(result.buffReminder and result.buffReminder[field] or {}) do
            if type(class)~="string" or type(tree)~="string" then return nil,"Invalid talent tree choice." end
        end
    end
    for _,field in ipairs({"selfWhere","groupWhere"}) do
        for key,on in pairs(result.buffReminder and result.buffReminder[field] or {}) do
            if type(key)~="string" or type(on)~="boolean" then return nil,"Invalid reminder places." end
        end
    end
    for name,on in pairs(result.buffReminder and type(result.buffReminder.ignoredRanks)=="table" and result.buffReminder.ignoredRanks or {}) do
        if type(name)~="string" or on~=true then return nil,"Invalid rank exception." end
    end
    for name,on in pairs(result.buffReminder and result.buffReminder.selected or {}) do
        if type(name)~="string" or type(on)~="boolean" then return nil,"Invalid buff choice." end
    end
    if result.tooltip then
        local p=result.tooltip.position
        if p and p~="Default" and p~="Top left" and p~="Top right" and p~="Bottom left" and p~="Bottom right" then return nil,"Invalid tooltip position." end
        local order=result.tooltip.order
        if order and order~="NLT" and order~="NTL" and order~="LNT" and order~="LTN" and order~="TNL" and order~="TLN" then return nil,"Invalid tooltip row order." end
    end
    if result.iconStyles then
        local function skin(pref)
            if type(pref)~="table" or not check(pref,{preset="string",opacity="number",shadow="boolean",shadowSize="number",shadowStrength="number",thickness="number",borderOpacity="number",slotOpacity="number",slotColor="table",hideSlotArt="boolean",darkParchment="boolean",round="string",barStyle="string",rares="boolean",elites="boolean",color="table",borderColor="table"}) then return false end
            for _,field in ipairs({"color","borderColor"}) do
                if pref[field] then for i=1,3 do if type(pref[field][i])~="number" or pref[field][i]<0 or pref[field][i]>1 then return false end end end
            end
            return true
        end
        local root=result.iconStyles
        if not skin(root) or not check(root,{actions="boolean",buffs="boolean",stances="boolean",areas="table",minimap="boolean",micro="boolean",bags="boolean",player="boolean",target="boolean",tot="boolean",focus="boolean",focustarget="boolean",xp="boolean",pet="boolean",party="boolean",raid="boolean",personal="boolean",castbar="boolean",swing="boolean",tooltip="boolean",dialogs="boolean",gameWindows="boolean",calendar="boolean",trinkets="boolean",nearby="boolean",enemyAlert="boolean",bgTimer="boolean",skinSeparate="table"}) then return nil,"Invalid skin settings." end
        for key,pref in pairs(root.areas or {}) do if type(key)~="string" or not skin(pref) then return nil,"Invalid skin area." end end
        for key,on in pairs(root.skinSeparate or {}) do if type(key)~="string" or type(on)~="boolean" then return nil,"Invalid skin settings." end end
    end
    for _,file in pairs(result.customFonts or {}) do if type(file)~="string" or #file>150 or file:find("[/\\]") then return nil,"Invalid font filename." end end
    if result.macroScope and result.macroScope~="account" and result.macroScope~="character" then return nil,"Invalid macro destination." end
    return result
end
