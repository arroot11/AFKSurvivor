local ADDON_NAME, NS = ...

-- Shared WoW Forever inspired surfaces and navigation tabs.
local Style = {}
NS.Style = Style
local min = math.min

local PANEL_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 32,
    edgeSize = 14,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
}

local SLOT_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 32,
    edgeSize = 10,
    insets = { left = 2, right = 2, top = 2, bottom = 2 },
}

function Style.ApplyDialog(frame)
    if not frame or not frame.SetBackdrop then return end
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    frame:SetBackdropColor(0.36, 0.23, 0.12, 0.96)
end

function Style.ApplyPanel(frame, r, g, b, a, br, bg, bb, ba)
    if not frame or not frame.SetBackdrop then return end
    frame:SetBackdrop(PANEL_BACKDROP)
    -- A warm tint lets Blizzard's built-in panel grain show through.
    frame:SetBackdropColor(
        min(0.48, 0.22 + (r or 0.13) * 0.48),
        min(0.34, 0.13 + (g or 0.078) * 0.44),
        min(0.20, 0.045 + (b or 0.038) * 0.34),
        a or 0.96
    )
    frame:SetBackdropBorderColor(
        min(1, 0.28 + (br or 0.68) * 0.62),
        min(0.85, 0.16 + (bg or 0.48) * 0.62),
        min(0.55, 0.06 + (bb or 0.23) * 0.62),
        ba or 1
    )
end

function Style.ApplySlot(frame, r, g, b, a, br, bg, bb, ba)
    if not frame or not frame.SetBackdrop then return end
    frame:SetBackdrop(SLOT_BACKDROP)
    frame:SetBackdropColor(
        min(0.42, 0.18 + (r or 0.10) * 0.42),
        min(0.30, 0.10 + (g or 0.065) * 0.38),
        min(0.18, 0.035 + (b or 0.035) * 0.32),
        a or 0.96
    )
    frame:SetBackdropBorderColor(
        min(1, 0.26 + (br or 0.48) * 0.58),
        min(0.82, 0.15 + (bg or 0.34) * 0.58),
        min(0.52, 0.055 + (bb or 0.18) * 0.58),
        ba or 1
    )
end

function Style.CreateTab(parent, width, height, label, icon, onClick, classId)
    local tab = CreateFrame("Button", nil, parent, "BackdropTemplate")
    tab:SetSize(width, height)
    tab:SetBackdrop(SLOT_BACKDROP)
    tab:SetBackdropColor(0.16, 0.10, 0.05, 0.98)
    tab:SetBackdropBorderColor(0.43, 0.31, 0.16, 0.92)
    tab.labelText = tab:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tab.labelText:SetJustifyH("CENTER")
    if icon then
        local tex = tab:CreateTexture(nil, "ARTWORK")
        tex:SetSize(height - 8, height - 8)
        tex:SetPoint("LEFT", 4, 0)
        if classId and NS.UI and NS.UI.SetClassIcon and NS.UI.SetClassIcon(tex, classId) then
            -- Use the official class-circle sprite shared by the in-game UI.
        else
            tex:SetTexture(icon)
            tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
        tab.icon = tex
        tab.labelText:SetPoint("LEFT", tex, "RIGHT", 3, 0)
        tab.labelText:SetPoint("RIGHT", -3, 0)
        tab.labelText:SetJustifyH("LEFT")
    else
        tab.labelText:SetPoint("LEFT", 3, 0)
        tab.labelText:SetPoint("RIGHT", -3, 0)
    end
    tab.labelText:SetText(label or "")
    tab.label = label or ""
    tab.SetLabel = function(self, text)
        self.label = text or ""
        self.labelText:SetText(self.label)
    end
    tab.SetSelected = function(self, selected)
        self.selected = selected and true or false
        if self.selected then
            self:SetBackdropColor(0.34, 0.22, 0.095, 1)
            self:SetBackdropBorderColor(0.96, 0.72, 0.25, 1)
            self.labelText:SetTextColor(1, 0.84, 0.28)
        else
            self:SetBackdropColor(0.16, 0.10, 0.05, 0.98)
            self:SetBackdropBorderColor(0.43, 0.31, 0.16, 0.92)
            self.labelText:SetTextColor(0.88, 0.80, 0.63)
        end
    end
    tab:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    tab:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(self.label, 1, 0.84, 0.28)
            GameTooltip:Show()
        end
        if not self.selected then self:SetBackdropBorderColor(0.78, 0.60, 0.28, 1) end
    end)
    tab:SetScript("OnLeave", function(self)
        if GameTooltip then GameTooltip:Hide() end
        self:SetSelected(self.selected)
    end)
    if onClick then tab:SetScript("OnClick", onClick) end
    tab:SetSelected(false)
    return tab
end
