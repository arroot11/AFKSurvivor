local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "HUNTER", color = { 0.72, 0.82, 0.38 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Hunter spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("AUTO_SHOT", "Auto Shot", "ability_whirlwind", "projectile_nearest", 1.15, 18, { speed = 420, count = 1, pierce = 1, size = 9, perRank = { damage = 4, count = 1, cooldownMult = 0.94 } })
Add("RAPTOR_STRIKE", "Raptor Strike", "ability_meleedamage", "slash", 1.7, 28, { radius = 67, arcWidth = 0.9, perRank = { damage = 8, cooldownMult = 0.94 } })
Add("TRACK_BEASTS", "Track Beasts", "ability_tracking", "buff", 30, 0, { buffDuration = 24, buffBonuses = { pickup = 0.12, luck = 0.02 }, perRank = { pickup = 0.03 } })
Add("SERPENT_STING", "Serpent Sting", "ability_hunter_quickshot", "curse", 2.1, 9, { targets = 2, duration = 5, range = 220, perRank = { damage = 4, duration = 0.4, cooldownMult = 0.95 } })
Add("ARCANE_SHOT", "Arcane Shot", "ability_impalingbolt", "projectile_nearest", 1.9, 34, { speed = 350, count = 1, pierce = 2, size = 12, perRank = { damage = 8, cooldownMult = 0.95 } })
Add("MULTI_SHOT", "Multi-Shot", "ability_upgrademoonglaive", "fan", 2.7, 19, { speed = 360, count = 5, spread = 0.72, pierce = 1, size = 10, perRank = { damage = 4, count = 1, cooldownMult = 0.95 } })
Add("EXPLOSIVE_TRAP", "Explosive Trap", "spell_fire_selfdestruct", "zone", 4.4, 28, { radius = 82, duration = 2.1, zones = 1, perRank = { damage = 8, radiusMult = 1.06, cooldownMult = 0.96 } })
Add("BESTIAL_WRATH", "Bestial Wrath", "ability_druid_ferociousbite", "buff", 24, 0, { buffDuration = 10, buffBonuses = { damage = 0.22, moveSpeed = 0.05 }, perRank = { damage = 0.03 } })
Add("TRUESHOT_AURA", "Trueshot Aura", "ability_trueshot", "buff", 25, 0, { buffDuration = 16, buffBonuses = { damage = 0.08, crit = 0.03 }, perRank = { damage = 0.02 } })
Add("SNIPER_SHOT", "Sniper Shot", "hunter_pvp_snipershot", "projectile_nearest", 2.4, 74, { pierce = 5, forceCrit = true, perRank = nil, rankExtras = nil })
Add("LACERATING_STRIKES", "Lacerating Strikes", "ability_hunter_survivalinstincts", "slash", 2.0, 48, { radius = 104, arcWidth = 2.1, perRank = nil, rankExtras = nil })

Data.CLASSES.HUNTER.startWeapon = "AUTO_SHOT"
Data.CLASSES.HUNTER.startWeapons = { "AUTO_SHOT", "RAPTOR_STRIKE", "TRACK_BEASTS" }
for _, spellId in ipairs(Data.CLASSES.HUNTER.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.HUNTER.spellPool = { "AUTO_SHOT", "RAPTOR_STRIKE", "TRACK_BEASTS", "SERPENT_STING", "ARCANE_SHOT", "MULTI_SHOT", "EXPLOSIVE_TRAP", "BESTIAL_WRATH", "TRUESHOT_AURA" }
for _, focus in ipairs(Data.CLASS_FOCI.HUNTER) do focus.spellPool = Data.CLASSES.HUNTER.spellPool end
