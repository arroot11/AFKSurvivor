local ADDON_NAME, NS = ...
local Data = NS.Data

local Vendor = {}
NS.Vendor = Vendor

local floor, min, max, cos, sin, random = math.floor, math.min, math.max, math.cos, math.sin, math.random
local TWO_PI = math.pi * 2

Vendor.SPAWN_TIMES = { 240, 480, 720 } -- run seconds (4:00, 8:00, 12:00)
Vendor.LIFETIME = 75                   -- seconds the merchant stays if not visited
Vendor.TOUCH_RADIUS = 46               -- walk into him to open the shop
Vendor.SPAWN_DIST = 115                -- spawn distance from the player
Vendor.SHOP_SIZE = 4

-- Run-only stock using Classic WoW consumables. Each visit shows SHOP_SIZE random items, each sellable once.
Vendor.STOCK = {
    {
        id = "MAJOR_HEALING", name = "Major Healing Potion", icon = "Interface\\Icons\\INV_Potion_54", cost = 35,
        desc = "Restore 50% of max HP.",
        apply = function(eng, run)
            local p = run.player
            p.hp = min(p.maxHP, p.hp + p.maxHP * 0.5)
            eng:AddFloatingText(p.x, p.y + 22, "+HEAL", { 0.3, 1.0, 0.45 }, 1.0)
        end,
    },
    {
        id = "RUNECLOTH_BANDAGE", name = "Heavy Runecloth Bandage", icon = "Interface\\Icons\\Spell_Holy_GreaterHeal", cost = 15,
        desc = "Restore 20 HP immediately.",
        apply = function(eng, run)
            local p = run.player
            p.hp = min(p.maxHP, p.hp + 20)
            eng:AddFloatingText(p.x, p.y + 22, "+20 HP", { 0.3, 1.0, 0.45 }, 1.0)
        end,
    },
    {
        id = "SUPREME_POWER", name = "Flask of Supreme Power", icon = "Interface\\Icons\\Spell_Nature_Strength", cost = 40,
        desc = "+30% Damage for 25 seconds.",
        apply = function(eng, run)
            run.vendorBuffs.power = 25
            eng:AddFloatingText(run.player.x, run.player.y + 22, "POWER!", { 1.0, 0.5, 0.2 }, 1.0)
        end,
    },
    {
        id = "MONGOOSE", name = "Elixir of the Mongoose", icon = "Interface\\Icons\\INV_Boots_05", cost = 30,
        desc = "+30% Move Speed for 20 seconds.",
        apply = function(eng, run)
            run.vendorBuffs.swift = 20
            eng:AddFloatingText(run.player.x, run.player.y + 22, "MONGOOSE!", { 0.55, 0.95, 0.45 }, 1.0)
        end,
    },
    {
        id = "FORTITUDE", name = "Elixir of Fortitude", icon = "Interface\\Icons\\Spell_Holy_WordFortitude", cost = 45,
        desc = "+25 Max HP for the rest of this run.",
        apply = function(eng, run)
            local p = run.player
            p.maxHP = p.maxHP + 25
            p.hp = min(p.maxHP, p.hp + 25)
            eng:AddFloatingText(p.x, p.y + 22, "+25 MAX HP", { 0.3, 1.0, 0.45 }, 1.0)
        end,
    },
    {
        id = "PROTECTION", name = "Scroll of Protection", icon = "Interface\\Icons\\INV_Misc_Note_01", cost = 25,
        desc = "+3 Armor for the rest of this run.",
        apply = function(eng, run)
            run.vendorBuffs.armor = run.vendorBuffs.armor + 3
            eng:AddFloatingText(run.player.x, run.player.y + 22, "+3 ARMOR", { 0.72, 0.76, 0.82 }, 1.0)
        end,
    },
    {
        id = "DUST_DISAPPEARANCE", name = "Dust of Disappearance", icon = "Interface\\Icons\\Ability_Stealth", cost = 50,
        desc = "Invulnerable for 3 seconds.",
        apply = function(eng, run)
            run.player.iFrames = max(run.player.iFrames, 3)
            eng:AddFloatingText(run.player.x, run.player.y + 22, "INVULNERABLE", { 0.65, 0.85, 1.0 }, 1.0)
        end,
    },
}

local function Spendable(run)
    return (run.goldEarned or 0) - (run.goldSpent or 0)
end

