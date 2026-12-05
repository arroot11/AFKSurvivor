local ADDON_NAME, NS = ...
local Data = NS.Data
local Engine = NS.Engine
local UI = NS.UI

local Addon = LibStub("AceAddon-3.0"):NewAddon(
    ADDON_NAME,
    "AceEvent-3.0",
    "AceTimer-3.0",
    "AceComm-3.0"
)
NS.Addon = Addon

local DEFAULTS = {
    global = {
        gold = 0,
        totalKills = 0,
        totalRuns = 0,
        honor = 0,
        streamerDefeats = 0,
        wins = 0,
        bestTime = 0,
        bestKills = 0,
        bestLevel = 1,
        highestUnlockedZone = 1,
        selectedZoneIndex = 1,
        classUnlockedZones = {},
        classSelectedZoneIndexes = {},
        selectedDifficulty = "NORMAL",
        legacyLevel = 1,
        legacyXP = 0,
        classTalentPoints = {},
        classTrees = {},
        muted = false,
        soundMediaOverrides = {},
        autoRacial = true,
        flightPrompt = true,
        characterGender = "MALE",
        uiScale = 1,
        minimapAngle = 215,
        leaderboards = {},
    },
}

local function ApplyDefaults(dst, src)
    for key, value in pairs(src) do
        if type(value) == "table" then
            if type(dst[key]) ~= "table" then
                dst[key] = {}
            end
            ApplyDefaults(dst[key], value)
        elseif dst[key] == nil then
            dst[key] = value
        end
    end
end

local function PrepareSavedVariables()
    if type(AFKSurvivorsDB) ~= "table" then
        AFKSurvivorsDB = {}
    end

    -- Older versions stored addon data directly in AFKSurvivorsDB. Move that
    -- same table under AceDB's global section so existing progress is retained.
    if type(AFKSurvivorsDB.global) ~= "table" then
        AFKSurvivorsDB = { global = AFKSurvivorsDB }
    end
end

