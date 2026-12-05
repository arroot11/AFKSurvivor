local ADDON_NAME, NS = ...
local Data = NS.Data

-- Rogue class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.ROGUE = {
        id = "ROGUE", name = "Rogue", title = "SI:7 Assassin",
        color = { 1.0, 0.96, 0.41 }, icon = "Interface\\Icons\\INV_ThrowingKnife_04",
        startWeapon = "SINISTER_STRIKE",
        startWeapons = { "SINISTER_STRIKE", "EVISCERATE" },
        starterBonuses = { damageReduction = 0.02, crit = 0.015 }, -- Stealth gives the rogue an evasive opener.
        spellPool = { "AMBUSH", "THROW", "EVISCERATE", "SINISTER_STRIKE", "DEADLY_POISON", "BLADE_FLURRY", "BACKSTAB", "GOUGE", "KIDNEY_SHOT" },
        maxHP = 102, moveSpeed = 154, armor = 0, cooldownMult = 0.92, damageMult = 1.08, critChance = 0.16, pickupRadius = 68, regen = 0.0, xpMult = 1.0,
        summary = "A fast close-range attacker with deadly finishers.",
    }

Data.CLASS_FOCI.ROGUE = {
        { id = "ASSASSINATION", name = "Assassination", icon = "Interface\\Icons\\Ability_Rogue_Eviscerate", desc = "Deadly openers and finishers. +6% critical chance and +3% damage.", spellPool = { "AMBUSH", "EVISCERATE", "DEADLY_POISON", "KIDNEY_SHOT", "BACKSTAB" }, bonuses = { crit = 0.06, damage = 0.03 } },
        { id = "COMBAT", name = "Combat", icon = "Interface\\Icons\\Ability_BackStab", desc = "Direct and sustained attacks. +6% damage and -4% cooldowns.", spellPool = { "SINISTER_STRIKE", "BLADE_FLURRY", "EVISCERATE", "GOUGE", "THROW" }, bonuses = { damage = 0.06, cooldown = 0.04 } },
        { id = "SUBTLETY", name = "Subtlety", icon = "Interface\\Icons\\Ability_Stealth", desc = "Speed and control from the shadows. +5% movement speed and 2% damage reduction.", spellPool = { "THROW", "BACKSTAB", "AMBUSH", "GOUGE", "KIDNEY_SHOT" }, bonuses = { moveSpeed = 0.05, damageReduction = 0.02 } },
    }

Data.WEAPONS.EVISCERATE = {
        id = "EVISCERATE", name = "Eviscerate", icon = "Interface\\Icons\\Ability_Rogue_Eviscerate", color = { 1.0, 0.28, 0.28 },
        type = "slash", cooldown = 1.15, damage = 28, radius = 78, arcWidth = 1.45, forceCrit = true,
        perRank = { damage = 9, cooldownMult = 0.91, radiusMult = 1.07 },
        evolveWith = "JUSTICE", evolveTo = "SHADOWBLADE_FLURRY",
        desc = "Precision finishing slash that always critically strikes.",
    }

Data.WEAPONS.SINISTER_STRIKE = {
        id = "SINISTER_STRIKE", name = "Sinister Strike", icon = "Interface\\Icons\\Spell_Shadow_RitualOfSacrifice", color = { 0.95, 0.85, 0.35 },
        type = "fan", cooldown = 1.15, damage = 15, speed = 410, count = 3, spread = 0.38, pierce = 1, size = 10,
        perRank = { damage = 4, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [4] = { count = 2, pierce = 1 } },
        desc = "Quick fan of concealed daggers toward the nearest foe.",
    }

Data.WEAPONS.DEADLY_POISON = {
        id = "DEADLY_POISON", name = "Deadly Poison", icon = "Interface\\Icons\\Ability_Rogue_DualWeild", color = { 0.32, 0.92, 0.32 },
        type = "curse", cooldown = 1.3, damage = 13, targets = 3, duration = 3.2, range = 200,
        perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { targets = 1 }, [4] = { targets = 2 } },
        desc = "Coats nearby enemies in lethal poison DoTs.",
    }

