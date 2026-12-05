local ADDON_NAME, NS = ...

local Data = {}
NS.Data = Data

Data.VERSION = "2.7.0"
Data.ARENA_W = 760
Data.ARENA_H = 470
Data.MAX_WEAPONS = 6
Data.MAX_PASSIVES = 6
Data.MAX_WEAPON_RANK = 5
Data.MAX_PASSIVE_RANK = 5
Data.ZONE_LEVEL_DURATION = 300
Data.DIFFICULTY_ORDER = { "EASY", "NORMAL", "HARD", "NIGHTMARE" }
Data.DIFFICULTIES = {
    EASY = { name = "Easy", enemyHealthMultiplier = 0.75, enemyDamageMultiplier = 0.80 },
    NORMAL = { name = "Normal", enemyHealthMultiplier = 1.00, enemyDamageMultiplier = 1.00 },
    HARD = { name = "Hard", enemyHealthMultiplier = 1.45, enemyDamageMultiplier = 1.20 },
    NIGHTMARE = { name = "Nightmare", enemyHealthMultiplier = 2.00, enemyDamageMultiplier = 1.50 },
}

-- WoW item quality colors for run loot plus the rank colors used by abilities.
Data.QUALITY = {
    [0] = { name = "Poor",      color = { 0.62, 0.62, 0.62 }, hex = "|cff9d9d9d" },
    [1] = { name = "Common",    color = { 1.00, 1.00, 1.00 }, hex = "|cffffffff" },
    [2] = { name = "Uncommon",  color = { 0.12, 1.00, 0.00 }, hex = "|cff1eff00" },
    [3] = { name = "Rare",      color = { 0.00, 0.44, 0.87 }, hex = "|cff0070dd" },
    [4] = { name = "Epic",      color = { 0.64, 0.21, 0.93 }, hex = "|cffa335ee" },
    [5] = { name = "Epic",      color = { 0.64, 0.21, 0.93 }, hex = "|cffa335ee" },
    [6] = { name = "Legendary", color = { 1.00, 0.50, 0.00 }, hex = "|cffff8000" },
}

function Data.GetRankQuality(rank, isEvolved)
    if isEvolved then return Data.QUALITY[6] end
    return Data.QUALITY[math.min(5, math.max(0, rank or 1))]
end

-- Per-class definitions, talent focuses, weapons, evolutions, and talents are loaded from Classes/<Class>/Data.lua.
Data.CLASSES = {}

Data.CLASS_ORDER = {
    "WARRIOR", "MAGE", "HUNTER",
    "PALADIN", "ROGUE", "PRIEST",
    "WARLOCK", "SHAMAN", "DRUID"
}

function Data.GetClassFocus(classId, focusId)
    if not focusId then return nil end
    local focuses = Data.CLASS_FOCI[classId] or Data.CLASS_FOCI.WARRIOR or {}
    for _, focus in ipairs(focuses) do
        if focus.id == focusId then return focus end
    end
end

-- Talent focus metadata is selected automatically from the class tree with the
-- most invested points. No focus is chosen from the Tavern.
Data.CLASS_FOCI = {}

-- Class profiles are split into Classes/<Class>/Profile.lua so each class's
-- role identity, primary attributes, and specialization priorities stay
-- editable beside that class's spell and talent data.
function Data.ApplyClassProfile(classId, attributes, roleSummary, identity, profiles)
    local class = Data.CLASSES[classId]
    if not class then error("Missing class data for profile " .. tostring(classId)) end
    class.attributes = attributes
    class.roleSummary = roleSummary
    class.identity = identity

    for focusId, profile in pairs(profiles or {}) do
        local focus = Data.GetClassFocus(classId, focusId)
        if not focus then error("Missing " .. tostring(focusId) .. " focus for " .. tostring(classId)) end
        for key, value in pairs(profile) do focus[key] = value end
        focus.statPriority = focus.statPriority or {}
        focus.majorTalents = focus.majorTalents or {}
        focus.fillerTalents = focus.fillerTalents or {}
        focus.roleLabel = table.concat(focus.roles or {}, " / ")
        focus.desc = profile.description or string.format("%s specialization. Stat priority: %s.",
            focus.roleLabel ~= "" and focus.roleLabel or "Class", table.concat(focus.statPriority, " > "))
    end
end

-- All 8 Classic WoW Races + Passive Perks & Racial Abilities
Data.RACES = {
    HUMAN = {
        id = "HUMAN", name = "Human", faction = "Alliance", color = { 0.35, 0.65, 1.0 },
        icon = "Interface\\Icons\\Achievement_Character_Human_Male",
        passiveDesc = "+12% XP Gain, +12% Gold Gain.", xpMult = 1.12, goldMult = 1.12,
        racial = { name = "Perception", cooldown = 22, duration = 6, icon = "Interface\\Icons\\Spell_Nature_Sleep", desc = "6s: +25% Crit Chance & +40% Pickup Range." },
    },
    DWARF = {
        id = "DWARF", name = "Dwarf", faction = "Alliance", color = { 0.85, 0.72, 0.45 },
        icon = "Interface\\Icons\\Achievement_Character_Dwarf_Male",
        passiveDesc = "+2 Armor, +18 Max HP.", armor = 2, maxHP = 18, attributes = { stamina = 2 },
        racial = { name = "Stoneform", cooldown = 24, duration = 5, icon = "Interface\\Icons\\Spell_Shadow_UnholyStrength", desc = "5s: +8 Armor & +25% Weapon Damage." },
    },
    NIGHTELF = {
        id = "NIGHTELF", name = "Night Elf", faction = "Alliance", color = { 0.62, 0.52, 0.95 },
        icon = "Interface\\Icons\\Achievement_Character_NightElf_Male",
        passiveDesc = "+8% Move Speed, +12% Evasion.", moveSpeedMult = 1.08, dodge = 0.12, attributes = { agility = 2 },
        racial = { name = "Shadowmeld", cooldown = 22, duration = 3.5, icon = "Interface\\Icons\\Ability_Stealth", desc = "3.5s: Phase into shadows (Invuln) + Shadow Nova." },
    },
    GNOME = {
        id = "GNOME", name = "Gnome", faction = "Alliance", color = { 0.45, 0.88, 0.98 },
        icon = "Interface\\Icons\\Achievement_Character_Gnome_Male",
        passiveDesc = "-10% Cooldowns, +20% Pickup Range.", cooldownMult = 0.90, pickupMult = 1.20, attributes = { intellect = 2 },
        racial = { name = "Escape Artist", cooldown = 18, duration = 3.5, icon = "Interface\\Icons\\Ability_Rogue_Sprint", desc = "Shock-pulse knocks back foes & grants +40% Speed for 3.5s." },
    },
    ORC = {
        id = "ORC", name = "Orc", faction = "Horde", color = { 0.42, 0.78, 0.35 },
        icon = "Interface\\Icons\\Achievement_Character_Orc_Male",
        passiveDesc = "+12% Damage, +15 Max HP.", damageMult = 1.12, maxHP = 15, attributes = { strength = 2 },
        racial = { name = "Blood Fury", cooldown = 22, duration = 6, icon = "Interface\\Icons\\Spell_Shadow_BloodBoil", desc = "6s: +40% Weapon Damage & -15% Cooldowns." },
    },
    UNDEAD = {
        id = "UNDEAD", name = "Undead", faction = "Horde", color = { 0.65, 0.48, 0.78 },
        icon = "Interface\\Icons\\Achievement_Character_Undead_Male",
        passiveDesc = "Cannibalize: Heal 1 HP every 8 kills.", cannibalize = true, attributes = { spirit = 2 },
        racial = { name = "Forsaken Will", cooldown = 24, duration = 2.5, icon = "Interface\\Icons\\Spell_Shadow_AuraOfDarkness", desc = "Shadow wave damages nearby foes & grants 2.5s Invuln." },
    },
    TAUREN = {
        id = "TAUREN", name = "Tauren", faction = "Horde", color = { 0.82, 0.56, 0.32 },
        icon = "Interface\\Icons\\Achievement_Character_Tauren_Male",
        passiveDesc = "+32 Max HP, +0.6 HP/s Regen.", maxHP = 32, regen = 0.6, attributes = { stamina = 3 },
        racial = { name = "War Stomp", cooldown = 18, duration = 2.5, icon = "Interface\\Icons\\Ability_WarStomp", desc = "Slams 155px around you, dealing AoE & stunning for 2.5s." },
    },
    TROLL = {
        id = "TROLL", name = "Troll", faction = "Horde", color = { 0.32, 0.85, 0.75 },
        icon = "Interface\\Icons\\Achievement_Character_Troll_Male",
        passiveDesc = "+1.0 HP/s Regen, +8% Move Speed.", regen = 1.0, moveSpeedMult = 1.08, attributes = { agility = 1, spirit = 1 },
        racial = { name = "Berserking", cooldown = 20, duration = 6, icon = "Interface\\Icons\\Ability_Warrior_InnerRage", desc = "6s: -35% Cooldowns (up to -50% below 50% HP)." },
    },
}

