local _, NS = ...
local Data = NS.Data

Data.RegisterClassGear("WARRIOR", {
    [0] = { name = "Battlegear of Valor", pieces = {
        head = "Helm of Valor", shoulders = "Spaulders of Valor", chest = "Breastplate of Valor", wrists = "Bracers of Valor",
        hands = "Gauntlets of Valor", waist = "Belt of Valor", legs = "Legplates of Valor", feet = "Boots of Valor",
    } },
    [1] = { name = "Battlegear of Might", pieces = {
        head = "Helm of Might", shoulders = "Pauldrons of Might", chest = "Breastplate of Might", wrists = "Bracers of Might",
        hands = "Gauntlets of Might", waist = "Belt of Might", legs = "Legplates of Might", feet = "Sabatons of Might",
    }, bonuses = { [3] = { armor = 2 }, [5] = { damage = 0.06 }, [8] = { maxHP = 35, damageReduction = 0.03 } } },
})

Data.RegisterClassStarterWeapon("WARRIOR", { name = "Cracked Shortblade", icon = "Interface\\Icons\\INV_Sword_01" })
