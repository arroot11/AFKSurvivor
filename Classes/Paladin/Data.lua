local ADDON_NAME, NS = ...
local Data = NS.Data

-- Paladin class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.PALADIN = {
        id = "PALADIN", name = "Paladin", title = "Lightbringer",
        color = { 0.96, 0.55, 0.73 }, icon = "Interface\\Icons\\Spell_Holy_InnerFire",
        startWeapon = "SEAL_OF_RIGHTEOUSNESS",
        startWeapons = { "SEAL_OF_RIGHTEOUSNESS", "HOLY_LIGHT" },
        starterBonuses = { armor = 2 }, -- Devotion Aura; Holy Light is a free run spell.
        spellPool = { "SEAL_OF_RIGHTEOUSNESS", "CONSECRATION", "JUDGEMENT", "HAMMER_OF_WRATH", "EXORCISM", "FLASH_OF_LIGHT", "HAMMER_JUSTICE", "HOLY_SHIELD", "HOLY_LIGHT", "HOLY_STRIKE" },
        maxHP = 125, moveSpeed = 130, armor = 1.5, cooldownMult = 1.0, damageMult = 1.0, critChance = 0.05, pickupRadius = 64, regen = 1.2, xpMult = 1.0,
        summary = "An armored holy fighter with steady regeneration.",
    }

Data.CLASS_FOCI.PALADIN = {
        { id = "HOLY", name = "Holy", icon = "Interface\\Icons\\Spell_Holy_HolyBolt", desc = "Healing light and holy fire. +1 HP/s regeneration.", spellPool = { "FLASH_OF_LIGHT", "HOLY_LIGHT", "EXORCISM", "CONSECRATION", "JUDGEMENT" }, bonuses = { regen = 1.0 } },
        { id = "PROTECTION", name = "Protection", icon = "Interface\\Icons\\Spell_Holy_DevotionAura", desc = "A steadfast defender. +18 max health, +1 armor, and 6% damage reduction.", spellPool = { "CONSECRATION", "HOLY_SHIELD", "JUDGEMENT", "HOLY_LIGHT", "HAMMER_JUSTICE" }, bonuses = { maxHP = 18, armor = 1, damageReduction = 0.06 } },
        { id = "RETRIBUTION", name = "Retribution", icon = "Interface\\Icons\\Spell_Holy_AuraOfLight", desc = "Punishing weapon strikes. +6% damage and +3% critical chance.", spellPool = { "HOLY_STRIKE", "JUDGEMENT", "HAMMER_OF_WRATH", "EXORCISM", "CONSECRATION" }, bonuses = { damage = 0.06, crit = 0.03 } },
    }

Data.WEAPONS.SEAL_OF_RIGHTEOUSNESS = {
        id = "SEAL_OF_RIGHTEOUSNESS", name = "Seal of Righteousness", icon = "Interface\\Icons\\Ability_ThunderBolt", color = { 1.0, 0.88, 0.35 },
        type = "aura", cooldown = 1.25, damage = 18, radius = 70,
        perRank = { damage = 6, radiusMult = 1.06, cooldownMult = 0.93 },
        desc = "Holy power radiates from your seal, damaging nearby enemies.",
    }

Data.WEAPONS.CONSECRATION = {
        id = "CONSECRATION", name = "Consecration", icon = "Interface\\Icons\\Spell_Holy_InnerFire", color = { 1.0, 0.85, 0.25 },
        type = "aura", cooldown = 0.75, damage = 12, radius = 70,
        perRank = { damage = 4, radiusMult = 1.09, cooldownMult = 0.92 },
        evolveWith = "FORTITUDE", evolveTo = "DIVINE_STORM",
        desc = "Consecrates the ground around you, burning nearby foes.",
    }

Data.WEAPONS.HAMMER_OF_WRATH = {
        id = "HAMMER_OF_WRATH", name = "Hammer of Wrath", icon = "Interface\\Icons\\Ability_ThunderClap", color = { 1.0, 0.78, 0.18 },
        type = "projectile_nearest", cooldown = 1.35, damage = 26, speed = 350, count = 1, pierce = 2, size = 15,
        perRank = { damage = 8, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [4] = { count = 1 } },
        desc = "Throws blazing golden hammers at nearby foes.",
    }

Data.WEAPONS.EXORCISM = {
        id = "EXORCISM", name = "Exorcism", icon = "Interface\\Icons\\Spell_Holy_Excorcism_02", color = { 1.0, 0.95, 0.55 },
        type = "homing", cooldown = 1.25, damage = 15, speed = 310, count = 2, size = 12,
        perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [5] = { count = 1 } },
        desc = "Sends homing bolts of holy light to purge enemies.",
    }

