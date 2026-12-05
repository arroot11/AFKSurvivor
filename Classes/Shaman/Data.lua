local ADDON_NAME, NS = ...
local Data = NS.Data

-- Shaman class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.SHAMAN = {
        id = "SHAMAN", name = "Shaman", title = "Stormcaller",
        color = { 0.0, 0.44, 0.87 }, icon = "Interface\\Icons\\Spell_Nature_ChainLightning",
        startWeapon = "LIGHTNING_BOLT",
        startWeapons = { "LIGHTNING_BOLT", "HEALING_WAVE" },
        starterBonuses = { damage = 0.04 }, -- Rockbiter Weapon adds a small weapon-damage bonus.
        spellPool = { "LIGHTNING_BOLT", "CHAIN_LIGHTNING", "FIRE_NOVA_TOTEM", "EARTH_SHOCK", "LIGHTNING_SHIELD", "SEARING_TOTEM", "MAGMA_TOTEM", "STORMSTRIKE", "FLAME_SHOCK", "HEALING_WAVE" },
        maxHP = 114, moveSpeed = 138, armor = 1, cooldownMult = 0.92, damageMult = 1.08, critChance = 0.07, pickupRadius = 66, regen = 0.4, xpMult = 1.0,
        summary = "A versatile fighter who commands elemental magic.",
    }

Data.CLASS_FOCI.SHAMAN = {
        { id = "ELEMENTAL", name = "Elemental", icon = "Interface\\Icons\\Spell_Nature_Lightning", desc = "Lightning and elemental force. +5% damage and +5% area size.", spellPool = { "CHAIN_LIGHTNING", "LIGHTNING_BOLT", "EARTH_SHOCK", "FLAME_SHOCK", "FIRE_NOVA_TOTEM" }, bonuses = { damage = 0.05, area = 0.05 } },
        { id = "ENHANCEMENT", name = "Enhancement", icon = "Interface\\Icons\\Spell_Nature_Stormstrike", desc = "Weapon strikes and totems. +6% damage and +3% movement speed.", spellPool = { "STORMSTRIKE", "EARTH_SHOCK", "LIGHTNING_SHIELD", "SEARING_TOTEM", "MAGMA_TOTEM" }, bonuses = { damage = 0.06, moveSpeed = 0.03 } },
        { id = "RESTORATION", name = "Restoration", icon = "Interface\\Icons\\Spell_Nature_HealingWaveGreater", desc = "Restorative nature magic. +0.8 HP/s regeneration.", spellPool = { "HEALING_WAVE", "LIGHTNING_SHIELD", "SEARING_TOTEM", "MAGMA_TOTEM", "CHAIN_LIGHTNING" }, bonuses = { regen = 0.8 } },
    }

Data.WEAPONS.CHAIN_LIGHTNING = {
        id = "CHAIN_LIGHTNING", name = "Chain Lightning", icon = "Interface\\Icons\\Spell_Nature_ChainLightning", color = { 0.35, 0.78, 1.0 },
        type = "chain", cooldown = 1.70, damage = 21, bounces = 3, range = 180, bounceRange = 135,
        perRank = { damage = 7, cooldownMult = 0.92 }, rankExtras = { [2] = { bounces = 1 }, [4] = { bounces = 2 } },
        evolveWith = "MAGNET", evolveTo = "THUNDERFURY",
        desc = "Shocks an enemy and arcs across nearby targets.",
    }

Data.WEAPONS.FIRE_NOVA_TOTEM = {
        id = "FIRE_NOVA_TOTEM", name = "Fire Nova", icon = "Interface\\Icons\\Spell_Fire_SealOfFire", color = { 1.0, 0.45, 0.15 },
        type = "totem", cooldown = 2.4, damage = 36, radius = 86, fuse = 0.90,
        perRank = { damage = 12, radiusMult = 1.09, cooldownMult = 0.90 },
        evolveWith = "MIGHT", evolveTo = "EARTHSHAKER",
        desc = "Drops a totem that erupts in a massive fiery nova.",
    }

Data.WEAPONS.LIGHTNING_BOLT = {
        id = "LIGHTNING_BOLT", name = "Lightning Bolt", icon = "Interface\\Icons\\Spell_Nature_Lightning", color = { 0.32, 0.85, 1.0 },
        type = "projectile_nearest", cooldown = 1.1, damage = 20, speed = 380, count = 1, pierce = 1, size = 12,
        perRank = { damage = 6, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [4] = { count = 1, pierce = 1 } },
        desc = "Casts fast Nature lightning bolts at the closest enemy.",
    }

