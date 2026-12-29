local ADDON_NAME, ns = ...

local TEX_PATH = "Interface\\AddOns\\" .. ADDON_NAME .. "\\Textures\\"

ns.ADDON_NAME = ADDON_NAME
ns.VERSION = "1.2.0"

-- Todas las ilustraciones individuales disponibles para cualquier lateral (izquierdo o derecho)
ns.ARTWORKS = {
    {
        id = "set1_left",
        shortName = "Murloc: Espada y Escudo",
        name = "Murloc Guardian: Espada y Escudo Redondo",
        texture = TEX_PATH .. "set1_left.tga",
        naturalSide = "left",
    },
    {
        id = "set1_right",
        shortName = "Murloc: Maza y Escudo",
        name = "Murloc Guardian: Maza y Escudo Torre",
        texture = TEX_PATH .. "set1_right.tga",
        naturalSide = "right",
    },
    {
        id = "set2_left",
        shortName = "Murloc: Mandoble 2M",
        name = "Murloc Berserker: Mandoble a Dos Manos",
        texture = TEX_PATH .. "set2_left.tga",
        naturalSide = "left",
    },
    {
        id = "set2_right",
        shortName = "Murloc: Doble Hacha",
        name = "Murloc Berserker: Doble Hacha de Furia",
        texture = TEX_PATH .. "set2_right.tga",
        naturalSide = "right",
    },
    {
        id = "set3_left",
        shortName = "Murloc: Martillo",
        name = "Murloc Senor de Guerra: Martillo y Corona",
        texture = TEX_PATH .. "set3_left.tga",
        naturalSide = "left",
    },
    {
        id = "set3_right",
        shortName = "Murloc: Tridente",
        name = "Murloc Senor de Guerra: Tridente y Cuerno",
        texture = TEX_PATH .. "set3_right.tga",
        naturalSide = "right",
    },
    {
        id = "set4_left",
        shortName = "Tauren: Martillo 2M",
        name = "Guerrero Tauren: Gran Martillo a Dos Manos",
        texture = TEX_PATH .. "set4_left.tga",
        naturalSide = "left",
    },
    {
        id = "set4_right",
        shortName = "Tauren: Hacha y Escudo",
        name = "Guerrero Tauren: Hacha y Escudo Tribal",
        texture = TEX_PATH .. "set4_right.tga",
        naturalSide = "right",
    },
    {
        id = "set5_left",
        shortName = "Orco: Gran Hacha",
        name = "Guerrero Orco: Gran Hacha de Batalla",
        texture = TEX_PATH .. "set5_left.tga",
        naturalSide = "left",
    },
    {
        id = "set5_right",
        shortName = "Orco: Furia Doble Arma",
        name = "Guerrero Orco: Espada y Hacha de Furia",
        texture = TEX_PATH .. "set5_right.tga",
        naturalSide = "right",
    },
}

ns.ARTWORK_BY_ID = {}
for _, art in ipairs(ns.ARTWORKS) do
    ns.ARTWORK_BY_ID[art.id] = art
end

-- Sets predefinidos de seleccion rapida
ns.PRESETS = {
    {
        id = "escudo",
        name = "Murlocs Escudo",
        desc = "Espada/escudo + Maza/escudo",
        leftId = "set1_left",
        rightId = "set1_right",
        left = TEX_PATH .. "set1_left.tga",
        right = TEX_PATH .. "set1_right.tga",
    },
    {
        id = "furia",
        name = "Murlocs Furia",
        desc = "Mandoble 2M + Doble hacha",
        leftId = "set2_left",
        rightId = "set2_right",
        left = TEX_PATH .. "set2_left.tga",
        right = TEX_PATH .. "set2_right.tga",
    },
    {
        id = "guerra",
        name = "Murlocs Guerra",
        desc = "Martillo + Tridente/cuerno",
        leftId = "set3_left",
        rightId = "set3_right",
        left = TEX_PATH .. "set3_left.tga",
        right = TEX_PATH .. "set3_right.tga",
    },
    {
        id = "tauren",
        name = "Guerreros Tauren",
        desc = "Martillo 2M + Hacha y escudo",
        leftId = "set4_left",
        rightId = "set4_right",
        left = TEX_PATH .. "set4_left.tga",
        right = TEX_PATH .. "set4_right.tga",
    },
    {
        id = "orco",
        name = "Guerreros Orco",
        desc = "Gran hacha + Doble arma furia",
        leftId = "set5_left",
        rightId = "set5_right",
        left = TEX_PATH .. "set5_left.tga",
        right = TEX_PATH .. "set5_right.tga",
    },
}

