local ADDON_NAME, ns = ...

local optionsWindow
local blizzPanel
local refreshCallbacks = {}

local function AddRefresh(fn)
    table.insert(refreshCallbacks, fn)
end

function ns:RefreshOptionsUI()
    for _, fn in ipairs(refreshCallbacks) do
        fn()
    end
end

local function ApplyDarkBackdrop(frame, borderR, borderG, borderB, bgAlpha)
    if BackdropTemplateMixin and not frame.SetBackdrop then
        Mixin(frame, BackdropTemplateMixin)
    end
    if frame.SetBackdrop then
        frame:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 32,
            edgeSize = 14,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        frame:SetBackdropColor(0.08, 0.09, 0.11, bgAlpha or 0.94)
        frame:SetBackdropBorderColor(borderR or 0.72, borderG or 0.58, borderB or 0.30, 1)
    else
        local bg = frame:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(frame)
        bg:SetColorTexture(0.08, 0.09, 0.11, bgAlpha or 0.92)
    end
end

local function CreateSectionTitle(parent, text, x, y)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    fs:SetText("|cFFD4A857" .. text .. "|r")
    return fs
end

local function CreateStyledSlider(parent, name, label, minVal, maxVal, step, formatFn, getVal, setVal, x, y, width)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(width or 270, 42)
    holder:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

    local title = holder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    title:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
    title:SetText(label)

    local valueText = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    valueText:SetPoint("TOPRIGHT", holder, "TOPRIGHT", 0, 0)
    valueText:SetTextColor(0.88, 0.76, 0.45)

    local slider = CreateFrame("Slider", name, holder)
    slider:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, -15)
    slider:SetSize(width or 270, 16)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    slider:EnableMouse(true)

    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("LEFT", slider, "LEFT", 0, 0)
    track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
    track:SetHeight(6)
    track:SetColorTexture(0.18, 0.19, 0.22, 1)

    local trackBorder = slider:CreateTexture(nil, "BORDER")
    trackBorder:SetPoint("TOPLEFT", track, "TOPLEFT", -1, 1)
    trackBorder:SetPoint("BOTTOMRIGHT", track, "BOTTOMRIGHT", 1, -1)
    trackBorder:SetColorTexture(0.55, 0.44, 0.24, 0.85)

    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(14, 18)
    thumb:SetColorTexture(0.86, 0.70, 0.34, 1)
    slider:SetThumbTexture(thumb)

    local lowText = holder:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    lowText:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 0, -1)
    lowText:SetText(formatFn(minVal))

    local highText = holder:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    highText:SetPoint("TOPRIGHT", slider, "BOTTOMRIGHT", 0, -1)
    highText:SetText(formatFn(maxVal))

    local updating = false
    slider:SetScript("OnValueChanged", function(self, value)
        if updating then return end
        local rounded = math.floor(value / step + 0.5) * step
        valueText:SetText(formatFn(rounded))
        setVal(rounded)
        ns:Apply()
    end)

    AddRefresh(function()
        updating = true
        local v = getVal()
        slider:SetValue(v)
        valueText:SetText(formatFn(v))
        updating = false
    end)

    return holder
end

local function CreateStyledCheckbox(parent, label, getVal, setVal, x, y)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    cb:SetSize(22, 22)

    local text = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    text:SetText(label)

    cb:SetScript("OnClick", function(self)
        setVal(self:GetChecked() and true or false)
        ns:Apply()
        ns:RefreshOptionsUI()
    end)

    AddRefresh(function()
        cb:SetChecked(getVal() and true or false)
    end)

    return cb
end

