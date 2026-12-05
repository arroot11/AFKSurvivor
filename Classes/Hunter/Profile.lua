local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("HUNTER", source, id, name, desc, changes)
end
Copy("AUTO_SHOT", "TRACK_BEASTS", "Track Beasts", "A free hunting instinct that improves pickup range.", { icon = "Interface\\Icons\\Ability_Tracking", type = "buff", cooldown = 26, buffDuration = 14, buffBonuses = { pickup = 0.12 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("AUTO_SHOT", "BESTIAL_WRATH", "Bestial Wrath", "Beast Mastery capstone: empower your companion's assault.", { icon = "Interface\\Icons\\Ability_Druid_FerociousBite", type = "buff", cooldown = 12, buffDuration = 6, buffBonuses = { damage = 0.22 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("AIMED_SHOT", "SNIPER_SHOT", "Sniper Shot", "Marksmanship capstone: a long-range guaranteed critical shot.", { icon = "Interface\\Icons\\hunter_pvp_snipershot", cooldown = 2.4, damage = 74, pierce = 5, forceCrit = true, perRank = nil, rankExtras = nil })
Copy("RAPTOR_STRIKE", "LACERATING_STRIKES", "Lacerating Strikes", "Survival capstone: a wide strike that opens a deep wound.", { type = "slash", cooldown = 2.0, damage = 48, radius = 104, arcWidth = 2.1, perRank = nil, rankExtras = nil })
Copy("MULTISHOT", "RAIN_OF_ARROWS", "Volley", "A rain of arrows peppers an area and slows enemies caught beneath it.", { icon = "Interface\\Icons\\Ability_Marksmanship", type = "zone", cooldown = 3.0, damage = 16, radius = 76, duration = 2.4, slow = 0.82, zones = 1, color = { 0.88, 0.72, 0.32 }, perRank = { damage = 6, radiusMult = 1.06, cooldownMult = 0.95 } })

Data.CLASSES.HUNTER.startWeapon = "AUTO_SHOT"
Data.CLASSES.HUNTER.startWeapons = { "AUTO_SHOT", "RAPTOR_STRIKE", "TRACK_BEASTS" }
Data.ApplyClassProfile("HUNTER",
    { strength = 15, agility = 24, stamina = 19, intellect = 12, spirit = 14 },
    "Mobile ranged hunter with beast, precision, and survival specializations.",
    "Agility drives ranged precision and avoidance; a companion adds pressure in Beast Mastery.",
    {
        BEAST_MASTERY = {
            roles = { "Ranged DPS", "Pet" }, primaryAttribute = "agility", damageType = "physical",
            statPriority = { "Agility", "Pet Damage", "Critical Strike", "Stamina" },
            bonuses = { damage = 0.045, pickup = 0.035 },
            spellPool = { "MULTISHOT", "SERPENT_STING", "ARCANE_SHOT", "WYVERN_STING", "CONCUSSIVE_SHOT", "AUTO_SHOT" },
            capstoneSpells = { "BESTIAL_WRATH" },
            majorTalents = {
                { name = "Bestial Discipline", key = "cooldown", value = 0.018, icon = "Interface\\Icons\\Ability_Hunter_BeastTaming", desc = "Keeps companion techniques ready." },
                { name = "Ferocity", key = "crit", value = 0.012, icon = "Interface\\Icons\\Ability_Druid_Swipe", desc = "Companion attacks become more ferocious." },
                { name = "Spirit Bond", key = "regen", value = 0.18, icon = "Interface\\Icons\\Ability_Hunter_MendPet", desc = "The hunter and companion share steady recovery." },
            },
            capstoneTalent = { name = "Bestial Wrath", icon = "Interface\\Icons\\Ability_Druid_Maul", desc = "Unlocks a brief empowered assault." },
        },
        MARKSMANSHIP = {
            roles = { "Ranged DPS" }, primaryAttribute = "agility", damageType = "physical",
            statPriority = { "Agility", "Critical Strike", "Ranged Damage", "Stamina" },
            bonuses = { damage = 0.045, crit = 0.035 },
            spellPool = { "AIMED_SHOT", "MULTISHOT", "ARCANE_SHOT", "SERPENT_STING", "CONCUSSIVE_SHOT" }, bonusSpells = { "RAIN_OF_ARROWS" },
            capstoneSpells = { "SNIPER_SHOT" },
            majorTalents = {
                { name = "Lone Wolf", key = "damage", value = 0.025, icon = "Interface\\Icons\\Ability_Hunter_SniperShot", desc = "Improves the hunter's own ranged damage." },
                { name = "Careful Aim", key = "crit", value = 0.014, icon = "Interface\\Icons\\Ability_Hunter_AimedShot", desc = "Rewards deliberate, accurate attacks." },
                { name = "Barrage", key = "area", value = 0.025, icon = "Interface\\Icons\\Ability_UpgradeMoonGlaive", desc = "Improves the reach of multi-shot volleys." },
            },
            capstoneTalent = { name = "Sniper Shot", icon = "Interface\\Icons\\INV_Spear_07", desc = "Unlocks a piercing guaranteed critical shot." },
        },
        SURVIVAL = {
            roles = { "Ranged DPS", "Control" }, primaryAttribute = "agility", damageType = "physical",
            statPriority = { "Agility", "Stamina", "Critical Strike", "Damage Reduction" },
            bonuses = { moveSpeed = 0.035, damageReduction = 0.025 },
            spellPool = { "WING_CLIP", "RAPTOR_STRIKE", "EXPLOSIVE_TRAP", "FROST_TRAP", "CONCUSSIVE_SHOT" },
            capstoneSpells = { "LACERATING_STRIKES" },
            majorTalents = {
                { name = "Mine!", key = "damage", value = 0.025, icon = "Interface\\Icons\\Spell_Fire_SelfDestruct", desc = "Improves the impact of trap effects." },
                { name = "Strider Kick", key = "moveSpeed", value = 0.018, icon = "Interface\\Icons\\Ability_Hunter_Pet_TallStrider", desc = "Keeps the hunter moving through danger." },
                { name = "Savage Strikes", key = "crit", value = 0.012, icon = "Interface\\Icons\\Ability_Rogue_Ambush", desc = "Close-range attacks are more likely to crit." },
            },
            capstoneTalent = { name = "Lacerating Strikes", icon = "Interface\\Icons\\Ability_Hunter_SurvivalInstincts", desc = "Unlocks a heavy wound-opening strike." },
        },
    })

-- Apply after copied spells resolve so related spells keep their own behavior.
Data.CLASSES.HUNTER.spellAdjustments = {
    AIMED_SHOT = { castTime = 2, desc = "Take two seconds to aim, then fire a piercing critical shot." },
    EXPLOSIVE_TRAP = { targetedTrap = true, desc = "Lay a trap at the nearest enemy's position. It explodes after a short fuse." },
}