ns.PRESET_BY_ID = {}
for _, preset in ipairs(ns.PRESETS) do
    ns.PRESET_BY_ID[preset.id] = preset
end

ns.DEFAULTS = {
    mode = "custom",          -- "custom", "default", "hidden"
    leftArt = "set1_left",    -- cualquiera de los IDs de ns.ARTWORKS
    rightArt = "set1_right",  -- cualquiera de los IDs de ns.ARTWORKS
    scale = 1.05,
    offsetX = 0,
    offsetY = -4,
    alpha = 1.0,
    flipLeft = false,
    flipRight = false,
    forceShow = false,        -- Ancla a ActionButton1/12 si el arte de barra esta oculto
}

local LEGACY_SET_TO_LEFT = { escudo = "set1_left", furia = "set2_left", guerra = "set3_left", tauren = "set4_left", orco = "set5_left" }
local LEGACY_SET_TO_RIGHT = { escudo = "set1_right", furia = "set2_right", guerra = "set3_right", tauren = "set4_right", orco = "set5_right" }

local BASE_SIZE = 128

local hookedRegions = {}
local hookedMethods = {}
local isAdjustingBlizz = false

local customLeftFrame, customRightFrame
local customLeftTex, customRightTex

local function CopyDefaults(dst, src)
    if type(dst) ~= "table" then dst = {} end
    if dst.leftArt == nil and dst.leftSet and LEGACY_SET_TO_LEFT[dst.leftSet] then
        dst.leftArt = LEGACY_SET_TO_LEFT[dst.leftSet]
    end
    if dst.rightArt == nil and dst.rightSet and LEGACY_SET_TO_RIGHT[dst.rightSet] then
        dst.rightArt = LEGACY_SET_TO_RIGHT[dst.rightSet]
    end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

function ns:IsPerChar()
    return PeixeEndCapsCharDB and PeixeEndCapsCharDB.usePerChar == true
end

function ns:SetPerChar(enabled)
    PeixeEndCapsCharDB = PeixeEndCapsCharDB or {}
    if enabled then
        PeixeEndCapsCharDB.usePerChar = true
        if not PeixeEndCapsCharDB.profile then
            PeixeEndCapsCharDB.profile = CopyDefaults({}, PeixeEndCapsDB)
        else
            PeixeEndCapsCharDB.profile = CopyDefaults(PeixeEndCapsCharDB.profile, ns.DEFAULTS)
        end
    else
        PeixeEndCapsCharDB.usePerChar = false
    end
    self:Apply()
end

function ns:GetDB()
    if self:IsPerChar() then
        PeixeEndCapsCharDB.profile = CopyDefaults(PeixeEndCapsCharDB.profile, ns.DEFAULTS)
        return PeixeEndCapsCharDB.profile
    end
    PeixeEndCapsDB = CopyDefaults(PeixeEndCapsDB, ns.DEFAULTS)
    return PeixeEndCapsDB
end

function ns:ResetProfile()
    local db = self:GetDB()
    for k, v in pairs(ns.DEFAULTS) do
        db[k] = v
    end
    self:Apply()
end

function ns:ShouldFlipArtwork(art, slotSide, userFlip)
    local autoMirror = (art and art.naturalSide ~= slotSide) and true or false
    if userFlip then
        return not autoMirror
    end
    return autoMirror
end

function ns:DetectBlizzEndCaps()
    if MainActionBar and MainActionBar.EndCaps then
        local ec = MainActionBar.EndCaps
        if ec.LeftEndCap and ec.RightEndCap then
            return ec, ec.LeftEndCap, ec.RightEndCap, MainActionBar, "MainActionBar.EndCaps"
        end
    end
    if MainMenuBar and MainMenuBar.EndCaps then
        local ec = MainMenuBar.EndCaps
        if ec.LeftEndCap and ec.RightEndCap then
            return ec, ec.LeftEndCap, ec.RightEndCap, MainMenuBar, "MainMenuBar.EndCaps"
        end
    end
    if MainMenuBarArtFrame and MainMenuBarArtFrame.LeftEndCap and MainMenuBarArtFrame.RightEndCap then
        return MainMenuBarArtFrame, MainMenuBarArtFrame.LeftEndCap, MainMenuBarArtFrame.RightEndCap, MainMenuBar or MainMenuBarArtFrame, "MainMenuBarArtFrame"
    end
    if MainMenuBarLeftEndCap and MainMenuBarRightEndCap then
        local container = MainMenuBarLeftEndCap:GetParent() or MainMenuBar or UIParent
        return container, MainMenuBarLeftEndCap, MainMenuBarRightEndCap, MainMenuBar or container, "MainMenuBarLeftEndCap"
    end
    return nil, nil, nil, MainActionBar or MainMenuBar or UIParent, "NotFound"
