local ADDON_NAME, NS = ...
local Data = NS.Data

local Trees = {}
NS.Trees = Trees

Trees.MAX_RANK = 5
Trees.MAX_CLASS_POINTS = 51
Trees.POINTS_PER_TIER = 5
Trees.RESET_COST = 0

local FX = {
    strength = { "+%g Strength", false },
    agility = { "+%g Agility", false },
    stamina = { "+%g Stamina", false },
    intellect = { "+%g Intellect", false },
    spirit = { "+%g Spirit", false },
    damage = { "+%.1f%% Damage", true },
    crit = { "+%.1f%% Crit Chance", true },
    area = { "+%.1f%% Area Size", true },
    cooldown = { "-%.1f%% Cooldowns", true },
    moveSpeed = { "+%.1f%% Move Speed", true },
    pickup = { "+%.1f%% Pickup Range", true },
    xp = { "+%.1f%% XP", true },
    gold = { "+%.1f%% Gold", true },
    luck = { "+%.1f%% Luck", true },
    damageReduction = { "+%.1f%% Damage Reduction", true },
    maxHP = { "+%.0f Max HP", false },
    armor = { "+%.1f Armor", false },
    regen = { "+%.2f HP/s Regen", false },
    healing = { "+%.1f%% Healing", true },
    resourceMax = { "+%.0f Maximum Resource", false },
    resourceRegen = { "+%.1f Resource Regen/s", false },
    revives = { "+%.1f Revives", false },
    spellRange = { "+%.1f%% Balance spell range", true },
}

local KEY_ICONS = {
    strength = "Interface\\Icons\\INV_Sword_04",
    agility = "Interface\\Icons\\Ability_Rogue_Ambush",
    stamina = "Interface\\Icons\\Spell_Holy_WordFortitude",
    intellect = "Interface\\Icons\\Spell_Holy_MagicalSentry",
    spirit = "Interface\\Icons\\Spell_Holy_Heal",
    damage = "Interface\\Icons\\Ability_Warrior_Cleave",
    crit = "Interface\\Icons\\Ability_Rogue_Eviscerate",
    area = "Interface\\Icons\\Spell_Holy_HolyNova",
    cooldown = "Interface\\Icons\\INV_Misc_Gear_01",
    moveSpeed = "Interface\\Icons\\INV_Boots_05",
    pickup = "Interface\\Icons\\INV_Misc_Gear_01",
    xp = "Interface\\Icons\\INV_Misc_Book_09",
    gold = "Interface\\Icons\\INV_Misc_Coin_01",
    luck = "Interface\\Icons\\INV_Misc_Dice_01",
    damageReduction = "Interface\\Icons\\Spell_Holy_DevotionAura",
    maxHP = "Interface\\Icons\\Spell_Holy_WordFortitude",
    armor = "Interface\\Icons\\INV_Chest_Plate06",
    regen = "Interface\\Icons\\Spell_Nature_Regeneration",
    healing = "Interface\\Icons\\Spell_Holy_FlashHeal",
    resourceMax = "Interface\\Icons\\INV_Misc_Gem_02",
    resourceRegen = "Interface\\Icons\\Spell_Holy_MagicalSentry",
    revives = "Interface\\Icons\\INV_Jewelry_Talisman_06",
}

local function NodeKey(classId, branchId, nodeId)
    return classId .. ":" .. branchId .. ":" .. nodeId
end

local function EffectText(key, value)
    local format = FX[key]
    if not format then return "" end
    return string.format(format[1], format[2] and value * 100 or value)
end
Trees.EffectText = EffectText

function Trees:GetBranch(classId, branchId)
    for _, branch in ipairs(Data.CLASS_TALENTS[classId] or {}) do
        if branch.id == branchId then return branch end
    end
end

