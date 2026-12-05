local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "ROGUE", color = { 0.35, 0.88, 0.52 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Rogue spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("EVISCERATE", "Eviscerate", "ability_rogue_eviscerate", "slash", 1.8, 31, { radius = 66, arcWidth = 0.9, perRank = { damage = 8, cooldownMult = 0.94 } })
Add("SINISTER_STRIKE", "Sinister Strike", "spell_shadow_ritualofsacrifice", "slash", 1.2, 22, { radius = 66, arcWidth = 0.8, perRank = { damage = 6, cooldownMult = 0.94 } })
Add("STEALTH", "Stealth", "ability_stealth", "buff", 24, 0, { buffDuration = 8, buffBonuses = { moveSpeed = 0.18, damageReduction = 0.12 }, perRank = { moveSpeed = 0.04 } })
Add("AMBUSH", "Ambush", "ability_rogue_ambush", "projectile_nearest", 3.1, 62, { speed = 380, count = 1, pierce = 1, size = 17, perRank = { damage = 14, cooldownMult = 0.95 } })
Add("KIDNEY_SHOT", "Kidney Shot", "ability_rogue_kidneyshot", "meteor", 3.4, 25, { radius = 65, count = 1, stun = 1.2, perRank = { damage = 7, stun = 0.2, cooldownMult = 0.96 } })
Add("BLADE_FLURRY", "Blade Flurry", "ability_warrior_punishingblow", "aura", 3.0, 21, { radius = 84, perRank = { damage = 6, radiusMult = 1.06, cooldownMult = 0.95 } })
Add("ADRENALINE_RUSH", "Adrenaline Rush", "spell_shadow_shadowworddominate", "buff", 25, 0, { buffDuration = 10, buffBonuses = { cooldown = 0.18, moveSpeed = 0.08 }, perRank = { cooldown = 0.04 } })
Add("RIPOSTE", "Riposte", "ability_warrior_challange", "slash", 2.4, 38, { radius = 67, arcWidth = 0.8, stun = 0.3, perRank = { damage = 9, cooldownMult = 0.95 } })
Add("MUTILATE", "Mutilate", "ability_rogue_deadlybrew", "slash", 1.6, 60, { radius = 94, arcWidth = 1.4, perRank = nil, rankExtras = nil })
Add("DEATH_MARK", "Death Mark", "ability_creature_cursed_02", "curse", 3, 30, { targets = 5, duration = 5, perRank = nil, rankExtras = nil })

Data.CLASSES.ROGUE.startWeapon = "SINISTER_STRIKE"
Data.CLASSES.ROGUE.startWeapons = { "EVISCERATE", "SINISTER_STRIKE", "STEALTH" }
for _, spellId in ipairs(Data.CLASSES.ROGUE.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.ROGUE.spellPool = { "EVISCERATE", "SINISTER_STRIKE", "STEALTH", "AMBUSH", "KIDNEY_SHOT", "BLADE_FLURRY", "ADRENALINE_RUSH", "RIPOSTE" }
for _, focus in ipairs(Data.CLASS_FOCI.ROGUE) do focus.spellPool = Data.CLASSES.ROGUE.spellPool end
