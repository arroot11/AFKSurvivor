local ADDON_NAME, NS = ...
local Data = NS.Data

-- Leaderboards: Longest Survival, Most Kills, Highest Level.
-- Each board keeps the top 10 entries, one per player (their best).
-- Saved per account in NS.DB.leaderboards, and shared with other
-- addon users over a hidden chat channel.
local Leaderboard = {}
NS.Leaderboard = Leaderboard

local PREFIX = "AFKSurvivors"
local CHANNEL = "AFKSurvivorsTop"
local MAX_ENTRIES = 10
local MAX_MESSAGE_LENGTH = 1024
local BOARDS = { "time", "kills", "level" }
local BOARD_TITLE = { time = "Longest Survival", kills = "Most Kills", level = "Highest Level" }
local Serialize = LibStub("LibSerialize")
local Deflate = LibStub("LibDeflate")

local floor = math.floor
local chanId = nil
local findAttempts = 0
local findTimer = nil

local function BaseBoardName(boardName)
    if BOARD_TITLE[boardName] then return boardName end
    if type(boardName) ~= "string" then return nil end
    local metric, classId = boardName:match("^(%a+)_([%w_]+)$")
    if BOARD_TITLE[metric] and Data.CLASSES[classId] then return metric, classId end
end

local function Board(name)
    if type(NS.DB.leaderboards) ~= "table" then
        NS.DB.leaderboards = {}
    end
    if type(NS.DB.leaderboards[name]) ~= "table" then
        NS.DB.leaderboards[name] = {}
    end

    local list = NS.DB.leaderboards[name]
    for i = #list, 1, -1 do
        local entry = list[i]
        local value = type(entry) == "table" and tonumber(entry.value)
        if type(entry) ~= "table" or type(entry.name) ~= "string" or not value or value < 1 or value > 100000000 or value ~= value then
            table.remove(list, i)
        else
            entry.value = floor(value)
            entry.name = entry.name:gsub("[|,%c]", ""):sub(1, 64)
            if entry.name == "" then
                table.remove(list, i)
            end
        end
    end

    table.sort(list, function(a, b) return a.value > b.value end)
    while #list > MAX_ENTRIES do
        table.remove(list)
    end
    return list
end

local function PlayerKey()
    local realm = (GetRealmName() or ""):gsub("%s", "")
    return (UnitName("player") or "?") .. "-" .. realm
end

local function ShortName(full)
    return (full or "?"):match("^(.-)%-") or full or "?"
end

-- Keeps one entry per player (their best), sorted high to low, trimmed to MAX_ENTRIES.
-- Returns true if the new entry made it onto the board.
local function Insert(boardName, entry)
    local list = Board(boardName)
    for i = #list, 1, -1 do
        if list[i].name == entry.name then
            if entry.value <= list[i].value then return false end
            table.remove(list, i)
        end
    end
    table.insert(list, entry)
    table.sort(list, function(a, b) return a.value > b.value end)
    while #list > MAX_ENTRIES do
        table.remove(list)
    end
    for _, e in ipairs(list) do
        if e == entry then return true end
    end
    return false
end

local function NormalizeEntry(boardName, entry)
    local metric, classFilter = BaseBoardName(boardName)
    if not metric or type(entry) ~= "table" then return nil end

    local value = tonumber(entry.value)
    if not value or value ~= value or value < 1 or value > 100000000 or floor(value) ~= value then
        return nil
    end

    local name = type(entry.name) == "string" and entry.name or ""
    name = name:gsub("[|,%c]", ""):sub(1, 64)
    if name == "" or name:match("^%s*$") then return nil end

    local function SafeId(id)
        if type(id) == "string" and #id <= 24 and id:match("^[%w_]+$") then
            return id
        end
    end

    local normalized = {
        name = name,
        value = value,
        class = SafeId(entry.class),
        race = SafeId(entry.race),
    }
    if classFilter and normalized.class ~= classFilter then return nil end
    return normalized
end

-- New entries use a compact serialized payload. Legacy E,... messages remain
-- readable so players on older addon versions can still contribute entries.
local function Encode(boardName, entry)
    local serialized = Serialize:Serialize({
        board = boardName,
        entry = {
            name = entry.name,
            value = entry.value,
            class = entry.class,
            race = entry.race,
        },
    })
    local compressed = Deflate:CompressDeflate(serialized)
    return "S," .. Deflate:EncodeForWoWAddonChannel(compressed)
end

function Leaderboard:Broadcast(boardName, entry)
    if not chanId or not NS.Addon then return end
    NS.Addon:SendCommMessage(PREFIX, Encode(boardName, entry), "CHANNEL", chanId, "NORMAL")
end

-- Called from Engine:CommitRunStats
function Leaderboard:Record(run)
    if not NS.DB or not run then return end
    local name = PlayerKey()
    local values = {
        time = floor(run.elapsed or 0),
        kills = run.kills or 0,
        level = run.level or 1,
    }
    for _, b in ipairs(BOARDS) do
        if values[b] > 0 then
            local entry = { name = name, value = values[b], class = run.classId, race = run.raceId }
            if Insert(b, entry) then
                self:Broadcast(b, entry)
            end
            local classBoard = b .. "_" .. tostring(run.classId or "")
            if Data.CLASSES[run.classId] and Insert(classBoard, entry) then
                self:Broadcast(classBoard, entry)
            end
        end
    end
    self:Refresh()
