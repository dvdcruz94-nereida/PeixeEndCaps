local ADDON_NAME, ns = ...
if not ns.TABS then return end

-- Piezas del panel: textos, botones, casillas y deslizadores, todos con el mismo aspecto.
-- Las que muestran un valor se apuntan con UI.OnRefresh y se ponen al dia con UI.Refresh.
local UI = {}
ns.UI = UI

local COLORS = {
    gold = { 0.89, 0.72, 0.38 },
    white = { 0.93, 0.94, 0.96 },
    gray = { 0.62, 0.65, 0.70 },
    teal = { 0.42, 0.82, 0.80 },
}
UI.COLORS = COLORS

local callbacks = {}

function UI.OnRefresh(fn)
    callbacks[#callbacks + 1] = fn
    return fn
end

function UI.Refresh()
    for i = 1, #callbacks do callbacks[i]() end
end

--------------------------------------------------------------------------------
-- Fondos y bordes
--------------------------------------------------------------------------------
-- Borde fino de cuatro lineas; devuelve una funcion para cambiarle el color
function UI.Border(frame, r, g, b, a)
    local lines = {}
    for i = 1, 4 do
        lines[i] = frame:CreateTexture(nil, "BORDER")
        lines[i]:SetColorTexture(r, g, b, a or 1)
    end
    lines[1]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    lines[1]:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, -1.5)
    lines[2]:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, 1.5)
    lines[2]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    lines[3]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    lines[3]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", 1.5, 0)
    lines[4]:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1.5, 0)
    lines[4]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    return function(nr, ng, nb, na)
        for i = 1, 4 do lines[i]:SetColorTexture(nr, ng, nb, na or 1) end
    end
end

local LOOKS = {
    normal = { 0.105, 0.115, 0.135, 0.96, 0.28, 0.30, 0.34 },
    hover = { 0.150, 0.155, 0.170, 0.98, 0.62, 0.52, 0.32 },
    selected = { 0.215, 0.180, 0.100, 0.98, 0.95, 0.77, 0.32 },
    window = { 0.055, 0.062, 0.075, 0.985, 0.62, 0.50, 0.28 },
}

-- Caja plana: frame:SetLook("normal" | "hover" | "selected" | "window")
function UI.Backdrop(frame, look)
    local background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(frame)
    local setBorder = UI.Border(frame, 0, 0, 0, 1)
    function frame:SetLook(name)
        local c = LOOKS[name]
        background:SetColorTexture(c[1], c[2], c[3], c[4])
        setBorder(c[5], c[6], c[7], 1)
    end
    frame:SetLook(look or "normal")
end

--------------------------------------------------------------------------------
-- Textos y ayudas
--------------------------------------------------------------------------------
function UI.Color(fontString, color)
    local c = COLORS[color or "white"]
    fontString:SetTextColor(c[1], c[2], c[3])
end