local function CreatePresetCard(parent, preset, index, x, y, cardW, cardH)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(cardW, cardH)
    btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    ApplyDarkBackdrop(btn, 0.40, 0.42, 0.46, 0.85)

    local highlight = btn:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(btn)
    highlight:SetColorTexture(0.85, 0.70, 0.35, 0.12)

    local title = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("TOP", btn, "TOP", 0, -5)
    title:SetText(index .. ". " .. preset.name)

    local previewSize = 40
    local leftTex = btn:CreateTexture(nil, "ARTWORK")
    leftTex:SetSize(previewSize, previewSize)
    leftTex:SetPoint("TOPLEFT", btn, "TOPLEFT", 20, -20)
    leftTex:SetTexture(preset.left)

    local rightTex = btn:CreateTexture(nil, "ARTWORK")
    rightTex:SetSize(previewSize, previewSize)
    rightTex:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -20, -20)
    rightTex:SetTexture(preset.right)

    btn:SetScript("OnClick", function()
        ns:SelectPreset(preset.id)
    end)

    btn:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(index .. ". " .. preset.name, 0.95, 0.82, 0.45)
            GameTooltip:AddLine(preset.desc, 0.85, 0.85, 0.85, true)
            GameTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    AddRefresh(function()
        local db = ns:GetDB()
        local selected = (db.mode == "custom" and db.leftArt == preset.leftId and db.rightArt == preset.rightId)
        if btn.SetBackdropBorderColor then
            if selected then
                btn:SetBackdropBorderColor(0.95, 0.78, 0.25, 1)
                btn:SetBackdropColor(0.18, 0.15, 0.09, 0.95)
            else
                btn:SetBackdropBorderColor(0.38, 0.40, 0.44, 0.9)
                btn:SetBackdropColor(0.09, 0.10, 0.12, 0.85)
            end
        end
    end)

    return btn
end

-- Cuadricula compacta (8 columnas x 3 filas = hasta 24 miniaturas por lado)
local function CreateSideArtworkPicker(parent, titleLabel, side, x, y)
    local dbKey = (side == "left") and "leftArt" or "rightArt"
    local flipKey = (side == "left") and "flipLeft" or "flipRight"

    local header = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    header:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    header:SetText(titleLabel)

    local selectedLabel = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    selectedLabel:SetPoint("LEFT", header, "RIGHT", 6, 0)
    selectedLabel:SetTextColor(0.88, 0.76, 0.45)

    local cols = 8
    local tileSize = 32
    local tileGap = 3

    for i, art in ipairs(ns.ARTWORKS) do
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)

        local tile = CreateFrame("Button", nil, parent)
        tile:SetSize(tileSize, tileSize)
        tile:SetPoint(
            "TOPLEFT", parent, "TOPLEFT",
            x + col * (tileSize + tileGap),
            y - 16 - row * (tileSize + tileGap)
        )
        ApplyDarkBackdrop(tile, 0.35, 0.37, 0.42, 0.90)

        local tex = tile:CreateTexture(nil, "ARTWORK")
        tex:SetPoint("TOPLEFT", tile, "TOPLEFT", 2, -2)
        tex:SetPoint("BOTTOMRIGHT", tile, "BOTTOMRIGHT", -2, 2)
        tex:SetTexture(art.texture)

        local hl = tile:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints(tile)
        hl:SetColorTexture(0.90, 0.75, 0.35, 0.18)

        tile:SetScript("OnClick", function()
            ns:SelectArtwork(side, art.id)
        end)

        tile:SetScript("OnEnter", function(self)
            if GameTooltip then
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:SetText(i .. ". " .. art.name, 0.95, 0.82, 0.45)
                GameTooltip:AddLine("Clic para colocar en el lado " .. (side == "left" and "izquierdo." or "derecho."), 0.85, 0.85, 0.85, true)
                GameTooltip:Show()
            end
        end)
        tile:SetScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)

        AddRefresh(function()
            local db = ns:GetDB()
            local isSelected = (db.mode == "custom" and db[dbKey] == art.id)
            local shouldFlip = ns:ShouldFlipArtwork(art, side, db[flipKey])
            if shouldFlip then
                tex:SetTexCoord(1, 0, 0, 1)
            else
                tex:SetTexCoord(0, 1, 0, 1)
            end
            if tile.SetBackdropBorderColor then
                if isSelected then
                    tile:SetBackdropBorderColor(0.95, 0.78, 0.25, 1)
                    tile:SetBackdropColor(0.24, 0.20, 0.10, 0.98)
                else
                    tile:SetBackdropBorderColor(0.32, 0.34, 0.38, 0.9)
                    tile:SetBackdropColor(0.08, 0.09, 0.11, 0.88)
                end
            end
        end)
    end

    AddRefresh(function()
        local db = ns:GetDB()
        local art = ns.ARTWORK_BY_ID[db[dbKey]] or ns.ARTWORKS[1]
        selectedLabel:SetText(art.shortName)
    end)
end

