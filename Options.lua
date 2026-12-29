local ADDON_NAME, ns = ...
if not ns.TABS then return end

--[[--------------------------------------------------------------------------
    PANEL (/peixe)

    Izquierda: pestanas, selector de personaje (en Personalizados) y galeria.
    Derecha: vista previa grande y animada, y los ajustes.
    La galeria reparte el hueco sola: cuantos menos disenos hay, mas grandes se ven,
    y si no caben todos aparece una barra para desplazarse.
----------------------------------------------------------------------------]]

local L, UI = ns.L, ns.UI

local WIDTH, HEIGHT = 1240, 780
local LEFT_X, LEFT_W = 20, 752
local RIGHT_X, RIGHT_W = 800, 420
local GALLERY_BOTTOM = -760
local GAP = 8

local window
local view = { pick = "set", offset = 0, fitTarget = "both" }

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
    view.tab, view.group = tab, group or tab.groups[1]
    view.offset, view.hover = 0, nil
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
        for _, candidate in ipairs(tab.groups) do
            if candidate == group then
                view.tab, view.group = tab, group
            end
        end
    end
    view.offset, view.hover = 0, nil
end

-- Reparto de la galeria: columnas y filas con las que las figuras salen mas grandes
local function GetLayout(count, height)
    local single = view.pick ~= "set"
    local maxCells = single and 24 or 12
    local scrolls = count > maxCells
    local width = LEFT_W - (scrolls and 18 or 0)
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
    -- Personalizados va un poco separada de las categorias genericas y es algo mas ancha
    local gap, apart, wider = 6, 14, 28
    local width = math.min(170, (LEFT_W - apart - wider - gap * (#ns.TABS - 1)) / #ns.TABS)
    for i, tab in ipairs(ns.TABS) do
        local button = UI.Button(parent, width + (tab.personal and wider or 0), 32, tab.name .. "  |cFF8E929B" .. tab.count .. "|r", function() SetView(tab) end)
        button:SetPoint("TOPLEFT", parent, "TOPLEFT", LEFT_X + (i - 1) * (width + gap) + (tab.personal and i > 1 and apart or 0), -52)
        button.label:SetFontObject(GameFontHighlight)
        UI.Tip(button, tab.name, tab.desc)
        UI.OnRefresh(function() button:SetSelected(view.tab == tab) end)
    end
end

-- Un boton por personaje; con flechas si no caben todos
local function CreateCharacterRow(parent)
    local VISIBLE, WIDTH_EACH, X = 4, 142, LEFT_X + 78
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(LEFT_W, 26)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", LEFT_X, -128)
    UI.Text(row, "GameFontHighlightSmall", 0, -7, L.CHARACTER, "gray")

    local first, buttons = 1, {}
    for i = 1, VISIBLE do
        local button = UI.Button(row, WIDTH_EACH, 26, "", function(self) SetView(view.tab, self.group) end)
        button:SetPoint("TOPLEFT", row, "TOPLEFT", X - LEFT_X + (i - 1) * (WIDTH_EACH + 6), 0)
        buttons[i] = button
    end
    local function Step(delta)
        first = math.max(1, math.min(first + delta, #view.tab.groups - VISIBLE + 1))
        ns:RefreshPanel()
    end
    local prev = UI.Button(row, 22, 26, "<", function() Step(-1) end)
    prev:SetPoint("TOPRIGHT", row, "TOPRIGHT", -26, 0)
    local following = UI.Button(row, 22, 26, ">", function() Step(1) end)
    following:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)

    UI.OnRefresh(function()
        row:SetShown(view.tab.personal == true)
        if not view.tab.personal then return end
        local groups = view.tab.groups
        for i, button in ipairs(buttons) do
            local group = groups[first + i - 1]
            button.group = group
            button:SetShown(group ~= nil)
            if group then
                button.label:SetText(group.name .. "  |cFF8E929B" .. #group.presets .. "|r")
                button:SetSelected(group == view.group)
            end
        end
        prev:SetShown(#groups > VISIBLE)
        following:SetShown(#groups > VISIBLE)
    end)
end

--------------------------------------------------------------------------------
-- Galeria
--------------------------------------------------------------------------------
local function IsInUse(item)
    local db = ns:GetDB()
    if db.mode ~= "custom" then return false end
    if view.pick == "set" then
        return db.leftArt == item.left.id and db.rightArt == item.right.id
    end
    return ns:GetArt(view.pick) == item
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
        local top = view.tab.personal and -164 or -132
        local height = top - GALLERY_BOTTOM
        gallery:ClearAllPoints()
        gallery:SetPoint("TOPLEFT", parent, "TOPLEFT", LEFT_X, top)
        gallery:SetSize(LEFT_W, height)

        items = GetItems()
        layout = GetLayout(#items, height)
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
        local db, item = ns:GetDB(), view.hover
        local left, right = ns:GetArt("left"), ns:GetArt("right")
        local current = left.preset == right.preset and left == left.preset.left and right == right.preset.right and left.preset or nil
        local newLeft, newRight = left, right
        if item then
            if view.pick == "set" then
                newLeft, newRight = item.left, item.right
            elseif view.pick == "left" then
                newLeft = item
            else
                newRight = item
            end
        end

        local isNew = newLeft ~= left or newRight ~= right
        local preset = isNew and view.pick == "set" and item or not isNew and current or nil
        if isNew then
            status:SetText(L.PREVIEW)
            UI.Color(status, "teal")
        else
            status:SetText(db.mode == "custom" and L.NOW or L.SHOW_TITLE .. ": " .. (db.mode == "default" and L.SHOW_BLIZZARD or L.SHOW_NONE))
            UI.Color(status, db.mode == "custom" and "gold" or "gray")
        end
        title:SetText(preset and preset.name or L.MIXED)
        desc:SetText(preset and preset.desc or "")

        for side, art in pairs({ left = newLeft, right = newRight }) do
            local _, _, _, flip = ns:GetFit(side, art.id)
            ns.Effects:Show(figures[side], figures[side].tex, art, ns:ShouldFlip(art, side, flip), FIGURE, db.animate)
            names[side]:SetText(art.name)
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
    UI.Choice(f, LEFT_X, -94, 372, 26, {
        { "set", L.PICK_SET, L.PICK_SET_TIP }, { "left", L.PICK_LEFT, L.PICK_LEFT_TIP }, { "right", L.PICK_RIGHT, L.PICK_RIGHT_TIP },
    }, function() return view.pick end, SetPick)
    local desc = UI.Text(f, "GameFontHighlightSmall", LEFT_X + 384, -101, "", "gray", LEFT_W - 384, "RIGHT")
    UI.OnRefresh(function() desc:SetText(view.tab.desc) end)

    CreateCharacterRow(f)
    local gallery = CreateGallery(f)
    gallery.preview = CreateStage(f)
    CreateSettings(f)
    CreateGrip(f)

    f:SetScript("OnShow", function()
        RestoreWindow()
        ViewCurrent()
        ns:RefreshPanel()
    end)
    f:SetScript("OnHide", UI.HideTip)
    return f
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
