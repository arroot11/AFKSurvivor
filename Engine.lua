local ADDON_NAME, NS = ...
local Data = NS.Data

local Engine = {}
NS.Engine = Engine

local abs, sqrt, cos, sin, atan2, min, max, floor, random =
    math.abs, math.sqrt, math.cos, math.sin, math.atan2, math.min, math.max, math.floor, math.random

local TWO_PI = math.pi * 2

-- Bonus from the class talent tree (Trees.lua)
local function TB(classId, key)
    if NS.Trees then return NS.Trees:Bonus(classId, key) end
    return 0
end

local function GetRunFaction(run)
    local race = run and Data.RACES[run.raceId]
    return race and race.faction
end

local function GetZoneBossId(zone, faction)
    return (zone.bossByFaction and faction and zone.bossByFaction[faction]) or zone.bossId
end

local function GetZonePool(zone, faction)
    return (zone.poolByFaction and faction and zone.poolByFaction[faction]) or zone.pool
end

Engine.state = "TITLE" -- TITLE, PLAYING, PAUSED, LEVELUP, GEARUP, GEARCONFIRM, CHEST, VICTORY, GAMEOVER
Engine.selectedClassId = "WARRIOR"
Engine.selectedRaceId = "HUMAN"
Engine.selectedGender = "MALE"
Engine.selectedZoneIndex = 1
Engine.mouseSteer = false
Engine.mouseHeld = false
Engine.keysDown = {}

-- Aliases used by older engine call sites, mapped to actual SoundKit names.
local SOUNDKIT_ALIASES = {
    LEVELUPSOUND = "LEVELUP",
    QUESTCOMPLETED = "QUEST_COMPLETE",
    IG_QUEST_LIST_OPEN = "IG_QUEST_LOG_OPEN",
    LOOTWINDOWOPEN = "LOOT_WINDOW_OPEN",
}
-- FileDataIDs are playable through PlaySoundFile on current WoW clients and
-- WoW Forever. These are classic game sounds, not paths into the client MPQs.
local SOUND_FILE_IDS = {
    LEVELUPSOUND = 569593,
    SPELL_CAST = 568119,       -- PreCastFrostMagicLow
    SPELL_IMPACT = 568516,     -- LightningBoltImpact
    SUPPORT_CAST = 569763,     -- HolyCast
    MELEE_IMPACT = 569059,     -- Strike
    PLAYER_DAMAGE = 567916,    -- Sword hit against plate
}
-- Stable legacy SoundKit IDs used by WoW UI controls.
local SOUNDKIT_FALLBACKS = {
    IG_MAINMENU_OPTION_CHECKBOX_ON = 856,
    IG_MAINMENU_OPTION_CHECKBOX_OFF = 857,
    LEVELUPSOUND = 888,
}

local function SafePlaySound(kitName)
    if NS.DB and NS.DB.muted then return false end

    local lsm = LibStub and LibStub("LibSharedMedia-3.0", true)
    local customMedia = NS.DB and NS.DB.soundMediaOverrides and NS.DB.soundMediaOverrides[kitName]
    if lsm and customMedia and PlaySoundFile then
        local path = lsm:Fetch("sound", customMedia, true)
        if path then
            -- SharedMedia sounds are addon-provided files. Use Master like
            -- other SharedMedia consumers so the chosen alert isn't blocked
            -- by a disabled effects-only channel.
            local ok, handle = pcall(PlaySoundFile, path, "Master")
            if ok and handle then return true end
        end
    end

    local soundKitName = SOUNDKIT_ALIASES[kitName] or kitName
    local soundKitId = (SOUNDKIT and (SOUNDKIT[kitName] or SOUNDKIT[soundKitName])) or SOUNDKIT_FALLBACKS[kitName]
    if soundKitId and PlaySound then
        local ok, played = pcall(PlaySound, soundKitId, "Master")
        if ok and played ~= false then return true end
    end
    local fileId = SOUND_FILE_IDS[kitName]
    if fileId and PlaySoundFile then
        local ok, willPlay, handle = pcall(PlaySoundFile, fileId, "Master")
        if ok and (willPlay or handle) then return true end
    end
    return false
end
Engine.PlaySFX = SafePlaySound

local function PlayRunCue(alias, minInterval)
    local run = Engine.run
    if not run then return false end
    run.soundCueTimes = run.soundCueTimes or {}
    local now = run.elapsed or 0
    if now < (run.soundCueTimes[alias] or -1) + (minInterval or 0) then return false end
    run.soundCueTimes[alias] = now
    return SafePlaySound(alias)
end

local function DistSq(x1, y1, x2, y2)
    local dx = x2 - x1
    local dy = y2 - y1
    return dx * dx + dy * dy
end

local function Clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function AngleDiff(a, b)
    return ((a - b + math.pi) % TWO_PI) - math.pi
end

local function GearSlotLabel(slotId)
    for _, slot in ipairs(Data.GEAR_SLOTS or {}) do
        if slot.id == slotId then return slot.label end
    end
    return slotId or "Slot"
end

local function ChoiceKey(choice)
    return choice.evoId or choice.gearId or choice.id or choice.kind
end

local function BuildGearBonuses(classId, equipped, focusId)
    local totals, setCounts = {}, { [0] = 0, [1] = 0 }
    for _, itemId in pairs(equipped or {}) do
        local item = Data.GEAR_ITEMS[itemId]
        if item and (not item.classId or item.classId == classId) then
            if item.classId == classId and item.setTier ~= nil then
                setCounts[item.setTier] = (setCounts[item.setTier] or 0) + 1
            end
            for key, value in pairs(item.stats or {}) do totals[key] = (totals[key] or 0) + value end
        end
    end
    local classSets = Data.CLASS_GEAR[classId] or {}
    for tier, count in pairs(setCounts) do
        if classSets[tier] then
            for threshold, bonuses in pairs(Data.GetSetBonuses(classId, tier, focusId)) do
                if count >= threshold then
                    for key, value in pairs(bonuses) do totals[key] = (totals[key] or 0) + value end
                end
            end
        end
    end
    return totals, setCounts
end

local function GearCandidates(run, excluded)
    local candidates = {}
    excluded = excluded or {}
    for _, itemId in ipairs(Data.GEAR_ORDER or {}) do
        local item = Data.GEAR_ITEMS[itemId]
        local currentId = item and run.gear[item.slot]
        local current = currentId and Data.GEAR_ITEMS[currentId]
        if item
            and Data.IsGearUsable(item, run.classId)
            and (item.minLevel or 1) <= (run.level or 1)
            and (not current or (item.power or 0) > (current.power or 0))
            and not excluded[item.id] and not excluded[item.name]
            and not (run.blocked and run.blocked[item.id]) then
            table.insert(candidates, item)
        end
    end
    return candidates
end