local function MigrateTalentProgress(db)
    local version = tonumber(db.classTreeProgressVersion) or 0

    if version < 2 then
        local refund = 0
        for _, nodes in pairs(db.classTrees or {}) do
            if type(nodes) == "table" then
                for _, savedRank in pairs(nodes) do
                    local rank = tonumber(savedRank) or 0
                    for boughtRank = 0, rank - 1 do
                        refund = refund + 40 + boughtRank * 25
                    end
                end
            end
        end

        for _, talent in ipairs(Data.TALENTS or {}) do
            local rank = tonumber(db.talents and db.talents[talent.id]) or 0
            for boughtRank = 0, rank - 1 do
                refund = refund + (Data.GetTalentCost(talent, boughtRank) or 0)
            end
        end

        db.gold = (db.gold or 0) + refund
        db.classTrees = {}
        db.talents = {}
        db.classTalentPoints = db.classTalentPoints or {}
        version = 2
    end

    if version < 3 then
        db.classTalentPoints = db.classTalentPoints or {}
        for classId, nodes in pairs(db.classTrees or {}) do
            local refundedPoints = 0
            if type(nodes) == "table" then
                for _, savedRank in pairs(nodes) do
                    refundedPoints = refundedPoints + math.max(0, tonumber(savedRank) or 0)
                end
            end
            db.classTalentPoints[classId] = (db.classTalentPoints[classId] or 0) + refundedPoints
        end
        db.classTrees = {}

        for classId, savedPoints in pairs(db.classTalentPoints) do
            db.classTalentPoints[classId] = math.min(NS.Trees.MAX_CLASS_POINTS, math.max(0, tonumber(savedPoints) or 0))
        end
        version = 3
    end

    if version < 4 then
        db.classTalentPoints = db.classTalentPoints or {}
        for classId, nodes in pairs(db.classTrees or {}) do
            local refundedPoints = 0
            if type(nodes) == "table" then
                for _, savedRank in pairs(nodes) do
                    refundedPoints = refundedPoints + math.max(0, tonumber(savedRank) or 0)
                end
            end
            db.classTalentPoints[classId] = (tonumber(db.classTalentPoints[classId]) or 0) + refundedPoints
        end
        db.classTrees = {}

        for classId, savedPoints in pairs(db.classTalentPoints) do
            db.classTalentPoints[classId] = math.min(NS.Trees.MAX_CLASS_POINTS, math.max(0, tonumber(savedPoints) or 0))
        end
        version = 4
    end

    if version < 5 then
        db.classTalentPoints = db.classTalentPoints or {}
        db.classTalentFirstPoint = db.classTalentFirstPoint or {}
        for classId, nodes in pairs(db.classTrees or {}) do
            local refundedPoints = 0
            if type(nodes) == "table" then
                for _, savedRank in pairs(nodes) do
                    refundedPoints = refundedPoints + math.max(0, tonumber(savedRank) or 0)
                end
            end
            db.classTalentPoints[classId] = math.min(NS.Trees.MAX_CLASS_POINTS,
                math.max(0, (tonumber(db.classTalentPoints[classId]) or 0) + refundedPoints))
        end
        db.classTrees = {}
        for classId, savedPoints in pairs(db.classTalentPoints) do
            if (tonumber(savedPoints) or 0) > 0 then
                db.classTalentFirstPoint[classId] = true
            end
        end
        version = 5
    end

    if version < 6 then
        -- Talent node IDs now mirror the complete Forever trees, so refund
        -- ranks from the prototype layout before clearing its saved keys.
        db.classTalentPoints = db.classTalentPoints or {}
        for classId, nodes in pairs(db.classTrees or {}) do
            local refundedPoints = 0
            if type(nodes) == "table" then
                for _, savedRank in pairs(nodes) do
                    refundedPoints = refundedPoints + math.max(0, tonumber(savedRank) or 0)
                end
            end
            db.classTalentPoints[classId] = math.min(NS.Trees.MAX_CLASS_POINTS,
                math.max(0, (tonumber(db.classTalentPoints[classId]) or 0) + refundedPoints))
        end
        db.classTrees = {}
        version = 6
    end

    if (tonumber(db.zoneProgressVersion) or 0) < 2 then
        -- Area clears now belong to the class that earned them. The old
        -- account-wide unlock cannot safely be attributed to a class, so each
        -- class begins at area one under the new progression rules.
        db.classUnlockedZones = {}
        db.classSelectedZoneIndexes = {}
        for _, classId in ipairs(Data.CLASS_ORDER) do
            db.classUnlockedZones[classId] = 1
            db.classSelectedZoneIndexes[classId] = 1
        end
        db.highestUnlockedZone = 1
        db.selectedZoneIndex = 1
        db.zoneProgressVersion = 2
    end

    db.classUnlockedZones = type(db.classUnlockedZones) == "table" and db.classUnlockedZones or {}
    db.classSelectedZoneIndexes = type(db.classSelectedZoneIndexes) == "table" and db.classSelectedZoneIndexes or {}
    local overallHighestZone = 1
    for _, classId in ipairs(Data.CLASS_ORDER) do
        local unlocked = math.min(#Data.ZONES, math.max(1, math.floor(tonumber(db.classUnlockedZones[classId]) or 1)))
        db.classUnlockedZones[classId] = unlocked
        db.classSelectedZoneIndexes[classId] = math.min(unlocked,
            math.max(1, math.floor(tonumber(db.classSelectedZoneIndexes[classId]) or 1)))
        overallHighestZone = math.max(overallHighestZone, unlocked)
    end
    db.highestUnlockedZone = overallHighestZone

    db.classTreeProgressVersion = version
    -- Gear is run-only now. Discard the old armory loadout without touching
    -- the player's banked gold or class talent trees.
    db.unlockedGear = nil
    db.equippedGear = nil
    if db.uiScaleMode ~= "auto" and db.uiScaleMode ~= "manual" then
        local savedScale = tonumber(db.uiScale)
        db.uiScaleMode = savedScale and math.abs(savedScale - 1) > 0.001 and "manual" or "auto"
    end
    db.selectedSpecs = nil
end

function Addon:OnInitialize()
    PrepareSavedVariables()
    self.db = LibStub("AceDB-3.0"):New("AFKSurvivorsDB", DEFAULTS, true)
    NS.db = self.db
    NS.DB = self.db.global

    -- Keep the launch-time schema explicit while AceDB supplies its own safe
    -- defaults for any later-created nested records.
    ApplyDefaults(NS.DB, DEFAULTS.global)
    MigrateTalentProgress(NS.DB)
end

function Addon:OnEnable()
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    self:RegisterEvent("PLAYER_CONTROL_LOST")
    self:RegisterEvent("PLAYER_CONTROL_GAINED")

    UI:Init()
    if NS.Leaderboard then
        NS.Leaderboard:Connect()
    end

    SLASH_AFKSURVIVORS1 = "/afs"
    SLASH_AFKSURVIVORS2 = "/afksurvivors"
    SlashCmdList["AFKSURVIVORS"] = function(msg)
        local rawMsg = (msg or ""):match("^%s*(.-)%s*$")
        local soundArgs = rawMsg:match("^[Ss][Oo][Uu][Nn][Dd]%s*(.*)$")
        if soundArgs then
            local lsm = LibStub("LibSharedMedia-3.0", true)
            if not lsm then
                print("|cffffd100[AFK Survivor]|r LibSharedMedia-3.0 is not installed; built-in addon sounds still work.")
                return
            end
            local action, rest = soundArgs:match("^(%S+)%s*(.-)%s*$")
            local event, mediaName
            if rest and rest ~= "" then
                event, mediaName = rest:match("^(%S+)%s*(.-)%s*$")
            end
            action = (action or "help"):lower()
            event = event and event:lower()
            local soundEvents = {
                levelup = "LEVELUPSOUND", loot = "LOOTWINDOWOPEN", click = "IG_MAINMENU_OPTION_CHECKBOX_ON",
                clickoff = "IG_MAINMENU_OPTION_CHECKBOX_OFF", victory = "QUESTCOMPLETED",
                fail = "IG_QUEST_FAILED", boss = "RAID_BOSS_EMOTE_WARNING", damage = "PLAYER_DAMAGE",
                equip = "ITEM_QUALITY3_DESC", item = "ITEM_USE", cast = "SPELL_CAST",
                impact = "SPELL_IMPACT", support = "SUPPORT_CAST", melee = "MELEE_IMPACT",
            }
            if action == "list" then
                local names = lsm:List("sound") or {}
                if #names == 0 then
                    print("|cffffd100[AFK Survivor]|r No SharedMedia sounds are registered.")
                else
                    local shown = {}
                    for i = 1, math.min(25, #names) do shown[#shown + 1] = names[i] end
                    print("|cffffd100[AFK Survivor]|r SharedMedia sounds: " .. table.concat(shown, ", ") .. (#names > #shown and " ... (showing 25)" or ""))
                end
                return
            elseif action == "reset" and event and soundEvents[event] then
                NS.DB.soundMediaOverrides[soundEvents[event]] = nil
                print("|cffffd100[AFK Survivor]|r Reset SharedMedia sound for " .. event .. ".")
                return
            elseif action == "set" and event and soundEvents[event] and mediaName and mediaName ~= "" then
                if not lsm:Fetch("sound", mediaName, true) then
                    print("|cffffd100[AFK Survivor]|r Unknown SharedMedia sound: " .. mediaName .. ". Use /afs sound list.")
                    return
                end
                NS.DB.soundMediaOverrides[soundEvents[event]] = mediaName
                print("|cffffd100[AFK Survivor]|r Set " .. event .. " sound to " .. mediaName .. ".")
                return
            end
            print("|cffffd100[AFK Survivor]|r Sound commands: /afs sound list | /afs sound set <levelup|loot|click|clickoff|victory|fail|boss|damage|equip|item|cast|impact|support|melee> <media name> | /afs sound reset <event>")
            return
        end

        msg = rawMsg:lower()
        if msg == "reset" then
            if UI.mainFrame then
                UI.mainFrame:ClearAllPoints()
                UI.mainFrame:SetPoint("CENTER")
            end
            UI:OpenWindow()
        elseif msg == "mapid" then
            local id = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
            local info = id and C_Map.GetMapInfo and C_Map.GetMapInfo(id)
            print(string.format("|cffffd100[AFK Survivor]|r Map ID: %s (%s)", tostring(id), info and info.name or "unknown"))
        elseif msg == "top" then
            if NS.Leaderboard then
                NS.Leaderboard:Open(UI)
            end
        elseif msg == "stats" then
            local db = NS.DB
            print(string.format(
                "|cffffd100[AFK Survivor]|r Gold: %dg | Best Time: %02d:%02d | Best Kills: %d | Wins: %d",
                db.gold or 0, math.floor((db.bestTime or 0) / 60), math.floor(db.bestTime or 0) % 60,
                db.bestKills or 0, db.wins or 0
            ))
        else
            UI:ToggleWindow()
        end
    end
end

function Addon:PLAYER_REGEN_DISABLED()
    if Engine.state == "PLAYING" then
        Engine:PauseGame("Auto-Paused (Combat!)")
    end
    if UI.mainFrame then
        UI:SafeSetPropagate(UI.mainFrame, true)
        if not InCombatLockdown() then
            UI.mainFrame:EnableKeyboard(false)
        end
    end
end

function Addon:PLAYER_REGEN_ENABLED()
    if UI.mainFrame and not InCombatLockdown() then
        UI.mainFrame:EnableKeyboard(true)
        UI:SafeSetPropagate(UI.mainFrame, true)
    end
end

function Addon:PLAYER_CONTROL_LOST()
    if self.flightPromptTimer then
        self:CancelTimer(self.flightPromptTimer)
    end
    self.flightPromptTimer = self:ScheduleTimer("CheckFlightPrompt", 0.4)
end

function Addon:CheckFlightPrompt()
    self.flightPromptTimer = nil
    if UnitOnTaxi and UnitOnTaxi("player") then
        UI:ShowFlightPromptIfReady()
    end
end

function Addon:PLAYER_CONTROL_GAINED()
    UI:HideFlightPrompt()
end

function Addon:OnCommReceived(prefix, message, distribution, sender)
    if NS.Leaderboard then
        NS.Leaderboard:OnCommReceived(prefix, message, distribution, sender)
    end
end
