local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("PRIEST", {
    [0] = { name = "Vestments of the Devout", pieces = {
        head = "Devout Crown", shoulders = "Devout Mantle", chest = "Devout Robe", wrists = "Devout Bracers",
        hands = "Devout Gloves", waist = "Devout Belt", legs = "Devout Skirt", feet = "Devout Sandals",
    } },
    [1] = { name = "Vestments of Prophecy", pieces = {
        head = "Circlet of Prophecy", shoulders = "Mantle of Prophecy", chest = "Robes of Prophecy", wrists = "Vambraces of Prophecy",
        hands = "Gloves of Prophecy", waist = "Girdle of Prophecy", legs = "Pants of Prophecy", feet = "Boots of Prophecy",
    }, bonuses = { [3] = { maxHP = 20 }, [5] = { regen = 0.45 }, [8] = { damage = 0.06, damageReduction = 0.03 } } },
})

Data.RegisterClassStarterWeapon("PRIEST", { name = "Worn Initiate Staff", icon = "Interface\\Icons\\INV_Staff_03" })