Data.RACE_ORDER = {
    "HUMAN", "ORC",
    "DWARF", "UNDEAD",
    "NIGHTELF", "TAUREN",
    "GNOME", "TROLL"
}

-- Playable class/race pairings for the eight original races in WoW: Forever.
-- This includes Forever's six new pairings: Human Hunter, Dwarf Shaman,
-- Gnome Priest, Orc Mage, Undead Paladin, and Troll Warlock.
Data.CLASS_RACES = {
    WARRIOR = { HUMAN = true, DWARF = true, NIGHTELF = true, GNOME = true, ORC = true, UNDEAD = true, TAUREN = true, TROLL = true },
    PALADIN = { HUMAN = true, DWARF = true, UNDEAD = true },
    HUNTER = { HUMAN = true, DWARF = true, NIGHTELF = true, ORC = true, TAUREN = true, TROLL = true },
    ROGUE = { HUMAN = true, DWARF = true, NIGHTELF = true, GNOME = true, ORC = true, UNDEAD = true, TROLL = true },
    PRIEST = { HUMAN = true, DWARF = true, NIGHTELF = true, GNOME = true, UNDEAD = true, TROLL = true },
    SHAMAN = { DWARF = true, ORC = true, TAUREN = true, TROLL = true },
    MAGE = { HUMAN = true, GNOME = true, ORC = true, UNDEAD = true, TROLL = true },
    WARLOCK = { HUMAN = true, GNOME = true, ORC = true, UNDEAD = true, TROLL = true },
    DRUID = { NIGHTELF = true, TAUREN = true },
}

function Data.IsRaceClassAllowed(classId, raceId)
    local validRaces = Data.CLASS_RACES[classId]
    return validRaces ~= nil and validRaces[raceId] == true
end

function Data.GetFirstRaceForClass(classId)
    for _, raceId in ipairs(Data.RACE_ORDER) do
        if Data.IsRaceClassAllowed(classId, raceId) then return raceId end
    end
end

-- Class modules fill the shared ability registry below.
Data.WEAPONS = {}

Data.CLASS_WEAPON_COPIES = {}

function Data.RegisterSpellCopy(classId, sourceId, id, name, desc, changes)
    Data.CLASS_WEAPON_COPIES[classId] = Data.CLASS_WEAPON_COPIES[classId] or {}
    table.insert(Data.CLASS_WEAPON_COPIES[classId], { sourceId = sourceId, id = id, name = name, desc = desc, changes = changes })
end

function Data.FinalizeClassData()
    for _, classId in ipairs(Data.CLASS_ORDER) do
        for _, copy in ipairs(Data.CLASS_WEAPON_COPIES[classId] or {}) do
            local source = Data.WEAPONS[copy.sourceId]
            if not source then error("Unknown source spell " .. tostring(copy.sourceId) .. " for " .. tostring(copy.id)) end
            local spell = {}
            for key, value in pairs(source) do spell[key] = value end
            spell.id, spell.name, spell.desc = copy.id, copy.name, copy.desc
            spell.evolveWith, spell.evolveTo = nil, nil
            for key, value in pairs(copy.changes or {}) do spell[key] = value end
            Data.WEAPONS[copy.id] = spell
        end
    end
end

-- Class modules fill the evolution and talent registries below.
Data.EVOLUTIONS = {}
Data.CLASS_TALENTS = {}


-- 9 Classic Passive Tomes & Buffs
Data.PASSIVES = {
    MIGHT = { id = "MIGHT", name = "Tome of Might", icon = "Interface\\Icons\\Spell_Holy_FistOfJustice", color = { 1.0, 0.65, 0.2 }, desc = "+15% Weapon Damage per rank." },
    CHEETAH = { id = "CHEETAH", name = "Tome of Swiftness", icon = "Interface\\Icons\\Ability_Mount_JungleTiger", color = { 0.55, 0.95, 0.45 }, desc = "+10% Movement Speed per rank." },
    INTELLECT = { id = "INTELLECT", name = "Tome of Intellect", icon = "Interface\\Icons\\Spell_Holy_MagicalSentry", color = { 0.35, 0.75, 1.0 }, desc = "-8% Weapon Cooldowns per rank." },
    FORTITUDE = { id = "FORTITUDE", name = "Tome of Fortitude", icon = "Interface\\Icons\\Spell_Holy_WordFortitude", color = { 1.0, 0.92, 0.65 }, desc = "+22 Max HP and +0.5 HP/s Regen per rank." },
    MAGNET = { id = "MAGNET", name = "Gnomish Loot Magnet", icon = "Interface\\Icons\\INV_Misc_Gear_01", color = { 0.85, 0.65, 1.0 }, desc = "+30% Loot Pickup Range per rank." },
    THORIUM = { id = "THORIUM", name = "Thorium Armor", icon = "Interface\\Icons\\INV_Chest_Plate06", color = { 0.72, 0.76, 0.82 }, desc = "+2 Flat Damage Reduction per rank." },
    JUSTICE = { id = "JUSTICE", name = "Mark of Tyranny", icon = "Interface\\Icons\\INV_Jewelry_Talisman_01", color = { 1.0, 0.35, 0.35 }, desc = "+7% Crit Chance & +15% Crit Damage per rank." },
    MOON_IDOL = { id = "MOON_IDOL", name = "Idol of the Moon", icon = "Interface\\Icons\\INV_Misc_Idol_02", color = { 0.65, 0.85, 1.0 }, desc = "+12% AoE Radius & Projectile Size per rank." },
    EPHEMERAL = { id = "EPHEMERAL", name = "Scarab Brooch", icon = "Interface\\Icons\\INV_Misc_QirajiCrystal_02", color = { 0.95, 0.82, 0.25 }, desc = "+12% XP Gain & +15% Gold Gain per rank." },
}

Data.PASSIVE_ORDER = {
    "MIGHT", "CHEETAH", "INTELLECT", "FORTITUDE", "MAGNET",
    "THORIUM", "JUSTICE", "MOON_IDOL", "EPHEMERAL"
}

-- Run-only equipment. Shared world loot includes weapons and accessories;
-- each class registers its blue T0 and epic T1 armor sets separately.
Data.CLASS_GEAR = {}
Data.GEAR_ITEMS = {}
Data.GEAR_ORDER = {}
Data.CLASS_STARTER_WEAPONS = {}

local GEAR_SLOTS = {
    { id = "head", label = "Head" },
    { id = "shoulders", label = "Shoulders" },
    { id = "chest", label = "Chest" },
    { id = "wrists", label = "Wrists" },
    { id = "hands", label = "Hands" },
    { id = "waist", label = "Waist" },
    { id = "legs", label = "Legs" },
    { id = "feet", label = "Feet" },
    { id = "mainHand", label = "Main Hand" },
    { id = "offHand", label = "Off Hand" },
    { id = "ranged", label = "Ranged" },
    { id = "ring1", label = "Ring 1" },
    { id = "ring2", label = "Ring 2" },
    { id = "trinket1", label = "Trinket 1" },
    { id = "trinket2", label = "Trinket 2" },
}
Data.GEAR_SLOTS = GEAR_SLOTS
local SET_GEAR_SLOTS = { unpack(GEAR_SLOTS, 1, 8) }
Data.SET_GEAR_SLOTS = SET_GEAR_SLOTS

local ARMOR_TYPES = {
    WARRIOR = "plate", PALADIN = "plate",
    HUNTER = "mail", SHAMAN = "mail",
    ROGUE = "leather", DRUID = "leather",
    MAGE = "cloth", PRIEST = "cloth", WARLOCK = "cloth",
}
Data.ARMOR_TYPES = ARMOR_TYPES

