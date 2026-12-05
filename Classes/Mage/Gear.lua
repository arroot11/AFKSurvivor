local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("MAGE", {
    [0] = { name = "Magister's Regalia", pieces = {
        head = "Magister's Crown", shoulders = "Magister's Mantle", chest = "Magister's Robes", wrists = "Magister's Bindings",
        hands = "Magister's Gloves", waist = "Magister's Belt", legs = "Magister's Leggings", feet = "Magister's Boots",
    } },
    [1] = { name = "Arcanist Regalia", pieces = {
        head = "Arcanist Crown", shoulders = "Arcanist Mantle", chest = "Arcanist Robes", wrists = "Arcanist Bindings",
        hands = "Arcanist Gloves", waist = "Arcanist Belt", legs = "Arcanist Leggings", feet = "Arcanist Boots",
    }, bonuses = { [3] = { damage = 0.08 }, [5] = { cooldown = 0.05 }, [8] = { area = 0.12, damage = 0.04 } } },
})

Data.RegisterClassStarterWeapon("MAGE", { name = "Worn Apprentice Staff", icon = "Interface\\Icons\\INV_Staff_01" })
