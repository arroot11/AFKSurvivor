local ADDON_NAME, NS = ...
local Data = NS.Data
local Trees = NS.Trees

local TREE_WIDTH = 230
local TREE_HEIGHT = 340
local TREE_GAP = 4
local TREE_LEFT = 8
local NODE_SIZE = 32
local ROW_STEP = 40
local GRID_TOP = 8
local COLUMN_LEFT = 17
local COLUMN_STEP = 52
local TREE_TEXTURE = "Interface\\TalentFrame\\"
local GRID_HEIGHT = 304

local function SetNodeBorder(button, rank, canBuy)
    local r, g, b = 0.62, 0.60, 0.56
    if rank > 0 then
        r, g, b = 1.0, 0.72, 0.18
    elseif canBuy then
        r, g, b = 0.45, 1.0, 0.38
    end
    button:SetBackdropBorderColor(r, g, b, 1)
    button.icon:SetDesaturated(rank == 0 and not canBuy)
    button.icon:SetAlpha((canBuy or rank > 0) and 1 or 0.52)
end

local function MakeLine(parent)
    local line = parent:CreateLine(nil, "BORDER")
    line:SetThickness(4)
    return line
end

local function SetLine(line, x1, y1, x2, y2, active)
    line:SetStartPoint("TOPLEFT", line:GetParent(), "TOPLEFT", x1, y1)
    line:SetEndPoint("TOPLEFT", line:GetParent(), "TOPLEFT", x2, y2)
    if active then
        line:SetColorTexture(0.86, 0.67, 0.22, 0.96)
    else
        line:SetColorTexture(0.43, 0.41, 0.36, 0.78)
    end
    line:Show()
end

local function CreateTreeView(ui, panel, index)
    local view = {}
    local x = TREE_LEFT + (index - 1) * (TREE_WIDTH + TREE_GAP)

    local frame = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    frame:SetSize(TREE_WIDTH, TREE_HEIGHT)
    frame:SetPoint("TOPLEFT", x, -28)
    frame:SetClipsChildren(true)
    NS.Style.ApplyPanel(frame, 0.07, 0.045, 0.02, 0.34, 0.48, 0.34, 0.16, 0.82)
    view.frame = frame

    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(22, 22)
    icon:SetPoint("TOPLEFT", 7, -4)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    view.icon = icon

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("LEFT", icon, "RIGHT", 5, -1)
    title:SetWidth(124)
    title:SetJustifyH("LEFT")
    view.title = title

    local points = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    points:SetPoint("TOPRIGHT", -7, -9)
    points:SetJustifyH("RIGHT")
    view.points = points

    local role = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    role:SetPoint("TOPLEFT", 6, -20)
    role:SetWidth(TREE_WIDTH - 12)
    role:SetJustifyH("CENTER")
    view.role = role

    local grid = CreateFrame("Frame", nil, frame)
    grid:SetPoint("TOPLEFT", 0, -34)
    grid:SetSize(TREE_WIDTH, GRID_HEIGHT)
    view.grid = grid

    local art = CreateFrame("Frame", nil, grid)
    art:SetAllPoints(grid)
    art:SetFrameLevel(grid:GetFrameLevel() + 1)
    view.art = art
    view.backgrounds = {}
    local pieces = { "TopLeft", "TopRight", "BottomLeft", "BottomRight" }
    for pieceIndex, piece in ipairs(pieces) do
        local texture = art:CreateTexture(nil, "BACKGROUND")
        texture:SetSize(TREE_WIDTH / 2, GRID_HEIGHT / 2)
        if piece == "TopLeft" then
            texture:SetPoint("TOPLEFT")
        elseif piece == "TopRight" then
            texture:SetPoint("TOPRIGHT")
        elseif piece == "BottomLeft" then
            texture:SetPoint("BOTTOMLEFT")
        else
            texture:SetPoint("BOTTOMRIGHT")
        end
        texture:SetAlpha(0.42)
        view.backgrounds[pieceIndex] = texture
    end

    local connectorLayer = CreateFrame("Frame", nil, grid)
    connectorLayer:SetAllPoints(grid)
    connectorLayer:SetFrameLevel(grid:GetFrameLevel() + 2)
    view.connectorLayer = connectorLayer
    view.lines = {}

    view.buttons = {}
    for row = 1, 7 do
        for column = 1, 4 do
            local button = CreateFrame("Button", nil, grid, "BackdropTemplate")
            button:SetSize(NODE_SIZE + 8, NODE_SIZE + 8)
            button:SetPoint("TOPLEFT", COLUMN_LEFT + (column - 1) * COLUMN_STEP - 4,
                -GRID_TOP - (row - 1) * ROW_STEP + 4)
            button:SetFrameLevel(grid:GetFrameLevel() + 4)
            NS.Style.ApplySlot(button, 0.015, 0.014, 0.012, 0.98, 0.62, 0.60, 0.56, 1)

            local nodeIcon = button:CreateTexture(nil, "ARTWORK")
            nodeIcon:SetSize(NODE_SIZE, NODE_SIZE)
            nodeIcon:SetPoint("CENTER")
            nodeIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

            local rankBG = button:CreateTexture(nil, "OVERLAY")
            rankBG:SetDrawLayer("OVERLAY", 6)
            rankBG:SetColorTexture(0, 0, 0, 0.9)
            rankBG:SetSize(14, 12)
            rankBG:SetPoint("BOTTOMRIGHT", 1, -1)
            rankBG:Hide()

            local rankText = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            rankText:SetDrawLayer("OVERLAY", 7)
            rankText:SetPoint("BOTTOMRIGHT", 0, 0)
            rankText:SetJustifyH("RIGHT")
            rankText:SetTextColor(0.35, 1, 0.25)
            rankText:Hide()

            button.icon = nodeIcon
            button.rankBG = rankBG
            button.rankText = rankText
            button.row = row
            button.column = column
            button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
            button:SetScript("OnClick", function(selfButton)
                local classId = NS.Engine.selectedClassId or "WARRIOR"
                if selfButton.node then Trees:Buy(classId, selfButton.node) end
            end)
            button:SetScript("OnEnter", function(selfButton) Trees:ShowNodeTooltip(selfButton) end)
            button:SetScript("OnLeave", function() GameTooltip:Hide() end)
            button:Hide()
            view.buttons[row .. ":" .. column] = button
        end
    end

    return view
