local ADDON_NAME, NS = ...
local Data = NS.Data

-- Priest class setup, talent focuses, abilities, evolutions, and talent tree.

Data.CLASSES.PRIEST = {
        id = "PRIEST", name = "Priest", title = "Shadowweaver",
        color = { 0.95, 0.95, 0.98 }, icon = "Interface\\Icons\\Spell_Holy_PowerWordShield",
        startWeapon = "SMITE",
        startWeapons = { "SMITE", "LESSER_HEAL" },
        starterBonuses = { maxHP = 18 }, -- Power Word: Fortitude; Lesser Heal is a free run spell.
        spellPool = { "SHADOW_PAIN", "SMITE", "LESSER_HEAL", "MIND_FLAY", "HOLY_NOVA", "PSYCHIC_SCREAM", "STARSHARDS", "MIND_BLAST", "INNER_FIRE", "SHADOW_WORD_DEATH" },
        maxHP = 104, moveSpeed = 132, armor = 0.5, cooldownMult = 0.90, damageMult = 1.05, critChance = 0.05, pickupRadius = 66, regen = 1.0, xpMult = 1.15,
        summary = "A spellcaster with strong recovery and shadow magic.",
    }

Data.WEAPONS.LESSER_HEAL = {
    id = "LESSER_HEAL", name = "Lesser Heal", icon = "Interface\\Icons\\Spell_Holy_LesserHeal", color = { 0.65, 0.85, 1.0 },
    type = "projectile_nearest", cooldown = 3.3, damage = 11, speed = 300, count = 1, pierce = 1, size = 12, healOnCast = 3,
    perRank = { damage = 3, cooldownMult = 0.95 },
    desc = "A quick holy bolt that damages a foe and restores your health when cast.",
}

Data.CLASS_FOCI.PRIEST = {
        { id = "DISCIPLINE", name = "Discipline", icon = "Interface\\Icons\\Spell_Holy_PowerWordShield", desc = "Protective light. +12 max health and stronger recovery.", spellPool = { "SMITE", "MIND_BLAST", "INNER_FIRE", "HOLY_NOVA", "FLASH_HEAL" }, bonuses = { maxHP = 12, regen = 0.4 } },
        { id = "HOLY", name = "Holy", icon = "Interface\\Icons\\Spell_Holy_HolyBolt", desc = "Faithful healing and radiant attacks. +1 HP/s regeneration.", spellPool = { "HOLY_NOVA", "SMITE", "FLASH_HEAL", "INNER_FIRE", "STARSHARDS" }, bonuses = { regen = 1.0 } },
        { id = "SHADOW", name = "Shadow", icon = "Interface\\Icons\\Spell_Shadow_Shadowform", desc = "Shadow damage and draining magic. +7% damage and -4% cooldowns.", spellPool = { "SHADOW_PAIN", "MIND_FLAY", "MIND_BLAST", "STARSHARDS", "SHADOW_WORD_DEATH" }, bonuses = { damage = 0.07, cooldown = 0.04 } },
    }

Data.WEAPONS.SHADOW_PAIN = {
        id = "SHADOW_PAIN", name = "Shadow Word: Pain", icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", color = { 0.72, 0.30, 0.95 },
        type = "curse", cooldown = 1.4, damage = 14, targets = 3, duration = 3.2, range = 220,
        perRank = { damage = 5, cooldownMult = 0.92 }, rankExtras = { [2] = { targets = 1 }, [4] = { targets = 2 } },
        evolveWith = "INTELLECT", evolveTo = "DEVOURING_PLAGUE",
        desc = "Curses enemies with creeping shadow damage over time.",
    }

Data.WEAPONS.SMITE = {
        id = "SMITE", name = "Smite", icon = "Interface\\Icons\\Spell_Holy_HolySmite", color = { 1.0, 0.92, 0.55 },
        type = "projectile_nearest", cooldown = 1.15, damage = 21, speed = 350, count = 1, pierce = 1, size = 13,
        perRank = { damage = 7, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 }, [3] = { pierce = 1 }, [5] = { count = 1 } },
        evolveWith = "FORTITUDE", evolveTo = "PENANCE_VOLLEY",
        desc = "Sears the nearest foe with bolts of radiant Light.",
    }

Data.WEAPONS.MIND_FLAY = {
        id = "MIND_FLAY", name = "Mind Flay", icon = "Interface\\Icons\\Spell_Shadow_SiphonMana", color = { 0.68, 0.32, 1.0 },
        type = "chain", cooldown = 1.55, damage = 18, bounces = 4, range = 190, bounceRange = 135, slow = 0.35,
        perRank = { damage = 6, cooldownMult = 0.92 }, rankExtras = { [2] = { bounces = 1 }, [4] = { bounces = 2 } },
        desc = "Arcs psychic shadow beams across multiple targets, slowing them.",
    }