function UI.Text(parent, font, x, y, text, color, width, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if width then
        fs:SetWidth(width)
        fs:SetJustifyH(justify or "LEFT")
    end
    UI.Color(fs, color)
    fs:SetText(text or "")
    return fs
end

function UI.HideTip()
    if GameTooltip then GameTooltip:Hide() end
end

-- Muestra una ayuda: titulo y lineas { texto, color }
function UI.ShowTip(owner, title, ...)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    GameTooltip:SetText(title, COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
    for i = 1, select("#", ...) do
        local line = select(i, ...)
        if line then
            local c = COLORS[line[2] or "white"]
            GameTooltip:AddLine(line[1], c[1], c[2], c[3], true)
        end
    end
    GameTooltip:Show()
end

function UI.Tip(frame, title, text)
    if not text then return end
    frame:HookScript("OnEnter", function(self) UI.ShowTip(self, title, { text }) end)
    frame:HookScript("OnLeave", UI.HideTip)
end

local function ClickSound()
    if PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON then
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end
end
UI.ClickSound = ClickSound

--------------------------------------------------------------------------------
-- Boton plano y grupo de botones
--------------------------------------------------------------------------------
-- align = "LEFT" pone el texto a la izquierda; si no, centrado
function UI.Button(parent, width, height, text, onClick, align)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, height)
    UI.Backdrop(button, "normal")

    local label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    local point, inset = align or "CENTER", align and 10 or 0
    label:SetPoint(point, button, point, inset, 0)
    label:SetText(text)
    button.label = label

    local selected, hovered = false, false
    local function Update()
        button:SetLook(selected and "selected" or hovered and "hover" or "normal")
        UI.Color(label, selected and "gold" or "white")
    end
    function button:SetSelected(value)
        selected = value and true or false
        Update()
    end
    button:SetScript("OnEnter", function() hovered = true Update() end)
    button:SetScript("OnLeave", function() hovered = false Update() end)
    button:SetScript("OnMouseDown", function() label:SetPoint(point, button, point, inset + 1, -1) end)
    button:SetScript("OnMouseUp", function() label:SetPoint(point, button, point, inset, 0) end)
    button:SetScript("OnClick", function(self)
        ClickSound()
        onClick(self)
    end)
    Update()
    return button
end

-- Botones de los que solo uno esta marcado. items = { { value, label, tip }, ... }
function UI.Choice(parent, x, y, width, height, items, get, set)
    local gap = 4
    local each = (width - gap * (#items - 1)) / #items
    local buttons = {}
    for i, item in ipairs(items) do
        local button = UI.Button(parent, each, height, item[2], function() set(item[1]) end)
        button:SetPoint("TOPLEFT", parent, "TOPLEFT", x + (i - 1) * (each + gap), y)
        UI.Tip(button, item[2], item[3])
        buttons[i] = button
    end
    UI.OnRefresh(function()
        local current = get()
        for i, item in ipairs(items) do buttons[i]:SetSelected(item[1] == current) end
    end)
    return buttons
end

--------------------------------------------------------------------------------
-- Casilla
--------------------------------------------------------------------------------
function UI.Checkbox(parent, x, y, text, tip, get, set)
    local box = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    box:SetSize(24, 24)
    box:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

    local label = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", box, "RIGHT", 3, 0)
    UI.Color(label, "white")
    label:SetText(text)
    -- tambien se puede pulsar sobre el texto
    local textWidth = label:GetStringWidth()
    box:SetHitRectInsets(0, -(textWidth + 6), 0, 0)
    box.fullWidth = 24 + 3 + textWidth

    box:SetScript("OnClick", function(self)
        ClickSound()
        set(self:GetChecked() and true or false)
    end)
    UI.Tip(box, text, tip)
    UI.OnRefresh(function() box:SetChecked(get()) end)()
    return box
end

--------------------------------------------------------------------------------
-- Deslizador con botones de paso fino y rueda del raton
--------------------------------------------------------------------------------
-- options = { label, tip, min, max, step, format, get, set }
function UI.Slider(parent, x, y, width, options)
    local LABEL, VALUE, BUTTON = 86, 52, 22
    local barWidth = width - LABEL - VALUE - 2 * (BUTTON + 6)
    local updating = false

    local function Set(value)
        options.set(math.max(options.min, math.min(options.max, value)))
    end

    UI.Text(parent, "GameFontHighlightSmall", x, y - 5, options.label)
    local valueText = UI.Text(parent, "GameFontHighlightSmall", x + width - VALUE, y - 5, "", "gold", VALUE, "RIGHT")

    local slider = CreateFrame("Slider", nil, parent)
    slider:SetSize(barWidth, 22)
    slider:SetPoint("TOPLEFT", parent, "TOPLEFT", x + LABEL + BUTTON + 6, y)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(options.min, options.max)
    slider:SetValueStep(options.step)
    slider:SetObeyStepOnDrag(true)
    slider:EnableMouse(true)
    slider:EnableMouseWheel(true)

    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("LEFT", slider, "LEFT", 0, 0)
    track:SetSize(barWidth, 6)
    track:SetColorTexture(0.20, 0.21, 0.25, 1)
    local fill = slider:CreateTexture(nil, "BORDER")
    fill:SetPoint("LEFT", slider, "LEFT", 0, 0)
    fill:SetSize(1, 6)
    fill:SetColorTexture(0.66, 0.52, 0.26, 1)
    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(10, 18)
    thumb:SetColorTexture(0.93, 0.76, 0.40, 1)
    slider:SetThumbTexture(thumb)

    slider:SetScript("OnValueChanged", function(_, value)
        if not updating then
            Set(math.floor(value / options.step + 0.5) * options.step)
        end
    end)
    slider:SetScript("OnMouseWheel", function(_, direction)
        Set(options.get() + options.step * direction)
    end)
    UI.Tip(slider, options.label, options.tip and (options.tip .. "\n" .. ns.L.SLIDER_TIP) or ns.L.SLIDER_TIP)

    local minus = UI.Button(parent, BUTTON, BUTTON, "-", function() Set(options.get() - options.step) end)
    minus:SetPoint("TOPLEFT", parent, "TOPLEFT", x + LABEL, y)
    local plus = UI.Button(parent, BUTTON, BUTTON, "+", function() Set(options.get() + options.step) end)
    plus:SetPoint("TOPLEFT", parent, "TOPLEFT", x + LABEL + BUTTON + 12 + barWidth, y)

    UI.OnRefresh(function()
        local value = options.get()
        updating = true
        slider:SetValue(value)
        updating = false
        local ratio = (value - options.min) / (options.max - options.min)
        fill:SetWidth(math.max(1, 5 + (barWidth - 10) * math.max(0, math.min(1, ratio))))
        valueText:SetText(options.format(value))
    end)
    return slider
end
