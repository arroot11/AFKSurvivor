local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("PALADIN", {
    [0] = { name = "Lightforge Armor", pieces = {
        head = "Lightforge Helm", shoulders = "Lightforge Spaulders", chest = "Lightforge Breastplate", wrists = "Lightforge Bracers",
        hands = "Lightforge Gauntlets", waist = "Lightforge Belt", legs = "Lightforge Legplates", feet = "Lightforge Boots",
    } },
    [1] = { name = "Lawbringer Armor", pieces = {
        head = "Lawbringer Helm", shoulders = "Lawbringer Spaulders", chest = "Lawbringer Chestguard", wrists = "Lawbringer Bracers",
        hands = "Lawbringer Gauntlets", waist = "Lawbringer Belt", legs = "Lawbringer Legplates", feet = "Lawbringer Boots",
    }, bonuses = { [3] = { armor = 3 }, [5] = { damageReduction = 0.04 }, [8] = { regen = 0.50, maxHP = 25 } } },
})

Data.RegisterClassStarterWeapon("PALADIN", { name = "Chipped Mace", icon = "Interface\\Icons\\INV_Mace_01" })