function Trees:Nodes(classId)
    self.cache = self.cache or {}
    if self.cache[classId] then return self.cache[classId] end

    local list = {}
    for branchIndex, branch in ipairs(Data.CLASS_TALENTS[classId] or {}) do
        for _, node in ipairs(branch.nodes or {}) do
            local prerequisites = node.requiresAny
            if not prerequisites and node.requires then
                prerequisites = {}
                for _, requirement in ipairs(node.requires) do
                    prerequisites[#prerequisites + 1] = requirement.id
                end
            end
            table.insert(list, {
                id = NodeKey(classId, branch.id, node.id),
                localId = node.id,
                branchId = branch.id,
                branchIndex = branchIndex,
                branch = branch.name,
                key = node.key,
                value = node.value,
                name = node.name,
                icon = node.icon or KEY_ICONS[node.key],
                row = node.row or 1,
                column = node.column or 2,
                requiresAny = prerequisites,
                requires = node.requires,
                minPoints = node.minPoints,
                maxRank = node.maxRank or self.MAX_RANK,
                spellFeature = node.spellFeature,
                spellBonus = node.spellBonus,
                spellModifiers = node.spellModifiers,
                featureSpell = branch.featureSpell,
                featureSpells = node.featureSpells or branch.featureSpells,
                spellUnlocks = node.spellUnlocks,
                desc = node.desc,
                milestone = node.milestone,
            })
        end
    end
    self.cache[classId] = list
    return list
end

function Trees:GetRank(classId, nodeId)
    local all = NS.DB and NS.DB.classTrees
    return tonumber(all and all[classId] and all[classId][nodeId]) or 0
end

function Trees:GetPoints(classId)
    local points = NS.DB and NS.DB.classTalentPoints
    return tonumber(points and points[classId]) or 0
end

function Trees:GetBranchSpent(classId, branchId)
    local total = 0
    for _, node in ipairs(self:Nodes(classId)) do
        if node.branchId == branchId then
            total = total + self:GetRank(classId, node.id)
        end
    end
    return total
end

function Trees:GetSpentPoints(classId)
    local total = 0
    for _, node in ipairs(self:Nodes(classId)) do
        total = total + self:GetRank(classId, node.id)
    end
    return total
end

function Trees:GetOwnedPoints(classId)
    return self:GetPoints(classId) + self:GetSpentPoints(classId)
end

function Trees:GetFocusId(classId)
    local bestId, bestPoints, tied = nil, 0, false
    for _, branch in ipairs(Data.CLASS_TALENTS[classId] or {}) do
        local spent = self:GetBranchSpent(classId, branch.id)
        if spent > bestPoints then
            bestId, bestPoints, tied = branch.id, spent, false
        elseif spent > 0 and spent == bestPoints then
            tied = true
        end
    end
    if bestPoints > 0 and not tied then return bestId end
end

function Trees:GetFocusName(classId)
    local focusId = self:GetFocusId(classId)
    local focus = focusId and Data.GetClassFocus(classId, focusId)
    if focus then return focus.name end
    if self:GetSpentPoints(classId) > 0 then return "Tied Focus" end
    return "No Focus Yet"
end

function Trees:Bonus(classId, key)
    if not classId or not NS.DB then return 0 end
    local total = 0
    for _, node in ipairs(self:Nodes(classId)) do
        if node.key == key and not node.spellBonus then
            total = total + node.value * self:GetRank(classId, node.id)
        end
    end
    return total
end

function Trees:SpellBonus(classId, spellId, key)
    if not classId or not spellId or not key or not NS.DB then return 0 end
    local total = 0
    for _, node in ipairs(self:Nodes(classId)) do
        local modifier = node.spellBonus
        if modifier and modifier.spellId == spellId and modifier.key == key then
            total = total + modifier.value * self:GetRank(classId, node.id)
        end
    end
    return total
end

function Trees:SpellRangeBonus(classId, spellId)
    if not classId or not spellId or not NS.DB then return 0 end
    local total = 0
    for _, node in ipairs(self:Nodes(classId)) do
        if node.key == "spellRange" then
            for _, modifiedSpell in ipairs(node.spellModifiers or {}) do
                if modifiedSpell == spellId then
                    total = total + node.value * self:GetRank(classId, node.id)
                    break
                end
            end
        end
    end
    return total
end

local function RankByLocalId(self, classId, branchId, localId)
    return self:GetRank(classId, NodeKey(classId, branchId, localId))
end

function Trees:CanBuy(classId, node)
    if not NS.DB or not node then return false, "Talent data is unavailable." end
    local belongsToClass = false
    for _, classNode in ipairs(self:Nodes(classId)) do
        if classNode.id == node.id then
            belongsToClass = true
            break
        end
    end
    if not belongsToClass then return false, "This talent belongs to a different class tree." end
    if self:GetPoints(classId) < 1 then return false, "You need an unspent Talent Point." end
    if self:GetSpentPoints(classId) >= self.MAX_CLASS_POINTS then return false, "This class has spent its 51-point talent limit." end

    local rank = self:GetRank(classId, node.id)
    if rank >= node.maxRank then return false, "This talent is already at max rank." end

    local spentInBranch = self:GetBranchSpent(classId, node.branchId)
    local requiredPoints = node.minPoints or ((node.row - 1) * self.POINTS_PER_TIER)
    if spentInBranch < requiredPoints then
        return false, string.format("Tier %d requires %d points spent in %s.", node.row, requiredPoints, node.branch)
    end

    if node.requiresAny and #node.requiresAny > 0 then
        local hasPrerequisite = false
        for _, requiredId in ipairs(node.requiresAny) do
            if RankByLocalId(self, classId, node.branchId, requiredId) > 0 then
                hasPrerequisite = true
                break
            end
        end
        if not hasPrerequisite then return false, "Learn one of the connected talents first." end
    end

    for _, prerequisite in ipairs(node.requires or {}) do
        local requiredRank = RankByLocalId(self, classId, node.branchId, prerequisite.id)
        if requiredRank < (prerequisite.rank or 1) then
            return false, "Learn the required connected talent first."
        end
    end

    return true
end

function Trees:Buy(classId, node)
    local canBuy = self:CanBuy(classId, node)
    if not canBuy then return false end

    local rank = self:GetRank(classId, node.id)
    NS.DB.classTalentPoints = NS.DB.classTalentPoints or {}
    NS.DB.classTalentPoints[classId] = self:GetPoints(classId) - 1
    NS.DB.classTrees = NS.DB.classTrees or {}
    NS.DB.classTrees[classId] = NS.DB.classTrees[classId] or {}
    NS.DB.classTrees[classId][node.id] = rank + 1
    NS.Engine.PlaySFX("LOOTWINDOWCOINSOUND")
    self:Refresh()
    if NS.UI then
        NS.UI:RefreshArmory()
        if NS.UI.RefreshLoadoutSelection then NS.UI:RefreshLoadoutSelection() end
    end
    return true
end

function Trees:Reset(classId)
    if not NS.DB or not classId then return false end
    local spent = self:GetSpentPoints(classId)
    if spent == 0 or (NS.DB.gold or 0) < self.RESET_COST then return false end

    NS.DB.gold = NS.DB.gold - self.RESET_COST
    NS.DB.classTalentPoints = NS.DB.classTalentPoints or {}
    NS.DB.classTalentPoints[classId] = self:GetPoints(classId) + spent
    NS.DB.classTrees = NS.DB.classTrees or {}
    NS.DB.classTrees[classId] = {}
    NS.Engine.PlaySFX("LOOTWINDOWCOINSOUND")
    self:Refresh()
    if NS.UI then
        NS.UI:RefreshArmory()
        if NS.UI.RefreshLoadoutSelection then NS.UI:RefreshLoadoutSelection() end
    end
    return true
end
