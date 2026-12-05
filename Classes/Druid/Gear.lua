local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("DRUID", {
    [0] = { name = "Wildheart Raiment", pieces = {
        head = "Wildheart Cowl", shoulders = "Wildheart Spaulders", chest = "Wildheart Vest", wrists = "Wildheart Bracers",
        hands = "Wildheart Gloves", waist = "Wildheart Belt", legs = "Wildheart Kilt", feet = "Wildheart Boots",
    } },
    [1] = { name = "Cenarion Raiment", pieces = {
        head = "Cenarion Helm", shoulders = "Cenarion Spaulders", chest = "Cenarion Vestments", wrists = "Cenarion Bracers",
        hands = "Cenarion Gloves", waist = "Cenarion Belt", legs = "Cenarion Leggings", feet = "Cenarion Boots",
    }, bonuses = { [3] = { regen = 0.25 }, [5] = { moveSpeed = 0.06 }, [8] = { maxHP = 30, area = 0.08 } } },
})

Data.RegisterClassStarterWeapon("DRUID", { name = "Gnarled Branch", icon = "Interface\\Icons\\INV_Staff_02" })
