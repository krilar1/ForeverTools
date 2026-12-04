local _, FT = ...
local Skins = { records = {}, iconOwners = {} }
local presets = {
    {value="dark", label="Dark mode", color={0,0,0}, border={0,0,0}, transparency=100, shadow=true},
    {value="soft", label="Soft shadow", color={0.04,0.04,0.05}, border={0.26,0.21,0.17}, transparency=66, shadow=true},
    {value="charcoal", label="Charcoal", color={0.10,0.10,0.12}, border={0.32,0.30,0.28}, transparency=52, shadow=false},
    {value="purple", label="Purple dusk", color={0.13,0.07,0.20}, border={0.46,0.31,0.66}, transparency=60, shadow=true},
    {value="class", label="Class colors"},
    {value="silver", label="Silver", color={.12,.12,.12}, border={.8,.8,.8}, transparency=85, shadow=false},
    {value="warm", label="Warm bronze", color={.12,.06,.02}, border={.65,.4,.18}, transparency=85, shadow=false},
    {value="custom", label="Custom"},
}
Skins.presets=presets
local bars={"ActionButton","MultiBarBottomLeftButton","MultiBarBottomRightButton","MultiBarLeftButton","MultiBarRightButton","MultiBar5Button","MultiBar6Button","MultiBar7Button","PetActionButton"}
function Skins:Settings()
    if type(FT.db.iconStyles)~="table" then FT.db.iconStyles={} end
    local s=FT.db.iconStyles
    -- Painting asks for settings thousands of times; check the saved table
    -- fully only once (and again when a profile swaps it for another one).
    if self.checkedRoot==s then return s end
    self.checkedRoot=s; self.checkedAreas={}
    -- Every skin area starts off; players opt in per area (or via first-run setup).
    if type(s.actions)~="boolean" then s.actions=false end
    -- The bank's own switch (Skins > Bank). Before, it was "Also the bank"
    -- inside Bag menu; that choice carries over.
    if type(s.bank)~="boolean" then
        local old=type(s.areas)=="table" and type(s.areas.bagWindows)=="table" and s.areas.bagWindows.bank==true
        s.bank=(old and s.bagWindows==true) and true or false
    end
    for _,key in ipairs({"minimap","bags","bagWindows","micro","xp","player","target","tot","focus","focustarget","pet","party","raid","personal","castbar","swing","tooltip","dialogs","gameWindows","calendar","trinkets","nearby","enemyAlert","bgTimer","notices","meters","ftBars"}) do
        if type(s[key])~="boolean" then s[key]=false end
    end
    if type(s.stances)~="boolean" then s.stances=false end
    if type(s.buffs)~="boolean" then s.buffs=false end
    if type(s.shadow)~="boolean" then s.shadow=true end
    s.opacity=type(s.opacity)=="number" and math.max(0,math.min(.9,s.opacity)) or 0
    if type(s.color)~="table" then s.color={0,0,0} end
    for i=1,3 do s.color[i]=type(s.color[i])=="number" and math.max(0,math.min(1,s.color[i])) or 0 end
    if type(s.borderColor)~="table" then s.borderColor={0,0,0} end
    for i=1,3 do s.borderColor[i]=type(s.borderColor[i])=="number" and math.max(0,math.min(1,s.borderColor[i])) or 0 end
    if not s.preset then s.preset="dark" end
    if s.preset == "class" then
        local _, class = UnitClass("player")
        local c = (RAID_CLASS_COLORS or {})[class]
        if c then s.borderColor={c.r,c.g,c.b}; s.color={c.r,c.g,c.b} end
    end
    return s
