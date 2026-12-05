local ADDON_NAME, NS = ...
local Data = NS.Data

-- Mage class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.MAGE = {
        id = "MAGE", name = "Mage", title = "Archmage",
        color = { 0.25, 0.78, 0.92 }, icon = "Interface\\Icons\\Spell_Fire_Fireball02",
        startWeapon = "FIREBALL",
        startWeapons = { "FIREBALL" },
        starterBonuses = { resourceMax = 20, armor = 1 }, -- Arcane Intellect; Frost Armor.
        spellPool = { "FIREBALL", "FROSTBOLT", "ARCANE_MISSILES", "BLIZZARD", "FROST_NOVA", "FLAMESTRIKE", "FIRE_BLAST", "ARCANE_EXPLOSION", "CONE_OF_COLD", "FROSTFIRE_BOLT" },
        maxHP = 95, moveSpeed = 134, armor = 0, cooldownMult = 0.86, damageMult = 1.15, critChance = 0.08, pickupRadius = 62, regen = 0.0, xpMult = 1.0,
        summary = "A ranged caster of arcane, fire, and frost magic.",
    }

Data.CLASS_FOCI.MAGE = {
        { id = "ARCANE", name = "Arcane", icon = "Interface\\Icons\\Spell_Holy_MagicalSentry", desc = "Mastery of arcane force. -6% cooldowns and +5% area size.", spellPool = { "ARCANE_MISSILES", "ARCANE_EXPLOSION", "FIRE_BLAST", "FIREBALL", "FROSTFIRE_BOLT" }, bonuses = { cooldown = 0.06, area = 0.05 } },
        { id = "FIRE", name = "Fire", icon = "Interface\\Icons\\Spell_Fire_Fireball02", desc = "Explosive flame magic. +8% damage and +2% critical chance.", spellPool = { "FIREBALL", "FIRE_BLAST", "FLAMESTRIKE", "FROSTFIRE_BOLT", "ARCANE_MISSILES" }, bonuses = { damage = 0.08, crit = 0.02 } },
        { id = "FROST", name = "Frost", icon = "Interface\\Icons\\Spell_Frost_FrostBolt02", desc = "Chilling control magic. +5% area size and 3% damage reduction.", spellPool = { "FROSTBOLT", "FROST_NOVA", "BLIZZARD", "CONE_OF_COLD", "FROSTFIRE_BOLT" }, bonuses = { area = 0.05, damageReduction = 0.03 } },
    }

Data.WEAPONS.FIREBALL = {
        id = "FIREBALL", name = "Fireball", icon = "Interface\\Icons\\Spell_Fire_FlameBolt", color = { 1.0, 0.42, 0.12 },
        type = "projectile_nearest", cooldown = 1.25, damage = 23, speed = 325, count = 1, pierce = 1, size = 14,
        perRank = { damage = 7, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [3] = { pierce = 1 }, [4] = { count = 1 } },
        evolveWith = "INTELLECT", evolveTo = "PYROBLAST",
        desc = "Hurls fiery bolts at the nearest enemy.",
    }

Data.WEAPONS.FROSTBOLT = {
        id = "FROSTBOLT", name = "Frostbolt", icon = "Interface\\Icons\\Spell_Frost_FrostBolt02", color = { 0.35, 0.85, 1.0 },
        type = "projectile_nearest", cooldown = 1.15, damage = 18, speed = 340, count = 1, pierce = 1, size = 13, slow = 0.45,
        perRank = { damage = 6, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [4] = { count = 1, pierce = 1 } },
        evolveWith = "MOON_IDOL", evolveTo = "GLACIAL_SPIKE",
        desc = "Launches chilling frostbolts that slow enemies by 45%.",
    }

Data.WEAPONS.ARCANE_MISSILES = {
        id = "ARCANE_MISSILES", name = "Arcane Missiles", icon = "Interface\\Icons\\Spell_Nature_StarFall", color = { 0.85, 0.48, 1.0 },
        type = "homing", cooldown = 1.15, damage = 14, speed = 300, count = 2, size = 11,
        perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [4] = { count = 1 }, [5] = { count = 1 } },
        desc = "Fires homing arcane bolts that seek out enemies.",
    }