end

function Trees:ShowNodeTooltip(button)
    local node = button.node
    if not node then return end

    local classId = NS.Engine.selectedClassId or "WARRIOR"
    local rank = self:GetRank(classId, node.id)
    local canBuy, reason = self:CanBuy(classId, node)
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:SetText(node.name, 1, 0.82, 0.2)
    GameTooltip:AddLine(node.branch .. " Tree · Tier " .. node.row, 0.75, 0.75, 0.75)
    GameTooltip:AddLine("Rank " .. rank .. "/" .. node.maxRank, 1, 1, 1)
    local effect = Trees.EffectText(node.key, node.value)
    if effect ~= "" then GameTooltip:AddLine(effect .. (node.maxRank > 1 and " per rank" or ""), 0.45, 1, 0.45, true) end
    local description = node.rankDescriptions and node.rankDescriptions[math.min(rank + 1, node.maxRank)] or node.desc
    if rank == node.maxRank and node.rankDescriptions then description = node.rankDescriptions[rank] end
    if description and description ~= "" then GameTooltip:AddLine(description, 0.85, 0.82, 0.72, true) end
    if node.key == "luck" then
        GameTooltip:AddLine("Improves rare upgrade offers and the odds of extra chest rewards.", 0.8, 0.8, 0.8, true)
    end
    if node.spellUnlocks and #node.spellUnlocks > 0 then
        GameTooltip:AddLine("Run spells unlocked:", 1, 0.65, 0.2)
        for _, spellId in ipairs(node.spellUnlocks) do
            local spell = Data.WEAPONS[spellId]
            if spell then
                local icon = spell.icon or "Interface\\Icons\\INV_Misc_QuestionMark"
                GameTooltip:AddLine("|T" .. icon .. ":16:16|t " .. spell.name, 0.9, 0.9, 0.9, true)
            end
        end
    end
    if canBuy then
        GameTooltip:AddLine("Click to spend 1 Talent Point", 0.5, 0.85, 1)
    elseif rank < node.maxRank then
        GameTooltip:AddLine(reason, 1, 0.35, 0.3, true)
    end
    GameTooltip:Show()
end

function Trees:Init(ui)
    self.ui = ui

    local panel = CreateFrame("Frame", nil, ui.armoryOverlay)
    panel:SetPoint("TOPLEFT", 20, -54)
    panel:SetPoint("BOTTOMRIGHT", -20, 4)
    panel:Hide()
    self.panel = panel
    ui.treePanel = panel

    self.header = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    self.header:SetPoint("TOPLEFT", 8, -5)
    self.header:SetWidth(430)
    self.header:SetJustifyH("LEFT")

    local reset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    reset:SetSize(116, 22)
    reset:SetPoint("TOPRIGHT", -4, 2)
    reset:SetText("Reset (Free)")
    reset:SetScript("OnClick", function() self:Reset(NS.Engine.selectedClassId or "WARRIOR") end)
    self.resetButton = reset

    self.treeViews = {}
    for i = 1, 3 do
        self.treeViews[i] = CreateTreeView(ui, panel, i)
    end
end

