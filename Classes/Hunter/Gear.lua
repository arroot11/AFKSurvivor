local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("HUNTER", {
    [0] = { name = "Beaststalker Armor", pieces = {
        head = "Beaststalker's Cap", shoulders = "Beaststalker's Mantle", chest = "Beaststalker's Tunic", wrists = "Beaststalker's Bindings",
        hands = "Beaststalker's Gloves", waist = "Beaststalker's Belt", legs = "Beaststalker's Pants", feet = "Beaststalker's Boots",
    } },
    [1] = { name = "Giantstalker Armor", pieces = {
        head = "Giantstalker's Helmet", shoulders = "Giantstalker's Epaulets", chest = "Giantstalker's Breastplate", wrists = "Giantstalker's Bracers",
        hands = "Giantstalker's Gloves", waist = "Giantstalker's Belt", legs = "Giantstalker's Leggings", feet = "Giantstalker's Boots",
    }, bonuses = { [3] = { damage = 0.06 }, [5] = { crit = 0.04 }, [8] = { moveSpeed = 0.10, pickup = 0.08 } } },
})

Data.RegisterClassStarterWeapon("HUNTER", { name = "Frayed Shortbow", icon = "Interface\\Icons\\INV_Weapon_Bow_01" })
