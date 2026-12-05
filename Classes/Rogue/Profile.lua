local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("ROGUE", source, id, name, desc, changes)
end
Copy("SINISTER_STRIKE", "STEALTH", "Stealth", "A free shadow technique that improves movement and critical chance.", { icon = "Interface\\Icons\\Ability_Stealth", type = "buff", cooldown = 22, buffDuration = 7, buffBonuses = { moveSpeed = 0.18, crit = 0.06 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("EVISCERATE", "MUTILATE", "Mutilate", "Assassination capstone: a rapid pair of deadly strikes.", { icon = "Interface\\Icons\\Ability_Rogue_DeadlyBrew", type = "slash", cooldown = 1.6, damage = 60, radius = 94, arcWidth = 1.4, perRank = nil, rankExtras = nil })
Copy("BLADE_FLURRY", "ADRENALINE_RUSH", "Adrenaline Rush", "Combat capstone: a short burst of attack speed and damage.", { icon = "Interface\\Icons\\Spell_Shadow_ShadowWorddominate", type = "buff", cooldown = 12, buffDuration = 5, buffBonuses = { damage = 0.2, cooldown = 0.18 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("DEADLY_POISON", "DEATH_MARK", "Death Mark", "Subtlety capstone: marks several nearby foes for a deadly bleed.", { icon = "Interface\\Icons\\Ability_Creature_Cursed_02", cooldown = 3, damage = 30, targets = 5, duration = 5, perRank = nil, rankExtras = nil })
Copy("STEALTH", "SLICE_AND_DICE", "Slice and Dice", "A quick finishing rhythm that speeds up your attacks.", { icon = "Interface\\Icons\\Ability_Rogue_SliceDice", cooldown = 18, buffDuration = 8, buffBonuses = { damage = 0.08, cooldown = 0.16 }, perRank = {}, rankExtras = {} })

Data.CLASSES.ROGUE.startWeapon = "SINISTER_STRIKE"
Data.CLASSES.ROGUE.startWeapons = { "EVISCERATE", "SINISTER_STRIKE", "STEALTH" }
Data.ApplyClassProfile("ROGUE",
    { strength = 14, agility = 25, stamina = 18, intellect = 10, spirit = 13 },
    "Agile melee fighter who wins through poisons, sustained pressure, and control.",
    "Agility drives Rogue damage and critical strikes; Energy supports a steady attack rhythm.",
    {
        ASSASSINATION = {
            roles = { "Melee DPS" }, primaryAttribute = "agility", damageType = "physical",
            statPriority = { "Agility", "Critical Strike", "Poison Damage", "Stamina" },
            bonuses = { damage = 0.04, crit = 0.04 }, spellPool = { "AMBUSH", "EVISCERATE", "DEADLY_POISON", "KIDNEY_SHOT", "BACKSTAB" },
            capstoneSpells = { "MUTILATE" },
            majorTalents = {
                { name = "Venom", key = "damage", value = 0.025, icon = "Interface\\Icons\\Ability_Rogue_Envenom", desc = "Improves poison and bleed damage." },
                { name = "Improved Expose Armor", key = "damage", value = 0.02, icon = "Interface\\Icons\\Ability_Warrior_Riposte", desc = "Exposes openings for stronger attacks." },
                { name = "Seal Fate", key = "crit", value = 0.014, icon = "Interface\\Icons\\Ability_Rogue_SliceDice", desc = "Critical strikes flow into the next attack." },
            },
            capstoneTalent = { name = "Mutilate", icon = "Interface\\Icons\\Ability_Rogue_Eviscerate", desc = "Unlocks a paired high-damage strike." },
        },
        COMBAT = {
            roles = { "Melee DPS" }, primaryAttribute = "agility", damageType = "physical",
            statPriority = { "Agility", "Haste", "Strength", "Critical Strike" },
            bonuses = { damage = 0.05, cooldown = 0.025 }, spellPool = { "SINISTER_STRIKE", "BLADE_FLURRY", "EVISCERATE", "GOUGE", "THROW" }, bonusSpells = { "SLICE_AND_DICE" },
            capstoneSpells = { "ADRENALINE_RUSH" },
            majorTalents = {
                { name = "Hack and Slash", key = "damage", value = 0.025, icon = "Interface\\Icons\\Ability_BackStab", desc = "Improves repeated weapon attacks." },
                { name = "Combat Potency", key = "resourceRegen", value = 0.8, icon = "Interface\\Icons\\Ability_Rogue_SliceDice", desc = "Builds Energy faster during a run." },
                { name = "Blade Flurry", key = "area", value = 0.025, icon = "Interface\\Icons\\Ability_Warrior_Cleave", desc = "Lets attacks catch nearby enemies." },
            },
            capstoneTalent = { name = "Adrenaline Rush", icon = "Interface\\Icons\\Ability_Rogue_Sprint", desc = "Unlocks a brief flurry of attacks." },
        },
        SUBTLETY = {
            roles = { "Melee DPS", "Control" }, primaryAttribute = "agility", damageType = "physical",
            statPriority = { "Agility", "Critical Strike", "Move Speed", "Stamina" },
            bonuses = { moveSpeed = 0.04, damageReduction = 0.015 }, spellPool = { "THROW", "BACKSTAB", "AMBUSH", "GOUGE", "KIDNEY_SHOT" },
            capstoneSpells = { "DEATH_MARK" },
            majorTalents = {
                { name = "Cutthroat", key = "crit", value = 0.014, icon = "Interface\\Icons\\Ability_Rogue_Ambush", desc = "Improves strikes from a vulnerable angle." },
                { name = "Boot Knife", key = "damage", value = 0.025, icon = "Interface\\Icons\\INV_Weapon_ShortBlade_05", desc = "Strengthens close-range finishers." },
                { name = "Preparation", key = "cooldown", value = 0.02, icon = "Interface\\Icons\\Spell_Shadow_ShadowWard", desc = "Reduces the wait before techniques return." },
            },
            capstoneTalent = { name = "Death Mark", icon = "Interface\\Icons\\Ability_Rogue_DeadlyBrew", desc = "Unlocks a multi-target finishing mark." },
        },
    })

-- Apply after copied spells resolve so related spells keep their own behavior.
Data.CLASSES.ROGUE.spellAdjustments = {
    DEATH_MARK = { type = "mark", range = 220, duration = 4, cooldown = 6, storedFraction = 0.30,
        desc = "Mark one enemy for four seconds, then deal 30% of the damage it took again." },
    MUTILATE = { damage = 30, strikes = 2, poisonBonus = 0.30,
        desc = "Strike twice. Each hit deals 30% more damage against a target with Deadly Poison." },
    DEADLY_POISON = { stackable = true, maxStacks = 5, damage = 4,
        perRank = { damage = 1, cooldownMult = 0.92 }, desc = "Poison nearby enemies. Reapplying poison adds a stack, up to five." },
}
