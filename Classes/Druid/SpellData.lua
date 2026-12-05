local _, NS = ...
local Data = NS.Data
local function Add(id, name, icon, kind, cooldown, damage, fields)
    local spell = { id = id, name = name, icon = "Interface\\Icons\\" .. icon, type = kind,
        cooldown = cooldown, damage = damage, classId = "DRUID", color = { 0.92, 0.60, 0.25 },
        perRank = { damage = 5, cooldownMult = 0.94 }, desc = name .. " from the WoW Forever Druid spellbook, adapted for automatic combat." }
    for k, v in pairs(fields or {}) do spell[k] = v end
    Data.WEAPONS[id] = spell
end

Add("HEALING_TOUCH", "Healing Touch", "spell_nature_healingtouch", "heal", 7.2, 0, { healAmount = 24, perRank = { healAmount = 9, cooldownMult = 0.96 } })
Add("MARK_OF_THE_WILD", "Mark of the Wild", "spell_nature_regeneration", "buff", 26, 0, { buffDuration = 20, buffBonuses = { armor = 1.5, damage = 0.04 }, perRank = { armor = 0.4 } })
Add("WRATH", "Wrath", "spell_nature_abolishmagic", "projectile_nearest", 1.45, 22, { speed = 340, count = 1, pierce = 1, size = 13, color = { 0.4, 0.9, 0.45 } })
Add("MOONFIRE", "Moonfire", "spell_nature_starfall", "curse", 2.0, 10, { targets = 2, duration = 5, range = 210, color = { 0.65, 0.7, 1.0 }, perRank = { damage = 4, duration = 0.4, cooldownMult = 0.95 } })
Add("ENTANGLING_ROOTS", "Entangling Roots", "spell_nature_stranglevines", "zone", 3.3, 9, { radius = 72, duration = 3.6, zones = 1, slow = 0.55, perRank = { damage = 3, radiusMult = 1.06, cooldownMult = 0.95 } })
Add("STARFIRE", "Starfire", "spell_arcane_starfire", "pyroblast", 3.0, 48, { speed = 280, size = 18, blastRadius = 46, color = { 0.76, 0.70, 1.0 }, perRank = { damage = 12, blastRadius = 5, cooldownMult = 0.96 } })
Add("MOONKIN_FORM", "Moonkin Form", "spell_nature_forceofnature", "buff", 24, 0, { buffDuration = 12, buffBonuses = { damage = 0.13, armor = 1.0 }, perRank = { damage = 0.03 } })
Add("SHRED", "Shred", "spell_shadow_vampiricaura", "slash", 1.6, 34, { radius = 67, arcWidth = 0.75, perRank = { damage = 9, cooldownMult = 0.94 } })
Add("REJUVENATION", "Rejuvenation", "spell_nature_rejuvenation", "heal", 8.5, 0, { healAmount = 8, healOverTime = 4, duration = 5, perRank = { healAmount = 3, cooldownMult = 0.96 } })
Add("REGROWTH", "Regrowth", "spell_nature_resistnature", "heal", 8.0, 0, { healAmount = 20, healOverTime = 3, duration = 5, perRank = { healAmount = 7, cooldownMult = 0.96 } })
Add("SWIFTMEND", "Swiftmend", "inv_relics_idolofrejuvenation", "heal", 5.6, 0, { healAmount = 42, perRank = { healAmount = 12, cooldownMult = 0.95 } })
Add("DRUID_NATURES_SWIFTNESS", "Nature's Swiftness", "spell_nature_ravenform", "buff", 22, 0, { buffDuration = 9, buffBonuses = { healing = 0.16, cooldown = 0.04 }, perRank = { healing = 0.03 } })
Add("INSECT_SWARM", "Insect Swarm", "spell_nature_insectswarm", "curse", 2.1, 10, { targets = 3, duration = 5, range = 210, perRank = { damage = 4, duration = 0.4, cooldownMult = 0.95 } })
Add("PRIMAL_BITE", "Primal Bite", "ability_racial_cannibalize", "slash", 1.8, 54, { radius = 112, arcWidth = 2.0, perRank = nil, rankExtras = nil })
Add("SHIFTING_POWER", "Shifting Power", "spell_druid_displacement", "orbit", 0.1, 38, { radius = 88, blades = 5, spinSpeed = 4.5, hitInterval = 0.3, size = 18, perRank = nil, rankExtras = nil })
Add("FERAL_FORMS", "Feral Forms", "ability_druid_catform", "form", 1.1, 0, { cost = 0, formDuration = 2.2, bearBelow = 0.45, catAbove = 0.70, forms = { BEAR = { name = "Bear", icon = "Interface\\Icons\\Ability_Racial_BearForm", color = { 0.92, 0.58, 0.25 }, bonuses = { armor = 2.0, maxHP = 18, damageReduction = 0.08, damage = -0.05, moveSpeed = -0.08 } }, CAT = { name = "Cat", icon = "Interface\\Icons\\Ability_Druid_CatForm", color = { 0.95, 0.72, 0.35 }, bonuses = { damage = 0.08, crit = 0.03, moveSpeed = 0.12 } } }, perRank = {}, rankExtras = {} })
Add("WILD_GROWTH", "Wild Growth", "ability_druid_flourish", "heal", 7, 0, { healAmount = 38, perRank = nil, rankExtras = nil })

Data.CLASSES.DRUID.startWeapon = "WRATH"
Data.CLASSES.DRUID.startWeapons = { "HEALING_TOUCH", "MARK_OF_THE_WILD", "WRATH" }
for _, spellId in ipairs(Data.CLASSES.DRUID.startWeapons) do Data.WEAPONS[spellId].cost = 0 end
Data.CLASSES.DRUID.spellPool = { "HEALING_TOUCH", "MARK_OF_THE_WILD", "WRATH", "MOONFIRE", "ENTANGLING_ROOTS", "STARFIRE", "MOONKIN_FORM", "SHRED", "REJUVENATION", "REGROWTH", "SWIFTMEND", "DRUID_NATURES_SWIFTNESS", "INSECT_SWARM" }
for _, focus in ipairs(Data.CLASS_FOCI.DRUID) do focus.spellPool = Data.CLASSES.DRUID.spellPool end
