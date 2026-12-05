local _, NS = ...
local Data = NS.Data

-- These are the real spell-granting talent nodes in each Forever tree. Their
-- unlocks use the exact spell record and icon registered by that class.
local LINKS = {
    WARRIOR = { ["Mortal Strike"] = "MORTAL_STRIKE", ["Bloodthirst"] = "BLOODTHIRST", ["Shield Slam"] = "SHIELD_SLAM", ["Improved Whirlwind"] = "WHIRLWIND", ["Improved Execute"] = "EXECUTE", ["Improved Rend"] = "REND", ["Improved Charge"] = "CHARGE" },
    MAGE = { ["Missile Barrage"] = "ARCANE_MISSILES", ["Improved Counterspell"] = "COUNTERSPELL", ["Arcane Power"] = "ARCANE_POWER", ["Pyroblast"] = "PYROBLAST", ["Combustion"] = "COMBUSTION", ["Improved Frostbolt"] = "FROSTBOLT", ["Improved Cone of Cold"] = "CONE_OF_COLD", ["Ice Barrier"] = "ICE_BARRIER" },
    HUNTER = { ["Bestial Wrath"] = "BESTIAL_WRATH", ["Improved Stings"] = "SERPENT_STING", ["Improved Arcane Shot"] = "ARCANE_SHOT", ["Barrage"] = "MULTI_SHOT", ["Clever Traps"] = "EXPLOSIVE_TRAP", ["Trueshot Aura"] = "TRUESHOT_AURA" },
    PALADIN = { ["Seal of Command"] = "SEAL_OF_COMMAND", ["Consecrated Ground"] = "CONSECRATION", ["Holy Shock"] = "HOLY_SHOCK", ["Holy Shield"] = "HOLY_SHIELD", ["Divine Favor"] = "DIVINE_FAVOR", ["Improved Hammer of Justice"] = "HAMMER_OF_JUSTICE", ["Improved Judgement"] = "JUDGEMENT", ["Repentance"] = "REPENTANCE" },
    ROGUE = { ["Blade Flurry"] = "BLADE_FLURRY", ["Adrenaline Rush"] = "ADRENALINE_RUSH", ["Improved Kidney Shot"] = "KIDNEY_SHOT", ["Improved Ambush"] = "AMBUSH", ["Riposte"] = "RIPOSTE" },
    PRIEST = { ["Shadowform"] = "SHADOWFORM", ["Vampiric Embrace"] = "VAMPIRIC_EMBRACE", ["Holy Nova"] = "HOLY_NOVA", ["Mind Flay"] = "MIND_FLAY", ["Improved Mind Blast"] = "MIND_BLAST", ["Improved Shadow Word: Pain"] = "SHADOW_WORD_PAIN", ["Improved Renew"] = "RENEW", ["Power Infusion"] = "POWER_INFUSION" },
    WARLOCK = { ["Conflagrate"] = "CONFLAGRATE", ["Demonic Sacrifice"] = "DEMONIC_SACRIFICE", ["Improved Corruption"] = "CORRUPTION", ["Improved Drains"] = "DRAIN_LIFE", ["Soul Link"] = "SOUL_LINK", ["Shadowburn"] = "SHADOWBURN" },
    SHAMAN = { ["Stormstrike"] = "STORMSTRIKE", ["Improved Lightning Shield"] = "LIGHTNING_SHIELD", ["Nature's Swiftness"] = "SHAMAN_NATURES_SWIFTNESS" },
    DRUID = { ["Moonkin Form"] = "MOONKIN_FORM", ["Swiftmend"] = "SWIFTMEND", ["Improved Entangling Roots"] = "ENTANGLING_ROOTS", ["Improved Starfire"] = "STARFIRE", ["Shredding Attacks"] = "SHRED", ["Improved Rejuvenation"] = "REJUVENATION", ["Improved Regrowth"] = "REGROWTH", ["Nature's Swiftness"] = "DRUID_NATURES_SWIFTNESS", ["Insect Swarm"] = "INSECT_SWARM" },
}

for classId, links in pairs(LINKS) do
    for _, branch in ipairs(Data.CLASS_TALENTS[classId] or {}) do
        for _, node in ipairs(branch.nodes or {}) do
            local spellId = links[node.name]
            if spellId and Data.WEAPONS[spellId] then
                node.spellUnlocks = { spellId }
                -- Talents that both improve and teach a spell apply their
                -- numeric modifier to that ability only, not the whole class.
                if (node.key == "damage" or node.key == "cooldown") and (node.value or 0) ~= 0 then
                    node.spellBonus = { spellId = spellId, key = node.key, value = node.value }
                end
            end
            if classId == "DRUID" and node.name == "Nature's Reach" then
                node.key = "spellRange"
                node.value = 0.10
                node.spellModifiers = { "WRATH", "MOONFIRE", "STARFIRE", "HURRICANE", "FAERIE_FIRE", "INSECT_SWARM" }
            end
        end
    end
end