end
function Skins:Area(key)
    local root=self:Settings(); root.areas=type(root.areas)=="table" and root.areas or {}
    local s=root.areas[key]
    -- Already checked this area's table: only the on/off switches can differ.
    if s~=nil and self.checkedAreas[key]==s then
        if s.preset=="class" then local _,class=UnitClass("player"); local c=(RAID_CLASS_COLORS or {})[class]; if c then s.borderColor[1],s.borderColor[2],s.borderColor[3]=c.r,c.g,c.b; s.color[1],s.color[2],s.color[3]=c.r,c.g,c.b end end
        if key=="bags" then s.hideArt=false end
        s[key]=root[key]==true; s.buffs=root.buffs==true
        return s
    end
    if type(s)~="table" then
        s={preset=root.preset,opacity=root.opacity,shadow=root.shadow,color={unpack(root.color)},borderColor={unpack(root.borderColor)},thickness=1,borderOpacity=1,rares=true,elites=true,hideSecondary=key=="micro"}
        if key=="bags" or key=="bagWindows" or key=="dialogs" or key=="gameWindows" or key=="calendar" or key=="nearby" or key=="enemyAlert" or key=="bgTimer" or key=="notices" or key=="meters" or key=="ftBars" then s.opacity=1 end
        if key=="trinkets" then s.thickness=2; s.opacity=1 end
        if key=="gryphons" then s.preset="soft";s.color={.04,.04,.05};s.borderColor={.26,.21,.17};s.opacity=.34 end
        root.areas[key]=s
    end
    if (key=="bags" or key=="bagWindows") and not s.solidBagDefaults then
        if s.preset=="dark" and s.opacity==0 then s.opacity=1 end
        s.solidBagDefaults=true
    end
    -- 1.2.0: rare and elite dragons darken with the frame by default (the
    -- bright dragon on a dark frame looked out of place). Once for saves.
    if not s.darkDragons120 then s.rares=true; s.elites=true; s.darkDragons120=true end
    if key=="bags" then s.hideArt=false elseif s.hideArt==nil then s.hideArt=false end
    if key=="dialogs" and type(s.darkParchment)~="boolean" then s.darkParchment=false end
    if key=="bags" and s.barStyle~="game" and s.barStyle~="action" then s.barStyle="game" end
    -- Bag menu: window art and empty-slot art can be hidden separately.
    -- Older saves had one switch for both; start from that.
    if key=="bagWindows" and type(s.hideSlotArt)~="boolean" then s.hideSlotArt=s.hideArt==true end
    s.color=type(s.color)=="table" and s.color or {0,0,0}; s.borderColor=type(s.borderColor)=="table" and s.borderColor or {0,0,0}
    if key=="micro" and s.hideSecondary==nil and s.preset=="dark" then s.hideSecondary=true end
    if key=="buffs" and not s.buffBorderThreeMigration then
        if s.preset=="dark" and (tonumber(s.thickness) or 1)<=2 then s.thickness=3 end
        s.buffBorderThreeMigration=true
    end
    -- Buff borders are now drawn in real screen pixels (1 px is one pixel).
    -- The old frame art looked about three times thicker, so 3 becomes 1.
    if key=="buffs" and not s.buffPixelBorders then
        if (tonumber(s.thickness) or 1)>=3 then s.thickness=1 end
        s.buffPixelBorders=true
    end
    -- Shadow: how far it reaches (screen pixels) and how dark it is.
    s.shadowSize=math.max(1,math.min(8,math.floor(tonumber(s.shadowSize) or 3)))
    s.shadowStrength=math.max(.1,math.min(1,tonumber(s.shadowStrength) or .6))
    s.slotOpacity=math.max(0,math.min(1,tonumber(s.slotOpacity) or .35))
    if type(s.slotColor)~="table" then s.slotColor={.6,.63,.68} end
    for i=1,3 do s.slotColor[i]=type(s.slotColor[i])=="number" and math.max(0,math.min(1,s.slotColor[i])) or .6 end
    s.opacity=tonumber(s.opacity) or 0; s.thickness=math.max(1,math.min(4,tonumber(s.thickness) or 1)); s.borderOpacity=math.max(0,math.min(1,tonumber(s.borderOpacity) or 1))
    if s.preset=="class" then local _,class=UnitClass("player"); local c=(RAID_CLASS_COLORS or {})[class]; if c then s.borderColor={c.r,c.g,c.b}; s.color={c.r,c.g,c.b} end end
    s[key]=root[key]==true; s.buffs=root.buffs==true
    self.checkedAreas[key]=s
    return s