local CLASS_WEAPON_PROFICIENCIES = {
    WARRIOR = { oneHand = { Axe = true, Mace = true, Sword = true, Dagger = true, Fist = true }, twoHand = { Axe = true, Mace = true, Sword = true, Polearm = true, Staff = true }, ranged = { Bow = true, Crossbow = true, Gun = true, Thrown = true }, shield = true },
    PALADIN = { oneHand = { Axe = true, Mace = true, Sword = true }, twoHand = { Axe = true, Mace = true, Sword = true, Polearm = true }, shield = true },
    HUNTER = { oneHand = { Axe = true, Sword = true, Dagger = true, Fist = true }, twoHand = { Axe = true, Sword = true, Polearm = true, Staff = true }, ranged = { Bow = true, Crossbow = true, Gun = true } },
    ROGUE = { oneHand = { Axe = true, Mace = true, Sword = true, Dagger = true, Fist = true }, ranged = { Bow = true, Crossbow = true, Gun = true, Thrown = true } },
    SHAMAN = { oneHand = { Axe = true, Mace = true, Dagger = true, Fist = true }, twoHand = { Axe = true, Mace = true, Staff = true }, shield = true },
    DRUID = { oneHand = { Mace = true, Dagger = true, Fist = true }, twoHand = { Mace = true, Staff = true, Polearm = true } },
    PRIEST = { oneHand = { Mace = true, Dagger = true }, twoHand = { Staff = true }, ranged = { Wand = true } },
    MAGE = { oneHand = { Sword = true, Dagger = true }, twoHand = { Staff = true }, ranged = { Wand = true } },
    WARLOCK = { oneHand = { Sword = true, Dagger = true }, twoHand = { Staff = true }, ranged = { Wand = true } },
}
Data.CLASS_WEAPON_PROFICIENCIES = CLASS_WEAPON_PROFICIENCIES

local ARMOR_PROGRESSION = {
    cloth = { cloth = true }, leather = { cloth = true, leather = true },
    mail = { cloth = true, leather = true, mail = true },
    plate = { cloth = true, leather = true, mail = true, plate = true },
}

function Data.IsGearUsable(item, classId)
        if not item or not classId or (item.classId and item.classId ~= classId) then return false end
    if item.allowedClasses and not item.allowedClasses[classId] then return false end
    local classArmor = ARMOR_TYPES[classId]
    if item.armorType and not (ARMOR_PROGRESSION[classArmor] and ARMOR_PROGRESSION[classArmor][item.armorType]) then return false end
    if item.weaponType then
        local proficiency = CLASS_WEAPON_PROFICIENCIES[classId]
        if not proficiency then return false end
        if item.slot == "mainHand" then
            local hand
            if item.weaponHand == "twoHand" then hand = proficiency.twoHand else hand = proficiency.oneHand end
            return hand and hand[item.weaponType] == true or false
        elseif item.slot == "ranged" then
            return proficiency.ranged and proficiency.ranged[item.weaponType] == true or false
        elseif item.slot == "offHand" and item.weaponType == "Shield" then
            return proficiency.shield == true
        end
    end
    return true
end

local SLOT_ICONS = {
    plate = { head = "INV_Helmet_03", shoulders = "INV_Shoulder_22", chest = "INV_Chest_Plate06", wrists = "INV_Bracer_07", hands = "INV_Gauntlets_27", waist = "INV_Belt_12", legs = "INV_Pants_04", feet = "INV_Boots_05" },
    mail = { head = "INV_Helmet_25", shoulders = "INV_Shoulder_15", chest = "INV_Chest_Chain_15", wrists = "INV_Bracer_08", hands = "INV_Gauntlets_26", waist = "INV_Belt_16", legs = "INV_Pants_03", feet = "INV_Boots_07" },
    leather = { head = "INV_Helmet_41", shoulders = "INV_Shoulder_05", chest = "INV_Chest_Leather_10", wrists = "INV_Bracer_05", hands = "INV_Gauntlets_22", waist = "INV_Belt_13", legs = "INV_Pants_06", feet = "INV_Boots_05" },
    cloth = { head = "INV_Helmet_46", shoulders = "INV_Shoulder_02", chest = "INV_Chest_Cloth_06", wrists = "INV_Bracer_09", hands = "INV_Gauntlets_18", waist = "INV_Belt_04", legs = "INV_Pants_06", feet = "INV_Boots_05" },
}

local JEWELRY_AND_WEAPON_ICONS = {
    mainHand = "INV_Sword_04",
    offHand = "INV_Shield_04",
    ranged = "INV_WeaponCrossbow_01",
    ring1 = "INV_Jewelry_Ring_01",
    ring2 = "INV_Jewelry_Ring_02",
    trinket1 = "INV_Jewelry_Talisman_01",
    trinket2 = "INV_Jewelry_Talisman_02",
}

local LEGACY_WEAPON_TYPES = {
    ["Rusted Broadsword"] = { "Sword", "oneHand" }, ["Training Sword"] = { "Sword", "oneHand" },
    ["Stout Battlehammer"] = { "Mace", "oneHand" }, ["Witching Stave"] = { "Staff", "twoHand" },
    ["Sword of Omen"] = { "Sword", "oneHand" }, ["Archeus"] = { "Sword", "oneHand" },
    ["Arcanite Reaper"] = { "Axe", "twoHand" },
}
local LEGACY_OFFHAND_TYPES = {
    ["Cracked Buckler"] = "Shield", ["Small Round Shield"] = "Shield",
    ["Skullflame Shield"] = "Shield", ["Draconian Deflector"] = "Shield",
}

function Data.GetGearIcon(classId, slotId)
    local shared = JEWELRY_AND_WEAPON_ICONS[slotId]
    if shared then return "Interface\\Icons\\" .. shared end
    local armorType = ARMOR_TYPES[classId] or "cloth"
    local icon = SLOT_ICONS[armorType] and SLOT_ICONS[armorType][slotId]
    return icon and ("Interface\\Icons\\" .. icon) or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local WEAPON_TYPE_ICONS = {
    Axe = "INV_Axe_01", Mace = "INV_Mace_01", Sword = "INV_Sword_04",
    Dagger = "INV_Weapon_ShortBlade_01", Fist = "INV_Gauntlets_04",
    Polearm = "INV_Spear_07", Staff = "INV_Staff_13", Bow = "INV_Weapon_Bow_07",
    Crossbow = "INV_Weapon_Crossbow_01", Gun = "INV_Weapon_Rifle_01",
    Thrown = "INV_ThrowingKnife_04", Wand = "INV_Staff_08",
}

function Data.GetGearItemIcon(classId, item)
    if not item then return "Interface\\Icons\\INV_Misc_QuestionMark" end
    if item.icon then return item.icon end
    if item.slot == "mainHand" and item.weaponType then
        local icon = WEAPON_TYPE_ICONS[item.weaponType]
        if icon then return "Interface\\Icons\\" .. icon end
    elseif item.slot == "ranged" and item.weaponType then
        local icon = WEAPON_TYPE_ICONS[item.weaponType]
        if icon then return "Interface\\Icons\\" .. icon end
    elseif item.slot == "offHand" then
        if item.weaponType == "Shield" then return "Interface\\Icons\\INV_Shield_04" end
        if item.weaponType == "OffHand" then return "Interface\\Icons\\INV_Misc_Book_09" end
    end
    return Data.GetGearIcon(classId, item.slot)
end

function Data.RegisterForeverGear(definition)
    if type(definition) ~= "table" or not definition.id or not definition.name or not definition.slot then
        error("Invalid Forever gear definition")
    end
    local icon = definition.icon
    if not icon and definition.sourceItemId then
        local itemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
        if itemInfoInstant then
            local result = { pcall(itemInfoInstant, definition.sourceItemId) }
            if result[1] then
                -- Modern API returns itemID first and icon fifth; older API
                -- returned the item name first and icon tenth.
                if tonumber(result[2]) == tonumber(definition.sourceItemId) then
                    icon = result[6]
                else
                    icon = result[11]
                end
            end
        end
    end
    local item = {
        id = definition.id, sourceItemId = definition.sourceItemId,
        classId = definition.classId, allowedClasses = definition.allowedClasses,
        slot = definition.slot, slotLabel = definition.slotLabel,
        name = definition.name, quality = definition.quality or 1,
        power = definition.power or 1, minLevel = definition.minLevel or 1,
        dropWeight = definition.dropWeight or 1,
        icon = icon or (definition.classId and Data.GetGearIcon(definition.classId, definition.slot)),
        stats = definition.stats or {}, armorType = definition.armorType,
        weaponType = definition.weaponType == "Fist Weapon" and "Fist" or definition.weaponType,
        weaponHand = definition.weaponHand,
        setId = definition.setId, setName = definition.setName, setTier = definition.setTier,
    }
    item.desc = definition.desc or "No special stats."
    Data.GEAR_ITEMS[item.id] = item
    table.insert(Data.GEAR_ORDER, item.id)
    return item
end

