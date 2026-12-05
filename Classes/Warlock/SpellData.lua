local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "WARLOCK", color = { 0.66, 0.35, 0.85 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Warlock spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("DEMON_SKIN", "Demon Skin", "spell_shadow_ragingscream", "buff", 24, 0, { buffDuration = 18, buffBonuses = { armor = 1.5, regen = 0.4 }, perRank = { armor = 0.4 } })
Add("IMMOLATE", "Immolate", "spell_fire_immolation", "curse", 2.1, 9, { targets = 2, duration = 5, range = 210, color = { 1.0, 0.36, 0.12 }, perRank = { damage = 4, duration = 0.4, cooldownMult = 0.95 } })
Add("SHADOW_BOLT", "Shadow Bolt", "spell_shadow_shadowbolt", "projectile_nearest", 1.45, 25, { speed = 320, count = 1, pierce = 1, size = 14, color = { 0.63, 0.3, 0.85 } })
Add("SUMMON_IMP", "Summon Imp", "spell_shadow_summonimp", "companion", 18, 18, { duration = 10, companions = 1, speed = 200, size = 12, projectileIcon = "Interface\\Icons\\Spell_Shadow_ShadowBolt", perRank = { damage = 6, duration = 2, cooldownMult = 0.95 } })
Add("CORRUPTION", "Corruption", "spell_shadow_abominationexplosion", "curse", 2.4, 11, { targets = 3, duration = 5, range = 210, perRank = { damage = 4, duration = 0.4, cooldownMult = 0.95 } })
Add("DRAIN_LIFE", "Drain Life", "spell_shadow_lifedrain02", "curse", 2.6, 12, { targets = 2, duration = 4, range = 190, healOnCast = 3, perRank = { damage = 5, healOnCast = 1, cooldownMult = 0.95 } })
Add("DEMONIC_SACRIFICE", "Demonic Sacrifice", "spell_shadow_psychicscream", "buff", 24, 0, { buffDuration = 12, buffBonuses = { damage = 0.17, regen = 0.3 }, perRank = { damage = 0.03 } })
Add("CONFLAGRATE", "Conflagrate", "spell_fire_fireball", "meteor", 3.0, 52, { radius = 62, count = 1, color = { 1.0, 0.35, 0.1 }, perRank = { damage = 13, radiusMult = 1.05, cooldownMult = 0.95 } })
Add("SOUL_LINK", "Soul Link", "spell_shadow_gathershadows", "buff", 23, 0, { buffDuration = 14, buffBonuses = { damageReduction = 0.18, damage = 0.05 }, perRank = { damageReduction = 0.03 } })
Add("SHADOWBURN", "Shadowburn", "spell_shadow_scourgebuild", "projectile_nearest", 2.8, 46, { speed = 350, count = 1, pierce = 1, size = 16, perRank = { damage = 11, cooldownMult = 0.95 } })
Add("WRACK", "Wrack", "ability_deathknight_hemorrhagicfever", "curse", 2.2, 34, { targets = 5, duration = 5, perRank = nil, rankExtras = nil })
Add("DEMONIC_PACT", "Demonic Pact", "spell_shadow_metamorphosis", "buff", 12, 0, { buffDuration = 6, buffBonuses = { damage = 0.23, regen = 0.2 }, perRank = {}, rankExtras = {} })
Add("INCINERATE", "Incinerate", "spell_fire_burnout", "projectile_nearest", 1.3, 68, { speed = 350, count = 1, pierce = 3, size = 17, perRank = nil, rankExtras = nil })

Data.CLASSES.WARLOCK.startWeapon = "SHADOW_BOLT"
Data.CLASSES.WARLOCK.startWeapons = { "DEMON_SKIN", "IMMOLATE", "SHADOW_BOLT", "SUMMON_IMP" }
for _, spellId in ipairs(Data.CLASSES.WARLOCK.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.WARLOCK.spellPool = { "DEMON_SKIN", "IMMOLATE", "SHADOW_BOLT", "SUMMON_IMP", "CORRUPTION", "DRAIN_LIFE", "DEMONIC_SACRIFICE", "CONFLAGRATE", "SOUL_LINK", "SHADOWBURN" }
for _, focus in ipairs(Data.CLASS_FOCI.WARLOCK) do focus.spellPool = Data.CLASSES.WARLOCK.spellPool end
