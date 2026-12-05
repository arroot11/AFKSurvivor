local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "PALADIN", color = { 1.0, 0.84, 0.34 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Paladin spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("DEVOTION_AURA", "Devotion Aura", "spell_holy_devotionaura", "buff", 24, 0, { buffDuration = 15, buffBonuses = { armor = 2.0, damageReduction = 0.04 }, perRank = { armor = 0.5 } })
Add("HOLY_LIGHT", "Holy Light", "spell_holy_holybolt", "heal", 7.0, 0, { healAmount = 28, perRank = { healAmount = 10, cooldownMult = 0.96 } })
Add("SEAL_OF_RIGHTEOUSNESS", "Seal of Righteousness", "ability_thunderbolt", "buff", 16, 0, { buffDuration = 13, buffBonuses = { damage = 0.08 }, perRank = { damage = 0.02 } })
Add("CONSECRATION", "Consecration", "spell_holy_innerfire", "zone", 3.1, 18, { radius = 82, duration = 3, zones = 1, perRank = { damage = 5, radiusMult = 1.06, cooldownMult = 0.95 } })
Add("HAMMER_OF_JUSTICE", "Hammer of Justice", "spell_holy_sealofmight", "meteor", 4.0, 22, { radius = 68, count = 1, stun = 1.15, perRank = { damage = 6, stun = 0.15, cooldownMult = 0.95 } })
Add("JUDGEMENT", "Judgement", "spell_holy_righteousfury", "projectile_nearest", 2.8, 45, { speed = 310, count = 1, pierce = 2, size = 16, perRank = { damage = 10, cooldownMult = 0.95 } })
Add("SEAL_OF_COMMAND", "Seal of Command", "ability_warrior_innerrage", "aura", 2.5, 25, { radius = 75, perRank = { damage = 7, radiusMult = 1.05, cooldownMult = 0.95 } })
Add("HOLY_SHOCK", "Holy Shock", "spell_holy_searinglight", "projectile_nearest", 2.8, 35, { speed = 310, count = 1, pierce = 1, size = 15, healOnCast = 3, perRank = { damage = 9, cooldownMult = 0.95 } })
Add("HOLY_SHIELD", "Holy Shield", "spell_holy_blessingofprotection", "orbit", 0.1, 17, { radius = 58, blades = 3, spinSpeed = 3.1, hitInterval = 0.48, size = 14, perRank = { damage = 5, radiusMult = 1.05 }, rankExtras = { [3] = { blades = 1 } } })
Add("DIVINE_FAVOR", "Divine Favor", "spell_holy_heal", "buff", 22, 0, { buffDuration = 10, buffBonuses = { healing = 0.22, cooldown = 0.04 }, perRank = { healing = 0.03 } })
Add("REPENTANCE", "Repentance", "spell_holy_prayerofhealing", "curse", 4.5, 10, { targets = 2, duration = 3.4, range = 200, stun = 1.2, perRank = { damage = 4, duration = 0.5, cooldownMult = 0.96 } })
Add("HOLY_LIGHTS_VIGIL", "Holy Light's Vigil", "ability_paladin_judgementofthepure", "heal", 5, 0, { healAmount = 42, perRank = {}, rankExtras = {} })
Add("SHIELDSWORN", "Shieldsworn", "spell_holy_devotionaura", "shield", 9, 24, { shieldAmount = 40, shieldDuration = 6, perRank = {}, rankExtras = {} })
Add("UNSEALED_WRATH", "Unsealed Wrath", "spell_holy_auraoflight", "projectile_nearest", 2.2, 72, { forceCrit = true })
Add("HOLY_STRIKE", "Holy Strike", "spell_holy_crusaderstrike", "slash", 1.15, 24, { radius = 90, arcWidth = 2.0, perRank = { damage = 7, cooldownMult = 0.94, radiusMult = 1.05 } })

Data.CLASSES.PALADIN.startWeapon = "HOLY_LIGHT"
Data.CLASSES.PALADIN.startWeapons = { "DEVOTION_AURA", "HOLY_LIGHT", "SEAL_OF_RIGHTEOUSNESS", "HOLY_STRIKE" }
for _, spellId in ipairs(Data.CLASSES.PALADIN.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.PALADIN.spellPool = { "DEVOTION_AURA", "HOLY_LIGHT", "SEAL_OF_RIGHTEOUSNESS", "HOLY_STRIKE", "CONSECRATION", "HAMMER_OF_JUSTICE", "JUDGEMENT", "SEAL_OF_COMMAND", "HOLY_SHOCK", "HOLY_SHIELD", "DIVINE_FAVOR", "REPENTANCE" }
for _, focus in ipairs(Data.CLASS_FOCI.PALADIN) do focus.spellPool = Data.CLASSES.PALADIN.spellPool end
