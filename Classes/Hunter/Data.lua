local ADDON_NAME, NS = ...
local Data = NS.Data

-- Hunter class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.HUNTER = {
        id = "HUNTER", name = "Hunter", title = "Beastmaster",
        color = { 0.67, 0.83, 0.45 }, icon = "Interface\\Icons\\INV_Weapon_Bow_07",
        startWeapon = "RAPTOR_STRIKE",
        startWeapons = { "RAPTOR_STRIKE", "AUTO_SHOT" },
        starterBonuses = { pickup = 0.10 }, -- Track Beasts improves awareness and pickup range in the arena.
        spellPool = { "MULTISHOT", "AIMED_SHOT", "SERPENT_STING", "ARCANE_SHOT", "EXPLOSIVE_TRAP", "FROST_TRAP", "RAPTOR_STRIKE", "AUTO_SHOT", "CONCUSSIVE_SHOT", "WYVERN_STING", "WING_CLIP" },
        maxHP = 108, moveSpeed = 152, armor = 0, cooldownMult = 0.95, damageMult = 1.0, critChance = 0.08, pickupRadius = 90, regen = 0.1, xpMult = 1.0,
        summary = "A mobile ranged attacker with a loyal companion.",
    }

Data.WEAPONS.AUTO_SHOT = {
    id = "AUTO_SHOT", name = "Auto Shot", icon = "Interface\\Icons\\Ability_Whirlwind", color = { 0.55, 0.92, 0.45 },
    type = "projectile_nearest", cooldown = 1.45, damage = 14, speed = 400, count = 1, pierce = 1, size = 11,
    perRank = { damage = 4, cooldownMult = 0.94 },
    desc = "A steady, free bow shot at the nearest enemy.",
}

Data.CLASS_FOCI.HUNTER = {
        { id = "BEAST_MASTERY", name = "Beast Mastery", icon = "Interface\\Icons\\Ability_Hunter_BeastTaming", desc = "A steady companion's aim. +6% damage and +3% pickup range.", spellPool = { "MULTISHOT", "SERPENT_STING", "ARCANE_SHOT", "WYVERN_STING", "CONCUSSIVE_SHOT" }, bonuses = { damage = 0.06, pickup = 0.03 } },
        { id = "MARKSMANSHIP", name = "Marksmanship", icon = "Interface\\Icons\\Ability_Marksmanship", desc = "Long-range precision. +5% critical chance and +4% damage.", spellPool = { "AIMED_SHOT", "MULTISHOT", "ARCANE_SHOT", "SERPENT_STING", "CONCUSSIVE_SHOT" }, bonuses = { crit = 0.05, damage = 0.04 } },
        { id = "SURVIVAL", name = "Survival", icon = "Interface\\Icons\\Ability_Hunter_SurvivalInstincts", desc = "Traps and close-range tools. +5% movement speed and 3% damage reduction.", spellPool = { "WING_CLIP", "RAPTOR_STRIKE", "EXPLOSIVE_TRAP", "FROST_TRAP", "CONCUSSIVE_SHOT" }, bonuses = { moveSpeed = 0.05, damageReduction = 0.03 } },
    }

Data.WEAPONS.MULTISHOT = {
        id = "MULTISHOT", name = "Multi-Shot", icon = "Interface\\Icons\\Ability_UpgradeMoonGlaive", color = { 0.55, 0.92, 0.45 },
        type = "fan", cooldown = 1.30, damage = 15, speed = 390, count = 3, spread = 0.44, pierce = 1, size = 11,
        perRank = { damage = 4, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [3] = { pierce = 1 }, [4] = { count = 2 } },
        evolveWith = "CHEETAH", evolveTo = "VOLLEY",
        desc = "Fires a fan of razor arrows toward the closest target.",
    }

Data.WEAPONS.AIMED_SHOT = {
        id = "AIMED_SHOT", name = "Aimed Shot", icon = "Interface\\Icons\\INV_Spear_07", color = { 0.95, 0.85, 0.35 },
        type = "projectile_nearest", cooldown = 1.65, damage = 36, speed = 460, count = 1, pierce = 3, size = 13, forceCrit = true,
        perRank = { damage = 12, cooldownMult = 0.92 }, rankExtras = { [2] = { pierce = 1 }, [4] = { count = 1 } },
        evolveWith = "JUSTICE", evolveTo = "TRUESHOT_BARRAGE",
        desc = "High-velocity guaranteed-crit sniper shot with high pierce.",
    }

Data.WEAPONS.SERPENT_STING = {
        id = "SERPENT_STING", name = "Serpent Sting", icon = "Interface\\Icons\\Ability_Hunter_Quickshot", color = { 0.35, 0.92, 0.35 },
        type = "curse", cooldown = 1.35, damage = 12, targets = 3, duration = 3.5, range = 230,
        perRank = { damage = 4, cooldownMult = 0.92 }, rankExtras = { [2] = { targets = 1 }, [4] = { targets = 2 } },
        desc = "Poisons nearby enemies with rapid venom ticks.",
    }

