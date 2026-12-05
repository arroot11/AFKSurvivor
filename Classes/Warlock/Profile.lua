local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("WARLOCK", source, id, name, desc, changes)
end
Copy("CORRUPTION", "DEMON_SKIN", "Demon Skin", "A free fel ward that increases resilience.", { icon = "Interface\\Icons\\Spell_Shadow_RagingScream", type = "buff", cooldown = 22, buffDuration = 12, buffBonuses = { armor = 2, damageReduction = 0.03 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("CORRUPTION", "WRACK", "Wrack", "Affliction capstone: spreads a powerful shadow curse.", { icon = "Interface\\Icons\\Ability_DeathKnight_HemorrhagicFever", cooldown = 2.2, damage = 34, targets = 5, duration = 5, perRank = nil, rankExtras = nil })
Copy("SUMMON_IMP", "DEMONIC_PACT", "Demonic Pact", "Demonology capstone: your demon empowers your spells.", { type = "buff", cooldown = 12, buffDuration = 6, buffBonuses = { damage = 0.23, regen = 0.2 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("IMMOLATE", "INCINERATE", "Incinerate", "Destruction capstone: a focused bolt of searing fire.", { icon = "Interface\\Icons\\Spell_Fire_Burnout", type = "projectile_nearest", cooldown = 1.3, damage = 68, speed = 350, count = 1, pierce = 3, size = 17, perRank = nil, rankExtras = nil })
Copy("CORRUPTION", "CURSE_OF_AGONY", "Curse of Agony", "A lingering shadow curse that intensifies as it wears the target down.", { icon = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras", cooldown = 1.8, damage = 18, targets = 2, duration = 5.2, range = 230, color = { 0.58, 0.22, 0.82 }, perRank = { damage = 6, cooldownMult = 0.94 } })

Data.CLASSES.WARLOCK.startWeapon = "SHADOW_BOLT"
Data.CLASSES.WARLOCK.startWeapons = { "DEMON_SKIN", "IMMOLATE", "SHADOW_BOLT", "SUMMON_IMP" }
Data.ApplyClassProfile("WARLOCK",
    { strength = 9, agility = 13, stamina = 18, intellect = 24, spirit = 20 },
    "Fel caster who specializes in damage over time, demonic allies, or direct destruction.",
    "Intellect improves spell power; Demonology adds resilience and a summoned companion.",
    {
        AFFLICTION = {
            roles = { "Ranged DPS", "Damage over Time" }, primaryAttribute = "intellect", damageType = "shadow",
            statPriority = { "Intellect", "Damage over Time", "Spell Haste", "Stamina" },
            bonuses = { damage = 0.045, regen = 0.25 },
            spellPool = { "CORRUPTION", "BANE_OF_AGONY", "DRAIN_LIFE", "SHADOW_BOLT", "IMMOLATE" }, bonusSpells = { "CURSE_OF_AGONY" },
            capstoneSpells = { "WRACK" },
            majorTalents = {
                { name = "Pandemic", key = "crit", value = 0.012, icon = "Interface\\Icons\\Spell_Shadow_AbominationExplosion", desc = "Shadow damage over time can critically strike." },
                { name = "Soul Harvest", key = "regen", value = 0.18, icon = "Interface\\Icons\\Spell_Shadow_LifeDrain02", desc = "Draining enemies restores health." },
                { name = "Nightfall", key = "cooldown", value = 0.018, icon = "Interface\\Icons\\Spell_Shadow_Twilight", desc = "Affliction spells return more quickly." },
            },
            capstoneTalent = { name = "Wrack", icon = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras", desc = "Unlocks a powerful multi-target curse." },
        },
        DEMONOLOGY = {
            roles = { "Ranged DPS", "Pet" }, primaryAttribute = "intellect", damageType = "shadow",
            statPriority = { "Intellect", "Pet Damage", "Stamina", "Spell Haste" },
            bonuses = { maxHP = 12, damageReduction = 0.025, damage = 0.025 },
            spellPool = { "SHADOW_BOLT", "DRAIN_LIFE", "CORRUPTION", "HELLFIRE", "SOUL_FIRE" },
            capstoneSpells = { "DEMONIC_PACT" },
            majorTalents = {
                { name = "Demonic Aegis", key = "damageReduction", value = 0.015, icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis", desc = "Improves the protection granted by demonic magic." },
                { name = "Demonic Knowledge", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Shadow_SummonImp", desc = "Your demon strengthens your spell damage." },
                { name = "Decimation", key = "crit", value = 0.012, icon = "Interface\\Icons\\Spell_Fire_Fireball02", desc = "Improves attacks against weakened targets." },
            },
            capstoneTalent = { name = "Demonic Pact", icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis", desc = "Unlocks a short demon-powered damage surge." },
        },
        DESTRUCTION = {
            roles = { "Ranged DPS" }, primaryAttribute = "intellect", damageType = "fire",
            statPriority = { "Intellect", "Critical Strike", "Spell Damage", "Stamina" },
            bonuses = { damage = 0.065, crit = 0.018 },
            spellPool = { "SOUL_FIRE", "SHADOW_BOLT", "IMMOLATE", "RAIN_OF_FIRE", "SEARING_PAIN" },
            capstoneSpells = { "INCINERATE" },
            majorTalents = {
                { name = "Bane of Havoc", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Shadow_ScourgeBuild", desc = "Improves destructive spell impact." },
                { name = "Fire and Brimstone", key = "area", value = 0.025, icon = "Interface\\Icons\\Spell_Fire_Incinerate", desc = "Widens the reach of fire blasts." },
                { name = "Ruin", key = "crit", value = 0.014, icon = "Interface\\Icons\\Spell_Shadow_ShadowBolt", desc = "Critical destruction spells hit harder." },
            },
            capstoneTalent = { name = "Incinerate", icon = "Interface\\Icons\\Spell_Fire_Incinerate", desc = "Unlocks a piercing fire bolt." },
        },
    })

-- Apply after copied spells resolve so related spells keep their own behavior.
Data.CLASSES.WARLOCK.spellAdjustments = {
    SUMMON_IMP = { type = "companion", desc = "Summon an imp that follows you and fires at enemies in range." },
    DRAIN_LIFE = { healOnCast = 0, drainFraction = 0.25, targets = 1, preferNearest = true,
        desc = "Drain the nearest enemy over time, healing for a quarter of the health it loses." },
    IMMOLATE = { type = "curse", range = 230, duration = 4, targets = 1, preferNearest = true,
        initialDamage = 1, damage = 7, perRank = { damage = 2, cooldownMult = 0.94 }, rankExtras = {},
        desc = "Scorch the nearest enemy immediately, then burn it over time." },
}
