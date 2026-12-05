local ADDON_NAME, NS = ...
local Data = NS.Data
local Engine = NS.Engine

local UI = {}
NS.UI = UI
local Style = NS.Style

local floor, ceil, min, max, cos, sin, atan2, sqrt =
    math.floor, math.ceil, math.min, math.max, math.cos, math.sin, math.atan2, math.sqrt
local TWO_PI = math.pi * 2
local ADDON_EMBLEM_TEXTURE = "Interface\\AddOns\\AFKSurvivors\\Media\\AFKSurvivorEmblem"
-- Leave a side rail beside the playfield for the persistent out-of-run tabs.
local MAIN_FRAME_WIDTH = Data.ARENA_W + 38 + 48
local MAIN_FRAME_HEIGHT = Data.ARENA_H + 220
local MIN_WINDOW_SCALE = 0.45
local MAX_WINDOW_SCALE = 1.6
local ENEMY_RARITY_FRAMES = {
    elite = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged",
    gold = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold",
    rareelite = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Silver",
    rarewinged = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Silver-Winged",
    rare = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Star",
}

local function ApplyDialogBackdrop(frame)
    Style.ApplyDialog(frame)
end

local function ApplyPanelBackdrop(frame, bgR, bgG, bgB, bgA, brR, brG, brB, brA)
    Style.ApplyPanel(frame, bgR, bgG, bgB, bgA, brR, brG, brB, brA)
end

local function ApplySlotBackdrop(frame, bgR, bgG, bgB, bgA, brR, brG, brB, brA)
    Style.ApplySlot(frame, bgR, bgG, bgB, bgA, brR, brG, brB, brA)
end

-- Class icons from the Blizzard class sprite sheet (same sheet the unit frames use)
local CLASS_ICON_TEX = "Interface\\TargetingFrame\\UI-Classes-Circles"
local CLASS_ICON_TCOORDS = {
    WARRIOR = { 0, 0.25, 0, 0.25 },
    MAGE = { 0.25, 0.49609375, 0, 0.25 },
    ROGUE = { 0.49609375, 0.7421875, 0, 0.25 },
    DRUID = { 0.7421875, 0.98828125, 0, 0.25 },
    HUNTER = { 0, 0.25, 0.25, 0.5 },
    SHAMAN = { 0.25, 0.49609375, 0.25, 0.5 },
    PRIEST = { 0.49609375, 0.7421875, 0.25, 0.5 },
    WARLOCK = { 0.7421875, 0.98828125, 0.25, 0.5 },
    PALADIN = { 0, 0.25, 0.5, 0.75 },
}

local function SetClassIcon(tex, classId)
    local c = CLASS_ICON_TCOORDS[classId]
    if not c then return false end
    tex:SetTexture(CLASS_ICON_TEX)
    tex:SetTexCoord(c[1], c[2], c[3], c[4])
    return true
end
UI.SetClassIcon = SetClassIcon

local function CreateTemplateClassPortrait(frame)
    -- Center the class badge directly on the decorative portrait ring.
    if frame.portrait then frame.portrait:Hide() end
    local icon = frame:CreateTexture(nil, "ARTWORK", nil, 0)
    icon:SetSize(56, 56)
    if frame.portraitFrame then
        icon:SetPoint("CENTER", frame.portraitFrame, "CENTER", 0, 0)
    else
        icon:SetPoint("CENTER", frame, "TOPLEFT", 25, -23)
    end
    return icon
end

local function GetGenderedRaceIcon(race, gender)
    local icon = race and race.icon
    if type(icon) ~= "string" then
        return "Interface\\Icons\\INV_Misc_QuestionMark"
    end
    if gender == "FEMALE" then
        local femaleIcon = string.gsub(icon, "_Male$", "_Female")
        return femaleIcon
    end
    return icon
end

local function FormatTime(sec)
    local s = floor(sec or 0)
    local m = floor(s / 60)
    return string.format("%02d:%02d", m, s % 60)
end

local function GetZoneDisplayName(zone, raceId)
    if not zone then return "Unknown Area" end
    local race = raceId and Data.RACES[raceId]
    local factionNames = zone.factionNames
    return (factionNames and race and factionNames[race.faction]) or zone.name or "Unknown Area"
end

local function GetZoneBoss(zone, raceId)
    if not zone then return nil end
    local race = raceId and Data.RACES[raceId]
    local bossId = (zone.bossByFaction and race and zone.bossByFaction[race.faction]) or zone.bossId
    return bossId and Data.ENEMIES[bossId]
end

local function Clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function GetUIParentDimensions()
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    if not width or width <= 0 then width = GetScreenWidth() or MAIN_FRAME_WIDTH end
    if not height or height <= 0 then height = GetScreenHeight() or MAIN_FRAME_HEIGHT end
    return width, height
end

local function MaxWindowScaleToFit()
    local screenW, screenH = GetUIParentDimensions()
    local fitW = (screenW * 0.96) / (MAIN_FRAME_WIDTH + 45)
    local fitH = (screenH * 0.94) / MAIN_FRAME_HEIGHT
    return min(MAX_WINDOW_SCALE, fitW, fitH)
end

local function AutoWindowScale()
    local screenW, screenH = GetUIParentDimensions()
    local fitW = (screenW * 0.90) / (MAIN_FRAME_WIDTH + 45)
    local fitH = (screenH * 0.88) / MAIN_FRAME_HEIGHT
    return Clamp(min(MAX_WINDOW_SCALE, fitW, fitH), MIN_WINDOW_SCALE, MAX_WINDOW_SCALE)
end

local function FitWindowScale(preferred)
    return Clamp(min(tonumber(preferred) or AutoWindowScale(), MaxWindowScaleToFit()), MIN_WINDOW_SCALE, MAX_WINDOW_SCALE)
end

local function MakeCircularMask(parent, tex)
    if parent.CreateMaskTexture and tex.AddMaskTexture then
        local mask = parent:CreateMaskTexture()
        mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(tex)
        tex:AddMaskTexture(mask)
        return mask
    end
    return nil
end

local function CreateClassicButton(parent, width, height, text, onClick)
    local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    btn:SetSize(width, height)
    btn:SetText(text or "")
    if onClick then
        btn:SetScript("OnClick", onClick)
    end
    return btn
end

local function AddModalCloseButton(modal, onClick)
    local close = modal.CloseButton
    if not close then
        close = CreateFrame("Button", nil, modal, "UIPanelCloseButton")
    end
    close:ClearAllPoints()
    close:SetPoint("TOPRIGHT", modal, "TOPRIGHT", -3, -3)
    close:SetFrameLevel(modal:GetFrameLevel() + 10)
    close:SetScript("OnClick", onClick)
    close:Show()
    return close
end

local function CreateSideNavButton(parent, size, label, icon, onClick)
    -- This is Blizzard's own beveled side-tab art (the same atlas family used
    -- by the vertical tabs on modern character/social panels).
    local button = CreateFrame("Button", nil, parent, "LargeSideTabButtonTemplate")
    button:SetSize(43, 55)
    if button.Icon then
        button.Icon:SetSize(size - 9, size - 9)
        if type(icon) == "table" and icon.atlas and button.Icon.SetAtlas then
            button.Icon:SetAtlas(icon.atlas)
        else
            button.Icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            button.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
    end
    if button.SelectedTexture then button.SelectedTexture:Hide() end
    button.tooltipText = label

    button.SetSelected = function(self, selected)
        self.selected = selected and true or false
        if self.SelectedTexture then
            if self.selected then self.SelectedTexture:Show() else self.SelectedTexture:Hide() end
        end
    end
    button:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(label, 1, 0.84, 0.28)
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
    if onClick then button:SetScript("OnClick", onClick) end
    return button
end

UI.pools = {
    enemies = {},
    projs = {},
    pickups = {},
    zones = {},
    totems = {},
    bolts = {},
    bursts = {},
    texts = {},
    blades = {},
}

function UI:Init()
    if self.mainFrame then return end
    self:CreateMainWindow()
    self:CreateTitleOverlay()
    self:CreateArmoryOverlay()
    self:CreateHonorOverlay()
    self:CreateLevelUpModal()
    self:CreateGearUpModal()
    self:CreateGearConfirmModal()
    self:CreateChestModal()
    self:CreateMessageModal()
    self:CreateMinimapButton()
    self:CreateFlightPrompt()
    if NS.Vendor then NS.Vendor:Init(self) end
    if NS.Filter then NS.Filter:Init(self) end
    if NS.Trees then NS.Trees:Init(self) end
    if NS.Leaderboard then NS.Leaderboard:Init(self) end
    self:CreateCharacterPanel()
    self:CreateResizeGrip()
    self:ShowTitleScreen()
end