end

local function EnforceBlizzAlpha(region)
    if isAdjustingBlizz or not region then return end
    local db = ns:GetDB()
    if db.mode ~= "default" then
        isAdjustingBlizz = true
        region:SetAlpha(0)
        isAdjustingBlizz = false
    end
end

local function HookBlizzRegion(region)
    if not region or hookedRegions[region] then return end
    hookedRegions[region] = true
    if region.SetAlpha then
        hooksecurefunc(region, "SetAlpha", function(self, alpha)
            if alpha and alpha > 0 then
                EnforceBlizzAlpha(self)
            end
        end)
    end
    if region.Show then
        hooksecurefunc(region, "Show", function(self)
            EnforceBlizzAlpha(self)
        end)
    end
    if region.SetAtlas then
        hooksecurefunc(region, "SetAtlas", function(self)
            EnforceBlizzAlpha(self)
        end)
    end
end

local function HookBarUpdates(bar)
    if not bar or hookedMethods[bar] then return end
    hookedMethods[bar] = true
    if bar.UpdateEndCaps then
        hooksecurefunc(bar, "UpdateEndCaps", function()
            ns:Apply()
        end)
    end
    if bar.UpdateGridLayout then
        hooksecurefunc(bar, "UpdateGridLayout", function()
            ns:Apply()
        end)
    end
end

local function EnsureCustomFrames(parentFrame)
    if not customLeftFrame then
        customLeftFrame = CreateFrame("Frame", "PeixeEndCapsLeftFrame", parentFrame)
        customLeftFrame:SetFrameLevel((parentFrame:GetFrameLevel() or 1) + 4)
        customLeftFrame:EnableMouse(false)

        customLeftTex = customLeftFrame:CreateTexture(nil, "OVERLAY")
        customLeftTex:SetAllPoints(customLeftFrame)
    end
    if not customRightFrame then
        customRightFrame = CreateFrame("Frame", "PeixeEndCapsRightFrame", parentFrame)
        customRightFrame:SetFrameLevel((parentFrame:GetFrameLevel() or 1) + 4)
        customRightFrame:EnableMouse(false)

        customRightTex = customRightFrame:CreateTexture(nil, "OVERLAY")
        customRightTex:SetAllPoints(customRightFrame)
    end
end