end

-- Re-sends your own entries after joining the channel
function Leaderboard:BroadcastOwn()
    local me = PlayerKey()
    for _, b in ipairs(BOARDS) do
        for _, e in ipairs(Board(b)) do
            if e.name == me then
                self:Broadcast(b, e)
            end
        end
        for _, classId in ipairs(Data.CLASS_ORDER) do
            for _, e in ipairs(Board(b .. "_" .. classId)) do
                if e.name == me then self:Broadcast(b .. "_" .. classId, e) end
            end
        end
    end
end

function Leaderboard:FindChannel()
    local id = GetChannelName and select(1, GetChannelName(CHANNEL)) or 0
    if id and id > 0 then
        chanId = id
        findAttempts = 0
        self:BroadcastOwn()
        return
    end
    findAttempts = findAttempts + 1
    if findAttempts < 6 and NS.Addon then
        if findTimer then
            NS.Addon:CancelTimer(findTimer)
        end
        findTimer = NS.Addon:ScheduleTimer(function()
            findTimer = nil
            self:FindChannel()
        end, 3)
    end
end

function Leaderboard:Connect()
    if not self.commRegistered and NS.Addon then
        NS.Addon:RegisterComm(PREFIX, "OnCommReceived")
        self.commRegistered = true
    end
    if JoinChannelByName then
        JoinChannelByName(CHANNEL)
    end
    findAttempts = 0
    self:FindChannel()
end

function Leaderboard:OnCommReceived(prefix, message, distribution, sender)
    if prefix ~= PREFIX or distribution ~= "CHANNEL" or type(message) ~= "string" then return end
    if #message > MAX_MESSAGE_LENGTH then return end

    local boardName, entry
    if message:sub(1, 2) == "S," then
        local encoded = message:sub(3)
        local ok, payload = pcall(function()
            local compressed = Deflate:DecodeForWoWAddonChannel(encoded)
            if not compressed then return nil end
            local serialized = Deflate:DecompressDeflate(compressed)
            if not serialized then return nil end
            local success, decoded = Serialize:Deserialize(serialized)
            if not success or type(decoded) ~= "table" then return nil end
            return decoded
        end)
        if not ok or type(payload) ~= "table" then return end
        boardName, entry = payload.board, payload.entry
    else
        local tag, value, name, class, race
        tag, boardName, value, name, class, race = strsplit(",", message)
        if tag ~= "E" then return end
        entry = { value = value, name = name, class = class, race = race }
    end

    local metric, classFilter = BaseBoardName(boardName)
    entry = NormalizeEntry(boardName, entry)
    if not entry then return end
    local changed = false
    if classFilter then
        if Insert(boardName, entry) then
            self:Broadcast(boardName, entry)
            changed = true
        end
        if Insert(metric, entry) then
            self:Broadcast(metric, entry)
            changed = true
        end
    else
        if Insert(metric, entry) then
            self:Broadcast(metric, entry)
            changed = true
        end
        if entry.class and Data.CLASSES[entry.class] and Insert(metric .. "_" .. entry.class, entry) then
            self:Broadcast(metric .. "_" .. entry.class, entry)
            changed = true
        end
    end
    if changed then
        -- Relay new records so players can converge on the same lists.
        self:Refresh()
    end
end

-- Panel -----------------------------------------------------------------

local function FormatValue(boardName, v)
    if boardName == "time" then
        return string.format("%d:%02d", floor(v / 60), v % 60)
    elseif boardName == "level" then
        return "Lv " .. v
    end
    return tostring(v)
end

local function ClassHex(cls)
    local c = cls and Data.CLASSES[cls] and Data.CLASSES[cls].color
    if not c then return "|cffffffff" end
    return string.format("|cff%02x%02x%02x", floor(c[1] * 255 + 0.5), floor(c[2] * 255 + 0.5), floor(c[3] * 255 + 0.5))
end

local CLASS_ICON_COORDS = {
    WARRIOR = { 0, 0.25, 0, 0.25 }, MAGE = { 0.25, 0.49, 0, 0.25 },
    ROGUE = { 0.49, 0.73, 0, 0.25 }, DRUID = { 0.73, 0.97, 0, 0.25 },
    HUNTER = { 0, 0.25, 0.25, 0.5 }, SHAMAN = { 0.25, 0.49, 0.25, 0.5 },
    PRIEST = { 0.49, 0.73, 0.25, 0.5 }, WARLOCK = { 0.73, 0.97, 0.25, 0.5 },
    PALADIN = { 0, 0.25, 0.5, 0.75 },
}

local function ClassIconMarkup(classId, size)
    local c = CLASS_ICON_COORDS[classId]
    if not c then return "" end
    return string.format("|TInterface\\TargetingFrame\\UI-Classes-Circles:%d:%d:0:0:256:256:%s:%s:%s:%s|t",
        size, size, c[1], c[2], c[3], c[4])