Data.WEAPONS.ARCANE_SHOT = {
        id = "ARCANE_SHOT", name = "Arcane Shot", icon = "Interface\\Icons\\Ability_ImpalingBolt", color = { 0.72, 0.52, 1.0 },
        type = "homing", cooldown = 1.1, damage = 16, speed = 360, count = 2, size = 11,
        perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [4] = { count = 1 } },
        desc = "Fires seeking arcane arrows at enemies in range.",
    }

Data.WEAPONS.EXPLOSIVE_TRAP = {
        id = "EXPLOSIVE_TRAP", name = "Explosive Trap", icon = "Interface\\Icons\\Spell_Fire_SelfDestruct", color = { 1.0, 0.45, 0.12 },
        type = "totem", cooldown = 2.4, damage = 34, radius = 82, fuse = 0.85,
        perRank = { damage = 11, radiusMult = 1.09, cooldownMult = 0.91 },
        desc = "Drops a fiery trap that detonates in a wide blast.",
    }

Data.WEAPONS.FROST_TRAP = {
        id = "FROST_TRAP", name = "Frost Trap", icon = "Interface\\Icons\\Spell_Frost_FreezingBreath", color = { 0.45, 0.88, 1.0 },
        type = "zone", cooldown = 2.8, damage = 12, radius = 72, duration = 3.0, slow = 0.55, zones = 1,
        perRank = { damage = 4, radiusMult = 1.08, cooldownMult = 0.92 }, rankExtras = { [3] = { zones = 1 } },
        desc = "Creates a chilling slick that heavily slows and damages mobs.",
    }

Data.WEAPONS.RAPTOR_STRIKE = { id = "RAPTOR_STRIKE", name = "Raptor Strike", icon = "Interface\\Icons\\Ability_MeleeDamage", color = { 0.75, 0.6, 0.3 }, type = "slash", cooldown = 1.25, damage = 21, radius = 80, arcWidth = 1.5, perRank = { damage = 6, cooldownMult = 0.92, radiusMult = 1.07 }, desc = "Melee-range strike with raptor claws." }

Data.WEAPONS.CONCUSSIVE_SHOT = { id = "CONCUSSIVE_SHOT", name = "Concussive Shot", icon = "Interface\\Icons\\Spell_Frost_Stun", color = { 0.6, 0.8, 1.0 }, type = "projectile_nearest", cooldown = 1.5, damage = 17, speed = 350, count = 1, pierce = 1, size = 13, slow = 0.5, perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 } }, desc = "Shot that slows the target." }

Data.WEAPONS.WYVERN_STING = { id = "WYVERN_STING", name = "Wyvern Sting", icon = "Interface\\Icons\\INV_Spear_02", color = { 0.5, 0.9, 0.4 }, type = "curse", cooldown = 2.0, damage = 10, targets = 2, duration = 4.0, range = 210, perRank = { damage = 4, cooldownMult = 0.92 }, desc = "Venom that stings several foes over time." }

Data.EVOLUTIONS.VOLLEY = { id = "VOLLEY", from = "MULTISHOT", requires = "CHEETAH", name = "Rhok'delar, Longbow of the Ancient Keepers", icon = "Interface\\Icons\\INV_Weapon_Bow_07", color = { 0.40, 1.0, 0.55 }, type = "fan", cooldown = 0.72, damage = 30, speed = 460, count = 7, spread = 0.68, pierce = 3, size = 13, desc = "LEGENDARY: Rapid-fire 7-arrow piercing barrage!" }

Data.EVOLUTIONS.TRUESHOT_BARRAGE = { id = "TRUESHOT_BARRAGE", from = "AIMED_SHOT", requires = "JUSTICE", name = "Ashjre'thul, Crossbow of Smiting", icon = "Interface\\Icons\\INV_Weapon_Crossbow_10", color = { 1.0, 0.82, 0.25 }, type = "projectile_nearest", cooldown = 1.05, damage = 75, speed = 520, count = 3, pierce = 5, size = 16, forceCrit = true, desc = "LEGENDARY: Triple guaranteed-crit piercing sniper shots!" }

Data.CLASS_TALENTS.HUNTER = {
    { id = "BEAST_MASTERY", name = "Beast Mastery" },
    { id = "MARKSMANSHIP", name = "Marksmanship" },
    { id = "SURVIVAL", name = "Survival" },
}

Data.RegisterSpellCopy("HUNTER", "RAPTOR_STRIKE", "WING_CLIP", "Wing Clip", "A quick strike that slows nearby enemies.", { icon = "Interface\\Icons\\Ability_Rogue_Trip", cooldown = 1.35, damage = 18, radius = 76, arcWidth = 1.6, slow = 0.55, perRank = { damage = 6, cooldownMult = 0.93 } })
