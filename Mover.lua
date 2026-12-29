local ADDON_NAME, ns = ...
if not ns.TABS then return end

--[[--------------------------------------------------------------------------
    MOVER LAS FIGURAS CON EL RATON

    Mientras esta activo, cada figura lleva encima un marco propio que recibe el
    raton: se arrastra para moverla y la rueda cambia el tamano. El panel se cierra
    para dejar ver la barra y vuelve a abrirse al terminar.
----------------------------------------------------------------------------]]

local L = ns.L
local toolbar
local handles = {}
local moving, linked, reopenPanel = false, true, false

local function Target(side)
    return linked and "both" or side
end

local function UpdateTexts()
    for side, handle in pairs(handles) do
        local scale, x, y = ns:GetFit(side)
        handle.text:SetText(string.format("%d%%   %d, %d", math.floor(scale * 100 + 0.5), x, y))
    end
end

local function UpdateHandle(handle)
    if not handle.drag then return end
    if not IsMouseButtonDown("LeftButton") then
        handle.drag = nil
        return
    end
    local drag = handle.drag
    local cursorX, cursorY = GetCursorPosition()
    local scale = handle:GetEffectiveScale()
    local dx, dy = (cursorX - drag.cursorX) / scale, (cursorY - drag.cursorY) / scale
    local outward = handle.side == "left" and -1 or 1

    local _, x, y = ns:GetFit(handle.side)
    local newX, newY = math.floor(drag.x + dx * outward + 0.5), math.floor(drag.y + dy + 0.5)
    if newX ~= x then ns:SetFit(Target(handle.side), "x", newX, handle.side) end
    if newY ~= y then ns:SetFit(Target(handle.side), "y", newY, handle.side) end
    UpdateTexts()
end

local function CreateHandle(side)
    local figure = ns.Figures[side]
    local handle = CreateFrame("Frame", nil, figure)
    handle:SetAllPoints(figure)
    handle.side = side
    if handle.SetIgnoreParentAlpha then handle:SetIgnoreParentAlpha(true) end

    local fill = handle:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints(handle)
    fill:SetColorTexture(0.90, 0.74, 0.30, 0.10)
    ns.UI.Border(handle, 0.95, 0.78, 0.25, 0.9)
    handle.text = handle:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    handle.text:SetPoint("BOTTOM", handle, "TOP", 0, 4)
    ns.UI.Color(handle.text, "gold")

    handle:EnableMouseWheel(true)
    handle:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local cursorX, cursorY = GetCursorPosition()
        local _, x, y = ns:GetFit(side)
        self.drag = { cursorX = cursorX, cursorY = cursorY, x = x, y = y }
    end)
    handle:SetScript("OnMouseUp", function(self) self.drag = nil end)
    handle:SetScript("OnUpdate", UpdateHandle)
    handle:SetScript("OnMouseWheel", function(_, step)
        local scale = ns:GetFit(side)
        ns:SetFit(Target(side), "scale", scale + 0.05 * step, side)
        UpdateTexts()
    end)
    handles[side] = handle
    return handle
end

local function CreateToolbar()
    local bar = CreateFrame("Frame", "PeixeEndCapsMoverBar", UIParent)
    bar:SetSize(520, 74)
    bar:SetPoint("TOP", UIParent, "TOP", 0, -90)
    bar:SetFrameStrata("DIALOG")
    bar:EnableMouse(true)
    ns.UI.Backdrop(bar, "window")
    bar:Hide()
    tinsert(UISpecialFrames, "PeixeEndCapsMoverBar")   -- Escape lo cierra

    ns.UI.Text(bar, "GameFontNormal", 16, -12, L.MOVER_TITLE, "gold")
    ns.UI.Text(bar, "GameFontHighlightSmall", 16, -31, L.MOVER_HELP)
    ns.UI.Checkbox(bar, 13, -45, L.MOVER_LINK, nil,
        function() return linked end,
        function(value) linked = value end)
    local done = ns.UI.Button(bar, 110, 26, L.MOVER_DONE, function() bar:Hide() end)
    done:SetPoint("RIGHT", bar, "RIGHT", -16, 0)

    -- En combate se termina solo, para no estorbar con el raton
    bar:RegisterEvent("PLAYER_REGEN_DISABLED")
    bar:SetScript("OnEvent", function(self) self:Hide() end)
    bar:SetScript("OnHide", function() ns:StopMoving() end)
    return bar
end

function ns:IsMoving()
    return moving
end

function ns:StartMoving()
    if moving then return end
    if InCombatLockdown() then
        ns:Print(L.MOVER_COMBAT)
        return
    end
    moving = true
    reopenPanel = ns:HidePanel()
    if ns:GetDB().mode ~= "custom" then ns:SetMode("custom") else ns:Apply() end

    toolbar = toolbar or CreateToolbar()
    toolbar:Show()
    for _, side in ipairs({ "left", "right" }) do
        local handle = handles[side] or CreateHandle(side)
        handle:SetFrameLevel(ns.Figures[side]:GetFrameLevel() + 5)
        handle:EnableMouse(true)
        handle:Show()
    end
    UpdateTexts()
end

function ns:StopMoving()
    if not moving then return end
    moving = false
    for _, handle in pairs(handles) do
        handle.drag = nil
        handle:EnableMouse(false)
        handle:Hide()
    end
    if toolbar and toolbar:IsShown() then toolbar:Hide() end
    if reopenPanel and not InCombatLockdown() then
        -- un instante despues: si se ha terminado con Escape, esa misma pulsacion cerraria el panel
        C_Timer.After(0, function() ns:ShowPanel() end)
    end
    reopenPanel = false
end
