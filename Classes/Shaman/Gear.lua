local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("SHAMAN", {
    [0] = { name = "The Elements", pieces = {
        head = "Coif of Elements", shoulders = "Pauldrons of Elements", chest = "Vest of Elements", wrists = "Bindings of Elements",
        hands = "Gauntlets of Elements", waist = "Cord of Elements", legs = "Kilt of Elements", feet = "Boots of Elements",
    } },
    [1] = { name = "The Earthfury", pieces = {
        head = "Earthfury Helmet", shoulders = "Earthfury Epaulets", chest = "Earthfury Vestments", wrists = "Earthfury Bracers",
        hands = "Earthfury Gauntlets", waist = "Earthfury Belt", legs = "Earthfury Legguards", feet = "Earthfury Boots",
    }, bonuses = { [3] = { area = 0.08 }, [5] = { cooldown = 0.05 }, [8] = { damage = 0.06, regen = 0.30 } } },
})

Data.RegisterClassStarterWeapon("SHAMAN", { name = "Crude Stone Maul", icon = "Interface\\Icons\\INV_Hammer_01" })