-- Called from Engine:ResetRun
function Vendor:OnRunStart(run)
    run.goldSpent = 0
    run.rerollCount = 0
    run.blocksLeft = 2
    run.blocked = {}
    run.vendorBuffs = { power = 0, swift = 0, armor = 0 }
    run.vendor = { idx = 1, npc = nil, stock = nil, sold = {} }
    self:HideShop()
    if self.npcFrame then self.npcFrame:Hide() end
end

-- Called every Engine:Update tick while PLAYING
function Vendor:OnRunUpdate(eng, dt)
    local run = eng.run
    if not run or not run.vendor then return end
    local v = run.vendor
    local b = run.vendorBuffs

    if b.power > 0 then b.power = max(0, b.power - dt) end
    if b.swift > 0 then b.swift = max(0, b.swift - dt) end

    if v.npc then
        v.npc.life = v.npc.life - dt
        local p = run.player
        local dx, dy = v.npc.x - p.x, v.npc.y - p.y
        if dx * dx + dy * dy <= Vendor.TOUCH_RADIUS * Vendor.TOUCH_RADIUS then
            self:OpenShop(eng)
            return
        end
        if v.npc.life <= 0 then
            v.npc = nil
        end
    end

    local nextT = Vendor.SPAWN_TIMES[v.idx]
    if nextT and run.elapsed >= nextT then
        v.idx = v.idx + 1
        self:Spawn(run)
    end
end

function Vendor:Spawn(run)
    local p = run.player
    local ang = random() * TWO_PI
    run.vendor.npc = {
        x = p.x + cos(ang) * Vendor.SPAWN_DIST,
        y = p.y + sin(ang) * Vendor.SPAWN_DIST,
        life = Vendor.LIFETIME,
    }
    if NS.UI then
        NS.UI:ShowBanner("A Traveling Merchant has arrived!", { 0.95, 0.85, 0.35 })
    end
end