end
local function textureFrom(candidate, depth)
    if not candidate then return end
    if type(candidate.GetTexture) == "function" then return candidate end
    if (depth or 0) <= 0 then return end
    return textureFrom(candidate.icon, (depth or 0) - 1)
        or textureFrom(candidate.Icon, (depth or 0) - 1)
        or textureFrom(candidate.Texture, (depth or 0) - 1)
end
local function iconOf(button)
    if not button then return end
    local name=button.GetName and button:GetName()
    return textureFrom(button.icon, 2) or textureFrom(button.Icon, 2)
        or textureFrom(name and _G[name.."Icon"], 2)
        or textureFrom(name and _G[name.."IconTexture"], 2)
end
function Skins:Track(button,kind)
    local icon=iconOf(button); if not icon then return end
    if self.iconOwners[icon] and self.iconOwners[icon] ~= button then return end
    self.iconOwners[icon] = button
    local rec=self.records[button]
    if not rec then
        rec={button=button,kind=kind,icon=icon}
        -- This is behind Blizzard's artwork. It never hides, crops, or replaces
        -- normal borders, icons, cooldowns, checked states, labels or debuff borders.
        rec.fill=button:CreateTexture(nil,"BACKGROUND",nil,-7)
        -- Anchor aura overlays to the icon only: timer/count text beneath stays clear.
        rec.fill:SetPoint("TOPLEFT",icon,"TOPLEFT"); rec.fill:SetPoint("BOTTOMRIGHT",icon,"BOTTOMRIGHT")
        rec.fill:SetTexture("Interface\\AddOns\\"..FT.name.."\\Media\\Rounded.tga")
        -- A soft shadow: a few rounded layers, each a little bigger and
        -- lighter, so it fades out instead of ending in a hard edge.
        rec.shadows={}
        for i=1,5 do
            local t=button:CreateTexture(nil,"BACKGROUND",nil,-8)
            t:SetTexture("Interface\\AddOns\\"..FT.name.."\\Media\\Rounded.tga"); t:Hide()
            rec.shadows[i]=t
        end
        -- Some bar buttons (e.g. Forever's totem buttons) are unnamed frames.
        local buttonName = button.GetName and button:GetName()
        rec.border = (kind == "actions" or kind=="stances") and ((button.GetNormalTexture and button:GetNormalTexture()) or button.normalTexture or (buttonName and _G[buttonName .. "NormalTexture"])) or nil
        if kind == "buffs" then
            rec.nativeBorders={}
            local name=button.GetName and button:GetName()
            local function border(texture,semantic)
                if not texture or not texture.GetVertexColor or rec.nativeBorders[texture] then return end
                rec.nativeBorders[texture]={alpha=texture:GetAlpha(),semantic=semantic}
                if hooksecurefunc then
                    hooksecurefunc(texture,"SetVertexColor",function() if not self.paintingAura then self:Paint(rec) end end)
                    hooksecurefunc(texture,"SetAlpha",function(_,alpha)
                        if self.paintingAura then return end
                        rec.nativeBorders[texture].alpha=alpha; self:Paint(rec)
                    end)
                end
            end
            -- Weapon enchants take the area's border color (black in dark mode);
            -- only debuff-type borders keep their semantic color.
            border(button.DebuffBorder); border(button.Border); border(button.border); border(button.TempEnchantBorder)
            border(name and _G[name.."Border"])
            if button.Icon and button.Icon~=icon then border(button.Icon.Border); border(button.Icon.DebuffBorder); border(button.Icon.TempEnchantBorder) end
            -- The border: four thin strips along the icon's edges, sized in
            -- real screen pixels, rounded at the corners by the icon's mask.
            rec.auraEdges={}
            for i=1,4 do
                local edge=button:CreateTexture(nil,"OVERLAY",nil,1)
                edge:SetTexture("Interface\\Buttons\\WHITE8x8"); rec.auraEdges[i]=edge
            end
            local e=rec.auraEdges
            e[1]:SetPoint("TOPLEFT",icon,"TOPLEFT"); e[1]:SetPoint("TOPRIGHT",icon,"TOPRIGHT")
            e[2]:SetPoint("BOTTOMLEFT",icon,"BOTTOMLEFT"); e[2]:SetPoint("BOTTOMRIGHT",icon,"BOTTOMRIGHT")
            e[3]:SetPoint("TOPLEFT",icon,"TOPLEFT"); e[3]:SetPoint("BOTTOMLEFT",icon,"BOTTOMLEFT")
            e[4]:SetPoint("TOPRIGHT",icon,"TOPRIGHT"); e[4]:SetPoint("BOTTOMRIGHT",icon,"BOTTOMRIGHT")
            rec.auraCorners={}
            -- The icon's own rounded corners (the same softly rounded shape as
            -- every ForeverTools icon), exactly the icon's size so it never
            -- shrinks the picture.
            if button.CreateMaskTexture and icon.AddMaskTexture and icon.RemoveMaskTexture then
                rec.auraMask=button:CreateMaskTexture()
                rec.auraMask:SetTexture("Interface\\AddOns\\"..FT.name.."\\Media\\Rounded.tga","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
                rec.auraMask:SetAllPoints(icon)
                for _,edge in ipairs(rec.auraEdges) do edge:AddMaskTexture(rec.auraMask) end
            end
            button:HookScript("OnShow",function() self:Paint(rec) end)
            -- Aura buttons are pooled: Blizzard reassigns a button between buffs,
            -- debuffs and weapon enchants and toggles the borders with Show/Hide.
            -- Repaint on every reassignment so a former enchant keeps no purple rim.
            if type(button.Update)=="function" and hooksecurefunc then
                hooksecurefunc(button,"Update",function() self:Paint(rec) end)
            end
            for texture in pairs(rec.nativeBorders) do
                if hooksecurefunc then
                    hooksecurefunc(texture,"Show",function() if not self.paintingAura then self:Paint(rec) end end)
                    hooksecurefunc(texture,"Hide",function() if not self.paintingAura then self:Paint(rec) end end)
                end
            end
        end
        self.records[button]=rec
    end
    self:Paint(rec)
end
-- One real screen pixel, in the button's own units.
local function onePixel(frame)
    local factor=PixelUtil and PixelUtil.GetPixelToUIUnitFactor and PixelUtil.GetPixelToUIUnitFactor()
    if type(factor)~="number" or factor<=0 then
        local _,h=GetPhysicalScreenSize and GetPhysicalScreenSize()
        factor=(type(h)=="number" and h>0) and 768/h or 1
    end
    local scale=frame and frame.GetEffectiveScale and frame:GetEffectiveScale()
    if type(scale)~="number" or scale<=0 or (issecretvalue and issecretvalue(scale)) then scale=1 end
    return factor/scale
end
Skins.OnePixel=onePixel
function Skins:PaintShadow(rec,s,on)
    local layers=rec.shadows; if not layers then return end
    if not on then for _,t in ipairs(layers) do t:Hide() end; rec.shadowKey=nil; return end
    local px=onePixel(rec.button); local n=#layers
    local key=s.shadowSize.."/"..px
    for i,t in ipairs(layers) do
        if rec.shadowKey~=key then
            local out=s.shadowSize*px*i/n
            t:ClearAllPoints(); t:SetPoint("TOPLEFT",rec.icon,"TOPLEFT",-out,out); t:SetPoint("BOTTOMRIGHT",rec.icon,"BOTTOMRIGHT",out,-out)
        end
        -- Inner layers overlap (dark near the icon), the outer ones fade out.
        t:SetVertexColor(0,0,0,s.shadowStrength*1.4/n*(1-(i-1)/n)); t:Show()
    end
    rec.shadowKey=key
end
function Skins:Paint(rec)
    local s=self:Area(rec.kind)
    -- Aura icon textures can be secret values in combat; never read them here.
    -- hasValidInfo is Blizzard's own non-secret flag for a filled aura button.
    local active = rec.kind ~= "buffs" or (rec.button:IsShown() and rec.icon:IsShown() and rec.button.hasValidInfo ~= false) and true or false
    local r,g,b=unpack(s.borderColor)
    self.paintingAura=true
    for texture,original in pairs(rec.nativeBorders or {}) do
        if texture:IsShown() and original.alpha>0 then
            local cr,cg,cb=texture:GetVertexColor()
            if original.semantic then cr,cg,cb=unpack(original.semantic) end
            local readable=not issecretvalue or not (issecretvalue(cr) or issecretvalue(cg) or issecretvalue(cb))
            -- Preserve semantic colored borders (magic, poison, enchants etc.).
            if readable and type(cr)=="number" and math.max(cr,cg,cb)-math.min(cr,cg,cb)>.08 then r,g,b=cr,cg,cb end
        end
        texture:SetAlpha(s.buffs and active and 0 or original.alpha)
    end
    self.paintingAura=false
    if rec.auraMask then
        local enabled=s[rec.kind] and active
        if enabled and not rec.maskAttached then rec.icon:AddMaskTexture(rec.auraMask);rec.maskAttached=true
        elseif not enabled and rec.maskAttached then rec.icon:RemoveMaskTexture(rec.auraMask);rec.maskAttached=false end
    end
    for _,corner in ipairs(rec.auraCorners or {}) do
        corner:SetVertexColor(r,g,b,s.borderOpacity);corner:SetShown(s[rec.kind] and active and not rec.auraFrame)
    end
    if rec.auraFrame then
        rec.auraFrame:SetShown(s[rec.kind] and active and true or false)
        if s[rec.kind] and active then
            -- Thickness grows the frame outward, like a thicker rim. Anchored to
            -- the icon's edges, never measured: sizes can be secret in combat.
            local extra=s.thickness-1
            if rec.auraFrameExtra~=extra then
                rec.auraFrameExtra=extra
                rec.auraFrame:ClearAllPoints()
                -- At 1 px the frame sits right on the icon's edge (like action
                -- buttons); each step adds 1 px outward. (It used to start 2 px
                -- outside the icon, which left a dark ring at larger sizes.)
                rec.auraFrame:SetPoint("TOPLEFT",rec.icon,"TOPLEFT",-extra,extra)
                rec.auraFrame:SetPoint("BOTTOMRIGHT",rec.icon,"BOTTOMRIGHT",extra,-extra)
            end
            rec.auraFrame:SetVertexColor(r,g,b,1); rec.auraFrame:SetAlpha(s.borderOpacity)
        end
    end
    if not s[rec.kind] or not active then
        rec.fill:Hide(); self:PaintShadow(rec,s,false)
        for _,edge in ipairs(rec.auraEdges or {}) do edge:Hide() end
        if rec.customBorder then rec.customBorder:Hide() end
        if rec.border and rec.border.SetVertexColor then rec.border:SetVertexColor(1,1,1,1); rec.border:SetAlpha(rec.borderAlpha or 1) end
        return
    end
    local px=rec.auraEdges and onePixel(rec.button)
    for i,edge in ipairs(rec.auraEdges or {}) do
        local width=s.thickness*px
        if i<=2 then edge:SetHeight(width)
        else
            -- Side strips stop where the top and bottom ones start, so the
            -- corners aren't drawn twice (darker when see-through).
            if rec.edgeWidth~=width then
                local point=i==3 and "LEFT" or "RIGHT"
                edge:ClearAllPoints(); edge:SetPoint("TOP"..point,rec.icon,"TOP"..point,0,-width); edge:SetPoint("BOTTOM"..point,rec.icon,"BOTTOM"..point,0,width)
            end
            edge:SetWidth(width)
        end
        edge:SetVertexColor(r,g,b,s.borderOpacity); edge:SetShown(not rec.auraFrame and s.borderOpacity>0)
    end
    if px then rec.edgeWidth=s.thickness*px end
    rec.fill:SetVertexColor(s.color[1],s.color[2],s.color[3],s.opacity); rec.fill:Show()
    self:PaintShadow(rec,s,s.shadow)
    -- Tint Blizzard's existing action-button border itself. No second outline is
    -- layered over the button, so the original corner art and spacing remain.
    if rec.border and rec.border.SetVertexColor then
        rec.borderAlpha=rec.borderAlpha or rec.border:GetAlpha()
        if s.thickness>1 then
            if not rec.customBorder then
                rec.customBorder=CreateFrame("Frame",nil,rec.button,"BackdropTemplate")
                rec.customBorder:SetPoint("TOPLEFT",rec.icon,"TOPLEFT",-1,1); rec.customBorder:SetPoint("BOTTOMRIGHT",rec.icon,"BOTTOMRIGHT",1,-1)
                rec.customBorder:SetFrameLevel(rec.button:GetFrameLevel()+1)
            end
            if rec.customBorder.SetBackdrop then
                rec.customBorder:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=s.thickness*3})
                rec.customBorder:SetBackdropBorderColor(r,g,b,s.borderOpacity)
                rec.border:SetAlpha(0); rec.customBorder:Show()
            end
        else
            if rec.customBorder then rec.customBorder:Hide() end
            rec.border:SetAlpha(rec.borderAlpha*s.borderOpacity)
            rec.border:SetVertexColor(r,g,b,1)
        end
    end