Data.WEAPONS.HOLY_NOVA = {
        id = "HOLY_NOVA", name = "Holy Nova", icon = "Interface\\Icons\\Spell_Holy_HolyNova", color = { 1.0, 0.95, 0.65 },
        type = "ring", cooldown = 2.0, damage = 16, speed = 300, count = 8, pierce = 2, size = 11, healOnCast = 1,
        perRank = { damage = 6, cooldownMult = 0.91 }, rankExtras = { [3] = { count = 2 }, [5] = { count = 2 } },
        desc = "Erupts with Holy Light and restores 1 HP.",
    }

Data.WEAPONS.PSYCHIC_SCREAM = {
        id = "PSYCHIC_SCREAM", name = "Psychic Scream", icon = "Interface\\Icons\\Spell_Shadow_PsychicScream", color = { 0.78, 0.35, 0.95 },
        type = "aura", cooldown = 1.1, damage = 13, radius = 78,
        perRank = { damage = 5, radiusMult = 1.08, cooldownMult = 0.92 },
        desc = "Pulses waves of shadow terror around you.",
    }

Data.WEAPONS.STARSHARDS = {
        id = "STARSHARDS", name = "Starshards", icon = "Interface\\Icons\\Spell_Arcane_StarFire", color = { 0.75, 0.88, 1.0 },
        type = "meteor", cooldown = 1.7, damage = 24, radius = 50, count = 2,
        perRank = { damage = 8, radiusMult = 1.07, cooldownMult = 0.92 }, rankExtras = { [3] = { count = 1 }, [5] = { count = 1 } },
        desc = "Rains celestial shards on nearby enemies.",
    }

Data.WEAPONS.MIND_BLAST = { id = "MIND_BLAST", name = "Mind Blast", icon = "Interface\\Icons\\Spell_Shadow_UnholyFrenzy", color = { 0.7, 0.4, 1.0 }, type = "projectile_nearest", cooldown = 1.6, damage = 24, speed = 340, count = 1, pierce = 1, size = 14, perRank = { damage = 8, cooldownMult = 0.92 }, rankExtras = { [2] = { count = 1 } }, desc = "Psychic blast at the nearest foe." }

Data.WEAPONS.INNER_FIRE = { id = "INNER_FIRE", name = "Inner Fire", icon = "Interface\\Icons\\Spell_Holy_InnerFire", color = { 1.0, 0.9, 0.6 }, type = "orbit", cooldown = 0.1, damage = 11, radius = 54, blades = 2, spinSpeed = 3.2, hitInterval = 0.45, size = 13, perRank = { damage = 4, radiusMult = 1.07 }, rankExtras = { [4] = { blades = 1 } }, desc = "Holy flames circling you." }

Data.EVOLUTIONS.DEVOURING_PLAGUE = { id = "DEVOURING_PLAGUE", from = "SHADOW_PAIN", requires = "INTELLECT", name = "Anathema", icon = "Interface\\Icons\\INV_Staff_14", color = { 0.78, 0.28, 1.0 }, type = "curse", cooldown = 0.85, damage = 32, targets = 7, duration = 4.0, range = 260, healOnCast = 1, desc = "LEGENDARY: Plagues 7 foes at once and drains life!" }

Data.EVOLUTIONS.PENANCE_VOLLEY = { id = "PENANCE_VOLLEY", from = "SMITE", requires = "FORTITUDE", name = "Benediction", icon = "Interface\\Icons\\INV_Staff_14", color = { 1.0, 0.95, 0.55 }, type = "projectile_nearest", cooldown = 0.75, damage = 44, speed = 420, count = 4, pierce = 3, size = 15, desc = "LEGENDARY: Fires 4 piercing radiant Light bolts!" }

Data.CLASS_TALENTS.PRIEST = {
    { id = "DISCIPLINE", name = "Discipline" },
    { id = "HOLY", name = "Holy" },
    { id = "SHADOW", name = "Shadow" },
}

Data.RegisterSpellCopy("PRIEST", "HOLY_LIGHT", "FLASH_HEAL", "Flash Heal", "A quick healing spell that also harms the nearest foe.", { icon = "Interface\\Icons\\Spell_Holy_FlashHeal", cooldown = 1.55, damage = 13, healOnCast = 6, perRank = { damage = 4, cooldownMult = 0.93 } })

Data.RegisterSpellCopy("PRIEST", "MIND_BLAST", "SHADOW_WORD_DEATH", "Shadow Word: Death", "A WoW Forever shadow execute that hits hard and restores a little health.", { icon = "Interface\\Icons\\Spell_Shadow_DemonicFortitude", cooldown = 1.8, damage = 38, forceCrit = true, healOnCast = 1, perRank = { damage = 10, cooldownMult = 0.94 } })