Data.WEAPONS.HAMMER_JUSTICE = {
        id = "HAMMER_JUSTICE", name = "Hammer of Justice", icon = "Interface\\Icons\\Spell_Holy_SealOfMight", color = { 1.0, 0.82, 0.25 },
        type = "meteor", cooldown = 1.9, damage = 28, radius = 56, count = 2, stun = 1.2,
        perRank = { damage = 9, radiusMult = 1.07, cooldownMult = 0.93 }, rankExtras = { [4] = { count = 1 } },
        desc = "Calls down Light hammers that damage and stun enemies.",
    }

Data.WEAPONS.HOLY_SHIELD = { id = "HOLY_SHIELD", name = "Holy Shield", icon = "Interface\\Icons\\Spell_Holy_BlessingOfProtection", color = { 1.0, 0.9, 0.5 }, type = "orbit", cooldown = 0.1, damage = 13, radius = 58, blades = 2, spinSpeed = 3.0, hitInterval = 0.45, size = 15, perRank = { damage = 4, radiusMult = 1.07, spinMult = 1.06 }, rankExtras = { [3] = { blades = 1 } }, evolveWith = "THORIUM", evolveTo = "LIGHTS_BULWARK", desc = "Shield of light orbiting you, striking nearby foes." }

Data.WEAPONS.HOLY_LIGHT = { id = "HOLY_LIGHT", name = "Holy Light", icon = "Interface\\Icons\\Spell_Holy_HolyBolt", color = { 1.0, 0.95, 0.6 }, type = "projectile_nearest", cooldown = 1.8, damage = 18, speed = 320, count = 1, pierce = 1, size = 14, healOnCast = 2, perRank = { damage = 5, cooldownMult = 0.92 }, desc = "Radiant bolt that heals you slightly on cast." }

Data.EVOLUTIONS.DIVINE_STORM = { id = "DIVINE_STORM", from = "CONSECRATION", requires = "FORTITUDE", name = "Sulfuras, Hand of Ragnaros", icon = "Interface\\Icons\\INV_Hammer_Unique_Sulfuras", color = { 1.0, 0.94, 0.45 }, type = "aura", cooldown = 0.46, damage = 36, radius = 120, healPerPulse = 1, desc = "LEGENDARY: Radiant holy tempest that heals 1 HP per pulse!" }

Data.EVOLUTIONS.LIGHTS_BULWARK = { id = "LIGHTS_BULWARK", from = "HOLY_SHIELD", requires = "THORIUM", name = "Quel'Serrar", icon = "Interface\\Icons\\INV_Sword_28", color = { 1.0, 0.85, 0.35 }, type = "chain", cooldown = 0.90, damage = 52, bounces = 8, range = 240, bounceRange = 175, desc = "LEGENDARY: Golden shield ricochets across 8 targets!" }

Data.CLASS_TALENTS.PALADIN = {
    { id = "HOLY", name = "Holy" },
    { id = "PROTECTION", name = "Protection" },
    { id = "RETRIBUTION", name = "Retribution" },
}

Data.RegisterSpellCopy("PALADIN", "HOLY_LIGHT", "FLASH_OF_LIGHT", "Flash of Light", "A quick flash of holy power that damages foes and restores health.", { icon = "Interface\\Icons\\Spell_Holy_FlashHeal", cooldown = 1.5, damage = 14, healOnCast = 5, perRank = { damage = 4, cooldownMult = 0.93 } })

Data.RegisterSpellCopy("PALADIN", "HAMMER_OF_WRATH", "JUDGEMENT", "Judgement", "Judges the nearest enemy with holy power.", { icon = "Interface\\Icons\\Spell_Holy_RighteousFury", cooldown = 1.35, damage = 28, speed = 370, count = 1, pierce = 2, size = 15, perRank = { damage = 8, cooldownMult = 0.93 } })

Data.RegisterSpellCopy("PALADIN", "RAPTOR_STRIKE", "HOLY_STRIKE", "Holy Strike", "A WoW Forever holy weapon strike.", { icon = "Interface\\Icons\\Spell_Holy_CrusaderStrike", cooldown = 1.15, damage = 24, radius = 90, arcWidth = 2.0, perRank = { damage = 7, cooldownMult = 0.94, radiusMult = 1.05 } })
