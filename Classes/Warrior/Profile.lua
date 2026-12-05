local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("WARRIOR", source, id, name, desc, changes)
end

-- WoW Forever capstones are expressed as short auto-combat attacks or buffs.
Copy("WHIRLWIND", "BLOODTHIRST", "Bloodthirst", "Fury capstone: a rapid, self-sustaining cleave.", { cooldown = 1.0, damage = 38, blades = 4, hitInterval = 0.3, perRank = nil, rankExtras = nil })
Copy("THUNDER_CLAP", "SHIELD_SLAM", "Shield Slam", "Protection capstone: a heavy shield shockwave.", { cooldown = 1.8, damage = 44, count = 10, slow = 0.25, perRank = nil, rankExtras = nil })
Copy("BATTLE_SHOUT", "BATTLE_STANCE", "Battle Stance", "A free stance buff that improves physical damage.", { type = "buff", cooldown = 18, buffDuration = 8, buffBonuses = { damage = 0.08 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("HEROIC_STRIKE", "SLAM", "Slam", "A heavy, deliberate blow that hits one enemy with a crushing strike.", { icon = "Interface\\Icons\\Ability_Warrior_DecisiveStrike", cooldown = 2.0, damage = 40, radius = 84, arcWidth = 1.05, color = { 0.82, 0.66, 0.43 }, perRank = { damage = 11, cooldownMult = 0.94, radiusMult = 1.04 } })
Copy("THUNDER_CLAP", "CONCUSSION_BLOW", "Concussion Blow", "A punishing blow that stuns enemies caught in its shockwave.", { icon = "Interface\\Icons\\Ability_ThunderBolt", type = "meteor", cooldown = 3.1, damage = 34, radius = 76, count = 1, stun = 1.15, color = { 0.86, 0.72, 0.42 }, perRank = { damage = 8, cooldownMult = 0.94, radiusMult = 1.05 } })

Data.CLASSES.WARRIOR.startWeapon = "HEROIC_STRIKE"
Data.CLASSES.WARRIOR.startWeapons = { "BATTLE_SHOUT", "BATTLE_STANCE", "HEROIC_STRIKE" }
Data.WEAPONS.BATTLE_SHOUT.type = "buff"
Data.WEAPONS.BATTLE_SHOUT.cooldown = 18
Data.WEAPONS.BATTLE_SHOUT.damage = 0
Data.WEAPONS.BATTLE_SHOUT.perRank = nil
Data.WEAPONS.BATTLE_SHOUT.rankExtras = nil
Data.WEAPONS.BATTLE_SHOUT.buffDuration = 8
Data.WEAPONS.BATTLE_SHOUT.buffBonuses = { damage = 0.04 }
Data.ApplyClassProfile("WARRIOR",
    { strength = 24, agility = 16, stamina = 23, intellect = 8, spirit = 10 },
    "Frontline fighter who turns weapon pressure into control and survival.",
    "Warriors use Strength and Stamina to drive weapon damage and hold enemy attention.",
    {
        ARMS = {
            roles = { "Melee DPS" }, primaryAttribute = "strength", damageType = "physical",
            statPriority = { "Strength", "Critical Strike", "Stamina", "Agility" },
            bonuses = { damage = 0.04, crit = 0.015 }, spellPool = { "OVERPOWER", "MORTAL_STRIKE", "THUNDER_CLAP", "REND", "EXECUTE", "CHARGE", "CLEAVE", "VICTORY_RUSH" },
            capstoneSpells = { "MORTAL_STRIKE" },
            majorTalents = {
                { name = "Spearing Strike", key = "crit", value = 0.012, icon = "Interface\\Icons\\Ability_Warrior_OffensiveStance", desc = "Precise openings increase critical chance." },
                { name = "Bloodthrill", key = "damage", value = 0.025, icon = "Interface\\Icons\\Ability_Warrior_BloodFrenzy", desc = "Builds momentum against wounded foes." },
                { name = "Weaponmaster", key = "damage", value = 0.03, icon = "Interface\\Icons\\INV_Sword_04", desc = "Improves the damage of weapon abilities." },
            },
            extraTalent = { name = "Improved Tactical Mastery", key = "resourceMax", value = 2, icon = "Interface\\Icons\\Ability_Warrior_TacticalMastery", desc = "Improves the amount of Rage the warrior can hold." },
            capstoneTalent = { name = "Mortal Strike", icon = "Interface\\Icons\\Ability_Warrior_SavageBlow", desc = "Unlocks a high-impact Arms finisher." },
        },
        FURY = {
            roles = { "Melee DPS" }, primaryAttribute = "strength", damageType = "physical",
            statPriority = { "Strength", "Haste", "Critical Strike", "Stamina" },
            bonuses = { damage = 0.045, cooldown = 0.025 }, spellPool = { "WHIRLWIND", "CLEAVE", "BATTLE_SHOUT", "EXECUTE", "VICTORY_RUSH", "CHARGE" }, bonusSpells = { "SLAM" },
            capstoneSpells = { "BLOODTHIRST" },
            majorTalents = {
                { name = "Lingering Rage", key = "damage", value = 0.02, icon = "Interface\\Icons\\Ability_Warrior_InnerRage", desc = "Maintains pressure between attacks." },
                { name = "Furious Precision", key = "crit", value = 0.014, icon = "Interface\\Icons\\Ability_Warrior_Cleave", desc = "Fury attacks land more critical hits." },
                { name = "Gore Drinker", key = "regen", value = 0.2, icon = "Interface\\Icons\\Ability_Warrior_Rampage", desc = "Aggression restores a small amount of health." },
            },
            extraTalent = { name = "Improved Whirlwind", key = "cooldown", value = 0.012, icon = "Interface\\Icons\\Ability_Whirlwind", desc = "Improves the pace of whirlwind attacks." },
            capstoneTalent = { name = "Bloodthirst", icon = "Interface\\Icons\\Ability_Warrior_BloodFrenzy", desc = "Unlocks a fast cleave that also restores health." },
        },
        PROTECTION = {
            roles = { "Tank" }, primaryAttribute = "stamina", damageType = "physical",
            statPriority = { "Stamina", "Strength", "Armor", "Damage Reduction" },
            bonuses = { maxHP = 18, armor = 1, damageReduction = 0.045 }, spellPool = { "THUNDER_CLAP", "REND", "CLEAVE", "BATTLE_SHOUT", "CHARGE", "OVERPOWER" }, bonusSpells = { "CONCUSSION_BLOW" },
            capstoneSpells = { "SHIELD_SLAM" },
            majorTalents = {
                { name = "Vanguard", key = "maxHP", value = 8, icon = "Interface\\Icons\\INV_Shield_06", desc = "Adds health for a durable frontline." },
                { name = "Focused Rage", key = "cooldown", value = 0.02, icon = "Interface\\Icons\\Ability_Warrior_Riposte", desc = "Keeps defensive attacks moving." },
                { name = "Master of Defense", key = "damageReduction", value = 0.02, icon = "Interface\\Icons\\Ability_Warrior_DefensiveStance", desc = "Reduces incoming damage." },
            },
            extraTalent = { name = "Swift Judgement", key = "cooldown", value = 0.01, icon = "Interface\\Icons\\Ability_Warrior_ShieldBash", desc = "Defensive judgements return sooner." },
            capstoneTalent = { name = "Shield Slam", icon = "Interface\\Icons\\INV_Shield_06", desc = "Unlocks a heavy shield shockwave." },
        },
    })

-- Apply after copied spells resolve so related spells keep their own behavior.
Data.CLASSES.WARRIOR.spellAdjustments = {
    VICTORY_RUSH = { killWindow = 5, maxHits = 1, healOnCast = 0, healOnHit = 5,
        desc = "After a kill, strike a nearby enemy within five seconds to recover health." },
    CLEAVE = { maxHits = 2, desc = "A frontal sweep that strikes up to two enemies." },
    CHARGE = { type = "charge", radius = 155, stun = 1, cooldown = 4,
        desc = "Rush to the nearest enemy in reach and briefly stun it. Bosses resist the stun." },
}
