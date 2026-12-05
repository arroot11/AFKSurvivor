local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("PALADIN", source, id, name, desc, changes)
end
Copy("HOLY_LIGHT", "DEVOTION_AURA", "Devotion Aura", "A free defensive aura that strengthens armor.", { icon = "Interface\\Icons\\Spell_Holy_DevotionAura", type = "buff", cooldown = 24, buffDuration = 12, buffBonuses = { armor = 3, damageReduction = 0.025 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("HOLY_LIGHT", "HOLY_LIGHTS_VIGIL", "Holy Light's Vigil", "Holy capstone: a powerful burst of self-healing.", { icon = "Interface\\Icons\\Ability_Paladin_JudgementOfThePure", type = "heal", cooldown = 5, healAmount = 42, damage = 0, perRank = {}, rankExtras = {} })
Copy("HOLY_SHIELD", "SHIELDSWORN", "Shieldsworn", "Protection capstone: shielded retaliation and damage reduction.", { type = "shield", cooldown = 9, shieldAmount = 40, shieldDuration = 6, damage = 24, perRank = {}, rankExtras = {} })
Copy("HAMMER_OF_WRATH", "UNSEALED_WRATH", "Unsealed Wrath", "Retribution capstone: a holy execution strike.", { damage = 72, cooldown = 2.2, forceCrit = true })
Copy("SEAL_OF_RIGHTEOUSNESS", "SEAL_OF_COMMAND", "Seal of Command", "A Retribution seal that adds a chance for attacks to strike with extra holy force.", { icon = "Interface\\Icons\\Ability_Warrior_InnerRage", type = "buff", cooldown = 20, buffDuration = 9, buffBonuses = { damage = 0.13, crit = 0.025 }, damage = 0, color = { 1.0, 0.83, 0.28 }, perRank = {}, rankExtras = {} })

Data.CLASSES.PALADIN.startWeapon = "SEAL_OF_RIGHTEOUSNESS"
Data.CLASSES.PALADIN.startWeapons = { "DEVOTION_AURA", "HOLY_LIGHT", "SEAL_OF_RIGHTEOUSNESS" }
Data.ApplyClassProfile("PALADIN",
    { strength = 22, agility = 12, stamina = 22, intellect = 16, spirit = 17 },
    "Holy warrior who heals allies, protects the frontline, or punishes foes with weapon strikes.",
    "Paladins balance Strength and Stamina with Intellect for holy damage and healing.",
    {
        HOLY = {
            roles = { "Healer", "Support" }, primaryAttribute = "intellect", damageType = "holy",
            statPriority = { "Intellect", "Healing", "Spirit", "Stamina" },
            bonuses = { regen = 0.65, healing = 0.10 }, spellPool = { "FLASH_OF_LIGHT", "HOLY_LIGHT", "EXORCISM", "CONSECRATION", "JUDGEMENT" },
            capstoneSpells = { "HOLY_LIGHTS_VIGIL" },
            majorTalents = {
                { name = "Consecrated Ground", key = "area", value = 0.02, icon = "Interface\\Icons\\Spell_Holy_InnerFire", desc = "Expands the ground claimed by holy magic." },
                { name = "Infusion of Light", key = "healing", value = 0.04, icon = "Interface\\Icons\\Spell_Holy_FlashHeal", desc = "Strengthens healing spells." },
                { name = "Reverence", key = "regen", value = 0.18, icon = "Interface\\Icons\\Spell_Holy_HolyBolt", desc = "Faith sustains steady recovery." },
            },
            extraTalent = { name = "Holy Conduit", key = "healing", value = 0.03, icon = "Interface\\Icons\\Spell_Holy_Heal", desc = "Channels additional power into holy healing." },
            capstoneTalent = { name = "Holy Light's Vigil", icon = "Interface\\Icons\\Spell_Holy_HolyBolt", desc = "Unlocks a powerful self-heal." },
        },
        PROTECTION = {
            roles = { "Tank" }, primaryAttribute = "stamina", damageType = "holy",
            statPriority = { "Stamina", "Strength", "Armor", "Damage Reduction" },
            bonuses = { maxHP = 16, armor = 1.1, damageReduction = 0.05 },
            spellPool = { "CONSECRATION", "HOLY_SHIELD", "JUDGEMENT", "HOLY_LIGHT", "HAMMER_JUSTICE" },
            capstoneSpells = { "SHIELDSWORN" },
            majorTalents = {
                { name = "Sacred Duty", key = "maxHP", value = 8, icon = "Interface\\Icons\\Spell_Holy_DevotionAura", desc = "Increases the paladin's health." },
                { name = "Templar's Bulwark", key = "damageReduction", value = 0.018, icon = "Interface\\Icons\\Spell_Holy_BlessingOfProtection", desc = "Improves mitigation while holding the line." },
                { name = "Iron Creed", key = "armor", value = 0.45, icon = "Interface\\Icons\\INV_Shield_06", desc = "Adds armor against incoming attacks." },
            },
            capstoneTalent = { name = "Shieldsworn", icon = "Interface\\Icons\\Spell_Holy_DevotionAura", desc = "Unlocks a barrier with retaliatory holy damage." },
        },
        RETRIBUTION = {
            roles = { "Melee DPS" }, primaryAttribute = "strength", damageType = "holy",
            statPriority = { "Strength", "Critical Strike", "Haste", "Stamina" },
            bonuses = { damage = 0.055, crit = 0.02 }, spellPool = { "HOLY_STRIKE", "JUDGEMENT", "HAMMER_OF_WRATH", "EXORCISM", "CONSECRATION" }, bonusSpells = { "SEAL_OF_COMMAND" },
            capstoneSpells = { "UNSEALED_WRATH" },
            majorTalents = {
                { name = "Sanctified Judgement", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Holy_RighteousFury", desc = "Improves holy strikes and judgements." },
                { name = "Vengeance", key = "crit", value = 0.012, icon = "Interface\\Icons\\Spell_Holy_AuraOfLight", desc = "Critical blows build a damage advantage." },
                { name = "Champion of Light", key = "damage", value = 0.03, icon = "Interface\\Icons\\Spell_Holy_HolySmite", desc = "Increases holy weapon damage." },
            },
            extraTalent = { name = "Twist of Light", key = "crit", value = 0.01, icon = "Interface\\Icons\\Spell_Holy_AuraOfLight", desc = "Improves critical chance with holy attacks." },
            capstoneTalent = { name = "Unsealed Wrath", icon = "Interface\\Icons\\Spell_Holy_AuraOfLight", desc = "Unlocks a guaranteed critical holy finisher." },
        },
    })

-- Apply after copied spells resolve so related spells keep their own behavior.
Data.CLASSES.PALADIN.spellAdjustments = {
    HOLY_LIGHT = { type = "heal", damage = 0, healOnCast = 0, healAmount = 22, cooldown = 6,
        perRank = { cooldownMult = 0.96 }, desc = "Restore health with a direct holy heal." },
    FLASH_OF_LIGHT = { type = "heal", damage = 0, healOnCast = 0, healAmount = 9, cooldown = 2.6,
        perRank = { cooldownMult = 0.96 }, desc = "A small, frequent self-heal." },
    JUDGEMENT = { desc = "Release your seal's holy damage. Consumes active Seal of Command for a stronger hit." },
}
