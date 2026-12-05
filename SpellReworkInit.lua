local _, NS = ...
local Data = NS.Data

-- Discard the previous prototype kit and copied cross-class spells. Each class
-- registers its own Forever spellbook abilities in its own folder afterward.
Data.WEAPONS = {}
Data.EVOLUTIONS = {}
Data.CLASS_WEAPON_COPIES = {}
for _, classId in ipairs(Data.CLASS_ORDER) do
    local class = Data.CLASSES[classId]
    class.spellAdjustments = nil
    class.startWeapons = nil
    class.startWeapon = nil
    class.spellPool = nil
end