function Trees:Refresh()
    if not self.panel or not NS.DB then return end
    local classId = NS.Engine.selectedClassId or "WARRIOR"
    local class = Data.CLASSES[classId]
    local branches = Data.CLASS_TALENTS[classId] or {}
    local spent = self:GetSpentPoints(classId)
    local unspent = self:GetPoints(classId)
    local focusName = self:GetFocusName(classId)
    local focusId = self:GetFocusId(classId)
    local focus = focusId and Data.GetClassFocus(classId, focusId)
    local focusRole = focus and focus.roleLabel or "Spend points to establish a focus"

    self.header:SetWidth(490)
    self.header:SetText(string.format("%s  |  Spent %d/%d  |  Free %d  |  Focus: %s (%s)",
        class and class.name or classId, spent, self.MAX_CLASS_POINTS, unspent, focusName, focusRole))

    local canReset = spent > 0 and (NS.DB.gold or 0) >= self.RESET_COST
    self.resetButton:SetText("Reset (Free)")
    if canReset then self.resetButton:Enable() else self.resetButton:Disable() end

    local allNodes = self:Nodes(classId)
    for branchIndex, view in ipairs(self.treeViews) do
        local branch = branches[branchIndex]
        if not branch then
            view.frame:Hide()
        else
            view.frame:Show()
            local branchSpent = self:GetBranchSpent(classId, branch.id)
            view.icon:SetTexture(branch.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            view.title:SetText(branch.name)
            local branchFocus = Data.GetClassFocus(classId, branch.id)
            view.role:SetText(branchFocus and branchFocus.roleLabel or "")
            view.points:SetText(string.format("%d/51", branchSpent))
            if self:GetFocusId(classId) == branch.id then
                view.title:SetTextColor(1, 0.84, 0.24)
                view.points:SetTextColor(1, 0.78, 0.24)
            else
                view.title:SetTextColor(0.84, 0.78, 0.67)
                view.points:SetTextColor(0.72, 0.68, 0.59)
            end

            local backgroundName = branch.background or "MageFire"
            for pieceIndex, piece in ipairs({ "TopLeft", "TopRight", "BottomLeft", "BottomRight" }) do
                view.backgrounds[pieceIndex]:SetTexture(TREE_TEXTURE .. backgroundName .. "-" .. piece)
                view.backgrounds[pieceIndex]:SetAlpha(0.42)
            end

            local branchNodes = {}
            local nodesInBranch = {}
            for _, button in pairs(view.buttons) do
                button.node = nil
                button.rankBG:Hide()
                button.rankText:Hide()
                button:Hide()
            end
            for _, node in ipairs(allNodes) do
                if node.branchId == branch.id then
                    branchNodes[node.localId] = node
                    table.insert(nodesInBranch, node)
                end
            end

            for _, node in ipairs(nodesInBranch) do
                local button = view.buttons[node.row .. ":" .. node.column]
                if button then
                    button.node = node
                    button.icon:SetTexture(node.icon or "Interface\\Icons\\INV_Misc_QuestionMark")

                    local rank = self:GetRank(classId, node.id)
                    local canBuy = self:CanBuy(classId, node)
                    SetNodeBorder(button, rank, canBuy)
                    if rank > 0 then
                        button.rankBG:Show()
                        button.rankText:SetText(tostring(rank))
                        button.rankText:SetTextColor(rank < node.maxRank and 0.35 or 1, rank < node.maxRank and 1 or 0.82, 0.25)
                        button.rankText:Show()
                    else
                        button.rankBG:Hide()
                        button.rankText:Hide()
                    end
                    button:Show()
                end
            end

            for _, line in ipairs(view.lines) do line:Hide() end
            local lineIndex = 0
            for _, node in ipairs(nodesInBranch) do
                if node.requiresAny then
                    local childX = COLUMN_LEFT + (node.column - 1) * COLUMN_STEP + NODE_SIZE / 2
                    local childTopY = -GRID_TOP - (node.row - 1) * ROW_STEP
                    for _, requiredId in ipairs(node.requiresAny) do
                        local parent = branchNodes[requiredId]
                        if parent then
                            local parentX = COLUMN_LEFT + (parent.column - 1) * COLUMN_STEP + NODE_SIZE / 2
                            local parentBottomY = -GRID_TOP - (parent.row - 1) * ROW_STEP - NODE_SIZE
                            local midY = (parentBottomY + childTopY) / 2
                            local active = self:GetRank(classId, parent.id) > 0
                            -- Use an arrowhead at the prerequisite talent so
                            -- the direction of the unlock is immediately clear.
                            local arrowTipY = childTopY + 4
                            local arrowWingY = arrowTipY + 6
                            for segment = 1, 5 do
                                lineIndex = lineIndex + 1
                                local line = view.lines[lineIndex]
                                if not line then
                                    line = MakeLine(view.connectorLayer)
                                    view.lines[lineIndex] = line
                                end
                                if segment == 1 then
                                    SetLine(line, parentX, parentBottomY, parentX, midY, active)
                                elseif segment == 2 then
                                    SetLine(line, parentX, midY, childX, midY, active)
                                elseif segment == 3 then
                                    SetLine(line, childX, midY, childX, arrowWingY, active)
                                elseif segment == 4 then
                                    SetLine(line, childX - 6, arrowWingY, childX, arrowTipY, active)
                                else
                                    SetLine(line, childX + 6, arrowWingY, childX, arrowTipY, active)
                                end
                            end
                        end
                    end
                end
            end

            for row = 1, 7 do
                for column = 1, 4 do
                    local button = view.buttons[row .. ":" .. column]
                    if not button.node or button.node.branchId ~= branch.id then
                        button.node = nil
                        button:Hide()
                    end
                end
            end
        end
    end
end