local function PickGearCandidate(engine, run, excluded)
    local candidates = GearCandidates(run, excluded)
    local totalWeight = 0
    local weighted = {}
    for _, item in ipairs(candidates) do
        local weight = item.dropWeight or 1
        totalWeight = totalWeight + weight
        table.insert(weighted, { item = item, weight = weight })
    end
    if totalWeight <= 0 then return nil end
    local roll = random() * totalWeight
    local accumulated = 0
    for _, entry in ipairs(weighted) do
        accumulated = accumulated + entry.weight
        if roll <= accumulated then return entry.item end
    end
    return weighted[#weighted].item
end

function Engine:GetGearBonus(key)
    local bonuses = self.run and self.run.gearBonuses
    return bonuses and bonuses[key] or 0
end

function Engine:EquipRunGear(itemId)
    local run = self.run
    local item = Data.GEAR_ITEMS[itemId]
    if not run or not Data.IsGearUsable(item, run.classId) then return false end

    local currentId = run.gear[item.slot]
    local current = currentId and Data.GEAR_ITEMS[currentId]
    if current and (current.power or 0) >= (item.power or 0) then return false end

    local oldMaxHPBonus = (run.gearBonuses.maxHP or 0) + (run.gearBonuses.stamina or 0) * 1.5
    if item.slot == "mainHand" and item.weaponHand == "twoHand" then
        run.gear.offHand = nil
    elseif item.slot == "offHand" and item.weaponType == "Shield" then
        local mainHand = run.gear.mainHand and Data.GEAR_ITEMS[run.gear.mainHand]
        if mainHand and mainHand.weaponHand == "twoHand" then run.gear.mainHand = nil end
    end
    run.gear[item.slot] = item.id
    run.gearBonuses, run.gearSetCounts = BuildGearBonuses(run.classId, run.gear, run.focusId)
    local maxHPChange = (run.gearBonuses.maxHP or 0) + (run.gearBonuses.stamina or 0) * 1.5 - oldMaxHPBonus
    run.player.maxHP = max(1, run.player.maxHP + maxHPChange)
    if maxHPChange > 0 then
        run.player.hp = min(run.player.maxHP, run.player.hp + maxHPChange)
    else
        run.player.hp = min(run.player.hp, run.player.maxHP)
    end
    if NS.UI and NS.UI.RefreshCharacterPanel then NS.UI:RefreshCharacterPanel() end
    return true
end

function Engine:GetHighestUnlockedZone(classId)
    classId = classId or self.selectedClassId or "WARRIOR"
    local progress = NS.DB and NS.DB.classUnlockedZones
    local unlocked = progress and progress[classId] or 1
    return min(#Data.ZONES, max(1, floor(tonumber(unlocked) or 1)))
end

function Engine:ResetRun(classId, raceId, zoneIndex)
    classId = classId or self.selectedClassId or "WARRIOR"
    if not Data.CLASSES[classId] then classId = "WARRIOR" end
    raceId = raceId or self.selectedRaceId or "HUMAN"
    if not Data.RACES[raceId] or not Data.IsRaceClassAllowed(classId, raceId) then
        raceId = Data.GetFirstRaceForClass(classId) or "HUMAN"
    end
    local highestUnlockedZone = self:GetHighestUnlockedZone(classId)
    zoneIndex = floor(tonumber(zoneIndex or self.selectedZoneIndex) or 1)
    zoneIndex = min(highestUnlockedZone, max(1, zoneIndex))
    local zone = Data.ZONES[zoneIndex] or Data.ZONES[1]
    local difficultyId = NS.DB and NS.DB.selectedDifficulty or "NORMAL"
    local difficulty = Data.DIFFICULTIES[difficultyId] or Data.DIFFICULTIES.NORMAL
    if not Data.DIFFICULTIES[difficultyId] then difficultyId = "NORMAL" end
    if NS.DB then NS.DB.selectedDifficulty = difficultyId end
    self.selectedDifficultyId = difficultyId
    local gender = NS.DB and NS.DB.characterGender
    if gender ~= "FEMALE" then gender = "MALE" end

    local cls = Data.CLASSES[classId] or Data.CLASSES.WARRIOR
    local race = Data.RACES[raceId] or Data.RACES.HUMAN
    local focusId = NS.Trees and NS.Trees:GetFocusId(classId)
    local focus = focusId and Data.GetClassFocus(classId, focusId)
    local focusBonuses = focus and focus.bonuses or {}
    self.selectedClassId = classId
    self.selectedRaceId = raceId
    self.selectedGender = gender
    self.selectedZoneIndex = zoneIndex
    if NS.DB then
        NS.DB.selectedZoneIndex = zoneIndex
        NS.DB.classSelectedZoneIndexes = NS.DB.classSelectedZoneIndexes or {}
        NS.DB.classSelectedZoneIndexes[classId] = zoneIndex
    end

    local spellPool = {}
    local spellPoolSet = {}
    local startWeapon = cls.startWeapon
    local startWeapons = cls.startWeapons or (startWeapon and { startWeapon }) or {}
    local starterWeaponSet = {}
    for _, weaponId in ipairs(startWeapons) do
        starterWeaponSet[weaponId] = true
        if Data.WEAPONS[weaponId] and not spellPoolSet[weaponId] then
            spellPoolSet[weaponId] = true
            table.insert(spellPool, weaponId)
        end
    end

    -- A specialization's level-up spell pool is built only from spell-granting
    -- talents the player actually owns in that tree. Starting spells stay
    -- available as rank-ups and never require a talent purchase.
    if focusId and NS.Trees then
        for _, node in ipairs(NS.Trees:Nodes(classId)) do
            if node.branchId == focusId and NS.Trees:GetRank(classId, node.id) > 0 then
                for _, spellId in ipairs(node.spellUnlocks or {}) do
                    if Data.WEAPONS[spellId] and not spellPoolSet[spellId] then
                        spellPoolSet[spellId] = true
                        table.insert(spellPool, spellId)
                    end
                end
            end
        end
    end

    local startingGear = {}
    local starterWeaponItemId = Data.CLASS_STARTER_WEAPONS and Data.CLASS_STARTER_WEAPONS[classId]
    if starterWeaponItemId and Data.GEAR_ITEMS[starterWeaponItemId] then
        startingGear.mainHand = starterWeaponItemId
    end
    local gearBonuses, gearSetCounts = BuildGearBonuses(classId, startingGear, focusId)
    local starterBonuses = cls.starterBonuses or {}
    local staminaBonus = ((race.attributes and race.attributes.stamina) or 0)
        + TB(classId, "stamina")
        + ((focus and focus.attributeBonuses and focus.attributeBonuses.stamina) or 0)
        + (gearBonuses.stamina or 0)
    local baseStaminaHP = ((cls.attributes and cls.attributes.stamina) or 0) * 0.5
    local bonusHP = baseStaminaHP + (race.maxHP or 0) + TB(classId, "maxHP") + (focusBonuses.maxHP or 0)
        + (gearBonuses.maxHP or 0) + (starterBonuses.maxHP or 0) + staminaBonus * 1.5

    local startHP = cls.maxHP + bonusHP
    local revives = floor(TB(classId, "revives") + 0.0001)

    self.run = {
        classId = classId,
        raceId = raceId,
        gender = gender,
        starterWeapon = startWeapon,
        starterWeapons = starterWeaponSet,
        starterBonuses = starterBonuses,
        focusId = focusId,
        focusName = focus and focus.name or (NS.Trees and NS.Trees:GetFocusName(classId)) or "No Focus Yet",
        focus = focus,
        focusBonuses = focusBonuses,
        spellPool = spellPool,
        elapsed = 0,
        zoneIndex = zoneIndex,
        difficultyId = difficultyId,
        difficultyName = difficulty.name,
        kills = 0,
        bossesDefeated = 0,
        goldEarned = 0,
        committedGold = 0,
        committedKills = 0,
        runCounted = false,
        level = 1,
        xp = 0,
        xpToNext = 10,
        endless = false,
        victoryClaimed = false,
        zoneBossSpawned = false,
        rewardedRunLevels = 0,
        rewardedBosses = 0,
        victoryBonusRewarded = false,
        legacyXPEarned = 0,
        talentPointsEarned = 0,
        spawnTimer = 0.4,
        eliteTimer = 50,
        streamerSpawnTimer = random(65, 145),
        nextEntityId = 1,
        player = {
            x = 0,
            y = 0,
            vx = 0,
            vy = 0,
            facingX = 1,
            facingY = 0,
            hp = startHP,
            maxHP = startHP,
            iFrames = 0,
            flashTimer = 0,
            revivesLeft = revives,
            racialCD = 0,
            racialBuffTimer = 0,
            shield = 0,
            shieldTimer = 0,
            activeBuffs = {},
        },
        gear = startingGear,
        gearBonuses = gearBonuses,
        gearSetCounts = gearSetCounts,
        weapons = {},
        weaponOrder = {},
        passives = {},
        passiveOrder = {},
        enemies = {},
        projectiles = {},
        pickups = {},
        zones = {},
        totems = {},
        bolts = {},
        bursts = {},
        floatingTexts = {},
        orbitHits = {},
        auraPulseTimer = 0,
        pendingLevelUps = 0,
        lastLevelUpServed = 1,
        currentChoices = nil,
        gearChoices = nil,
        bankedRewards = {},
        openingBankedReward = nil,
        chestRewards = nil,
        activeBoss = nil,
    }

    -- Every Hunter starts with a companion, regardless of talent focus.
    if classId == "HUNTER" then
        self.run.hunterPet = { x = -28, y = -18, timer = 0 }
    end

    for _, weaponId in ipairs(startWeapons) do
        self:GrantWeapon(weaponId)
    end
    self:InitResource(classId)
    if NS.Vendor then NS.Vendor:OnRunStart(self.run) end
    self.keysDown = {}
    self.mouseHeld = false
    self.state = "PLAYING"

    if NS.UI then
        NS.UI:ReleaseAllPooled()
        NS.UI:OnRunStarted()
        NS.UI:UpdateZoneAppearance(zone, true, zoneIndex)
    end
    SafePlaySound("IG_QUEST_LIST_OPEN")
end

-- Resources, like classic WoW: Warriors use rage, Rogues use energy, everyone else uses mana.
local RESOURCE_KIND = { WARRIOR = "rage", ROGUE = "energy" }
local RESOURCE_TUNE = {
    mana = { max = 100, maxPerLevel = 6, regenBase = 9, regenPerLevel = 0.3, cost = 4 },
    energy = { max = 100, start = 100, regen = 14, cost = 8 },
    rage = { max = 100, start = 30, gainOnHit = 1.5, decay = 4, cost = 15 },
}

function Engine:InitResource(classId)
    local kind = RESOURCE_KIND[classId] or "mana"
    local t = RESOURCE_TUNE[kind]
    local run = self.run
    local maxResource = t.max + (kind == "mana" and self:GetAttribute("intellect") * 1.25 or 0)
        + ((run.starterBonuses and run.starterBonuses.resourceMax) or 0)
        + TB(classId, "resourceMax")
        + self:GetFocusBonus("resourceMax")
        + self:GetGearBonus("resourceMax")
        + (kind == "mana" and self:GetAttributeDelta("intellect") * 2 or 0)
    self.run.res = {
        kind = kind,
        cur = t.start or maxResource,
        max = maxResource,
        lastHit = -99,
    }
end

function Engine:GetSpellCost(stats, weaponId)
    local run = self.run
    if run and (weaponId == run.starterWeapon or (run.starterWeapons and run.starterWeapons[weaponId])) then return 0 end
    local res = run and run.res
    if not res then return 0 end
    return stats.cost or RESOURCE_TUNE[res.kind].cost
end

-- Spends the cost if available. Returns false when the spell can't be cast yet.
function Engine:SpendResource(cost)
    local res = self.run and self.run.res
    if not res or cost <= 0 then return true end
    if res.cur < cost then return false end
    res.cur = res.cur - cost
    return true
end

-- Rage builds when you hit enemies
function Engine:OnDealtDamage()
    local run = self.run
    local res = run and run.res
    if res and res.kind == "rage" then
        res.cur = min(res.max, res.cur + RESOURCE_TUNE.rage.gainOnHit)
        res.lastHit = run.elapsed
    end
end

-- Mana and energy regenerate; rage drains when you stop hitting
function Engine:TickResource(dt)
    local run = self.run
    local res = run and run.res
    if not res then return end
    if res.kind == "mana" then
        local t = RESOURCE_TUNE.mana
        res.max = t.max + self:GetAttribute("intellect") * 1.25 + ((run.starterBonuses and run.starterBonuses.resourceMax) or 0)
            + TB(run.classId, "resourceMax") + self:GetFocusBonus("resourceMax")
            + self:GetGearBonus("resourceMax") + self:GetAttributeDelta("intellect") * 2
            + t.maxPerLevel * (run.level - 1)
        local regen = t.regenBase + t.regenPerLevel * run.level + self:GetAttribute("spirit") * 0.06
            + TB(run.classId, "resourceRegen") + self:GetFocusBonus("resourceRegen")
            + self:GetGearBonus("resourceRegen")
        res.cur = min(res.max, res.cur + regen * dt)
    elseif res.kind == "energy" then
        local regen = RESOURCE_TUNE.energy.regen + TB(run.classId, "resourceRegen")
            + self:GetFocusBonus("resourceRegen") + self:GetGearBonus("resourceRegen")
        res.cur = min(res.max, res.cur + regen * dt)
    elseif res.kind == "rage" then
        if run.elapsed - res.lastHit > 2 then
            res.cur = max(0, res.cur - RESOURCE_TUNE.rage.decay * dt)
        end
    end
end

-- Stat calculations
function Engine:GetPassiveRank(id)
    if not self.run then return 0 end
    return self.run.passives[id] or 0
end

function Engine:GetFocusBonus(key)
    local bonuses = self.run and self.run.focusBonuses
    return bonuses and bonuses[key] or 0
end

function Engine:GetStarterBonus(key)
    local bonuses = self.run and self.run.starterBonuses
    return bonuses and bonuses[key] or 0
end

function Engine:GetAttribute(key)
    local run = self.run
    local cls = run and Data.CLASSES[run.classId]
    if not cls then return 0 end
    local race = Data.RACES[run.raceId]
    local racial = race and race.attributes and race.attributes[key] or 0
    local focus = run.focus and run.focus.attributeBonuses and run.focus.attributeBonuses[key] or 0
    return ((cls.attributes and cls.attributes[key]) or 0) + racial + focus
        + TB(run.classId, key) + self:GetGearBonus(key)
end

function Engine:GetAttributeDelta(key)
    local run = self.run
    local cls = run and Data.CLASSES[run.classId]
    if not cls then return 0 end
    return self:GetAttribute(key) - ((cls.attributes and cls.attributes[key]) or 0)
end

function Engine:GetActiveBuffBonus(key)
    local player = self.run and self.run.player
    local total = 0
    for _, buff in pairs((player and player.activeBuffs) or {}) do
        if buff.remaining > 0 and buff.bonuses then total = total + (buff.bonuses[key] or 0) end
    end
    return total
end

function Engine:GetDamageMult()
    local run = self.run
    local cls = Data.CLASSES[run.classId]
    local race = Data.RACES[run.raceId]
    local mult = cls.damageMult * (race.damageMult or 1.0)
    local primaryAttribute = run.focus and run.focus.primaryAttribute
    local primaryStat = primaryAttribute and self:GetAttribute(primaryAttribute) or 0
    local add = 0.15 * self:GetPassiveRank("MIGHT") + TB(run.classId, "damage") + self:GetFocusBonus("damage")
        + self:GetGearBonus("damage") + self:GetStarterBonus("damage")
        + max(-0.12, primaryStat * 0.0035)
        + self:GetActiveBuffBonus("damage")
    if run.vendorBuffs and run.vendorBuffs.power > 0 then add = add + 0.30 end
    if run.player.racialBuffTimer > 0 then
        if run.raceId == "DWARF" then add = add + 0.25 end
        if run.raceId == "ORC" then add = add + 0.40 end
    end
    return mult * (1 + add)
end

function Engine:GetMoveSpeed()
    local run = self.run
    local cls = Data.CLASSES[run.classId]
    local race = Data.RACES[run.raceId]
    local mult = (race.moveSpeedMult or 1.0)
    local add = 0.10 * self:GetPassiveRank("CHEETAH") + TB(run.classId, "moveSpeed") + self:GetFocusBonus("moveSpeed")
        + self:GetGearBonus("moveSpeed") + self:GetStarterBonus("moveSpeed")
        + self:GetAttributeDelta("agility") * 0.001 + self:GetActiveBuffBonus("moveSpeed")
    if run.player.racialBuffTimer > 0 and run.raceId == "GNOME" then
        add = add + 0.40
    end
    if run.vendorBuffs and run.vendorBuffs.swift > 0 then add = add + 0.30 end
    return cls.moveSpeed * mult * (1 + add)
end

function Engine:GetCooldownMult()
    local run = self.run
    local cls = Data.CLASSES[run.classId]
    local race = Data.RACES[run.raceId]
    local cd = cls.cooldownMult * (race.cooldownMult or 1.0)
    local red = 0.08 * self:GetPassiveRank("INTELLECT") + TB(run.classId, "cooldown") + self:GetFocusBonus("cooldown")
        + self:GetGearBonus("cooldown") + self:GetAttributeDelta("intellect") * 0.001
        + self:GetActiveBuffBonus("cooldown")
    if run.player.racialBuffTimer > 0 then
        if run.raceId == "ORC" then red = red + 0.15 end
        if run.raceId == "TROLL" then
            local lowHP = (run.player.hp / max(1, run.player.maxHP)) < 0.5
            red = red + (lowHP and 0.50 or 0.35)
        end
    end
    return cd * max(0.32, 1 - red)
end

function Engine:GetPickupRadius()
    local run = self.run
    local cls = Data.CLASSES[run.classId]
    local race = Data.RACES[run.raceId]
    local add = 0.30 * self:GetPassiveRank("MAGNET") + TB(run.classId, "pickup") + self:GetFocusBonus("pickup")
        + self:GetGearBonus("pickup") + self:GetStarterBonus("pickup") + self:GetActiveBuffBonus("pickup")
    if run.player.racialBuffTimer > 0 and run.raceId == "HUMAN" then
        add = add + 0.40
    end
    return cls.pickupRadius * (race.pickupMult or 1.0) * (1 + add)
end

function Engine:GetAreaMult()
    return 1 + 0.12 * self:GetPassiveRank("MOON_IDOL") + TB(self.run.classId, "area")
        + self:GetFocusBonus("area") + self:GetGearBonus("area") + self:GetActiveBuffBonus("area")
end

function Engine:GetArmor()
    local run = self.run
    local cls = Data.CLASSES[run.classId]
    local race = Data.RACES[run.raceId]
    local armor = cls.armor + (race.armor or 0) + 2.0 * self:GetPassiveRank("THORIUM") + self:GetStarterBonus("armor")
    armor = armor + self:GetGearBonus("armor")
    if run.player.racialBuffTimer > 0 and run.raceId == "DWARF" then
        armor = armor + 8
    end
    if run.vendorBuffs then armor = armor + run.vendorBuffs.armor end
    armor = armor + TB(run.classId, "armor") + self:GetFocusBonus("armor")
    armor = armor + self:GetAttributeDelta("strength") * 0.04 + self:GetAttributeDelta("stamina") * 0.08
        + self:GetActiveBuffBonus("armor")
    return armor
end

function Engine:GetDamageReduction()
    local run = self.run
    return min(0.70, TB(run.classId, "damageReduction") + self:GetFocusBonus("damageReduction")
        + self:GetGearBonus("damageReduction") + self:GetStarterBonus("damageReduction")
        + self:GetAttributeDelta("stamina") * 0.001 + self:GetActiveBuffBonus("damageReduction"))
end

function Engine:GetRegen()
    local cls = Data.CLASSES[self.run.classId]
    local race = Data.RACES[self.run.raceId]
    return cls.regen + (race.regen or 0) + 0.5 * self:GetPassiveRank("FORTITUDE")
        + TB(self.run.classId, "regen") + self:GetFocusBonus("regen") + self:GetGearBonus("regen")
        + self:GetStarterBonus("regen") + self:GetAttributeDelta("spirit") * 0.04
        + self:GetActiveBuffBonus("regen")
end

function Engine:GetCritChance()
    local run = self.run
    local cls = Data.CLASSES[run.classId]
    local c = (cls.critChance or 0.05) + 0.07 * self:GetPassiveRank("JUSTICE") + TB(run.classId, "crit")
        + self:GetFocusBonus("crit") + self:GetGearBonus("crit") + self:GetStarterBonus("crit")
        + self:GetAttribute("agility") * 0.0006 + self:GetActiveBuffBonus("crit")
    if run.player.racialBuffTimer > 0 and run.raceId == "HUMAN" then
        c = c + 0.25
    end
    return min(0.85, c)
end

function Engine:GetCritMult()
    return 1.75 + 0.15 * self:GetPassiveRank("JUSTICE")
end

function Engine:GetHealingMult()
    local run = self.run
    if not run then return 1 end
    return max(0.25, 1 + TB(run.classId, "healing") + self:GetFocusBonus("healing")
        + self:GetGearBonus("healing") + self:GetAttributeDelta("intellect") * 0.002
        + self:GetAttributeDelta("spirit") * 0.003 + self:GetActiveBuffBonus("healing"))
end

function Engine:GetXPMult()
    local cls = Data.CLASSES[self.run.classId]
    local race = Data.RACES[self.run.raceId]
    local add = 0.12 * self:GetPassiveRank("EPHEMERAL") + TB(self.run.classId, "xp") + self:GetFocusBonus("xp") + self:GetGearBonus("xp")
    return (cls.xpMult or 1.0) * (race.xpMult or 1.0) * (1 + add)
end

function Engine:GetGoldMult()
    local race = Data.RACES[self.run.raceId]
    local add = 0.15 * self:GetPassiveRank("EPHEMERAL") + TB(self.run.classId, "gold") + self:GetFocusBonus("gold") + self:GetGearBonus("gold")
    return (race.goldMult or 1.0) * (1 + add)
end

function Engine:GetLuck()
    if not self.run then return 0 end
    return min(0.50, TB(self.run.classId, "luck") + self:GetGearBonus("luck"))
end

function Engine:TriggerRacial()
    if self.state ~= "PLAYING" or not self.run then return false end
    local run = self.run
    local p = run.player
    if p.racialCD > 0 then return false end

    local race = Data.RACES[run.raceId]
    local r = race.racial
    p.racialCD = r.cooldown
    p.racialBuffTimer = r.duration or 0
    self:AddFloatingText(p.x, p.y + 26, r.name:upper() .. "!", race.color, 1.3)
    SafePlaySound("LEVELUPSOUND")

    local dmgMult = self:GetDamageMult()
    if run.raceId == "NIGHTELF" then
        p.iFrames = max(p.iFrames, r.duration)
        self:AddBurst(p.x, p.y, 110, { 0.55, 0.45, 0.95 }, 0.35)
        for i = #run.enemies, 1, -1 do
            local e = run.enemies[i]
            if DistSq(p.x, p.y, e.x, e.y) <= 110 * 110 then
                self:DamageEnemy(e, 35 * dmgMult, 0, 0)
            end
        end
    elseif run.raceId == "GNOME" then
        self:AddBurst(p.x, p.y, 130, { 0.45, 0.90, 1.0 }, 0.35)
        for i = #run.enemies, 1, -1 do
            local e = run.enemies[i]
            local dx, dy = e.x - p.x, e.y - p.y
            local d2 = dx * dx + dy * dy
            if d2 <= 130 * 130 then
                local d = sqrt(d2) + 0.01
                self:DamageEnemy(e, 24 * dmgMult, (dx / d) * 260, (dy / d) * 260)
            end
        end
    elseif run.raceId == "UNDEAD" then
        p.iFrames = max(p.iFrames, r.duration)
        self:AddBurst(p.x, p.y, 135, { 0.65, 0.35, 0.88 }, 0.38)
        for i = #run.enemies, 1, -1 do
            local e = run.enemies[i]
            if DistSq(p.x, p.y, e.x, e.y) <= 135 * 135 then
                self:DamageEnemy(e, 52 * dmgMult, 0, 0)
            end
        end
    elseif run.raceId == "TAUREN" then
        self:AddBurst(p.x, p.y, 155, { 0.88, 0.62, 0.25 }, 0.40)
        for i = #run.enemies, 1, -1 do
            local e = run.enemies[i]
            local dx, dy = e.x - p.x, e.y - p.y
            local d2 = dx * dx + dy * dy
            if d2 <= 155 * 155 then
                e.stunTimer = max(e.stunTimer or 0, r.duration)
                local d = sqrt(d2) + 0.01
                self:DamageEnemy(e, 68 * dmgMult, (dx / d) * 140, (dy / d) * 140)
            end
        end
    elseif run.raceId == "DWARF" then
        self:AddBurst(p.x, p.y, 75, { 0.85, 0.78, 0.55 }, 0.30)
    elseif run.raceId == "ORC" then
        self:AddBurst(p.x, p.y, 85, { 0.95, 0.25, 0.18 }, 0.30)
    elseif run.raceId == "TROLL" then
        self:AddBurst(p.x, p.y, 85, { 0.32, 0.92, 0.75 }, 0.30)
    elseif run.raceId == "HUMAN" then
        self:AddBurst(p.x, p.y, 85, { 0.45, 0.75, 1.0 }, 0.30)
    end
    return true
end

function Engine:GrantWeapon(weaponId)
    local run = self.run
    local existing = run.weapons[weaponId]
    if existing then
        if existing.rank < Data.MAX_WEAPON_RANK then
            existing.rank = existing.rank + 1
        end
        return existing
    end
    if #run.weaponOrder >= Data.MAX_WEAPONS then return nil end
    local w = {
        id = weaponId,
        rank = 1,
        timer = 0.15,
        evolved = nil,
        spinAngle = 0,
    }
    run.weapons[weaponId] = w
    table.insert(run.weaponOrder, weaponId)
    return w
end

function Engine:EvolveWeapon(weaponId, evoId)
    local w = self.run.weapons[weaponId]
    if not w then return end
    w.evolved = evoId
    w.timer = 0.1
    self:AddFloatingText(self.run.player.x, self.run.player.y + 22, "LEGENDARY: " .. Data.EVOLUTIONS[evoId].name .. "!", { 1.0, 0.50, 0.0 }, 1.6)
    SafePlaySound("LEVELUPSOUND")
end

function Engine:GrantPassive(passiveId)
    local run = self.run
    local cur = run.passives[passiveId]
    if cur then
        if cur < Data.MAX_PASSIVE_RANK then
            run.passives[passiveId] = cur + 1
            if passiveId == "FORTITUDE" then
                run.player.maxHP = run.player.maxHP + 22
                run.player.hp = min(run.player.maxHP, run.player.hp + 22)
            end
        end
        return
    end
    if #run.passiveOrder >= Data.MAX_PASSIVES then return end
    run.passives[passiveId] = 1
    table.insert(run.passiveOrder, passiveId)
    if passiveId == "FORTITUDE" then
        run.player.maxHP = run.player.maxHP + 22
        run.player.hp = min(run.player.maxHP, run.player.hp + 22)
    end
end

function Engine:AddFloatingText(x, y, text, color, duration)
    if not self.run then return end
    if #self.run.floatingTexts >= 45 then
        local old = table.remove(self.run.floatingTexts, 1)
        if old.widget and NS.UI then NS.UI:ReleaseFloatingText(old.widget) end
    end
    table.insert(self.run.floatingTexts, {
        x = x + random(-8, 8),
        y = y + random(0, 8),
        vy = 28,
        text = text,
        color = color or { 1, 1, 1 },
        life = duration or 0.75,
        maxLife = duration or 0.75,
    })
end

function Engine:AddBurst(x, y, radius, color, duration, icon)
    table.insert(self.run.bursts, {
        x = x, y = y,
        radius = radius,
        color = color or { 1, 0.5, 0.1 },
        icon = icon,
        life = duration or 0.30,
        maxLife = duration or 0.30,
    })
end

function Engine:AddBolt(x1, y1, x2, y2, color, icon)
    table.insert(self.run.bolts, {
        x1 = x1, y1 = y1,
        x2 = x2, y2 = y2,
        color = color or { 0.35, 0.85, 1.0 },
        icon = icon,
        life = 0.22,
        maxLife = 0.22,
    })
end

function Engine:SpawnEnemy(archetypeId, isElite)
    local run = self.run
    local tpl = Data.ENEMIES[archetypeId]
    if not tpl then return end
    if #run.enemies >= 95 and not tpl.isBoss then return end

    local halfW = Data.ARENA_W * 0.5 + 32
    local halfH = Data.ARENA_H * 0.5 + 32
    local side = random(1, 4)
    local sx, sy
    if side == 1 then
        sx = run.player.x + random(-halfW, halfW)
        sy = run.player.y + halfH
    elseif side == 2 then
        sx = run.player.x + random(-halfW, halfW)
        sy = run.player.y - halfH
    elseif side == 3 then
        sx = run.player.x - halfW
        sy = run.player.y + random(-halfH, halfH)
    else
        sx = run.player.x + halfW
        sy = run.player.y + random(-halfH, halfH)
    end

    local isStreamerHunter = tpl.isStreamerHunter and true or false
    isElite = isElite and true or false
    local isRareElite = isElite and random() < 0.18 or false
    local isRare = not isStreamerHunter and not isElite and not tpl.isBoss and random() < 0.025 or isRareElite
    local rarityHP = isRareElite and 1.35 or (isRare and 1.6 or 1)
    local isMiniBoss = isElite or isStreamerHunter
    local minutes = run.elapsed / 60
    local stage = max(0, (run.zoneIndex or 1) - 1)
    -- Levels are fresh short runs now, so scale by area depth instead of the
    -- old fifteen-minute campaign clock.
    local hpScale = 1 + minutes * 0.10 + stage * 0.05
    local dmgScale = 1 + minutes * 0.05 + stage * 0.025
    local difficulty = Data.DIFFICULTIES[run.difficultyId] or Data.DIFFICULTIES.NORMAL

    local maxHP = floor(tpl.hp * hpScale * (isMiniBoss and 2.8 or 1) * rarityHP * difficulty.enemyHealthMultiplier)
    local id = run.nextEntityId
    run.nextEntityId = id + 1

    local enemy = {
        id = id,
        archetype = archetypeId,
        name = isStreamerHunter and (tpl.name .. " (" .. tpl.faction .. " " .. tpl.className .. ")")
            or ((isRareElite and "Rare Elite " or (isRare and "Rare " or (isElite and "Elite " or ""))) .. tpl.name),
        icon = tpl.icon,
        faction = tpl.faction,
        color = tpl.color,
        x = sx,
        y = sy,
        hp = maxHP,
        maxHP = maxHP,
        speed = tpl.speed * (isMiniBoss and 1.12 or (isRare and 1.06 or 1.0)),
        damage = floor(tpl.damage * dmgScale * (isRareElite and 1.55 or (isMiniBoss and 1.4 or (isRare and 1.2 or 1))) * difficulty.enemyDamageMultiplier),
        xp = tpl.xp * (isStreamerHunter and 6 or (isRareElite and 6 or (isElite and 4 or (isRare and 2 or 1)))),
        size = floor(tpl.size * (isStreamerHunter and 1.45 or (isRareElite and 1.45 or (isElite and 1.32 or (isRare and 1.15 or 1))))),
        isElite = isElite or false,
        isRare = isRare or false,
        isRareElite = isRareElite,
        isBoss = tpl.isBoss or false,
        isStreamerHunter = isStreamerHunter,
        honorReward = tpl.honorReward or 0,
        isFinalBoss = tpl.isFinalBoss or false,
        gold = tpl.gold or (isRareElite and 15 or (isRare and 6 or (isElite and 5 or 0))),
        flashTimer = 0,
        slowTimer = 0,
        slowFactor = 0,
        stunTimer = 0,
        ability = tpl.ability,
        abilityCooldown = tpl.ability and (tpl.ability.initialDelay or random(1.8, 3.4)) or 0,
        castTimer = 0,
        castDuration = 0,
        chargeTimer = 0,
        chargeTargetX = nil,
        chargeTargetY = nil,
        castX = nil,
        castY = nil,
        knockVX = 0,
        knockVY = 0,
    }

    table.insert(run.enemies, enemy)
    if isStreamerHunter then
        run.activeBoss = enemy
        if NS.UI then
            NS.UI:ShowBanner("PvP invader: " .. enemy.name .. " has entered the run!", tpl.color)
        end
        SafePlaySound("RAID_BOSS_EMOTE_WARNING")
    end
    if enemy.isBoss then
        run.activeBoss = enemy
        if NS.UI and tpl.taunt then
            NS.UI:ShowBanner(enemy.name .. ': "' .. tpl.taunt .. '"', { 1.0, 0.35, 0.15 })
        end
        SafePlaySound("RAID_BOSS_EMOTE_WARNING")
    end
    return enemy
end

function Engine:SpawnPickup(kind, x, y, value, gearId)
    local run = self.run
    if #run.pickups >= 170 and kind == "xp" then
        for i = 1, #run.pickups do
            local p = run.pickups[i]
            if p.kind == "xp" and DistSq(x, y, p.x, p.y) < 3600 then
                p.value = p.value + value
                return
            end
        end
        return
    end
    table.insert(run.pickups, {
        kind = kind,
        x = x,
        y = y,
        value = value or 1,
        gearId = gearId,
        magnetized = false,
        bobPhase = random() * TWO_PI,
    })
end

function Engine:DamageEnemy(enemy, rawAmount, knockX, knockY, forceCrit)
    if not enemy or enemy.hp <= 0 then return end
    -- Combat is simulated by the addon, so the client's native spell effects
    -- do not fire. Add a restrained impact cue and cap its rate in dense packs.
    PlayRunCue("SPELL_IMPACT", 0.22)
    local isCrit = forceCrit or (random() < self:GetCritChance())
    local mult = isCrit and self:GetCritMult() or 1
    local dmg = max(1, floor(rawAmount * mult + 0.5))
    if enemy.mark then enemy.mark.stored = enemy.mark.stored + min(enemy.hp, dmg) end
    enemy.hp = enemy.hp - dmg
    enemy.flashTimer = 0.10
    self:OnDealtDamage()

    if knockX and knockY and not enemy.isBoss then
        enemy.knockVX = knockX
        enemy.knockVY = knockY
    end

    local col = isCrit and { 1.0, 0.85, 0.2 } or { 1.0, 1.0, 1.0 }
    local label = isCrit and (tostring(dmg) .. "!") or tostring(dmg)
    self:AddFloatingText(enemy.x, enemy.y + enemy.size * 0.4, label, col, 0.55)
    if isCrit then
        self:AddBurst(enemy.x, enemy.y, enemy.size * 0.7, { 1.0, 0.85, 0.2 }, 0.22)
    end

    if enemy.hp <= 0 then
        self:KillEnemy(enemy)
    end
end

function Engine:KillEnemy(enemy)
    local run = self.run
    local p = run.player
    run.kills = run.kills + 1
    run.lastKillAt = run.elapsed
    self:AddBurst(enemy.x, enemy.y, enemy.size * 0.9, enemy.color, 0.25)

    -- Award XP as part of the kill so progression doesn't depend on collecting
    -- a separate orb. Defer the level-up prompt until kill rewards are handled;
    -- a zone boss can end the run in the meantime.
    self:GrantXP(enemy.xp or 0, true)

    local race = Data.RACES[run.raceId]
    if race and race.cannibalize and (run.kills % 8 == 0) and p.hp < p.maxHP then
        p.hp = min(p.maxHP, p.hp + 1)
    end

    if enemy.isStreamerHunter then
        local reward = enemy.honorReward or 10
        NS.DB.honor = (NS.DB.honor or 0) + reward
        NS.DB.streamerDefeats = (NS.DB.streamerDefeats or 0) + 1
        if run.activeBoss == enemy then run.activeBoss = nil end
        self:AddFloatingText(enemy.x, enemy.y + 24, "+" .. reward .. " Honor", { 1.0, 0.82, 0.12 }, 1.5)
        if NS.UI then
            NS.UI:ShowBanner(enemy.name .. " defeated! |cffffd100+" .. reward .. " Honor|r", { 1.0, 0.82, 0.12 })
            if NS.UI.RefreshHonor then NS.UI:RefreshHonor() end
        end
    end

    if enemy.isBoss then
        run.bossesDefeated = (run.bossesDefeated or 0) + 1
        if run.activeBoss == enemy then
            run.activeBoss = nil
        end
        local gold = floor((enemy.gold or 25) * self:GetGoldMult())
        run.goldEarned = (run.goldEarned or 0) + gold
        self:AddFloatingText(enemy.x, enemy.y + 18, "+" .. gold .. "g", { 1.0, 0.85, 0.1 }, 1.2)

        if not run.victoryClaimed then
            run.victoryClaimed = true
            NS.DB.classUnlockedZones = NS.DB.classUnlockedZones or {}
            local previousHighest = self:GetHighestUnlockedZone(run.classId)
            local unlockedThrough = min(#Data.ZONES, run.zoneIndex + 1)
            local newHighest = max(previousHighest, unlockedThrough)
            run.newlyUnlockedZoneIndex = newHighest > previousHighest and newHighest or nil
            NS.DB.classUnlockedZones[run.classId] = newHighest
            local overallHighest = 1
            for _, classId in ipairs(Data.CLASS_ORDER) do
                overallHighest = max(overallHighest, self:GetHighestUnlockedZone(classId))
            end
            NS.DB.highestUnlockedZone = overallHighest
            self.selectedZoneIndex = min(newHighest, run.newlyUnlockedZoneIndex or run.zoneIndex)
            NS.DB.classSelectedZoneIndexes = NS.DB.classSelectedZoneIndexes or {}
            NS.DB.classSelectedZoneIndexes[run.classId] = self.selectedZoneIndex
            NS.DB.selectedZoneIndex = self.selectedZoneIndex
            self.state = "VICTORY"
            self:CommitRunStats(true)
            SafePlaySound("QUESTCOMPLETED")
            if NS.UI then NS.UI:ShowVictoryModal() end
        end
    elseif enemy.isElite or enemy.isRare or enemy.isStreamerHunter then
        local gold = floor((enemy.gold or 5) * self:GetGoldMult())
        self:SpawnPickup("gold", enemy.x, enemy.y, gold)
        self:SpawnPickup("chest", enemy.x, enemy.y, 1)
        local eliteDrop = PickGearCandidate(self, run)
        local dropChance = enemy.isStreamerHunter and 0.70 or (enemy.isRareElite and 0.70 or (enemy.isElite and 0.38 or 0.22))
        if eliteDrop and random() < dropChance then
            self:SpawnPickup("gear", enemy.x + 10, enemy.y + 8, 1, eliteDrop.id)
        end
    else
        local worldDrop = PickGearCandidate(self, run)
        if worldDrop and random() < 0.018 then
            self:SpawnPickup("gear", enemy.x + 8, enemy.y - 5, 1, worldDrop.id)
        end
        local roll = random()
        if roll < 0.012 then
            self:SpawnPickup("heal", enemy.x + 8, enemy.y, 30)
        elseif roll < 0.017 then
            self:SpawnPickup("magnet", enemy.x - 8, enemy.y, 1)
        elseif roll < 0.065 then
            local g = floor(max(1, 1 * self:GetGoldMult()))
            self:SpawnPickup("gold", enemy.x - 4, enemy.y + 4, g)
        end
    end

    if run.pendingLevelUps > 0 and self.state == "PLAYING" then
        self:TriggerNextLevelUp()
    end
end

function Engine:GrantXP(amount, deferLevelUp)
    local run = self.run
    run.xp = run.xp + amount * self:GetXPMult()
    while run.xp >= run.xpToNext do
        run.xp = run.xp - run.xpToNext
        run.level = run.level + 1
        run.xpToNext = floor(10 + run.level * 7 + (run.level * run.level) * 0.55)
        run.pendingLevelUps = run.pendingLevelUps + 1
    end

    if run.pendingLevelUps > 0 and self.state == "PLAYING" and not deferLevelUp then
        self:TriggerNextLevelUp()
    end
end

local function BuildRankUpgradeDesc(tpl, nextRank)
    local parts = {}
    if tpl.type == "buff" then
        table.insert(parts, "+12% buff strength, +0.35s duration per rank")
    elseif tpl.type == "heal" then
        table.insert(parts, "+12% healing per rank")
    elseif tpl.type == "shield" then
        table.insert(parts, "+12% barrier strength per rank")
    elseif tpl.perRank then
        if tpl.perRank.damage then table.insert(parts, "+" .. tpl.perRank.damage .. " Damage") end
        if tpl.perRank.cooldownMult then
            local pct = floor((1 - tpl.perRank.cooldownMult) * 100 + 0.5)
            table.insert(parts, "-" .. pct .. "% Cooldown")
        end
        if tpl.perRank.radiusMult then
            local pct = floor((tpl.perRank.radiusMult - 1) * 100 + 0.5)
            table.insert(parts, "+" .. pct .. "% Radius")
        end
    end
    local ex = tpl.rankExtras and tpl.rankExtras[nextRank]
    if ex then
        if ex.count then table.insert(parts, "+" .. ex.count .. " Projectile(s)") end
        if ex.pierce then table.insert(parts, "+" .. ex.pierce .. " Pierce") end
        if ex.blades then table.insert(parts, "+" .. ex.blades .. " Orbiting Blade") end
        if ex.bounces then table.insert(parts, "+" .. ex.bounces .. " Bounce(s)") end
        if ex.targets then table.insert(parts, "+" .. ex.targets .. " Target(s)") end
        if ex.zones then table.insert(parts, "+" .. ex.zones .. " Zone") end
    end
    if #parts == 0 then return tpl.desc end
    return table.concat(parts, ", ") .. "."
end

function Engine:BuildUpgradeChoices(excluded, options)
    local run = self.run
    local pool = {}
    excluded = excluded or {}
    options = options or {}
    local allowNewWeapons = options.allowNewWeapons ~= false
    local onlyOwnedSpellUpgrades = options.onlyOwnedSpellUpgrades == true

    -- Class Evolutions (Legendary!)
    for _, wId in ipairs(run.weaponOrder) do
        local w = run.weapons[wId]
        local tpl = Data.WEAPONS[wId]
        if tpl and not w.evolved and w.rank >= Data.MAX_WEAPON_RANK and tpl.evolveWith and tpl.evolveTo then
            if (run.passives[tpl.evolveWith] or 0) >= 1 then
                local evo = Data.EVOLUTIONS[tpl.evolveTo]
                local q = Data.GetRankQuality(6, true)
                table.insert(pool, {
                    kind = "evolution",
                    weaponId = wId,
                    evoId = tpl.evolveTo,
                    name = evo.name,
                    icon = evo.icon,
                    quality = q,
                    tag = q.hex .. q.name .. "|r",
                    color = q.color,
                    desc = evo.desc,
                    weight = 10,
                })
            end
        end
    end

    -- Class-Exclusive Spells ONLY (no cross-class spells!)
    local canAddWeapon = #run.weaponOrder < Data.MAX_WEAPONS
    for _, wId in ipairs(run.spellPool) do
        local w = run.weapons[wId]
        local tpl = Data.WEAPONS[wId]
        if w and tpl and not w.evolved and w.rank < Data.MAX_WEAPON_RANK then
            local nextRank = w.rank + 1
            local q = Data.GetRankQuality(nextRank, false)
            table.insert(pool, {
                kind = "weapon",
                id = wId,
                name = tpl.name,
                icon = tpl.icon,
                quality = q,
                tag = q.hex .. "Rank " .. nextRank .. " (" .. q.name .. ")|r",
                color = q.color,
                desc = BuildRankUpgradeDesc(tpl, nextRank),
                weight = 3,
            })
        elseif not w and tpl and canAddWeapon and allowNewWeapons then
            local q = Data.GetRankQuality(1, false)
            table.insert(pool, {
                kind = "weapon",
                id = wId,
                name = tpl.name,
                icon = tpl.icon,
                quality = q,
                tag = q.hex .. "Rank 1 (" .. q.name .. ")|r",
                color = q.color,
                desc = tpl.desc,
                weight = 3,
            })
        end
    end

    -- Find which passives evolve a spell in this class's kit for helpful synergy hints
    local classSynergy = {}
    for _, wId in ipairs(run.spellPool) do
        local tpl = Data.WEAPONS[wId]
        if tpl and tpl.evolveWith then
            classSynergy[tpl.evolveWith] = tpl.name
        end
    end

    if not onlyOwnedSpellUpgrades then
        local canAddPassive = #run.passiveOrder < Data.MAX_PASSIVES
        for _, pId in ipairs(Data.PASSIVE_ORDER) do
            local rank = run.passives[pId] or 0
            local tpl = Data.PASSIVES[pId]
            local syn = classSynergy[pId]
            local evoHint = syn and ("\n|cffff8000Evolves: " .. syn .. "|r") or ""

            if rank > 0 and rank < Data.MAX_PASSIVE_RANK then
                local nextRank = rank + 1
                local q = Data.GetRankQuality(nextRank, false)
                table.insert(pool, {
                    kind = "passive",
                    id = pId,
                    name = tpl.name,
                    icon = tpl.icon,
                    quality = q,
                    tag = q.hex .. "Rank " .. nextRank .. " (" .. q.name .. ")|r",
                    color = q.color,
                    desc = tpl.desc .. evoHint,
                    weight = 2,
                })
            elseif rank == 0 and canAddPassive then
                local q = Data.GetRankQuality(1, false)
                table.insert(pool, {
                    kind = "passive",
                    id = pId,
                    name = tpl.name,
                    icon = tpl.icon,
                    quality = q,
                    tag = q.hex .. "Rank 1 (" .. q.name .. ")|r",
                    color = q.color,
                    desc = tpl.desc .. evoHint,
                    weight = syn and 3 or 1.5,
                })
            end
        end
    end

    -- Remove spells/tomes blocked for this run
    if NS.Filter then
        for i = #pool, 1, -1 do
            local item = pool[i]
            local key = (item.kind == "evolution" and item.evoId) or (item.kind == "gear" and item.gearId) or item.id
            if key and run.blocked and run.blocked[key] then
                table.remove(pool, i)
            end
        end
    end

    -- Exclude choices already visible when rerolling or replacing a blocked choice.
    for i = #pool, 1, -1 do
        if excluded[ChoiceKey(pool[i])] then table.remove(pool, i) end
    end

    if #pool == 0 then
        local q = Data.GetRankQuality(3, false)
        local fallback = {}
        if not excluded.gold then
            table.insert(fallback, { kind = "gold", name = "Bag of Gold", icon = "Interface\\Icons\\INV_Misc_Coin_01", quality = q, tag = "|cffffd100Bonus|r", color = { 1, 0.85, 0.1 }, desc = "Gain +25 Gold for this run." })
        end
        if not onlyOwnedSpellUpgrades and not excluded.heal then
            table.insert(fallback, { kind = "heal", name = "Conjured Mana Bun", icon = "Interface\\Icons\\INV_Misc_Food_73CinnamonRoll", quality = q, tag = "|cff1eff00Heal|r", color = { 0.3, 1, 0.4 }, desc = "Restore 40 HP immediately." })
        end
        return fallback
    end

    local chosen = {}
    local luck = self:GetLuck()
    local function ChoiceWeight(item)
        local weight = item.weight
        local rank = item.qualityRank or (item.quality and item.quality.rank)
        if not rank and item.quality then
            for qualityRank, qualityInfo in pairs(Data.QUALITY) do
                if qualityInfo == item.quality then rank = qualityRank; break end
            end
        end
        -- Luck directly improves the odds that higher-rank upgrades appear in
        -- the three choices. It does not affect gear drops or chest quantity.
        if rank and rank >= 2 then weight = weight * (1 + luck * rank * 2) end
        return weight
    end
    for _ = 1, min(3, #pool) do
        local totalW = 0
        for _, item in ipairs(pool) do totalW = totalW + ChoiceWeight(item) end
        local r = random() * totalW
        local acc = 0
        local pickedIdx = 1
        for i, item in ipairs(pool) do
            acc = acc + ChoiceWeight(item)
            if r <= acc then
                pickedIdx = i
                break
            end
        end
        table.insert(chosen, table.remove(pool, pickedIdx))
    end
    return chosen
end

function Engine:TriggerNextLevelUp()
    local run = self.run
    if run.pendingLevelUps <= 0 then
        self.state = "PLAYING"
        if NS.UI then NS.UI:HideModals() end
        return
    end
    run.pendingLevelUps = run.pendingLevelUps - 1
    run.currentLevelUpLevel = (run.lastLevelUpServed or 1) + 1
    run.lastLevelUpServed = run.currentLevelUpLevel
    run.currentChoices = self:BuildUpgradeChoices()
    self.state = "LEVELUP"
    SafePlaySound("LEVELUPSOUND")
    if NS.UI then
        NS.UI:ShowLevelUpModal(run.currentChoices)
    end
end

local function RemoveBankedReward(run, index)
    if not run or not index or not run.bankedRewards then return end
    table.remove(run.bankedRewards, index)
    run.openingBankedReward = nil
    if NS.UI and NS.UI.RefreshBankedRewardButton then NS.UI:RefreshBankedRewardButton() end
end

function Engine:OpenBankedReward(index)
    local run = self.run
    local reward = run and run.bankedRewards and run.bankedRewards[index]
    if not reward or self.state ~= "PLAYING" then return false end
    run.openingBankedReward = index
    run.currentLevelUpLevel = reward.level
    if reward.kind == "spell" then
        run.currentChoices = reward.choices
        self.state = "LEVELUP"
        if NS.UI then NS.UI:ShowLevelUpModal(reward.choices) end
    else
        run.gearChoices = reward.choices
        self.state = "GEARUP"
        if NS.UI then NS.UI:ShowGearUpModal(reward.choices) end
    end
    return true
end

function Engine:DeferLevelUpReward(kind)
    local run = self.run
    if not run then return end
    local openingBanked = run.openingBankedReward
    if openingBanked then
        run.openingBankedReward = nil
        run.currentChoices = nil
        run.gearChoices = nil
        self.state = "PLAYING"
        if NS.UI then NS.UI:HideModals() end
        return
    end

    run.bankedRewards = run.bankedRewards or {}
    if kind == "spell" and run.currentChoices and #run.currentChoices > 0 then
        table.insert(run.bankedRewards, {
            kind = "spell", level = run.currentLevelUpLevel or run.level,
            choices = run.currentChoices,
        })
        run.currentChoices = nil
        if (run.currentLevelUpLevel or 1) % 2 == 0 then
            local gearChoices = self:BuildGearChoices()
            if #gearChoices > 0 then
                table.insert(run.bankedRewards, {
                    kind = "gear", level = run.currentLevelUpLevel,
                    choices = gearChoices,
                })
            end
        end
    elseif kind == "gear" and run.gearChoices and #run.gearChoices > 0 then
        table.insert(run.bankedRewards, {
            kind = "gear", level = run.currentLevelUpLevel or run.level,
            choices = run.gearChoices,
        })
        run.gearChoices = nil
    end

    self.state = "PLAYING"
    if NS.UI and NS.UI.RefreshBankedRewardButton then NS.UI:RefreshBankedRewardButton() end
    self:ContinueLevelUps()
end

local function GearChoiceFromItem(run, item)
    if not run or not item then return nil end
    local quality = Data.GetRankQuality(item.quality, false)
    local equippedId = run.gear[item.slot]
    local equippedItem = equippedId and Data.GEAR_ITEMS[equippedId]
    local equipped = equippedItem and {
        name = equippedItem.name,
        icon = Data.GetGearItemIcon(run.classId, equippedItem),
        quality = Data.GetRankQuality(equippedItem.quality, false),
        desc = equippedItem.desc,
    } or nil
    local replaces = ""
    local replacesItem
    if item.slot == "mainHand" and item.weaponHand == "twoHand" and run.gear.offHand then
        replaces = "\nEquipping this two-hand weapon also removes your off-hand item."
        replacesItem = Data.GEAR_ITEMS[run.gear.offHand]
    elseif item.slot == "offHand" and item.weaponType == "Shield" and run.gear.mainHand then
        local mainHand = Data.GEAR_ITEMS[run.gear.mainHand]
        if mainHand and mainHand.weaponHand == "twoHand" then
            replaces = "\nEquipping this shield also removes your two-hand weapon."
            replacesItem = mainHand
        end
    end
    local xpValue = max(3, floor((item.minLevel or 1) * 1.5 + (item.quality or 1) * 2))
    local goldValue = max(1, floor((item.power or 1) * 0.12 + (item.quality or 1)))
    return {
        kind = "gear", gearId = item.id, name = item.name,
        icon = Data.GetGearItemIcon(run.classId, item),
        quality = quality,
        tag = quality.hex .. ((item.setName and (item.setName .. " - ")) or "") .. GearSlotLabel(item.slot) .. "|r",
        color = quality.color,
        desc = (item.desc or "") .. replaces,
        equipped = equipped, replacesItem = replacesItem, setTier = item.setTier,
        salvageXP = xpValue, salvageGold = goldValue,
    }
end

function Engine:BuildGearChoices(excluded)
    local run = self.run
    if not run then return {} end
    excluded = excluded or {}
    local choices = {}
    for _ = 1, 3 do
        local item = PickGearCandidate(self, run, excluded)
        if not item then break end
        excluded[item.id] = true
        excluded[item.name] = true
        local choice = GearChoiceFromItem(run, item)
        if choice then table.insert(choices, choice) end
    end
    return choices
end

function Engine:ContinueLevelUps()
    local run = self.run
    if run and run.pendingLevelUps > 0 then
        self:TriggerNextLevelUp()
    else
        self.state = "PLAYING"
        if NS.UI then NS.UI:HideModals() end
    end
end

function Engine:TriggerGearLevelUp()
    local run = self.run
    if not run then return end
    run.gearChoices = self:BuildGearChoices()
    if #run.gearChoices == 0 then
        self:ContinueLevelUps()
        return
    end
    self.state = "GEARUP"
    SafePlaySound("LOOTWINDOWOPEN")
    if NS.UI then NS.UI:ShowGearUpModal(run.gearChoices) end
end

function Engine:ApplyGearChoice(index)
    local run = self.run
    if not run or self.state ~= "GEARUP" then return end
    local choice = type(index) == "number" and run.gearChoices and run.gearChoices[index] or index
    if not choice then return end
    run.pendingGearDecision = { source = "choices", choice = choice }
    -- The three-card level reward already asks the player to choose an item.
    -- Equip that selection immediately; the separate decision prompt is only
    -- for unsolicited world drops.
    return self:ResolveGearDecision("equip")
end

function Engine:PromptGearDrop(itemId)
    local run = self.run
    local item = Data.GEAR_ITEMS[itemId]
    if not run or self.state ~= "PLAYING" or not Data.IsGearUsable(item, run.classId) then return false end
    run.pendingGearDecision = { source = "drop", choice = GearChoiceFromItem(run, item) }
    self.state = "GEARCONFIRM"
    SafePlaySound("LOOTWINDOWOPEN")
    if NS.UI then NS.UI:ShowGearConfirmModal(run.pendingGearDecision.choice, true) end
    return true
end

function Engine:BankPendingGearDecision()
    local run = self.run
    local pending = run and run.pendingGearDecision
    if not pending or pending.source ~= "drop" then return false end
    run.bankedRewards = run.bankedRewards or {}
    table.insert(run.bankedRewards, { kind = "gear", level = run.level, choices = { pending.choice } })
    run.pendingGearDecision = nil
    self.state = "PLAYING"
    if NS.UI then
        NS.UI:HideModals()
        if NS.UI.RefreshBankedRewardButton then NS.UI:RefreshBankedRewardButton() end
    end
    if run.pendingLevelUps > 0 then self:ContinueLevelUps() end
    return true
end

function Engine:CancelGearDecision()
    local run = self.run
    local pending = run and run.pendingGearDecision
    if not pending then return end
    if pending.source == "drop" then
        self:BankPendingGearDecision()
    else
        run.pendingGearDecision = nil
        self.state = "GEARUP"
        if NS.UI then NS.UI:ShowGearUpModal(run.gearChoices or {}) end
    end
end

function Engine:ResolveGearDecision(action)
    local run = self.run
    local pending = run and run.pendingGearDecision
    local choice = pending and pending.choice
    if not run or not pending or not choice then return false end
    if action == "equip" then
        local equipped = self:EquipRunGear(choice.gearId)
        if not equipped then return false end
        SafePlaySound("ITEM_QUALITY3_DESC")
    elseif action == "xp" then
        self:GrantXP(choice.salvageXP or 3, true)
        self:AddFloatingText(run.player.x, run.player.y + 20, "+" .. tostring(choice.salvageXP or 3) .. " XP", { 0.45, 0.8, 1.0 }, 1.0)
    elseif action == "gold" then
        local amount = choice.salvageGold or 1
        run.goldEarned = (run.goldEarned or 0) + amount
        self:AddFloatingText(run.player.x, run.player.y + 20, "+" .. tostring(amount) .. "g", { 1.0, 0.85, 0.1 }, 1.0)
    else
        return false
    end

    local source = pending.source
    run.pendingGearDecision = nil
    SafePlaySound("IG_MAINMENU_OPTION_CHECKBOX_ON")
    if source == "choices" then
        local bankedIndex = run.openingBankedReward
        run.gearChoices = nil
        if bankedIndex then
            RemoveBankedReward(run, bankedIndex)
            self.state = "PLAYING"
            if NS.UI then NS.UI:HideModals() end
        else
            self:ContinueLevelUps()
        end
    else
        self.state = "PLAYING"
        if NS.UI then NS.UI:HideModals() end
        if run.pendingLevelUps > 0 then self:ContinueLevelUps() end
    end
    return true
end

function Engine:GetSpendableGold()
    local run = self.run
    if not run then return 0 end
    return max(0, (run.goldEarned or 0) - (run.goldSpent or 0))
end

function Engine:GetRerollCost()
    local rerollCount = self.run and self.run.rerollCount or 0
    return 5 + rerollCount * 2
end

function Engine:PayRerollCost()
    local run = self.run
    if not run then return false end
    local cost = self:GetRerollCost()
    if self:GetSpendableGold() < cost then return false end
    run.goldSpent = (run.goldSpent or 0) + cost
    run.rerollCount = (run.rerollCount or 0) + 1
    return true
end

function Engine:RerollGearChoices()
    local run = self.run
    if not run or self.state ~= "GEARUP" then return end
    local excluded = {}
    for _, choice in ipairs(run.gearChoices or {}) do excluded[choice.gearId] = true end
    local choices = self:BuildGearChoices(excluded)
    if #choices == 0 then return end
    if not self:PayRerollCost() then return end
    run.gearChoices = choices
    if run.openingBankedReward and run.bankedRewards[run.openingBankedReward] then
        run.bankedRewards[run.openingBankedReward].choices = choices
    end
    SafePlaySound("IG_MAINMENU_OPTION_CHECKBOX_ON")
    if NS.UI then NS.UI:ShowGearUpModal(run.gearChoices) end
end

function Engine:RerollChoices()
    local run = self.run
    if not run or self.state ~= "LEVELUP" then return end
    local excluded = {}
    for _, choice in ipairs(run.currentChoices or {}) do excluded[ChoiceKey(choice)] = true end
    local choices = self:BuildUpgradeChoices(excluded)
    if #choices == 0 or not self:PayRerollCost() then return end
    run.currentChoices = choices
    if run.openingBankedReward and run.bankedRewards[run.openingBankedReward] then
        run.bankedRewards[run.openingBankedReward].choices = choices
    end
    SafePlaySound("IG_MAINMENU_OPTION_CHECKBOX_ON")
    if NS.UI then NS.UI:ShowLevelUpModal(run.currentChoices) end
end

-- Builds a fresh upgrade that isn't already shown and isn't blocked
function Engine:FindReplacement(index)
    local run = self.run
    local shown = {}
    for i, c in ipairs(run.currentChoices) do
        if i ~= index then shown[ChoiceKey(c)] = true end
    end
    for _ = 1, 12 do
        for _, c in ipairs(self:BuildUpgradeChoices(shown)) do
            local k = ChoiceKey(c)
            if not shown[k] and not run.blocked[k] and c.kind ~= "gold" and c.kind ~= "heal" then
                return c
            end
        end
    end
    return nil
end

-- Blocks the upgrade in this slot for the rest of the run and replaces it
function Engine:BlockChoice(index)
    local run = self.run
    if not run or self.state ~= "LEVELUP" or (run.blocksLeft or 0) <= 0 then return end
    local item = run.currentChoices and run.currentChoices[index]
    if not item or item.kind == "gold" or item.kind == "heal" then return end

    run.blocked[ChoiceKey(item)] = true
    run.blocksLeft = run.blocksLeft - 1

    local repl = self:FindReplacement(index)
    if repl then
        run.currentChoices[index] = repl
    else
        table.remove(run.currentChoices, index)
    end
    if run.openingBankedReward and run.bankedRewards[run.openingBankedReward] then
        run.bankedRewards[run.openingBankedReward].choices = run.currentChoices
    end
    SafePlaySound("IG_MAINMENU_OPTION_CHECKBOX_OFF")
    if NS.UI then NS.UI:ShowLevelUpModal(run.currentChoices) end
end

function Engine:ApplyChoice(choice)
    local run = self.run
    if not choice then return end
    local bankedIndex = run.openingBankedReward
    if choice.kind == "evolution" then
        self:EvolveWeapon(choice.weaponId, choice.evoId)
    elseif choice.kind == "weapon" then
        self:GrantWeapon(choice.id)
    elseif choice.kind == "passive" then
        self:GrantPassive(choice.id)
    elseif choice.kind == "gold" then
        local g = floor(25 * self:GetGoldMult())
        run.goldEarned = run.goldEarned + g
    elseif choice.kind == "heal" then
        run.player.hp = min(run.player.maxHP, run.player.hp + 40)
    end
    run.currentChoices = nil
    SafePlaySound("IG_MAINMENU_OPTION_CHECKBOX_ON")
    if bankedIndex then
        RemoveBankedReward(run, bankedIndex)
        self.state = "PLAYING"
        if NS.UI then NS.UI:HideModals() end
        return
    end
    if (run.currentLevelUpLevel or 1) % 2 == 0 then
        self:TriggerGearLevelUp()
    else
        self:ContinueLevelUps()
    end
end

function Engine:OpenChest()
    local run = self.run
    local rewards = {}
    local roll = random()
    local threeItemChance = 0.22
    local twoItemChance = 0.429
    local count = (roll < threeItemChance) and 3 or ((roll < threeItemChance + twoItemChance) and 2 or 1)
    for _ = 1, count do
        -- Chests may rank up spells already in the run, but never add a new spell.
        local choices = self:BuildUpgradeChoices(nil, {
            allowNewWeapons = false,
            onlyOwnedSpellUpgrades = true,
        })
        if choices and #choices > 0 then
            local pick = choices[1]
            table.insert(rewards, pick)
            if pick.kind == "evolution" then
                self:EvolveWeapon(pick.weaponId, pick.evoId)
            elseif pick.kind == "weapon" then
                self:GrantWeapon(pick.id)
            elseif pick.kind == "passive" then
                self:GrantPassive(pick.id)
            elseif pick.kind == "gold" then
                run.goldEarned = run.goldEarned + floor(25 * self:GetGoldMult())
            elseif pick.kind == "heal" then
                run.player.hp = min(run.player.maxHP, run.player.hp + 40)
            end
        end
    end
    local bonusGold = floor(random(10, 22) * self:GetGoldMult())
    run.goldEarned = run.goldEarned + bonusGold
    run.chestRewards = { items = rewards, gold = bonusGold }
    self.state = "CHEST"
    SafePlaySound("LOOTWINDOWOPEN")
    if NS.UI then NS.UI:ShowChestModal(run.chestRewards) end
end

function Engine:CloseChest()
    if self.state ~= "CHEST" then return end
    self.run.chestRewards = nil
    if self.run.pendingLevelUps > 0 then
        self:TriggerNextLevelUp()
    else
        self.state = "PLAYING"
        if NS.UI then NS.UI:HideModals() end
    end
end

function Engine:FindNearestEnemy(x, y, maxRangeSq)
    local best = nil
    local bestD2 = maxRangeSq or 99999999
    local enemies = self.run.enemies
    for i = 1, #enemies do
        local e = enemies[i]
        local d2 = DistSq(x, y, e.x, e.y)
        if e.hp > 0 and d2 < bestD2 then
            bestD2 = d2
            best = e
        end
    end
    return best, bestD2
end

-- A basic attack runs independently of the upgradeable spell deck. Hunter's
-- starter Auto Shot already provides this baseline, so only use the fallback
-- for Hunters if Auto Shot is no longer present in the run.
function Engine:UpdateBasicAttack(dt)
    local run = self.run
    local p = run and run.player
    if not p then return end

    if run.classId == "HUNTER" and run.weapons.AUTO_SHOT then
        p.basicAttackTimer = 0
        return
    end

    p.basicAttackTimer = max(0, (p.basicAttackTimer or 0) - dt)
    if p.basicAttackTimer > 0 then return end

    local ranged = run.classId == "MAGE" or run.classId == "HUNTER"
        or run.classId == "PRIEST" or run.classId == "WARLOCK"
    local range = ranged and 190 or 92
    local target = self:FindNearestEnemy(p.x, p.y, range * range)
    if not target then return end

    local cooldownMult = self:GetCooldownMult()
    p.basicAttackTimer = max(0.7, 1.7 * cooldownMult)
    local damage = max(3, 8 + floor(max(0, self:GetAttributeDelta("strength")) * 0.12))
    self:AddBolt(p.x, p.y, target.x, target.y,
        ranged and { 0.72, 0.82, 1.0 } or { 1.0, 0.78, 0.35 })
    self:DamageEnemy(target, damage * self:GetDamageMult())
end

function Engine:GetWeaponEffectiveStats(w)
    local dmgMult = self:GetDamageMult()
    local cdMult = self:GetCooldownMult()
    local areaMult = self:GetAreaMult()
    local rank = w.rank

    if w.evolved then
        local evo = Data.EVOLUTIONS[w.evolved]
        local copy = {}
        for k, v in pairs(evo) do copy[k] = v end
        copy.damage = evo.damage * dmgMult
        copy.cooldown = evo.cooldown * cdMult
        if copy.radius then copy.radius = copy.radius * areaMult end
        if copy.blastRadius then copy.blastRadius = copy.blastRadius * areaMult end
        if copy.size then copy.size = copy.size * (1 + (areaMult - 1) * 0.5) end
        return copy
    end

    local tpl = Data.WEAPONS[w.id]
    local s = {}
    for k, v in pairs(tpl) do
        if k ~= "perRank" and k ~= "rankExtras" then
            if k == "buffBonuses" and type(v) == "table" then
                s[k] = {}
                for bonusKey, bonusValue in pairs(v) do s[k][bonusKey] = bonusValue end
            else
                s[k] = v
            end
        end
    end

    -- Data-driven rank scaling
    for r = 2, rank do
        if tpl.perRank then
            if tpl.perRank.damage then s.damage = s.damage + tpl.perRank.damage end
            if tpl.perRank.cooldownMult then s.cooldown = s.cooldown * tpl.perRank.cooldownMult end
            if tpl.perRank.radiusMult and s.radius then s.radius = s.radius * tpl.perRank.radiusMult end
            if tpl.perRank.blastRadiusMult and s.blastRadius then s.blastRadius = s.blastRadius * tpl.perRank.blastRadiusMult end
            if tpl.perRank.spinMult and s.spinSpeed then s.spinSpeed = s.spinSpeed * tpl.perRank.spinMult end
        end
        if tpl.rankExtras and tpl.rankExtras[r] then
            for ek, ev in pairs(tpl.rankExtras[r]) do
                s[ek] = (s[ek] or 0) + ev
            end
        end
    end

    if rank > 1 then
        if s.type == "buff" and s.buffBonuses then
            local multiplier = 1 + (rank - 1) * 0.12
            for key, value in pairs(s.buffBonuses) do s.buffBonuses[key] = value * multiplier end
            s.buffDuration = (s.buffDuration or 5) + (rank - 1) * 0.35
        elseif s.type == "heal" then
            s.healAmount = (s.healAmount or 0) * (1 + (rank - 1) * 0.12)
        elseif s.type == "shield" then
            s.shieldAmount = (s.shieldAmount or 0) * (1 + (rank - 1) * 0.12)
        end
        if s.healOnCast then s.healOnCast = s.healOnCast * (1 + (rank - 1) * 0.08) end
    end

    s.damage = s.damage * dmgMult
    if NS.Trees and NS.Trees.SpellBonus then
        s.damage = s.damage * (1 + NS.Trees:SpellBonus(self.run.classId, w.id, "damage"))
        local spellCooldownBonus = NS.Trees:SpellBonus(self.run.classId, w.id, "cooldown")
        if spellCooldownBonus > 0 then
            s.cooldown = s.cooldown * max(0.32, 1 - spellCooldownBonus)
        end
    end
    s.cooldown = s.cooldown * cdMult
    if NS.Trees and NS.Trees.SpellRangeBonus then
        local spellRangeBonus = NS.Trees:SpellRangeBonus(self.run.classId, w.id)
        if spellRangeBonus > 0 then
            s.range = (s.range or 160) * (1 + spellRangeBonus)
        end
    end
    if s.radius then s.radius = s.radius * areaMult end
    if s.blastRadius then s.blastRadius = s.blastRadius * areaMult end
    if s.size then s.size = s.size * (1 + (areaMult - 1) * 0.5) end
    return s
end

function Engine:FireWeapon(w, stats)
    local run = self.run
    local p = run.player

    -- Give each simulated ability activation audible feedback. Treat
    -- maintenance and healing abilities as support magic; martial classes use
    -- a physical strike, while caster classes use a classic spell cast sound.
    if stats.type == "buff" or stats.type == "heal" or stats.type == "shield" or stats.type == "form" then
        PlayRunCue("SUPPORT_CAST", 0.30)
    elseif run.classId == "WARRIOR" or run.classId == "ROGUE" or run.classId == "HUNTER" then
        PlayRunCue("MELEE_IMPACT", 0.30)
    else
        PlayRunCue("SPELL_CAST", 0.30)
    end

    if stats.usesStormstrike and run.stormstrikeUntil and run.elapsed <= run.stormstrikeUntil then
        stats.damage = stats.damage * 1.25
        run.stormstrikeUntil = nil
    end
    if w.id == "JUDGEMENT" and p.activeBuffs.SEAL_OF_COMMAND then
        stats.damage = stats.damage * 1.5
        p.activeBuffs.SEAL_OF_COMMAND = nil
    end
    if stats.type == "mark" then
        local target = self:FindNearestEnemy(p.x, p.y, stats.range ^ 2)
        if target and not target.mark then
            target.mark = { expires = run.elapsed + stats.duration, stored = 0, fraction = stats.storedFraction }
            self:AddBurst(target.x, target.y, 30, stats.color, 0.4, stats.icon)
        end
        return
    elseif stats.type == "companion" then
        run.imp = run.imp or { x = p.x - 28, y = p.y - 18, timer = 0 }
        return
    elseif stats.type == "charge" then
        local target, distanceSq = self:FindNearestEnemy(p.x, p.y, stats.radius ^ 2)
        if target then
            local distance = sqrt(distanceSq)
            local step = max(0, distance - 24) / max(1, distance)
            local x, y = p.x, p.y
            p.x, p.y = x + (target.x - x) * step, y + (target.y - y) * step
            self:AddBolt(x, y, p.x, p.y, stats.color, stats.icon)
            if not target.isBoss then target.stunTimer = max(target.stunTimer, stats.stun) end
            self:DamageEnemy(target, stats.damage, 0, 0)
        end
        return
    elseif stats.type == "nova" then
        self:AddBurst(p.x, p.y, stats.radius, stats.color, 0.4, stats.icon)
        for _, enemy in ipairs(run.enemies) do
            if DistSq(p.x, p.y, enemy.x, enemy.y) <= stats.radius ^ 2 then
                if not enemy.isBoss then enemy.rootUntil = run.elapsed + stats.rootDuration end
                self:DamageEnemy(enemy, stats.damage, 0, 0)
            end
        end
        return
    end

    if stats.type == "form" then
        local healthPct = p.hp / max(1, p.maxHP)
        local formId
        if p.form == "BEAR" then
            formId = healthPct >= (stats.catAbove or 0.70) and "CAT" or "BEAR"
        else
            formId = healthPct <= (stats.bearBelow or 0.45) and "BEAR" or "CAT"
        end
        local form = stats.forms and stats.forms[formId]
        if not form then return end
        stats.type = "buff"
        stats.buffBonuses = form.bonuses or {}
        stats.buffDuration = stats.formDuration or 2
        stats.icon = form.icon or stats.icon
        stats.color = form.color or stats.color
        if p.form ~= formId then
            p.form = formId
            self:AddFloatingText(p.x, p.y + 32, form.name .. " Form", form.color or { 0.9, 0.75, 0.35 }, 1.0)
        end
    end

    local healing = (stats.healOnCast or 0) + (stats.healAmount or 0)
    if healing > 0 and p.hp < p.maxHP then
        p.hp = min(p.maxHP, p.hp + healing * self:GetHealingMult())
    end

    if stats.type == "buff" then
        p.activeBuffs = p.activeBuffs or {}
        local oldBuff = p.activeBuffs[w.id]
        local oldHealth = oldBuff and oldBuff.bonuses and oldBuff.bonuses.maxHP or 0
        local newHealth = stats.buffBonuses and stats.buffBonuses.maxHP or 0
        local healthChange = newHealth - oldHealth
        if healthChange ~= 0 then
            p.maxHP = max(1, p.maxHP + healthChange)
            p.hp = healthChange > 0 and min(p.maxHP, p.hp + healthChange) or min(p.hp, p.maxHP)
        end
        p.activeBuffs[w.id] = {
            remaining = stats.buffDuration or 5,
            bonuses = stats.buffBonuses or {},
        }
        self:AddBurst(p.x, p.y, 58, stats.color or { 0.6, 0.8, 1.0 }, 0.34, stats.icon)
        return
    elseif stats.type == "heal" then
        self:AddBurst(p.x, p.y, 62, stats.color or { 0.6, 1.0, 0.65 }, 0.38, stats.icon)
        return
    elseif stats.type == "shield" then
        p.shield = max(p.shield or 0, stats.shieldAmount or 20)
        p.shieldTimer = max(p.shieldTimer or 0, stats.shieldDuration or 5)
        self:AddBurst(p.x, p.y, 68, stats.color or { 0.5, 0.8, 1.0 }, 0.40, stats.icon)
        local r2 = (stats.radius or 74) ^ 2
        for _, enemy in ipairs(run.enemies) do
            if DistSq(p.x, p.y, enemy.x, enemy.y) <= r2 then
                self:DamageEnemy(enemy, stats.damage or 0, 0, 0)
            end
        end
        return
    end

    if stats.type == "projectile_nearest" or stats.type == "pyroblast" then
        local target = self:FindNearestEnemy(p.x, p.y, 360 * 360)
        local baseAngle = target and atan2(target.y - p.y, target.x - p.x) or atan2(p.facingY, p.facingX)
        local count = stats.count or 1
        for i = 1, count do
            local offset = (i - (count + 1) * 0.5) * 0.18
            local ang = baseAngle + offset
            table.insert(run.projectiles, {
                x = p.x, y = p.y,
                vx = cos(ang) * stats.speed,
                vy = sin(ang) * stats.speed,
                damage = stats.damage,
                pierce = stats.pierce or 1,
                blastRadius = stats.blastRadius,
                slow = stats.slow,
                executeBelow = stats.executeBelow,
                executeMult = stats.executeMult,
                backlash = stats.backlash,
                forceCrit = stats.forceCrit,
                size = stats.size or 14,
                color = stats.color,
                visual = stats.visual or stats.type,
                icon = stats.projectileIcon or stats.icon,
                life = 1.6,
                hitSet = {},
                kind = stats.type,
            })
        end
    elseif stats.type == "slash" then
        local target = self:FindNearestEnemy(p.x, p.y, (stats.radius + 90) * (stats.radius + 90))
        local baseAngle = target and atan2(target.y - p.y, target.x - p.x) or atan2(p.facingY, p.facingX)
        if stats.useFacing then baseAngle = atan2(p.facingY, p.facingX) end
        local hits = 0
        local arcHalf = (stats.arcWidth or 1.6) * 0.5
        local rad = stats.radius or 80
        local r2 = rad * rad

        -- Visual crescent slash bolts
        local segs = 4
        local prevX = p.x + cos(baseAngle - arcHalf) * (rad * 0.72)
        local prevY = p.y + sin(baseAngle - arcHalf) * (rad * 0.72)
        for sIdx = 1, segs do
            local a = (baseAngle - arcHalf) + (sIdx / segs) * (arcHalf * 2)
            local nx = p.x + cos(a) * (rad * 0.78)
            local ny = p.y + sin(a) * (rad * 0.78)
            self:AddBolt(prevX, prevY, nx, ny, stats.color, stats.icon)
            prevX, prevY = nx, ny
        end

        for i = #run.enemies, 1, -1 do
            local e = run.enemies[i]
            local dx, dy = e.x - p.x, e.y - p.y
            local d2 = dx * dx + dy * dy
            if d2 <= r2 then
                local eAng = atan2(dy, dx)
                if abs(AngleDiff(eAng, baseAngle)) <= arcHalf + 0.15 then
                    local d = sqrt(d2) + 0.01
                    if stats.stun then e.stunTimer = max(e.stunTimer or 0, stats.stun) end
                    if stats.slow then
                        e.slowTimer = 1.4
                        e.slowFactor = stats.slow
                    end
                    if e.hp > 0 then
                        if stats.killWindow then run.lastKillAt = nil end
                        if stats.healOnHit then
                            p.hp = min(p.maxHP, p.hp + stats.healOnHit * self:GetHealingMult())
                        end
                        local amount = stats.damage
                        if stats.poisonBonus and e.dots and e.dots.DEADLY_POISON then
                            amount = amount * (1 + stats.poisonBonus)
                        end
                        for strike = 1, stats.strikes or 1 do
                            self:DamageEnemy(e, amount, (dx / d) * 110, (dy / d) * 110, stats.forceCrit)
                        end
                        if stats.primesLightning then run.stormstrikeUntil = run.elapsed + 8 end
                        hits = hits + 1
                        if stats.maxHits and hits >= stats.maxHits then break end
                    end
                end
            end
        end
    elseif stats.type == "ring" then
        local count = stats.count or 6
        local phase = random() * TWO_PI
        for i = 1, count do
            local ang = phase + (i - 1) * (TWO_PI / count)
            table.insert(run.projectiles, {
                x = p.x, y = p.y,
                vx = cos(ang) * stats.speed,
                vy = sin(ang) * stats.speed,
                damage = stats.damage,
                pierce = stats.pierce or 1,
                slow = stats.slow,
                size = stats.size or 10,
                color = stats.color,
                visual = stats.visual or stats.type,
                icon = stats.projectileIcon or stats.icon,
                life = 1.15,
                hitSet = {},
                kind = "ring",
            })
        end
    elseif stats.type == "fan" then
        local target = self:FindNearestEnemy(p.x, p.y, 360 * 360)
        local baseAngle = target and atan2(target.y - p.y, target.x - p.x) or atan2(p.facingY, p.facingX)
        local count = stats.count or 3
        local spread = stats.spread or 0.45
        for i = 1, count do
            local frac = (count == 1) and 0 or ((i - 1) / (count - 1) - 0.5)
            local ang = baseAngle + frac * spread
            table.insert(run.projectiles, {
                x = p.x, y = p.y,
                vx = cos(ang) * stats.speed,
                vy = sin(ang) * stats.speed,
                damage = stats.damage,
                pierce = stats.pierce or 1,
                slow = stats.slow,
                size = stats.size or 11,
                color = stats.color,
                visual = stats.visual or stats.type,
                icon = stats.projectileIcon or stats.icon,
                life = 1.35,
                hitSet = {},
                kind = "arrow",
            })
        end
    elseif stats.type == "homing" then
        local enemies = run.enemies
        if #enemies == 0 then return end
        for _ = 1, (stats.count or 2) do
            local target = enemies[random(1, #enemies)]
            local ang = atan2(target.y - p.y, target.x - p.x) + (random() - 0.5) * 0.5
            table.insert(run.projectiles, {
                x = p.x, y = p.y,
                vx = cos(ang) * stats.speed,
                vy = sin(ang) * stats.speed,
                speed = stats.speed,
                damage = stats.damage,
                pierce = 1,
                size = stats.size or 11,
                color = stats.color,
                visual = stats.visual or stats.type,
                icon = stats.projectileIcon or stats.icon,
                life = 2.0,
                hitSet = {},
                kind = "homing",
                targetId = target.id,
            })
        end
    elseif stats.type == "aura" then
        run.auraPulseTimer = 0.25
        local r2 = stats.radius * stats.radius
        local hitAny = false
        for i = #run.enemies, 1, -1 do
            local e = run.enemies[i]
            local dx, dy = e.x - p.x, e.y - p.y
            if dx * dx + dy * dy <= r2 then
                hitAny = true
                local d = sqrt(dx * dx + dy * dy) + 0.01
                self:DamageEnemy(e, stats.damage, (dx / d) * 35, (dy / d) * 35)
            end
        end
        if hitAny and stats.healPerPulse then
            p.hp = min(p.maxHP, p.hp + stats.healPerPulse)
        end
    elseif stats.type == "chain" then
        local first = self:FindNearestEnemy(p.x, p.y, stats.range * stats.range)
        if not first then return end
        local hitIds = {}
        local prevX, prevY = p.x, p.y
        local cur = first
        local bounces = stats.bounces or 3
        for b = 1, bounces do
            if not cur then break end
            hitIds[cur.id] = true
            self:AddBolt(prevX, prevY, cur.x, cur.y, stats.color, stats.icon)
            if stats.slow then
                cur.slowTimer = 1.4
                cur.slowFactor = stats.slow
            end
            local cx, cy = cur.x, cur.y
            self:DamageEnemy(cur, stats.damage, 0, 0, b == 1)
            prevX, prevY = cx, cy

            local nextEnemy = nil
            local bestD2 = stats.bounceRange * stats.bounceRange
            for i = 1, #run.enemies do
                local cand = run.enemies[i]
                if not hitIds[cand.id] then
                    local d2 = DistSq(prevX, prevY, cand.x, cand.y)
                    if d2 < bestD2 then
                        bestD2 = d2
                        nextEnemy = cand
                    end
                end
            end
            cur = nextEnemy
        end
    elseif stats.type == "curse" then
        local candidates = {}
        local r2 = stats.range * stats.range
        if stats.preferNearest then
            local nearest = self:FindNearestEnemy(p.x, p.y, r2)
            if nearest then table.insert(candidates, nearest) end
        else
            for i = 1, #run.enemies do
                local e = run.enemies[i]
                if DistSq(p.x, p.y, e.x, e.y) <= r2 then
                    table.insert(candidates, e)
                end
            end
        end
        local n = min(stats.targets or 2, #candidates)
        for _ = 1, n do
            local idx = random(1, #candidates)
            local e = table.remove(candidates, idx)
            e.dots = e.dots or {}
            local dot = e.dots[w.id] or { stacks = 0, tick = 0.05 }
            dot.stacks = min(stats.maxStacks or 1, dot.stacks + 1)
            dot.remaining = stats.duration
            dot.damage = stats.damage * dot.stacks
            dot.drain = stats.drainFraction
            e.dots[w.id] = dot
            if stats.initialDamage then self:DamageEnemy(e, stats.damage * stats.initialDamage, 0, 0) end
        end
    elseif stats.type == "zone" then
        for _ = 1, (stats.zones or 1) do
            local tx, ty
            if #run.enemies > 0 then
                local e = run.enemies[random(1, #run.enemies)]
                tx, ty = e.x, e.y
            else
                tx = p.x + random(-140, 140)
                ty = p.y + random(-100, 100)
            end
            table.insert(run.zones, {
                x = tx, y = ty,
                radius = stats.radius,
                damage = stats.damage,
                slow = stats.slow or 0.4,
                life = stats.duration,
                maxLife = stats.duration,
                tickTimer = 0.05,
                color = stats.color,
                icon = stats.icon,
                visual = stats.visual or stats.type,
            })
        end
    elseif stats.type == "meteor" then
        local count = stats.count or 2
        local r2 = stats.radius * stats.radius
        for _ = 1, count do
            local tx, ty
            if #run.enemies > 0 then
                local e = run.enemies[random(1, #run.enemies)]
                tx, ty = e.x, e.y
            else
                tx = p.x + random(-160, 160)
                ty = p.y + random(-110, 110)
            end
            self:AddBurst(tx, ty, stats.radius, stats.color, 0.42, stats.icon)
            for i = #run.enemies, 1, -1 do
                local e = run.enemies[i]
                if DistSq(tx, ty, e.x, e.y) <= r2 then
                    if stats.stun then
                        e.stunTimer = max(e.stunTimer or 0, stats.stun)
                    end
                    self:DamageEnemy(e, stats.damage, 0, 0)
                end
            end
        end
    elseif stats.type == "totem" then
        local target = stats.targetedTrap and self:FindNearestEnemy(p.x, p.y, 240 ^ 2)
        table.insert(run.totems, {
            x = target and target.x or p.x + random(-24, 24),
            y = target and target.y or p.y + random(-24, 24),
            fuse = stats.fuse or 0.90,
            maxFuse = stats.fuse or 0.90,
            radius = stats.radius,
            damage = stats.damage,
            color = stats.color,
            icon = stats.icon,
            visual = stats.visual or stats.type,
        })
    end
end

function Engine:TriggerPlayerDeath()
    local run = self.run
    local p = run.player
    if p.revivesLeft > 0 then
        p.revivesLeft = p.revivesLeft - 1
        p.hp = floor(p.maxHP * 0.5)
        p.iFrames = 1.6
        self:AddFloatingText(p.x, p.y + 24, "REINCARNATION!", { 1.0, 0.85, 0.2 }, 1.6)
        self:AddBurst(p.x, p.y, 130, { 1.0, 0.85, 0.25 }, 0.45)
        SafePlaySound("LEVELUPSOUND")
        for i = #run.enemies, 1, -1 do
            local e = run.enemies[i]
            local dx, dy = e.x - p.x, e.y - p.y
            local d2 = dx * dx + dy * dy
            if d2 <= 140 * 140 then
                local d = sqrt(d2) + 0.01
                self:DamageEnemy(e, 45, (dx / d) * 240, (dy / d) * 240, true)
            end
        end
        return
    end

    p.hp = 0
    self.state = "GAMEOVER"
    self:CommitRunStats(false)
    SafePlaySound("IG_QUEST_FAILED")
    if NS.UI then
        NS.UI:ShowGameOverModal()
    end
end

function Engine:GetLegacyXPToNext(level)
    level = level or (NS.DB and NS.DB.legacyLevel) or 1
    return 100 + max(0, level - 1) * 25
end

local function TalentPointsAtLevel(level)
    -- This game's legacy progression starts awarding points immediately:
    -- reaching level 2 from level 1 grants the first point (no WoW level-10 gate).
    return min(51, max(0, (tonumber(level) or 1) - 1))
end

function Engine:CommitRunStats(isVictory)
    if not NS.DB or not self.run then return end
    local run = self.run
    local netGold = max(0, (run.goldEarned or 0) - (run.goldSpent or 0))
    local goldDelta = netGold - (run.committedGold or 0)
    local killsDelta = run.kills - (run.committedKills or 0)
    run.committedGold = netGold
    run.committedKills = run.kills

    NS.DB.gold = (NS.DB.gold or 0) + goldDelta
    NS.DB.totalKills = (NS.DB.totalKills or 0) + killsDelta
    if not run.runCounted then
        NS.DB.totalRuns = (NS.DB.totalRuns or 0) + 1
        run.runCounted = true
    end
    if isVictory then
        NS.DB.wins = (NS.DB.wins or 0) + 1
    end
    if run.elapsed > (NS.DB.bestTime or 0) then
        NS.DB.bestTime = run.elapsed
    end
    if run.kills > (NS.DB.bestKills or 0) then
        NS.DB.bestKills = run.kills
    end
    if run.level > (NS.DB.bestLevel or 1) then
        NS.DB.bestLevel = run.level
    end

    do
        local totalRunLevels = max(0, run.level - 1)
        local totalBosses = max(0, run.bossesDefeated or 0)
        local newRunLevels = max(0, totalRunLevels - (run.rewardedRunLevels or 0))
        local newBosses = max(0, totalBosses - (run.rewardedBosses or 0))
        local earnedXP = newRunLevels * 12 + newBosses * 25
        if isVictory and not run.victoryBonusRewarded then
            earnedXP = earnedXP + 50
            run.victoryBonusRewarded = true
        end
        run.rewardedRunLevels = max(run.rewardedRunLevels or 0, totalRunLevels)
        run.rewardedBosses = max(run.rewardedBosses or 0, totalBosses)
        NS.DB.legacyXP = (NS.DB.legacyXP or 0) + earnedXP
        local startingLegacyLevel = tonumber(NS.DB.legacyLevel) or 1
        while NS.DB.legacyXP >= self:GetLegacyXPToNext(NS.DB.legacyLevel) do
            NS.DB.legacyXP = NS.DB.legacyXP - self:GetLegacyXPToNext(NS.DB.legacyLevel)
            NS.DB.legacyLevel = (NS.DB.legacyLevel or 1) + 1
        end
        NS.DB.classTalentPoints = NS.DB.classTalentPoints or {}
        local pointsToAward = TalentPointsAtLevel(NS.DB.legacyLevel) - TalentPointsAtLevel(startingLegacyLevel)
        NS.DB.classTalentFirstPoint = NS.DB.classTalentFirstPoint or {}
        local firstPoint = not NS.DB.classTalentFirstPoint[run.classId]
        if firstPoint then pointsToAward = pointsToAward + 1 end
        if NS.Trees then
            local remainingCapacity = max(0, NS.Trees.MAX_CLASS_POINTS - NS.Trees:GetOwnedPoints(run.classId))
            pointsToAward = min(pointsToAward, remainingCapacity)
        end
        NS.DB.classTalentPoints[run.classId] = (NS.DB.classTalentPoints[run.classId] or 0) + pointsToAward
        NS.DB.classTalentFirstPoint[run.classId] = true
        run.legacyXPEarned = (run.legacyXPEarned or 0) + earnedXP
        run.talentPointsEarned = (run.talentPointsEarned or 0) + pointsToAward
    end
    if NS.Leaderboard then NS.Leaderboard:Record(run) end
end

function Engine:ContinueEndless()
    local run = self.run
    if not run or self.state ~= "VICTORY" or not run.zoneBossSpawned then return end
    run.endless = true
    self.state = "PLAYING"
    self.keysDown = {}
    self.mouseHeld = false
    if NS.UI then
        NS.UI:HideModals()
        NS.UI:ShowBanner("Endless mode — survive as long as you can!", { 1.0, 0.85, 0.25 })
    end
    if run.pendingLevelUps > 0 then
        self:TriggerNextLevelUp()
    end
end

function Engine:PauseGame(reason)
    if self.state == "PLAYING" then
        self.state = "PAUSED"
        self.keysDown = {}
        self.mouseHeld = false
        if NS.UI then NS.UI:ShowPauseModal(reason) end
    end
end

function Engine:ResumeGame()
    if self.state == "PAUSED" then
        self.state = "PLAYING"
        if NS.UI then NS.UI:HideModals() end
    end
end

function Engine:DamagePlayerFromEnemy(rawDamage, abilityName)
    local run = self.run
    if not run then return false end
    local player = run.player
    if player.iFrames > 0 then return false end

    local raceDodge = min(0.28, (Data.RACES[run.raceId].dodge or 0) + self:GetAttribute("agility") * 0.0004)
    if raceDodge > 0 and random() < raceDodge then
        player.iFrames = 0.25
        self:AddFloatingText(player.x, player.y + 18, "DODGE!", { 0.65, 0.85, 1.0 }, 0.6)
        return false
    end

    local damage = max(1, floor((rawDamage - self:GetArmor()) * (1 - self:GetDamageReduction())))
    if (player.shield or 0) > 0 then
        local absorbed = min(damage, player.shield)
        player.shield = player.shield - absorbed
        damage = damage - absorbed
        if player.shield <= 0 then player.shieldTimer = 0 end
        self:AddFloatingText(player.x, player.y + 30, "ABSORB " .. absorbed, { 0.55, 0.85, 1.0 }, 0.55)
    end
    if damage <= 0 then
        player.iFrames = 0.24
        return true
    end
    player.hp = player.hp - damage
    player.iFrames = 0.38
    player.flashTimer = 0.18
    self:AddFloatingText(player.x, player.y + 18, "-" .. damage, { 1.0, 0.2, 0.2 }, 0.65)
    if abilityName and abilityName ~= "" then
        self:AddFloatingText(player.x, player.y + 32, abilityName, { 1.0, 0.55, 0.25 }, 0.6)
    end
    SafePlaySound("PLAYER_DAMAGE")
    if player.hp <= 0 then self:TriggerPlayerDeath() end
    return true
end

function Engine:UpdateEnemyAbility(enemy, dt, player)
    local ability = enemy.ability
    if not ability then return end
    if enemy.stunTimer > 0 then
        if enemy.castTimer > 0 then
            enemy.castTimer = 0
            enemy.abilityCooldown = max(enemy.abilityCooldown or 0, 1.0)
        end
        return
    end

    enemy.abilityCooldown = max(0, (enemy.abilityCooldown or 0) - dt)
    if enemy.castTimer > 0 then
        enemy.castTimer = max(0, enemy.castTimer - dt)
        if enemy.castTimer <= 0 then
            if ability.kind == "bolt" or ability.kind == "slam" then
                local radius = ability.radius or 40
                self:AddBurst(enemy.castX, enemy.castY, radius, ability.color, 0.28)
                if DistSq(player.x, player.y, enemy.castX, enemy.castY) <= radius * radius then
                    self:DamagePlayerFromEnemy(enemy.damage * (ability.damageMult or 1.25), ability.name)
                end
            elseif ability.kind == "charge" then
                enemy.chargeTimer = ability.duration or 0.38
                enemy.chargeTargetX = enemy.castX
                enemy.chargeTargetY = enemy.castY
            end
            enemy.castX, enemy.castY = nil, nil
        end
        return
    end

    if enemy.abilityCooldown > 0 then return end
    local dx, dy = player.x - enemy.x, player.y - enemy.y
    local distance = sqrt(dx * dx + dy * dy)
    local maxRange = ability.range or 160
    local minRange = (ability.kind == "slam") and 0 or (ability.minRange or 82)
    if distance < minRange or distance > maxRange then return end

    enemy.castDuration = ability.windup or 0.7
    enemy.castTimer = enemy.castDuration
    enemy.abilityCooldown = ability.cooldown or 5
    PlayRunCue("SPELL_CAST", 1.0)
    if ability.kind == "slam" then
        enemy.castX, enemy.castY = enemy.x, enemy.y
    else
        enemy.castX, enemy.castY = player.x, player.y
    end
    local warnRadius = ability.radius or (ability.kind == "charge" and 34 or 28)
    self:AddBurst(enemy.castX, enemy.castY, warnRadius, ability.color, enemy.castDuration)
end

function Engine:Update(dt)
    if self.state ~= "PLAYING" or not self.run then return end
    if dt > 0.05 then dt = 0.05 end

    local run = self.run
    local p = run.player
    run.elapsed = run.elapsed + dt
    if NS.Vendor then NS.Vendor:OnRunUpdate(self, dt) end

    local curZone = Data.ZONES[run.zoneIndex] or Data.ZONES[1]
    local runFaction = GetRunFaction(run)
    local zonePool = GetZonePool(curZone, runFaction)
    local zoneBossId = GetZoneBossId(curZone, runFaction)
    local streamerEventCutoff = (curZone.duration or Data.ZONE_LEVEL_DURATION) - 30
    if (not run.zoneBossSpawned or run.endless) and (run.endless or run.elapsed < streamerEventCutoff) then
        run.streamerSpawnTimer = (run.streamerSpawnTimer or random(65, 145)) - dt
        if run.streamerSpawnTimer <= 0 then
            if run.activeBoss then
                run.streamerSpawnTimer = 8
            else
                local candidates = Data.STREAMER_HUNTERS or {}
                if #candidates > 0 then
                    local streamerId = candidates[random(1, #candidates)]
                    if not self:SpawnEnemy(streamerId, false) then
                        run.streamerSpawnTimer = 8
                    else
                        run.streamerSpawnTimer = random(135, 220)
                    end
                end
            end
        end
    end
    if not run.zoneBossSpawned and run.elapsed >= (curZone.duration or Data.ZONE_LEVEL_DURATION) then
        run.zoneBossSpawned = true
        self:SpawnEnemy(zoneBossId, false)
        local boss = Data.ENEMIES[zoneBossId]
        if boss and NS.UI then
            NS.UI:ShowBanner(boss.name .. " has arrived!", { 1.0, 0.35, 0.15 })
        end
    end

    if p.racialCD > 0 then p.racialCD = max(0, p.racialCD - dt) end
    if p.racialBuffTimer > 0 then p.racialBuffTimer = max(0, p.racialBuffTimer - dt) end
    if p.shieldTimer > 0 then
        p.shieldTimer = max(0, p.shieldTimer - dt)
        if p.shieldTimer <= 0 then p.shield = 0 end
    end
    for buffId, buff in pairs(p.activeBuffs or {}) do
        buff.remaining = max(0, (buff.remaining or 0) - dt)
        if buff.remaining <= 0 then
            local healthLoss = buff.bonuses and buff.bonuses.maxHP or 0
            if healthLoss > 0 then
                p.maxHP = max(1, p.maxHP - healthLoss)
                p.hp = min(p.hp, p.maxHP)
            end
            p.activeBuffs[buffId] = nil
        end
    end
    if NS.DB and NS.DB.autoRacial ~= false and p.racialCD <= 0 and #run.enemies > 0 then
        self:TriggerRacial()
    end

    local mx, my = 0, 0
    if self.keysDown.W or self.keysDown.UP then my = my + 1 end
    if self.keysDown.S or self.keysDown.DOWN then my = my - 1 end
    if self.keysDown.D or self.keysDown.RIGHT then mx = mx + 1 end
    if self.keysDown.A or self.keysDown.LEFT then mx = mx - 1 end
    if self.keysDown.Q then mx = mx - 1; my = my + 1 end
    if self.keysDown.E then mx = mx + 1; my = my + 1 end

    if mx == 0 and my == 0 and (self.mouseSteer or self.mouseHeld) and NS.UI then
        local dx, dy = NS.UI:GetCursorOffsetFromArenaCenter()
        if dx and dy then
            local d2 = dx * dx + dy * dy
            if d2 > 64 then
                local d = sqrt(d2)
                mx = dx / d
                my = dy / d
            end
        end
    end

    if mx ~= 0 or my ~= 0 then
        local len = sqrt(mx * mx + my * my)
        mx = mx / len
        my = my / len
        local spd = self:GetMoveSpeed()
        p.x = p.x + mx * spd * dt
        p.y = p.y + my * spd * dt
        p.facingX = mx
        p.facingY = my
    end

    self:TickResource(dt)
    local regen = self:GetRegen()
    if regen > 0 and p.hp > 0 and p.hp < p.maxHP then
        p.hp = min(p.maxHP, p.hp + regen * dt)
    end
    if p.iFrames > 0 then p.iFrames = max(0, p.iFrames - dt) end
    if p.flashTimer > 0 then p.flashTimer = max(0, p.flashTimer - dt) end
    if run.auraPulseTimer > 0 then run.auraPulseTimer = max(0, run.auraPulseTimer - dt) end

    run.spawnTimer = run.spawnTimer - dt
    if run.spawnTimer <= 0 then
        local rate = curZone.spawnRate
        run.spawnTimer = rate
        local batch = (run.elapsed > (curZone.duration or Data.ZONE_LEVEL_DURATION) * 0.58 and random() < 0.38) and 2 or 1
        for _ = 1, batch do
            local arch = zonePool[random(1, #zonePool)]
            self:SpawnEnemy(arch, false)
        end
    end

    run.eliteTimer = run.eliteTimer - dt
    if run.eliteTimer <= 0 then
        run.eliteTimer = run.zoneIndex >= 5 and 42 or 55
        local arch = zonePool[random(1, #zonePool)]
        self:SpawnEnemy(arch, true)
    end

    self:UpdateBasicAttack(dt)

    for _, wId in ipairs(run.weaponOrder) do
        local w = run.weapons[wId]
        local stats = self:GetWeaponEffectiveStats(w)
        if stats.type == "orbit" then
            w.spinAngle = (w.spinAngle + stats.spinSpeed * dt) % TWO_PI
            -- Orbiting spells cost their resource once per second while they are active
            w.drainTimer = (w.drainTimer or 0) - dt
            if w.drainTimer <= 0 then
                w.drainTimer = 1.0
                w.orbitActive = self:SpendResource(self:GetSpellCost(stats, wId))
            end
            local bladeCount = stats.blades or 2
            local rad = stats.radius or 58
            local hitR = (stats.size or 16) * 0.65
            for b = 1, bladeCount do
                local ang = w.spinAngle + (b - 1) * (TWO_PI / bladeCount)
                local bx = p.x + cos(ang) * rad
                local by = p.y + sin(ang) * rad
                for i = #run.enemies, 1, -1 do
                    local e = run.enemies[i]
                    local lastHit = run.orbitHits[e.id] or -99
                    if run.elapsed - lastHit >= (stats.hitInterval or 0.4) then
                        local hitDist = hitR + e.size * 0.45
                        if DistSq(bx, by, e.x, e.y) <= hitDist * hitDist then
                            run.orbitHits[e.id] = run.elapsed
                            local dx, dy = e.x - p.x, e.y - p.y
                            local d = sqrt(dx * dx + dy * dy) + 0.01
                            if w.orbitActive then
                                self:DamageEnemy(e, stats.damage, (dx / d) * 65, (dy / d) * 65)
                            end
                        end
                    end
                end
            end
        else
            w.timer = w.timer - dt
            if w.timer <= 0 then
                if stats.killWindow and (not run.lastKillAt or run.elapsed - run.lastKillAt > stats.killWindow
                    or not self:FindNearestEnemy(p.x, p.y, stats.radius ^ 2)) then
                    w.timer = 0.15
                elseif stats.castTime and not w.aiming then
                    w.aiming = true
                    w.timer = stats.castTime
                    self:AddFloatingText(p.x, p.y + 24, "Aiming", stats.color, stats.castTime)
                elseif self:SpendResource(self:GetSpellCost(stats, wId)) then
                    w.aiming = nil
                    w.timer = stats.cooldown
                    self:FireWeapon(w, stats)
                else
                    w.timer = 0.1
                end
            end
        end
    end

    local imp = run.imp
    if imp then
        local follow = min(1, dt * 6)
        imp.x = imp.x + (p.x - p.facingX * 28 - imp.x) * follow
        imp.y = imp.y + (p.y - p.facingY * 28 - 14 - imp.y) * follow
        imp.timer = imp.timer - dt
        if imp.timer <= 0 then
            local target = self:FindNearestEnemy(imp.x, imp.y, 250 ^ 2)
            if target then
                local shot = self:GetWeaponEffectiveStats(run.weapons.SUMMON_IMP)
                local angle = atan2(target.y - imp.y, target.x - imp.x)
                table.insert(run.projectiles, {
                    x = imp.x, y = imp.y, vx = cos(angle) * shot.speed, vy = sin(angle) * shot.speed,
                    damage = shot.damage, pierce = 1, size = shot.size, color = shot.color,
                    icon = shot.projectileIcon, life = 1.5, hitSet = {}, kind = "projectile_nearest",
                })
                imp.timer = shot.cooldown
            else
                imp.timer = 0.2
            end
        end
    end

    local hunterPet = run.hunterPet
    if hunterPet then
        local follow = min(1, dt * 6)
        hunterPet.x = hunterPet.x + (p.x - p.facingX * 30 - hunterPet.x) * follow
        hunterPet.y = hunterPet.y + (p.y - p.facingY * 30 - 15 - hunterPet.y) * follow
        hunterPet.timer = hunterPet.timer - dt
        if hunterPet.timer <= 0 then
            local target = self:FindNearestEnemy(hunterPet.x, hunterPet.y, 250 ^ 2)
            if target then
                hunterPet.timer = max(0.9, 1.8 * self:GetCooldownMult())
                self:AddBolt(hunterPet.x, hunterPet.y, target.x, target.y, { 0.72, 0.82, 0.38 })
                self:DamageEnemy(target, 12 * self:GetDamageMult())
            else
                hunterPet.timer = 0.2
            end
        end
    end

    for i = #run.totems, 1, -1 do
        local t = run.totems[i]
        t.fuse = t.fuse - dt
        if t.fuse <= 0 then
            self:AddBurst(t.x, t.y, t.radius, t.color, 0.42, t.icon)
            local r2 = t.radius * t.radius
            for j = #run.enemies, 1, -1 do
                local e = run.enemies[j]
                local dx, dy = e.x - t.x, e.y - t.y
                local d2 = dx * dx + dy * dy
                if d2 <= r2 then
                    local d = sqrt(d2) + 0.01
                    self:DamageEnemy(e, t.damage, (dx / d) * 120, (dy / d) * 120)
                end
            end
            if t.widget and NS.UI then NS.UI:ReleaseTotemWidget(t.widget) end
            table.remove(run.totems, i)
        end
    end

    for i = #run.zones, 1, -1 do
        local z = run.zones[i]
        z.life = z.life - dt
        z.tickTimer = z.tickTimer - dt
        if z.tickTimer <= 0 then
            z.tickTimer = 0.45
            local r2 = z.radius * z.radius
            for j = #run.enemies, 1, -1 do
                local e = run.enemies[j]
                if DistSq(z.x, z.y, e.x, e.y) <= r2 then
                    e.slowTimer = 0.65
                    e.slowFactor = z.slow
                    self:DamageEnemy(e, z.damage, 0, 0)
                end
            end
        end
        if z.life <= 0 then
            if z.widget and NS.UI then NS.UI:ReleaseZoneWidget(z.widget) end
            table.remove(run.zones, i)
        end
    end

    for i = #run.projectiles, 1, -1 do
        local proj = run.projectiles[i]
        proj.life = proj.life - dt

        if proj.kind == "homing" and proj.targetId then
            local target = nil
            for j = 1, #run.enemies do
                if run.enemies[j].id == proj.targetId then
                    target = run.enemies[j]
                    break
                end
            end
            if not target then
                target = self:FindNearestEnemy(proj.x, proj.y, 260 * 260)
                proj.targetId = target and target.id or nil
            end
            if target then
                local ang = atan2(target.y - proj.y, target.x - proj.x)
                local curAng = atan2(proj.vy, proj.vx)
                local diff = AngleDiff(ang, curAng)
                local newAng = curAng + Clamp(diff, -7.5 * dt, 7.5 * dt)
                proj.vx = cos(newAng) * proj.speed
                proj.vy = sin(newAng) * proj.speed
            end
        end

        proj.x = proj.x + proj.vx * dt
        proj.y = proj.y + proj.vy * dt

        local removed = false
        for j = #run.enemies, 1, -1 do
            local e = run.enemies[j]
            if not proj.hitSet[e.id] then
                local hitDist = ((proj.size or 14) * 0.5) + ((e.size or 16) * 0.48)
                if DistSq(proj.x, proj.y, e.x, e.y) <= hitDist * hitDist then
                    proj.hitSet[e.id] = true
                    if proj.slow then
                        e.slowTimer = 1.4
                        e.slowFactor = proj.slow
                    end
                    if proj.kind == "pyroblast" and proj.blastRadius then
                        self:AddBurst(proj.x, proj.y, proj.blastRadius, proj.color or { 1.0, 0.35, 0.08 }, 0.42, proj.icon)
                        local br2 = proj.blastRadius * proj.blastRadius
                        for k = #run.enemies, 1, -1 do
                            local ae = run.enemies[k]
                            if DistSq(proj.x, proj.y, ae.x, ae.y) <= br2 then
                                self:DamageEnemy(ae, proj.damage, 0, 0, true)
                            end
                        end
                    else
                        local spd = sqrt(proj.vx * proj.vx + proj.vy * proj.vy) + 0.01
                        local hitDamage = proj.damage
                        if proj.executeBelow and e.hp <= e.maxHP * proj.executeBelow then
                            hitDamage = hitDamage * (proj.executeMult or 2)
                        end
                        local health = e.hp
                        self:DamageEnemy(e, hitDamage, (proj.vx / spd) * 45, (proj.vy / spd) * 45, proj.forceCrit)
                        if proj.backlash and e.hp > 0 then
                            p.hp = max(1, p.hp - (health - e.hp) * proj.backlash)
                        end
                        self:AddBurst(proj.x, proj.y, 18, proj.color or { 1, 1, 1 }, 0.22, proj.icon)
                    end
                    proj.pierce = proj.pierce - 1
                    if proj.pierce <= 0 then
                        removed = true
                        break
                    end
                end
            end
        end

        if removed or proj.life <= 0 then
            if proj.widget and NS.UI then NS.UI:ReleaseProjWidget(proj.widget) end
            table.remove(run.projectiles, i)
        end
    end

    local enemies = run.enemies
    local nEnemies = #enemies
    for i = nEnemies, 1, -1 do
        local e = enemies[i]
        if e.hp <= 0 then
            if e.widget and NS.UI then NS.UI:ReleaseEnemyWidget(e.widget) end
            table.remove(enemies, i)
        else
            if e.flashTimer > 0 then e.flashTimer = max(0, e.flashTimer - dt) end
            if e.slowTimer > 0 then e.slowTimer = max(0, e.slowTimer - dt) end
            if e.stunTimer > 0 then e.stunTimer = max(0, e.stunTimer - dt) end

            if e.mark and run.elapsed >= e.mark.expires then
                local mark = e.mark
                e.mark = nil
                if mark.stored > 0 then self:DamageEnemy(e, mark.stored * mark.fraction, 0, 0) end
            end
            if e.dots then
                for source, dot in pairs(e.dots) do
                    dot.remaining = dot.remaining - dt
                    dot.tick = dot.tick - dt
                    if dot.tick <= 0 and e.hp > 0 then
                        local health = e.hp
                        dot.tick = dot.tick + 0.55
                        self:DamageEnemy(e, dot.damage, 0, 0)
                        if dot.drain then
                            local drained = health - max(0, e.hp)
                            p.hp = min(p.maxHP, p.hp + drained * dot.drain * self:GetHealingMult())
                        end
                    end
                    if dot.remaining <= 0 then e.dots[source] = nil end
                end
                if not next(e.dots) then e.dots = nil end
            end

            self:UpdateEnemyAbility(e, dt, p)
            if self.state ~= "PLAYING" then break end

            if e.hp > 0 then
                local dx, dy = p.x - e.x, p.y - e.y
                local d2 = dx * dx + dy * dy

                if not e.isBoss and d2 > 680 * 680 then
                    if e.widget and NS.UI then NS.UI:ReleaseEnemyWidget(e.widget) end
                    table.remove(enemies, i)
                else
                    local d = sqrt(d2) + 0.01
                    local moveX, moveY = dx / d, dy / d
                    local spd = (e.stunTimer > 0) and 0 or (e.speed * (e.slowTimer > 0 and (1 - e.slowFactor) or 1))
                    if e.chargeTimer > 0 then
                        e.chargeTimer = max(0, e.chargeTimer - dt)
                        local chargeX = (e.chargeTargetX or p.x) - e.x
                        local chargeY = (e.chargeTargetY or p.y) - e.y
                        local chargeDistance = sqrt(chargeX * chargeX + chargeY * chargeY)
                        if chargeDistance > 1 then
                            moveX, moveY = chargeX / chargeDistance, chargeY / chargeDistance
                        end
                        spd = e.ability.speed or e.speed * 3
                        if e.chargeTimer <= 0 then e.chargeTargetX, e.chargeTargetY = nil, nil end
                    elseif e.castTimer > 0 then
                        spd = spd * 0.35
                    end
                    if e.rootUntil and run.elapsed < e.rootUntil then spd = 0 end
                    e.x = e.x + (moveX * spd + e.knockVX) * dt
                    e.y = e.y + (moveY * spd + e.knockVY) * dt
                    e.knockVX = e.knockVX * max(0, 1 - 10 * dt)
                    e.knockVY = e.knockVY * max(0, 1 - 10 * dt)

                    local touchDist = 14 + e.size * 0.42
                    if d <= touchDist and p.iFrames <= 0 and e.stunTimer <= 0 then
                        self:DamagePlayerFromEnemy(e.damage)
                        if p.hp <= 0 and self.state ~= "PLAYING" then
                            break
                        end
                    end
                end
            else
                if e.widget and NS.UI then NS.UI:ReleaseEnemyWidget(e.widget) end
                table.remove(enemies, i)
            end
        end
    end

    if self.state ~= "PLAYING" then return end

    nEnemies = #enemies
    for i = 1, nEnemies - 1 do
        local a = enemies[i]
        for j = i + 1, min(nEnemies, i + 18) do
            local b = enemies[j]
            local dx, dy = b.x - a.x, b.y - a.y
            local minD = (a.size + b.size) * 0.38
            local d2 = dx * dx + dy * dy
            if d2 > 0.01 and d2 < minD * minD then
                local d = sqrt(d2)
                local push = (minD - d) * 0.45
                local nx, ny = dx / d, dy / d
                a.x = a.x - nx * push
                a.y = a.y - ny * push
                b.x = b.x + nx * push
                b.y = b.y + ny * push
            end
        end
    end

    local pickR = self:GetPickupRadius()
    local pickR2 = pickR * pickR
    for i = #run.pickups, 1, -1 do
        local pk = run.pickups[i]
        local dx, dy = p.x - pk.x, p.y - pk.y
        local d2 = dx * dx + dy * dy
        if pk.kind ~= "chest" and d2 <= pickR2 then
            pk.magnetized = true
        end
        if pk.magnetized then
            local d = sqrt(d2) + 0.01
            local pullSpd = 340
            pk.x = pk.x + (dx / d) * pullSpd * dt
            pk.y = pk.y + (dy / d) * pullSpd * dt
        end
        if d2 <= 22 * 22 then
            if pk.kind == "xp" then
                self:GrantXP(pk.value)
            elseif pk.kind == "gold" then
                local amt = pk.value or 1
                run.goldEarned = run.goldEarned + amt
                self:AddFloatingText(p.x, p.y + 18, "+" .. amt .. "g", { 1.0, 0.85, 0.1 }, 0.8)
            elseif pk.kind == "heal" then
                local healAmt = pk.value or 30
                p.hp = min(p.maxHP, p.hp + healAmt)
                self:AddFloatingText(p.x, p.y + 18, "+" .. healAmt .. " HP", { 0.3, 1.0, 0.45 }, 0.8)
                SafePlaySound("ITEM_USE")
            elseif pk.kind == "magnet" then
                self:AddFloatingText(p.x, p.y + 20, "LOOT MAGNET!", { 0.45, 0.85, 1.0 }, 1.1)
                for j = 1, #run.pickups do
                    if run.pickups[j].kind ~= "chest" then
                        run.pickups[j].magnetized = true
                    end
                end
                SafePlaySound("LEVELUPSOUND")
            elseif pk.kind == "gear" then
                local item = Data.GEAR_ITEMS[pk.gearId]
                if item then self:PromptGearDrop(item.id) end
            elseif pk.kind == "chest" then
                if pk.widget and NS.UI then NS.UI:ReleasePickupWidget(pk.widget) end
                table.remove(run.pickups, i)
                self:OpenChest()
                break
            end
            if pk.widget and NS.UI then NS.UI:ReleasePickupWidget(pk.widget) end
            table.remove(run.pickups, i)
            if self.state ~= "PLAYING" then break end
        end
    end

    for i = #run.bolts, 1, -1 do
        local b = run.bolts[i]
        b.life = b.life - dt
        if b.life <= 0 then
            if b.widget and NS.UI then NS.UI:ReleaseBoltWidget(b.widget) end
            table.remove(run.bolts, i)
        end
    end

    for i = #run.bursts, 1, -1 do
        local br = run.bursts[i]
        br.life = br.life - dt
        if br.life <= 0 then
            if br.widget and NS.UI then NS.UI:ReleaseBurstWidget(br.widget) end
            table.remove(run.bursts, i)
        end
    end

    for i = #run.floatingTexts, 1, -1 do
        local ft = run.floatingTexts[i]
        ft.life = ft.life - dt
        ft.y = ft.y + ft.vy * dt
        if ft.life <= 0 then
            if ft.widget and NS.UI then NS.UI:ReleaseFloatingText(ft.widget) end
            table.remove(run.floatingTexts, i)
        end
    end
end
