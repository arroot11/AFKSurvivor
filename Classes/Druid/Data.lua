local ADDON_NAME, NS = ...
local Data = NS.Data

-- Druid class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.DRUID = {
        id = "DRUID", name = "Druid", title = "Archdruid",
        color = { 1.0, 0.49, 0.04 }, icon = "Interface\\Icons\\Spell_Nature_StarFall",
        startWeapon = "WRATH",
        startWeapons = { "WRATH", "HEALING_TOUCH" },
        starterBonuses = { armor = 1, regen = 0.25 }, -- Class baseline bonuses, separate from the free starter spells.
        spellPool = { "INSECT_SWARM", "SWIPE", "MOONFIRE", "WRATH", "HEALING_TOUCH", "HURRICANE", "THORNS", "ENTANGLING_ROOTS", "REGROWTH", "FAERIE_FIRE", "LACERATE" },
        maxHP = 118, moveSpeed = 140, armor = 1, cooldownMult = 0.93, damageMult = 1.05, critChance = 0.06, pickupRadius = 70, regen = 0.8, xpMult = 1.0,
        summary = "An adaptable nature caster and shapeshifter.",
    }

Data.WEAPONS.HEALING_TOUCH = {
    id = "HEALING_TOUCH", name = "Healing Touch", icon = "Interface\\Icons\\Spell_Nature_HealingTouch", color = { 0.45, 1.0, 0.55 },
    type = "heal", cooldown = 7.5, damage = 0, healAmount = 24,
    perRank = { cooldownMult = 0.95 },
    desc = "A direct nature heal that restores a large amount of your health.",
}

Data.CLASS_FOCI.DRUID = {
        { id = "BALANCE", name = "Balance", icon = "Interface\\Icons\\Spell_Nature_StarFall", desc = "Balance moonfire with nature magic. +5% damage and +5% XP.", spellPool = { "WRATH", "MOONFIRE", "INSECT_SWARM", "HURRICANE", "FAERIE_FIRE" }, bonuses = { damage = 0.05, xp = 0.05 } },
        { id = "FERAL", name = "Feral", icon = "Interface\\Icons\\Ability_Druid_Maul", desc = "Bear-form toughness. +20 max health, +1 armor, and 8% damage reduction.", spellPool = { "SWIPE", "LACERATE", "THORNS", "FAERIE_FIRE", "ENTANGLING_ROOTS" }, bonuses = { maxHP = 20, armor = 1, damageReduction = 0.08 } },
        { id = "RESTORATION", name = "Restoration", icon = "Interface\\Icons\\Spell_Nature_ResistNature", desc = "Renewal and steady recovery. +1 HP/s regeneration.", spellPool = { "REGROWTH", "THORNS", "MOONFIRE", "ENTANGLING_ROOTS", "FAERIE_FIRE" }, bonuses = { regen = 1.0 } },
    }

Data.WEAPONS.SWIPE = {
        id = "SWIPE", name = "Swipe", icon = "Interface\\Icons\\INV_Misc_MonsterClaw_03", color = { 1.0, 0.55, 0.22 },
        type = "slash", cooldown = 1.2, damage = 26, radius = 82, arcWidth = 1.85,
        perRank = { damage = 8, cooldownMult = 0.92, radiusMult = 1.08 },
        evolveWith = "MIGHT", evolveTo = "BERSERK_MAUL",
        desc = "Sweeping bear/cat claw arc tearing through enemies in front.",
    }

Data.WEAPONS.MOONFIRE = {
        id = "MOONFIRE", name = "Moonfire", icon = "Interface\\Icons\\Spell_Nature_StarFall", color = { 0.78, 0.85, 1.0 },
        type = "curse", cooldown = 1.3, damage = 13, targets = 3, duration = 3.2, range = 220,
        perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { targets = 1 }, [4] = { targets = 2 } },
        desc = "Burns nearby foes with lunar damage over time.",
    }

Data.WEAPONS.WRATH = {
        id = "WRATH", name = "Wrath", icon = "Interface\\Icons\\Spell_Nature_AbolishMagic", color = { 0.45, 0.95, 0.45 },
        type = "projectile_nearest", cooldown = 1.05, damage = 19, speed = 360, count = 1, pierce = 1, size = 12,
        perRank = { damage = 6, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [4] = { count = 1, pierce = 1 } },
        desc = "Fires rapid Nature bolts at the nearest enemy.",
    }

