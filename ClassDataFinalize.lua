local _, NS = ...
local Data = NS.Data

-- Class spell modules register concrete WoW Forever abilities before this file.
Data.FinalizeClassData()

local BACKGROUNDS = {
    WARRIOR = { ARMS = "WarriorArms", FURY = "WarriorFury", PROTECTION = "WarriorProtection" },
    MAGE = { ARCANE = "MageArcane", FIRE = "MageFire", FROST = "MageFrost" },
    HUNTER = { BEAST_MASTERY = "HunterBeastMastery", MARKSMANSHIP = "HunterMarksmanship", SURVIVAL = "HunterSurvival" },
    PALADIN = { HOLY = "PaladinHoly", PROTECTION = "PaladinProtection", RETRIBUTION = "PaladinRetribution" },
    ROGUE = { ASSASSINATION = "RogueAssassination", COMBAT = "RogueCombat", SUBTLETY = "RogueSubtlety" },
    PRIEST = { DISCIPLINE = "PriestDiscipline", HOLY = "PriestHoly", SHADOW = "PriestShadow" },
    WARLOCK = { AFFLICTION = "WarlockAffliction", DEMONOLOGY = "WarlockDemonology", DESTRUCTION = "WarlockDestruction" },
    SHAMAN = { ELEMENTAL = "ShamanElementalCombat", ENHANCEMENT = "ShamanEnhancement", RESTORATION = "ShamanRestoration" },
    DRUID = { BALANCE = "DruidBalance", FERAL = "DruidFeralCombat", RESTORATION = "DruidRestoration" },
}

for _, classId in ipairs(Data.CLASS_ORDER) do
    local class = Data.CLASSES[classId]
    for spellId, fields in pairs(class.spellAdjustments or {}) do
        local spell = assert(Data.WEAPONS[spellId], "Unknown spell " .. spellId)
        for key, value in pairs(fields) do spell[key] = value end
    end

    for _, branch in ipairs(Data.CLASS_TALENTS[classId] or {}) do
        local focus = Data.GetClassFocus(classId, branch.id)
        if not focus then error("Missing specialization profile for " .. classId .. ":" .. tostring(branch.id)) end
        branch.background = branch.background or (BACKGROUNDS[classId] or {})[branch.id] or focus.background
        branch.featureSpells = branch.featureSpells or focus.capstoneSpells or {}
        branch.featureSpell = branch.featureSpell or branch.featureSpells[1]

        -- Put every advertised specialization capstone on its terminal talent
        -- so it is only added to a run after that talent is purchased.
        local targetNode
        local capstone = focus.capstoneTalent and focus.capstoneTalent.name
        local normalizedCapstone = capstone and capstone:lower():gsub("[^%w]", "")
        for _, node in ipairs(branch.nodes or {}) do
            local normalizedName = (node.name or ""):lower():gsub("[^%w]", "")
            if normalizedCapstone and (normalizedName == normalizedCapstone
                or normalizedName:find(normalizedCapstone, 1, true)
                or normalizedCapstone:find(normalizedName, 1, true)) then
                targetNode = node
                break
            end
            if not targetNode or (node.row or 1) > (targetNode.row or 1) then
                targetNode = node
            end
        end
        if #branch.featureSpells > 0 and not targetNode then
            error("Missing terminal talent for " .. classId .. ":" .. tostring(branch.id))
        end
        if targetNode then
            targetNode.spellUnlocks = targetNode.spellUnlocks or {}
            for _, spellId in ipairs(branch.featureSpells) do
                if not Data.WEAPONS[spellId] then
                    error("Unknown capstone spell " .. tostring(spellId) .. " for " .. classId .. ":" .. tostring(branch.id))
                end
                local alreadyLinked = false
                for _, linkedId in ipairs(targetNode.spellUnlocks) do
                    if linkedId == spellId then alreadyLinked = true; break end
                end
                if not alreadyLinked then table.insert(targetNode.spellUnlocks, spellId) end
            end
        end
    end
end
