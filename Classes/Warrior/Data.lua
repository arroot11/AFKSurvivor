local ADDON_NAME, NS = ...
local Data = NS.Data

-- Warrior class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.WARRIOR = {
        id = "WARRIOR", name = "Warrior", title = "Arms Champion",
        color = { 0.78, 0.61, 0.43 }, icon = "Interface\\Icons\\INV_Sword_04",
        startWeapon = "HEROIC_STRIKE",
        startWeapons = { "HEROIC_STRIKE", "BATTLE_SHOUT" },
        starterBonuses = { damage = 0.04 }, -- Battle Stance.
        spellPool = { "HEROIC_STRIKE", "OVERPOWER", "CHARGE", "WHIRLWIND", "MORTAL_STRIKE", "THUNDER_CLAP", "REND", "CLEAVE", "BATTLE_SHOUT", "EXECUTE", "VICTORY_RUSH", "WARRIOR_THROW" },
        maxHP = 140, moveSpeed = 128, armor = 2, cooldownMult = 1.0, damageMult = 1.10, critChance = 0.06, pickupRadius = 58, regen = 0.2, xpMult = 1.0,
        summary = "A durable frontline fighter.",
    }

Data.CLASS_FOCI.WARRIOR = {
        { id = "ARMS", name = "Arms", icon = "Interface\\Icons\\Ability_Warrior_OffensiveStance", desc = "Precise weapon strikes. +6% damage and +2% critical chance.", spellPool = { "OVERPOWER", "MORTAL_STRIKE", "THUNDER_CLAP", "REND", "EXECUTE", "CHARGE" }, bonuses = { damage = 0.06, crit = 0.02 } },
        { id = "FURY", name = "Fury", icon = "Interface\\Icons\\Ability_Warrior_InnerRage", desc = "Fast, relentless attacks. -5% cooldowns and +3% movement speed.", spellPool = { "WHIRLWIND", "CLEAVE", "BATTLE_SHOUT", "EXECUTE", "VICTORY_RUSH", "CHARGE" }, bonuses = { cooldown = 0.05, moveSpeed = 0.03 } },
        { id = "PROTECTION", name = "Protection", icon = "Interface\\Icons\\Ability_Warrior_DefensiveStance", desc = "A durable shield fighter. +20 max health, +1 armor, and 5% damage reduction.", spellPool = { "THUNDER_CLAP", "REND", "CLEAVE", "BATTLE_SHOUT", "CHARGE", "OVERPOWER" }, bonuses = { maxHP = 20, armor = 1, damageReduction = 0.05 } },
    }

Data.WEAPONS.HEROIC_STRIKE = {
        id = "HEROIC_STRIKE", name = "Heroic Strike", icon = "Interface\\Icons\\Ability_Rogue_Ambush", color = { 0.95, 0.68, 0.34 },
        type = "slash", cooldown = 1.25, damage = 26, radius = 78, arcWidth = 1.35,
        perRank = { damage = 8, cooldownMult = 0.92, radiusMult = 1.05 },
        desc = "A forceful weapon strike against the nearest foe.",
    }

Data.WEAPONS.WHIRLWIND = {
        id = "WHIRLWIND", name = "Whirlwind", icon = "Interface\\Icons\\Ability_Whirlwind", color = { 0.85, 0.85, 0.92 },
        type = "orbit", cooldown = 0.1, damage = 16, radius = 60, blades = 2, spinSpeed = 3.5, hitInterval = 0.45, size = 16,
        perRank = { damage = 5, radiusMult = 1.08, spinMult = 1.08 }, rankExtras = { [2] = { blades = 1 }, [4] = { blades = 1 } },
        evolveWith = "MIGHT", evolveTo = "BLADESTORM",
        desc = "Spinning axes orbit around you, cleaving nearby foes.",
    }

Data.WEAPONS.MORTAL_STRIKE = {
        id = "MORTAL_STRIKE", name = "Mortal Strike", icon = "Interface\\Icons\\Ability_Warrior_SavageBlow", color = { 0.92, 0.32, 0.25 },
        type = "slash", cooldown = 1.35, damage = 32, radius = 84, arcWidth = 1.65,
        perRank = { damage = 10, cooldownMult = 0.92, radiusMult = 1.07 },
        evolveWith = "JUSTICE", evolveTo = "EXECUTION_CLEAVE",
        desc = "A vicious heavy weapon cleave sweeping toward the nearest enemy.",
    }

Data.WEAPONS.THUNDER_CLAP = {
        id = "THUNDER_CLAP", name = "Thunder Clap", icon = "Interface\\Icons\\Spell_Nature_ThunderClap", color = { 0.72, 0.82, 1.0 },
        type = "ring", cooldown = 2.0, damage = 18, speed = 280, count = 8, pierce = 2, size = 12, slow = 0.35,
        perRank = { damage = 6, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 2 }, [4] = { count = 2 } },
        desc = "Releases shockwave bolts in 360 degrees that slow struck foes.",
    }