end

function Leaderboard:Init(ui)
    self.ui = ui

    -- Preserve class-specific views for records saved before class boards existed.
    for _, b in ipairs(BOARDS) do
        for _, entry in ipairs(Board(b)) do
            if entry.class and Data.CLASSES[entry.class] then
                Insert(b .. "_" .. entry.class, entry)
            end
        end
    end

    -- Match the gold inset panel used by the other addon pages. The outer
    -- addon window already owns the title bar, portrait, and close button.
    local p = CreateFrame("Frame", "AFKSurvivorsLeaderboard", ui.arena, "BackdropTemplate")
    p:SetAllPoints()
    p:SetFrameLevel(ui.arena:GetFrameLevel() + 26)
    p:EnableMouse(true)
    p:Hide()
    NS.Style.ApplyPanel(p, 0.05, 0.04, 0.06, 0.96, 0.78, 0.65, 0.32, 1.0)
    self.panel = p

    local title = p:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -14)
    title:SetText("All Classes Leaderboard")
    self.viewTitle = title

    local sub = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOP", 0, -39)
    sub:SetText("Best local records, shared with addon users in your chat channel.")

    self.tabButtons = {}
    local function AddTab(label, classId, y)
        local class = classId and Data.CLASSES[classId]
        local button = NS.Style.CreateTab(p, 112, 32, label, class and class.icon, function()
            self:SetClassFilter(classId)
        end, classId)
        button:SetPoint("TOPLEFT", p, "TOPLEFT", 10, -64 - y)
        self.tabButtons[#self.tabButtons + 1] = { button = button, classId = classId, label = label }
    end
    AddTab("All Classes", nil, 0)
    for index, classId in ipairs(Data.CLASS_ORDER) do
        local class = Data.CLASSES[classId]
        AddTab(class and class.name or classId, classId, index * 37)
    end

    self.cols = {}
    -- Keep the class filters in their existing left rail and use the rest of
    -- the full-width panel for all three score columns.
    local sidePadding, rightPadding, columnGap = 142, 18, 8
    local columnWidth = (ui.arena:GetWidth() - sidePadding - rightPadding - columnGap * 2) / 3
    for c, b in ipairs(BOARDS) do
        local x = sidePadding + (c - 1) * (columnWidth + columnGap)
        local head = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        head:SetPoint("TOPLEFT", x, -67)
        head:SetWidth(columnWidth)
        head:SetJustifyH("CENTER")
        head:SetText(BOARD_TITLE[b])

        local rows = {}
        for i = 1, MAX_ENTRIES do
            local fs = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            fs:SetPoint("TOPLEFT", x, -96 - (i - 1) * 27)
            fs:SetWidth(columnWidth)
            fs:SetWordWrap(false)
            fs:SetJustifyH("LEFT")
            rows[i] = fs
        end
        self.cols[c] = { board = b, rows = rows }
    end

    self:SetClassFilter(nil)

end

function Leaderboard:SetClassFilter(classId)
    if classId and not Data.CLASSES[classId] then classId = nil end
    self.activeClass = classId
    for _, tab in ipairs(self.tabButtons or {}) do
        local selected = tab.classId == classId
        tab.button:SetSelected(selected)
    end
    if self.viewTitle then
        local class = classId and Data.CLASSES[classId]
        self.viewTitle:SetText(class and (class.name .. " Leaderboard") or "All Classes Leaderboard")
    end
    self:Refresh()
end

function Leaderboard:Refresh()
    if not self.panel or not self.cols or not NS.DB then return end
    for _, col in ipairs(self.cols) do
        local boardName = self.activeClass and (col.board .. "_" .. self.activeClass) or col.board
        local list = Board(boardName)
        for i, fs in ipairs(col.rows) do
            local e = list[i]
            if e then
                fs:SetText(string.format("|cffffd100%d.|r %s %s%s|r  %s",
                    i, ClassIconMarkup(e.class, 14), ClassHex(e.class), ShortName(e.name), FormatValue(col.board, e.value)))
            else
                fs:SetText("|cff777777" .. i .. ".  -|r")
            end
        end
    end
end

function Leaderboard:Open(ui)
    ui:OpenWindow()
    if NS.Engine.state == "PLAYING" then
        NS.Engine:PauseGame("Paused")
    end
    if ui.titleOverlay then ui.titleOverlay:Hide() end
    if ui.armoryOverlay then ui.armoryOverlay:Hide() end
    if ui.honorOverlay then ui.honorOverlay:Hide() end
    if ui.SetMenuTab then ui:SetMenuTab("leaderboard") end
    self:SetClassFilter(self.activeClass)
    self.panel:Show()
end

function Leaderboard:Close()
    self.panel:Hide()
    local eng = NS.Engine
    if not eng.run or eng.state == "TITLE" or eng.state == "GAMEOVER" or eng.state == "VICTORY" then
        self.ui:ShowTitleScreen()
    end
end
