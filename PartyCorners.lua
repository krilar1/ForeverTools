local _,FT=...
-- Rounded party and raid frames (Skins > Party / Raid frames > Round
-- corners, off): the raid-style party frames and the raid frames get soft
-- corners, like the skinned buff icons. Party and raid each have their own
-- switch and look.
-- With the Party frames skin on they also get its look: a border in its
-- border color, a soft shadow and a background darkened in its color.
-- Each corner is cut by a small mask, so the corners stay the same size on
-- any frame size. Only the frames' own textures are masked; nothing secure
-- is changed. Masks are added out of combat (they stay on in a fight).
local P={done={}}
local MEDIA="Interface\\AddOns\\"..(FT.name or "ForeverTools").."\\Media\\"
-- Corner sizes: like the action buttons (their corners are small).
local SIZES={small=3,medium=5,large=8}
P.SIZES=SIZES
local function S() return FT.modules.IconStyles end
function P:Size(key)
    key=key or "party"
    local skins=S(); if not (skins and FT.dbReady) then return nil end
    if skins:Settings()[key]~=true then return nil end
    return SIZES[skins:Area(key).round]
end
-- The skin's look (Skins > Party frames on): border, shadow and a darker
-- background, like the skinned buff icons. nil: the game's look.
function P:Look(key)
    key=key or "party"
    local skins=S(); if not (skins and FT.dbReady) then return nil end
    if skins:Settings()[key]~=true then return nil end
    return skins:Area(key)