Data.WEAPONS.REND = {
        id = "REND", name = "Rend", icon = "Interface\\Icons\\Ability_Gouge", color = { 0.85, 0.18, 0.22 },
        type = "curse", cooldown = 1.45, damage = 14, targets = 3, duration = 3.2, range = 200,
        perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { targets = 1 }, [4] = { targets = 2 } },
        desc = "Inflicts deep bleeding wounds on nearby enemies over time.",
    }

Data.WEAPONS.CLEAVE = { id = "CLEAVE", name = "Cleave", icon = "Interface\\Icons\\Ability_Warrior_Cleave", color = { 0.85, 0.80, 0.70 }, type = "slash", cooldown = 1.45, damage = 24, radius = 92, arcWidth = 2.2, perRank = { damage = 7, cooldownMult = 0.92, radiusMult = 1.06 }, desc = "Wide sweeping cleave hitting everything in front of you." }

Data.WEAPONS.BATTLE_SHOUT = { id = "BATTLE_SHOUT", name = "Battle Shout", icon = "Interface\\Icons\\Ability_Warrior_BattleShout", color = { 0.95, 0.45, 0.25 }, type = "aura", cooldown = 2.2, damage = 12, radius = 84, perRank = { damage = 4, radiusMult = 1.07, cooldownMult = 0.93 }, desc = "Battle cry that bursts outward, hitting nearby foes." }

Data.WEAPONS.EXECUTE = { id = "EXECUTE", name = "Execute", icon = "Interface\\Icons\\INV_Sword_48", color = { 0.9, 0.2, 0.2 }, type = "projectile_nearest", cooldown = 1.6, damage = 40, executeBelow = 0.2, executeMult = 2.5, speed = 380, count = 1, pierce = 1, size = 16, perRank = { damage = 10, cooldownMult = 0.92 }, rankExtras = { [3] = { count = 1 } }, desc = "Heavy strike at the nearest foe. Deals 2.5x damage to targets below 20% health." }

Data.EVOLUTIONS.BLADESTORM = { id = "BLADESTORM", from = "WHIRLWIND", requires = "MIGHT", name = "Ashkandi, Greatsword of the Brotherhood", icon = "Interface\\Icons\\INV_Sword_48", color = { 1.0, 0.65, 0.15 }, type = "orbit", cooldown = 0.08, damage = 44, radius = 96, blades = 6, spinSpeed = 5.4, hitInterval = 0.24, size = 20, desc = "LEGENDARY: Unstoppable storm of 6 blazing blades!" }

Data.EVOLUTIONS.EXECUTION_CLEAVE = { id = "EXECUTION_CLEAVE", from = "MORTAL_STRIKE", requires = "JUSTICE", name = "The Untamed Blade", icon = "Interface\\Icons\\INV_Sword_26", color = { 1.0, 0.45, 0.15 }, type = "slash", cooldown = 0.85, damage = 82, radius = 128, arcWidth = 2.4, forceCrit = true, desc = "LEGENDARY: Massive guaranteed-crit Bloodbath arc!" }

Data.CLASS_TALENTS.WARRIOR = {
    { id = "ARMS", name = "Arms" },
    { id = "FURY", name = "Fury" },
    { id = "PROTECTION", name = "Protection" },
}

Data.RegisterSpellCopy("WARRIOR", "MORTAL_STRIKE", "OVERPOWER", "Overpower", "A precise counterattack against the nearest foe.", { icon = "Interface\\Icons\\Ability_MeleeDamage", type = "slash", cooldown = 1.25, damage = 32, radius = 78, arcWidth = 1.25, perRank = { damage = 9, cooldownMult = 0.93 } })

Data.RegisterSpellCopy("WARRIOR", "RAPTOR_STRIKE", "CHARGE", "Charge", "Rush into a nearby enemy with a heavy opening strike.", { icon = "Interface\\Icons\\Ability_Warrior_Charge", cooldown = 1.55, damage = 30, radius = 88, arcWidth = 1.65, perRank = { damage = 9, cooldownMult = 0.93, radiusMult = 1.06 } })

Data.RegisterSpellCopy("WARRIOR", "HEROIC_STRIKE", "WARRIOR_THROW", "Throw", "Hurls a weapon at the nearest foe.", { icon = "Interface\\Icons\\Ability_Throw", type = "projectile_nearest", cooldown = 1.4, damage = 22, speed = 390, count = 1, pierce = 2, size = 14, perRank = { damage = 7, cooldownMult = 0.93 } })
Data.RegisterSpellCopy("WARRIOR", "RAPTOR_STRIKE", "VICTORY_RUSH", "Victory Rush", "A victorious strike that restores health.", { icon = "Interface\\Icons\\Ability_Warrior_Devastate", cooldown = 1.55, damage = 28, healOnCast = 5, perRank = { damage = 8, cooldownMult = 0.93 } })