end
function Skins:ScanBuffs(container,depth)
    if not container then return end
    if iconOf(container) then self:Track(container,"buffs") end
    if depth>0 and container.GetChildren then for _,child in ipairs({container:GetChildren()}) do self:ScanBuffs(child,depth-1) end end
end
function Skins:ScanBar(container,depth)
    if not container then return end
    if iconOf(container) then self:Track(container,"stances") end
    if depth>0 and container.GetChildren then for _,child in ipairs({container:GetChildren()}) do self:ScanBar(child,depth-1) end end
end
function Skins:Apply()
    if not FT.dbReady then return end
    if FT:LooksWait() then self.deferred="all"; self:Refresh(); return end
    self.deferred=false; self.deferredParts=nil; local s=self:Settings()
    if s.actions then
        for _,prefix in ipairs(bars) do for i=1,12 do self:Track(_G[prefix..i],"actions") end end
        -- The spell binds role bar looks like your action bars.
        local roleBar=_G.ForeverToolsRoleBar
        if roleBar and roleBar.buttons then for _,b in ipairs(roleBar.buttons) do self:Track(b,"actions") end end
    end
    -- The trinket menu has its own part (Skins > PvP).
    if s.trinkets then
        local trinkets=_G.ForeverToolsTrinkets
        if trinkets and trinkets.buttons then for _,b in ipairs(trinkets.buttons) do self:Track(b,"trinkets") end end
    end
    if FT.modules.SpellBinds then FT.modules.SpellBinds:PaintRim() end
    if s.stances then
        for _,prefix in ipairs({"StanceButton","PossessButton","TotemFrameTotem","MultiCastActionButton","MultiCastSlotButton"}) do
            for i=1,12 do self:Track(_G[prefix..i],"stances") end
        end
        -- The totem bar's Call of the elements and Totemic recall buttons.
        for _,name in ipairs({"MultiCastSummonSpellButton","MultiCastRecallSpellButton","MultiCastFlyoutButton"}) do self:Track(_G[name],"stances") end
        for _,name in ipairs({"StanceBar","StanceBarFrame","PossessBarFrame","TotemFrame","MultiCastActionBarFrame"}) do self:ScanBar(_G[name],2) end
    end
    if s.buffs then
        for i=1,40 do self:Track(_G["BuffButton"..i],"buffs"); self:Track(_G["DebuffButton"..i],"buffs") end
        for i=1,3 do self:Track(_G["TempEnchant"..i],"buffs") end
        self:ScanBuffs(BuffFrame,2); self:ScanBuffs(DebuffFrame,2)
    end
    for _,rec in pairs(self.records) do self:Paint(rec) end
    self:Refresh()