function ns:Apply()
    local db = self:GetDB()
    local container, blizzLeft, blizzRight, mainBar = self:DetectBlizzEndCaps()

    HookBarUpdates(mainBar)
    if container and container ~= mainBar then
        HookBarUpdates(container)
    end

    if blizzLeft then HookBlizzRegion(blizzLeft) end
    if blizzRight then HookBlizzRegion(blizzRight) end

    if db.mode == "default" then
        isAdjustingBlizz = true
        if blizzLeft then blizzLeft:SetAlpha(1) end
        if blizzRight then blizzRight:SetAlpha(1) end
        isAdjustingBlizz = false

        if customLeftFrame then customLeftFrame:Hide() end
        if customRightFrame then customRightFrame:Hide() end
        return
    end

    isAdjustingBlizz = true
    if blizzLeft then blizzLeft:SetAlpha(0) end
    if blizzRight then blizzRight:SetAlpha(0) end
    isAdjustingBlizz = false

    if db.mode == "hidden" then
        if customLeftFrame then customLeftFrame:Hide() end
        if customRightFrame then customRightFrame:Hide() end
        return
    end

    local useFallbackAnchors = db.forceShow or (not blizzLeft) or (not blizzRight) or (container and not container:IsShown())
    local targetParent = (useFallbackAnchors and mainBar) or container or mainBar or UIParent

    EnsureCustomFrames(targetParent)

    if customLeftFrame:GetParent() ~= targetParent then
        customLeftFrame:SetParent(targetParent)
    end
    if customRightFrame:GetParent() ~= targetParent then
        customRightFrame:SetParent(targetParent)
    end

    local level = (targetParent:GetFrameLevel() or 1) + 5
    customLeftFrame:SetFrameLevel(level)
    customRightFrame:SetFrameLevel(level)

    local size = BASE_SIZE * (db.scale or 1.0)
    customLeftFrame:SetSize(size, size)
    customRightFrame:SetSize(size, size)

    local ox = db.offsetX or 0
    local oy = db.offsetY or 0

    customLeftFrame:ClearAllPoints()
    customRightFrame:ClearAllPoints()

    if not useFallbackAnchors and blizzLeft and blizzRight then
        customLeftFrame:SetPoint("BOTTOMRIGHT", blizzLeft, "BOTTOMRIGHT", -ox, oy)
        customRightFrame:SetPoint("BOTTOMLEFT", blizzRight, "BOTTOMLEFT", ox, oy)
    elseif ActionButton1 and ActionButton12 then
        customLeftFrame:SetPoint("BOTTOMRIGHT", ActionButton1, "BOTTOMLEFT", -4 - ox, -6 + oy)
        customRightFrame:SetPoint("BOTTOMLEFT", ActionButton12, "BOTTOMRIGHT", 4 + ox, -6 + oy)
    else
        customLeftFrame:SetPoint("BOTTOMRIGHT", targetParent, "BOTTOMLEFT", -ox, oy)
        customRightFrame:SetPoint("BOTTOMLEFT", targetParent, "BOTTOMRIGHT", ox, oy)
    end

    local leftArt = ns.ARTWORK_BY_ID[db.leftArt] or ns.ARTWORKS[1]
    local rightArt = ns.ARTWORK_BY_ID[db.rightArt] or ns.ARTWORKS[2]

    customLeftTex:SetTexture(leftArt.texture)
    customRightTex:SetTexture(rightArt.texture)

    if self:ShouldFlipArtwork(leftArt, "left", db.flipLeft) then
        customLeftTex:SetTexCoord(1, 0, 0, 1)
    else
        customLeftTex:SetTexCoord(0, 1, 0, 1)
    end

    if self:ShouldFlipArtwork(rightArt, "right", db.flipRight) then
        customRightTex:SetTexCoord(1, 0, 0, 1)
    else
        customRightTex:SetTexCoord(0, 1, 0, 1)
    end

    local alpha = db.alpha or 1.0
    customLeftFrame:SetAlpha(alpha)
    customRightFrame:SetAlpha(alpha)

    customLeftFrame:Show()
    customRightFrame:Show()
end

function ns:SelectPreset(presetId)
    local db = self:GetDB()
    if presetId == "default" or presetId == "hidden" then
        db.mode = presetId
    elseif ns.PRESET_BY_ID[presetId] then
        local preset = ns.PRESET_BY_ID[presetId]
        db.mode = "custom"
        db.leftArt = preset.leftId
        db.rightArt = preset.rightId
    end
    self:Apply()
    if ns.RefreshOptionsUI then
        ns:RefreshOptionsUI()
    end
end

function ns:SelectArtwork(side, artId)
    local art = ns.ARTWORK_BY_ID[artId]
    if not art then return end
    local db = self:GetDB()
    db.mode = "custom"
    if side == "left" then
        db.leftArt = art.id
    elseif side == "right" then
        db.rightArt = art.id
    elseif side == "both" then
        db.leftArt = art.id
        db.rightArt = art.id
    end
    self:Apply()
    if ns.RefreshOptionsUI then
        ns:RefreshOptionsUI()
    end
end

function ns:Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cFFD4A857[PeixeEndCaps]|r " .. tostring(msg))
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
eventFrame:RegisterEvent("UPDATE_OVERRIDE_ACTIONBAR")
eventFrame:RegisterEvent("UPDATE_VEHICLE_ACTIONBAR")
eventFrame:RegisterEvent("UI_SCALE_CHANGED")

eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON_NAME then
            PeixeEndCapsDB = CopyDefaults(PeixeEndCapsDB, ns.DEFAULTS)
            PeixeEndCapsCharDB = PeixeEndCapsCharDB or {}
            if ns.InitOptions then
                ns:InitOptions()
            end
        end
    elseif event == "PLAYER_LOGIN" then
        if EditModeManagerFrame then
            if EditModeManagerFrame.ExitEditMode then
                hooksecurefunc(EditModeManagerFrame, "ExitEditMode", function()
                    ns:Apply()
                end)
            end
            if EditModeManagerFrame.UpdateLayoutInfo then
                hooksecurefunc(EditModeManagerFrame, "UpdateLayoutInfo", function()
                    ns:Apply()
                end)
            end
        end
        ns:Apply()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, function() ns:Apply() end)
        end
    else
        ns:Apply()
    end