Data.WEAPONS.BLADE_FLURRY = {
        id = "BLADE_FLURRY", name = "Blade Flurry", icon = "Interface\\Icons\\Ability_Warrior_PunishingBlow", color = { 0.92, 0.88, 0.55 },
        type = "orbit", cooldown = 0.1, damage = 14, radius = 56, blades = 2, spinSpeed = 4.2, hitInterval = 0.38, size = 14,
        perRank = { damage = 5, radiusMult = 1.07, spinMult = 1.08 }, rankExtras = { [2] = { blades = 1 }, [4] = { blades = 1 } },
        desc = "Twin daggers orbit rapidly around you, slicing attackers.",
    }

Data.WEAPONS.BACKSTAB = { id = "BACKSTAB", name = "Backstab", icon = "Interface\\Icons\\Ability_BackStab", color = { 0.8, 0.8, 0.85 }, type = "slash", cooldown = 1.2, damage = 27, radius = 72, arcWidth = 1.2, perRank = { damage = 8, cooldownMult = 0.92, radiusMult = 1.06 }, desc = "Sneaky stab at the nearest enemy." }

Data.WEAPONS.GOUGE = { id = "GOUGE", name = "Gouge", icon = "Interface\\Icons\\Ability_Gouge", color = { 0.9, 0.7, 0.4 }, type = "meteor", cooldown = 2.0, damage = 12, radius = 50, count = 1, stun = 1.2, perRank = { damage = 5, cooldownMult = 0.93 }, desc = "Stuns a random enemy with a heavy blow." }

Data.WEAPONS.KIDNEY_SHOT = { id = "KIDNEY_SHOT", name = "Kidney Shot", icon = "Interface\\Icons\\Ability_Rogue_KidneyShot", color = { 0.95, 0.5, 0.5 }, type = "meteor", cooldown = 2.6, damage = 20, radius = 60, count = 1, stun = 2.0, perRank = { damage = 8, cooldownMult = 0.92 }, rankExtras = { [3] = { count = 1 } }, desc = "Devastating finisher stunning foes around it." }

Data.EVOLUTIONS.CRIMSON_TEMPEST = { id = "CRIMSON_TEMPEST", from = "AMBUSH", requires = "THORIUM", name = "Perdition's Blade", icon = "Interface\\Icons\\INV_Weapon_ShortBlade_27", color = { 0.95, 0.18, 0.25 }, type = "ring", cooldown = 0.85, damage = 34, speed = 420, count = 14, pierce = 3, size = 12, desc = "LEGENDARY: 14-blade piercing razor tempest!" }

Data.EVOLUTIONS.SHADOWBLADE_FLURRY = { id = "SHADOWBLADE_FLURRY", from = "EVISCERATE", requires = "JUSTICE", name = "Death's Sting", icon = "Interface\\Icons\\INV_Weapon_ShortBlade_25", color = { 0.82, 0.35, 1.0 }, type = "slash", cooldown = 0.70, damage = 72, radius = 115, arcWidth = 2.2, forceCrit = true, desc = "LEGENDARY: Blistering guaranteed-crit shadow slashes!" }

Data.CLASS_TALENTS.ROGUE = {
    { id = "ASSASSINATION", name = "Assassination" },
    { id = "COMBAT", name = "Combat" },
    { id = "SUBTLETY", name = "Subtlety" },
}

Data.RegisterSpellCopy("ROGUE", "BACKSTAB", "AMBUSH", "Ambush", "A stealthy opener with a guaranteed critical strike.", { icon = "Interface\\Icons\\Ability_Rogue_Ambush", forceCrit = true, damage = 34, radius = 76, evolveWith = "THORIUM", evolveTo = "CRIMSON_TEMPEST", perRank = { damage = 9, cooldownMult = 0.93 } })

Data.RegisterSpellCopy("ROGUE", "AIMED_SHOT", "THROW", "Throw", "Hurls a thrown weapon at the nearest enemy.", { icon = "Interface\\Icons\\Ability_Throw", forceCrit = false, cooldown = 1.4, damage = 22, speed = 390, count = 1, pierce = 2, perRank = { damage = 7, cooldownMult = 0.93 } })