function UI:CreateMainWindow()
    local totalW = MAIN_FRAME_WIDTH
    local totalH = MAIN_FRAME_HEIGHT

    -- Let Blizzard provide the title chrome, portrait, close button, and inset
    -- panel so the addon shell follows the native UI at the current client scale.
    local f = CreateFrame("Frame", "AFKSurvivorsMainFrame", UIParent, "ButtonFrameTemplate")
    f:SetSize(totalW, totalH)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self)
        -- The resize corner is a child of this frame; don't let a drag that
        -- starts there move the whole window instead of resizing it.
        if UI.resizingWindow then return end
        if Engine.state ~= "PLAYING" or not Engine.mouseHeld then
            self:StartMoving()
        end
    end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
    end)
    f:Hide()
    self.mainFrame = f

    if f.TitleText then f.TitleText:SetText("AFK Survivor") end
    self.mainFramePortrait = CreateTemplateClassPortrait(f)
    self.mainFramePortrait:SetTexture(ADDON_EMBLEM_TEXTURE)
    self.mainFramePortrait:SetTexCoord(0, 1, 0, 1)
    -- The template owns its close button; retain the addon's close behavior.
    local closeBtn = f.CloseButton
    if closeBtn then
        closeBtn:SetScript("OnClick", function()
            self:CloseWindow()
        end)
    end

    -- Top HUD Bar (inside dialog padding)
    local header = CreateFrame("Frame", nil, f, "BackdropTemplate")
    -- Keep the run HUD below the template's title strip and close control.
    header:SetPoint("TOPLEFT", 16, -55)
    header:SetPoint("TOPRIGHT", -16, -55)
    header:SetHeight(60)
    ApplyPanelBackdrop(header, 0.08, 0.07, 0.09, 0.94, 0.72, 0.62, 0.36, 1.0)
    self.header = header

    local titleFS = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    -- ButtonFrameTemplate's portrait hangs below the title bar into this HUD;
    -- keep the run title and zone label to its right.
    titleFS:SetPoint("LEFT", 90, 16)
    titleFS:SetWidth(185)
    titleFS:SetWordWrap(false)
    titleFS:SetText("|cffffd100Ready|r")
    self.headerTitle = titleFS

    local zoneFS = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    zoneFS:SetPoint("LEFT", 90, -16)
    zoneFS:SetWidth(185)
    zoneFS:SetWordWrap(false)
    zoneFS:SetText("Level 1 - Elwynn Forest")
    self.zoneText = zoneFS

    -- Classic StatusBar HP Bar
    local hpBG = CreateFrame("Frame", nil, header, "BackdropTemplate")
    hpBG:SetSize(164, 16)
    hpBG:SetPoint("CENTER", -40, 16)
    ApplySlotBackdrop(hpBG, 0.04, 0.02, 0.02, 1, 0.45, 0.40, 0.35, 1)
    local hpFill = hpBG:CreateTexture(nil, "ARTWORK")
    hpFill:SetPoint("TOPLEFT", 2, -2)
    hpFill:SetPoint("BOTTOMLEFT", 2, 2)
    hpFill:SetWidth(160)
    hpFill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    hpFill:SetVertexColor(0.85, 0.14, 0.14, 1)
    local hpText = hpBG:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hpText:SetPoint("CENTER")
    hpText:SetText("100 / 100")
    self.hpFill = hpFill
    self.hpText = hpText
    self.hpBG = hpBG

    local statsFS = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    statsFS:SetPoint("RIGHT", header, "RIGHT", -12, -16)
    statsFS:SetWidth(390)
    statsFS:SetWordWrap(false)
    statsFS:SetJustifyH("RIGHT")
    statsFS:SetText("00:00  |  Lv 1  |  0 Kills  |  0g")
    self.statsText = statsFS

    -- Header Classic Buttons (Right)
    local pauseBtn = CreateClassicButton(header, 56, 24, "Pause", function()
        if Engine.state == "PLAYING" then
            Engine:PauseGame("Paused")
        elseif Engine.state == "PAUSED" then
            if not (self.characterPanel and self.characterPanel:IsShown()) then
                Engine:ResumeGame()
            end
        end
    end)
    pauseBtn:SetPoint("RIGHT", -8, 16)
    pauseBtn:Hide()
    self.pauseBtn = pauseBtn

    local muteBtn = CreateClassicButton(header, 76, 24, "Sound On", function(btn)
        NS.DB.muted = not NS.DB.muted
        btn:SetText(NS.DB.muted and "Sound Off" or "Sound On")
        if not NS.DB.muted then Engine.PlaySFX("IG_MAINMENU_OPTION_CHECKBOX_ON") end
    end)
    muteBtn:SetPoint("RIGHT", pauseBtn, "LEFT", -4, 0)
    self.muteBtn = muteBtn

    local mouseBtn = CreateClassicButton(header, 88, 24, "Mouse: Hold", function(btn)
        Engine.mouseSteer = not Engine.mouseSteer
        btn:SetText(Engine.mouseSteer and "Mouse: Follow" or "Mouse: Hold")
    end)
    mouseBtn:SetPoint("RIGHT", muteBtn, "LEFT", -4, 0)
    self.mouseBtn = mouseBtn

    local characterBtn = CreateClassicButton(header, 70, 24, "Character", function()
        self:ToggleCharacterPanel()
    end)
    characterBtn:SetPoint("RIGHT", mouseBtn, "LEFT", -4, 0)
    characterBtn:Hide()
    self.characterBtn = characterBtn

    local homeBtn = CreateClassicButton(header, 50, 24, "Home", function()
        if not Engine.run then
            self:ShowTitleScreen()
            return
        end
        local resumeOnCancel = Engine.state == "PLAYING"
        if resumeOnCancel then Engine:PauseGame("Paused") end
        self:ShowEndRunConfirm(resumeOnCancel)
    end)
    homeBtn:SetPoint("RIGHT", characterBtn, "LEFT", -4, 0)
    homeBtn:Hide()
    self.homeBtn = homeBtn

    -- Native Blizzard buttons form a vertical navigation rail beside the
    -- content, like the side tabs on the Character and Guild frames.
    local menuTabBar = CreateFrame("Frame", nil, f)
    -- Anchor the tabs across the outer right edge so most of each tab sits
    -- outside the window, attached to its border like Blizzard's side rails.
    menuTabBar:SetPoint("TOPLEFT", f, "TOPRIGHT", 2, -94)
    menuTabBar:SetSize(43, 240)
    menuTabBar:SetFrameLevel(f:GetFrameLevel() + 20)
    self.menuTabBar = menuTabBar
    self.menuTabButtons = {}
    local menuTabs = {
        { id = "adventure", label = "Adventure", icon = "Interface\\Icons\\INV_Misc_Map_01" },
        { id = "talents", label = "Talents", icon = "Interface\\Icons\\INV_Misc_Book_09" },
        { id = "honor", label = "Honor", icon = "Interface\\Icons\\Achievement_PVP_A_01" },
        { id = "leaderboard", label = "Leaderboard", icon = { atlas = "hud-microbutton-LFG-Up" } },
    }
    local tabSize, tabGap = 34, 3
    for index, tabInfo in ipairs(menuTabs) do
        local selectedTabId = tabInfo.id
        local tab = CreateSideNavButton(menuTabBar, tabSize, tabInfo.label, tabInfo.icon, function()
            self:OpenMenuTab(selectedTabId)
        end)
        tab:SetPoint("TOPLEFT", menuTabBar, "TOPLEFT", 0, -(index - 1) * (55 + tabGap))
        self.menuTabButtons[tabInfo.id] = tab
    end

    -- Arena Viewport
    local arena = CreateFrame("Frame", nil, f, "BackdropTemplate")
    arena:SetPoint("TOP", header, "BOTTOM", 0, -6)
    arena:SetSize(Data.ARENA_W, Data.ARENA_H)
    arena:SetClipsChildren(true)
    arena:EnableMouse(true)
    ApplyPanelBackdrop(arena, 0.06, 0.08, 0.06, 1.0, 0.72, 0.62, 0.36, 1.0)
    self.arena = arena

    local arenaBG = arena:CreateTexture(nil, "BACKGROUND", nil, -2)
    arenaBG:SetAllPoints()
    arenaBG:SetTexture("Interface\\Buttons\\WHITE8X8")
    arenaBG:SetVertexColor(0.08, 0.13, 0.08, 1)
    self.arenaBG = arenaBG

    -- Real In-Game WoW Zone Map Canvas (clipped inside arena)
    local mapCanvas = CreateFrame("Frame", nil, arena)
    mapCanvas:SetSize(1080, 720)
    mapCanvas:SetPoint("CENTER")
    mapCanvas:SetFrameLevel(arena:GetFrameLevel())
    self.mapCanvas = mapCanvas
    self.mapTiles = {}
    self.currentLoadedMapID = nil

    -- Dimmer overlay over the WoW zone map so enemies, spells & XP gems pop crisply
    local mapDim = arena:CreateTexture(nil, "BACKGROUND", nil, 0)
    mapDim:SetAllPoints()
    mapDim:SetTexture("Interface\\Buttons\\WHITE8X8")
    mapDim:SetVertexColor(0.04, 0.04, 0.06, 0.44)
    self.mapDim = mapDim

    self.gridLinesV = {}
    self.gridLinesH = {}
    for i = 1, 14 do
        local line = arena:CreateTexture(nil, "BACKGROUND", nil, 1)
        line:SetTexture("Interface\\Buttons\\WHITE8X8")
        line:SetVertexColor(1, 1, 1, 0.035)
        line:SetSize(1, Data.ARENA_H)
        self.gridLinesV[i] = line
    end
    for i = 1, 10 do
        local line = arena:CreateTexture(nil, "BACKGROUND", nil, 1)
        line:SetTexture("Interface\\Buttons\\WHITE8X8")
        line:SetVertexColor(1, 1, 1, 0.035)
        line:SetSize(Data.ARENA_W, 1)
        self.gridLinesH[i] = line
    end

    arena:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" and Engine.state == "PLAYING" then
            Engine.mouseHeld = true
        end
    end)
    arena:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then
            Engine.mouseHeld = false
        end
    end)

    local auraTex = arena:CreateTexture(nil, "ARTWORK", nil, 0)
    auraTex:SetPoint("CENTER")
    auraTex:SetTexture("Interface\\Buttons\\WHITE8X8")
    auraTex:SetVertexColor(1.0, 0.85, 0.25, 0.08)
    MakeCircularMask(arena, auraTex)
    auraTex:Hide()
    self.auraTex = auraTex

    local auraRing = arena:CreateTexture(nil, "ARTWORK", nil, 1)
    auraRing:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    auraRing:SetBlendMode("ADD")
    auraRing:SetPoint("CENTER")
    auraRing:Hide()
    self.auraRing = auraRing

    local playerFrame = CreateFrame("Frame", nil, arena)
    playerFrame:SetSize(28, 28)
    playerFrame:SetPoint("CENTER")
    playerFrame:SetFrameLevel(arena:GetFrameLevel() + 8)
    local pBorder = playerFrame:CreateTexture(nil, "BACKGROUND")
    pBorder:SetPoint("TOPLEFT", -2, 2)
    pBorder:SetPoint("BOTTOMRIGHT", 2, -2)
    pBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    pBorder:SetVertexColor(1, 0.85, 0.2, 1)
    MakeCircularMask(playerFrame, pBorder)
    local pIcon = playerFrame:CreateTexture(nil, "ARTWORK")
    pIcon:SetAllPoints()
    pIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    MakeCircularMask(playerFrame, pIcon)
    self.playerFrame = playerFrame
    self.playerBorder = pBorder
    self.impIcon = arena:CreateTexture(nil, "ARTWORK", nil, 3)
    self.impIcon:SetTexture(Data.WEAPONS.SUMMON_IMP.icon)
    self.impIcon:SetSize(21, 21)
    self.impIcon:Hide()
    self.playerIcon = pIcon

    -- Boss Bar (Classic StatusBar)
    local bossBar = CreateFrame("Frame", nil, arena, "BackdropTemplate")
    bossBar:SetSize(360, 22)
    bossBar:SetPoint("TOP", 0, -10)
    bossBar:SetFrameLevel(arena:GetFrameLevel() + 14)
    ApplySlotBackdrop(bossBar, 0.05, 0.02, 0.02, 0.92, 0.85, 0.22, 0.18, 1)
    local bossFill = bossBar:CreateTexture(nil, "ARTWORK")
    bossFill:SetPoint("TOPLEFT", 2, -2)
    bossFill:SetPoint("BOTTOMLEFT", 2, 2)
    bossFill:SetWidth(356)
    bossFill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    bossFill:SetVertexColor(0.85, 0.14, 0.10, 1)
    local bossName = bossBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    bossName:SetPoint("CENTER")
    bossName:SetText("BOSS")
    bossBar:Hide()
    self.bossBar = bossBar
    self.bossFill = bossFill
    self.bossName = bossName

    local banner = arena:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    banner:SetPoint("TOP", 0, -42)
    banner:SetText("")
    banner:Hide()
    self.banner = banner
    self.bannerTimer = 0

    -- Resource bar (mana / rage / energy), top-left of the arena
    local resBG = CreateFrame("Frame", nil, arena, "BackdropTemplate")
    resBG:SetSize(180, 15)
    resBG:SetPoint("TOPLEFT", 10, -10)
    resBG:SetFrameLevel(arena:GetFrameLevel() + 14)
    ApplySlotBackdrop(resBG, 0.03, 0.03, 0.05, 0.92, 0.42, 0.42, 0.5, 1)
    local resFill = resBG:CreateTexture(nil, "ARTWORK")
    resFill:SetPoint("TOPLEFT", 2, -2)
    resFill:SetPoint("BOTTOMLEFT", 2, 2)
    resFill:SetWidth(1)
    resFill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    local resText = resBG:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    resText:SetPoint("CENTER")
    self.resBG = resBG
    self.resFill = resFill
    self.resText = resText

    -- Footer holds the XP bar, run-only set slots, spells, and racial.
    local footer = CreateFrame("Frame", nil, f, "BackdropTemplate")
    footer:SetPoint("TOPLEFT", arena, "BOTTOMLEFT", 0, -6)
    footer:SetPoint("TOPRIGHT", arena, "BOTTOMRIGHT", 0, -6)
    footer:SetHeight(82)
    ApplyPanelBackdrop(footer, 0.08, 0.07, 0.09, 0.94, 0.72, 0.62, 0.36, 1.0)
    self.footer = footer

    local xpBG = CreateFrame("Frame", nil, footer, "BackdropTemplate")
    xpBG:SetPoint("TOPLEFT", 6, -4)
    xpBG:SetPoint("TOPRIGHT", -6, -4)
    xpBG:SetHeight(13)
    ApplySlotBackdrop(xpBG, 0.03, 0.03, 0.05, 1, 0.42, 0.38, 0.42, 1)
    local xpFill = xpBG:CreateTexture(nil, "ARTWORK")
    xpFill:SetPoint("TOPLEFT", 2, -2)
    xpFill:SetPoint("BOTTOMLEFT", 2, 2)
    xpFill:SetWidth(1)
    xpFill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    xpFill:SetVertexColor(0.58, 0.18, 0.82, 1)
    -- Classic XP bar segment notches
    for t = 1, 9 do
        local tick = xpBG:CreateTexture(nil, "OVERLAY")
        tick:SetTexture("Interface\\Buttons\\WHITE8X8")
        tick:SetVertexColor(0, 0, 0, 0.45)
        tick:SetSize(1, 9)
        tick:SetPoint("LEFT", xpBG, "LEFT", floor((Data.ARENA_W - 12) * (t / 10)), 0)
    end
    local xpText = xpBG:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    xpText:SetPoint("CENTER")
    xpText:SetText("XP 0 / 10")
    self.xpFill = xpFill
    self.xpBG = xpBG
    self.xpText = xpText

    self.weaponSlots = {}
    self.passiveSlots = {}
    self.gearSlots = {}
    for i = 1, Data.MAX_WEAPONS do
        local slot = self:CreateSlotIcon(footer)
        slot:SetPoint("BOTTOMLEFT", 8 + (i - 1) * 30, 4)
        self.weaponSlots[i] = slot
    end
    for i = 1, Data.MAX_PASSIVES do
        local slot = self:CreateSlotIcon(footer)
        -- Reserve the bottom-right corner for the window resize grip.
        slot:SetPoint("BOTTOMRIGHT", -44 - (Data.MAX_PASSIVES - i) * 30, 4)
        self.passiveSlots[i] = slot
    end
    for i, gearSlot in ipairs(Data.GEAR_SLOTS) do
        local slot = self:CreateSlotIcon(footer)
        slot:SetSize(22, 22)
        slot.tex:ClearAllPoints()
        slot.tex:SetPoint("TOPLEFT", 2, -2)
        slot.tex:SetPoint("BOTTOMRIGHT", -2, 2)
        -- Center every run gear slot between the XP bar and the lower controls row.
        slot:SetPoint("TOP", footer, "TOP", (i - (#Data.GEAR_SLOTS + 1) / 2) * 30, -21)
        slot.slotId = gearSlot.id
        slot:EnableMouse(true)
        slot:SetScript("OnMouseUp", function()
            self:ToggleCharacterPanel()
        end)
        self.gearSlots[i] = slot
    end

    -- Racial Ability Button
    local racialBtn = CreateFrame("Button", nil, footer, "BackdropTemplate")
    racialBtn:SetSize(28, 28)
    racialBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    ApplySlotBackdrop(racialBtn, 0.06, 0.06, 0.08, 0.95, 0.9, 0.72, 0.25, 1)
    local rTex = racialBtn:CreateTexture(nil, "ARTWORK")
    rTex:SetPoint("TOPLEFT", 2, -2)
    rTex:SetPoint("BOTTOMRIGHT", -2, 2)
    rTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local rFrame = racialBtn:CreateTexture(nil, "OVERLAY")
    rFrame:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    rFrame:SetPoint("CENTER")
    rFrame:SetSize(36, 36)
    local rCD = racialBtn:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    rCD:SetPoint("CENTER")
    local rKey = racialBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    rKey:SetPoint("TOPLEFT", 2, -1)
    rKey:SetText("|cffffd100R|r")
    local rLabel = footer:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    rLabel:SetText("WASD/Mouse | [R] Racial | [C] Character | [P] Pause")
    -- Center the button and its full hint as one group in the free middle lane.
    racialBtn:ClearAllPoints()
    racialBtn:SetPoint("BOTTOM", footer, "BOTTOM", -3 - rLabel:GetStringWidth() / 2, 4)
    rLabel:SetPoint("LEFT", racialBtn, "RIGHT", 6, 0)

    racialBtn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            NS.DB.autoRacial = not (NS.DB.autoRacial ~= false)
        else
            Engine:TriggerRacial()
        end
    end)
    racialBtn:SetScript("OnEnter", function(selfBtn)
        if Engine.run then
            local race = Data.RACES[Engine.run.raceId]
            local auto = (NS.DB.autoRacial ~= false) and "|cff1eff00ON|r" or "|cffff4444OFF|r"
            GameTooltip:SetOwner(selfBtn, "ANCHOR_TOP")
            GameTooltip:AddLine(race.name .. " Racial: " .. race.racial.name, 1, 0.82, 0.15)
            GameTooltip:AddLine(race.racial.desc, 1, 1, 1, true)
            GameTooltip:AddLine("Auto-Cast: " .. auto .. " (Right-Click to toggle)", 0.75, 0.75, 0.75)
            GameTooltip:Show()
        end
    end)
    racialBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    self.racialBtn = racialBtn
    self.racialIcon = rTex
    self.racialCDText = rCD
    self.controlsHint = rLabel

    local bankedBtn = CreateFrame("Button", nil, footer, "BackdropTemplate")
    bankedBtn:SetSize(32, 32)
    bankedBtn:SetPoint("TOPRIGHT", footer, "TOPRIGHT", -8, -19)
    bankedBtn:RegisterForClicks("LeftButtonUp")
    ApplySlotBackdrop(bankedBtn, 0.05, 0.04, 0.03, 0.96, 0.78, 0.58, 0.22, 1)
    local bankedIcon = bankedBtn:CreateTexture(nil, "ARTWORK")
    bankedIcon:SetPoint("TOPLEFT", 2, -2)
    bankedIcon:SetPoint("BOTTOMRIGHT", -2, 2)
    bankedIcon:SetTexture("Interface\\Icons\\INV_Misc_Bag_10")
    bankedIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local bankedCount = bankedBtn:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    bankedCount:SetPoint("BOTTOMRIGHT", 2, -2)
    bankedCount:SetTextColor(0.35, 1, 0.2)
    bankedBtn.countText = bankedCount
    bankedBtn:SetScript("OnClick", function()
        if Engine.run and Engine.run.bankedRewards and Engine.run.bankedRewards[1] then
            Engine:OpenBankedReward(1)
        end
    end)
    bankedBtn:SetScript("OnEnter", function(selfBtn)
        local pending = Engine.run and Engine.run.bankedRewards or {}
        GameTooltip:SetOwner(selfBtn, "ANCHOR_TOP")
        GameTooltip:AddLine("Banked Rewards", 1, 0.82, 0.15)
        for i, reward in ipairs(pending) do
            GameTooltip:AddLine(string.format("%d. %s from Level %d", i,
                reward.kind == "gear" and "Gear choice" or "Spell choice", reward.level or 1), 1, 1, 1)
        end
        if #pending == 0 then GameTooltip:AddLine("No unclaimed rewards", 0.75, 0.75, 0.75) end
        GameTooltip:AddLine("Click to choose a reward", 0.75, 0.75, 0.75)
        GameTooltip:Show()
    end)
    bankedBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    bankedBtn:Hide()
    self.bankedRewardBtn = bankedBtn

    f:EnableKeyboard(true)
    f:SetScript("OnKeyDown", function(frame, key)
        self:HandleKeyDown(frame, key)
    end)
    f:SetScript("OnKeyUp", function(frame, key)
        self:HandleKeyUp(frame, key)
    end)
    f:SetScript("OnUpdate", function(_, elapsed)
        self:OnUpdate(elapsed)
    end)
end

function UI:CreateSlotIcon(parent)
    local s = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    s:SetSize(26, 26)
    ApplySlotBackdrop(s, 0.04, 0.04, 0.05, 0.95, 0.35, 0.35, 0.38, 0.9)
    local tex = s:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", 2, -2)
    tex:SetPoint("BOTTOMRIGHT", -2, 2)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local rankFS = s:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    rankFS:SetPoint("BOTTOMRIGHT", -1, 1)
    s.tex = tex
    s.rankFS = rankFS
    s:SetScript("OnEnter", function(self)
        if self.tipTitle then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(self.tipTitle)
            if self.tipSub then
                GameTooltip:AddLine(self.tipSub, 0.85, 0.85, 0.85)
            end
            if self.tipBody then
                GameTooltip:AddLine(self.tipBody, 1, 0.95, 0.82, true)
            end
            GameTooltip:Show()
        end
    end)
    s:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return s
end

-- Real WoW Zone Map Renderer
function UI:ClearMapTiles()
    for _, t in ipairs(self.mapTiles) do
        t:Hide()
    end
end

function UI:TryRenderMapID(uiMapID)
    if not uiMapID or not C_Map or not C_Map.GetMapArtLayers or not C_Map.GetMapArtLayerTextures then
        return false
    end
    local ok1, layers = pcall(C_Map.GetMapArtLayers, uiMapID)
    if not ok1 or not layers or not layers[1] then return false end
    local ok2, textures = pcall(C_Map.GetMapArtLayerTextures, uiMapID, 1)
    if not ok2 or not textures or #textures == 0 then return false end

    local layer = layers[1]
    local layerW = layer.layerWidth or 1002
    local layerH = layer.layerHeight or 668
    local tileW = layer.tileWidth or 256
    local tileH = layer.tileHeight or 256
    if layerW <= 0 or layerH <= 0 or tileW <= 0 or tileH <= 0 then return false end

    local cols = ceil(layerW / tileW)
    -- Keep the map framed tightly on the play area instead of showing most of
    -- the whole region. The larger canvas is clipped by the arena viewport.
    local targetW, targetH = 1520, 940
    local scaleX = targetW / layerW
    local scaleY = targetH / layerH
    local scale = max(scaleX, scaleY)
    self.mapCanvas:SetSize(layerW * scale, layerH * scale)

    for idx, entry in ipairs(textures) do
        local tex = self.mapTiles[idx]
        if not tex then
            tex = self.mapCanvas:CreateTexture(nil, "BACKGROUND", nil, -1)
            self.mapTiles[idx] = tex
        end
        local fileID = (type(entry) == "table") and (entry.fileDataID or entry[1]) or entry
        local r = floor((idx - 1) / cols)
        local c = (idx - 1) % cols
        local w = min(tileW, layerW - c * tileW) * scale
        local h = min(tileH, layerH - r * tileH) * scale
        tex:ClearAllPoints()
        tex:SetPoint("TOPLEFT", self.mapCanvas, "TOPLEFT", c * tileW * scale, -r * tileH * scale)
        tex:SetSize(w, h)
        tex:SetTexture(fileID)
        tex:SetVertexColor(0.85, 0.85, 0.85, 1)
        tex:Show()
    end
    for idx = #textures + 1, #self.mapTiles do
        self.mapTiles[idx]:Hide()
    end
    self.currentLoadedMapID = uiMapID
    return true
end

function UI:TryRenderBundledZoneMap(uiMapID)
    if not uiMapID then return false end
    local bundledMapIDs = {
        [1411] = true, [1413] = true, [1428] = true, [1429] = true,
        [1431] = true, [1434] = true, [1436] = true,
    }
    if not bundledMapIDs[uiMapID] then return false end
    local tex = self.mapTiles[1]
    if not tex then
        tex = self.mapCanvas:CreateTexture(nil, "BACKGROUND", nil, -1)
        self.mapTiles[1] = tex
    end

    self.mapCanvas:SetSize(1080, 720)
    tex:ClearAllPoints()
    tex:SetAllPoints(self.mapCanvas)
    tex:SetTexture("Interface\\AddOns\\AFKSurvivors\\Media\\Maps\\zone" .. tostring(uiMapID))
    -- The bundled BLP is 1024x1024 for WoW compatibility. Crop its transparent
    -- padding, then zoom into the center of the region map for gameplay.
    tex:SetTexCoord(0.20, 0.80, 0.25, 0.75)
    tex:SetVertexColor(0.85, 0.85, 0.85, 1)
    tex:Show()
    for index = 2, #self.mapTiles do
        self.mapTiles[index]:Hide()
    end
    self.currentLoadedMapID = "AFKSurvivors:" .. tostring(uiMapID)
    return true
end

function UI:LoadZoneMap(zone)
    if not self.mapCanvas then return end

    -- Instance stages render their own fixed dungeon map first. Outdoor stages
    -- use bundled static zone art, avoiding the client map API's stale/wrong
    -- zone results. If an instance map is unavailable, use its nearby region
    -- art only when an explicit fallback was configured.
    if zone and zone.instanceMapIDs then
        for _, id in ipairs(zone.instanceMapIDs) do
            if self:TryRenderMapID(id) then return end
        end
    end

    local backgroundMapID = zone and zone.backgroundMapID
    if zone and zone.factionMapIDs then
        local raceId = (Engine.run and Engine.run.raceId) or Engine.selectedRaceId
        local race = raceId and Data.RACES[raceId]
        local faction = race and race.faction
        backgroundMapID = zone.factionMapIDs[faction] or zone.factionMapIDs.Alliance
    elseif zone and zone.backgroundMapIDs then
        -- Backward-compatible field name for existing saved UI/data versions.
        local raceId = (Engine.run and Engine.run.raceId) or Engine.selectedRaceId
        local race = raceId and Data.RACES[raceId]
        backgroundMapID = zone.backgroundMapIDs[race and race.faction] or zone.backgroundMapIDs.Alliance
    end
    backgroundMapID = backgroundMapID or (zone and zone.fallbackMapID)
    if backgroundMapID then
        if self:TryRenderBundledZoneMap(backgroundMapID) then return end
        -- A configured fallback may be an unbundled outdoor region map for
        -- an instance. Ask the client map API for that region before leaving
        -- the arena with only its solid-color background.
        if self:TryRenderMapID(backgroundMapID) then return end
    end

    if zone and not zone.instanceMapIDs and zone.mapIDs then
        for _, id in ipairs(zone.mapIDs) do
            if self:TryRenderMapID(id) then
                return
            end
        end
    end

    -- No zone map art available: fall back to the solid zone color
    self:ClearMapTiles()
end

local MOVE_KEYS = {
    W = true, A = true, S = true, D = true, Q = true, E = true,
    UP = true, DOWN = true, LEFT = true, RIGHT = true,
}

function UI:SafeSetPropagate(frame, allow)
    if not InCombatLockdown() and frame.SetPropagateKeyboardInput then
        frame:SetPropagateKeyboardInput(allow)
    end
end

function UI:HandleKeyDown(frame, key)
    if ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() then
        self:SafeSetPropagate(frame, true)
        return
    end

    if Engine.state == "SHOP" and NS.Vendor then
        if NS.Vendor:HandleKey(key) then
            self:SafeSetPropagate(frame, false)
            return
        end
    end

    if Engine.state == "PLAYING" then
        if MOVE_KEYS[key] then
            Engine.keysDown[key] = true
            self:SafeSetPropagate(frame, false)
            return
        elseif key == "R" then
            Engine:TriggerRacial()
            self:SafeSetPropagate(frame, false)
            return
        elseif key == "P" or key == "SPACE" then
            Engine:PauseGame("Paused")
            self:SafeSetPropagate(frame, false)
            return
        elseif key == "M" then
            Engine.mouseSteer = not Engine.mouseSteer
            self.mouseBtn:SetText(Engine.mouseSteer and "Mouse: Follow" or "Mouse: Hold")
            self:SafeSetPropagate(frame, false)
            return
        elseif key == "C" then
            self:ToggleCharacterPanel()
            self:SafeSetPropagate(frame, false)
            return
        elseif key == "ESCAPE" then
            Engine:PauseGame("Paused")
            self:SafeSetPropagate(frame, false)
            return
        end
    elseif Engine.state == "PAUSED" then
        if self.endRunConfirmResume ~= nil then
            if key == "P" or key == "SPACE" or key == "ESCAPE" then
                self:CancelEndRunConfirm()
            end
            self:SafeSetPropagate(frame, false)
            return
        end
        if self.characterPanel and self.characterPanel:IsShown() then
            if key == "C" or key == "ESCAPE" then self:ToggleCharacterPanel() end
            self:SafeSetPropagate(frame, false)
            return
        end
        if key == "P" or key == "SPACE" or key == "ESCAPE" then
            Engine:ResumeGame()
            self:SafeSetPropagate(frame, false)
            return
        elseif key == "C" then
            self:ToggleCharacterPanel()
            self:SafeSetPropagate(frame, false)
            return
        end
    elseif Engine.state == "LEVELUP" then
        local idx = (key == "1" and 1) or (key == "2" and 2) or (key == "3" and 3)
        if idx and Engine.run and Engine.run.currentChoices and Engine.run.currentChoices[idx] then
            Engine:ApplyChoice(Engine.run.currentChoices[idx])
            self:SafeSetPropagate(frame, false)
            return
        end
        if key == "R" then
            Engine:RerollChoices()
            self:SafeSetPropagate(frame, false)
            return
        end
    elseif Engine.state == "GEARUP" then
        local idx = (key == "1" and 1) or (key == "2" and 2) or (key == "3" and 3)
        if idx and Engine.run and Engine.run.gearChoices and Engine.run.gearChoices[idx] then
            Engine:ApplyGearChoice(idx)
            self:SafeSetPropagate(frame, false)
            return
        end
        if key == "R" then
            Engine:RerollGearChoices()
            self:SafeSetPropagate(frame, false)
            return
        end
    elseif Engine.state == "GEARCONFIRM" then
        if key == "ENTER" or key == "E" then
            Engine:ResolveGearDecision("equip")
        elseif key == "X" then
            Engine:ResolveGearDecision("xp")
        elseif key == "G" then
            Engine:ResolveGearDecision("gold")
        elseif key == "ESCAPE" then
            Engine:CancelGearDecision()
        end
        self:SafeSetPropagate(frame, false)
        return
    elseif Engine.state == "CHEST" then
        if key == "SPACE" or key == "ENTER" or key == "ESCAPE" then
            Engine:CloseChest()
            self:SafeSetPropagate(frame, false)
            return
        end
    elseif key == "ESCAPE" then
        self:CloseWindow()
        self:SafeSetPropagate(frame, false)
        return
    end

    -- Menus and dialogs are up: keep movement keys away from the game character
    if MOVE_KEYS[key] then
        self:SafeSetPropagate(frame, false)
        return
    end
    self:SafeSetPropagate(frame, true)
end

function UI:HandleKeyUp(frame, key)
    if MOVE_KEYS[key] then
        Engine.keysDown[key] = false
        self:SafeSetPropagate(frame, Engine.state ~= "PLAYING")
        return
    end
    self:SafeSetPropagate(frame, true)
end

function UI:GetCursorOffsetFromArenaCenter()
    if not self.arena or not self.arena:IsVisible() then return nil, nil end
    local scale = self.arena:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    cx, cy = cx / scale, cy / scale
    local ax, ay = self.arena:GetCenter()
    if not ax or not ay then return nil, nil end
    return cx - ax, cy - ay
end

-- Title Screen: Classic WoW Panel with 9 Classes + 8 Races + Loadout Preview
function UI:CreateTitleOverlay()
    local ov = CreateFrame("Frame", nil, self.arena, "BackdropTemplate")
    ov:SetAllPoints()
    ov:SetFrameLevel(self.arena:GetFrameLevel() + 20)
    ApplyPanelBackdrop(ov, 0.05, 0.04, 0.06, 1.0, 0.78, 0.65, 0.32, 1.0)
    self.titleOverlay = ov

    local savedGender = NS.DB and NS.DB.characterGender
    Engine.selectedGender = savedGender == "FEMALE" and "FEMALE" or "MALE"
    if NS.DB then NS.DB.characterGender = Engine.selectedGender end
    local savedZoneByClass = NS.DB and NS.DB.classSelectedZoneIndexes
    Engine.selectedZoneIndex = tonumber(savedZoneByClass and savedZoneByClass[Engine.selectedClassId]) or 1

    local statsLine = ov:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    statsLine:SetPoint("TOP", 0, -14)
    self.titleStatsLine = statsLine

    local classHeader = ov:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    classHeader:SetPoint("TOPLEFT", 20, -40)
    classHeader:SetText("|cffffd1001. Choose Class|r")

    local raceHeader = ov:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    raceHeader:SetPoint("TOPLEFT", 404, -40)
    raceHeader:SetText("|cffffd1002. Choose Race & Racial|r")

    local genderLabel = ov:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    genderLabel:SetPoint("TOPLEFT", 492, -242)
    genderLabel:SetText("Gender:")
    self.genderButtons = {}
    for _, gender in ipairs({ "MALE", "FEMALE" }) do
        local selectedGender = gender
        local label = selectedGender == "MALE" and "Male" or "Female"
        local button = Style.CreateTab(ov, selectedGender == "MALE" and 72 or 78, 24, label, nil, function()
            Engine.selectedGender = selectedGender
            if NS.DB then NS.DB.characterGender = selectedGender end
            self:RefreshLoadoutSelection()
        end)
        button:SetPoint("TOPLEFT", selectedGender == "MALE" and 542 or 618, -239)
        self.genderButtons[selectedGender] = button
    end

    self.classCards = {}
    local cw, ch = 118, 52
    for idx, clsId in ipairs(Data.CLASS_ORDER) do
        local cls = Data.CLASSES[clsId]
        local col = (idx - 1) % 3
        local row = floor((idx - 1) / 3)
        local card = CreateFrame("Button", nil, ov, "BackdropTemplate")
        card:SetSize(cw, ch)
        card:SetPoint("TOPLEFT", 18 + col * (cw + 6), -60 - row * (ch + 6))
        ApplySlotBackdrop(card, 0.09, 0.08, 0.10, 0.95, 0.40, 0.40, 0.45, 0.9)

        local icon = card:CreateTexture(nil, "ARTWORK")
        icon:SetSize(28, 28)
        icon:SetPoint("LEFT", 7, 0)
        if not SetClassIcon(icon, clsId) then
            icon:SetTexture(cls.icon)
            icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end

        local nameFS = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        nameFS:SetPoint("TOPLEFT", icon, "TOPRIGHT", 6, -1)
        nameFS:SetText(cls.name)
        nameFS:SetTextColor(cls.color[1], cls.color[2], cls.color[3])

        local subFS = card:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        subFS:SetPoint("TOPLEFT", nameFS, "BOTTOMLEFT", 0, -2)
        subFS:SetWidth(76)
        subFS:SetHeight(12)
        subFS:SetJustifyH("LEFT")
        subFS:SetWordWrap(false)
        subFS:SetText("")
        card.subFS = subFS

        card:SetScript("OnClick", function()
            Engine.selectedClassId = clsId
            if not Data.IsRaceClassAllowed(clsId, Engine.selectedRaceId) then
                Engine.selectedRaceId = Data.GetFirstRaceForClass(clsId) or "HUMAN"
            end
            local selectedByClass = NS.DB and NS.DB.classSelectedZoneIndexes
            Engine.selectedZoneIndex = tonumber(selectedByClass and selectedByClass[clsId]) or 1
            self:RefreshLoadoutSelection()
        end)
        self.classCards[clsId] = card
    end

    self.raceCards = {}
    local rw, rh = 166, 39
    for idx, raceId in ipairs(Data.RACE_ORDER) do
        local race = Data.RACES[raceId]
        local col = (idx - 1) % 2
        local row = floor((idx - 1) / 2)
        local card = CreateFrame("Button", nil, ov, "BackdropTemplate")
        card:SetSize(rw, rh)
        card:SetPoint("TOPLEFT", 404 + col * (rw + 6), -60 - row * (rh + 5))
        ApplySlotBackdrop(card, 0.09, 0.08, 0.10, 0.95, 0.40, 0.40, 0.45, 0.9)

        local icon = card:CreateTexture(nil, "ARTWORK")
        icon:SetSize(25, 25)
        icon:SetPoint("LEFT", 7, 0)
        icon:SetTexture(GetGenderedRaceIcon(race, Engine.selectedGender))
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        card.raceIcon = icon

        local nameFS = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        nameFS:SetPoint("TOPLEFT", icon, "TOPRIGHT", 6, 0)
        nameFS:SetText(race.name)
        nameFS:SetTextColor(race.color[1], race.color[2], race.color[3])

        local fColor = (race.faction == "Alliance") and "|cff4499ffAlliance|r" or "|cffff4444Horde|r"
        local facFS = card:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        facFS:SetPoint("TOPLEFT", nameFS, "BOTTOMLEFT", 0, -1)
        facFS:SetText(fColor .. " - " .. race.racial.name)

        card:SetScript("OnClick", function()
            if not Data.IsRaceClassAllowed(Engine.selectedClassId, raceId) then return end
            Engine.selectedRaceId = raceId
            self:RefreshLoadoutSelection()
        end)
        self.raceCards[raceId] = card
    end

    -- Use the old loadout details panel for area progression. Class and race
    -- details are available elsewhere; the title screen should foreground
    -- which level the player can enter and what they need to defeat to advance.
    local areaPanel = CreateFrame("Frame", nil, ov, "BackdropTemplate")
    areaPanel:SetSize(724, 108)
    areaPanel:SetPoint("TOP", 0, -272)
    ApplyPanelBackdrop(areaPanel, 0.06, 0.06, 0.08, 0.95, 0.62, 0.52, 0.32, 0.95)
    self.areaPanel = areaPanel

    local areaHeading = areaPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    areaHeading:SetPoint("TOP", 0, -10)
    areaHeading:SetText("|cffffd100Choose Area / Level|r")

    local prevZone = CreateClassicButton(areaPanel, 34, 28, "<", function()
        Engine.selectedZoneIndex = max(1, (Engine.selectedZoneIndex or 1) - 1)
        self:RefreshZoneSelection()
    end)
    prevZone:SetPoint("LEFT", 28, 0)
    self.zoneSelectPrev = prevZone

    local zoneSelectLabel = areaPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    zoneSelectLabel:SetPoint("TOP", 0, -34)
    zoneSelectLabel:SetSize(580, 24)
    zoneSelectLabel:SetJustifyH("CENTER")
    self.zoneSelectLabel = zoneSelectLabel

    local areaProgressText = areaPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    areaProgressText:SetPoint("TOP", zoneSelectLabel, "BOTTOM", 0, -3)
    areaProgressText:SetSize(620, 18)
    areaProgressText:SetJustifyH("CENTER")
    self.areaProgressText = areaProgressText

    local prevDifficulty = CreateClassicButton(areaPanel, 28, 18, "<", function()
        self:ChangeDifficulty(-1)
    end)
    prevDifficulty:SetPoint("TOP", -94, -82)
    self.difficultyPrev = prevDifficulty

    local difficultyLabel = areaPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    difficultyLabel:SetPoint("TOP", 0, -82)
    difficultyLabel:SetSize(150, 18)
    difficultyLabel:SetJustifyH("CENTER")
    self.difficultyLabel = difficultyLabel

    local nextDifficulty = CreateClassicButton(areaPanel, 28, 18, ">", function()
        self:ChangeDifficulty(1)
    end)
    nextDifficulty:SetPoint("TOP", 94, -82)
    self.difficultyNext = nextDifficulty

    local nextZone = CreateClassicButton(areaPanel, 34, 28, ">", function()
        local unlocked = Engine:GetHighestUnlockedZone(Engine.selectedClassId)
        Engine.selectedZoneIndex = min(unlocked, (Engine.selectedZoneIndex or 1) + 1)
        self:RefreshZoneSelection()
    end)
    nextZone:SetPoint("RIGHT", -28, 0)
    self.zoneSelectNext = nextZone

    local playBtn = CreateClassicButton(ov, 210, 34, "Enter Azeroth (Start)", function()
        Engine:ResetRun(Engine.selectedClassId, Engine.selectedRaceId)
    end)
    playBtn:SetPoint("BOTTOM", 0, 42)

    local cb = CreateFrame("CheckButton", nil, ov, "UICheckButtonTemplate")
    cb:SetPoint("BOTTOM", -115, 8)
    cb:SetSize(24, 24)
    local cbText = ov:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cbText:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    cbText:SetText("Show quick-play prompt when boarding a Flight Path")
    cb:SetScript("OnClick", function(selfBtn)
        NS.DB.flightPrompt = selfBtn:GetChecked() and true or false
    end)
    self.flightCheckbox = cb
end

function UI:RefreshLoadoutSelection()
    self:RefreshZoneSelection()
    for gender, button in pairs(self.genderButtons or {}) do
        local label = gender == "MALE" and "Male" or "Female"
        button:SetLabel(label)
        button:SetSelected(gender == Engine.selectedGender)
    end

    for clsId, card in pairs(self.classCards) do
        local cls = Data.CLASSES[clsId]
        local focusId = NS.Trees and NS.Trees:GetFocusId(clsId)
        local focus = focusId and Data.GetClassFocus(clsId, focusId)
        card.subFS:SetText(clsId == Engine.selectedClassId and (focus and focus.name or "No spec yet") or "")
        if clsId == Engine.selectedClassId then
            card:SetBackdropColor(0.34, 0.22, 0.095, 1.0)
            card:SetBackdropBorderColor(0.96, 0.72, 0.25, 1.0)
        else
            card:SetBackdropColor(0.20, 0.13, 0.075, 0.96)
            card:SetBackdropBorderColor(0.52, 0.39, 0.23, 0.95)
        end
    end

    for raceId, card in pairs(self.raceCards) do
        local race = Data.RACES[raceId]
        local allowed = Data.IsRaceClassAllowed(Engine.selectedClassId, raceId)
        card:EnableMouse(allowed)
        card:SetAlpha(allowed and 1 or 0.38)
        if card.raceIcon then
            card.raceIcon:SetTexture(GetGenderedRaceIcon(race, Engine.selectedGender))
        end
        if allowed and raceId == Engine.selectedRaceId then
            card:SetBackdropColor(0.34, 0.22, 0.095, 1.0)
            card:SetBackdropBorderColor(0.96, 0.72, 0.25, 1.0)
        elseif not allowed then
            card:SetBackdropColor(0.08, 0.07, 0.08, 0.8)
            card:SetBackdropBorderColor(0.30, 0.28, 0.30, 0.65)
        else
            card:SetBackdropColor(0.20, 0.13, 0.075, 0.96)
            card:SetBackdropBorderColor(0.52, 0.39, 0.23, 0.95)
        end
    end

    local cls = Data.CLASSES[Engine.selectedClassId] or Data.CLASSES.WARRIOR
    local db = NS.DB or {}
    if self.titleStatsLine then
        local legacyLevel = db.legacyLevel or 1
        local legacyXP = db.legacyXP or 0
        local xpToNext = Engine:GetLegacyXPToNext(legacyLevel)
        local points = NS.Trees:GetPoints(Engine.selectedClassId)
        local owned = NS.Trees:GetOwnedPoints(Engine.selectedClassId)
        self.titleStatsLine:SetText(string.format(
            "Legacy %d (%d/%d XP)  |  %s TP: %d/%d (%d unspent)  |  Gold: %dg  |  Best: %s  |  Wins: %d",
            legacyLevel, legacyXP, xpToNext, cls.name, owned, NS.Trees.MAX_CLASS_POINTS, points,
            db.gold or 0, FormatTime(db.bestTime or 0), db.wins or 0
        ))
    end

end

function UI:RefreshZoneSelection()
    local classId = Engine.selectedClassId or "WARRIOR"
    local unlocked = Engine:GetHighestUnlockedZone(classId)
    local zoneIndex = floor(tonumber(Engine.selectedZoneIndex) or 1)
    zoneIndex = min(unlocked, max(1, zoneIndex))
    Engine.selectedZoneIndex = zoneIndex
    if NS.DB then
        NS.DB.selectedZoneIndex = zoneIndex
        NS.DB.classSelectedZoneIndexes = NS.DB.classSelectedZoneIndexes or {}
        NS.DB.classSelectedZoneIndexes[classId] = zoneIndex
    end

    local zone = Data.ZONES[zoneIndex] or Data.ZONES[1]
    if self.zoneSelectLabel then
        self.zoneSelectLabel:SetText(string.format("|cffffd100Level %d/%d:|r %s", zoneIndex, #Data.ZONES,
            GetZoneDisplayName(zone, Engine.selectedRaceId)))
    end
    if self.areaProgressText then
        local class = Data.CLASSES[classId]
        local unlockedText = string.format("Unlocked for %s: %d / %d", class and class.name or classId, unlocked, #Data.ZONES)
        local boss = GetZoneBoss(zone, Engine.selectedRaceId)
        local advanceText
        if zoneIndex < #Data.ZONES then
            advanceText = string.format("Defeat %s after 5 minutes with %s to unlock the next area.",
                boss and boss.name or "the area boss", class and class.name or classId)
        else
            advanceText = "Final area — defeat its boss to clear the campaign."
        end
        self.areaProgressText:SetText(unlockedText .. "  |  " .. advanceText)
    end
    if self.zoneSelectPrev then
        if zoneIndex > 1 then self.zoneSelectPrev:Enable() else self.zoneSelectPrev:Disable() end
    end
    if self.zoneSelectNext then
        if zoneIndex < unlocked then self.zoneSelectNext:Enable() else self.zoneSelectNext:Disable() end
    end

    local difficultyOrder = Data.DIFFICULTY_ORDER or { "NORMAL" }
    local difficultyId = NS.DB and NS.DB.selectedDifficulty or "NORMAL"
    local difficultyIndex = 1
    for index, id in ipairs(difficultyOrder) do
        if id == difficultyId then
            difficultyIndex = index
            break
        end
    end
    difficultyId = difficultyOrder[difficultyIndex] or "NORMAL"
    if NS.DB then NS.DB.selectedDifficulty = difficultyId end
    Engine.selectedDifficultyId = difficultyId
    local difficulty = Data.DIFFICULTIES[difficultyId] or Data.DIFFICULTIES.NORMAL
    if self.difficultyLabel then
        self.difficultyLabel:SetText("Difficulty: " .. difficulty.name)
    end
    if self.difficultyPrev then
        if difficultyIndex > 1 then self.difficultyPrev:Enable() else self.difficultyPrev:Disable() end
    end
    if self.difficultyNext then
        if difficultyIndex < #difficultyOrder then self.difficultyNext:Enable() else self.difficultyNext:Disable() end
    end
    self:UpdateZoneAppearance(zone, true, zoneIndex)
end

function UI:ChangeDifficulty(direction)
    local order = Data.DIFFICULTY_ORDER or { "NORMAL" }
    local currentId = NS.DB and NS.DB.selectedDifficulty or "NORMAL"
    local currentIndex = 1
    for index, id in ipairs(order) do
        if id == currentId then
            currentIndex = index
            break
        end
    end
    local newIndex = max(1, min(#order, currentIndex + direction))
    local newId = order[newIndex] or "NORMAL"
    if NS.DB then NS.DB.selectedDifficulty = newId end
    Engine.selectedDifficultyId = newId
    self:RefreshZoneSelection()
end

function UI:SetMenuTab(activeId)
    for id, button in pairs(self.menuTabButtons or {}) do
        button:SetSelected(id == activeId)
    end
end

function UI:OpenMenuTab(tabId)
    if tabId == "adventure" then
        self:ShowTitleScreen()
    elseif tabId == "talents" then
        self:ShowArmory()
    elseif tabId == "honor" then
        self:ShowHonor()
    elseif tabId == "leaderboard" and NS.Leaderboard then
        NS.Leaderboard:Open(self)
    end
    self:SetMenuTab(tabId)
end

function UI:ShowTitleScreen()
    Engine.state = "TITLE"
    self.characterPanelPausedRun = nil
    Engine.keysDown = {}
    Engine.mouseHeld = false
    self:ReleaseAllPooled()
    self:HideModals()
    if self.armoryOverlay then self.armoryOverlay:Hide() end
    if self.honorOverlay then self.honorOverlay:Hide() end
    if NS.Leaderboard and NS.Leaderboard.panel then NS.Leaderboard.panel:Hide() end
    if self.header then self.header:Hide() end
    if self.footer then self.footer:Hide() end
    if self.resBG then self.resBG:Hide() end
    if self.playerFrame then self.playerFrame:Hide() end
    if self.impIcon then self.impIcon:Hide() end
    if self.titleStatsLine then self.titleStatsLine:Hide() end
    if self.menuTabBar then self.menuTabBar:Show() end
    if self.headerRibbon then self.headerRibbon:Hide() end
    if self.ribbonText then self.ribbonText:Hide() end
    self:SetMenuTab("adventure")
    self.titleOverlay:Show()

    local db = NS.DB or {}
    self.flightCheckbox:SetChecked(db.flightPrompt ~= false)
    self:RefreshLoadoutSelection()
    self.pauseBtn:SetText("Pause")
    self:UpdateHeaderButtons()
    self.bossBar:Hide()
    self.auraTex:Hide()
    self:UpdateZoneAppearance(Data.ZONES[Engine.selectedZoneIndex] or Data.ZONES[1], true, Engine.selectedZoneIndex)
end

-- Armory: persistent class talents only. Armor is collected during a run.
function UI:CreateArmoryOverlay()
    local ov = CreateFrame("Frame", nil, self.arena, "BackdropTemplate")
    ov:SetAllPoints()
    ov:SetFrameLevel(self.arena:GetFrameLevel() + 22)
    ApplyPanelBackdrop(ov, 0.05, 0.04, 0.06, 0.96, 0.78, 0.65, 0.32, 1.0)
    ov:Hide()
    self.armoryOverlay = ov

    local h1 = ov:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    h1:SetPoint("TOP", 0, -14)
    h1:SetText("|cffffd100ARMORY: CLASS TALENTS|r")

    local goldIcon = ov:CreateTexture(nil, "ARTWORK")
    goldIcon:SetTexture("Interface\\MoneyFrame\\UI-GoldIcon")
    goldIcon:SetSize(14, 14)
    goldIcon:SetPoint("TOP", -56, -38)

    local goldFS = ov:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    goldFS:SetPoint("LEFT", goldIcon, "RIGHT", 4, 0)
    self.armoryGoldText = goldFS

end

function UI:SwitchArmoryTab(tab)
    self.activeArmoryTab = "trees"
    if self.treePanel then
        self.treePanel:Show()
        NS.Trees:Refresh()
    end
    self:RefreshArmory()
end

function UI:RefreshArmory()
    local db = NS.DB
    self.armoryGoldText:SetText("|cffffd100Available Gold: " .. (db.gold or 0) .. "g|r")
end

function UI:ShowArmory()
    self.titleOverlay:Hide()
    if self.honorOverlay then self.honorOverlay:Hide() end
    if NS.Leaderboard and NS.Leaderboard.panel then NS.Leaderboard.panel:Hide() end
    self.armoryOverlay:Show()
    self:SwitchArmoryTab(self.activeArmoryTab or "trees")
    self:SetMenuTab("talents")
end

function UI:CreateHonorOverlay()
    local ov = CreateFrame("Frame", nil, self.arena, "BackdropTemplate")
    ov:SetAllPoints()
    ov:SetFrameLevel(self.arena:GetFrameLevel() + 23)
    ApplyPanelBackdrop(ov, 0.05, 0.04, 0.06, 0.96, 0.78, 0.65, 0.32, 1.0)
    ov:Hide()
    self.honorOverlay = ov

    local title = ov:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -30)
    title:SetText("|cffffd100HONOR|r")

    local total = ov:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    total:SetPoint("TOP", title, "BOTTOM", 0, -18)
    self.honorTotalText = total

    local description = ov:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    description:SetPoint("TOP", total, "BOTTOM", 0, -10)
    description:SetText("Earn Honor by defeating surprise PvP challengers during a run.")

end

function UI:RefreshHonor()
    if not self.honorTotalText then return end
    local db = NS.DB or {}
    self.honorTotalText:SetText(string.format("Honor: |cffffd100%d|r", db.honor or 0))
end

function UI:ShowHonor()
    self.titleOverlay:Hide()
    self.armoryOverlay:Hide()
    if NS.Leaderboard and NS.Leaderboard.panel then NS.Leaderboard.panel:Hide() end
    self.honorOverlay:Show()
    self:RefreshHonor()
    self:SetMenuTab("honor")
end

function UI:CreateCharacterPanel()
    local panel = CreateFrame("Frame", nil, self.mainFrame, "ButtonFrameTemplate")
    panel:SetSize(760, 570)
    -- Keep the panel below the fixed run HUD; centering it in the entire
    -- window places its title bar underneath the addon's header.
    panel:SetPoint("TOP", self.mainFrame, "TOP", 0, -120)
    panel:SetFrameLevel(self.mainFrame:GetFrameLevel() + 30)
    panel:Hide()
    self.characterPanel = panel

    if panel.TitleText then panel.TitleText:Hide() end
    local titleLayer = CreateFrame("Frame", nil, panel)
    titleLayer:SetAllPoints(panel)
    titleLayer:SetFrameLevel(panel:GetFrameLevel() + 10)
    local title = titleLayer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", panel, "TOP", 0, -31)
    title:SetText("Character")
    self.characterPanelTitle = title
    self.characterClassIcon = CreateTemplateClassPortrait(panel)
    local close = panel.CloseButton
    if close then
        close:SetScript("OnClick", function() self:ToggleCharacterPanel() end)
    end

    local identity = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    identity:SetPoint("TOP", panel, "TOP", 0, -49)
    identity:SetSize(560, 20)
    identity:SetWordWrap(false)
    identity:SetJustifyH("CENTER")
    self.characterIdentityText = identity

    local paperDoll = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    paperDoll:SetSize(474, 458)
    paperDoll:SetPoint("TOPLEFT", 14, -78)
    ApplySlotBackdrop(paperDoll, 0.025, 0.022, 0.02, 0.98, 0.45, 0.34, 0.2, 0.95)
    self.characterPaperDoll = paperDoll

    local avatar = CreateFrame("Frame", nil, paperDoll, "BackdropTemplate")
    avatar:SetSize(170, 170)
    avatar:SetPoint("CENTER", paperDoll, "CENTER", 0, 30)
    ApplySlotBackdrop(avatar, 0.025, 0.022, 0.02, 0.98, 0.72, 0.58, 0.30, 1)
    local racePortrait = avatar:CreateTexture(nil, "ARTWORK")
    racePortrait:SetPoint("TOPLEFT", 5, -5)
    racePortrait:SetPoint("BOTTOMRIGHT", -5, 5)
    racePortrait:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    MakeCircularMask(avatar, racePortrait)
    self.characterRacePortrait = racePortrait

    local classBadge = CreateFrame("Frame", nil, avatar, "BackdropTemplate")
    classBadge:SetSize(42, 42)
    classBadge:SetPoint("BOTTOMRIGHT", -3, 2)
    ApplySlotBackdrop(classBadge, 0.02, 0.02, 0.02, 1, 0.72, 0.58, 0.30, 1)
    local classBadgeIcon = classBadge:CreateTexture(nil, "ARTWORK")
    classBadgeIcon:SetPoint("TOPLEFT", 3, -3)
    classBadgeIcon:SetPoint("BOTTOMRIGHT", -3, 3)
    classBadgeIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    self.characterModelClassBadge = classBadgeIcon

    local modelCaption = paperDoll:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    modelCaption:SetPoint("TOP", avatar, "BOTTOM", 0, -8)
    modelCaption:SetText("SELECTED AVATAR · GEAR SHOWN IN SLOTS")
    self.characterModelCaption = modelCaption

    local emptySlotTextures = {
        head = "Head", shoulders = "Shoulder", chest = "Chest", wrists = "Wrist",
        hands = "Hands", waist = "Waist", legs = "Legs", feet = "Feet",
        mainHand = "MainHand", offHand = "SecondaryHand", ring1 = "Finger", ring2 = "Finger",
        ranged = "Ranged",
        trinket1 = "Trinket", trinket2 = "Trinket",
    }
    local slotColumns = {
        head = { side = "left", row = 1 }, shoulders = { side = "left", row = 2 },
        chest = { side = "left", row = 3 }, wrists = { side = "left", row = 4 },
        hands = { side = "left", row = 5 }, mainHand = { side = "left", row = 6 }, ring1 = { side = "left", row = 7 },
        ranged = { side = "left", row = 8 },
        waist = { side = "right", row = 1 }, legs = { side = "right", row = 2 },
        feet = { side = "right", row = 3 }, offHand = { side = "right", row = 4 },
        ring2 = { side = "right", row = 5 }, trinket1 = { side = "right", row = 6 }, trinket2 = { side = "right", row = 7 },
    }

    self.characterGearRows = {}
    for _, slotDef in ipairs(Data.GEAR_SLOTS) do
        local layout = slotColumns[slotDef.id] or { side = "left", row = 1 }
        local button = CreateFrame("Button", nil, paperDoll, "BackdropTemplate")
        button:SetSize(42, 42)
        if layout.side == "left" then
            button:SetPoint("TOPLEFT", 10, -30 - (layout.row - 1) * 52)
        else
            button:SetPoint("TOPRIGHT", -10, -30 - (layout.row - 1) * 52)
        end
        ApplySlotBackdrop(button, 0.035, 0.032, 0.03, 0.96, 0.42, 0.34, 0.23, 0.95)

        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetPoint("TOPLEFT", 3, -3)
        icon:SetPoint("BOTTOMRIGHT", -3, 3)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local label = paperDoll:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        label:SetText(slotDef.label)
        if layout.side == "left" then
            label:SetPoint("LEFT", button, "RIGHT", 4, 0)
            label:SetWidth(72)
            label:SetJustifyH("LEFT")
        else
            label:SetPoint("RIGHT", button, "LEFT", -4, 0)
            label:SetWidth(72)
            label:SetJustifyH("RIGHT")
        end

        local rowData = {
            box = button, icon = icon, label = label,
            slot = slotDef, emptyIcon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-" .. (emptySlotTextures[slotDef.id] or "Chest"),
        }
        button:SetScript("OnEnter", function(selfButton)
            local item = selfButton.item
            GameTooltip:SetOwner(selfButton, "ANCHOR_RIGHT")
            if item then
                local quality = Data.GetRankQuality(item.quality)
                GameTooltip:AddLine(quality.hex .. item.name .. "|r")
                local subline = item.isStarterWeapon and ("Starter " .. rowData.slot.label)
                    or (item.setTier ~= nil and ("T" .. item.setTier .. " " .. rowData.slot.label .. " - " .. item.setName)
                    or (quality.name .. " " .. rowData.slot.label .. " - World Drop"))
                GameTooltip:AddLine(subline, 0.85, 0.85, 0.85)
                GameTooltip:AddLine(item.desc, 1, 0.95, 0.82, true)
                if item.setTier ~= nil and Engine.run then
                    local count = (Engine.run.gearSetCounts and Engine.run.gearSetCounts[item.setTier]) or 0
                    GameTooltip:AddLine(Data.GetSetBonusDescription(Engine.run.classId, item.setTier, Engine.run.focusId, count), 1, 0.82, 0.3, true)
                end
            else
                GameTooltip:AddLine("Empty " .. rowData.slot.label, 0.65, 0.65, 0.65)
                GameTooltip:AddLine("Find gear during the run to equip this slot.", 0.85, 0.82, 0.75, true)
            end
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function() GameTooltip:Hide() end)
        self.characterGearRows[slotDef.id] = rowData
    end

    local statsPanel = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    statsPanel:SetSize(236, 458)
    statsPanel:SetPoint("TOPRIGHT", -14, -78)
    ApplySlotBackdrop(statsPanel, 0.055, 0.04, 0.025, 0.98, 0.45, 0.34, 0.2, 0.95)

    local statsTitle = statsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    statsTitle:SetPoint("TOPLEFT", 12, -12)
    statsTitle:SetText("General")
    self.characterStatsTitle = statsTitle

    local statsRule = statsPanel:CreateTexture(nil, "ARTWORK")
    statsRule:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Divider")
    statsRule:SetPoint("TOPLEFT", 6, -32)
    statsRule:SetPoint("TOPRIGHT", -6, -32)
    statsRule:SetHeight(20)

    local statsScroll = CreateFrame("ScrollFrame", nil, statsPanel, "UIPanelScrollFrameTemplate")
    statsScroll:SetPoint("TOPLEFT", 8, -42)
    statsScroll:SetPoint("BOTTOMRIGHT", -26, 12)
    local statsContent = CreateFrame("Frame", nil, statsScroll)
    statsContent:SetSize(188, 430)
    statsScroll:SetScrollChild(statsContent)

    local stats = statsContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    stats:SetPoint("TOPLEFT", 0, 0)
    stats:SetWidth(184)
    stats:SetJustifyH("LEFT")
    stats:SetJustifyV("TOP")
    self.characterStatsScroll = statsScroll
    self.characterStatsContent = statsContent
    self.characterStatsText = stats
end

function UI:ToggleCharacterPanel()
    if not self.characterPanel or not Engine.run then return end
    if Engine.state ~= "PLAYING" and Engine.state ~= "PAUSED" then return end
    if self.characterPanel:IsShown() then
        self.characterPanel:Hide()
        local resumeRun = self.characterPanelPausedRun
        self.characterPanelPausedRun = nil
        if resumeRun and Engine.state == "PAUSED" then
            Engine:ResumeGame()
        elseif Engine.state == "PAUSED" then
            self:ShowPauseModal("Paused")
        end
    else
        local wasPlaying = Engine.state == "PLAYING"
        if wasPlaying then
            Engine:PauseGame("Paused for Character")
            self.characterPanelPausedRun = true
        else
            self.characterPanelPausedRun = false
        end
        if self.msgModal then self.msgModal:Hide() end
        self:RefreshCharacterPanel()
        self.characterPanel:Show()
    end
end

function UI:UpdateCharacterButton()
    if not self.characterBtn then return end
    if Engine.run and (Engine.state == "PLAYING" or Engine.state == "PAUSED") then
        self.characterBtn:Show()
    else
        self.characterBtn:Hide()
    end
end

function UI:UpdateHeaderButtons()
    local canPause = Engine.state == "PLAYING" or Engine.state == "PAUSED"
    local hasRun = Engine.run ~= nil and Engine.state ~= "TITLE"
    if self.pauseBtn then
        if canPause then self.pauseBtn:Show() else self.pauseBtn:Hide() end
    end
    if self.homeBtn then
        if hasRun then self.homeBtn:Show() else self.homeBtn:Hide() end
    end
    self:UpdateCharacterButton()
end

function UI:RefreshBankedRewardButton()
    local button = self.bankedRewardBtn
    if not button then return end
    local rewards = Engine.run and Engine.run.bankedRewards or {}
    local count = #rewards
    button.countText:SetText(count > 0 and tostring(count) or "")
    if Engine.run and Engine.state == "PLAYING" and count > 0 then
        button:Show()
    else
        button:Hide()
    end
end

function UI:RefreshCharacterPanel()
    local run = Engine.run
    if not run then return end
    local class = Data.CLASSES[run.classId]
    local race = Data.RACES[run.raceId]
    local gender = run.gender == "FEMALE" and "FEMALE" or "MALE"
    self.characterPanelTitle:SetText("Character")
    if self.characterIdentityText then
        self.characterIdentityText:SetText(string.format("Level %d  ·  %s %s  ·  %s",
            run.level, gender == "FEMALE" and "Female" or "Male",
            race and race.name or "Adventurer", class.name))
    end
    if not SetClassIcon(self.characterClassIcon, run.classId) then
        self.characterClassIcon:SetTexture(class.icon)
        self.characterClassIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    self.characterRacePortrait:SetTexture(GetGenderedRaceIcon(race, gender))
    if not SetClassIcon(self.characterModelClassBadge, run.classId) then
        self.characterModelClassBadge:SetTexture(class.icon)
        self.characterModelClassBadge:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end

    for slotId, row in pairs(self.characterGearRows) do
        local itemId = run.gear[slotId]
        local item = itemId and Data.GEAR_ITEMS[itemId]
        if item then
            row.box.item = item
            local quality = Data.GetRankQuality(item.quality)
            row.icon:SetTexture(Data.GetGearItemIcon(run.classId, item))
            row.icon:Show()
            row.icon:SetAlpha(1)
            row.box:SetBackdropBorderColor(quality.color[1], quality.color[2], quality.color[3], 1)
        else
            row.box.item = nil
            row.icon:SetTexture(row.emptyIcon)
            row.icon:Show()
            row.icon:SetAlpha(0.52)
            row.box:SetBackdropBorderColor(0.32, 0.30, 0.28, 0.9)
        end
    end

    local focus = run.focus
    local attrLine = string.format("STR %d   AGI %d   STA %d\nINT %d   SPI %d",
        floor(Engine:GetAttribute("strength") + 0.5), floor(Engine:GetAttribute("agility") + 0.5),
        floor(Engine:GetAttribute("stamina") + 0.5), floor(Engine:GetAttribute("intellect") + 0.5),
        floor(Engine:GetAttribute("spirit") + 0.5))
    local role = focus and focus.roleLabel or "Unfocused"
    local priority = focus and table.concat(focus.statPriority or {}, " > ") or "Talent points choose your focus"
    local shieldLine = (run.player.shield or 0) > 0 and string.format("\nBarrier: %d", floor(run.player.shield + 0.5)) or ""
    self.characterStatsText:SetText(string.format(
        "|cffffd100Role & Focus|r\n%s\n%s\nPriority: %s\n\n|cffffd100Attributes|r\n%s\n\n|cffffd100Combat|r\nHealth: %d / %d%s\n%s: %d / %d\nDamage: x%.2f\nArmor: %.1f   Crit: %.1f%%\nReduction: %.1f%%\nHealing: x%.2f\nRegen: %.1f / sec\nMove Speed: %.0f\n\n|cffffd100Run Bonuses|r\nPickup: %.0f   Area: %.2fx\nXP: %.2fx   Gold: %.2fx\nLuck: %.0f%%\n\n|cffffd100Equipment|r\nSkills: %d / %d\nGear: %d / %d",
        class.name, role, priority, attrLine,
        floor(run.player.hp + 0.5), floor(run.player.maxHP), shieldLine,
        string.upper(string.sub(run.res.kind, 1, 1)) .. string.sub(run.res.kind, 2),
        floor(run.res.cur + 0.5), floor(run.res.max + 0.5), Engine:GetDamageMult(),
        Engine:GetArmor(), Engine:GetCritChance() * 100, Engine:GetDamageReduction() * 100,
        Engine:GetHealingMult(), Engine:GetRegen(), Engine:GetMoveSpeed(),
        Engine:GetPickupRadius(), Engine:GetAreaMult(), Engine:GetXPMult(), Engine:GetGoldMult(), Engine:GetLuck() * 100,
        #run.weaponOrder, Data.MAX_WEAPONS, (function() local n = 0; for _ in pairs(run.gear) do n = n + 1 end; return n end)(), #Data.GEAR_SLOTS
    ))
    if self.characterStatsContent then
        self.characterStatsContent:SetHeight(max(430, self.characterStatsText:GetStringHeight() + 12))
    end
end

-- Level-Up Modal (Classic Dialog + Quality Borders)
function UI:CreateLevelUpModal()
    local modal = CreateFrame("Frame", nil, self.arena, "BasicFrameTemplateWithInset")
    modal:SetSize(646, 304)
    modal:SetPoint("CENTER")
    modal:SetFrameLevel(self.arena:GetFrameLevel() + 25)
    AddModalCloseButton(modal, function() Engine:DeferLevelUpReward("spell") end)
    modal:Hide()
    self.levelUpModal = modal

    if modal.TitleText then
        modal.TitleText:SetText("Choose Upgrade")
        self.levelUpTitle = modal.TitleText
    else
        local title = modal:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOP", 0, -12)
        title:SetText("Choose Upgrade")
        self.levelUpTitle = title
    end

    self.levelUpCards = {}
    local cw, ch = 192, 212
    for i = 1, 3 do
        local card = CreateFrame("Button", nil, modal, "BackdropTemplate")
        card:SetSize(cw, ch)
        card:SetPoint("CENTER", (i - 2) * (cw + 12), -8)
        ApplySlotBackdrop(card, 0.08, 0.07, 0.10, 0.96, 0.65, 0.55, 0.30, 1.0)

        local keyBadge = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        keyBadge:SetPoint("TOPLEFT", 8, -8)
        keyBadge:SetText("|cffaaaaaa[" .. i .. "]|r")

        local tagFS = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        tagFS:SetPoint("TOP", 0, -78)

        local icon = card:CreateTexture(nil, "ARTWORK")
        icon:SetSize(40, 40)
        icon:SetPoint("TOP", 0, -20)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local nameFS = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        nameFS:SetPoint("TOP", tagFS, "BOTTOM", 0, -4)
        nameFS:SetWidth(cw - 16)

        local descFS = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        descFS:SetPoint("TOPLEFT", 12, -124)
        descFS:SetPoint("BOTTOMRIGHT", -12, 12)
        descFS:SetJustifyH("CENTER")
        descFS:SetJustifyV("TOP")

        card:SetScript("OnEnter", function(selfCard)
            selfCard:SetBackdropColor(0.18, 0.14, 0.09, 1.0)
        end)
        card:SetScript("OnLeave", function(selfCard)
            selfCard:SetBackdropColor(0.08, 0.07, 0.10, 0.96)
        end)
        card:SetScript("OnClick", function()
            if Engine.run and Engine.run.currentChoices and Engine.run.currentChoices[i] then
                Engine:ApplyChoice(Engine.run.currentChoices[i])
            end
        end)

        self.levelUpCards[i] = { frame = card, tagFS = tagFS, icon = icon, nameFS = nameFS, descFS = descFS }
    end
end

function UI:ShowLevelUpModal(choices)
    self:HideModals()
    local rewardLevel = Engine.run.currentLevelUpLevel or Engine.run.level
    self.levelUpTitle:SetText("Choose Upgrade - Level " .. rewardLevel)
    for i = 1, 3 do
        local slot = self.levelUpCards[i]
        local c = choices[i]
        if c then
            local q = c.quality or Data.QUALITY[1]
            slot.frame:Show()
            slot.icon:SetTexture(c.icon)
            slot.nameFS:SetText(q.hex .. c.name .. "|r")
            slot.tagFS:SetText(c.tag or "")
            slot.descFS:SetText(c.desc or "")
            slot.frame:SetBackdropBorderColor(q.color[1], q.color[2], q.color[3], 1.0)
        else
            slot.frame:Hide()
        end
    end
    if NS.Filter then NS.Filter:UpdateReroll() end
    self.levelUpModal:Show()
end

function UI:CreateGearUpModal()
    local modal = CreateFrame("Frame", nil, self.arena, "BasicFrameTemplateWithInset")
    modal:SetSize(646, 342)
    modal:SetPoint("CENTER")
    modal:SetFrameLevel(self.arena:GetFrameLevel() + 26)
    AddModalCloseButton(modal, function() Engine:DeferLevelUpReward("gear") end)
    modal:Hide()
    self.gearUpModal = modal

    if modal.TitleText then
        modal.TitleText:SetText("Choose Gear")
        self.gearUpTitle = modal.TitleText
    else
        local title = modal:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOP", 0, -12)
        title:SetText("Choose Gear")
        self.gearUpTitle = title
    end

    self.gearUpCards = {}
    local cw, ch = 192, 220
    for i = 1, 3 do
        local card = CreateFrame("Button", nil, modal, "BackdropTemplate")
        card:SetSize(cw, ch)
        card:SetPoint("CENTER", (i - 2) * (cw + 12), 0)
        ApplySlotBackdrop(card, 0.08, 0.07, 0.10, 0.96, 0.65, 0.55, 0.30, 1.0)

        local keyBadge = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        keyBadge:SetPoint("TOPLEFT", 8, -7)
        keyBadge:SetText("|cffaaaaaa[" .. i .. "]|r")

        local icon = card:CreateTexture(nil, "ARTWORK")
        icon:SetSize(40, 40)
        icon:SetPoint("TOP", 0, -16)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local tagFS = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        tagFS:SetPoint("TOP", 0, -70)
        local nameFS = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        nameFS:SetPoint("TOP", tagFS, "BOTTOM", 0, -3)
        nameFS:SetWidth(cw - 16)
        local descFS = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        descFS:SetPoint("TOPLEFT", 10, -112)
        descFS:SetPoint("BOTTOMRIGHT", -10, 46)
        descFS:SetJustifyH("LEFT")
        descFS:SetJustifyV("TOP")

        local equippedIcon = card:CreateTexture(nil, "ARTWORK")
        equippedIcon:SetSize(28, 28)
        equippedIcon:SetPoint("BOTTOMLEFT", 8, 8)
        equippedIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        local equippedFS = card:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        equippedFS:SetPoint("TOPLEFT", equippedIcon, "TOPRIGHT", 5, -1)
        equippedFS:SetPoint("BOTTOMRIGHT", -8, 5)
        equippedFS:SetJustifyH("LEFT")
        equippedFS:SetJustifyV("MIDDLE")

        card:SetScript("OnEnter", function(selfCard)
            selfCard:SetBackdropColor(0.18, 0.14, 0.09, 1.0)
            local choice = selfCard.choice
            if choice then
                GameTooltip:SetOwner(selfCard, "ANCHOR_RIGHT")
                GameTooltip:AddLine((choice.quality and choice.quality.hex or "|cffffffff") .. choice.name .. "|r")
                if choice.desc and choice.desc ~= "" then
                    GameTooltip:AddLine(choice.desc, 0.9, 0.9, 0.9, true)
                end
                if choice.equipped then
                    local equipped = choice.equipped
                    GameTooltip:AddLine("Currently equipped: " .. equipped.quality.hex .. equipped.name .. "|r")
                    if equipped.desc and equipped.desc ~= "" then
                        GameTooltip:AddLine(equipped.desc, 0.7, 0.7, 0.7, true)
                    end
                else
                    GameTooltip:AddLine("Currently equipped: Empty", 0.7, 0.7, 0.7)
                end
                local item = choice.gearId and Data.GEAR_ITEMS[choice.gearId]
                if item and item.setTier ~= nil and Engine.run then
                    local count = (Engine.run.gearSetCounts and Engine.run.gearSetCounts[item.setTier]) or 0
                    GameTooltip:AddLine(Data.GetSetBonusDescription(Engine.run.classId, item.setTier, Engine.run.focusId, count + 1), 1, 0.82, 0.3, true)
                end
                GameTooltip:Show()
            end
        end)
        card:SetScript("OnLeave", function(selfCard)
            selfCard:SetBackdropColor(0.08, 0.07, 0.10, 0.96)
            GameTooltip:Hide()
        end)
        card:SetScript("OnClick", function()
            if Engine.run and Engine.run.gearChoices and Engine.run.gearChoices[i] then
                Engine:ApplyGearChoice(i)
            end
        end)
        self.gearUpCards[i] = {
            frame = card, tagFS = tagFS, icon = icon, nameFS = nameFS,
            descFS = descFS, equippedIcon = equippedIcon, equippedFS = equippedFS,
        }
    end

    local reroll = CreateClassicButton(modal, 170, 24, "Gear Reroll", function()
        Engine:RerollGearChoices()
    end)
    reroll:SetPoint("BOTTOM", 0, 10)
    self.gearRerollBtn = reroll
end

function UI:ShowGearUpModal(choices)
    self:HideModals()
    self.gearUpTitle:SetText("Review Gear - Level " .. Engine.run.currentLevelUpLevel)
    for i = 1, 3 do
        local slot = self.gearUpCards[i]
        local choice = choices[i]
        slot.frame.choice = choice
        if choice then
            local quality = choice.quality or Data.QUALITY[1]
            slot.frame:Show()
            slot.icon:SetTexture(choice.icon)
            slot.nameFS:SetText(quality.hex .. choice.name .. "|r")
            slot.tagFS:SetText(choice.tag or "")
            slot.descFS:SetText(choice.desc or "")
            slot.frame:SetBackdropBorderColor(quality.color[1], quality.color[2], quality.color[3], 1)
            if choice.equipped then
                slot.equippedIcon:SetTexture(choice.equipped.icon)
                slot.equippedIcon:SetAlpha(1)
                slot.equippedFS:SetText("Currently equipped:\n" .. choice.equipped.quality.hex .. choice.equipped.name .. "|r")
            else
                slot.equippedIcon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
                slot.equippedIcon:SetAlpha(0.45)
                slot.equippedFS:SetText("Currently equipped: Empty")
            end
        else
            slot.frame:Hide()
        end
    end
    local rerollCost = Engine:GetRerollCost()
    self.gearRerollBtn:SetText("Gear Reroll (R): " .. rerollCost .. "g")
    if Engine:GetSpendableGold() >= rerollCost then self.gearRerollBtn:Enable() else self.gearRerollBtn:Disable() end
    self.gearUpModal:Show()
end

function UI:CreateGearConfirmModal()
    local modal = CreateFrame("Frame", nil, self.arena, "BasicFrameTemplateWithInset")
    modal:SetSize(520, 450)
    modal:SetPoint("CENTER")
    modal:SetFrameLevel(self.arena:GetFrameLevel() + 30)
    AddModalCloseButton(modal, function() Engine:CancelGearDecision() end)
    modal:Hide()
    self.gearConfirmModal = modal

    if modal.TitleText then
        modal.TitleText:SetText("Equip this item?")
        self.gearConfirmTitle = modal.TitleText
    else
        local title = modal:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOP", 0, -12)
        title:SetText("Equip this item?")
        self.gearConfirmTitle = title
    end

    local icon = modal:CreateTexture(nil, "ARTWORK")
    icon:SetSize(64, 64)
    icon:SetPoint("TOP", 0, -42)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    self.gearConfirmIcon = icon

    local name = modal:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    name:SetPoint("TOP", icon, "BOTTOM", 0, -6)
    name:SetWidth(450)
    name:SetJustifyH("CENTER")
    self.gearConfirmName = name

    local details = modal:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    details:SetPoint("TOP", modal, "TOP", 0, -132)
    details:SetSize(480, 82)
    details:SetJustifyH("CENTER")
    details:SetJustifyV("TOP")
    details:SetWordWrap(true)
    self.gearConfirmDetails = details

    local equip = CreateClassicButton(modal, 105, 28, "Equip", function()
        Engine:ResolveGearDecision("equip")
    end)
    equip:SetPoint("BOTTOMLEFT", 15, 20)
    self.gearConfirmEquip = equip
    local xp = CreateClassicButton(modal, 105, 28, "Scrap for XP", function()
        Engine:ResolveGearDecision("xp")
    end)
    xp:SetPoint("LEFT", equip, "RIGHT", 7, 0)
    self.gearConfirmXP = xp
    local gold = CreateClassicButton(modal, 105, 28, "Scrap for Gold", function()
        Engine:ResolveGearDecision("gold")
    end)
    gold:SetPoint("LEFT", xp, "RIGHT", 7, 0)
    self.gearConfirmGold = gold
    local back = CreateClassicButton(modal, 105, 28, "Back", function()
        Engine:CancelGearDecision()
    end)
    back:SetPoint("LEFT", gold, "RIGHT", 7, 0)
    self.gearConfirmBack = back
end

function UI:ShowGearConfirmModal(choice, fromWorldDrop)
    self:HideModals()
    local quality = choice.quality or Data.QUALITY[1]
    self.gearConfirmTitle:SetText(fromWorldDrop and "New Gear Found" or "Equip this item?")
    self.gearConfirmIcon:SetTexture(choice.icon)
    self.gearConfirmName:SetText(quality.hex .. choice.name .. "|r")
    local slotText = choice.tag or "Gear"
    local equippedText = choice.equipped and (choice.equipped.quality.hex .. choice.equipped.name .. "|r") or "Empty"
    local equippedDesc = choice.equipped and choice.equipped.desc or "No item is equipped in this slot."
    local replacesText = choice.replacesItem and ("\nAlso removes: "
        .. Data.GetRankQuality(choice.replacesItem.quality, false).hex .. choice.replacesItem.name .. "|r") or ""
    self.gearConfirmDetails:SetText(string.format(
        "%s\n\nCurrently equipped: %s\n%s%s\n\n%s\nChoose: Equip, scrap for XP (+%d), or scrap for Gold (+%dg).\n[E] Equip  [X] XP  [G] Gold  [Esc] Back",
        slotText, equippedText, equippedDesc or "", replacesText, choice.desc or "",
        choice.salvageXP or 3, choice.salvageGold or 1
    ))
    self.gearConfirmBack:SetText(fromWorldDrop and "Save for Later" or "Back")
    self.gearConfirmBack:SetScript("OnClick", function()
        if fromWorldDrop then Engine:BankPendingGearDecision() else Engine:CancelGearDecision() end
    end)
    self.gearConfirmModal:Show()
end

-- Chest Modal
function UI:CreateChestModal()
    local modal = CreateFrame("Frame", nil, self.arena, "BackdropTemplate")
    modal:SetSize(430, 270)
    modal:SetPoint("CENTER")
    modal:SetFrameLevel(self.arena:GetFrameLevel() + 25)
    ApplyDialogBackdrop(modal)
    modal:Hide()
    self.chestModal = modal
    AddModalCloseButton(modal, function() Engine:CloseChest() end)

    local ribbon = modal:CreateTexture(nil, "ARTWORK")
    ribbon:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Header")
    ribbon:SetSize(260, 60)
    ribbon:SetPoint("TOP", 0, 12)
    local title = modal:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", ribbon, "TOP", 0, -13)
    title:SetText("Lockbox Opened!")

    local body = modal:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    body:SetPoint("TOPLEFT", 24, -44)
    body:SetPoint("BOTTOMRIGHT", -24, 54)
    body:SetJustifyH("CENTER")
    body:SetJustifyV("TOP")
    self.chestBody = body

    local okBtn = CreateClassicButton(modal, 140, 28, "Claim Loot", function()
        Engine:CloseChest()
    end)
    okBtn:SetPoint("BOTTOM", 0, 18)
end

function UI:ShowChestModal(rewards)
    self:HideModals()
    local lines = {}
    for _, item in ipairs(rewards.items or {}) do
        local q = item.quality or Data.QUALITY[1]
        table.insert(lines, string.format("%s%s|r (%s)", q.hex, item.name, item.tag or "Upgrade"))
    end
    table.insert(lines, " ")
    table.insert(lines, string.format("|cffffd100+%d Gold|r added to run!", rewards.gold or 0))
    self.chestBody:SetText(table.concat(lines, "\n"))
    self.chestModal:Show()
end

-- Pause / Game Over / Victory Modal
function UI:CreateMessageModal()
    local modal = CreateFrame("Frame", nil, self.arena, "BasicFrameTemplateWithInset")
    modal:SetSize(420, 260)
    modal:SetPoint("CENTER")
    modal:SetFrameLevel(self.arena:GetFrameLevel() + 25)
    if modal.CloseButton then
        modal.CloseButton:SetScript("OnClick", function()
            if self.endRunConfirmResume ~= nil then
                self:CancelEndRunConfirm()
            elseif Engine.state == "PAUSED" then
                Engine:ResumeGame()
            end
        end)
        modal.CloseButton:Hide()
    end
    modal:Hide()
    self.msgModal = modal

    if modal.TitleText then
        modal.TitleText:SetText("Paused")
        self.msgTitle = modal.TitleText
    else
        local title = modal:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOP", 0, -12)
        title:SetText("Paused")
        self.msgTitle = title
    end

    local body = modal:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    body:SetPoint("TOPLEFT", 24, -48)
    body:SetPoint("BOTTOMRIGHT", -24, 58)
    body:SetJustifyH("CENTER")
    body:SetJustifyV("TOP")
    self.msgBody = body

    local btn1 = CreateClassicButton(modal, 116, 28, "Resume", nil)
    btn1:SetPoint("BOTTOMLEFT", 13, 20)
    local btn2 = CreateClassicButton(modal, 116, 28, "Endless", nil)
    btn2:SetPoint("BOTTOM", 0, 20)
    local btn3 = CreateClassicButton(modal, 116, 28, "Tavern", nil)
    btn3:SetPoint("BOTTOMRIGHT", -13, 20)
    self.msgBtn1 = btn1
    self.msgBtn2 = btn2
    self.msgBtn3 = btn3
end

function UI:ShowPauseModal(reason)
    self:HideModals()
    self.pauseBtn:SetText("Resume")
    self.msgTitle:SetText(reason or "PAUSED")
    local r = Engine.run
    self.msgBody:SetText(string.format(
        "Time: %s   |   Level: %d\nKills: %d   |   Gold Earned: %dg\n\nPress [P] or [Space] to resume.",
        FormatTime(r.elapsed), r.level, r.kills, r.goldEarned
    ))
    self.msgBtn1:SetText("Resume")
    self.msgBtn1:SetScript("OnClick", function() Engine:ResumeGame() end)
    self.msgBtn1:Show()
    self.msgBtn2:Hide()
    self.msgBtn3:SetText("End Run")
    self.msgBtn3:SetScript("OnClick", function()
        self:ShowEndRunConfirm(false)
    end)
    self.msgBtn3:Show()
    if self.msgModal.CloseButton then self.msgModal.CloseButton:Show() end
    self.msgModal:Show()
end

function UI:ShowEndRunConfirm(resumeOnCancel)
    self.endRunConfirmResume = resumeOnCancel and true or false
    self:HideModals()
    self.msgTitle:SetText("End this run?")
    self.msgBody:SetText("Are you sure you want to leave this run?\nYour run will end and its results will be recorded.")
    self.msgBtn1:SetText("Keep Playing")
    self.msgBtn1:SetScript("OnClick", function() self:CancelEndRunConfirm() end)
    self.msgBtn1:Show()
    self.msgBtn2:Hide()
    self.msgBtn3:SetText("End Run")
    self.msgBtn3:SetScript("OnClick", function()
        self.endRunConfirmResume = nil
        if Engine.run then Engine:CommitRunStats(false) end
        self:ShowTitleScreen()
    end)
    self.msgBtn3:Show()
    if self.msgModal.CloseButton then self.msgModal.CloseButton:Show() end
    self.msgModal:Show()
end

function UI:CancelEndRunConfirm()
    local resumeRun = self.endRunConfirmResume
    self.endRunConfirmResume = nil
    if resumeRun and Engine.state == "PAUSED" then
        Engine:ResumeGame()
    else
        self:ShowPauseModal("Paused")
    end
end

function UI:ShowGameOverModal()
    self:HideModals()
    if self.msgModal.CloseButton then self.msgModal.CloseButton:Hide() end
    local r = Engine.run
    self.msgTitle:SetText("|cffff3333YOU DIED|r")
    self.msgBody:SetText(string.format(
        "Survived: %s in %s\nLevel Reached: %d  |  Enemies Slain: %d\nGold Banked: |cffffd100+%dg|r\nLegacy XP: +%d  |  %s Talent Points: +%d",
        FormatTime(r.elapsed), Data.ZONES[r.zoneIndex].name, r.level, r.kills, r.goldEarned,
        r.legacyXPEarned or 0, Data.CLASSES[r.classId].name, r.talentPointsEarned or 0
    ))
    self.msgBtn1:SetText("Play Again")
    self.msgBtn1:SetScript("OnClick", function() Engine:ResetRun(r.classId, r.raceId, r.zoneIndex) end)
    self.msgBtn1:Show()
    self.msgBtn2:Hide()
    self.msgBtn3:SetText("Tavern")
    self.msgBtn3:SetScript("OnClick", function() self:ShowTitleScreen() end)
    self.msgBtn3:Show()
    self.msgModal:Show()
end

function UI:ShowVictoryModal()
    self:HideModals()
    if self.msgModal.CloseButton then self.msgModal.CloseButton:Hide() end
    local r = Engine.run
    local zone = Data.ZONES[r.zoneIndex] or Data.ZONES[1]
    local nextZone = Data.ZONES[r.zoneIndex + 1]
    self.msgTitle:SetText(nextZone and "|cffffd100LEVEL CLEARED!|r" or "|cffffd100AZEROTH SAVED!|r")
    local zoneName = GetZoneDisplayName(zone, r.raceId)
    local nextZoneName = GetZoneDisplayName(nextZone, r.raceId)
    local nextMessage = nextZone and (r.newlyUnlockedZoneIndex and ("\nNew area unlocked: " .. nextZoneName) or ("\nNext area: " .. nextZoneName)) or "\nAll areas cleared!"
    self.msgBody:SetText(string.format(
        "%s is defeated!\nLevel %d: %s\nTime: %s  |  Character Level: %d  |  Kills: %d\nGold Banked: |cffffd100+%dg|r\nLegacy XP: +%d  |  %s Talent Points: +%d%s",
        (GetZoneBoss(zone, r.raceId) or Data.ENEMIES[zone.bossId]).name,
        r.zoneIndex, zoneName, FormatTime(r.elapsed), r.level, r.kills, r.goldEarned,
        r.legacyXPEarned or 0, Data.CLASSES[r.classId].name, r.talentPointsEarned or 0,
        nextMessage
    ))
    self.msgBtn1:SetText(nextZone and "Next Area" or "Replay Level")
    self.msgBtn1:SetScript("OnClick", function()
        Engine:ResetRun(r.classId, r.raceId, nextZone and (r.zoneIndex + 1) or r.zoneIndex)
    end)
    self.msgBtn1:Show()
    self.msgBtn2:SetText("Endless")
    self.msgBtn2:SetScript("OnClick", function() Engine:ContinueEndless() end)
    self.msgBtn2:Show()
    self.msgBtn3:SetText("Tavern")
    self.msgBtn3:SetScript("OnClick", function() self:ShowTitleScreen() end)
    self.msgBtn3:Show()
    self.msgModal:Show()
end

function UI:HideModals()
    if self.levelUpModal then self.levelUpModal:Hide() end
    if self.gearUpModal then self.gearUpModal:Hide() end
    if self.gearConfirmModal then self.gearConfirmModal:Hide() end
    if self.chestModal then self.chestModal:Hide() end
    if self.msgModal then self.msgModal:Hide() end
    if self.characterPanel then self.characterPanel:Hide() end
    if self.pauseBtn then self.pauseBtn:SetText("Pause") end
    self:UpdateCharacterButton()
end

function UI:OnRunStarted()
    self.characterPanelPausedRun = nil
    if self.header then self.header:Show() end
    if self.footer then self.footer:Show() end
    if self.resBG then self.resBG:Show() end
    if self.playerFrame then self.playerFrame:Show() end
    if self.menuTabBar then self.menuTabBar:Hide() end
    if self.headerRibbon then self.headerRibbon:Show() end
    if self.ribbonText then self.ribbonText:Show() end
    self.titleOverlay:Hide()
    self.armoryOverlay:Hide()
    self:HideModals()
    self:RefreshBankedRewardButton()
    local cls = Data.CLASSES[Engine.run.classId]
    local race = Data.RACES[Engine.run.raceId]
    if not SetClassIcon(self.playerIcon, Engine.run.classId) then
        self.playerIcon:SetTexture(cls.icon)
    end
    self.playerBorder:SetVertexColor(cls.color[1], cls.color[2], cls.color[3], 1)
    self.racialIcon:SetTexture(race.racial.icon)
    self.headerTitle:SetText(string.format("%s %s - %s", race.name, cls.name, Engine.run.focusName or "No Focus Yet"))
    local zone = Data.ZONES[Engine.run.zoneIndex] or Data.ZONES[1]
    self:UpdateZoneAppearance(zone, true, Engine.run.zoneIndex)
    local zoneName = GetZoneDisplayName(zone, Engine.run.raceId)
    self:ShowBanner("Level " .. Engine.run.zoneIndex .. ": " .. zoneName .. " - Survive!", { 1.0, 0.85, 0.35 })
end

function UI:UpdateZoneAppearance(zone, instant, zoneIndex)
    if not zone or not self.arenaBG then return end
    self.arenaBG:SetVertexColor(zone.bg[1], zone.bg[2], zone.bg[3], 1)
    zoneIndex = zoneIndex or ((Engine.state == "TITLE" and Engine.selectedZoneIndex) or (Engine.run and Engine.run.zoneIndex) or 1)
    local raceId = (Engine.run and Engine.run.raceId) or Engine.selectedRaceId
    self.zoneText:SetText("Level " .. zoneIndex .. " - " .. GetZoneDisplayName(zone, raceId))
    self:LoadZoneMap(zone)
end

function UI:ShowBanner(text, color)
    if not self.banner then return end
    self.banner:SetText(text)
    if color then
        self.banner:SetTextColor(color[1], color[2], color[3])
    else
        self.banner:SetTextColor(1, 0.85, 0.25)
    end
    self.banner:Show()
    self.bannerTimer = 3.2
end

-- Pooled Entity Widget Acquisition/Release
function UI:AcquireEnemyWidget()
    local pool = self.pools.enemies
    for i = 1, #pool do
        if not pool[i].inUse then
            pool[i].inUse = true
            pool[i]:Show()
            return pool[i]
        end
    end
    local f = CreateFrame("Frame", nil, self.arena)
    f:SetFrameLevel(self.arena:GetFrameLevel() + 5)
    local border = f:CreateTexture(nil, "BACKGROUND")
    border:SetPoint("TOPLEFT", -2, 2)
    border:SetPoint("BOTTOMRIGHT", 2, -2)
    border:SetTexture("Interface\\Buttons\\WHITE8X8")
    MakeCircularMask(f, border)
    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    MakeCircularMask(f, icon)
    f.border = border
    f.icon = icon
    local rarityFrame = f:CreateTexture(nil, "OVERLAY", nil, 6)
    rarityFrame:SetPoint("CENTER")
    rarityFrame:Hide()
    f.rarityFrame = rarityFrame

    local pvpFactionIcon = f:CreateTexture(nil, "OVERLAY", nil, 7)
    pvpFactionIcon:SetSize(22, 22)
    pvpFactionIcon:SetPoint("LEFT", f, "RIGHT", 1, 0)
    pvpFactionIcon:Hide()
    f.pvpFactionIcon = pvpFactionIcon
    -- Name tag so an enemy is still readable if its icon path doesn't load
    local tag = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tag:SetPoint("BOTTOMRIGHT", 3, -3)
    f.tag = tag

    local castBG = f:CreateTexture(nil, "OVERLAY", nil, 4)
    castBG:SetTexture("Interface\\Buttons\\WHITE8X8")
    castBG:SetVertexColor(0.02, 0.01, 0.01, 0.95)
    castBG:SetSize(34, 5)
    castBG:SetPoint("TOP", f, "BOTTOM", 0, -3)
    castBG:Hide()
    f.castBG = castBG

    local castFill = f:CreateTexture(nil, "OVERLAY", nil, 5)
    castFill:SetTexture("Interface\\Buttons\\WHITE8X8")
    castFill:SetPoint("LEFT", castBG, "LEFT", 1, 0)
    castFill:SetHeight(3)
    castFill:SetWidth(1)
    f.castFill = castFill
    f.inUse = true
    table.insert(pool, f)
    return f
end

function UI:ReleaseEnemyWidget(w)
    if not w then return end
    w.inUse = false
    w:Hide()
end

local function AcquireTextureFromPool(pool, parent, layer, subLevel, circular)
    for i = 1, #pool do
        if not pool[i].inUse then
            pool[i].inUse = true
            pool[i]:Show()
            return pool[i]
        end
    end
    local tex = parent:CreateTexture(nil, layer or "ARTWORK", nil, subLevel or 1)
    if circular then MakeCircularMask(parent, tex) end
    tex.inUse = true
    table.insert(pool, tex)
    return tex
end

local function AcquireSpellProjectile(pool, parent)
    for i = 1, #pool do
        local widget = pool[i]
        if not widget.inUse then
            widget.inUse = true
            widget:Show()
            return widget
        end
    end

    local widget = CreateFrame("Frame", nil, parent)
    widget:SetSize(40, 40)
    widget:SetFrameLevel(parent:GetFrameLevel() + 4)

    local trail = widget:CreateTexture(nil, "BACKGROUND")
    trail:SetTexture("Interface\\Buttons\\WHITE8X8")
    trail:SetPoint("CENTER")
    trail:SetSize(30, 5)
    widget.trail = trail

    local glow = widget:CreateTexture(nil, "ARTWORK")
    glow:SetTexture("Interface\\Cooldown\\star4")
    glow:SetBlendMode("ADD")
    glow:SetPoint("CENTER")
    glow:SetSize(40, 40)
    widget.glow = glow

    local icon = widget:CreateTexture(nil, "ARTWORK", nil, 1)
    icon:SetPoint("CENTER")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    widget.icon = icon

    local border = widget:CreateTexture(nil, "OVERLAY", nil, 2)
    border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    border:SetBlendMode("ADD")
    border:SetPoint("CENTER")
    border:SetSize(38, 38)
    widget.border = border

    widget.inUse = true
    table.insert(pool, widget)
    return widget
end

local function AcquireSpellBurst(pool, parent)
    for i = 1, #pool do
        local widget = pool[i]
        if not widget.inUse then
            widget.inUse = true
            widget:Show()
            return widget
        end
    end

    local widget = CreateFrame("Frame", nil, parent)
    widget:SetSize(80, 80)
    widget:SetFrameLevel(parent:GetFrameLevel() + 3)

    local glow = widget:CreateTexture(nil, "ARTWORK")
    glow:SetTexture("Interface\\Cooldown\\star4")
    glow:SetBlendMode("ADD")
    glow:SetPoint("CENTER")
    widget.glow = glow

    local ring = widget:CreateTexture(nil, "ARTWORK", nil, 1)
    ring:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    ring:SetBlendMode("ADD")
    ring:SetPoint("CENTER")
    widget.ring = ring

    local icon = widget:CreateTexture(nil, "OVERLAY")
    icon:SetPoint("CENTER")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    widget.icon = icon

    widget.inUse = true
    table.insert(pool, widget)
    return widget
end

local function ReleaseTexture(tex)
    if not tex then return end
    tex.inUse = false
    tex:Hide()
end

function UI:ReleaseProjWidget(w) ReleaseTexture(w) end
function UI:ReleasePickupWidget(w) ReleaseTexture(w) end
function UI:ReleaseZoneWidget(w) ReleaseTexture(w) end
function UI:ReleaseTotemWidget(w) ReleaseTexture(w) end
function UI:ReleaseBoltWidget(w) ReleaseTexture(w) end
function UI:ReleaseBurstWidget(w) ReleaseTexture(w) end

function UI:AcquireFloatingText()
    local pool = self.pools.texts
    for i = 1, #pool do
        if not pool[i].inUse then
            pool[i].inUse = true
            pool[i]:Show()
            return pool[i]
        end
    end
    local fs = self.arena:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    fs.inUse = true
    table.insert(pool, fs)
    return fs
end

function UI:ReleaseFloatingText(fs)
    if not fs then return end
    fs.inUse = false
    fs:Hide()
end

function UI:ReleaseAllPooled()
    if self.impIcon then self.impIcon:Hide() end
    for _, w in ipairs(self.pools.enemies) do self:ReleaseEnemyWidget(w) end
    for _, w in ipairs(self.pools.projs) do ReleaseTexture(w) end
    for _, w in ipairs(self.pools.pickups) do ReleaseTexture(w) end
    for _, w in ipairs(self.pools.zones) do ReleaseTexture(w) end
    for _, w in ipairs(self.pools.totems) do ReleaseTexture(w) end
    for _, w in ipairs(self.pools.bolts) do ReleaseTexture(w) end
    for _, w in ipairs(self.pools.bursts) do ReleaseTexture(w) end
    for _, w in ipairs(self.pools.blades) do ReleaseTexture(w) end
    for _, fs in ipairs(self.pools.texts) do self:ReleaseFloatingText(fs) end
end

function UI:OnUpdate(dt)
    if not self.mainFrame:IsShown() then return end
    self:UpdateHeaderButtons()
    self:RefreshBankedRewardButton()

    if self.bannerTimer and self.bannerTimer > 0 then
        self.bannerTimer = self.bannerTimer - dt
        if self.bannerTimer <= 0 then
            self.banner:Hide()
        end
    end

    if Engine.state == "PLAYING" then
        Engine:Update(dt)
    end

    if Engine.run and Engine.state ~= "TITLE" then
        self:RenderArena()
        self:RefreshHUD()
    end
    if NS.Vendor then NS.Vendor:Render() end
end

function UI:RenderArena()
    local run = Engine.run
    local p = run.player
    local arena = self.arena

    local companion = run.hunterPet or run.imp
    if companion then
        self.impIcon:SetTexture(run.hunterPet
            and "Interface\\Icons\\Ability_Hunter_Pet_Bear"
            or Data.WEAPONS.SUMMON_IMP.icon)
        self.impIcon:ClearAllPoints()
        self.impIcon:SetPoint("CENTER", arena, "CENTER", companion.x - p.x, companion.y - p.y)
        self.impIcon:Show()
    else
        self.impIcon:Hide()
    end

    local tile = 64
    local offX = -(p.x % tile)
    local offY = -(p.y % tile)
    local halfW = Data.ARENA_W * 0.5
    local halfH = Data.ARENA_H * 0.5
    for i = 1, #self.gridLinesV do
        local gx = -halfW + offX + (i - 1) * tile
        self.gridLinesV[i]:ClearAllPoints()
        self.gridLinesV[i]:SetPoint("CENTER", arena, "CENTER", gx, 0)
    end
    for i = 1, #self.gridLinesH do
        local gy = -halfH + offY + (i - 1) * tile
        self.gridLinesH[i]:ClearAllPoints()
        self.gridLinesH[i]:SetPoint("CENTER", arena, "CENTER", 0, gy)
    end

    if p.flashTimer > 0 then
        self.playerIcon:SetVertexColor(1, 0.25, 0.25, 1)
    elseif p.racialBuffTimer > 0 then
        self.playerIcon:SetVertexColor(1, 0.95, 0.55, 1)
    else
        self.playerIcon:SetVertexColor(1, 1, 1, 1)
    end

    local auraW = nil
    for _, wId in ipairs(run.weaponOrder) do
        local w = run.weapons[wId]
        local tpl = w.evolved and Data.EVOLUTIONS[w.evolved] or Data.WEAPONS[wId]
        if tpl and tpl.type == "aura" then
            auraW = w
            break
        end
    end
    if auraW then
        local st = Engine:GetWeaponEffectiveStats(auraW)
        local diam = st.radius * 2
        self.auraTex:SetSize(diam, diam)
        local pulse = (run.auraPulseTimer > 0) and 0.18 or 0.07
        self.auraTex:SetVertexColor(st.color[1], st.color[2], st.color[3], pulse)
        self.auraTex:Show()
        self.auraRing:SetSize(diam, diam)
        self.auraRing:SetVertexColor(st.color[1], st.color[2], st.color[3], 0.48 + pulse)
        self.auraRing:Show()
    else
        self.auraTex:Hide()
        self.auraRing:Hide()
    end

    for _, b in ipairs(self.pools.blades) do ReleaseTexture(b) end
    for _, wId in ipairs(run.weaponOrder) do
        local w = run.weapons[wId]
        local st = Engine:GetWeaponEffectiveStats(w)
        if st.type == "orbit" then
            local bladeCount = st.blades or 2
            local rad = st.radius or 58
            local bSize = st.size or 16
            local iconPath = w.evolved and Data.EVOLUTIONS[w.evolved].icon or Data.WEAPONS[wId].icon
            for b = 1, bladeCount do
                local ang = w.spinAngle + (b - 1) * (TWO_PI / bladeCount)
                local bx = cos(ang) * rad
                local by = sin(ang) * rad
                local blade = AcquireSpellProjectile(self.pools.blades, arena)
                if blade.iconPath ~= iconPath then
                    blade.icon:SetTexture(iconPath)
                    blade.iconPath = iconPath
                end
                local bladeSize = max(24, bSize * 1.4)
                blade:SetSize(bladeSize + 14, bladeSize + 14)
                blade.icon:SetSize(bladeSize, bladeSize)
                blade.glow:SetSize(bladeSize + 14, bladeSize + 14)
                blade.border:SetSize(bladeSize + 10, bladeSize + 10)
                blade.trail:SetSize(bladeSize * 1.15, 4)
                blade.trail:SetVertexColor(st.color[1], st.color[2], st.color[3], 0.58)
                blade.glow:SetVertexColor(st.color[1], st.color[2], st.color[3], 0.78)
                blade.border:SetVertexColor(st.color[1], st.color[2], st.color[3], 0.72)
                if blade.trail.SetRotation then blade.trail:SetRotation(ang + math.pi * 0.5) end
                blade:ClearAllPoints()
                blade:SetPoint("CENTER", arena, "CENTER", bx, by)
            end
        end
    end

    for i = 1, #run.totems do
        local t = run.totems[i]
        if not t.widget then
            t.widget = AcquireTextureFromPool(self.pools.totems, arena, "ARTWORK", 3, false)
            t.widget:SetTexture(t.icon or Data.WEAPONS.FIRE_NOVA_TOTEM.icon)
            t.widget:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
        local pulse = 1 + (1 - t.fuse / t.maxFuse) * 0.35
        t.widget:SetSize(28 * pulse, 28 * pulse)
        t.widget:SetVertexColor(1, 0.68 + 0.32 * (t.fuse / t.maxFuse), 0.34, 1)
        t.widget:ClearAllPoints()
        t.widget:SetPoint("CENTER", arena, "CENTER", t.x - p.x, t.y - p.y)
    end

    for i = 1, #run.zones do
        local z = run.zones[i]
        if not z.widget then
            z.widget = AcquireTextureFromPool(self.pools.zones, arena, "ARTWORK", 0, true)
            z.widget:SetTexture(z.icon or "Interface\\Cooldown\\star4")
        end
        if z.widget.spellIcon ~= z.icon then
            z.widget:SetTexture(z.icon or "Interface\\Cooldown\\star4")
            z.widget.spellIcon = z.icon
        end
        local alpha = min(0.20, (z.life / z.maxLife) * 0.24)
        z.widget:SetVertexColor(z.color[1], z.color[2], z.color[3], alpha)
        z.widget:SetSize(z.radius * 2, z.radius * 2)
        z.widget:ClearAllPoints()
        z.widget:SetPoint("CENTER", arena, "CENTER", z.x - p.x, z.y - p.y)
    end

    for i = 1, #run.bursts do
        local br = run.bursts[i]
        if not br.widget then
            br.widget = AcquireSpellBurst(self.pools.bursts, arena)
        end
        local effect = br.widget
        local iconPath = br.icon or "Interface\\Cooldown\\star4"
        if effect.iconPath ~= iconPath then
            effect.icon:SetTexture(iconPath)
            effect.iconPath = iconPath
        end
        local frac = br.life / br.maxLife
        local diam = br.radius * 2 * (1.15 - frac * 0.4)
        effect:SetSize(diam, diam)
        effect.glow:SetSize(diam, diam)
        effect.ring:SetSize(diam * 0.84, diam * 0.84)
        local iconSize = min(44, max(20, br.radius * 0.52))
        effect.icon:SetSize(iconSize, iconSize)
        effect.glow:SetVertexColor(br.color[1], br.color[2], br.color[3], frac * 0.72)
        effect.ring:SetVertexColor(br.color[1], br.color[2], br.color[3], frac * 0.92)
        effect.icon:SetVertexColor(br.color[1], br.color[2], br.color[3], frac * 0.95)
        effect:ClearAllPoints()
        effect:SetPoint("CENTER", arena, "CENTER", br.x - p.x, br.y - p.y)
    end

    for i = 1, #run.bolts do
        local b = run.bolts[i]
        if not b.widget then
            b.widget = AcquireTextureFromPool(self.pools.bolts, arena, "ARTWORK", 5, false)
            b.widget:SetTexture("Interface\\Buttons\\WHITE8X8")
            b.widget:SetBlendMode("ADD")
        end
        local dx, dy = b.x2 - b.x1, b.y2 - b.y1
        local len = sqrt(dx * dx + dy * dy)
        local ang = atan2(dy, dx)
        local mx = (b.x1 + b.x2) * 0.5 - p.x
        local my = (b.y1 + b.y2) * 0.5 - p.y
        b.widget:SetSize(max(5, len), 6)
        b.widget:SetVertexColor(b.color[1], b.color[2], b.color[3], b.life / b.maxLife)
        if b.widget.SetRotation then b.widget:SetRotation(ang) end
        b.widget:ClearAllPoints()
        b.widget:SetPoint("CENTER", arena, "CENTER", mx, my)
    end

    for i = 1, #run.pickups do
        local pk = run.pickups[i]
        if not pk.widget then
            pk.widget = AcquireTextureFromPool(self.pools.pickups, arena, "ARTWORK", 1, pk.kind == "xp")
        end
        local w = pk.widget
        if pk.kind == "xp" then
            -- Glowing crystal orb, tinted by value tier (small green, medium blue, large gold)
            local tier = (pk.value >= 12 and 3) or (pk.value >= 5 and 2) or 1
            local sizes = { 12, 15, 18 }
            local tints = { { 0.45, 0.95, 0.50 }, { 0.40, 0.80, 1.00 }, { 1.00, 0.82, 0.20 } }
            local c = tints[tier]
            w:SetTexture("Interface\\Icons\\INV_Misc_QirajiCrystal_02")
            w:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            w:SetVertexColor(c[1], c[2], c[3], 1)
            w:SetSize(sizes[tier], sizes[tier])
        elseif pk.kind == "gold" then
            w:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
            w:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            w:SetVertexColor(1, 1, 1, 1)
            w:SetSize(15, 15)
        elseif pk.kind == "heal" then
            w:SetTexture("Interface\\Icons\\INV_Potion_54")
            w:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            w:SetVertexColor(1, 1, 1, 1)
            w:SetSize(16, 16)
        elseif pk.kind == "magnet" then
            w:SetTexture("Interface\\Icons\\INV_Misc_Gear_01")
            w:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            w:SetVertexColor(0.5, 0.9, 1, 1)
            w:SetSize(17, 17)
        elseif pk.kind == "gear" then
            local item = Data.GEAR_ITEMS[pk.gearId]
            w:SetTexture(item and Data.GetGearItemIcon(run.classId, item) or "Interface\\Icons\\INV_Misc_QuestionMark")
            w:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            w:SetVertexColor(1, 1, 1, 1)
            w:SetSize(21, 21)
        elseif pk.kind == "chest" then
            w:SetTexture("Interface\\Icons\\INV_Box_01")
            w:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            w:SetVertexColor(1, 0.9, 0.35, 1)
            w:SetSize(22, 22)
        end
        -- XP orbs bob gently up and down
        local bob = 0
        if pk.kind == "xp" or pk.kind == "gold" then
            bob = sin(run.elapsed * 5 + (pk.bobPhase or 0)) * 2
        end
        w:ClearAllPoints()
        w:SetPoint("CENTER", arena, "CENTER", pk.x - p.x, pk.y - p.y + bob)
    end

    for i = 1, #run.enemies do
        local e = run.enemies[i]
        if not e.widget then
            e.widget = self:AcquireEnemyWidget()
            e.widget.icon:SetTexture(e.icon)
            e.widget.tag:SetText(string.sub(e.name or "?", 1, 1))
            e.widget:SetSize(e.isStreamerHunter and 64 or e.size, e.isStreamerHunter and 64 or e.size)
        end
        local ew = e.widget
        if e.isStreamerHunter and e.faction then
            if ew.pvpFaction ~= e.faction then
                local factionIcon = e.faction == "Alliance"
                    and "Interface\\TargetingFrame\\UI-PVP-Alliance"
                    or "Interface\\TargetingFrame\\UI-PVP-Horde"
                ew.pvpFactionIcon:SetTexture(factionIcon)
                ew.pvpFaction = e.faction
            end
            ew.pvpFactionIcon:Show()
        else
            ew.pvpFactionIcon:Hide()
            ew.pvpFaction = nil
        end
        if e.castTimer > 0 then
            ew.castBG:Show()
            ew.castFill:Show()
            local progress = 1 - e.castTimer / max(0.01, e.castDuration)
            ew.castFill:SetWidth(max(1, 32 * progress))
            local castColor = e.ability and e.ability.color or { 1.0, 0.35, 0.15 }
            ew.castFill:SetVertexColor(castColor[1], castColor[2], castColor[3], 1)
        else
            ew.castBG:Hide()
            ew.castFill:Hide()
        end

        local rarityStyle
        if e.isRareElite then
            rarityStyle = "rareelite"
        elseif e.isElite then
            rarityStyle = "elite"
        elseif e.isRare then
            -- WoW Forever uses the winged silver dragon frame for rare mobs.
            rarityStyle = "rarewinged"
        elseif e.isBoss then
            rarityStyle = "gold"
        end
        if rarityStyle then
            if ew.rarityStyle ~= rarityStyle then
                ew.rarityFrame:SetAtlas(ENEMY_RARITY_FRAMES[rarityStyle])
                ew.rarityStyle = rarityStyle
            end
            ew.rarityFrame:SetSize(max(40, e.size * 1.8), max(40, e.size * 1.8))
            ew.rarityFrame:Show()
        else
            ew.rarityStyle = nil
            ew.rarityFrame:Hide()
        end
        if e.flashTimer > 0 then
            ew.icon:SetVertexColor(1, 0.25, 0.25, 1)
            ew.border:SetVertexColor(1, 1, 1, 1)
        elseif e.stunTimer > 0 then
            ew.icon:SetVertexColor(1.0, 0.85, 0.35, 1)
            ew.border:SetVertexColor(1.0, 0.85, 0.2, 1)
        elseif e.dots then
            ew.icon:SetVertexColor(0.75, 0.45, 1.0, 1)
            ew.border:SetVertexColor(0.72, 0.25, 0.95, 1)
        elseif e.slowTimer > 0 then
            ew.icon:SetVertexColor(0.55, 0.88, 1.0, 1)
            ew.border:SetVertexColor(0.4, 0.85, 1.0, 1)
        else
            ew.icon:SetVertexColor(1, 1, 1, 1)
            if e.isBoss then
                ew.border:SetVertexColor(1.0, 0.22, 0.12, 1)
            elseif e.isElite then
                ew.border:SetVertexColor(1.0, 0.82, 0.15, 1)
            else
                ew.border:SetVertexColor(e.color[1], e.color[2], e.color[3], 0.9)
            end
        end
        ew:ClearAllPoints()
        ew:SetPoint("CENTER", arena, "CENTER", e.x - p.x, e.y - p.y)
    end

    for i = 1, #run.projectiles do
        local pr = run.projectiles[i]
        if not pr.widget then
            pr.widget = AcquireSpellProjectile(self.pools.projs, arena)
        end
        local projectile = pr.widget
        local iconPath = pr.icon or "Interface\\Icons\\Spell_Arcane_Arcane04"
        if projectile.iconPath ~= iconPath then
            projectile.icon:SetTexture(iconPath)
            projectile.iconPath = iconPath
        end
        local color = pr.color or { 0.75, 0.85, 1.0 }
        local visual = pr.visual or pr.kind
        local projectileSize = max(22, (pr.size or 16) * 1.3)
        local angle = atan2(pr.vy, pr.vx)
        projectile:SetSize(projectileSize + 16, projectileSize + 16)
        projectile.icon:SetSize(projectileSize, projectileSize)
        local glowExtra = visual == "pyroblast" and 30 or (visual == "homing" and 24 or 18)
        projectile.glow:SetSize(projectileSize + glowExtra, projectileSize + glowExtra)
        projectile.border:SetSize(projectileSize + 12, projectileSize + 12)
        local trailLength = visual == "fan" and 1.8 or (visual == "pyroblast" and 1.45 or 1.25)
        local trailWidth = visual == "pyroblast" and 0.34 or 0.20
        projectile.trail:SetSize(projectileSize * trailLength, max(4, projectileSize * trailWidth))
        projectile.trail:SetVertexColor(color[1], color[2], color[3], visual == "ring" and 0.28 or 0.72)
        projectile.glow:SetVertexColor(color[1], color[2], color[3], visual == "pyroblast" and 1 or 0.82)
        projectile.border:SetVertexColor(color[1], color[2], color[3], 0.72)
        if projectile.trail.SetRotation then projectile.trail:SetRotation(angle) end
        projectile:ClearAllPoints()
        projectile:SetPoint("CENTER", arena, "CENTER", pr.x - p.x, pr.y - p.y)
    end

    for i = 1, #run.floatingTexts do
        local ft = run.floatingTexts[i]
        if not ft.widget then
            ft.widget = self:AcquireFloatingText()
            ft.widget:SetText(ft.text)
        end
        ft.widget:SetTextColor(ft.color[1], ft.color[2], ft.color[3], min(1, ft.life / ft.maxLife + 0.2))
        ft.widget:ClearAllPoints()
        ft.widget:SetPoint("CENTER", arena, "CENTER", ft.x - p.x, ft.y - p.y)
    end
end

function UI:RefreshHUD()
    local run = Engine.run
    local p = run.player

    local hpPct = max(0, min(1, p.hp / max(1, p.maxHP)))
    self.hpFill:SetWidth(max(1, 160 * hpPct))
    self.hpText:SetText(string.format("%d / %d", floor(p.hp + 0.5), floor(p.maxHP)))

    local zone = Data.ZONES[run.zoneIndex] or Data.ZONES[1]
    local targetStr = run.endless and "ENDLESS" or (run.zoneBossSpawned and "BOSS" or FormatTime(zone.duration or Data.ZONE_LEVEL_DURATION))
    self.statsText:SetText(string.format(
        "%s/%s  |  Area %d  |  Lv %d  |  %d Kills  |  %dg",
        FormatTime(run.elapsed), targetStr, run.zoneIndex, run.level, run.kills, Engine:GetSpendableGold()
    ))

    local res = run.res
    if res then
        local colors = {
            mana = { 0.25, 0.50, 1.00 },
            rage = { 0.90, 0.22, 0.15 },
            energy = { 1.00, 0.90, 0.25 },
        }
        local c = colors[res.kind] or colors.mana
        local frac = max(0, min(1, res.cur / max(1, res.max)))
        local label = (res.kind == "mana") and "Mana" or ((res.kind == "rage") and "Rage" or "Energy")
        self.resFill:SetWidth(max(1, 176 * frac))
        self.resFill:SetVertexColor(c[1], c[2], c[3], 1)
        self.resText:SetText(string.format("%s %d / %d", label, floor(res.cur), floor(res.max)))
    end

    local xpW = max(1, (self.xpBG:GetWidth() - 4) * min(1, run.xp / max(1, run.xpToNext)))
    self.xpFill:SetWidth(xpW)
    self.xpText:SetText(string.format("Level %d  -  XP %d / %d", run.level, floor(run.xp), run.xpToNext))

    if p.racialCD > 0 then
        self.racialIcon:SetVertexColor(0.4, 0.4, 0.4, 1)
        self.racialCDText:SetText(tostring(floor(p.racialCD + 0.9)))
        self.racialBtn:SetBackdropBorderColor(0.45, 0.45, 0.45, 0.9)
    else
        self.racialIcon:SetVertexColor(1, 1, 1, 1)
        self.racialCDText:SetText("")
        self.racialBtn:SetBackdropBorderColor(1.0, 0.82, 0.25, 1.0)
    end

    if run.activeBoss and run.activeBoss.hp > 0 then
        local b = run.activeBoss
        self.bossBar:Show()
        self.bossFill:SetWidth(max(1, 356 * (b.hp / max(1, b.maxHP))))
        self.bossName:SetText(string.format("%s (%d / %d)", b.name, floor(b.hp), b.maxHP))
    else
        self.bossBar:Hide()
    end

    -- Class Spells with Quality Borders & Ranks
    for i = 1, Data.MAX_WEAPONS do
        local slot = self.weaponSlots[i]
        local wId = run.weaponOrder[i]
        if wId then
            local w = run.weapons[wId]
            local tpl = w.evolved and Data.EVOLUTIONS[w.evolved] or Data.WEAPONS[wId]
            local q = Data.GetRankQuality(w.rank, w.evolved ~= nil)
            slot.tex:SetTexture(tpl.icon)
            slot.tex:Show()
            slot.rankFS:SetText(q.hex .. (w.evolved and "L" or tostring(w.rank)) .. "|r")
            slot:SetBackdropBorderColor(q.color[1], q.color[2], q.color[3], 1.0)
            slot.tipTitle = q.hex .. tpl.name .. "|r"
            slot.tipSub = w.evolved and (q.hex .. "Legendary Evolution|r") or (q.hex .. "Rank " .. w.rank .. " (" .. q.name .. ")|r")
            slot.tipBody = tpl.desc
        else
            slot.tex:Hide()
            slot.rankFS:SetText("")
            slot:SetBackdropBorderColor(0.32, 0.32, 0.36, 0.7)
            slot.tipTitle = nil
            slot.tipSub = nil
            slot.tipBody = nil
        end
    end

    -- Passives
    for i = 1, Data.MAX_PASSIVES do
        local slot = self.passiveSlots[i]
        local pId = run.passiveOrder[i]
        if pId then
            local tpl = Data.PASSIVES[pId]
            local rank = run.passives[pId]
            local q = Data.GetRankQuality(rank, false)
            slot.tex:SetTexture(tpl.icon)
            slot.tex:Show()
            slot.rankFS:SetText(q.hex .. tostring(rank) .. "|r")
            slot:SetBackdropBorderColor(q.color[1], q.color[2], q.color[3], 1.0)
            slot.tipTitle = q.hex .. tpl.name .. "|r"
            slot.tipSub = q.hex .. "Rank " .. rank .. " (" .. q.name .. ")|r"
            slot.tipBody = tpl.desc
        else
            slot.tex:Hide()
            slot.rankFS:SetText("")
            slot:SetBackdropBorderColor(0.32, 0.32, 0.36, 0.7)
            slot.tipTitle = nil
            slot.tipSub = nil
            slot.tipBody = nil
        end
    end

    -- Run gear, including weapons and accessories, resets on the next start.
    for i, gearSlot in ipairs(Data.GEAR_SLOTS) do
        local slot = self.gearSlots[i]
        local itemId = run.gear[gearSlot.id]
        local item = itemId and Data.GEAR_ITEMS[itemId]
        if item then
            local quality = Data.GetRankQuality(item.quality)
            slot.tex:SetTexture(Data.GetGearItemIcon(run.classId, item))
            slot.tex:Show()
            slot.rankFS:SetText(item.setTier ~= nil and ("T" .. item.setTier) or "")
            slot:SetBackdropBorderColor(quality.color[1], quality.color[2], quality.color[3], 1.0)
            slot.tipTitle = quality.hex .. item.name .. "|r"
            slot.tipSub = item.setTier ~= nil and (quality.hex .. "T" .. item.setTier .. " " .. gearSlot.label .. " - " .. item.setName .. "|r") or (quality.hex .. quality.name .. " " .. gearSlot.label .. " - World Drop|r")
            slot.tipBody = item.desc .. "\nClick or press C to inspect your character."
            if item.setTier ~= nil then
                local count = (run.gearSetCounts and run.gearSetCounts[item.setTier]) or 0
                slot.tipBody = slot.tipBody .. "\n" .. Data.GetSetBonusDescription(run.classId, item.setTier, run.focusId, count)
            end
        else
            slot.tex:Hide()
            slot.rankFS:SetText("")
            slot:SetBackdropBorderColor(0.32, 0.32, 0.36, 0.7)
            slot.tipTitle, slot.tipSub, slot.tipBody = nil, nil, nil
        end
    end
    if self.characterPanel and self.characterPanel:IsShown() then self:RefreshCharacterPanel() end
end

function UI:OpenWindow()
    self:Init()
    self.mainFrame:Show()
    self.muteBtn:SetText(NS.DB.muted and "Sound Off" or "Sound On")
    if Engine.state == "TITLE" or not Engine.run then
        self:ShowTitleScreen()
    end
    if self.flightPrompt then self.flightPrompt:Hide() end
end

function UI:CloseWindow()
    if Engine.state == "PLAYING" then
        Engine:PauseGame("Paused")
    end
    Engine.keysDown = {}
    Engine.mouseHeld = false
    if self.mainFrame then
        self:SafeSetPropagate(self.mainFrame, true)
        self.mainFrame:Hide()
    end
end

function UI:ToggleWindow()
    if self.mainFrame and self.mainFrame:IsShown() then
        self:CloseWindow()
    else
        self:OpenWindow()
    end
end

function UI:CreateMinimapButton()
    if not Minimap then return end
    local btn = CreateFrame("Button", "AFKSurvivorsMinimapButton", Minimap)
    btn:SetSize(31, 31)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(25, 25)
    bg:SetPoint("CENTER")

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Icons\\INV_Sword_04")
    icon:SetSize(19, 19)
    icon:SetPoint("CENTER")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    MakeCircularMask(btn, icon)

    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    local function UpdatePos()
        local angle = math.rad((NS.DB and NS.DB.minimapAngle) or 215)
        local r = 80
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", Minimap, "CENTER", cos(angle) * r, sin(angle) * r)
    end

    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnDragStart", function(selfBtn)
        selfBtn.dragging = true
        selfBtn:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = UIParent:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            local deg = math.deg(atan2(cy - my, cx - mx))
            NS.DB.minimapAngle = deg
            UpdatePos()
        end)
    end)
    btn:SetScript("OnDragStop", function(selfBtn)
        selfBtn.dragging = false
        selfBtn:SetScript("OnUpdate", nil)
    end)

    btn:SetScript("OnClick", function(_, button)
        if button == "LeftButton" then
            self:ToggleWindow()
        end
    end)
    btn:SetScript("OnEnter", function(selfBtn)
        GameTooltip:SetOwner(selfBtn, "ANCHOR_LEFT")
        GameTooltip:AddLine("|cffffd100AFK Survivor|r")
        GameTooltip:AddLine("Left-Click: Open / Close Game", 1, 1, 1)
        GameTooltip:AddLine("Drag: Move Minimap Button", 0.75, 0.75, 0.75)
        GameTooltip:AddLine("Slash: /afs or /afksurvivors", 0.75, 0.75, 0.75)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    self.minimapButton = btn
    UpdatePos()
end

function UI:CreateFlightPrompt()
    local f = CreateFrame("Frame", "AFKSurvivorsFlightPrompt", UIParent, "BackdropTemplate")
    f:SetSize(264, 78)
    f:SetPoint("TOP", UIParent, "TOP", 0, -110)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    ApplyPanelBackdrop(f, 0.07, 0.06, 0.08, 0.96, 0.85, 0.68, 0.25, 1.0)
    f:Hide()

    local txt = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    txt:SetPoint("TOP", 0, -12)
    txt:SetText("|cffffd100On a Flight Path!|r Play AFK Survivor?")

    local playBtn = CreateClassicButton(f, 98, 24, "Play Now", function()
        f:Hide()
        self:OpenWindow()
    end)
    playBtn:SetPoint("BOTTOMLEFT", 22, 12)

    local dismissBtn = CreateClassicButton(f, 98, 24, "Dismiss", function()
        f:Hide()
    end)
    dismissBtn:SetPoint("BOTTOMRIGHT", -22, 12)

    self.flightPrompt = f
end

function UI:RefreshWindowScale()
    local frame = self.mainFrame
    if not frame then return end

    local db = NS.DB or {}
    local preferred
    if db.uiScaleMode == "manual" and tonumber(db.uiScale) then
        preferred = tonumber(db.uiScale)
    else
        preferred = AutoWindowScale()
    end
    frame:SetScale(FitWindowScale(preferred))
end

function UI:CreateResizeGrip()
    local f = self.mainFrame
    if not f then return end
    self:RefreshWindowScale()

    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(26, 26)
    grip:SetPoint("BOTTOMRIGHT", -4, 4)
    grip:SetFrameLevel(f:GetFrameLevel() + 60)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local function CursorUI()
        local s = UIParent:GetEffectiveScale()
        local x, y = GetCursorPosition()
        return x / s, y / s
    end

    grip:SetScript("OnMouseDown", function(selfG, button)
        if button == "RightButton" then return end
        if button ~= "LeftButton" then return end
        local cx, cy = f:GetCenter()
        local mx, my = CursorUI()
        local startDist = sqrt((mx - cx) ^ 2 + (my - cy) ^ 2)
        if not startDist or startDist < 1 then return end
        local startScale = f:GetScale()
        UI.resizingWindow = true
        selfG:SetScript("OnUpdate", function()
            if not IsMouseButtonDown("LeftButton") then
                selfG:SetScript("OnUpdate", nil)
                UI.resizingWindow = false
                if NS.DB then
                    NS.DB.uiScaleMode = "manual"
                    NS.DB.uiScale = f:GetScale()
                end
                return
            end
            local nx, ny = CursorUI()
            local d = sqrt((nx - cx) ^ 2 + (ny - cy) ^ 2)
            f:SetScale(FitWindowScale(startScale * d / startDist))
        end)
    end)
    grip:SetScript("OnMouseUp", function(selfG, button)
        selfG:SetScript("OnUpdate", nil)
        UI.resizingWindow = false
        if button == "RightButton" then
            if NS.DB then NS.DB.uiScaleMode = "auto" end
            self:RefreshWindowScale()
        elseif NS.DB then
            NS.DB.uiScaleMode = "manual"
            NS.DB.uiScale = f:GetScale()
        end
    end)
    grip:SetScript("OnEnter", function()
        GameTooltip:SetOwner(grip, "ANCHOR_TOPLEFT")
        GameTooltip:SetText("Drag to resize · Right-click to fit screen", 1, 0.82, 0.2)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function() GameTooltip:Hide() end)
    grip:SetScript("OnHide", function(selfG)
        selfG:SetScript("OnUpdate", nil)
        UI.resizingWindow = false
    end)
    self.resizeGrip = grip

    local scaleWatcher = CreateFrame("Frame")
    scaleWatcher:RegisterEvent("UI_SCALE_CHANGED")
    scaleWatcher:RegisterEvent("DISPLAY_SIZE_CHANGED")
    scaleWatcher:SetScript("OnEvent", function() self:RefreshWindowScale() end)
    self.scaleWatcher = scaleWatcher
end

function UI:ShowFlightPromptIfReady()
    if not NS.DB or NS.DB.flightPrompt == false then return end
    if self.mainFrame and self.mainFrame:IsShown() then return end
    if self.flightPrompt then
        self.flightPrompt:Show()
    end
end

function UI:HideFlightPrompt()
    if self.flightPrompt then
        self.flightPrompt:Hide()
    end
end
