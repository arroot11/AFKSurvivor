local _, NS = ...
local Data = NS.Data
local function Copy(source, id, name, desc, changes)
    Data.RegisterSpellCopy("DRUID", source, id, name, desc, changes)
end
Copy("THORNS", "MARK_OF_THE_WILD", "Mark of the Wild", "A nature blessing that improves defense and recovery.", { icon = "Interface\\Icons\\Spell_Nature_Regeneration", type = "buff", cooldown = 60, buffDuration = 60, buffBonuses = { armor = 2, regen = 0.2 }, damage = 0, perRank = {}, rankExtras = {} })
Copy("MOONFIRE", "MOONKIN_FORM", "Moonkin Form", "Balance capstone: shift into Moonkin Form for stronger nature damage and armor.", { icon = "Interface\\Icons\\Spell_Nature_ForceOfNature", type = "buff", cooldown = 24, buffDuration = 26, buffBonuses = { damage = 0.10, armor = 3.6, healing = -0.75 }, damage = 0, perRank = nil, rankExtras = nil })
Copy("SWIPE", "PRIMAL_BITE", "Primal Bite", "Feral capstone: a brutal finishing strike against nearby foes.", { icon = "Interface\\Icons\\Ability_Racial_Cannibalize", type = "slash", cooldown = 1.8, damage = 54, radius = 112, arcWidth = 2.0, perRank = nil, rankExtras = nil })
Copy("THORNS", "SHIFTING_POWER", "Shifting Power", "Feral capstone: a cat-form flurry of nature blades.", { icon = "Interface\\Icons\\Spell_Druid_Displacement", type = "orbit", cooldown = 0.1, damage = 38, radius = 88, blades = 5, spinSpeed = 4.5, hitInterval = 0.3, size = 18, perRank = nil, rankExtras = nil })
Copy("REGROWTH", "WILD_GROWTH", "Wild Growth", "Restoration capstone: a strong recurring burst of nature healing.", { icon = "Interface\\Icons\\Ability_Druid_Flourish", type = "heal", cooldown = 7, healAmount = 38, damage = 0 })
Copy("THORNS", "FERAL_FORMS", "Feral Forms", "Automatically shifts to Cat Form for offense and Bear Form when health is low.", { icon = "Interface\\Icons\\Ability_Druid_CatForm", type = "form", cost = 0, cooldown = 1.1, damage = 0, formDuration = 2.2, bearBelow = 0.45, catAbove = 0.70, forms = { BEAR = { name = "Bear", icon = "Interface\\Icons\\Ability_Racial_BearForm", color = { 0.92, 0.58, 0.25 }, bonuses = { armor = 2.0, maxHP = 18, damageReduction = 0.08, damage = -0.05, moveSpeed = -0.08 } }, CAT = { name = "Cat", icon = "Interface\\Icons\\Ability_Druid_CatForm", color = { 0.95, 0.72, 0.35 }, bonuses = { damage = 0.08, crit = 0.03, moveSpeed = 0.12 } } }, perRank = {}, rankExtras = {} })
Copy("WRATH", "STARFIRE", "Starfire", "Calls a bright lunar bolt that bursts across the target area.", { icon = "Interface\\Icons\\Spell_Arcane_StarFire", type = "pyroblast", cooldown = 2.5, damage = 54, speed = 300, size = 22, blastRadius = 56, color = { 0.76, 0.74, 1.0 }, perRank = { damage = 13, cooldownMult = 0.94 } })

