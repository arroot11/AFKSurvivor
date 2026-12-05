local ADDON_NAME, NS = ...

-- Level-up tools, both limited to the current run: paid rerolls and blocks.
-- The run state (run.rerollCount, run.blocksLeft, run.blocked) is set in Vendor:OnRunStart.
local Filter = {}
NS.Filter = Filter

local BLOCK_W, BLOCK_H = 80, 18

function Filter:Init(ui)
    -- Reroll button on the level-up dialog
    local rb = CreateFrame("Button", nil, ui.levelUpModal, "UIPanelButtonTemplate")
    rb:SetSize(170, 24)
    rb:SetPoint("BOTTOM", 0, 10)
    rb:SetScript("OnClick", function()
        NS.Engine:RerollChoices()
    end)
    self.rerollBtn = rb

    -- Block button in the top-right corner of each upgrade card
    self.blockBtns = {}
    for i, card in ipairs(ui.levelUpCards) do
        local b = CreateFrame("Button", nil, card.frame, "UIPanelButtonTemplate")
        b:SetSize(BLOCK_W, BLOCK_H)
        -- Keep the block control above the choice icon and wide enough for its count.
        b:SetPoint("TOPRIGHT", card.frame, "TOPRIGHT", -6, -2)
        b:SetText("Block")
        local idx = i
        b:SetScript("OnClick", function()
            NS.Engine:BlockChoice(idx)
        end)
        self.blockBtns[i] = b
    end

    self:UpdateReroll()
end

-- Refreshes the reroll and block buttons. Called each time the level-up dialog opens.
function Filter:UpdateReroll()
    local run = NS.Engine.run
    local cost = NS.Engine:GetRerollCost()
    local canAfford = run and NS.Engine:GetSpendableGold() >= cost
    local blocksLeft = (run and run.blocksLeft) or 0

    if self.rerollBtn then
        self.rerollBtn:SetText("Reroll (R): " .. cost .. "g")
        if canAfford then
            self.rerollBtn:Enable()
        else
            self.rerollBtn:Disable()
        end
    end

    for i, b in ipairs(self.blockBtns or {}) do
        local c = run and run.currentChoices and run.currentChoices[i]
        local blockable = c and blocksLeft > 0 and c.kind ~= "gold" and c.kind ~= "heal"
        b:SetText("Block (" .. blocksLeft .. ")")
        if blockable then
            b:Enable()
        else
            b:Disable()
        end
    end
end