function Data.RegisterClassStarterWeapon(classId, definition)
    if not Data.CLASSES[classId] or type(definition) ~= "table" then
        error("Invalid starter weapon definition for " .. tostring(classId))
    end
    local itemId = classId .. "_STARTER_WEAPON"
    local item = {
        id = itemId,
        classId = classId,
        name = definition.name or "Worn Weapon",
        slot = "mainHand",
        slotLabel = "Main Hand",
        quality = 0,
        power = 0,
        minLevel = 1,
        icon = definition.icon or Data.GetGearIcon(classId, "mainHand"),
        stats = {},
        desc = "A plain gray starter weapon. It has no bonus stats.",
        isStarterWeapon = true,
    }
    Data.GEAR_ITEMS[itemId] = item
    Data.CLASS_STARTER_WEAPONS[classId] = itemId
    return item
end

local T0_STATS = {
    head = { maxHP = 5, stamina = 2 }, shoulders = { armor = 1, stamina = 1 },
    chest = { damage = 0.015, stamina = 2 }, wrists = { cooldown = 0.015, agility = 1 },
    hands = { crit = 0.008, strength = 1, agility = 1 }, waist = { maxHP = 4, stamina = 2 },
    legs = { regen = 0.10, stamina = 1 }, feet = { moveSpeed = 0.015, agility = 1 },
    mainHand = { damage = 0.025, crit = 0.003, strength = 2 },
    offHand = { armor = 0.5, damageReduction = 0.005, stamina = 1 },
    ring1 = { crit = 0.004, damage = 0.008, intellect = 1 },
    ring2 = { cooldown = 0.008, damage = 0.008, spirit = 1 },
    trinket1 = { maxHP = 3, luck = 0.01, agility = 1 },
    trinket2 = { regen = 0.05, pickup = 0.015, intellect = 1 },
}

-- Classic-flavored Poor through Epic world drops. Class T0 and T1 armor sets
-- add class-specific rare and epic pieces.
local WORLD_LOOT = {
    head = {
        { "Silk Headband", 1 }, { "Russet Hat", 1 },
        { "Greenweave Headband", 2 }, { "Sentry's Headdress", 2 }, { "Sage's Circlet", 2 },
    },
    shoulders = {
        { "Lightweight Cloth Shoulders", 1 }, { "Light Mail Shoulderpads", 1 },
        { "Greenweave Mantle", 2 }, { "Sentry's Shoulderguards", 2 },
        { "Aurora Mantle", 2 },
    },
    chest = {
        { "Worn Leather Vest", 0 }, { "Patchwork Armor", 0 }, { "Linen Cloth Vest", 1 }, { "Woolen Vest", 1 },
        { "Greenweave Vest", 2 }, { "Crimson Silk Robe", 2 }, { "Black Mageweave Vest", 2 },
    },
    wrists = {
        { "Worn Leather Bracers", 0 }, { "Patchwork Bracers", 0 }, { "Linen Bracers", 1 }, { "Simple Cloth Wristbands", 1 },
        { "Greenweave Bracers", 2 }, { "Sentry's Armsplints", 2 }, { "Conjurer's Bracers", 2 },
    },
    hands = {
        { "Patchwork Gloves", 0 }, { "Worn Leather Gloves", 0 }, { "Wooly Mittens", 1 }, { "Studded Gloves", 1 },
        { "Greenweave Gloves", 2 }, { "Barbaric Gloves", 2 }, { "Ranger Gloves", 2 },
    },
    waist = {
        { "Worn Leather Belt", 0 }, { "Patchwork Belt", 0 }, { "Burnt Leather Belt", 0 }, { "Linen Belt", 1 },
        { "Greenweave Sash", 2 }, { "Sage's Sash", 2 }, { "Wicked Leather Belt", 2 },
    },
    legs = {
        { "Patchwork Pants", 0 }, { "Worn Leather Pants", 0 }, { "Loose Chain Pants", 0 }, { "Linen Pants", 1 }, { "Studded Pants", 1 },
        { "Greenweave Leggings", 2 }, { "Sage's Pants", 2 }, { "Black Mageweave Leggings", 2 },
    },
    feet = {
        { "Worn Leather Boots", 0 }, { "Patchwork Shoes", 0 }, { "Linen Boots", 1 }, { "Augmented Chain Boots", 1 },
        { "Greenweave Sandals", 2 }, { "Sentry's Boots", 2 }, { "Nimble Leather Boots", 2 },
    },
    mainHand = {
        { "Rusted Broadsword", 0 }, { "Training Sword", 1 }, { "Stout Battlehammer", 1 },
        { "Witching Stave", 2 }, { "Sword of Omen", 2 }, { "Archeus", 3 }, { "Arcanite Reaper", 4 },
    },
    offHand = {
        { "Cracked Buckler", 0 }, { "Small Round Shield", 1 }, { "Grimoire of the Dream", 1 },
        { "Orb of Mist", 2 }, { "Tome of the Lost", 2 }, { "Skullflame Shield", 3 }, { "Draconian Deflector", 4 },
    },
    ring1 = {
        { "Worn Copper Ring", 0 }, { "Ring of the Moon", 1 }, { "Signet of the Bronze Dragonflight", 2 },
        { "Blackstone Ring", 3 }, { "Ring of Spell Power", 4 },
    },
    ring2 = {
        { "Tarnished Band", 0 }, { "Band of the Unicorn", 1 }, { "Ring of Iron Will", 2 },
        { "Naglering", 3 }, { "Band of Accuria", 4 },
    },
    trinket1 = {
        { "Empty Lantern", 0 }, { "Minor Recombobulator", 1 }, { "Carrot on a Stick", 2 },
        { "Hand of Justice", 3 }, { "Talisman of Ephemeral Power", 4 },
    },
    trinket2 = {
        { "Worn Lucky Charm", 0 }, { "Rune of Perfection", 1 }, { "Mark of the Chosen", 2 },
        { "Blackhand's Breadth", 3 }, { "Badge of the Swarmguard", 4 },
    },
}
local WORLD_POWER = { [0] = 5, [1] = 10, [2] = 20, [3] = 30, [4] = 40 }
local WORLD_LEVEL = { [0] = 1, [1] = 1, [2] = 3, [3] = 6, [4] = 10 }
local WORLD_MULTIPLIER = { [0] = 0.12, [1] = 0.24, [2] = 0.48, [3] = 0.75, [4] = 1.0 }
local WORLD_DROP_WEIGHT = { [0] = 1.3, [1] = 1.2, [2] = 0.95, [3] = 0.55, [4] = 0.24 }

local DEFAULT_SET_BONUSES = {
    [0] = {
        [2] = { maxHP = 8 },
        [3] = { strength = 1 },
        [4] = { damage = 0.02 },
        [5] = { regen = 0.25 },
        [6] = { armor = 1 },
    },
    [1] = {
        [3] = { damage = 0.06 },
        [5] = { crit = 0.04 },
        [8] = { cooldown = 0.05, maxHP = 20 },
    },
}

local function ScaleStats(source, multiplier)
    local out = {}
    for key, value in pairs(source) do
        out[key] = value * multiplier
        if key == "maxHP" then
            out[key] = math.max(1, math.floor(out[key] + 0.5))
        elseif key == "armor" then
            out[key] = math.floor(out[key] * 10 + 0.5) / 10
        end
    end
    return out
end

local GEAR_STAT_LABELS = {
    strength = function(value) return string.format("+%s Strength", value) end,
    agility = function(value) return string.format("+%s Agility", value) end,
    stamina = function(value) return string.format("+%s Stamina", value) end,
    intellect = function(value) return string.format("+%s Intellect", value) end,
    spirit = function(value) return string.format("+%s Spirit", value) end,
    healing = function(value) return string.format("Equip: Increases healing by %s%%", value) end,
    resourceMax = function(value) return string.format("+%s Maximum Resource", value) end,
    resourceRegen = function(value) return string.format("Equip: Restores %s resource per second", value) end,
    maxHP = function(value) return string.format("+%s Maximum Health", value) end,
    armor = function(value) return string.format("+%s Armor", value) end,
    damage = function(value) return string.format("Equip: Increases damage done by %s%%", value) end,
    cooldown = function(value) return string.format("Equip: Reduces skill cooldowns by %s%%", value) end,
    crit = function(value) return string.format("Equip: Improves critical strike chance by %s%%", value) end,
    moveSpeed = function(value) return string.format("Equip: Increases movement speed by %s%%", value) end,
    regen = function(value) return string.format("Equip: Restores %s health per second", value) end,
    area = function(value) return string.format("Equip: Increases ability area by %s%%", value) end,
    pickup = function(value) return string.format("Equip: Increases pickup radius by %s%%", value) end,
    xp = function(value) return string.format("Equip: Increases experience gained by %s%%", value) end,
    gold = function(value) return string.format("Equip: Increases gold gained by %s%%", value) end,
    damageReduction = function(value) return string.format("Equip: Reduces damage taken by %s%%", value) end,
    luck = function(value) return string.format("Equip: Increases luck by %s%%", value) end,
}