end
-- Either part on (party or raid).
function P:AnyOn() return (self:Size("party") or self:Look("party") or self:Size("raid") or self:Look("raid")) and true or false end
local function forbidden(f) return f and f.IsForbidden and f:IsForbidden() end
-- The four corner masks on `owner`, placed on the corners of `frame`.
local function masks(owner,frame,size)
    local set=rawget(owner,"ftCorners")
    if not set then
        if not owner.CreateMaskTexture then return nil end
        set={}
        for _,c in ipairs({{"TL","TOPLEFT"},{"TR","TOPRIGHT"},{"BL","BOTTOMLEFT"},{"BR","BOTTOMRIGHT"}}) do
            local m=owner:CreateMaskTexture()
            -- CLAMP: past its own square the mask's edge (fully shown) carries
            -- on, so each mask only cuts its own corner.
            m:SetTexture(MEDIA.."Corner"..c[1]..".tga","CLAMP","CLAMP")
            m.ftPoint=c[2]
            set[#set+1]=m
        end
        owner.ftCorners=set
    end
    for _,m in ipairs(set) do m:ClearAllPoints(); m:SetPoint(m.ftPoint,frame,m.ftPoint,0,0); m:SetSize(size,size) end
    return set
end
local function textures(frame)
    local list={}
    local function add(t) if t and t.AddMaskTexture and t.GetObjectType and t:GetObjectType()=="Texture" then list[#list+1]=t end end
    local hb,pb=frame.healthBar,frame.powerBar
    add(frame.background); add(frame.aggroHighlight); add(frame.selectionHighlight)
    for _,k in ipairs({"horizTopBorder","horizBottomBorder","vertLeftBorder","vertRightBorder","horizDivider","myHealPrediction","otherHealPrediction","totalAbsorb","totalAbsorbOverlay","myHealAbsorb","overAbsorbGlow","overHealAbsorbGlow"}) do add(frame[k]) end
    if hb then add(hb.GetStatusBarTexture and hb:GetStatusBarTexture()); add(hb.background) end
    if pb then add(pb.GetStatusBarTexture and pb:GetStatusBarTexture()); add(pb.background) end
    return list
end
-- Round one frame (size) or take the rounding off (nil).
function P:Frame(frame,size)
    if not frame or forbidden(frame) then return end
    local key=self.done[frame]
    if key==size and not frame.ftCornerDirty then return end
    if InCombatLockdown() then self.later=true; return end
    for _,t in ipairs(frame.ftCornerTextures or {}) do
        local set=t.ftCornerSet
        if set then for _,m in ipairs(set) do pcall(t.RemoveMaskTexture,t,m) end; t.ftCornerSet=nil end
    end
    frame.ftCornerTextures=nil; frame.ftCornerDirty=nil
    self.done[frame]=size
    if not size then return end
    local list=textures(frame)
    for _,t in ipairs(list) do
        local owner=t:GetParent()
        local set=owner and masks(owner,frame,size)
        if set then for _,m in ipairs(set) do pcall(t.AddMaskTexture,t,m) end; t.ftCornerSet=set end
    end
    frame.ftCornerTextures=list
end
-- Border and shadow: plain textures in frames just behind the party frame
-- (a level below it), a little bigger than it, with the same rounded corners.
local function backing(frame,out,level)
    local b=CreateFrame("Frame",nil,frame)
    b:SetFrameLevel(math.max(0,(frame:GetFrameLevel() or 1)-level))
    b.tex=b:CreateTexture(nil,"BACKGROUND"); b.tex:SetAllPoints(); b.tex:SetColorTexture(1,1,1,1)
    b.out=out
    return b
end
local function place(b,frame,out,radius)
    b:ClearAllPoints(); b:SetPoint("TOPLEFT",frame,"TOPLEFT",-out,out); b:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",out,-out)
    local set=rawget(b.tex,"ftCornerSet")
    if radius and radius>0 then
        set=masks(b,b,radius+out)
        if not rawget(b.tex,"ftCornerSet") then for _,m in ipairs(set) do pcall(b.tex.AddMaskTexture,b.tex,m) end; b.tex.ftCornerSet=set end
    elseif set then
        for _,m in ipairs(set) do pcall(b.tex.RemoveMaskTexture,b.tex,m) end; b.tex.ftCornerSet=nil
    end
end
local BORDERS={"horizTopBorder","horizBottomBorder","vertLeftBorder","vertRightBorder"}
-- The game's target box and aggro box: cut down to corner specks by the
-- rounding, so with the skin on they are hidden and the border shows them
-- instead (white for your target, the threat color for aggro).
local MARKS={"selectionHighlight","aggroHighlight"}
local function showing(t) return t and t.IsShown and t:IsShown() and (t.GetAlpha and true) end
-- A ring on top of the frame, just inside its edge (nothing covers it):
-- white for your target, the threat color for aggro, hidden otherwise.
-- The border behind the frame keeps the skin's color.
function P:RimColor(frame)
    local rim=frame.ftRim; local look=frame.ftLook
    if not rim or not look then return end
    local c,o=look.borderColor or {0,0,0},tonumber(look.borderOpacity) or 1
    rim.tex:SetVertexColor(c[1],c[2],c[3],math.max(.95,o))
    local ring=frame.ftRing
    if not ring then
        ring=CreateFrame("Frame",nil,frame); ring:SetAllPoints(frame)
        ring:SetFrameLevel((frame:GetFrameLevel() or 1)+8)
        ring.tex=ring:CreateTexture(nil,"OVERLAY",nil,7); ring.tex:SetAllPoints()
        ring.tex:SetTexture(MEDIA.."Ring.tga")
        if ring.tex.SetTextureSliceMargins then ring.tex:SetTextureSliceMargins(8,8,8,8); if ring.tex.SetTextureSliceMode then ring.tex:SetTextureSliceMode(0) end end
        frame.ftRing=ring
    end
    local sel,aggro=frame.selectionHighlight,frame.aggroHighlight
    if showing(sel) then ring.tex:SetVertexColor(1,1,1,1); ring:Show(); return end
    if showing(aggro) and aggro.GetVertexColor then
        local r,g,b=aggro:GetVertexColor()
        if type(r)=="number" and not (issecretvalue and (issecretvalue(r) or issecretvalue(g) or issecretvalue(b))) then ring.tex:SetVertexColor(r,g,b,1) else ring.tex:SetVertexColor(1,.2,.1,1) end
        ring:Show(); return
    end
    ring:Hide()
end
local function watchMarks(frame)
    if frame.ftMarksHooked or not hooksecurefunc then return end
    frame.ftMarksHooked=true
    for _,k in ipairs(MARKS) do
        local t=frame[k]
        if t and t.Show then
            local function changed() if frame.ftSkinned then P:RimColor(frame) end end
            hooksecurefunc(t,"Show",changed); hooksecurefunc(t,"Hide",changed)
            if t.SetShown then hooksecurefunc(t,"SetShown",changed) end
            if t.SetVertexColor then hooksecurefunc(t,"SetVertexColor",changed) end
        end
    end
end
-- Paint one frame in the skin's look, or put the game's look back (nil).
function P:Skin(frame,look,radius)
    if not frame or forbidden(frame) then return end
    if not look and not frame.ftSkinned then return end
    if InCombatLockdown() then self.later=true; return end
    local bg=frame.background
    if not look then
        frame.ftSkinned=nil
        if frame.ftRim then frame.ftRim:Hide() end
        if frame.ftRing then frame.ftRing:Hide() end
        if frame.ftShadow then frame.ftShadow:Hide() end
        if frame.ftSheen then frame.ftSheen:Hide() end
        if frame.ftEdge then frame.ftEdge:Hide() end
        if bg and frame.ftBgColor then bg:SetVertexColor(unpack(frame.ftBgColor)) end
        for _,k in ipairs(BORDERS) do local t=frame[k]; if t and t.SetAlpha then t:SetAlpha(1) end end
        for _,k in ipairs(MARKS) do local t=frame[k]; if t and t.SetAlpha then t:SetAlpha(1) end end
        return
    end
    frame.ftSkinned=true
    local px=(PixelUtil and PixelUtil.GetNearestPixelSize and PixelUtil.GetNearestPixelSize(1,frame:GetEffectiveScale(),1)) or 1
    -- Solid: at least 2 pixels (1 pixel read as a faint line on these frames).
    local thick=math.max(2,(tonumber(look.thickness) or 1)+1)*px
    frame.ftRim=frame.ftRim or backing(frame,thick,1)
    local size=math.max(1,math.min(8,tonumber(look.shadowSize) or 3))
    if not frame.ftShadow then
        -- The action bar skin's shadow: a few rounded layers, each a little
        -- bigger and lighter, so it fades out instead of a flat dark band.
        local sh=CreateFrame("Frame",nil,frame); sh:SetFrameLevel(math.max(0,(frame:GetFrameLevel() or 1)-2)); sh:SetAllPoints(frame)
        sh.layers={}
        for i=1,4 do
            local t=sh:CreateTexture(nil,"BACKGROUND",nil,-i)
            t:SetTexture(MEDIA.."Rounded.tga")
            if t.SetTextureSliceMargins then t:SetTextureSliceMargins(8,8,8,8); if t.SetTextureSliceMode then t:SetTextureSliceMode(0) end end
            sh.layers[i]=t
        end
        frame.ftShadow=sh
    end
    local c,o=look.borderColor or {0,0,0},tonumber(look.borderOpacity) or 1
    frame.ftLook=look
    watchMarks(frame)
    -- Hidden (see-through, so the game still shows and hides them as usual).
    for _,k in ipairs(MARKS) do local t=frame[k]; if t and t.SetAlpha then t:SetAlpha(0) end end
    self:RimColor(frame)
    place(frame.ftRim,frame,thick,radius); frame.ftRim:Show()
    -- Shadow: on when the skin has its shadow on (as on the buff icons).
    local strength=math.max(.1,math.min(1,tonumber(look.shadowStrength) or .6))
    local n=#frame.ftShadow.layers
    for i,t in ipairs(frame.ftShadow.layers) do
        local out=thick+size*px*i/n
        t:ClearAllPoints(); t:SetPoint("TOPLEFT",frame,"TOPLEFT",-out,out); t:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",out,-out)
        t:SetVertexColor(0,0,0,strength*1.4/n*(1-(i-1)/n))
    end
    frame.ftShadow:SetShown(look.shadow~=false)
    -- (No sheen or light edge: the action buttons have none.)
    if frame.ftSheen then frame.ftSheen:Hide() end
    if frame.ftEdge then frame.ftEdge:Hide() end
    -- The background, darkened in the skin's color.
    if bg and bg.SetVertexColor then
        if not frame.ftBgColor then frame.ftBgColor={bg:GetVertexColor()} end
        local f=look.color or {0,0,0}
        bg:SetVertexColor(f[1],f[2],f[3],math.max(.6,tonumber(look.opacity) or 1))
    end
    -- The game's square border lines would show inside the rounded border.
    for _,k in ipairs(BORDERS) do local t=frame[k]; if t and t.SetAlpha then t:SetAlpha(0) end end
end
function P:Each(fn)
    for i=1,5 do local f=_G["CompactPartyFrameMember"..i]; if f then fn(f,"party") end end
    for i=1,5 do local f=_G["CompactPartyFramePet"..i]; if f then fn(f,"party") end end
    -- Raid frames: one list ("Keep groups together" off) or in groups.
    for i=1,80 do local f=_G["CompactRaidFrame"..i]; if not f then break end; fn(f,"raid") end
    for g=1,8 do for i=1,5 do local f=_G["CompactRaidGroup"..g.."Member"..i]; if f then fn(f,"raid") end end end
end
local function kindOf(name)
    if name:find("^CompactPartyFrame") then return "party" end
    if name:find("^CompactRaid") then return "raid" end
end
P.kindOf=kindOf
function P:Apply()
    local sizes={party=self:Size("party"),raid=self:Size("raid")}
    local looks={party=self:Look("party"),raid=self:Look("raid")}
    local on=sizes.party or sizes.raid or looks.party or looks.raid
    if not on and not next(self.done) and not self.skinned then return end
    if InCombatLockdown() then self.later=true; return end
    self.later=nil
    self.skinned=(looks.party or looks.raid) and true or nil
    self:Each(function(f,kind) self:Frame(f,sizes[kind]); self:Skin(f,looks[kind],sizes[kind]) end)
    if on and not self.hooked and hooksecurefunc and CompactUnitFrame_SetUpFrame then
        -- New or rebuilt party and raid frames.
        self.hooked=true
        hooksecurefunc("CompactUnitFrame_SetUpFrame",function(frame)
            local name=frame and not forbidden(frame) and frame.GetName and frame:GetName()
            if type(name)=="string" and kindOf(name) then
                frame.ftCornerDirty=true
                if P:AnyOn() then FT:Coalesce("partyCorners",function() P:Apply() end,.1) end
            end
        end)
    end
end
FT:RegisterModule("PartyCorners",P)
FT.PartyCorners=P
local events=CreateFrame("Frame")
for _,e in ipairs({"PLAYER_LOGIN","GROUP_ROSTER_UPDATE","PLAYER_REGEN_ENABLED"}) do events:RegisterEvent(e) end
events:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_REGEN_ENABLED" and not P.later then return end
    FT:Coalesce("partyCorners",function() P:Apply() end,.3)
end)
