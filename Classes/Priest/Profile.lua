local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("PRIEST", source, id, name, desc, changes)
end
Copy("LESSER_HEAL", "POWER_WORD_FORTITUDE", "Power Word: Fortitude", "A free protective blessing that increases durability.", { icon = "Interface\\Icons\\Spell_Holy_WordFortitude", type = "buff", cooldown = 24, buffDuration = 12, buffBonuses = { maxHP = 20, damageReduction = 0.02 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("MIND_BLAST", "POWER_INFUSION", "Power Infusion", "Discipline capstone: a short surge of spell damage and haste.", { icon = "Interface\\Icons\\Spell_Holy_PowerInfusion", type = "buff", cooldown = 12, buffDuration = 5, buffBonuses = { damage = 0.18, cooldown = 0.16 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("LESSER_HEAL", "PRAYER_OF_MENDING", "Prayer of Mending", "Holy capstone: a recurring burst of healing.", { icon = "Interface\\Icons\\Spell_Holy_PrayerOfMendingtga", type = "heal", cooldown = 7, healAmount = 36, damage = 0 })
Copy("MIND_FLAY", "SHADOWFORM", "Shadowform", "Shadow capstone: a dark aura that harms nearby foes.", { icon = "Interface\\Icons\\Spell_Shadow_Shadowform", type = "aura", cooldown = 1.1, damage = 24, radius = 82, perRank = nil, rankExtras = nil })
Copy("SMITE", "HOLY_FIRE", "Holy Fire", "A bolt of holy flame sears one enemy and erupts on impact.", { icon = "Interface\\Icons\\Spell_Holy_SearingLight", type = "pyroblast", cooldown = 2.4, damage = 48, speed = 340, size = 21, blastRadius = 48, color = { 1.0, 0.83, 0.38 }, perRank = { damage = 12, cooldownMult = 0.94 } })

Data.CLASSES.PRIEST.startWeapon = "SMITE"
Data.CLASSES.PRIEST.startWeapons = { "LESSER_HEAL", "POWER_WORD_FORTITUDE", "SMITE" }
Data.ApplyClassProfile("PRIEST",
    { strength = 8, agility = 13, stamina = 17, intellect = 23, spirit = 22 },
    "Priest who protects and heals through Discipline, Holy, or Shadow magic.",
    "Intellect strengthens spell power while Spirit supports healing and recovery.",
    {
        DISCIPLINE = {
            roles = { "Healer", "Support" }, primaryAttribute = "intellect", damageType = "holy",
            statPriority = { "Intellect", "Healing", "Spirit", "Stamina" },
            bonuses = { maxHP = 10, regen = 0.35, healing = 0.08 },
            spellPool = { "SMITE", "MIND_BLAST", "INNER_FIRE", "HOLY_NOVA", "FLASH_HEAL" },
            capstoneSpells = { "POWER_INFUSION" },
            majorTalents = {
                { name = "Penance", key = "healing", value = 0.04, icon = "Interface\\Icons\\Spell_Holy_Penance", desc = "Improves reliable healing and holy damage." },
                { name = "Divine Aegis", key = "damageReduction", value = 0.015, icon = "Interface\\Icons\\Spell_Holy_PowerWordShield", desc = "Adds a small protective buffer." },
                { name = "Holy Binding", key = "regen", value = 0.18, icon = "Interface\\Icons\\Spell_Holy_FlashHeal", desc = "Strengthens recurring recovery." },
            },
            extraTalent = { name = "Meditation", key = "resourceRegen", value = 0.8, icon = "Interface\\Icons\\Spell_Holy_MindSooth", desc = "Improves mana recovery while the priest casts." },
            capstoneTalent = { name = "Power Infusion", icon = "Interface\\Icons\\Spell_Holy_PowerInfusion", desc = "Unlocks a short spell damage and haste surge." },
        },
        HOLY = {
            roles = { "Healer" }, primaryAttribute = "spirit", damageType = "holy",
            statPriority = { "Spirit", "Healing", "Intellect", "Stamina" },
            bonuses = { regen = 0.75, healing = 0.12 },
            spellPool = { "HOLY_NOVA", "SMITE", "FLASH_HEAL", "INNER_FIRE", "STARSHARDS" }, bonusSpells = { "HOLY_FIRE" },
            capstoneSpells = { "PRAYER_OF_MENDING" },
            majorTalents = {
                { name = "Litany of Light", key = "healing", value = 0.04, icon = "Interface\\Icons\\Spell_Holy_HolyBolt", desc = "Strengthens healing spells." },
                { name = "Spiritual Guidance", key = "regen", value = 0.18, icon = "Interface\\Icons\\Spell_Holy_Heal", desc = "Converts spiritual focus to recovery." },
                { name = "Holy Binding", key = "damage", value = 0.02, icon = "Interface\\Icons\\Spell_Holy_HolyNova", desc = "Improves the offensive reach of holy magic." },
            },
            capstoneTalent = { name = "Prayer of Mending", icon = "Interface\\Icons\\Spell_Holy_PrayerOfMendingtga", desc = "Unlocks recurring self-healing." },
        },
        SHADOW = {
            roles = { "Ranged DPS" }, primaryAttribute = "intellect", damageType = "shadow",
            statPriority = { "Intellect", "Spell Damage", "Critical Strike", "Stamina" },
            bonuses = { damage = 0.065, cooldown = 0.025 }, spellPool = { "SHADOW_PAIN", "MIND_FLAY", "MIND_BLAST", "STARSHARDS", "SHADOW_WORD_DEATH" },
            capstoneSpells = { "SHADOWFORM" },
            majorTalents = {
                { name = "Devouring Contagion", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Shadow_AbominationExplosion", desc = "Improves shadow damage over time." },
                { name = "Early Demise", key = "crit", value = 0.012, icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", desc = "Makes finishing shadow spells more reliable." },
                { name = "Mind Flay", key = "cooldown", value = 0.02, icon = "Interface\\Icons\\Spell_Shadow_SiphonMana", desc = "Allows shadow channels to return sooner." },
            },
            capstoneTalent = { name = "Shadowform", icon = "Interface\\Icons\\Spell_Shadow_Shadowform", desc = "Unlocks a shadow stance that strengthens damage and reduces healing." },
        },
    })

-- Apply after copied spells resolve so related spells keep their own behavior.
Data.CLASSES.PRIEST.spellAdjustments = {
    SHADOWFORM = { type = "buff", cooldown = 18, buffDuration = 20, damage = 0, healOnCast = 0,
        buffBonuses = { damage = 0.12, damageReduction = 0.08, healing = -0.25 }, perRank = {}, rankExtras = {},
        desc = "Enter Shadowform to increase damage and reduce damage taken at the cost of healing power." },
    LESSER_HEAL = { type = "heal", healAmount = 14, damage = 0, healOnCast = 0, cooldown = 4.5,
        perRank = { cooldownMult = 0.96 }, desc = "Restore your health with a direct heal." },
    SHADOW_WORD_DEATH = { executeBelow = 0.25, executeMult = 2, backlash = 0.15, healOnCast = 0, forceCrit = false, rankExtras = {},
        desc = "Deals double damage below 25% health. A surviving target causes nonlethal backlash." },
}
