local ADDON_NAME, NS = ...
local Data = NS.Data

-- Warlock class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.WARLOCK = {
        id = "WARLOCK", name = "Warlock", title = "Demonologist",
        color = { 0.53, 0.53, 0.93 }, icon = "Interface\\Icons\\Spell_Shadow_ShadowBolt",
        startWeapon = "SHADOW_BOLT",
        startWeapons = { "SHADOW_BOLT", "IMMOLATE", "SUMMON_IMP" },
        starterBonuses = { armor = 1, regen = 0.2 }, -- Demon Skin; Summon Imp attacks automatically during a run.
        spellPool = { "SHADOW_BOLT", "RAIN_OF_FIRE", "CORRUPTION", "SOUL_FIRE", "HELLFIRE", "IMMOLATE", "SUMMON_IMP", "BANE_OF_AGONY", "SEARING_PAIN", "DRAIN_LIFE" },
        maxHP = 115, moveSpeed = 130, armor = 0, cooldownMult = 0.95, damageMult = 1.18, critChance = 0.07, pickupRadius = 64, regen = 0.3, xpMult = 1.0,
        summary = "A high-damage caster of shadow and fel fire.",
    }

Data.WEAPONS.SUMMON_IMP = {
    id = "SUMMON_IMP", name = "Summon Imp", icon = "Interface\\Icons\\Spell_Shadow_SummonImp", color = { 0.76, 0.35, 0.95 },
    type = "homing", cooldown = 2.0, damage = 13, speed = 290, count = 1, size = 12, projectileIcon = "Interface\\Icons\\Spell_Shadow_ShadowBolt",
    perRank = { damage = 4, cooldownMult = 0.94 },
    desc = "Your summoned imp fires a free shadow bolt at a nearby enemy.",
}

