local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "MAGE", color = { 0.45, 0.72, 1.0 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Mage spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("ARCANE_INTELLECT", "Arcane Intellect", "spell_holy_magicalsentry", "buff", 25, 0, { buffDuration = 20, buffBonuses = { resourceMax = 12 }, perRank = { resourceMax = 2 } })
Add("FIREBALL", "Fireball", "spell_fire_flamebolt", "projectile_nearest", 1.35, 24, { speed = 330, count = 1, pierce = 1, size = 13, color = { 1.0, 0.42, 0.12 } })
Add("FROST_ARMOR", "Frost Armor", "spell_frost_frostarmor02", "buff", 22, 0, { buffDuration = 14, buffBonuses = { armor = 1.0, damageReduction = 0.04 }, perRank = { armor = 0.4 } })
Add("ARCANE_MISSILES", "Arcane Missiles", "spell_nature_starfall", "homing", 2.4, 14, { count = 5, speed = 270, spread = 0.22, size = 9, perRank = { damage = 3, count = 1, cooldownMult = 0.95 } })
Add("COUNTERSPELL", "Counterspell", "spell_frost_iceshock", "nova", 4.5, 16, { radius = 95, stun = 0.65, perRank = { damage = 5, cooldownMult = 0.95 } })
Add("ARCANE_POWER", "Arcane Power", "spell_nature_lightning", "buff", 22, 0, { buffDuration = 10, buffBonuses = { damage = 0.20 }, perRank = { damage = 0.03 } })
Add("PYROBLAST", "Pyroblast", "spell_fire_fireball02", "pyroblast", 3.2, 50, { speed = 270, size = 18, blastRadius = 52, color = { 1.0, 0.32, 0.08 }, perRank = { damage = 12, blastRadius = 5, cooldownMult = 0.96 } })
Add("COMBUSTION", "Combustion", "spell_fire_sealoffire", "buff", 24, 0, { buffDuration = 9, buffBonuses = { crit = 0.18, damage = 0.08 }, perRank = { crit = 0.03 } })
Add("FROSTBOLT", "Frostbolt", "spell_frost_frostbolt02", "projectile_nearest", 1.55, 20, { speed = 310, size = 13, slow = 0.35, perRank = { damage = 5, slow = 0.04, cooldownMult = 0.95 } })
Add("CONE_OF_COLD", "Cone of Cold", "spell_frost_glacier", "fan", 2.6, 17, { speed = 290, count = 5, spread = 0.85, pierce = 2, size = 12, slow = 0.4, perRank = { damage = 4, cooldownMult = 0.95 } })
Add("ICE_BARRIER", "Ice Barrier", "spell_ice_lament", "shield", 18, 0, { shieldAmount = 35, buffDuration = 8, perRank = { shieldAmount = 12, cooldownMult = 0.95 } })

Data.CLASSES.MAGE.startWeapon = "FIREBALL"
Data.CLASSES.MAGE.startWeapons = { "ARCANE_INTELLECT", "FIREBALL", "FROST_ARMOR" }
for _, spellId in ipairs(Data.CLASSES.MAGE.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.MAGE.spellPool = { "ARCANE_INTELLECT", "FIREBALL", "FROST_ARMOR", "ARCANE_MISSILES", "COUNTERSPELL", "ARCANE_POWER", "PYROBLAST", "COMBUSTION", "FROSTBOLT", "CONE_OF_COLD", "ICE_BARRIER" }
for _, focus in ipairs(Data.CLASS_FOCI.MAGE) do focus.spellPool = Data.CLASSES.MAGE.spellPool end