local function FormatGearNumber(value)
    local rounded = math.floor(math.abs(value or 0) * 10 + 0.5) / 10
    if rounded == 0 and value and value ~= 0 then rounded = 0.1 end
    if math.abs(rounded - math.floor(rounded + 0.5)) < 0.00001 then
        return tostring(math.floor(rounded + 0.5))
    end
    return string.format("%.1f", rounded)
end

local GEAR_PERCENT_STATS = {
    damage = true, cooldown = true, crit = true, moveSpeed = true, area = true,
    pickup = true, xp = true, gold = true, damageReduction = true, healing = true, luck = true,
}

local SET_BONUS_PARTS = {
    [0] = { [2] = 0.10, [3] = 0.12, [4] = 0.16, [5] = 0.18, [6] = 0.24 },
    [1] = { [3] = 0.25, [5] = 0.35, [8] = 0.55 },
}

local function FormatGearStats(stats)
    local lines = {}
    for _, key in ipairs({ "strength", "agility", "stamina", "intellect", "spirit", "maxHP", "armor", "damage", "cooldown", "crit", "moveSpeed", "regen", "area", "pickup", "xp", "gold", "damageReduction", "healing", "resourceMax", "resourceRegen", "luck" }) do
        local value = stats[key]
        if value and value ~= 0 then
            local formatted = FormatGearNumber(value)
            if GEAR_PERCENT_STATS[key] then formatted = FormatGearNumber(value * 100) end
            table.insert(lines, GEAR_STAT_LABELS[key](formatted))
        end
    end
    return table.concat(lines, "\n")
end

local function RegisterWorldLoot()
    for _, slot in ipairs(GEAR_SLOTS) do
        for index, def in ipairs(WORLD_LOOT[slot.id] or {}) do
            local name, qualityRank = def[1], def[2]
            local itemId = "WORLD_" .. string.upper(slot.id) .. "_" .. index
            local item = {
                id = itemId,
                slot = slot.id,
                slotLabel = slot.label,
                quality = qualityRank,
                name = name,
                power = WORLD_POWER[qualityRank],
                minLevel = WORLD_LEVEL[qualityRank],
                dropWeight = WORLD_DROP_WEIGHT[qualityRank],
                stats = ScaleStats(T0_STATS[slot.id], WORLD_MULTIPLIER[qualityRank]),
                setId = nil,
                setName = nil,
            }
            if slot.id == "mainHand" then
                local weapon = LEGACY_WEAPON_TYPES[name]
                if weapon then item.weaponType, item.weaponHand = weapon[1], weapon[2] end
            elseif slot.id == "offHand" then
                item.weaponType = LEGACY_OFFHAND_TYPES[name] or "OffHand"
            end
            item.desc = FormatGearStats(item.stats)
            Data.GEAR_ITEMS[itemId] = item
            table.insert(Data.GEAR_ORDER, itemId)
        end
    end
end
RegisterWorldLoot()

function Data.RegisterClassGear(classId, setInfo)
    local armorType = ARMOR_TYPES[classId] or "cloth"
    local classSets = { classId = classId }
    for _, tier in ipairs({ 0, 1 }) do
        local def = setInfo[tier]
        if not def or type(def.pieces) ~= "table" then
            error("Missing T" .. tier .. " armor set definition for " .. tostring(classId))
        end
        local quality = tier == 0 and 3 or 4
        local multiplier = tier == 0 and 1 or 2.4
        local set = {
            id = classId .. "_T" .. tier,
            tier = tier,
            name = def.name,
            quality = quality,
            bonuses = def.bonuses or DEFAULT_SET_BONUSES[tier],
            items = {},
        }
        set.specBonuses = {}
        for _, focus in ipairs(Data.CLASS_FOCI[classId] or {}) do
            local focusBonuses = {}
            for threshold, share in pairs(SET_BONUS_PARTS[tier]) do
                local stats = {}
                for key, value in pairs(set.bonuses[threshold] or {}) do stats[key] = value end
                for key, value in pairs(focus.bonuses or {}) do
                    local amount = value * share
                    if key == "maxHP" then
                        amount = math.floor(amount + 0.5)
                    elseif key == "armor" then
                        amount = math.floor(amount * 10 + 0.5) / 10
                    end
                    if amount ~= 0 then stats[key] = (stats[key] or 0) + amount end
                end
                focusBonuses[threshold] = stats
            end
            set.specBonuses[focus.id] = focusBonuses
        end
        for _, slot in ipairs(SET_GEAR_SLOTS) do
            local itemName = def.pieces[slot.id]
            if not itemName then
                error("Missing " .. slot.id .. " item in T" .. tier .. " " .. tostring(classId) .. " set")
            end
            local itemId = classId .. "_T" .. tier .. "_" .. string.upper(slot.id)
            local item = {
                id = itemId,
                classId = classId,
                setId = set.id,
                setName = set.name,
                tier = tier,
                slot = slot.id,
                slotLabel = slot.label,
                quality = quality,
                name = itemName,
                icon = "Interface\\Icons\\" .. SLOT_ICONS[armorType][slot.id],
                power = tier == 0 and 40 or 60,
                minLevel = tier == 0 and 8 or 12,
                dropWeight = tier == 0 and 0.55 or 0.18,
                setTier = tier,
                stats = ScaleStats(T0_STATS[slot.id], multiplier),
                setInfo = set,
            }
            item.desc = FormatGearStats(item.stats)
            set.items[slot.id] = item
            Data.GEAR_ITEMS[itemId] = item
            table.insert(Data.GEAR_ORDER, itemId)
        end
        classSets[tier] = set
    end
    Data.CLASS_GEAR[classId] = classSets
end

function Data.GetSetBonuses(classId, tier, focusId)
    local classSets = Data.CLASS_GEAR[classId]
    local set = classSets and classSets[tier]
    if not set then return {} end
    if focusId and set.specBonuses and set.specBonuses[focusId] then
        return set.specBonuses[focusId]
    end
    return set.bonuses or DEFAULT_SET_BONUSES[tier] or {}
end