Data.CLASS_FOCI.WARLOCK = {
        { id = "AFFLICTION", name = "Affliction", icon = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras", desc = "Curses that wear enemies down. +5% damage and +0.4 HP/s regeneration.", spellPool = { "CORRUPTION", "BANE_OF_AGONY", "DRAIN_LIFE", "SHADOW_BOLT", "IMMOLATE" }, bonuses = { damage = 0.05, regen = 0.4 } },
        { id = "DEMONOLOGY", name = "Demonology", icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis", desc = "Demonic resilience. +15 max health, +1 armor, and 3% damage reduction.", spellPool = { "SHADOW_BOLT", "DRAIN_LIFE", "CORRUPTION", "HELLFIRE", "SOUL_FIRE" }, bonuses = { maxHP = 15, armor = 1, damageReduction = 0.03 } },
        { id = "DESTRUCTION", name = "Destruction", icon = "Interface\\Icons\\Spell_Shadow_RainOfFire", desc = "Direct fire and shadow blasts. +8% damage and +2% critical chance.", spellPool = { "SOUL_FIRE", "SHADOW_BOLT", "IMMOLATE", "RAIN_OF_FIRE", "SEARING_PAIN" }, bonuses = { damage = 0.08, crit = 0.02 } },
    }

Data.WEAPONS.SHADOW_BOLT = {
        id = "SHADOW_BOLT", name = "Shadow Bolt", icon = "Interface\\Icons\\Spell_Shadow_ShadowBolt", color = { 0.62, 0.28, 0.96 },
        type = "projectile_nearest", cooldown = 1.30, damage = 28, speed = 310, count = 1, pierce = 2, size = 15,
        perRank = { damage = 9, cooldownMult = 0.92 }, rankExtras = { [2] = { pierce = 1 }, [3] = { count = 1 }, [5] = { count = 1 } },
        evolveWith = "JUSTICE", evolveTo = "CHAOS_VOLLEY",
        desc = "Fires heavy piercing Shadow Bolts at nearby foes.",
    }

Data.WEAPONS.RAIN_OF_FIRE = {
        id = "RAIN_OF_FIRE", name = "Rain of Fire", icon = "Interface\\Icons\\Spell_Shadow_RainOfFire", color = { 0.95, 0.38, 0.12 },
        type = "zone", cooldown = 2.6, damage = 16, radius = 68, duration = 2.6, slow = 0.20, zones = 1,
        perRank = { damage = 6, radiusMult = 1.09, cooldownMult = 0.92 }, rankExtras = { [3] = { zones = 1 }, [5] = { zones = 1 } },
        evolveWith = "MOON_IDOL", evolveTo = "CATACLYSM",
        desc = "Calls down fel firestorms onto enemy packs.",
    }

Data.WEAPONS.CORRUPTION = {
        id = "CORRUPTION", name = "Corruption", icon = "Interface\\Icons\\Spell_Shadow_AbominationExplosion", color = { 0.68, 0.22, 0.85 },
        type = "curse", cooldown = 1.35, damage = 14, targets = 3, duration = 3.4, range = 220,
        perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { targets = 1 }, [4] = { targets = 2 } },
        desc = "Corrupts enemies with relentless shadow damage over time.",
    }

Data.WEAPONS.SOUL_FIRE = {
        id = "SOUL_FIRE", name = "Soul Fire", icon = "Interface\\Icons\\Spell_Fire_Fireball02", color = { 1.0, 0.45, 0.15 },
        type = "homing", cooldown = 1.45, damage = 20, speed = 285, count = 2, size = 13,
        perRank = { damage = 7, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [4] = { count = 1 } },
        desc = "Launches homing soul-embers that hunt down targets.",
    }

Data.WEAPONS.HELLFIRE = {
        id = "HELLFIRE", name = "Hellfire", icon = "Interface\\Icons\\Spell_Fire_Incinerate", color = { 1.0, 0.32, 0.08 },
        type = "aura", cooldown = 0.8, damage = 14, radius = 74,
        perRank = { damage = 5, radiusMult = 1.09, cooldownMult = 0.92 },
        desc = "Surrounds you in blazing fel fire, scorching nearby enemies.",
    }

Data.WEAPONS.IMMOLATE = {
        id = "IMMOLATE", name = "Immolate", icon = "Interface\\Icons\\Spell_Fire_Immolation", color = { 1.0, 0.52, 0.12 },
        type = "meteor", cooldown = 1.75, damage = 25, radius = 52, count = 2,
        perRank = { damage = 8, radiusMult = 1.07, cooldownMult = 0.92 }, rankExtras = { [3] = { count = 1 }, [5] = { count = 1 } },
        desc = "Detonates fiery blasts beneath random enemies.",
    }

Data.WEAPONS.SEARING_PAIN = { id = "SEARING_PAIN", name = "Searing Pain", icon = "Interface\\Icons\\Spell_Fire_SoulBurn", color = { 1.0, 0.45, 0.2 }, type = "projectile_nearest", cooldown = 1.25, damage = 22, speed = 330, count = 1, pierce = 1, size = 13, perRank = { damage = 7, cooldownMult = 0.92 }, desc = "Searing bolt at the nearest enemy." }

Data.WEAPONS.DRAIN_LIFE = { id = "DRAIN_LIFE", name = "Drain Life", icon = "Interface\\Icons\\Spell_Shadow_LifeDrain02", color = { 0.55, 0.2, 0.7 }, type = "curse", cooldown = 2.0, damage = 9, targets = 2, duration = 4.0, range = 200, healOnCast = 1, perRank = { damage = 4, cooldownMult = 0.92 }, desc = "Drains foes and heals you." }

Data.EVOLUTIONS.CHAOS_VOLLEY = { id = "CHAOS_VOLLEY", from = "SHADOW_BOLT", requires = "JUSTICE", name = "Atiesh, Greatstaff of the Guardian", icon = "Interface\\Icons\\INV_Staff_13", color = { 0.32, 0.95, 0.45 }, type = "projectile_nearest", cooldown = 0.92, damage = 60, speed = 360, count = 4, pierce = 4, size = 18, desc = "LEGENDARY: Quadruple piercing fel-shadow bolts!" }

Data.EVOLUTIONS.CATACLYSM = { id = "CATACLYSM", from = "RAIN_OF_FIRE", requires = "MOON_IDOL", name = "Staff of the Ruins", icon = "Interface\\Icons\\INV_Staff_07", color = { 1.0, 0.32, 0.08 }, type = "zone", cooldown = 1.65, damage = 38, radius = 105, duration = 3.2, slow = 0.35, zones = 3, desc = "LEGENDARY: Triple wide volcanic firestorms!" }

Data.CLASS_TALENTS.WARLOCK = {
    { id = "AFFLICTION", name = "Affliction" },
    { id = "DEMONOLOGY", name = "Demonology" },
    { id = "DESTRUCTION", name = "Destruction" },
}

Data.RegisterSpellCopy("WARLOCK", "DRAIN_LIFE", "BANE_OF_AGONY", "Bane of Agony", "A WoW Forever bane that afflicts several foes with shadow damage.", { icon = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras", cooldown = 1.5, damage = 14, targets = 3, duration = 4.5, range = 230, healOnCast = 0, perRank = { damage = 5, cooldownMult = 0.92 } })
