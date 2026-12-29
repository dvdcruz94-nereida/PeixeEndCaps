local ADDON_NAME, ns = ...
if not ns.TABS then return end

-- Boton del minimapa, con las mismas medidas que el de los demas addons (LibDBIcon).
-- Se guarda por cuenta: PeixeEndCapsDB.minimap = { hide, angle }

local L = ns.L
local DEFAULT_ANGLE = 205
local button

-- Cuadrantes redondos de cada forma de minimapa: abajo-derecha, abajo-izquierda, arriba-derecha, arriba-izquierda
local ROUND_QUADRANTS = {
    ["ROUND"] = { true, true, true, true },
    ["SQUARE"] = { false, false, false, false },
    ["CORNER-TOPLEFT"] = { false, false, false, true },
    ["CORNER-TOPRIGHT"] = { false, false, true, false },
    ["CORNER-BOTTOMLEFT"] = { false, true, false, false },
    ["CORNER-BOTTOMRIGHT"] = { true, false, false, false },
    ["SIDE-LEFT"] = { false, true, false, true },
    ["SIDE-RIGHT"] = { true, false, true, false },
    ["SIDE-TOP"] = { false, false, true, true },
    ["SIDE-BOTTOM"] = { true, true, false, false },
    ["TRICORNER-TOPLEFT"] = { false, true, true, true },
    ["TRICORNER-TOPRIGHT"] = { true, false, true, true },
    ["TRICORNER-BOTTOMLEFT"] = { true, true, false, true },
    ["TRICORNER-BOTTOMRIGHT"] = { true, true, true, false },
}

local function UpdatePosition()
    local angle = math.rad(PeixeEndCapsDB.minimap.angle or DEFAULT_ANGLE)
    local x, y, quadrant = math.cos(angle), math.sin(angle), 1
    if x < 0 then quadrant = quadrant + 1 end
    if y > 0 then quadrant = quadrant + 2 end
    local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
    local w, h = Minimap:GetWidth() / 2 + 5, Minimap:GetHeight() / 2 + 5
    if (ROUND_QUADRANTS[shape] or ROUND_QUADRANTS.ROUND)[quadrant] then
        x, y = x * w, y * h
    else
        local diagonalW, diagonalH = math.sqrt(2 * w * w) - 10, math.sqrt(2 * h * h) - 10
        x = math.max(-w, math.min(x * diagonalW, w))
        y = math.max(-h, math.min(y * diagonalH, h))
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function FollowCursor()
    local centerX, centerY = Minimap:GetCenter()
    if not centerX then return end
    local cursorX, cursorY = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    PeixeEndCapsDB.minimap.angle = math.deg(math.atan2(cursorY / scale - centerY, cursorX / scale - centerX)) % 360
    UpdatePosition()
end

local function ShowTooltip(owner)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
    GameTooltip:SetText("PeixeEndCaps", 0.95, 0.82, 0.45)
    GameTooltip:AddLine(L.MINIMAP_CLICK, 0.90, 0.90, 0.90)
    GameTooltip:AddLine(L.MINIMAP_RIGHT, 0.90, 0.90, 0.90)
    if owner == button then
        GameTooltip:AddLine(L.MINIMAP_DRAG, 0.60, 0.60, 0.64)
    end
    GameTooltip:Show()
end

local function HideTooltip()
    if GameTooltip then GameTooltip:Hide() end
end

local function OnClick(mouseButton)
    if mouseButton == "RightButton" then
        ns:StartMoving()
    else
        ns:TogglePanel()
    end
end

local function CreateButton()
    button = CreateFrame("Button", "PeixeEndCapsMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    -- El borde de Blizzard mide distinto en el juego actual y en los demas clientes
    local retail = WOW_PROJECT_MAINLINE and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
    local background = button:CreateTexture(nil, "BACKGROUND")
    local icon = button:CreateTexture(nil, "ARTWORK")
    local border = button:CreateTexture(nil, "OVERLAY")
    if retail then
        background:SetSize(24, 24)
        background:SetPoint("CENTER", button, "CENTER", 0, 0)
        icon:SetSize(19, 19)
        icon:SetPoint("CENTER", button, "CENTER", 0, 0)
        border:SetSize(50, 50)
    else
        background:SetSize(20, 20)
        background:SetPoint("TOPLEFT", button, "TOPLEFT", 7, -5)
        icon:SetSize(19, 19)
        icon:SetPoint("TOPLEFT", button, "TOPLEFT", 6, -5)
        border:SetSize(53, 53)
    end
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    icon:SetTexture(ns.TEX_PATH .. "icon.tga")
    border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    button:SetScript("OnClick", function(_, mouseButton) OnClick(mouseButton) end)
    button:SetScript("OnEnter", ShowTooltip)
    button:SetScript("OnLeave", HideTooltip)
    button:SetScript("OnDragStart", function(self)
        HideTooltip()
        self:SetScript("OnUpdate", FollowCursor)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
end

function ns:SetMinimapShown(shown)
    PeixeEndCapsDB.minimap.hide = not shown or nil
    if not Minimap then return end
    if shown then
        if not button then CreateButton() end
        UpdatePosition()
        button:Show()
    elseif button then
        button:Hide()
    end
    if self.RefreshPanel then self:RefreshPanel() end
end

function ns:InitMinimap()
    self:SetMinimapShown(not PeixeEndCapsDB.minimap.hide)
end

-- Menu de addons que hay junto al minimapa en los clientes modernos (se declara en el .toc)
function PeixeEndCaps_OnAddonCompartmentClick(_, mouseButton)
    OnClick(mouseButton)
end

function PeixeEndCaps_OnAddonCompartmentEnter(_, menuButton)
    ShowTooltip(menuButton)
end

function PeixeEndCaps_OnAddonCompartmentLeave()
    HideTooltip()
end