Data.WEAPONS.HURRICANE = {
        id = "HURRICANE", name = "Hurricane", icon = "Interface\\Icons\\Spell_Nature_Cyclone", color = { 0.55, 0.88, 0.85 },
        type = "zone", cooldown = 2.7, damage = 14, radius = 70, duration = 2.6, slow = 0.45, zones = 1,
        perRank = { damage = 5, radiusMult = 1.08, cooldownMult = 0.92 }, rankExtras = { [3] = { zones = 1 } },
        desc = "Summons violent storms that damage and slow foes.",
    }

Data.WEAPONS.THORNS = {
        id = "THORNS", name = "Thorns Aura", icon = "Interface\\Icons\\Spell_Nature_Thorns", color = { 0.45, 0.82, 0.35 },
        type = "orbit", cooldown = 0.1, damage = 14, radius = 60, blades = 3, spinSpeed = 3.4, hitInterval = 0.42, size = 14,
        perRank = { damage = 5, radiusMult = 1.07, spinMult = 1.07 }, rankExtras = { [3] = { blades = 1 }, [5] = { blades = 1 } },
        desc = "Orbiting nature brambles shred enemies that get too close.",
    }

Data.WEAPONS.ENTANGLING_ROOTS = { id = "ENTANGLING_ROOTS", name = "Entangling Roots", icon = "Interface\\Icons\\Spell_Nature_StrangleVines", color = { 0.4, 0.75, 0.3 }, type = "zone", cooldown = 2.6, damage = 10, radius = 70, duration = 3.0, slow = 0.6, zones = 1, perRank = { damage = 4, radiusMult = 1.07, cooldownMult = 0.93 }, desc = "Roots that slow and damage enemies in an area." }

Data.WEAPONS.REGROWTH = { id = "REGROWTH", name = "Regrowth", icon = "Interface\\Icons\\Spell_Nature_ResistNature", color = { 0.5, 1.0, 0.5 }, type = "buff", cooldown = 8.5, damage = 0, healAmount = 10, buffDuration = 6, buffBonuses = { regen = 1.25 }, perRank = { cooldownMult = 0.95 }, desc = "A direct heal followed by steady healing over time." }

Data.WEAPONS.FAERIE_FIRE = { id = "FAERIE_FIRE", name = "Faerie Fire", icon = "Interface\\Icons\\Spell_Nature_FaerieFire", color = { 0.6, 0.9, 1.0 }, type = "curse", cooldown = 1.5, damage = 11, targets = 3, duration = 3.5, range = 230, perRank = { damage = 4, cooldownMult = 0.92 }, desc = "Marks foes with faerie light that burns over time." }

Data.EVOLUTIONS.ECLIPSE = { id = "ECLIPSE", from = "INSECT_SWARM", requires = "MOON_IDOL", name = "Fandral's Staff of Quickening", icon = "Interface\\Icons\\INV_Staff_13", color = { 1.0, 0.78, 0.35 }, type = "meteor", cooldown = 0.82, damage = 48, radius = 78, count = 5, desc = "LEGENDARY: Rains 5 wide celestial explosions!" }

Data.EVOLUTIONS.BERSERK_MAUL = { id = "BERSERK_MAUL", from = "SWIPE", requires = "MIGHT", name = "Hammer of Bestial Fury", icon = "Interface\\Icons\\INV_Mace_24", color = { 1.0, 0.48, 0.12 }, type = "slash", cooldown = 0.72, damage = 66, radius = 122, arcWidth = 2.5, desc = "LEGENDARY: Savage wide feral claw sweeps!" }

Data.CLASS_TALENTS.DRUID = {
    { id = "BALANCE", name = "Balance" },
    { id = "FERAL", name = "Feral" },
    { id = "RESTORATION", name = "Restoration" },
}

Data.RegisterSpellCopy("DRUID", "CORRUPTION", "INSECT_SWARM", "Insect Swarm", "A WoW Forever druid swarm that damages several enemies over time.", { icon = "Interface\\Icons\\Spell_Nature_InsectSwarm", cooldown = 1.5, damage = 13, targets = 3, duration = 4.0, range = 220, evolveWith = "MOON_IDOL", evolveTo = "ECLIPSE", perRank = { damage = 5, cooldownMult = 0.92 } })

Data.RegisterSpellCopy("DRUID", "RAPTOR_STRIKE", "LACERATE", "Lacerate", "Bleeds the nearest foe. Repeated casts build up to five stacks.", { icon = "Interface\\Icons\\Ability_Druid_Lacerate", type = "curse", cooldown = 1.8, damage = 3, targets = 1, duration = 4, range = 220, stackable = true, maxStacks = 5, preferNearest = true, perRank = { damage = 0.6, cooldownMult = 0.95 } })
