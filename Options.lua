local ADDON_NAME, ns = ...
if not ns.TABS then return end

--[[--------------------------------------------------------------------------
    PANEL (/peixe)

    Izquierda: pestanas, lista de personajes (en Personalizados) y galeria.
    Derecha: vista previa grande y animada, y los ajustes.
    La galeria reparte el hueco sola: cuantos menos disenos hay, mas grandes se ven,
    y si no caben todos aparece una barra para desplazarse.
----------------------------------------------------------------------------]]

local L, UI = ns.L, ns.UI

local WIDTH, HEIGHT = 1240, 780
local LEFT_X, LEFT_W = 20, 752
local RIGHT_X, RIGHT_W = 800, 420
local GALLERY_TOP, GALLERY_BOTTOM = -132, -760
local LIST_W = 178            -- lista de personajes
local GAP = 8

local window
local view = { pick = "set", offset = 0, autoOffset = 0, fitTarget = "both" }

--------------------------------------------------------------------------------
-- Lo que se esta viendo
--------------------------------------------------------------------------------
-- Disenos de la galeria: sets completos, o figuras sueltas si se elige para un solo lado
local function GetItems()
    if view.pick == "set" then return view.group.presets end
    local items = {}
    for _, preset in ipairs(view.group.presets) do
        items[#items + 1] = preset.left
        items[#items + 1] = preset.right
    end
    return items
end

local function SetView(tab, group)
    view.tab, view.group = tab, group or (tab.groups and tab.groups[1]) or nil
    view.offset, view.autoOffset, view.hover, view.hoverRule = 0, 0, nil, nil
    ns:RefreshPanel()
end

local function SetPick(pick)
    view.pick, view.offset, view.hover = pick, 0, nil
    ns:RefreshPanel()
end

-- Abre el panel por la pestana del diseno que se esta usando
local function ViewCurrent()
    local group = ns:GetArt("left").preset.group
    for _, tab in ipairs(ns.TABS) do
        if tab.groups then
            for _, candidate in ipairs(tab.groups) do
                if candidate == group then
                    view.tab, view.group = tab, group
                end
            end
        end
    end
    if not view.tab then
        view.tab = ns.TABS[1]
        view.group = view.tab.groups and view.tab.groups[1] or nil
    end
    view.offset, view.autoOffset, view.hover, view.hoverRule = 0, 0, nil, nil
end

-- Reparto de la galeria: columnas y filas con las que las figuras salen mas grandes
local function GetLayout(count, areaWidth, height)
    local single = view.pick ~= "set"
    local maxCells = (single and 24 or 12) / (areaWidth < LEFT_W and 2 or 1)
    local scrolls = count > maxCells
    local width = areaWidth - (scrolls and 18 or 0)
    local wanted = math.min(count, maxCells)
    local best
    for cols = 1, 6 do
        for rows = 1, 4 do
            if cols * rows >= wanted then
                local w = (width - GAP * (cols - 1)) / cols
                local h = (height - GAP * (rows - 1)) / rows
                local figure = math.floor(math.min(single and w - 14 or (w - 24) / 2, h - (single and 48 or 46), 236))
                if not best or figure > best.figure then
                    best = { cols = cols, rows = rows, w = w, h = math.min(h, figure + 96), figure = figure }
                end
            end
        end
    end
    best.scrolls = scrolls
    -- altura de los pies de las figuras: por encima del nombre y con el hueco sobrante repartido
    best.base = (single and 36 or 28) + math.max(0, best.h - best.figure - (single and 48 or 46)) * 0.4
    return best
end

--------------------------------------------------------------------------------
-- Pestanas y personajes
--------------------------------------------------------------------------------
local function CreateTabs(parent)
    -- Personalizados y Automatico van ligeramente separados de las categorias genericas
    local gap, apart, wider = 6, 12, 24
    local extraCount = 0
    for _, tab in ipairs(ns.TABS) do
        if tab.personal or tab.auto then extraCount = extraCount + 1 end
    end
    local width = math.min(168, (LEFT_W - apart * extraCount - wider * extraCount - gap * (#ns.TABS - 1)) / #ns.TABS)
    local x = LEFT_X
    for i, tab in ipairs(ns.TABS) do
        if (tab.personal or tab.auto) and i > 1 then x = x + apart end
        local w = width + ((tab.personal or tab.auto) and wider or 0)
        local initial = tab.auto and tab.name or (tab.name .. "  |cFF8E929B" .. tab.count .. "|r")
        local button = UI.Button(parent, w, 32, initial, function() SetView(tab) end)
        button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -52)
        button.label:SetFontObject(GameFontHighlight)
        UI.Tip(button, tab.name, tab.desc)
        UI.OnRefresh(function()
            button:SetSelected(view.tab == tab)
            if tab.auto and ns.Auto then
                local n = ns.Auto:CountConfigured()
                local color = (ns.Auto:IsEnabled() and n > 0) and "|cFF6BD1CC" or "|cFF8E929B"
                button.label:SetText(tab.name .. "  " .. color .. n .. "|r")
            end
        end)
        x = x + w + gap
    end
end

-- Lista de personajes, a la izquierda de sus disenos: todos a la vista
local function CreateCharacterList(parent)
    local characters
    for _, tab in ipairs(ns.TABS) do
        if tab.personal then characters = tab end
    end
    if not characters then return end
    local list = CreateFrame("Frame", nil, parent)
    list:SetSize(LIST_W, GALLERY_TOP - GALLERY_BOTTOM)
    list:SetPoint("TOPLEFT", parent, "TOPLEFT", LEFT_X, GALLERY_TOP)

    local gap, count = 5, #characters.groups
    local height = math.min(34, (GALLERY_TOP - GALLERY_BOTTOM + gap) / count - gap)
    for i, group in ipairs(characters.groups) do
        local button = UI.Button(list, LIST_W, height, group.name, function() SetView(characters, group) end, "LEFT")
        button:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -(i - 1) * (height + gap))
        local number = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        number:SetPoint("RIGHT", button, "RIGHT", -10, 0)
        number:SetText(#group.presets)
        UI.Color(number, "gray")
        UI.OnRefresh(function() button:SetSelected(view.group == group) end)
    end
    UI.OnRefresh(function() list:SetShown(view.tab == characters) end)
end

--------------------------------------------------------------------------------
-- Galeria
--------------------------------------------------------------------------------
local function IsInUse(item)
    local mode, left, right = ns:GetEffective()
    if mode ~= "custom" then return false end
    if view.pick == "set" then
        return left == item.left and right == item.right
    end
    return (view.pick == "left" and left or right) == item
end

local function SetFigure(texture, art, side)
    local _, _, _, flip = ns:GetFit(side, art.id)
    texture:SetTexture(art.texture)
    if ns:ShouldFlip(art, side, flip) then
        texture:SetTexCoord(1, 0, 0, 1)
    else
        texture:SetTexCoord(0, 1, 0, 1)
    end
end

local function CreateCard(gallery)
    local card = CreateFrame("Button", nil, gallery)
    UI.Backdrop(card, "normal")
    card.first = card:CreateTexture(nil, "ARTWORK")
    card.second = card:CreateTexture(nil, "ARTWORK")

    card.title = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.title:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 5, 8)
    card.title:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -5, 8)
    card.title:SetMaxLines(2)
    card.style = UI.Text(card, "GameFontHighlightSmall", 9, -8, "", "gray")
    card.used = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.used:SetPoint("TOPRIGHT", card, "TOPRIGHT", -9, -8)
    card.used:SetText(L.NOW)
    UI.Color(card.used, "gold")

    function card:Update()
        self:SetLook(self.inUse and "selected" or view.hoverCard == self and "hover" or "normal")
    end

    card:SetScript("OnClick", function(self)
        UI.ClickSound()
        if view.pick == "set" then ns:SelectPreset(self.item) else ns:SelectArt(view.pick, self.item) end
    end)
    card:SetScript("OnEnter", function(self)
        view.hoverCard = self
        view.hover = self.item
        self:Update()
        gallery.preview()
        local item = self.item
        local command = view.pick == "set" and "/peixe " .. item.tag
            or "/peixe " .. (ns.LANG == "es" and (view.pick == "left" and "izq " or "der ") or view.pick .. " ") .. item.tag
        local preset = item.preset or item
        UI.ShowTip(self, item.name,
            item.desc and { item.desc },
            preset.animated and { L.MOTION_TAG, "teal" },
            { view.pick == "set" and L.CLICK_SET or view.pick == "left" and L.CLICK_LEFT or L.CLICK_RIGHT },
            { L.MACRO:format(command), "gray" })
    end)
    card:SetScript("OnLeave", function(self)
        if view.hoverCard == self then view.hoverCard, view.hover = nil, nil end
        self:Update()
        gallery.preview()
        UI.HideTip()
    end)
    return card
end

local function CreateGallery(parent)
    local gallery = CreateFrame("Frame", nil, parent)
    gallery:EnableMouseWheel(true)
    local cards = {}
    local layout, items, maxOffset = nil, nil, 0
    local updating = false

    local bar = CreateFrame("Slider", nil, gallery)
    bar:SetOrientation("VERTICAL")
    bar:SetPoint("TOPRIGHT", gallery, "TOPRIGHT", 0, 0)
    bar:SetPoint("BOTTOMRIGHT", gallery, "BOTTOMRIGHT", 0, 0)
    bar:SetWidth(10)
    bar:SetValueStep(1)
    bar:SetObeyStepOnDrag(true)
    bar:EnableMouse(true)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints(bar)
    track:SetColorTexture(0.12, 0.13, 0.15, 1)
    local thumb = bar:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(10, 70)
    thumb:SetColorTexture(0.66, 0.52, 0.26, 1)
    bar:SetThumbTexture(thumb)

    local function ScrollTo(offset)
        offset = math.max(0, math.min(maxOffset, math.floor(offset + 0.5)))
        if offset ~= view.offset then
            view.offset, view.hover, view.hoverCard = offset, nil, nil
            UI.HideTip()
            ns:RefreshPanel()
        end
    end
    bar:SetScript("OnValueChanged", function(_, value)
        if not updating then ScrollTo(value) end
    end)
    gallery:SetScript("OnMouseWheel", function(_, direction) ScrollTo(view.offset - direction) end)

    UI.OnRefresh(function()
        if view.tab.auto then
            gallery:Hide()
            return
        end
        gallery:Show()
        local indent = view.tab.personal and LIST_W + GAP + 4 or 0
        local width, height = LEFT_W - indent, GALLERY_TOP - GALLERY_BOTTOM
        gallery:ClearAllPoints()
        gallery:SetPoint("TOPLEFT", parent, "TOPLEFT", LEFT_X + indent, GALLERY_TOP)
        gallery:SetSize(width, height)

        items = GetItems()
        layout = GetLayout(#items, width, height)
        maxOffset = math.max(0, math.ceil(#items / layout.cols) - layout.rows)
        view.offset = math.min(view.offset, maxOffset)

        bar:SetShown(layout.scrolls)
        if layout.scrolls then
            updating = true
            bar:SetMinMaxValues(0, maxOffset)
            bar:SetValue(view.offset)
            updating = false
        end

        local shown = layout.cols * layout.rows
        for i = 1, math.max(shown, #cards) do
            local item = i <= shown and items[view.offset * layout.cols + i] or nil
            local card = cards[i]
            if item and not card then
                card = CreateCard(gallery)
                cards[i] = card
            end
            if card then
                card.item = item
                card:SetShown(item ~= nil)
            end
            if item then
                local col, row = (i - 1) % layout.cols, math.floor((i - 1) / layout.cols)
                local figure, single = layout.figure, view.pick ~= "set"
                card:ClearAllPoints()
                card:SetPoint("TOPLEFT", gallery, "TOPLEFT", col * (layout.w + GAP), -row * (layout.h + GAP))
                card:SetSize(layout.w, layout.h)

                card.first:SetSize(figure, figure)
                card.first:ClearAllPoints()
                card.first:SetPoint(single and "BOTTOM" or "BOTTOMRIGHT", card, "BOTTOM", single and 0 or -4, layout.base)
                card.second:SetShown(not single)
                if single then
                    SetFigure(card.first, item, view.pick)
                else
                    card.second:SetSize(figure, figure)
                    card.second:ClearAllPoints()
                    card.second:SetPoint("BOTTOMLEFT", card, "BOTTOM", 4, layout.base)
                    SetFigure(card.first, item.left, "left")
                    SetFigure(card.second, item.right, "right")
                end
                -- de una figura suelta basta lo que la distingue: "Murloc Guardian: Espada y Escudo" -> "Espada y Escudo"
                card.title:SetText(single and item.name:match(":%s*(.+)$") or item.name)
                card.style:SetText(not single and item.style or "")
                card.inUse = IsInUse(item)
                card.used:SetShown(card.inUse and not single)
                UI.Color(card.title, card.inUse and "gold" or "white")
                card:Update()
            end
        end
    end)
    return gallery
end

--------------------------------------------------------------------------------
-- Pestana Automatico (reglas por actitud, forma, montura, combate, zona, spec)
--------------------------------------------------------------------------------
local function CreateAutoPanel(parent, previewFn)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", parent, "TOPLEFT", LEFT_X, -94)
    panel:SetSize(LEFT_W, 666)
    panel:EnableMouseWheel(true)

    local header = CreateFrame("Frame", nil, panel)
    header:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    header:SetSize(LEFT_W, 60)
    UI.Backdrop(header, "normal")

    UI.Checkbox(header, 12, -8, L.AUTO_ENABLE, L.AUTO_ENABLE_TIP,
        function() return ns.Auto and ns.Auto:IsEnabled() or false end,
        function(value) if ns.Auto then ns.Auto:SetEnabled(value) end end)
    UI.Text(header, "GameFontHighlightSmall", 16, -36, L.AUTO_HINT, "gray", LEFT_W - 150)

    local clearAll = UI.Button(header, 118, 26, L.AUTO_CLEAR_ALL, function()
        if ns.Auto then ns.Auto:ClearAllRules() end
    end)
    clearAll:SetPoint("TOPRIGHT", header, "TOPRIGHT", -12, -17)
    UI.Tip(clearAll, L.AUTO_CLEAR_ALL, L.AUTO_CLEAR_ALL_TIP)

    local LIST_TOP, LIST_H = -68, 598
    local ROW_H, ROW_GAP = 48, 5
    local VISIBLE = math.floor((LIST_H + ROW_GAP) / (ROW_H + ROW_GAP))

    local list = CreateFrame("Frame", nil, panel)
    list:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, LIST_TOP)
    list:SetSize(LEFT_W, LIST_H)

    local bar = CreateFrame("Slider", nil, list)
    bar:SetOrientation("VERTICAL")
    bar:SetPoint("TOPRIGHT", list, "TOPRIGHT", 0, 0)
    bar:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", 0, 0)
    bar:SetWidth(10)
    bar:SetValueStep(1)
    bar:SetObeyStepOnDrag(true)
    bar:EnableMouse(true)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints(bar)
    track:SetColorTexture(0.12, 0.13, 0.15, 1)
    local thumb = bar:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(10, 70)
    thumb:SetColorTexture(0.66, 0.52, 0.26, 1)
    bar:SetThumbTexture(thumb)

    local rows, maxOffset, updating = {}, 0, false

    local function ScrollTo(offset)
        offset = math.max(0, math.min(maxOffset, math.floor(offset + 0.5)))
        if offset ~= view.autoOffset then
            view.autoOffset, view.hoverRule = offset, nil
            UI.HideTip()
            ns:RefreshPanel()
        end
    end
    bar:SetScript("OnValueChanged", function(_, value)
        if not updating then ScrollTo(value) end
    end)
    panel:SetScript("OnMouseWheel", function(_, direction) ScrollTo(view.autoOffset - direction) end)

    local function DescribeRule(rule)
        if not rule then return L.AUTO_NONE, "gray" end
        if rule.mode == "default" then return L.SHOW_BLIZZARD, "gold" end
        if rule.mode == "hidden" then return L.SHOW_NONE, "gold" end
        local left, right = ns.ART[rule.left], ns.ART[rule.right]
        if left and right and left.preset == right.preset and left == left.preset.left and right == right.preset.right then
            return left.preset.name, "white"
        end
        return L.MIXED, "white"
    end

    for i = 1, VISIBLE do
        local row = CreateFrame("Frame", nil, list)
        row:SetHeight(ROW_H)
        row:EnableMouse(true)
        UI.Backdrop(row, "normal")

        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(32, 32)
        row.icon:SetPoint("LEFT", row, "LEFT", 10, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        row.name = UI.Text(row, "GameFontHighlight", 50, -8, "", "white", 220)
        row.sub = UI.Text(row, "GameFontHighlightSmall", 50, -26, "", "gray", 220)

        row.leftTex = row:CreateTexture(nil, "ARTWORK")
        row.leftTex:SetSize(38, 38)
        row.leftTex:SetPoint("LEFT", row, "LEFT", 276, 0)
        row.rightTex = row:CreateTexture(nil, "ARTWORK")
        row.rightTex:SetSize(38, 38)
        row.rightTex:SetPoint("LEFT", row, "LEFT", 316, 0)

        row.assigned = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.assigned:SetPoint("LEFT", row, "LEFT", 364, 0)
        row.assigned:SetWidth(175)
        row.assigned:SetJustifyH("LEFT")

        row.useBtn = UI.Button(row, 108, 26, L.AUTO_USE_CURRENT, function()
            if row.def and ns.Auto then ns.Auto:SaveCurrentToRule(row.def.key) end
        end)
        row.useBtn:SetPoint("RIGHT", row, "RIGHT", -78, 0)
        UI.Tip(row.useBtn, L.AUTO_USE_CURRENT, L.AUTO_USE_TIP)

        row.clearBtn = UI.Button(row, 62, 26, L.AUTO_CLEAR, function()
            if row.def and ns.Auto then ns.Auto:ClearRule(row.def.key) end
        end)
        row.clearBtn:SetPoint("RIGHT", row, "RIGHT", -10, 0)

        row:SetScript("OnEnter", function(self)
            if self.rule and self.def then
                view.hoverRule = { rule = self.rule, def = self.def }
                previewFn()
            end
        end)
        row:SetScript("OnLeave", function(self)
            if view.hoverRule and view.hoverRule.def == self.def then
                view.hoverRule = nil
                previewFn()
            end
        end)

        rows[i] = row
    end

    UI.OnRefresh(function()
        local show = view.tab and view.tab.auto and true or false
        panel:SetShown(show)
        if not show or not ns.Auto then return end

        local defs = ns.Auto:GetDefinitions()
        local activeKey = ns.Auto:GetActiveRuleKey()
        local enabled = ns.Auto:IsEnabled()
        local scrolls = #defs > VISIBLE
        local rowW = LEFT_W - (scrolls and 16 or 0)
        maxOffset = math.max(0, #defs - VISIBLE)
        view.autoOffset = math.min(view.autoOffset, maxOffset)

        bar:SetShown(scrolls)
        if scrolls then
            updating = true
            bar:SetMinMaxValues(0, maxOffset)
            bar:SetValue(view.autoOffset)
            updating = false
        end

        clearAll:SetShown(ns.Auto:CountConfigured() > 0)

        for i = 1, VISIBLE do
            local idx = view.autoOffset + i
            local def = defs[idx]
            local row = rows[i]
            row.def = def
            row:SetShown(def ~= nil)
            if def then
                local rule = ns.Auto:GetRule(def.key)
                row.rule = rule
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -(i - 1) * (ROW_H + ROW_GAP))
                row:SetSize(rowW, ROW_H)

                row.icon:SetTexture(def.icon)
                row.name:SetText(def.label)

                local isWinning = enabled and activeKey == def.key
                local isTrueNow = def.isActive()
                if isWinning then
                    row:SetLook("selected")
                    row.sub:SetText(L.AUTO_ACTIVE_NOW)
                    UI.Color(row.sub, "teal")
                elseif isTrueNow then
                    row:SetLook("hover")
                    row.sub:SetText(L.AUTO_COND_TRUE)
                    UI.Color(row.sub, "gold")
                else
                    row:SetLook("normal")
                    row.sub:SetText(L.AUTO_PRIORITY:format(idx))
                    UI.Color(row.sub, "gray")
                end

                local labelText, labelColor = DescribeRule(rule)
                row.assigned:SetText(labelText)
                UI.Color(row.assigned, labelColor)

                local hasCustom = rule and rule.mode == "custom" and ns.ART[rule.left] and ns.ART[rule.right]
                row.leftTex:SetShown(hasCustom and true or false)
                row.rightTex:SetShown(hasCustom and true or false)
                if hasCustom then
                    SetFigure(row.leftTex, ns.ART[rule.left], "left")
                    SetFigure(row.rightTex, ns.ART[rule.right], "right")
                    row.assigned:ClearAllPoints()
                    row.assigned:SetPoint("LEFT", row, "LEFT", 364, 0)
                    row.assigned:SetWidth(rowW - 364 - 196)
                else
                    row.assigned:ClearAllPoints()
                    row.assigned:SetPoint("LEFT", row, "LEFT", 276, 0)
                    row.assigned:SetWidth(rowW - 276 - 196)
                end

                row.clearBtn:SetShown(rule ~= nil)
            end
        end
    end)

    return panel
end

--------------------------------------------------------------------------------
-- Vista previa
--------------------------------------------------------------------------------
local function CreateStage(parent)
    local FIGURE = 200
    local stage = CreateFrame("Frame", nil, parent)
    stage:SetSize(RIGHT_W, 306)
    stage:SetPoint("TOPLEFT", parent, "TOPLEFT", RIGHT_X, -52)
    UI.Backdrop(stage, "normal")
    local light = stage:CreateTexture(nil, "ARTWORK")
    light:SetPoint("TOPLEFT", stage, "TOPLEFT", 2, -2)
    light:SetPoint("BOTTOMRIGHT", stage, "BOTTOMRIGHT", -2, 2)
    light:SetTexture(ns.TEX_PATH .. "ui_stage.tga")

    local status = UI.Text(stage, "GameFontHighlightSmall", 14, -12, "", "gold")
    local title = UI.Text(stage, "GameFontNormalLarge", 14, -28, "", "white", RIGHT_W - 28)
    local desc = UI.Text(stage, "GameFontHighlightSmall", 14, -50, "", "gray", RIGHT_W - 28)

    local figures, names = {}, {}
    for _, side in ipairs({ "left", "right" }) do
        local x = side == "left" and 7 or RIGHT_W - 7 - FIGURE
        local figure = CreateFrame("Frame", nil, stage)
        figure:SetSize(FIGURE, FIGURE)
        figure:SetPoint("BOTTOMLEFT", stage, "BOTTOMLEFT", x, 10)
        figure.tex = figure:CreateTexture(nil, "OVERLAY")
        figure.tex:SetAllPoints(figure)
        figures[side] = figure

        names[side] = UI.Text(parent, "GameFontHighlightSmall", RIGHT_X + x, -364, "", "white", FIGURE, "CENTER")
        local flip = UI.Checkbox(parent, 0, 0, L.FLIP, L.FLIP_TIP,
            function() return (select(4, ns:GetFit(side))) end,
            function(value) ns:SetFlip(side, value) end)
        flip:ClearAllPoints()
        flip:SetPoint("TOPLEFT", parent, "TOPLEFT", RIGHT_X + x + (FIGURE - flip.fullWidth) / 2, -388)
    end

    -- Sin nada bajo el raton ensena lo que esta puesto; si no, como quedaria
    local function Preview()
        local db, item, hoverRule = ns:GetDB(), view.hover, view.hoverRule
        local mode, left, right, activeDef = ns:GetEffective()
        local current = left.preset == right.preset and left == left.preset.left and right == right.preset.right and left.preset or nil
        local newLeft, newRight = left, right
        local previewMode = mode
        if hoverRule and hoverRule.rule then
            previewMode = hoverRule.rule.mode
            if previewMode == "custom" then
                newLeft = ns.ART[hoverRule.rule.left] or left
                newRight = ns.ART[hoverRule.rule.right] or right
            end
        elseif item then
            previewMode = "custom"
            if view.pick == "set" then
                newLeft, newRight = item.left, item.right
            elseif view.pick == "left" then
                newLeft = item
            else
                newRight = item
            end
        end

        local isNew = (hoverRule ~= nil) or (newLeft ~= left or newRight ~= right)
        local preset = (newLeft.preset == newRight.preset and newLeft == newLeft.preset.left and newRight == newRight.preset.right and newLeft.preset)
            or (isNew and not hoverRule and view.pick == "set" and item)
            or (not isNew and current) or nil

        if hoverRule then
            status:SetText(L.AUTO_STAGE_RULE:format(hoverRule.def.label))
            UI.Color(status, "teal")
        elseif isNew then
            status:SetText(L.PREVIEW)
            UI.Color(status, "teal")
        elseif activeDef then
            status:SetText(L.AUTO_STAGE_ACTIVE:format(activeDef.label))
            UI.Color(status, "teal")
        else
            status:SetText(mode == "custom" and L.NOW or L.SHOW_TITLE .. ": " .. (mode == "default" and L.SHOW_BLIZZARD or L.SHOW_NONE))
            UI.Color(status, mode == "custom" and "gold" or "gray")
        end

        if previewMode ~= "custom" then
            title:SetText(previewMode == "default" and L.SHOW_BLIZZARD or L.SHOW_NONE)
            desc:SetText("")
        else
            title:SetText(preset and preset.name or L.MIXED)
            desc:SetText(preset and preset.desc or "")
        end

        for side, art in pairs({ left = newLeft, right = newRight }) do
            local _, _, _, flip = ns:GetFit(side, art.id)
            ns.Effects:Show(figures[side], figures[side].tex, art, ns:ShouldFlip(art, side, flip), FIGURE, db.animate)
            figures[side]:SetShown(previewMode == "custom")
            names[side]:SetText(previewMode == "custom" and art.name or "")
        end
    end
    UI.OnRefresh(Preview)
    return Preview
end

--------------------------------------------------------------------------------
-- Ajustes
--------------------------------------------------------------------------------
local function CreateSettings(parent)
    local x, w = RIGHT_X, RIGHT_W

    UI.Text(parent, "GameFontNormal", x, -426, L.SHOW_TITLE, "gold")
    UI.Choice(parent, x + 100, -420, w - 100, 26, {
        { "custom", L.SHOW_MINE }, { "default", L.SHOW_BLIZZARD }, { "hidden", L.SHOW_NONE },
    }, function() return ns:GetDB().mode end, function(mode) ns:SetMode(mode) end)

    UI.Text(parent, "GameFontNormal", x, -466, L.FIT_TITLE, "gold")
    UI.Choice(parent, x + w - 246, -461, 246, 24, {
        { "both", L.FIT_BOTH, L.FIT_TIP }, { "left", L.FIT_LEFT, L.FIT_TIP }, { "right", L.FIT_RIGHT, L.FIT_TIP },
    }, function() return view.fitTarget end, function(target)
        view.fitTarget = target
        ns:RefreshPanel()
    end)

    local function BaseSide()
        return view.fitTarget == "right" and "right" or "left"
    end
    local function Percent(value) return string.format("%d%%", math.floor(value * 100 + 0.5)) end
    local function Pixels(value) return string.format("%d px", value) end

    local rows = {
        { key = "scale", index = 1, label = L.SCALE, step = 0.01, format = Percent, min = 0.40, max = 2.50 },
        { key = "x", index = 2, label = L.OFFSET_X, step = 1, format = Pixels, min = -150, max = 250 },
        { key = "y", index = 3, label = L.OFFSET_Y, step = 1, format = Pixels, min = -150, max = 250 },
    }
    for i, row in ipairs(rows) do
        UI.Slider(parent, x, -494 - (i - 1) * 29, w, {
            label = row.label, tip = L.FIT_TIP, step = row.step, format = row.format, min = row.min, max = row.max,
            get = function() return (select(row.index, ns:GetFit(BaseSide()))) end,
            set = function(value) ns:SetFit(view.fitTarget, row.key, value, BaseSide()) end,
        })
    end
    UI.Slider(parent, x, -581, w, {
        label = L.ALPHA, tip = L.ALPHA_TIP, step = 0.01, format = Percent, min = 0.10, max = 1.00,
        get = function() return ns:GetDB().alpha end,
        set = function(value) ns:SetAlphaValue(value) end,
    })

    local third = (w - 12) / 3
    local actions = {
        { L.MOVE, L.MOVE_TIP, function() ns:StartMoving() end },
        { L.FIT_RESET, L.FIT_RESET_TIP, function() ns:ResetFit(view.fitTarget) end },
        { L.FIT_ALL, L.FIT_ALL_TIP, function() ns:UseFitForAll(BaseSide()) ns:Print(L.FIT_ALL_DONE) end },
    }
    for i, action in ipairs(actions) do
        local button = UI.Button(parent, third, 28, action[1], action[3])
        button:SetPoint("TOPLEFT", parent, "TOPLEFT", x + (i - 1) * (third + 6), -616)
        UI.Tip(button, action[1], action[2])
    end

    UI.Text(parent, "GameFontNormal", x, -664, L.OPTIONS_TITLE, "gold")
    UI.Checkbox(parent, x - 3, -682, L.OPT_MOTION, L.OPT_MOTION_TIP,
        function() return ns:GetDB().animate end, function(value) ns:SetAnimate(value) end)
    UI.Checkbox(parent, x - 3, -708, L.OPT_MINIMAP, L.OPT_MINIMAP_TIP,
        function() return not PeixeEndCapsDB.minimap.hide end, function(value) ns:SetMinimapShown(value) end)
    UI.Checkbox(parent, x - 3, -734, L.OPT_CHAR, L.OPT_CHAR_TIP,
        function() return ns:IsPerChar() end, function(value) ns:SetPerChar(value) end)
end

--------------------------------------------------------------------------------
-- Ventana
--------------------------------------------------------------------------------
-- El contenido tiene siempre la misma forma: cambiar el tamano es cambiar la escala.
-- Se guarda por cuenta: PeixeEndCapsDB.window = { scale, left, top }, en unidades de UIParent.
local MIN_SCALE, MARGIN = 0.45, 12

local function PlaceWindow(scale, left, top)
    window:SetScale(scale)
    window:ClearAllPoints()
    window:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left / scale, top / scale)
end

-- Tamano de serie: por encima de la barra, para ver las figuras puestas mientras se elige
local function DefaultPlace()
    local screenW, screenH = UIParent:GetWidth(), UIParent:GetHeight()
    local figuresTop = screenH * 0.2
    for _, figure in pairs(ns.Figures) do
        if figure:IsShown() and figure:GetTop() then
            figuresTop = math.max(figuresTop, figure:GetTop() * figure:GetEffectiveScale() / UIParent:GetEffectiveScale())
        end
    end
    figuresTop = math.min(figuresTop, screenH * 0.4)
    local scale = math.min(screenW * 0.80 / WIDTH, screenH * 0.76 / HEIGHT, (screenH - figuresTop - 2 * MARGIN) / HEIGHT)
    scale = math.max(MIN_SCALE, scale)
    -- centrada en el hueco que queda entre las figuras y el borde de arriba
    local top = figuresTop + (screenH - figuresTop + HEIGHT * scale) / 2
    return scale, (screenW - WIDTH * scale) / 2, math.min(top, screenH)
end

local function RestoreWindow()
    local saved = PeixeEndCapsDB.window
    if type(saved) ~= "table" or not (saved.scale and saved.left and saved.top) then
        PlaceWindow(DefaultPlace())
        return
    end
    -- si la pantalla ha cambiado, que siga cabiendo entera
    local screenW, screenH = UIParent:GetWidth(), UIParent:GetHeight()
    local scale = math.max(MIN_SCALE, math.min(saved.scale, screenW / WIDTH, screenH / HEIGHT))
    local left = math.max(0, math.min(saved.left, screenW - WIDTH * scale))
    local top = math.min(screenH, math.max(saved.top, HEIGHT * scale))
    PlaceWindow(scale, left, top)
end

local function SaveWindow()
    local scale = window:GetScale()
    PeixeEndCapsDB.window = { scale = scale, left = window:GetLeft() * scale, top = window:GetTop() * scale }
end

-- Esquina para cambiar el tamano: arrastrar, o doble clic para volver al de serie
local function CreateGrip(f)
    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(26, 26)
    grip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")

    local drag
    local function Finish(self)
        if not drag then return end
        drag = nil
        self:SetScript("OnUpdate", nil)
        SaveWindow()
    end
    local function Follow(self)
        if not IsMouseButtonDown("LeftButton") then
            Finish(self)
            return
        end
        local cursorX, cursorY = GetCursorPosition()
        local ui = UIParent:GetEffectiveScale()
        -- el raton marca la esquina; se proyecta sobre la diagonal para no deformar
        local w, h = cursorX / ui + drag.dx - drag.left, drag.top - (cursorY / ui + drag.dy)
        local scale = (w * WIDTH + h * HEIGHT) / (WIDTH * WIDTH + HEIGHT * HEIGHT)
        local limit = math.min((UIParent:GetWidth() - drag.left) / WIDTH, drag.top / HEIGHT)
        PlaceWindow(math.max(MIN_SCALE, math.min(limit, scale)), drag.left, drag.top)
    end
    grip:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        UI.HideTip()
        local cursorX, cursorY = GetCursorPosition()
        local ui, scale = UIParent:GetEffectiveScale(), f:GetScale()
        local left, top = f:GetLeft() * scale, f:GetTop() * scale
        drag = {
            left = left, top = top,
            dx = left + WIDTH * scale - cursorX / ui,
            dy = top - HEIGHT * scale - cursorY / ui,
        }
        self:SetScript("OnUpdate", Follow)
    end)
    grip:SetScript("OnMouseUp", Finish)
    grip:SetScript("OnDoubleClick", function(self)
        drag = nil
        self:SetScript("OnUpdate", nil)
        PeixeEndCapsDB.window = nil
        PlaceWindow(DefaultPlace())
    end)
    grip:SetScript("OnEnter", function(self)
        if not drag then UI.ShowTip(self, L.RESIZE, { L.RESIZE_TIP }) end
    end)
    grip:SetScript("OnLeave", UI.HideTip)
end

local function CreateWindow()
    local f = CreateFrame("Frame", "PeixeEndCapsOptionsWindow", UIParent)
    f:SetSize(WIDTH, HEIGHT)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SaveWindow()
        RestoreWindow()
    end)
    UI.Backdrop(f, "window")
    f:Hide()
    tinsert(UISpecialFrames, "PeixeEndCapsOptionsWindow")   -- Escape la cierra

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetSize(30, 30)
    icon:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -11)
    icon:SetTexture(ns.TEX_PATH .. "icon.tga")
    UI.Text(f, "GameFontNormalLarge", 58, -18, "|cFFE3B861Peixe|r|cFFC8D0D8EndCaps|r  |cFF70747C" .. ns.VERSION .. "|r")
    UI.Text(f, "GameFontHighlightSmall", RIGHT_X - 200, -21, L.PREVIEW_HINT, "gray", RIGHT_W + 160, "RIGHT")
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -8)

    CreateTabs(f)
    local pickButtons = UI.Choice(f, LEFT_X, -94, 372, 26, {
        { "set", L.PICK_SET, L.PICK_SET_TIP }, { "left", L.PICK_LEFT, L.PICK_LEFT_TIP }, { "right", L.PICK_RIGHT, L.PICK_RIGHT_TIP },
    }, function() return view.pick end, SetPick)
    local desc = UI.Text(f, "GameFontHighlightSmall", LEFT_X + 384, -101, "", "gray", LEFT_W - 384, "RIGHT")
    UI.OnRefresh(function()
        local isAuto = view.tab and view.tab.auto and true or false
        for _, btn in ipairs(pickButtons) do btn:SetShown(not isAuto) end
        desc:SetShown(not isAuto)
        if not isAuto then desc:SetText(view.tab.desc) end
    end)

    CreateCharacterList(f)
    local gallery = CreateGallery(f)
    local previewFn = CreateStage(f)
    gallery.preview = previewFn
    CreateAutoPanel(f, previewFn)
    CreateSettings(f)
    CreateGrip(f)

    f:SetScript("OnShow", function()
        RestoreWindow()
        ViewCurrent()
        ns:RefreshPanel()
    end)
    f:SetScript("OnHide", function()
        UI.HideTip()
        if ns.autoManualPreview then
            ns.autoManualPreview = nil
            ns:Apply()
        end
    end)
    return f
end

function ns:IsPanelOpen()
    return (window and window:IsShown()) and true or false
end

function ns:RefreshPanel()
    if window and window:IsShown() then UI.Refresh() end
end

function ns:ShowPanel()
    ns:StopMoving()
    window = window or CreateWindow()
    window:Show()
end

-- Cierra el panel; devuelve si estaba abierto
function ns:HidePanel()
    if not (window and window:IsShown()) then return false end
    window:Hide()
    return true
end

function ns:TogglePanel()
    if not ns:HidePanel() then ns:ShowPanel() end
end

-- Esc > Opciones > AddOns: solo una entrada que lleva al panel
function ns:InitOptions()
    local page = CreateFrame("Frame", "PeixeEndCapsBlizzOptionsPanel", UIParent)
    page.name = "PeixeEndCaps"
    page:Hide()
    UI.Text(page, "GameFontNormalLarge", 18, -18, "|cFFE3B861Peixe|r|cFFC8D0D8EndCaps|r  |cFF70747C" .. ns.VERSION .. "|r")
    UI.Text(page, "GameFontHighlight", 18, -48, L.BLIZZ_TEXT, "white", 560)
    local open = UI.Button(page, 180, 30, L.BLIZZ_OPEN, function()
        if SettingsPanel and SettingsPanel:IsShown() and not InCombatLockdown() then
            HideUIPanel(SettingsPanel)
        end
        ns:ShowPanel()
    end)
    open:SetPoint("TOPLEFT", page, "TOPLEFT", 18, -92)

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(page, "PeixeEndCaps")
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(page)
    end
end