end
-- Your auras changed: only the buff and debuff icons can be new, so look at
-- those alone (at most four times a second, never in combat).
function Skins:ApplyBuffs() self:ApplyPart("buffs") end
-- One kind of icon only (buffs, action buttons or stance/totem buttons),
-- for events that can only change that kind.
function Skins:ApplyPart(kind)
    if not FT.dbReady or FT:LooksWait() then return end
    local s=self:Settings()
    if not s[kind] then return end
    if kind=="buffs" then
        for i=1,40 do self:Track(_G["BuffButton"..i],"buffs"); self:Track(_G["DebuffButton"..i],"buffs") end
        for i=1,3 do self:Track(_G["TempEnchant"..i],"buffs") end
        self:ScanBuffs(BuffFrame,2); self:ScanBuffs(DebuffFrame,2)
    elseif kind=="actions" then
        for _,prefix in ipairs(bars) do for i=1,12 do self:Track(_G[prefix..i],"actions") end end
        if FT.modules.SpellBinds then FT.modules.SpellBinds:PaintRim() end
    elseif kind=="stances" then
        for _,prefix in ipairs({"StanceButton","PossessButton","TotemFrameTotem","MultiCastActionButton","MultiCastSlotButton"}) do
            for i=1,12 do self:Track(_G[prefix..i],"stances") end
        end
        -- The totem bar's Call of the elements and Totemic recall buttons.
        for _,name in ipairs({"MultiCastSummonSpellButton","MultiCastRecallSpellButton","MultiCastFlyoutButton"}) do self:Track(_G[name],"stances") end
        for _,name in ipairs({"StanceBar","StanceBarFrame","PossessBarFrame","TotemFrame","MultiCastActionBarFrame"}) do self:ScanBar(_G[name],2) end
        if self.ApplyTotemArtwork then self:ApplyTotemArtwork() end
    end
    for _,rec in pairs(self.records) do if rec.kind==kind then self:Paint(rec) end end