function Data.GetSetBonusDescription(classId, tier, focusId, equippedCount)
    local classSets = Data.CLASS_GEAR[classId]
    local set = classSets and classSets[tier]
    if not set then return "" end

    local focus = Data.GetClassFocus(classId, focusId)
    local bonuses = Data.GetSetBonuses(classId, tier, focusId)
    local thresholds = {}
    for threshold in pairs(bonuses) do table.insert(thresholds, threshold) end
    table.sort(thresholds)

    local count = equippedCount or 0
    local lines = { set.name .. " (" .. tostring(count) .. "/" .. #SET_GEAR_SLOTS .. ")", "Set Pieces:" }
    for _, slot in ipairs(SET_GEAR_SLOTS) do
        local piece = set.items[slot.id]
        if piece then
            local equipped = false
            if NS.Engine and NS.Engine.run then equipped = NS.Engine.run.gear[slot.id] == piece.id end
            local color = equipped and "|cffffffff" or "|cff808080"
            table.insert(lines, color .. "  " .. piece.name .. "|r")
        end
    end
    table.insert(lines, "")
    if focus then table.insert(lines, "Bonuses for " .. focus.name .. ":") end
    for _, threshold in ipairs(thresholds) do
        local stats = FormatGearStats(bonuses[threshold])
        if stats ~= "" then
            local active = count >= threshold
            local color = active and "|cff1eff00" or "|cff808080"
            table.insert(lines, color .. "(" .. threshold .. ") Set: " .. string.gsub(stats, "\n", ", ") .. "|r")
        end
    end
    return table.concat(lines, "\n")
end

function Data.GetStartingGear(classId)
    -- Gear is discovered during a run; class sets are never equipped for free.
    return {}
end

-- 21 Enemy Archetypes + 10 Classic Area Bosses
Data.ENEMIES = {
    KOBOLD = { id = "KOBOLD", name = "Kobold Vermin", icon = "Interface\\Icons\\INV_Misc_Candle_01", color = { 0.76, 0.62, 0.38 }, hp = 18, speed = 54, damage = 5, xp = 2, size = 20 },
    WOLF = { id = "WOLF", name = "Prowling Wolf", icon = "Interface\\Icons\\Ability_Hunter_Pet_Wolf", color = { 0.65, 0.65, 0.70 }, hp = 15, speed = 84, damage = 6, xp = 2, size = 19, ability = { kind = "charge", name = "Pounce", range = 230, cooldown = 4.8, windup = 0.55, duration = 0.34, speed = 290, damageMult = 1.2, color = { 0.8, 0.8, 0.9 } } },
    DEFIAS = { id = "DEFIAS", name = "Defias Thug", icon = "Interface\\Icons\\Ability_Warrior_Rampage", color = { 0.82, 0.25, 0.25 }, hp = 34, speed = 58, damage = 8, xp = 3, size = 22, ability = { kind = "bolt", name = "Knife Toss", range = 300, cooldown = 5.2, windup = 0.7, radius = 24, damageMult = 1.15, color = { 1.0, 0.3, 0.2 } } },
    MURLOC = { id = "MURLOC", name = "Murloc Tidehunter", icon = "Interface\\Icons\\Ability_Creature_Cursed_02", color = { 0.28, 0.78, 0.72 }, hp = 28, speed = 76, damage = 8, xp = 4, size = 20, ability = { kind = "bolt", name = "Water Bolt", range = 320, cooldown = 5.0, windup = 0.75, radius = 30, damageMult = 1.2, color = { 0.25, 0.8, 1.0 } } },
    GOLEM = { id = "GOLEM", name = "Harvest Golem", icon = "Interface\\Icons\\INV_Misc_Gear_01", color = { 0.68, 0.50, 0.26 }, hp = 85, speed = 42, damage = 12, xp = 7, size = 27, ability = { kind = "slam", name = "Gear Slam", range = 108, cooldown = 6.2, windup = 0.9, radius = 74, damageMult = 1.45, color = { 0.95, 0.65, 0.2 } } },
    QUILBOAR = { id = "QUILBOAR", name = "Razormane Quilboar", icon = "Interface\\Icons\\INV_Misc_Horn_01", color = { 0.72, 0.54, 0.34 }, hp = 50, speed = 64, damage = 10, xp = 5, size = 22 },
    RAPTOR = { id = "RAPTOR", name = "ZG Raptor", icon = "Interface\\Icons\\Ability_Mount_Raptor", color = { 0.32, 0.78, 0.42 }, hp = 54, speed = 92, damage = 11, xp = 6, size = 21, ability = { kind = "charge", name = "Raptor Pounce", range = 245, cooldown = 4.5, windup = 0.55, duration = 0.36, speed = 310, damageMult = 1.25, color = { 0.45, 1.0, 0.45 } } },
    SKELETON = { id = "SKELETON", name = "Skeletal Warrior", icon = "Interface\\Icons\\INV_Misc_Bone_Skull_01", color = { 0.85, 0.85, 0.80 }, hp = 68, speed = 65, damage = 12, xp = 6, size = 22 },
    GHOUL = { id = "GHOUL", name = "Plague Ghoul", icon = "Interface\\Icons\\Spell_Shadow_RaiseDead", color = { 0.45, 0.72, 0.35 }, hp = 84, speed = 72, damage = 13, xp = 7, size = 23 },
    SCARLET = { id = "SCARLET", name = "Scarlet Crusader", icon = "Interface\\Icons\\INV_Helmet_03", color = { 0.90, 0.22, 0.22 }, hp = 95, speed = 66, damage = 14, xp = 8, size = 24, ability = { kind = "bolt", name = "Holy Bolt", range = 330, cooldown = 5.0, windup = 0.8, radius = 28, damageMult = 1.25, color = { 1.0, 0.86, 0.35 } } },
    TROLL_MOB = { id = "TROLL_MOB", name = "Gurubashi Berserker", icon = "Interface\\Icons\\INV_Axe_06", color = { 0.30, 0.78, 0.65 }, hp = 118, speed = 78, damage = 15, xp = 10, size = 25, ability = { kind = "charge", name = "Berserker Rush", range = 250, cooldown = 4.8, windup = 0.6, duration = 0.4, speed = 300, damageMult = 1.25, color = { 0.3, 1.0, 0.75 } } },
    ORC = { id = "ORC", name = "Blackrock Orc", icon = "Interface\\Icons\\INV_Axe_09", color = { 0.45, 0.62, 0.28 }, hp = 135, speed = 66, damage = 16, xp = 11, size = 25, ability = { kind = "slam", name = "Axe Slam", range = 112, cooldown = 6.0, windup = 0.85, radius = 78, damageMult = 1.4, color = { 0.8, 0.45, 0.2 } } },
    DWARF_DARK = { id = "DWARF_DARK", name = "Dark Iron Dwarf", icon = "Interface\\Icons\\INV_Hammer_04", color = { 0.55, 0.45, 0.58 }, hp = 150, speed = 58, damage = 17, xp = 12, size = 24 },
    WHELP = { id = "WHELP", name = "Onyxian Whelp", icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01", color = { 0.65, 0.22, 0.20 }, hp = 110, speed = 96, damage = 16, xp = 11, size = 21, ability = { kind = "bolt", name = "Fire Breath", range = 250, cooldown = 4.7, windup = 0.65, radius = 35, damageMult = 1.25, color = { 1.0, 0.35, 0.12 } } },
    DRAGONKIN = { id = "DRAGONKIN", name = "Black Dragonspawn", icon = "Interface\\Icons\\INV_Misc_MonsterScales_07", color = { 0.45, 0.25, 0.25 }, hp = 210, speed = 68, damage = 20, xp = 15, size = 27, ability = { kind = "bolt", name = "Shadowflame", range = 300, cooldown = 5.2, windup = 0.8, radius = 38, damageMult = 1.3, color = { 0.8, 0.18, 0.2 } } },
    COREHOUND = { id = "COREHOUND", name = "Core Hound", icon = "Interface\\Icons\\Ability_Hunter_Pet_CoreHound", color = { 0.95, 0.38, 0.12 }, hp = 225, speed = 84, damage = 21, xp = 16, size = 26, ability = { kind = "charge", name = "Lava Charge", range = 270, cooldown = 4.7, windup = 0.6, duration = 0.4, speed = 320, damageMult = 1.3, color = { 1.0, 0.35, 0.1 } } },
    MOLTEN_GIANT = { id = "MOLTEN_GIANT", name = "Molten Giant", icon = "Interface\\Icons\\Spell_Fire_Elemental_Totem", color = { 1.0, 0.45, 0.10 }, hp = 360, speed = 44, damage = 25, xp = 22, size = 31, ability = { kind = "slam", name = "Molten Stomp", range = 125, cooldown = 6.2, windup = 1.0, radius = 88, damageMult = 1.5, color = { 1.0, 0.42, 0.08 } } },
    QIRAJI = { id = "QIRAJI", name = "Qiraji Swarmer", icon = "Interface\\Icons\\INV_Misc_AhnQirajTrinket_01", color = { 0.85, 0.68, 0.22 }, hp = 240, speed = 94, damage = 22, xp = 18, size = 23, ability = { kind = "charge", name = "Skittering Charge", range = 260, cooldown = 4.5, windup = 0.5, duration = 0.36, speed = 330, damageMult = 1.3, color = { 0.95, 0.75, 0.25 } } },
    ANUBISATH = { id = "ANUBISATH", name = "Anubisath Sentinel", icon = "Interface\\Icons\\INV_Misc_AhnQirajTrinket_05", color = { 0.65, 0.55, 0.35 }, hp = 440, speed = 52, damage = 28, xp = 26, size = 32, ability = { kind = "slam", name = "Sandquake", range = 140, cooldown = 6.0, windup = 1.0, radius = 96, damageMult = 1.5, color = { 0.9, 0.72, 0.3 } } },
    ABOMINATION = { id = "ABOMINATION", name = "Naxxramas Abomination", icon = "Interface\\Icons\\Ability_Creature_Disease_02", color = { 0.45, 0.68, 0.42 }, hp = 520, speed = 50, damage = 30, xp = 30, size = 32, ability = { kind = "slam", name = "Meat Hook Smash", range = 130, cooldown = 6.0, windup = 0.95, radius = 92, damageMult = 1.45, color = { 0.55, 0.85, 0.35 } } },
    DEATHKNIGHT = { id = "DEATHKNIGHT", name = "Death Knight", icon = "Interface\\Icons\\Spell_DeathKnight_ClassIcon", color = { 0.52, 0.68, 0.95 }, hp = 380, speed = 82, damage = 27, xp = 26, size = 27, ability = { kind = "bolt", name = "Death Coil", range = 310, cooldown = 5.2, windup = 0.8, radius = 34, damageMult = 1.35, color = { 0.35, 0.65, 1.0 } } },

    HOGGER = { id = "HOGGER", name = "Hogger", icon = "Interface\\Icons\\INV_Misc_MonsterClaw_04", color = { 1.0, 0.55, 0.15 }, hp = 680, speed = 72, damage = 16, xp = 60, size = 36, isBoss = true, gold = 25, taunt = "Grrrr... Hogger crush tiny adventurer!", ability = { kind = "charge", name = "Hogger's Charge", range = 300, cooldown = 4.5, windup = 0.7, duration = 0.48, speed = 360, damageMult = 1.5, color = { 1.0, 0.55, 0.15 } } },
    VANCLEEF = { id = "VANCLEEF", name = "Edwin VanCleef", icon = "Interface\\Icons\\Ability_Rogue_Ambush", color = { 0.92, 0.18, 0.22 }, hp = 1550, speed = 86, damage = 22, xp = 100, size = 36, isBoss = true, gold = 45, taunt = "Lapdogs, all of you!", ability = { kind = "charge", name = "Blade Rush", range = 320, cooldown = 4.6, windup = 0.65, duration = 0.42, speed = 380, damageMult = 1.45, color = { 1.0, 0.18, 0.18 } } },
    DRAKKISATH = { id = "DRAKKISATH", name = "General Drakkisath", icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01", color = { 0.95, 0.35, 0.15 }, hp = 2800, speed = 76, damage = 26, xp = 140, size = 40, isBoss = true, gold = 65, taunt = "Your pathetic forces cannot breach Upper Blackrock!", ability = { kind = "bolt", name = "Shadowflame Bolt", range = 360, cooldown = 4.6, windup = 0.85, radius = 44, damageMult = 1.55, color = { 1.0, 0.28, 0.12 } } },
    ONYXIA = { id = "ONYXIA", name = "Onyxia", icon = "Interface\\Icons\\INV_Misc_Head_Dragon_Black", color = { 0.72, 0.22, 0.85 }, hp = 4200, speed = 84, damage = 30, xp = 190, size = 44, isBoss = true, gold = 90, taunt = "More dots! Wait—DEEP BREATH INCOMING!", ability = { kind = "bolt", name = "Deep Breath", range = 390, cooldown = 5.2, windup = 1.05, radius = 64, damageMult = 1.55, color = { 1.0, 0.25, 0.1 } } },
    RAGNAROS = { id = "RAGNAROS", name = "Ragnaros the Firelord", icon = "Interface\\Icons\\INV_Hammer_Unique_Sulfuras", color = { 1.0, 0.32, 0.05 }, hp = 6400, speed = 70, damage = 34, xp = 250, size = 46, isBoss = true, gold = 130, taunt = "BY FIRE BE PURGED!", ability = { kind = "slam", name = "Wrath of Ragnaros", range = 175, cooldown = 5.2, windup = 1.0, radius = 125, damageMult = 1.6, color = { 1.0, 0.32, 0.05 } } },
    KELTHUZAD = { id = "KELTHUZAD", name = "Kel'Thuzad", icon = "Interface\\Icons\\Spell_Frost_ColdHearted", color = { 0.35, 0.82, 1.0 }, hp = 9500, speed = 78, damage = 38, xp = 350, size = 46, isBoss = true, isFinalBoss = true, gold = 200, taunt = "Minions, servants, soldiers of the cold dark!", ability = { kind = "bolt", name = "Frost Blast", range = 390, cooldown = 4.8, windup = 0.9, radius = 58, damageMult = 1.6, color = { 0.3, 0.85, 1.0 } } },
    GAZZUZ = { id = "GAZZUZ", name = "Gazz'uz", icon = "Interface\\Icons\\Spell_Shadow_ShadowBolt", color = { 0.62, 0.32, 0.88 }, hp = 760, speed = 68, damage = 17, xp = 68, size = 36, isBoss = true, gold = 28, taunt = "The Burning Blade will claim Durotar!", ability = { kind = "bolt", name = "Shadow Bolt", range = 340, cooldown = 4.8, windup = 0.9, radius = 38, damageMult = 1.45, color = { 0.62, 0.32, 0.88 } } },
    KROMZAR = { id = "KROMZAR", name = "Warlord Krom'zar", icon = "Interface\\Icons\\INV_Misc_Horn_01", color = { 0.82, 0.55, 0.24 }, hp = 1450, speed = 78, damage = 20, xp = 90, size = 36, isBoss = true, gold = 38, taunt = "The Barrens belongs to the centaur!", ability = { kind = "charge", name = "Centaur Charge", range = 300, cooldown = 4.8, windup = 0.65, duration = 0.42, speed = 340, damageMult = 1.35, color = { 0.9, 0.62, 0.3 } } },
    MORLADIM = { id = "MORLADIM", name = "Mor'Ladim", icon = "Interface\\Icons\\INV_Sword_04", color = { 0.72, 0.78, 0.78 }, hp = 2450, speed = 72, damage = 23, xp = 120, size = 38, isBoss = true, gold = 48, taunt = "You shall not pass!", ability = { kind = "slam", name = "Grave Cleave", range = 140, cooldown = 5.4, windup = 0.85, radius = 92, damageMult = 1.4, color = { 0.75, 0.85, 0.9 } } },
    KING_BANGLASH = { id = "KING_BANGLASH", name = "King Bangalash", icon = "Interface\\Icons\\Ability_Hunter_Pet_Cat", color = { 0.88, 0.82, 0.58 }, hp = 2850, speed = 98, damage = 24, xp = 150, size = 38, isBoss = true, gold = 55, taunt = "King Bangalash leaps from the undergrowth!", ability = { kind = "charge", name = "Predator's Pounce", range = 320, cooldown = 4.6, windup = 0.55, duration = 0.38, speed = 380, damageMult = 1.4, color = { 0.95, 0.86, 0.6 } } },
    CTHUN = { id = "CTHUN", name = "C'Thun", icon = "Interface\\Icons\\INV_Misc_AhnQirajTrinket_04", color = { 0.55, 0.35, 0.88 }, hp = 7600, speed = 55, damage = 32, xp = 260, size = 46, isBoss = true, gold = 150, taunt = "Your heart will explode!", ability = { kind = "bolt", name = "Eye Beam", range = 390, cooldown = 4.8, windup = 0.9, radius = 56, damageMult = 1.55, color = { 0.8, 0.3, 1.0 } } },
    STREAMER_XARYU = { id = "STREAMER_XARYU", name = "Xaryu", faction = "Alliance", className = "Mage", icon = "Interface\\Icons\\Spell_Frost_FrostBolt02", color = { 0.35, 0.72, 1.0 }, hp = 480, speed = 66, damage = 12, xp = 35, size = 30, isStreamerHunter = true, honorReward = 10, gold = 18, taunt = "Ice Block won't save you this time!", ability = { kind = "bolt", name = "Frost Nova", range = 285, cooldown = 4.2, windup = 0.75, radius = 54, damageMult = 1.2, color = { 0.35, 0.72, 1.0 } } },
    STREAMER_PIKABOO = { id = "STREAMER_PIKABOO", name = "Pikabooirl", faction = "Alliance", className = "Rogue", icon = "Interface\\Icons\\Ability_BackStab", color = { 0.85, 0.85, 0.28 }, hp = 430, speed = 94, damage = 15, xp = 35, size = 29, isStreamerHunter = true, honorReward = 10, gold = 18, taunt = "Caught you without a trinket!", ability = { kind = "charge", name = "Shadowstep", range = 300, cooldown = 4.5, windup = 0.45, duration = 0.34, speed = 420, damageMult = 1.25, color = { 0.58, 0.42, 0.9 } } },
    STREAMER_SODAPOPPIN = { id = "STREAMER_SODAPOPPIN", name = "Sodapoppin", faction = "Alliance", className = "Druid", icon = "Interface\\Icons\\Spell_Nature_Regeneration", color = { 0.95, 0.58, 0.25 }, hp = 540, speed = 78, damage = 13, xp = 35, size = 31, isStreamerHunter = true, honorReward = 10, gold = 18, taunt = "The bear has entered the arena!", ability = { kind = "slam", name = "Feral Frenzy", range = 145, cooldown = 4.8, windup = 0.8, radius = 82, damageMult = 1.25, color = { 0.95, 0.58, 0.25 } } },
    STREAMER_SAVIX = { id = "STREAMER_SAVIX", name = "Savix", faction = "Horde", className = "Paladin", icon = "Interface\\Icons\\Spell_Holy_HolyBolt", color = { 1.0, 0.85, 0.38 }, hp = 520, speed = 70, damage = 14, xp = 35, size = 31, isStreamerHunter = true, honorReward = 10, gold = 18, taunt = "The Light will judge you!", ability = { kind = "charge", name = "Avenger's Charge", range = 275, cooldown = 4.8, windup = 0.65, duration = 0.38, speed = 360, damageMult = 1.25, color = { 1.0, 0.85, 0.38 } } },
    STREAMER_ESFAND = { id = "STREAMER_ESFAND", name = "Esfand", faction = "Alliance", className = "Paladin", icon = "Interface\\Icons\\Spell_Holy_HolyBolt", color = { 1.0, 0.82, 0.30 }, hp = 560, speed = 68, damage = 15, xp = 38, size = 31, isStreamerHunter = true, honorReward = 10, gold = 18, ability = { kind = "slam", name = "Reckoning", range = 155, cooldown = 4.8, windup = 0.8, radius = 84, damageMult = 1.3, color = { 1.0, 0.82, 0.30 } } },
    STREAMER_SNUPY = { id = "STREAMER_SNUPY", name = "Snupy", faction = "Alliance", className = "Druid", icon = "Interface\\Icons\\Ability_Druid_CatForm", color = { 0.80, 0.55, 0.28 }, hp = 520, speed = 88, damage = 14, xp = 38, size = 31, isStreamerHunter = true, honorReward = 10, gold = 18, ability = { kind = "charge", name = "Feral Charge", range = 290, cooldown = 4.6, windup = 0.5, duration = 0.35, speed = 390, damageMult = 1.25, color = { 0.80, 0.55, 0.28 } } },
    STREAMER_VENRUKI = { id = "STREAMER_VENRUKI", name = "Venruki", faction = "Alliance", className = "Mage", icon = "Interface\\Icons\\Spell_Frost_FrostBolt02", color = { 0.34, 0.72, 1.0 }, hp = 500, speed = 70, damage = 14, xp = 38, size = 30, isStreamerHunter = true, honorReward = 10, gold = 18, ability = { kind = "bolt", name = "Frostbolt", range = 300, cooldown = 4.1, windup = 0.7, radius = 48, damageMult = 1.25, color = { 0.34, 0.72, 1.0 } } },
    STREAMER_PAYO = { id = "STREAMER_PAYO", name = "Payo", faction = "Horde", className = "Rogue", icon = "Interface\\Icons\\Ability_BackStab", color = { 0.86, 0.84, 0.28 }, hp = 460, speed = 96, damage = 15, xp = 38, size = 29, isStreamerHunter = true, honorReward = 10, gold = 18, ability = { kind = "charge", name = "Shadowstep", range = 300, cooldown = 4.4, windup = 0.45, duration = 0.34, speed = 420, damageMult = 1.25, color = { 0.58, 0.42, 0.9 } } },
    STREAMER_SNUTZ = { id = "STREAMER_SNUTZ", name = "Snutz", faction = "Horde", className = "Warlock", icon = "Interface\\Icons\\Spell_Shadow_ShadowBolt", color = { 0.70, 0.42, 0.92 }, hp = 540, speed = 66, damage = 15, xp = 38, size = 31, isStreamerHunter = true, honorReward = 10, gold = 18, ability = { kind = "bolt", name = "Shadow Bolt", range = 290, cooldown = 4.2, windup = 0.75, radius = 52, damageMult = 1.3, color = { 0.70, 0.42, 0.92 } } },
}

Data.STREAMER_HUNTERS = { "STREAMER_XARYU", "STREAMER_PIKABOO", "STREAMER_SODAPOPPIN", "STREAMER_SAVIX", "STREAMER_ESFAND", "STREAMER_SNUPY", "STREAMER_VENRUKI", "STREAMER_PAYO", "STREAMER_SNUTZ" }

Data.ZONES = {
    {
        name = "Starting Zone", factionNames = { Alliance = "Elwynn Forest", Horde = "Durotar" },
        bossId = "HOGGER", bossByFaction = { Horde = "GAZZUZ" }, duration = Data.ZONE_LEVEL_DURATION,
        backgroundMapIDs = { Alliance = 1429, Horde = 1411 },
        bg = { 0.08, 0.13, 0.08 }, spawnRate = 0.85,
        pool = { "KOBOLD", "KOBOLD", "WOLF", "DEFIAS" },
        poolByFaction = { Horde = { "QUILBOAR", "RAPTOR", "ORC", "WOLF" } },
    },
    {
        name = "The Deadmines", bossId = "VANCLEEF", duration = Data.ZONE_LEVEL_DURATION,
        instanceMapIDs = { 291 }, fallbackMapID = 1436,
        bg = { 0.14, 0.11, 0.07 }, spawnRate = 0.68,
        pool = { "MURLOC", "MURLOC", "DEFIAS", "GOLEM" },
    },
    {
        name = "The Barrens", bossId = "KROMZAR", duration = Data.ZONE_LEVEL_DURATION,
        backgroundMapID = 1413, bg = { 0.16, 0.12, 0.06 }, spawnRate = 0.58,
        pool = { "QUILBOAR", "WOLF", "RAPTOR", "MURLOC" },
    },
    {
        name = "Duskwood", bossId = "MORLADIM", duration = Data.ZONE_LEVEL_DURATION,
        backgroundMapID = 1431, bg = { 0.07, 0.08, 0.12 }, spawnRate = 0.50,
        pool = { "SKELETON", "GHOUL", "SCARLET" },
    },
    {
        name = "Stranglethorn Vale", bossId = "KING_BANGLASH", duration = Data.ZONE_LEVEL_DURATION,
        backgroundMapID = 1434, bg = { 0.06, 0.13, 0.09 }, spawnRate = 0.44,
        pool = { "RAPTOR", "TROLL_MOB", "SCARLET" },
    },
    {
        name = "Upper Blackrock Spire", bossId = "DRAKKISATH", duration = Data.ZONE_LEVEL_DURATION,
        instanceMapIDs = { 250 }, fallbackMapID = 1428,
        bg = { 0.14, 0.08, 0.07 }, spawnRate = 0.38,
        pool = { "ORC", "DWARF_DARK", "GOLEM" },
    },
    {
        name = "Onyxia's Lair", bossId = "ONYXIA", duration = Data.ZONE_LEVEL_DURATION,
        instanceMapIDs = { 248 }, fallbackMapID = 1445, bg = { 0.12, 0.07, 0.11 }, spawnRate = 0.35,
        pool = { "WHELP", "WHELP", "DRAGONKIN", "ORC" },
    },
    {
        name = "Molten Core", bossId = "RAGNAROS", duration = Data.ZONE_LEVEL_DURATION,
        instanceMapIDs = { 232 }, fallbackMapID = 1428,
        bg = { 0.18, 0.06, 0.04 }, spawnRate = 0.31,
        pool = { "COREHOUND", "MOLTEN_GIANT", "DRAGONKIN" },
    },
    {
        name = "Temple of Ahn'Qiraj", bossId = "CTHUN", duration = Data.ZONE_LEVEL_DURATION,
        instanceMapIDs = { 319 }, fallbackMapID = 1451, bg = { 0.15, 0.13, 0.07 }, spawnRate = 0.28,
        pool = { "QIRAJI", "QIRAJI", "ANUBISATH" },
    },
    {
        name = "Naxxramas", bossId = "KELTHUZAD", duration = Data.ZONE_LEVEL_DURATION,
        instanceMapIDs = { 162 }, fallbackMapID = 1423, bg = { 0.06, 0.09, 0.15 }, spawnRate = 0.24,
        pool = { "ABOMINATION", "DEATHKNIGHT", "SKELETON" },
    },
}

Data.TALENTS = {
    { id = "vitality",  name = "Hearty Stew",            icon = "Interface\\Icons\\INV_Misc_Food_15",         maxRank = 5, baseCost = 25, stepCost = 20, desc = "+12 Max HP per rank." },
    { id = "might",     name = "Sharpened Blade",        icon = "Interface\\Icons\\INV_Sword_04",             maxRank = 5, baseCost = 35, stepCost = 30, desc = "+6% All Damage per rank." },
    { id = "swiftness", name = "Minor Speed Enchant",    icon = "Interface\\Icons\\INV_Boots_05",             maxRank = 5, baseCost = 30, stepCost = 25, desc = "+5% Move Speed per rank." },
    { id = "wisdom",    name = "Rested XP",              icon = "Interface\\Icons\\INV_Misc_Book_09",         maxRank = 5, baseCost = 35, stepCost = 30, desc = "+10% XP Gain per rank." },
    { id = "greed",     name = "Goblin Greed",           icon = "Interface\\Icons\\INV_Misc_Coin_01",         maxRank = 5, baseCost = 30, stepCost = 25, desc = "+15% Gold Gain per rank." },
    { id = "revival",   name = "Ankh of Reincarnation",  icon = "Interface\\Icons\\INV_Jewelry_Talisman_06", maxRank = 1, baseCost = 180, stepCost = 0, desc = "Revive once per run with 50% HP & shockwave." },
}

function Data.GetTalentCost(talent, currentRank)
    if currentRank >= talent.maxRank then return nil end
    return talent.baseCost + currentRank * talent.stepCost
end