local function PopulateOptionsContent(container, isStandalone)
    local topY = isStandalone and -34 or -12

    local subtitle = container:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", container, "TOPLEFT", 18, topY)
    subtitle:SetText(#ns.PRESETS .. " sets (" .. #ns.ARTWORKS .. " adornos combinables en bronce y plata)  |cFF888888(v" .. ns.VERSION .. ")|r")

    -- Seccion 1: Sets rapidos (4 columnas x 3 filas = hasta 12 sets)
    CreateSectionTitle(container, "1. Sets rapidos", 18, topY - 18)

    local cardW, cardH, gapX, gapY = 140, 66, 8, 6
    for i, preset in ipairs(ns.PRESETS) do
        local col = (i - 1) % 4
        local row = math.floor((i - 1) / 4)
        local cx = 18 + col * (cardW + gapX)
        local cy = topY - 34 - row * (cardH + gapY)
        CreatePresetCard(container, preset, i, cx, cy, cardW, cardH)
    end

    -- Seccion 2: Combinacion libre (hasta 24 miniaturas clicables por lado)
    local mixTitleY = topY - 252
    CreateSectionTitle(container, "2. Combinacion libre (elige cualquiera de los " .. #ns.ARTWORKS .. " disenos en cada lado)", 18, mixTitleY)

    CreateSideArtworkPicker(container, "Izquierda:", "left", 18, mixTitleY - 16)
    CreateSideArtworkPicker(container, "Derecha:", "right", 324, mixTitleY - 16)

    local modeY = mixTitleY - 142
    local mirrorBtn = CreateFrame("Button", nil, container, "UIPanelButtonTemplate")
    mirrorBtn:SetSize(165, 22)
    mirrorBtn:SetPoint("TOPLEFT", container, "TOPLEFT", 18, modeY)
    mirrorBtn:SetText("Igualar ambos (Izq.)")
    mirrorBtn:SetScript("OnClick", function()
        local db = ns:GetDB()
        ns:SelectArtwork("both", db.leftArt)
    end)

    local defaultBtn = CreateFrame("Button", nil, container, "UIPanelButtonTemplate")
    defaultBtn:SetSize(155, 22)
    defaultBtn:SetPoint("LEFT", mirrorBtn, "RIGHT", 8, 0)
    defaultBtn:SetText("Por defecto (Blizzard)")
    defaultBtn:SetScript("OnClick", function()
        ns:SelectPreset("default")
    end)

    local hideBtn = CreateFrame("Button", nil, container, "UIPanelButtonTemplate")
    hideBtn:SetSize(125, 22)
    hideBtn:SetPoint("LEFT", defaultBtn, "RIGHT", 8, 0)
    hideBtn:SetText("Ocultar ambos")
    hideBtn:SetScript("OnClick", function()
        ns:SelectPreset("hidden")
    end)

    local statusText = container:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    statusText:SetPoint("LEFT", hideBtn, "RIGHT", 10, 0)
    AddRefresh(function()
        local db = ns:GetDB()
        if db.mode == "default" then
            statusText:SetText("|cFFAAAAB0Blizzard|r")
        elseif db.mode == "hidden" then
            statusText:SetText("|cFFFF7777Ocultos|r")
        else
            statusText:SetText("|cFF66DD66Activos|r")
        end
    end)

    -- Seccion 3: Escala, posicion y opacidad
    local slidersTitleY = modeY - 32
    CreateSectionTitle(container, "3. Escala, posicion y opacidad", 18, slidersTitleY)

    local prefix = isStandalone and "PeixeOptWin_" or "PeixeOptBlizz_"
    local row1Y = slidersTitleY - 16
    local row2Y = row1Y - 46

    CreateStyledSlider(
        container, prefix .. "Scale", "Escala", 0.40, 2.00, 0.05,
        function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end,
        function() return ns:GetDB().scale end,
        function(v) ns:GetDB().scale = v end,
        18, row1Y, 270
    )

    CreateStyledSlider(
        container, prefix .. "Alpha", "Opacidad", 0.10, 1.00, 0.05,
        function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end,
        function() return ns:GetDB().alpha end,
        function(v) ns:GetDB().alpha = v end,
        330, row1Y, 270
    )

    CreateStyledSlider(
        container, prefix .. "OffsetX", "Separacion horizontal (X)", -100, 100, 1,
        function(v) return string.format("%d px", v) end,
        function() return ns:GetDB().offsetX end,
        function(v) ns:GetDB().offsetX = v end,
        18, row2Y, 270
    )

    CreateStyledSlider(
        container, prefix .. "OffsetY", "Altura vertical (Y)", -100, 100, 1,
        function(v) return string.format("%d px", v) end,
        function() return ns:GetDB().offsetY end,
        function(v) ns:GetDB().offsetY = v end,
        330, row2Y, 270
    )

    -- Seccion 4: Opciones adicionales (2x2 compacto)
    local checkTitleY = row2Y - 48
    CreateSectionTitle(container, "4. Opciones adicionales", 18, checkTitleY)

    CreateStyledCheckbox(
        container, "Voltear adorno izquierdo",
        function() return ns:GetDB().flipLeft end,
        function(v) ns:GetDB().flipLeft = v end,
        16, checkTitleY - 16
    )

    CreateStyledCheckbox(
        container, "Voltear adorno derecho",
        function() return ns:GetDB().flipRight end,
        function(v) ns:GetDB().flipRight = v end,
        328, checkTitleY - 16
    )

    CreateStyledCheckbox(
        container, "Mostrar si arte de barra esta oculto (Modo Edicion)",
        function() return ns:GetDB().forceShow end,
        function(v) ns:GetDB().forceShow = v end,
        16, checkTitleY - 38
    )

    CreateStyledCheckbox(
        container, "Guardar configuracion solo para este personaje",
        function() return ns:IsPerChar() end,
        function(v) ns:SetPerChar(v) end,
        328, checkTitleY - 38
    )

    local resetBtn = CreateFrame("Button", nil, container, "UIPanelButtonTemplate")
    resetBtn:SetSize(165, 24)
    resetBtn:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -18, 12)
    resetBtn:SetText("Restablecer valores")
    resetBtn:SetScript("OnClick", function()
        ns:ResetProfile()
        ns:RefreshOptionsUI()
        ns:Print("Valores restablecidos.")
    end)

    local tip = container:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    tip:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 18, 17)
    tip:SetText("Comandos: /peixe  |  /peixe 1.." .. #ns.PRESETS .. "  |  /peixe izq/der/ambos 1.." .. #ns.ARTWORKS)
end

local function CreateStandaloneWindow()
    if optionsWindow then return optionsWindow end

    local f = CreateFrame("Frame", "PeixeEndCapsOptionsWindow", UIParent)
    f:SetSize(620, 676)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    ApplyDarkBackdrop(f, 0.78, 0.62, 0.30, 0.96)

    if UISpecialFrames then
        table.insert(UISpecialFrames, "PeixeEndCapsOptionsWindow")
    end

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -12)
    title:SetText("|cFFD4A857Peixe|r|cFFC8D0D8EndCaps|r")

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)

    PopulateOptionsContent(f, true)

    f:SetScript("OnShow", function()
        ns:RefreshOptionsUI()
    end)

    f:Hide()
    optionsWindow = f
    return f
