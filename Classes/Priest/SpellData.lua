local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "PRIEST", color = { 0.82, 0.78, 1.0 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Priest spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("LESSER_HEAL", "Lesser Heal", "spell_holy_lesserheal", "heal", 7.0, 0, { healAmount = 20, perRank = { healAmount = 8, cooldownMult = 0.96 } })
Add("POWER_WORD_FORTITUDE", "Power Word: Fortitude", "spell_holy_wordfortitude", "buff", 26, 0, { buffDuration = 20, buffBonuses = { maxHP = 18 }, perRank = { maxHP = 4 } })
Add("SMITE", "Smite", "spell_holy_holysmite", "projectile_nearest", 1.6, 21, { speed = 320, count = 1, pierce = 1, size = 13, color = { 1.0, 0.9, 0.56 } })
Add("RENEW", "Renew", "spell_holy_renew", "heal", 8.5, 0, { healAmount = 8, healOverTime = 4, duration = 5, perRank = { healAmount = 3, cooldownMult = 0.96 } })
Add("HOLY_NOVA", "Holy Nova", "spell_holy_holynova", "aura", 3.1, 20, { radius = 86, healOnCast = 4, perRank = { damage = 6, radiusMult = 1.06, cooldownMult = 0.95 } })
Add("SHADOW_WORD_PAIN", "Shadow Word: Pain", "spell_shadow_shadowwordpain", "curse", 2.0, 10, { targets = 3, duration = 5, range = 210, perRank = { damage = 4, duration = 0.4, cooldownMult = 0.95 } })
Add("MIND_BLAST", "Mind Blast", "spell_shadow_unholyfrenzy", "projectile_nearest", 2.5, 42, { speed = 340, count = 1, pierce = 1, size = 16, perRank = { damage = 10, cooldownMult = 0.95 } })
Add("MIND_FLAY", "Mind Flay", "spell_shadow_siphonmana", "curse", 2.2, 12, { targets = 2, duration = 4, range = 205, slow = 0.2, perRank = { damage = 5, cooldownMult = 0.95 } })
Add("VAMPIRIC_EMBRACE", "Vampiric Embrace", "spell_shadow_unsummonbuilding", "buff", 22, 0, { buffDuration = 12, buffBonuses = { healing = 0.12, regen = 0.5 }, perRank = { healing = 0.03 } })
Add("SHADOWFORM", "Shadowform", "spell_shadow_shadowform", "buff", 25, 0, { buffDuration = 13, buffBonuses = { damage = 0.12, damageReduction = 0.06 }, perRank = { damage = 0.03 } })
Add("POWER_INFUSION", "Power Infusion", "spell_holy_powerinfusion", "buff", 24, 0, { buffDuration = 10, buffBonuses = { damage = 0.18, cooldown = 0.08 }, perRank = { damage = 0.03 } })
Add("PRAYER_OF_MENDING", "Prayer of Mending", "spell_holy_prayerofmendingtga", "heal", 7, 0, { healAmount = 36, perRank = nil, rankExtras = nil })

Data.CLASSES.PRIEST.startWeapon = "SMITE"
Data.CLASSES.PRIEST.startWeapons = { "LESSER_HEAL", "POWER_WORD_FORTITUDE", "SMITE" }
for _, spellId in ipairs(Data.CLASSES.PRIEST.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.PRIEST.spellPool = { "LESSER_HEAL", "POWER_WORD_FORTITUDE", "SMITE", "RENEW", "HOLY_NOVA", "SHADOW_WORD_PAIN", "MIND_BLAST", "MIND_FLAY", "VAMPIRIC_EMBRACE", "SHADOWFORM", "POWER_INFUSION" }
for _, focus in ipairs(Data.CLASS_FOCI.PRIEST) do focus.spellPool = Data.CLASSES.PRIEST.spellPool end
