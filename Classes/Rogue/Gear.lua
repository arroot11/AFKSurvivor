local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("ROGUE", {
    [0] = { name = "Shadowcraft Armor", pieces = {
        head = "Shadowcraft Cap", shoulders = "Shadowcraft Spaulders", chest = "Shadowcraft Tunic", wrists = "Shadowcraft Bracers",
        hands = "Shadowcraft Gloves", waist = "Shadowcraft Belt", legs = "Shadowcraft Pants", feet = "Shadowcraft Boots",
    } },
    [1] = { name = "Nightslayer Armor", pieces = {
        head = "Nightslayer Cover", shoulders = "Nightslayer Shoulder Pads", chest = "Nightslayer Chestpiece", wrists = "Nightslayer Bracelets",
        hands = "Nightslayer Gloves", waist = "Nightslayer Belt", legs = "Nightslayer Pants", feet = "Nightslayer Boots",
    }, bonuses = { [3] = { crit = 0.06 }, [5] = { cooldown = 0.06 }, [8] = { moveSpeed = 0.10, damage = 0.04 } } },
})

Data.RegisterClassStarterWeapon("ROGUE", { name = "Dull Dagger", icon = "Interface\\Icons\\INV_Weapon_ShortBlade_01" })