end

local function RegisterBlizzardSettings()
    if blizzPanel then return end

    blizzPanel = CreateFrame("Frame", "PeixeEndCapsBlizzOptionsPanel", UIParent)
    blizzPanel.name = "PeixeEndCaps"

    local header = blizzPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    header:SetPoint("TOPLEFT", blizzPanel, "TOPLEFT", 18, -12)
    header:SetText("|cFFD4A857Peixe|r|cFFC8D0D8EndCaps|r")

    local subHolder = CreateFrame("Frame", nil, blizzPanel)
    subHolder:SetPoint("TOPLEFT", blizzPanel, "TOPLEFT", 0, -24)
    subHolder:SetSize(620, 654)

    PopulateOptionsContent(subHolder, false)

    blizzPanel:SetScript("OnShow", function()
        ns:RefreshOptionsUI()
    end)

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(blizzPanel, "PeixeEndCaps")
        category.ID = "PeixeEndCaps"
        Settings.RegisterAddOnCategory(category)
        ns.settingsCategory = category
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(blizzPanel)
    end
end

function ns:InitOptions()
    CreateStandaloneWindow()
    RegisterBlizzardSettings()
end

function ns:ToggleOptionsWindow()
    local win = CreateStandaloneWindow()
    if win:IsShown() then
        win:Hide()
    else
        ns:RefreshOptionsUI()
        win:Show()
    end
end
