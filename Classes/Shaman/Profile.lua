local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("SHAMAN", source, id, name, desc, changes)
end
Copy("LIGHTNING_BOLT", "ROCKBITER_WEAPON", "Rockbiter Weapon", "A free weapon imbue that increases strike damage.", { icon = "Interface\\Icons\\Spell_Nature_RockBiter", type = "buff", cooldown = 18, buffDuration = 10, buffBonuses = { damage = 0.07 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("CHAIN_LIGHTNING", "LIGHTNING_MASTERY", "Lightning Mastery", "Elemental capstone: a powerful chain of lightning.", { icon = "Interface\\Icons\\Spell_Nature_UnrelentingStorm", cooldown = 2.2, damage = 52, bounces = 6, bounceRange = 115, perRank = nil, rankExtras = nil })
Copy("STORMSTRIKE", "RAGE_OF_FARSEER", "Rage of the Farseer", "Enhancement capstone: a storm burst that empowers melee damage.", { icon = "Interface\\Icons\\Spell_Nature_BloodLust", type = "buff", cooldown = 12, buffDuration = 5, buffBonuses = { damage = 0.22, crit = 0.04 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("HEALING_WAVE", "RIPTIDE", "Riptide", "Restoration capstone: a burst of healing and steady renewal.", { icon = "Interface\\Icons\\Spell_Nature_Riptide", type = "heal", cooldown = 7, healAmount = 34, damage = 0 })
Copy("HEALING_WAVE", "CHAIN_HEAL", "Chain Heal", "Restoration magic jumps through the wounded, restoring a large burst of health.", { icon = "Interface\\Icons\\Spell_Nature_HealingWaveGreater", type = "heal", cooldown = 5.2, healAmount = 30, damage = 0, color = { 0.42, 0.92, 0.72 }, perRank = { healAmount = 8, cooldownMult = 0.95 } })

Data.CLASSES.SHAMAN.startWeapon = "LIGHTNING_BOLT"
Data.CLASSES.SHAMAN.startWeapons = { "HEALING_WAVE", "LIGHTNING_BOLT", "ROCKBITER_WEAPON" }
Data.ApplyClassProfile("SHAMAN",
    { strength = 17, agility = 16, stamina = 19, intellect = 18, spirit = 20 },
    "Elemental caster, weapon imbuer, or restorative healer supported by totems.",
    "Shamans use Intellect for elemental power and Strength for weapon-focused Enhancement.",
    {
        ELEMENTAL = {
            roles = { "Ranged DPS" }, primaryAttribute = "intellect", damageType = "nature",
            statPriority = { "Intellect", "Spell Haste", "Critical Strike", "Stamina" },
            bonuses = { damage = 0.045, area = 0.035 },
            spellPool = { "CHAIN_LIGHTNING", "LIGHTNING_BOLT", "EARTH_SHOCK", "FLAME_SHOCK", "FIRE_NOVA_TOTEM" },
            capstoneSpells = { "LIGHTNING_MASTERY" },
            majorTalents = {
                { name = "Elemental Alacrity", key = "cooldown", value = 0.018, icon = "Interface\\Icons\\Spell_Nature_Lightning", desc = "Elemental spells cycle more quickly." },
                { name = "Trial by Fire", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Fire_Fireball02", desc = "Strengthens fire and lightning damage." },
                { name = "Lightning Overload", key = "crit", value = 0.012, icon = "Interface\\Icons\\Spell_Nature_Lightning", desc = "Lightning spells gain a chance to surge." },
            },
            capstoneTalent = { name = "Lightning Mastery", icon = "Interface\\Icons\\Spell_Nature_Lightning", desc = "Unlocks a devastating chain-lightning spell." },
        },
        ENHANCEMENT = {
            roles = { "Melee DPS" }, primaryAttribute = "strength", damageType = "physical",
            statPriority = { "Strength", "Agility", "Haste", "Stamina" },
            bonuses = { damage = 0.05, moveSpeed = 0.025 },
            spellPool = { "STORMSTRIKE", "EARTH_SHOCK", "LIGHTNING_SHIELD", "SEARING_TOTEM", "MAGMA_TOTEM" },
            capstoneSpells = { "RAGE_OF_FARSEER" },
            majorTalents = {
                { name = "Maelstrom Weapon", key = "cooldown", value = 0.018, icon = "Interface\\Icons\\Spell_Nature_Stormstrike", desc = "Weapon hits help techniques return sooner." },
                { name = "Mental Quickness", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Nature_Lightning", desc = "Improves the flow of offensive magic." },
                { name = "Stormstrike", key = "crit", value = 0.012, icon = "Interface\\Icons\\Ability_Shaman_Stormstrike", desc = "Adds force to weapon strikes." },
            },
            capstoneTalent = { name = "Rage of the Farseer", icon = "Interface\\Icons\\Spell_Nature_Stormstrike", desc = "Unlocks a short empowered melee surge." },
        },
        RESTORATION = {
            roles = { "Healer", "Support" }, primaryAttribute = "spirit", damageType = "nature",
            statPriority = { "Spirit", "Healing", "Intellect", "Stamina" },
            bonuses = { regen = 0.65, healing = 0.1 },
            spellPool = { "HEALING_WAVE", "LIGHTNING_SHIELD", "SEARING_TOTEM", "MAGMA_TOTEM", "CHAIN_LIGHTNING" }, bonusSpells = { "CHAIN_HEAL" },
            capstoneSpells = { "RIPTIDE" },
            majorTalents = {
                { name = "Water Shield", key = "resourceRegen", value = 1.2, icon = "Interface\\Icons\\Ability_Shaman_WaterShield", desc = "Improves mana recovery." },
                { name = "Mindfulness", key = "healing", value = 0.04, icon = "Interface\\Icons\\Spell_Nature_HealingWaveGreater", desc = "Strengthens restorative spells." },
                { name = "Restorative Surge", key = "regen", value = 0.18, icon = "Interface\\Icons\\Spell_Nature_Riptide", desc = "Adds steady health recovery." },
            },
            capstoneTalent = { name = "Riptide", icon = "Interface\\Icons\\Spell_Nature_Riptide", desc = "Unlocks a strong recurring heal." },
        },
    })

-- Apply after copied spells resolve so related spells keep their own behavior.
Data.CLASSES.SHAMAN.spellAdjustments = {
    HEALING_WAVE = { type = "heal", damage = 0, healOnCast = 0, healAmount = 19, cooldown = 5.5,
        perRank = { cooldownMult = 0.96 }, desc = "Restore health with a wave of healing water." },
    STORMSTRIKE = { primesLightning = true, desc = "Hitting an enemy empowers your next lightning cast within 8 seconds by 25%." },
    LIGHTNING_BOLT = { usesStormstrike = true },
    CHAIN_LIGHTNING = { usesStormstrike = true },
    LIGHTNING_MASTERY = { usesStormstrike = true },
}
