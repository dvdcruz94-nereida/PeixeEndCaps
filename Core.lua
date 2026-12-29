local ADDON_NAME, ns = ...

-- El juego solo descubre archivos nuevos al arrancar. Si el addon se actualiza con el juego abierto,
-- tras un /reload faltan Sets.lua y Effects.lua: se avisa en vez de dar errores.
if not ns.SETS or not ns.Effects then
    C_Timer.After(3, function()
        DEFAULT_CHAT_FRAME:AddMessage("|cFFD4A857[PeixeEndCaps]|r Actualizado. Cierra el juego y vuelve a abrirlo para terminar.")
    end)
    return
end

local TEX_PATH = "Interface\\AddOns\\" .. ADDON_NAME .. "\\Textures\\"

ns.ADDON_NAME = ADDON_NAME
ns.VERSION = "1.5.0"
ns.TEX_PATH = TEX_PATH

-- Los disenos se definen en Sets.lua. Aqui solo se preparan las listas que usan el panel y los comandos:
--   ns.ARTWORKS  todas las ilustraciones, en orden (izquierda y derecha de cada set)
--   ns.PRESETS   los sets de seleccion rapida, en orden
ns.ARTWORKS, ns.ARTWORK_BY_ID = {}, {}
ns.PRESETS, ns.PRESET_BY_ID = {}, {}
ns.CATEGORY_BY_ID = {}

local SLASH_ALIASES = {}

for _, category in ipairs(ns.CATEGORIES) do
    category.presets = {}
    ns.CATEGORY_BY_ID[category.id] = category
end

local function AddArtwork(def, side, preset)
    local art = {
        id = def.file,
        index = #ns.ARTWORKS + 1,
        shortName = def.short,
        name = def.name,
        texture = TEX_PATH .. def.file .. ".tga",
        base = def.base and (TEX_PATH .. def.base .. ".tga") or nil,
        naturalSide = side,
        mirror = def.mirror ~= false,
        fx = def.fx,
        preset = preset,
    }
    ns.ARTWORKS[art.index] = art
    ns.ARTWORK_BY_ID[art.id] = art
    return art
end

for index, set in ipairs(ns.SETS) do
    local preset = {
        id = set.id,
        index = index,
        name = set.name,
        desc = set.desc,
        category = ns.CATEGORY_BY_ID[set.category] or ns.CATEGORIES[1],
    }
    preset.leftArt = AddArtwork(set.left, "left", preset)
    preset.rightArt = AddArtwork(set.right, "right", preset)
    preset.leftId, preset.rightId = preset.leftArt.id, preset.rightArt.id

    ns.PRESETS[index] = preset
    ns.PRESET_BY_ID[preset.id] = preset
    table.insert(preset.category.presets, preset)

    SLASH_ALIASES[set.id] = set.id
    for _, alias in ipairs(set.aliases or {}) do
        SLASH_ALIASES[alias] = set.id
    end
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
    animate = true,           -- Movimiento suave en los disenos que lo tienen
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
    local autoMirror = (art and art.mirror and art.naturalSide ~= slotSide) and true or false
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

    ns.Effects:Show(customLeftFrame, customLeftTex, leftArt, self:ShouldFlipArtwork(leftArt, "left", db.flipLeft), size, db.animate)
    ns.Effects:Show(customRightFrame, customRightTex, rightArt, self:ShouldFlipArtwork(rightArt, "right", db.flipRight), size, db.animate)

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

    local numCmd = tonumber(cmd)
    if cmd == "" or cmd == "config" or cmd == "options" or cmd == "opciones" then
        if ns.ToggleOptionsWindow then
            ns:ToggleOptionsWindow()
        end
    elseif numCmd and ns.PRESETS[numCmd] then
        local preset = ns.PRESETS[numCmd]
        ns:SelectPreset(preset.id)
        ns:Print("Diseño aplicado: " .. preset.name .. ".")
    elseif SLASH_ALIASES[cmd] and ns.PRESET_BY_ID[SLASH_ALIASES[cmd]] then
        local preset = ns.PRESET_BY_ID[SLASH_ALIASES[cmd]]
        ns:SelectPreset(preset.id)
        ns:Print("Diseño aplicado: " .. preset.name .. ".")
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
            ns:Print("Indica un número del 1 al " .. #ns.ARTWORKS .. " (ej: /peixe izq 17, /peixe der 14, /peixe ambos 15).")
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
        ns:Print("Configuración restablecida a los valores por defecto.")
    elseif cmd == "movimiento" or cmd == "animar" or cmd == "anim" then
        local db = ns:GetDB()
        db.animate = not db.animate
        ns:Apply()
        if ns.RefreshOptionsUI then ns:RefreshOptionsUI() end
        ns:Print(db.animate and "Movimiento suave activado." or "Movimiento suave desactivado.")
    elseif cmd == "debug" then
        local container, blizzLeft, blizzRight, mainBar, source = ns:DetectBlizzEndCaps()
        ns:Print("Detector: " .. tostring(source)
            .. " | Container=" .. tostring(container and container:GetName() or "anon")
            .. " | MainBar=" .. tostring(mainBar and mainBar:GetName() or "anon")
            .. " | Shown=" .. tostring(container and container:IsShown() or false))
    else
        ns:Print("Comandos disponibles:")
        ns:Print("  /peixe  - Abre el panel de configuración")
        ns:Print("  /peixe 1.." .. #ns.PRESETS .. " (o por nombre: troll, horda, luz, loas, pixel, neon, plastilina, vidriera...)")
        ns:Print("  /peixe izq <1-" .. #ns.ARTWORKS .. "> | der <1-" .. #ns.ARTWORKS .. "> | ambos <1-" .. #ns.ARTWORKS .. ">")
        ns:Print("  /peixe default | ocultar | reset | movimiento")
    end
end
