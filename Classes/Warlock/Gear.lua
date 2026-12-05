local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("WARLOCK", {
    [0] = { name = "Dreadmist Raiment", pieces = {
        head = "Dreadmist Mask", shoulders = "Dreadmist Mantle", chest = "Dreadmist Robe", wrists = "Dreadmist Bracers",
        hands = "Dreadmist Wraps", waist = "Dreadmist Belt", legs = "Dreadmist Leggings", feet = "Dreadmist Sandals",
    } },
    [1] = { name = "Felheart Raiment", pieces = {
        head = "Felheart Horns", shoulders = "Felheart Shoulder Pads", chest = "Felheart Robes", wrists = "Felheart Bracers",
        hands = "Felheart Gloves", waist = "Felheart Belt", legs = "Felheart Pants", feet = "Felheart Slippers",
    }, bonuses = { [3] = { damage = 0.07 }, [5] = { crit = 0.04 }, [8] = { regen = 0.45, damage = 0.05 } } },
})

Data.RegisterClassStarterWeapon("WARLOCK", { name = "Splintered Wand", icon = "Interface\\Icons\\INV_Wand_01" })