Data.WEAPONS.BLIZZARD = {
        id = "BLIZZARD", name = "Blizzard", icon = "Interface\\Icons\\Spell_Frost_IceStorm", color = { 0.45, 0.88, 1.0 },
        type = "zone", cooldown = 2.7, damage = 14, radius = 66, duration = 2.6, slow = 0.42, zones = 1,
        perRank = { damage = 5, radiusMult = 1.08, cooldownMult = 0.93 }, rankExtras = { [3] = { zones = 1 }, [5] = { zones = 1 } },
        desc = "Calls down icy storms that damage and slow foes.",
    }

Data.WEAPONS.FROST_NOVA = {
        id = "FROST_NOVA", name = "Frost Nova", icon = "Interface\\Icons\\Spell_Frost_FrostNova", color = { 0.55, 0.92, 1.0 },
        type = "ring", cooldown = 2.1, damage = 16, speed = 310, count = 8, pierce = 2, size = 11, slow = 0.60,
        perRank = { damage = 6, cooldownMult = 0.91 }, rankExtras = { [2] = { count = 2 }, [4] = { count = 4 } },
        desc = "Blasts freezing shards outward, heavily chilling enemies.",
    }

Data.WEAPONS.FLAMESTRIKE = {
        id = "FLAMESTRIKE", name = "Flamestrike", icon = "Interface\\Icons\\Spell_Fire_SelfDestruct", color = { 1.0, 0.35, 0.10 },
        type = "meteor", cooldown = 1.85, damage = 26, radius = 56, count = 2,
        perRank = { damage = 8, radiusMult = 1.08, cooldownMult = 0.93 }, rankExtras = { [3] = { count = 1 }, [5] = { count = 1 } },
        desc = "Calls down pillars of flame on random enemy packs.",
    }

Data.WEAPONS.ARCANE_EXPLOSION = { id = "ARCANE_EXPLOSION", name = "Arcane Explosion", icon = "Interface\\Icons\\Spell_Nature_WispSplode", color = { 0.7, 0.5, 1.0 }, type = "aura", cooldown = 1.9, damage = 18, radius = 78, perRank = { damage = 6, radiusMult = 1.08, cooldownMult = 0.92 }, desc = "Arcane blast erupting around you." }

Data.WEAPONS.CONE_OF_COLD = { id = "CONE_OF_COLD", name = "Cone of Cold", icon = "Interface\\Icons\\Spell_Frost_Glacier", color = { 0.55, 0.92, 1.0 }, type = "fan", cooldown = 1.7, damage = 16, speed = 340, count = 5, spread = 0.8, pierce = 2, size = 12, perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 } }, desc = "Cone of frost bolts that chill everything caught in it." }

Data.EVOLUTIONS.PYROBLAST = { id = "PYROBLAST", from = "FIREBALL", requires = "INTELLECT", name = "Azuresong Mageblade", icon = "Interface\\Icons\\INV_Sword_62", color = { 1.0, 0.32, 0.05 }, type = "pyroblast", cooldown = 1.0, damage = 66, speed = 320, count = 2, blastRadius = 66, size = 20, desc = "LEGENDARY: Huge molten boulders that detonate in wide fiery blasts!" }

Data.EVOLUTIONS.GLACIAL_SPIKE = { id = "GLACIAL_SPIKE", from = "FROSTBOLT", requires = "MOON_IDOL", name = "Staff of the Shadow Flame", icon = "Interface\\Icons\\INV_Staff_30", color = { 0.35, 0.92, 1.0 }, type = "projectile_nearest", cooldown = 0.85, damage = 58, speed = 420, count = 3, pierce = 4, size = 18, slow = 0.65, desc = "LEGENDARY: Triple piercing ice lances that freeze packs!" }

Data.CLASS_TALENTS.MAGE = {
    { id = "ARCANE", name = "Arcane" },
    { id = "FIRE", name = "Fire" },
    { id = "FROST", name = "Frost" },
}

Data.RegisterSpellCopy("MAGE", "FIREBALL", "FIRE_BLAST", "Fire Blast", "An instant burst of fire against the nearest enemy.", { icon = "Interface\\Icons\\Spell_Fire_Fireball", cooldown = 0.95, damage = 30, speed = 460, count = 1, pierce = 1, size = 15, perRank = { damage = 9, cooldownMult = 0.93 } })

Data.RegisterSpellCopy("MAGE", "FIREBALL", "FROSTFIRE_BOLT", "Frostfire Bolt", "A WoW Forever bolt of mixed frost and fire that slows its target.", { icon = "Interface\\Icons\\Ability_Mage_FrostfireBolt", cooldown = 1.35, damage = 28, speed = 330, slow = 0.40, perRank = { damage = 8, cooldownMult = 0.93 } })