end
function Skins:Queue()
    if self.queued then return end
    self.queued=true; C_Timer.After(0,function() self.queued=false; self:Apply() end)
end
FT:RegisterModule("IconStyles",Skins)
local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ADDON_LOADED","PLAYER_REGEN_ENABLED","ACTIONBAR_SLOT_CHANGED","UPDATE_SHAPESHIFT_FORMS","PLAYER_TOTEM_UPDATE"}) do events:RegisterEvent(event) end
-- Only your own buffs are skinned: listen to your auras, not every unit's.
if events.RegisterUnitEvent then events:RegisterUnitEvent("UNIT_AURA","player") else events:RegisterEvent("UNIT_AURA") end
events:SetScript("OnEvent",function(_,event,unit)
    if not FT.dbReady then return end
    if event=="UNIT_AURA" then
        if unit=="player" and not FT:LooksWait() then FT:Coalesce("skinBuffs",function() Skins:ApplyPart("buffs") end,.25) end
        return
    end
    -- Events that only touch one kind of icon redo just that kind.
    local part=(event=="ACTIONBAR_SLOT_CHANGED" and "actions") or ((event=="PLAYER_TOTEM_UPDATE" or event=="UPDATE_SHAPESHIFT_FORMS") and "stances")
    if part then
        -- In a fight only this kind is remembered (an action or stance change
        -- used to redo every skin when the fight ended).
        if FT:LooksWait() then
            if Skins.deferred~="all" then Skins.deferred="parts"; Skins.deferredParts=Skins.deferredParts or {}; Skins.deferredParts[part]=true end
        else FT:Coalesce("skinPart"..part,function() Skins:ApplyPart(part) end,.1) end
        return
    end
    if event=="PLAYER_REGEN_ENABLED" then
        local what=Skins.deferred
        if not what then return end
        if what=="parts" then
            local parts=Skins.deferredParts or {}
            Skins.deferred=false; Skins.deferredParts=nil
            for p in pairs(parts) do FT:AfterCombat("skinPart"..p,function() Skins:ApplyPart(p) end) end
        else FT:AfterCombat("skins",function() Skins:Apply() end) end
        return
    end
    Skins:Queue()
end)