Data.WEAPONS.EARTH_SHOCK = {
        id = "EARTH_SHOCK", name = "Earth Shock", icon = "Interface\\Icons\\Spell_Nature_EarthShock", color = { 0.75, 0.58, 0.32 },
        type = "ring", cooldown = 1.9, damage = 17, speed = 300, count = 8, pierce = 2, size = 11, slow = 0.40,
        perRank = { damage = 6, cooldownMult = 0.92 }, rankExtras = { [3] = { count = 2 }, [5] = { count = 2 } },
        desc = "Releases seismic shards in all directions that slow enemies.",
    }

Data.WEAPONS.LIGHTNING_SHIELD = {
        id = "LIGHTNING_SHIELD", name = "Lightning Shield", icon = "Interface\\Icons\\Spell_Nature_LightningShield", color = { 0.35, 0.82, 1.0 },
        type = "orbit", cooldown = 0.1, damage = 15, radius = 62, blades = 3, spinSpeed = 3.6, hitInterval = 0.42, size = 15,
        perRank = { damage = 5, radiusMult = 1.07, spinMult = 1.08 }, rankExtras = { [3] = { blades = 1 }, [5] = { blades = 1 } },
        desc = "Lightning orbs orbit around you, zapping nearby mobs.",
    }

Data.WEAPONS.STORMSTRIKE = { id = "STORMSTRIKE", name = "Stormstrike", icon = "Interface\\Icons\\Ability_Shaman_Stormstrike", color = { 0.45, 0.8, 1.0 }, type = "slash", cooldown = 1.3, damage = 22, radius = 82, arcWidth = 1.7, perRank = { damage = 7, cooldownMult = 0.92, radiusMult = 1.06 }, desc = "Storm-charged strike sweeping forward." }

Data.WEAPONS.FLAME_SHOCK = { id = "FLAME_SHOCK", name = "Flame Shock", icon = "Interface\\Icons\\Spell_Fire_FlameShock", color = { 1.0, 0.5, 0.2 }, type = "curse", cooldown = 1.5, damage = 12, targets = 3, duration = 3.5, range = 220, perRank = { damage = 5, cooldownMult = 0.92 }, desc = "Burning shock that spreads fire over time." }

Data.WEAPONS.HEALING_WAVE = { id = "HEALING_WAVE", name = "Healing Wave", icon = "Interface\\Icons\\Spell_Nature_MagicImmunity", color = { 0.4, 1.0, 0.6 }, type = "projectile_nearest", cooldown = 1.9, damage = 16, speed = 320, count = 1, pierce = 1, size = 14, healOnCast = 2, perRank = { damage = 5, cooldownMult = 0.92 }, desc = "Healing wave bolt that restores you on cast." }

Data.EVOLUTIONS.THUNDERFURY = { id = "THUNDERFURY", from = "CHAIN_LIGHTNING", requires = "MAGNET", name = "Lok'amir il Romathis", icon = "Interface\\Icons\\INV_Mace_27", color = { 0.30, 0.92, 1.0 }, type = "chain", cooldown = 0.82, damage = 48, bounces = 8, range = 240, bounceRange = 175, desc = "LEGENDARY: Blessed Blade unleashes 8-target lightning!" }

Data.EVOLUTIONS.EARTHSHAKER = { id = "EARTHSHAKER", from = "FIRE_NOVA_TOTEM", requires = "MIGHT", name = "Earthshaker", icon = "Interface\\Icons\\INV_Mace_04", color = { 1.0, 0.42, 0.12 }, type = "totem", cooldown = 1.25, damage = 85, radius = 135, fuse = 0.65, desc = "LEGENDARY: Rapid colossal molten totem eruptions!" }

Data.CLASS_TALENTS.SHAMAN = {
    { id = "ELEMENTAL", name = "Elemental" },
    { id = "ENHANCEMENT", name = "Enhancement" },
    { id = "RESTORATION", name = "Restoration" },
}

Data.RegisterSpellCopy("SHAMAN", "FIRE_NOVA_TOTEM", "SEARING_TOTEM", "Searing Totem", "Places a totem that fires searing bolts at nearby enemies.", { icon = "Interface\\Icons\\Spell_Fire_SearingTotem", type = "totem", cooldown = 2.0, damage = 30, radius = 72, fuse = 0.45, perRank = { damage = 9, radiusMult = 1.07, cooldownMult = 0.93 } })

Data.RegisterSpellCopy("SHAMAN", "FIRE_NOVA_TOTEM", "MAGMA_TOTEM", "Magma Totem", "Places a totem that erupts in a burst of magma.", { icon = "Interface\\Icons\\Spell_Fire_SelfDestruct", type = "totem", cooldown = 2.25, damage = 42, radius = 88, fuse = 0.75, perRank = { damage = 12, radiusMult = 1.08, cooldownMult = 0.93 } })
