local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("MAGE", source, id, name, desc, changes)
end
Copy("ARCANE_MISSILES", "ARCANE_INTELLECT", "Arcane Intellect", "A free arcane blessing that sharpens spell power.", { icon = "Interface\\Icons\\Spell_Holy_MagicalSentry", type = "buff", cooldown = 22, buffDuration = 10, buffBonuses = { damage = 0.06 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("FROSTBOLT", "FROST_ARMOR", "Frost Armor", "A free frost ward that reduces incoming damage.", { icon = "Interface\\Icons\\Spell_Frost_FrostArmor02", type = "buff", cooldown = 20, buffDuration = 8, buffBonuses = { damageReduction = 0.06 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("ARCANE_MISSILES", "ARCANE_POWER", "Arcane Power", "Arcane capstone: greatly amplifies spell damage for a short time.", { icon = "Interface\\Icons\\Spell_Nature_Lightning", type = "buff", cooldown = 12, buffDuration = 5, buffBonuses = { damage = 0.28 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("FLAMESTRIKE", "COMBUSTION", "Combustion", "Fire capstone: a focused burst of guaranteed critical fire.", { icon = "Interface\\Icons\\Spell_Fire_SealOfFire", type = "projectile_nearest", cooldown = 2.0, damage = 55, speed = 390, size = 16, pierce = 3, count = 3, forceCrit = true, perRank = nil, rankExtras = nil })
Copy("FROST_NOVA", "ICE_BARRIER", "Ice Barrier", "Frost capstone: a replenishing barrier and point-blank frost burst.", { icon = "Interface\\Icons\\Spell_Ice_Lament", type = "shield", cooldown = 8, shieldAmount = 35, shieldDuration = 6, damage = 18 })
Copy("FIREBALL", "PYROBLAST_SPELL", "Pyroblast", "A slow, searing fireball that explodes in a blaze on impact.", { icon = "Interface\\Icons\\Spell_Fire_Fireball02", type = "pyroblast", cooldown = 2.8, damage = 58, speed = 290, count = 1, pierce = 1, size = 23, blastRadius = 68, color = { 1.0, 0.32, 0.06 }, perRank = { damage = 14, cooldownMult = 0.94, blastRadiusMult = 1.06 } })

Data.CLASSES.MAGE.startWeapon = "FIREBALL"
Data.CLASSES.MAGE.startWeapons = { "ARCANE_INTELLECT", "FIREBALL", "FROST_ARMOR" }
Data.ApplyClassProfile("MAGE",
    { strength = 8, agility = 12, stamina = 16, intellect = 25, spirit = 19 },
    "Ranged spellcaster who specializes in arcane force, fire burst, or frost control.",
    "Intellect fuels spell damage and mana; Stamina gives fragile casters room to survive.",
    {
        ARCANE = {
            roles = { "Ranged DPS" }, primaryAttribute = "intellect", damageType = "spell",
            statPriority = { "Intellect", "Spell Haste", "Critical Strike", "Stamina" },
            bonuses = { damage = 0.045, cooldown = 0.03, area = 0.025 },
            spellPool = { "ARCANE_MISSILES", "ARCANE_EXPLOSION", "FIRE_BLAST", "FIREBALL", "FROSTFIRE_BOLT" },
            capstoneSpells = { "ARCANE_POWER" },
            majorTalents = {
                { name = "Missile Barrage", key = "cooldown", value = 0.018, icon = "Interface\\Icons\\Spell_Nature_StarFall", desc = "Arcane volleys resolve more quickly." },
                { name = "Arcane Instability", key = "crit", value = 0.014, icon = "Interface\\Icons\\Spell_Holy_MagicalSentry", desc = "Arcane surges become more critical." },
                { name = "Presence of Mind", key = "damage", value = 0.035, icon = "Interface\\Icons\\Spell_Nature_EnchantArmor", desc = "Improves the impact of arcane spells." },
            },
            capstoneTalent = { name = "Arcane Power", icon = "Interface\\Icons\\Spell_Nature_Lightning", desc = "Unlocks a short, powerful spell damage surge." },
        },
        FIRE = {
            roles = { "Ranged DPS" }, primaryAttribute = "intellect", damageType = "spell",
            statPriority = { "Intellect", "Critical Strike", "Spell Damage", "Stamina" },
            bonuses = { damage = 0.07, crit = 0.018 },
            spellPool = { "FIREBALL", "FIRE_BLAST", "FLAMESTRIKE", "FROSTFIRE_BOLT", "ARCANE_MISSILES" }, bonusSpells = { "PYROBLAST_SPELL" },
            capstoneSpells = { "COMBUSTION" },
            majorTalents = {
                { name = "Hot Streak", key = "crit", value = 0.014, icon = "Interface\\Icons\\Ability_Mage_HotStreak", desc = "Fire spells gain a better chance to critically strike." },
                { name = "Incinerate", key = "damage", value = 0.03, icon = "Interface\\Icons\\Spell_Fire_Fireball02", desc = "Increases the damage of fire attacks." },
                { name = "Ignite", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Fire_Incinerate", desc = "Critical fire hits leave a stronger burn." },
            },
            capstoneTalent = { name = "Combustion", icon = "Interface\\Icons\\Spell_Fire_Fireball02", desc = "Unlocks a guaranteed critical fire burst." },
        },
        FROST = {
            roles = { "Ranged DPS", "Control" }, primaryAttribute = "intellect", damageType = "spell",
            statPriority = { "Intellect", "Spell Haste", "Stamina", "Critical Strike" },
            bonuses = { damage = 0.035, area = 0.04, damageReduction = 0.025 },
            spellPool = { "FROSTBOLT", "FROST_NOVA", "BLIZZARD", "CONE_OF_COLD", "FROSTFIRE_BOLT" },
            capstoneSpells = { "ICE_BARRIER" },
            majorTalents = {
                { name = "Fingers of Frost", key = "crit", value = 0.012, icon = "Interface\\Icons\\Ability_Mage_WintersGrasp", desc = "Frost control improves critical follow-up." },
                { name = "Winter's Chill", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Frost_FrostBolt02", desc = "Repeated frost attacks weaken targets." },
                { name = "Improved Blizzard", key = "area", value = 0.025, icon = "Interface\\Icons\\Spell_Frost_IceStorm", desc = "Widens the reach of frost storms." },
            },
            capstoneTalent = { name = "Ice Barrier", icon = "Interface\\Icons\\Spell_Ice_Lament", desc = "Unlocks a regenerating defensive barrier." },
        },
    })

-- Apply after copied spells resolve so related spells keep their own behavior.
Data.CLASSES.MAGE.spellAdjustments = {
    FROST_NOVA = { type = "nova", radius = 95, rootDuration = 2, cooldown = 5, rankExtras = {},
        desc = "Freeze nearby enemies in place for 2 seconds. Bosses take damage but resist the root." },
    CONE_OF_COLD = { type = "slash", radius = 118, arcWidth = 1.45, useFacing = true, slow = 0.55, rankExtras = {},
        desc = "Chill enemies in a cone in the direction you are facing." },
}
