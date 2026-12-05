local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "WARRIOR", color = { 0.88, 0.34, 0.22 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Warrior spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("HEROIC_STRIKE", "Heroic Strike", "ability_rogue_ambush", "slash", 1.4, 23, { radius = 72, arcWidth = 1.25 })
Add("BATTLE_SHOUT", "Battle Shout", "ability_warrior_battleshout", "buff", 18, 0, { buffDuration = 12, buffBonuses = { damage = 0.06 }, perRank = { damage = 0.01 } })
Add("BATTLE_STANCE", "Battle Stance", "ability_warrior_offensivestance", "buff", 45, 0, { buffDuration = 30, buffBonuses = { damage = 0.025 }, perRank = {} })
Add("REND", "Rend", "ability_gouge", "curse", 2.6, 9, { targets = 2, duration = 4, range = 205, perRank = { damage = 4, cooldownMult = 0.95 } })
Add("CHARGE", "Charge", "ability_warrior_charge", "charge", 4.5, 28, { stun = 0.5, perRank = { damage = 8, cooldownMult = 0.95 } })
Add("WHIRLWIND", "Whirlwind", "ability_whirlwind", "aura", 3.0, 24, { radius = 88, perRank = { damage = 7, radiusMult = 1.06, cooldownMult = 0.95 } })
Add("MORTAL_STRIKE", "Mortal Strike", "ability_warrior_savageblow", "slash", 2.5, 52, { radius = 78, arcWidth = 1.1, perRank = { damage = 12, cooldownMult = 0.95 } })
Add("EXECUTE", "Execute", "inv_sword_48", "projectile_nearest", 2.4, 46, { speed = 360, count = 1, pierce = 1, size = 16, executeBelow = 0.3, executeMult = 1.7, perRank = { damage = 10, cooldownMult = 0.95 } })
Add("BLOODTHIRST", "Bloodthirst", "spell_nature_bloodlust", "slash", 2.0, 32, { radius = 76, arcWidth = 1.0, healOnCast = 3, perRank = { damage = 8, cooldownMult = 0.94 } })
Add("SHIELD_SLAM", "Shield Slam", "inv_shield_05", "slash", 2.3, 40, { radius = 70, arcWidth = 0.9, stun = 0.45, perRank = { damage = 9, cooldownMult = 0.95 } })

Data.CLASSES.WARRIOR.startWeapon = "HEROIC_STRIKE"
Data.CLASSES.WARRIOR.startWeapons = { "BATTLE_SHOUT", "BATTLE_STANCE", "HEROIC_STRIKE" }
for _, spellId in ipairs(Data.CLASSES.WARRIOR.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.WARRIOR.spellPool = { "HEROIC_STRIKE", "BATTLE_SHOUT", "BATTLE_STANCE", "REND", "CHARGE", "WHIRLWIND", "MORTAL_STRIKE", "EXECUTE", "BLOODTHIRST", "SHIELD_SLAM" }
for _, focus in ipairs(Data.CLASS_FOCI.WARRIOR) do
    focus.spellPool = Data.CLASSES.WARRIOR.spellPool
end