Data.CLASSES.DRUID.startWeapon = "WRATH"
Data.CLASSES.DRUID.startWeapons = { "HEALING_TOUCH", "MARK_OF_THE_WILD", "WRATH" }
Data.ApplyClassProfile("DRUID",
    { strength = 14, agility = 17, stamina = 18, intellect = 20, spirit = 20 },
    "Shapeshifter who calls on Balance damage, Feral combat, or Restoration healing.",
    "Druids adapt their primary attribute to form and focus; Spirit helps sustain healing.",
    {
        BALANCE = {
            roles = { "Ranged DPS" }, primaryAttribute = "intellect", damageType = "nature",
            statPriority = { "Intellect", "Spell Haste", "Critical Strike", "Spirit" },
            bonuses = { damage = 0.045, area = 0.025 },
            spellPool = { "WRATH", "MOONFIRE", "INSECT_SWARM", "HURRICANE", "FAERIE_FIRE" }, bonusSpells = { "STARFIRE" },
            capstoneSpells = { "MOONKIN_FORM" },
            majorTalents = {
                { name = "Eclipse", key = "crit", value = 0.012, icon = "Interface\\Icons\\Ability_Druid_Eclipse", desc = "Alternating nature and lunar attacks hit harder." },
                { name = "Dreamstate", key = "resourceRegen", value = 0.9, icon = "Interface\\Icons\\Ability_Druid_Dreamstate", desc = "Improves mana recovery." },
                { name = "Starlight Wrath", key = "cooldown", value = 0.018, icon = "Interface\\Icons\\Spell_Nature_AbolishMagic", desc = "Wrath and Starfire return sooner." },
            },
            extraTalent = { name = "Moon & Stars", key = "damage", value = 0.02, icon = "Interface\\Icons\\Spell_Nature_StarFall", desc = "Improves the damage of lunar and stellar spells." },
            capstoneTalent = { name = "Moonkin Form", icon = "Interface\\Icons\\Spell_Nature_ForceOfNature", desc = "Unlocks a form that increases nature damage and armor while reducing healing." },
        },
        FERAL = {
            roles = { "Tank", "Melee DPS" }, primaryAttribute = "agility", damageType = "physical",
            statPriority = { "Agility", "Stamina", "Strength", "Armor" },
            bonuses = { maxHP = 14, armor = 0.8, damageReduction = 0.04, damage = 0.025 },
            spellPool = { "SWIPE", "LACERATE", "THORNS", "FAERIE_FIRE", "ENTANGLING_ROOTS" },
            capstoneSpells = { "PRIMAL_BITE", "SHIFTING_POWER", "FERAL_FORMS" },
            majorTalents = {
                { name = "Mangle", key = "damage", value = 0.025, icon = "Interface\\Icons\\Ability_Druid_Mangle", desc = "Increases the damage of Feral attacks." },
                { name = "Berserk", key = "cooldown", value = 0.018, icon = "Interface\\Icons\\Ability_Druid_Berserk", desc = "Improves the pace of Feral techniques." },
                { name = "Shredding Attacks", key = "crit", value = 0.012, icon = "Interface\\Icons\\Spell_Shadow_VampiricAura", desc = "Claw attacks find more critical openings." },
            },
            capstoneTalent = { name = "Feral Forms", icon = "Interface\\Icons\\Ability_Druid_CatForm", desc = "Unlocks adaptive Cat and Bear forms. Cat is the default; Bear Form activates at low health." },
        },
        RESTORATION = {
            roles = { "Healer", "Support" }, primaryAttribute = "spirit", damageType = "nature",
            statPriority = { "Spirit", "Healing", "Intellect", "Stamina" },
            bonuses = { regen = 0.65, healing = 0.12 },
            spellPool = { "REGROWTH", "THORNS", "MOONFIRE", "ENTANGLING_ROOTS", "FAERIE_FIRE" },
            capstoneSpells = { "WILD_GROWTH" },
            majorTalents = {
                { name = "Bloom", key = "regen", value = 0.18, icon = "Interface\\Icons\\INV_Misc_Herb_Felblossom", desc = "Restores health steadily." },
                { name = "Swiftmend", key = "healing", value = 0.04, icon = "Interface\\Icons\\INV_Relics_IdolOfRejuvenation", desc = "Improves direct healing." },
                { name = "Gift of Nature", key = "healing", value = 0.04, icon = "Interface\\Icons\\Spell_Nature_ProtectionFormNature", desc = "Strengthens all restorative spells." },
            },
            capstoneTalent = { name = "Wild Growth", icon = "Interface\\Icons\\Ability_Druid_Flourish", desc = "Unlocks a large recurring self-heal." },
        },
    })
