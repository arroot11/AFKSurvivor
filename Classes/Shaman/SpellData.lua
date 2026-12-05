local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "SHAMAN", color = { 0.38, 0.72, 1.0 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Shaman spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("HEALING_WAVE", "Healing Wave", "spell_nature_magicimmunity", "heal", 7.2, 0, { healAmount = 25, perRank = { healAmount = 9, cooldownMult = 0.96 } })
Add("LIGHTNING_BOLT", "Lightning Bolt", "spell_nature_lightning", "projectile_nearest", 1.45, 24, { speed = 340, count = 1, pierce = 1, size = 13, color = { 0.52, 0.77, 1.0 } })
Add("ROCKBITER_WEAPON", "Rockbiter Weapon", "spell_nature_rockbiter", "buff", 20, 0, { buffDuration = 15, buffBonuses = { damage = 0.08 }, perRank = { damage = 0.02 } })
Add("FIRE_NOVA_TOTEM", "Fire Nova Totem", "spell_fire_sealoffire", "totem", 4.0, 22, { radius = 85, duration = 2.0, zones = 1, perRank = { damage = 7, radiusMult = 1.06, cooldownMult = 0.95 } })
Add("LIGHTNING_SHIELD", "Lightning Shield", "spell_nature_lightningshield", "orbit", 0.1, 16, { radius = 56, blades = 3, spinSpeed = 3.1, hitInterval = 0.5, size = 13, perRank = { damage = 5, radiusMult = 1.05 }, rankExtras = { [3] = { blades = 1 } } })
Add("STORMSTRIKE", "Stormstrike", "ability_shaman_stormstrike", "slash", 1.7, 33, { radius = 76, arcWidth = 1.2, perRank = { damage = 9, cooldownMult = 0.94 } })
Add("SHAMAN_NATURES_SWIFTNESS", "Nature's Swiftness", "spell_nature_ravenform", "buff", 22, 0, { buffDuration = 9, buffBonuses = { damage = 0.10, healing = 0.12 }, perRank = { damage = 0.03 } })
Add("LIGHTNING_MASTERY", "Lightning Mastery", "spell_nature_unrelentingstorm", "chain", 2.2, 52, { bounces = 6, bounceRange = 115, perRank = nil, rankExtras = nil })
Add("RAGE_OF_FARSEER", "Rage of the Farseer", "spell_nature_bloodlust", "buff", 12, 0, { buffDuration = 5, buffBonuses = { damage = 0.22, crit = 0.04 }, perRank = {}, rankExtras = {} })
Add("RIPTIDE", "Riptide", "spell_nature_riptide", "heal", 7, 0, { healAmount = 34, perRank = nil, rankExtras = nil })

Data.CLASSES.SHAMAN.startWeapon = "LIGHTNING_BOLT"
Data.CLASSES.SHAMAN.startWeapons = { "HEALING_WAVE", "LIGHTNING_BOLT", "ROCKBITER_WEAPON" }
for _, spellId in ipairs(Data.CLASSES.SHAMAN.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.SHAMAN.spellPool = { "HEALING_WAVE", "LIGHTNING_BOLT", "ROCKBITER_WEAPON", "LIGHTNING_SHIELD", "STORMSTRIKE", "SHAMAN_NATURES_SWIFTNESS" }
for _, focus in ipairs(Data.CLASS_FOCI.SHAMAN) do focus.spellPool = Data.CLASSES.SHAMAN.spellPool end