end)

SLASH_PEIXEENDCAPS1 = "/peixe"
SLASH_PEIXEENDCAPS2 = "/pec"
SLASH_PEIXEENDCAPS3 = "/peixeendcaps"

SlashCmdList["PEIXEENDCAPS"] = function(rawMsg)
    local msg = strtrim(string.lower(rawMsg or ""))
    local cmd, arg = msg:match("^(%S+)%s*(.*)$")
    cmd = cmd or ""
    arg = strtrim(arg or "")

    if cmd == "" or cmd == "config" or cmd == "options" or cmd == "opciones" then
        if ns.ToggleOptionsWindow then
            ns:ToggleOptionsWindow()
        end
    elseif cmd == "1" or cmd == "escudo" then
        ns:SelectPreset("escudo")
        ns:Print("Diseno aplicado: Murlocs Guardianes de Escudo.")
    elseif cmd == "2" or cmd == "furia" or cmd == "berserker" then
        ns:SelectPreset("furia")
        ns:Print("Diseno aplicado: Murlocs Berserkers de Furia.")
    elseif cmd == "3" or cmd == "guerra" or cmd == "warlord" then
        ns:SelectPreset("guerra")
        ns:Print("Diseno aplicado: Murlocs Senores de la Guerra.")
    elseif cmd == "4" or cmd == "tauren" then
        ns:SelectPreset("tauren")
        ns:Print("Diseno aplicado: Guerreros Tauren.")
    elseif cmd == "5" or cmd == "orco" or cmd == "orc" then
        ns:SelectPreset("orco")
        ns:Print("Diseno aplicado: Guerreros Orco.")
    elseif cmd == "izq" or cmd == "left" or cmd == "der" or cmd == "right" or cmd == "ambos" or cmd == "both" then
        local idx = tonumber(arg)
        local art = idx and ns.ARTWORKS[idx] or ns.ARTWORK_BY_ID[arg]
        if art then
            local side = (cmd == "izq" or cmd == "left") and "left"
                or ((cmd == "der" or cmd == "right") and "right" or "both")
            ns:SelectArtwork(side, art.id)
            local sideTxt = side == "left" and "Izquierda" or (side == "right" and "Derecha" or "Ambos lados")
            ns:Print(sideTxt .. " -> " .. art.name)
        else
            ns:Print("Indica un numero del 1 al " .. #ns.ARTWORKS .. " (ej: /peixe izq 7, /peixe der 9, /peixe ambos 10).")
        end
    elseif cmd == "default" or cmd == "blizzard" or cmd == "off" then
        ns:SelectPreset("default")
        ns:Print("Restaurados los adornos por defecto de Blizzard.")
    elseif cmd == "hide" or cmd == "ocultar" or cmd == "hidden" then
        ns:SelectPreset("hidden")
        ns:Print("Adornos laterales ocultos.")
    elseif cmd == "reset" then
        ns:ResetProfile()
        if ns.RefreshOptionsUI then ns:RefreshOptionsUI() end
        ns:Print("Configuracion restablecida a los valores por defecto.")
    elseif cmd == "debug" then
        local container, blizzLeft, blizzRight, mainBar, source = ns:DetectBlizzEndCaps()
        ns:Print("Detector: " .. tostring(source)
            .. " | Container=" .. tostring(container and container:GetName() or "anon")
            .. " | MainBar=" .. tostring(mainBar and mainBar:GetName() or "anon")
            .. " | Shown=" .. tostring(container and container:IsShown() or false))
    else
        ns:Print("Comandos disponibles:")
        ns:Print("  /peixe  - Abre el panel de configuracion")
        ns:Print("  /peixe 1..5  (o escudo, furia, guerra, tauren, orco)  - Sets rapidos")
        ns:Print("  /peixe izq <1-" .. #ns.ARTWORKS .. "> | der <1-" .. #ns.ARTWORKS .. "> | ambos <1-" .. #ns.ARTWORKS .. ">  - Combinacion libre")
        ns:Print("  /peixe default  - Restaura los dragones originales")
        ns:Print("  /peixe ocultar  - Oculta los laterales")
        ns:Print("  /peixe reset  - Restablece escala y posicion")
    end
end