function Vendor:BuildStock(run)
    local pool = {}
    for i, item in ipairs(Vendor.STOCK) do pool[i] = item end
    local picks = {}
    for _ = 1, min(Vendor.SHOP_SIZE, #pool) do
        local idx = random(1, #pool)
        table.insert(picks, table.remove(pool, idx))
    end
    run.vendor.stock = picks
    run.vendor.sold = {}
end

function Vendor:OpenShop(eng)
    local run = eng.run
    run.vendor.npc = nil
    eng.keysDown = {}
    eng.mouseHeld = false
    eng.state = "SHOP"
    self:BuildStock(run)
    self:ShowShop(eng)
end

function Vendor:CloseShop(eng)
    if eng.state ~= "SHOP" then return end
    self:HideShop()
    if eng.run and eng.run.pendingLevelUps > 0 then
        eng:TriggerNextLevelUp()
    else
        eng.state = "PLAYING"
    end
end

function Vendor:Buy(eng, i)
    local run = eng.run
    if not run or eng.state ~= "SHOP" then return end
    local item = run.vendor.stock and run.vendor.stock[i]
    if not item or run.vendor.sold[i] then return end

    if Spendable(run) < item.cost then
        eng:AddFloatingText(run.player.x, run.player.y + 22, "Not enough gold", { 1.0, 0.3, 0.3 }, 1.0)
        return
    end

    run.goldSpent = (run.goldSpent or 0) + item.cost
    run.vendor.sold[i] = true
    item.apply(eng, run)
    eng.PlaySFX("LOOTWINDOWCOINSOUND")
    self:RefreshShop(eng)
end

-- Returns true if the key was handled by the shop
function Vendor:HandleKey(key)
    local eng = NS.Engine
    if key == "1" or key == "2" or key == "3" or key == "4" then
        self:Buy(eng, tonumber(key))
        return true
    end
    if key == "SPACE" or key == "ENTER" or key == "ESCAPE" then
        self:CloseShop(eng)
        return true
    end
    return false
end

-- Frames (built once by UI:Init)
function Vendor:Init(ui)
    self.ui = ui
    local arena = ui.arena

    local npc = CreateFrame("Frame", nil, arena)
    npc:SetSize(30, 30)
    npc:SetFrameLevel(arena:GetFrameLevel() + 9)
    local ring = npc:CreateTexture(nil, "BACKGROUND")
    ring:SetAllPoints()
    ring:SetTexture("Interface\\Buttons\\WHITE8X8")
    ring:SetVertexColor(0.95, 0.8, 0.25, 1)
    local icon = npc:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", -2, 2)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_08")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local label = npc:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("BOTTOM", npc, "TOP", 0, 2)
    label:SetText("|cffffd100Merchant|r")
    npc:Hide()
    self.npcFrame = npc

    local shop = CreateFrame("Frame", "AFKSurvivorsShop", arena, "BackdropTemplate")
    shop:SetSize(430, 330)
    shop:SetPoint("CENTER")
    shop:SetFrameLevel(arena:GetFrameLevel() + 27)
    shop:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    shop:SetBackdropColor(0.08, 0.07, 0.08, 0.97)
    shop:EnableMouse(true)
    shop:Hide()

    local title = shop:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -18)
    title:SetText("|cffffd100Traveling Merchant|r")

    local goldFS = shop:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    goldFS:SetPoint("TOP", 0, -44)
    self.goldFS = goldFS

    self.rows = {}
    for i = 1, Vendor.SHOP_SIZE do
        local row = CreateFrame("Frame", nil, shop, "BackdropTemplate")
        row:SetSize(390, 46)
        row:SetPoint("TOP", 0, -68 - (i - 1) * 52)
        row:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 10,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        row:SetBackdropColor(0.09, 0.08, 0.10, 0.95)
        row:SetBackdropBorderColor(0.45, 0.40, 0.25, 0.9)

        local rIcon = row:CreateTexture(nil, "ARTWORK")
        rIcon:SetSize(30, 30)
        rIcon:SetPoint("LEFT", 8, 0)
        rIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local nameFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        nameFS:SetPoint("TOPLEFT", rIcon, "TOPRIGHT", 8, -2)

        local descFS = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        descFS:SetPoint("TOPLEFT", nameFS, "BOTTOMLEFT", 0, -2)
        descFS:SetWidth(260)
        descFS:SetJustifyH("LEFT")

        local buy = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        buy:SetSize(80, 24)
        buy:SetPoint("RIGHT", -8, 0)
        local idx = i
        buy:SetScript("OnClick", function()
            Vendor:Buy(NS.Engine, idx)
        end)

        self.rows[i] = { frame = row, icon = rIcon, nameFS = nameFS, descFS = descFS, buy = buy }
    end

    local leave = CreateFrame("Button", nil, shop, "UIPanelButtonTemplate")
    leave:SetSize(150, 26)
    leave:SetPoint("BOTTOM", 0, 16)
    leave:SetText("Leave (Space)")
    leave:SetScript("OnClick", function()
        Vendor:CloseShop(NS.Engine)
    end)

    self.shopFrame = shop
end

function Vendor:RefreshShop(eng)
    local run = eng.run
    if not self.shopFrame or not run then return end
    self.goldFS:SetText("|cffffd100Your Run Gold: " .. Spendable(run) .. "g|r")
    for i, row in ipairs(self.rows) do
        local item = run.vendor.stock and run.vendor.stock[i]
        if item then
            row.frame:Show()
            row.icon:SetTexture(item.icon)
            row.nameFS:SetText(item.name .. "  |cffaaaaaa[" .. i .. "]|r")
            row.descFS:SetText(item.desc)
            if run.vendor.sold[i] then
                row.buy:SetText("Sold")
                row.buy:Disable()
            else
                row.buy:SetText(item.cost .. "g")
                if Spendable(run) >= item.cost then
                    row.buy:Enable()
                else
                    row.buy:Disable()
                end
            end
        else
            row.frame:Hide()
        end
    end
end

function Vendor:ShowShop(eng)
    if not self.shopFrame then return end
    self:RefreshShop(eng)
    self.shopFrame:Show()
end

function Vendor:HideShop()
    if self.shopFrame then self.shopFrame:Hide() end
end

-- Called every UI frame while a run is on screen
function Vendor:Render()
    if not self.npcFrame or not self.ui then return end
    local eng = NS.Engine
    local run = eng.run
    local visible = run and run.vendor and run.vendor.npc
        and (eng.state == "PLAYING" or eng.state == "PAUSED" or eng.state == "LEVELUP")
    if visible then
        local v = run.vendor.npc
        local p = run.player
        self.npcFrame:ClearAllPoints()
        self.npcFrame:SetPoint("CENTER", self.ui.arena, "CENTER", v.x - p.x, v.y - p.y)
        self.npcFrame:Show()
    else
        self.npcFrame:Hide()
    end
end
