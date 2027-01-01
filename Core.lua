local ADDON_NAME, ns = ...

-- Si falta algun archivo (instalacion a medias), se avisa en vez de dar errores.
if not (ns.L and ns.SETS and ns.PERSONAL_SETS and ns.Effects) then
    C_Timer.After(3, function()
        DEFAULT_CHAT_FRAME:AddMessage("|cFFD4A857[PeixeEndCaps]|r Faltan archivos: vuelve a instalar el addon. / Missing files: please reinstall the addon.")
    end)
    return
end

local L, T = ns.L, ns.T

ns.VERSION = "2.6.0"
ns.TEX_PATH = "Interface\\AddOns\\" .. ADDON_NAME .. "\\Textures\\"

--------------------------------------------------------------------------------
-- Registro: prepara lo que usan el panel y los comandos a partir de Sets.lua y Personal.lua
--   ns.ART            figura por id
--   ns.ART_BY_TAG     figura por numero de macro ("23", "p5")
--   ns.PRESET_BY_TAG  set por numero de macro ("12", "p3")
--   ns.TABS           pestanas del panel que tienen algo dentro
--------------------------------------------------------------------------------
ns.ART, ns.ART_BY_TAG, ns.PRESET_BY_TAG, ns.TABS = {}, {}, {}, {}

local function AddArt(def, side, preset, tag)
    local art = {
        id = def.file,
        tag = tag,
        name = T(def.name),
        texture = ns.TEX_PATH .. def.file .. ".tga",
        base = def.base and (ns.TEX_PATH .. def.base .. ".tga") or nil,
        naturalSide = side,
        mirror = def.mirror ~= false,
        fx = def.fx,
        preset = preset,
    }
    ns.ART[art.id] = art
    ns.ART_BY_TAG[tag] = art
    return art
end

local function AddSets(sets, prefix, groups, groupKey)
    for index, set in ipairs(sets) do
        local group = groups[set[groupKey]]
        local preset = {
            id = set.id,
            tag = prefix .. index,
            name = T(set.name),
            desc = T(set.desc),
            group = group,
            style = set.style and (ns.CATEGORY[set.style] and ns.CATEGORY[set.style].name or T(set.style)) or nil,
        }
        preset.left = AddArt(set.left, "left", preset, prefix .. (index * 2 - 1))
        preset.right = AddArt(set.right, "right", preset, prefix .. (index * 2))
        preset.animated = (preset.left.fx or preset.right.fx) and true or false
        ns.PRESET_BY_TAG[preset.tag] = preset
        table.insert(group.presets, preset)
    end
end

ns.CATEGORY = {}
for _, category in ipairs(ns.CATEGORIES) do
    ns.CATEGORY[category.id] = { id = category.id, name = T(category.name), desc = T(category.desc), presets = {} }
end
local characterById, characters = {}, {}
for _, character in ipairs(ns.CHARACTERS) do
    characterById[character.id] = { id = character.id, name = T(character.name), presets = {}, personal = true }
end

AddSets(ns.SETS, "", ns.CATEGORY, "category")
AddSets(ns.PERSONAL_SETS, "p", characterById, "character")

for _, category in ipairs(ns.CATEGORIES) do
    local group = ns.CATEGORY[category.id]
    if #group.presets > 0 then
        table.insert(ns.TABS, { id = group.id, name = group.name, desc = group.desc, count = #group.presets, groups = { group } })
    end
end
for _, character in ipairs(ns.CHARACTERS) do
    local group = characterById[character.id]
    if #group.presets > 0 then
        table.insert(characters, group)
    end
end
if #characters > 0 then
    table.insert(ns.TABS, { id = "personal", name = L.TAB_PERSONAL, desc = L.TAB_PERSONAL_DESC, count = #ns.PERSONAL_SETS, groups = characters, personal = true })
end
table.insert(ns.TABS, { id = "auto", name = L.TAB_AUTO, desc = L.TAB_AUTO_DESC, auto = true })

--------------------------------------------------------------------------------
-- Configuracion guardada
--   general      tamano y posicion de las figuras que no se han tocado
--   fits[lado]   ajuste propio de cada figura: { scale, x, y, flip }
--------------------------------------------------------------------------------
local FACTORY = { scale = 1.05, x = 0, y = -4 }
ns.LIMITS = {
    scale = { 0.40, 2.50 },
    x = { -150, 250 },
    y = { -150, 250 },
    alpha = { 0.10, 1.00 },
}

local function OtherSide(side)
    return side == "left" and "right" or "left"
end

local function Limit(key, value)
    local range = ns.LIMITS[key]
    value = math.max(range[1], math.min(range[2], value))
    if key == "scale" or key == "alpha" then
        return math.floor(value * 100 + 0.5) / 100
    end
    return math.floor(value + 0.5)
end

local function CopyTable(source)
    local copy = {}
    for k, v in pairs(source) do
        copy[k] = type(v) == "table" and CopyTable(v) or v
    end
    return copy
end

-- Completa un perfil y convierte los de la version 1.x, que tenia un solo ajuste para todo
local function PrepareProfile(p)
    if type(p) ~= "table" then p = {} end
    if type(p.general) ~= "table" then
        p.general = {
            scale = Limit("scale", tonumber(p.scale) or FACTORY.scale),
            x = Limit("x", tonumber(p.offsetX) or FACTORY.x),
            y = Limit("y", tonumber(p.offsetY) or FACTORY.y),
        }
    end
    if type(p.fits) ~= "table" then
        p.fits = { left = {}, right = {} }
        if p.flipLeft and p.leftArt then p.fits.left[p.leftArt] = { flip = true } end
        if p.flipRight and p.rightArt then p.fits.right[p.rightArt] = { flip = true } end
    end
    p.fits.left, p.fits.right = p.fits.left or {}, p.fits.right or {}
    p.scale, p.offsetX, p.offsetY, p.flipLeft, p.flipRight, p.forceShow = nil, nil, nil, nil, nil, nil

    if p.mode ~= "default" and p.mode ~= "hidden" then p.mode = "custom" end
    if not ns.ART[p.leftArt] then p.leftArt = "set1_left" end
    if not ns.ART[p.rightArt] then p.rightArt = "set1_right" end
    if type(p.alpha) ~= "number" then p.alpha = 1 end
    if p.animate == nil then p.animate = true end
    return p
end

local profile

local function LoadProfile()
    PeixeEndCapsDB = PrepareProfile(PeixeEndCapsDB)
    if type(PeixeEndCapsDB.minimap) ~= "table" then PeixeEndCapsDB.minimap = {} end
    if type(PeixeEndCapsCharDB) ~= "table" then PeixeEndCapsCharDB = {} end
    if PeixeEndCapsCharDB.usePerChar then
        if not PeixeEndCapsCharDB.profile then
            PeixeEndCapsCharDB.profile = CopyTable(PeixeEndCapsDB)
            PeixeEndCapsCharDB.profile.minimap = nil
        end
        PeixeEndCapsCharDB.profile = PrepareProfile(PeixeEndCapsCharDB.profile)
        profile = PeixeEndCapsCharDB.profile
    else
        profile = PeixeEndCapsDB
    end
end

function ns:GetDB()
    return profile
end

function ns:IsPerChar()
    return PeixeEndCapsCharDB.usePerChar == true
end

function ns:SetPerChar(enabled)
    PeixeEndCapsCharDB.usePerChar = enabled and true or false
    LoadProfile()
    self:Refresh()
end

function ns:ResetProfile()
    local minimap = profile.minimap
    wipe(profile)
    profile.minimap = minimap
    PrepareProfile(profile)
    self:Refresh()
end

-- Resuelve lo que debe verse ahora mismo en la barra (regla automatica o seleccion base)
function ns:GetEffective()
    if not profile then
        return "custom", ns.ART["set1_left"], ns.ART["set1_right"], nil
    end
    if ns.Auto and not ns.autoManualPreview then
        local rule, def = ns.Auto:Resolve()
        if rule then
            local left = ns.ART[rule.left] or ns.ART[profile.leftArt]
            local right = ns.ART[rule.right] or ns.ART[profile.rightArt]
            return rule.mode, left, right, def
        end
    end
    return profile.mode, ns.ART[profile.leftArt], ns.ART[profile.rightArt], nil
end

function ns:GetArt(side)
    local _, left, right = self:GetEffective()
    return side == "left" and left or right
end

local function RawFit(side, artId)
    return profile.fits[side][artId] or profile.fits[OtherSide(side)][artId]
end

-- Ajuste de una figura en un lado: tamano, separacion, altura y si va volteada
function ns:GetFit(side, artId)
    local raw, general = RawFit(side, artId or self:GetArt(side).id), profile.general
    if raw then
        return raw.scale or general.scale, raw.x or general.x, raw.y or general.y, raw.flip == true
    end
    return general.scale, general.x, general.y, false
end

local function EditFit(side)
    local artId = ns:GetArt(side).id
    local scale, x, y, flip = ns:GetFit(side, artId)
    local fit = { scale = scale, x = x, y = y, flip = flip or nil }
    profile.fits[side][artId] = fit
    return fit
end

local FIT_INDEX = { scale = 1, x = 2, y = 3 }

-- Cambia un valor. target = "left", "right" o "both"; con "both" las dos figuras cambian lo mismo,
-- tomando como referencia la de baseSide.
function ns:SetFit(target, key, value, baseSide)
    if target ~= "both" then
        EditFit(target)[key] = Limit(key, value)
    else
        -- se leen los dos antes de tocar nada: si es la misma figura en los dos lados, comparten ajuste
        local left = select(FIT_INDEX[key], self:GetFit("left"))
        local right = select(FIT_INDEX[key], self:GetFit("right"))
        local delta = value - (baseSide == "right" and right or left)
        local leftFit, rightFit = EditFit("left"), EditFit("right")
        leftFit[key], rightFit[key] = Limit(key, left + delta), Limit(key, right + delta)
    end
    self:Refresh()
end

function ns:SetFlip(side, flip)
    EditFit(side).flip = flip or nil
    self:Refresh()
end

function ns:ResetFit(target)
    for _, side in ipairs({ "left", "right" }) do
        if target == "both" or target == side then
            local fit = EditFit(side)
            fit.scale, fit.x, fit.y = FACTORY.scale, FACTORY.x, FACTORY.y
        end
    end
    self:Refresh()
end

function ns:UseFitForAll(side)
    local scale, x, y = self:GetFit(side)
    profile.general = { scale = scale, x = x, y = y }
    for _, fits in pairs(profile.fits) do
        for artId, fit in pairs(fits) do
            fits[artId] = fit.flip and { flip = true } or nil
        end
    end
    self:Refresh()
end

--------------------------------------------------------------------------------
-- Adornos de Blizzard
--------------------------------------------------------------------------------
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

-- Nunca se llama a :Hide() sobre marcos de Blizzard: solo se les pone opacidad 0
local hookedRegions, hookedBars = {}, {}
local isAdjustingBlizz = false

local function SetBlizzAlpha(region, alpha)
    if not region then return end
    isAdjustingBlizz = true
    region:SetAlpha(alpha)
    isAdjustingBlizz = false
end

local function EnforceBlizzAlpha(region)
    if not isAdjustingBlizz and (ns:GetEffective()) ~= "default" then
        SetBlizzAlpha(region, 0)
    end
end

local function HookBlizzRegion(region)
    if not region or hookedRegions[region] then return end
    hookedRegions[region] = true
    for _, method in ipairs({ "SetAlpha", "Show", "SetAtlas" }) do
        if region[method] then
            hooksecurefunc(region, method, EnforceBlizzAlpha)
        end
    end
end

local function HookBar(bar)
    if not bar or hookedBars[bar] then return end
    hookedBars[bar] = true
    for _, method in ipairs({ "UpdateEndCaps", "UpdateGridLayout" }) do
        if bar[method] then
            hooksecurefunc(bar, method, function() ns:Apply() end)
        end
    end
end

--------------------------------------------------------------------------------
-- Figuras propias
--------------------------------------------------------------------------------
local BASE_SIZE = 128
ns.Figures = {}   -- ns.Figures.left y ns.Figures.right, cuando existen

function ns:ShouldFlip(art, side, userFlip)
    local autoMirror = art.mirror and art.naturalSide ~= side
    if userFlip then
        return not autoMirror
    end
    return autoMirror
end

local function GetFigure(side, parent)
    local figure = ns.Figures[side]
    if not figure then
        figure = CreateFrame("Frame", side == "left" and "PeixeEndCapsLeftFrame" or "PeixeEndCapsRightFrame", parent)
        figure:EnableMouse(false)
        figure.tex = figure:CreateTexture(nil, "OVERLAY")
        figure.tex:SetAllPoints(figure)
        figure.side = side
        ns.Figures[side] = figure
    elseif figure:GetParent() ~= parent then
        figure:SetParent(parent)
    end
    figure:SetFrameLevel((parent:GetFrameLevel() or 1) + 5)
    return figure
end

function ns:Apply()
    if not profile then return end
    local container, blizzLeft, blizzRight, mainBar = self:DetectBlizzEndCaps()

    HookBar(mainBar)
    if container ~= mainBar then HookBar(container) end
    HookBlizzRegion(blizzLeft)
    HookBlizzRegion(blizzRight)

    local mode, leftArt, rightArt = self:GetEffective()
    local blizzAlpha = mode == "default" and 1 or 0
    SetBlizzAlpha(blizzLeft, blizzAlpha)
    SetBlizzAlpha(blizzRight, blizzAlpha)

    if mode ~= "custom" then
        for _, figure in pairs(ns.Figures) do figure:Hide() end
        return
    end

    -- Si el arte de la barra esta oculto en Modo Edicion, las figuras se anclan a los botones
    local onEndCaps = blizzLeft and blizzRight and container:IsShown()
    local parent = onEndCaps and container or mainBar

    for _, side in ipairs({ "left", "right" }) do
        local figure = GetFigure(side, parent)
        local art = side == "left" and leftArt or rightArt
        local scale, x, y, flip = self:GetFit(side, art.id)
        local size = BASE_SIZE * scale
        local inner = side == "left" and "BOTTOMRIGHT" or "BOTTOMLEFT"
        local outward = side == "left" and -1 or 1

        figure:SetSize(size, size)
        figure:ClearAllPoints()
        if onEndCaps then
            figure:SetPoint(inner, side == "left" and blizzLeft or blizzRight, inner, outward * x, y)
        elseif ActionButton1 and ActionButton12 then
            local button = side == "left" and ActionButton1 or ActionButton12
            figure:SetPoint(inner, button, side == "left" and "BOTTOMLEFT" or "BOTTOMRIGHT", outward * (x + 4), y - 6)
        else
            figure:SetPoint(inner, parent, side == "left" and "BOTTOMLEFT" or "BOTTOMRIGHT", outward * x, y)
        end

        ns.Effects:Show(figure, figure.tex, art, self:ShouldFlip(art, side, flip), size, profile.animate)
        figure:SetAlpha(profile.alpha)
        figure:Show()
    end
end

-- Aplica los cambios a la barra y al panel, si esta abierto
function ns:Refresh()
    self:Apply()
    if self.RefreshPanel then self:RefreshPanel() end
end

function ns:SetMode(mode)
    profile.mode = mode
    if self.IsPanelOpen and self:IsPanelOpen() then self.autoManualPreview = true end
    self:Refresh()
end

function ns:SetAlphaValue(value)
    profile.alpha = Limit("alpha", value)
    self:Refresh()
end

function ns:SetAnimate(enabled)
    profile.animate = enabled and true or false
    self:Refresh()
end

function ns:SelectPreset(preset)
    profile.mode = "custom"
    profile.leftArt, profile.rightArt = preset.left.id, preset.right.id
    if self.IsPanelOpen and self:IsPanelOpen() then self.autoManualPreview = true end
    self:Refresh()
end

function ns:SelectArt(side, art)
    profile.mode = "custom"
    if side ~= "right" then profile.leftArt = art.id end
    if side ~= "left" then profile.rightArt = art.id end
    if self.IsPanelOpen and self:IsPanelOpen() then self.autoManualPreview = true end
    self:Refresh()
end

function ns:Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cFFD4A857[PeixeEndCaps]|r " .. tostring(message))
end

--------------------------------------------------------------------------------
-- Eventos
--------------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
events:RegisterEvent("UPDATE_OVERRIDE_ACTIONBAR")
events:RegisterEvent("UPDATE_VEHICLE_ACTIONBAR")
events:RegisterEvent("UI_SCALE_CHANGED")

events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON_NAME then return end
        self:UnregisterEvent("ADDON_LOADED")
        LoadProfile()
        if ns.InitOptions then ns:InitOptions() end
    elseif event == "PLAYER_LOGIN" then
        if EditModeManagerFrame then
            for _, method in ipairs({ "ExitEditMode", "UpdateLayoutInfo" }) do
                if EditModeManagerFrame[method] then
                    hooksecurefunc(EditModeManagerFrame, method, function() ns:Apply() end)
                end
            end
        end
        if ns.InitMinimap then ns:InitMinimap() end
        ns:Apply()
        C_Timer.After(0.5, function() ns:Apply() end)
    else
        ns:Apply()
    end
end)

--------------------------------------------------------------------------------
-- Comandos: el panel lo hace todo; estos son atajos y lo que hace falta para macros.
-- Los disenos no llevan comando con nombre, a proposito.
--------------------------------------------------------------------------------
SLASH_PEIXEENDCAPS1 = "/peixe"
SLASH_PEIXEENDCAPS2 = "/pec"
SLASH_PEIXEENDCAPS3 = "/peixeendcaps"

local SIDES = { izq = "left", izquierda = "left", left = "left", der = "right", derecha = "right", right = "right", ambos = "both", both = "both" }
local SIDE_TEXT = { left = "CHAT_LEFT", right = "CHAT_RIGHT", both = "CHAT_BOTH" }

local COMMANDS = {}
local function Command(words, run)
    for word in words:gmatch("%S+") do COMMANDS[word] = run end
end

Command("panel config options opciones", function() ns:TogglePanel() end)
Command("mover move", function() ns:StartMoving() end)
Command("default blizzard off", function() ns:SetMode("default") ns:Print(L.CHAT_DEFAULT) end)
Command("ocultar hide hidden", function() ns:SetMode("hidden") ns:Print(L.CHAT_HIDDEN) end)
Command("reset", function() ns:ResetProfile() ns:Print(L.CHAT_RESET) end)
Command("movimiento motion animar anim", function()
    ns:SetAnimate(not profile.animate)
    ns:Print(profile.animate and L.CHAT_MOTION_ON or L.CHAT_MOTION_OFF)
end)
Command("minimapa minimap", function()
    ns:SetMinimapShown(PeixeEndCapsDB.minimap.hide == true)
    ns:Print(PeixeEndCapsDB.minimap.hide and L.MINIMAP_OFF or L.MINIMAP_ON)
end)
Command("auto automatico automatic", function()
    if not ns.Auto then return end
    ns.Auto:SetEnabled(not ns.Auto:IsEnabled())
    ns:Print(ns.Auto:IsEnabled() and L.CHAT_AUTO_ON or L.CHAT_AUTO_OFF)
end)
Command("debug", function()
    local container, _, _, mainBar, source = ns:DetectBlizzEndCaps()
    local mode, leftArt, rightArt, activeDef = ns:GetEffective()
    ns:Print("v" .. ns.VERSION .. " | " .. source
        .. " | bar=" .. tostring(mainBar and mainBar:GetName())
        .. " | shown=" .. tostring(container and container:IsShown() or false)
        .. " | mode=" .. mode .. " | " .. leftArt.id .. " + " .. rightArt.id
        .. (activeDef and (" | auto=" .. activeDef.key) or ""))
end)

SlashCmdList["PEIXEENDCAPS"] = function(message)
    local word, rest = strtrim(string.lower(message or "")):match("^(%S*)%s*(.-)$")
    if word == "" then
        ns:TogglePanel()
    elseif SIDES[word] then
        local art = ns.ART_BY_TAG[rest]
        if art then
            ns:SelectArt(SIDES[word], art)
            ns:Print(L[SIDE_TEXT[SIDES[word]]]:format(art.name))
        else
            ns:Print(L.CHAT_BAD_NUMBER)
        end
    elseif ns.PRESET_BY_TAG[word] then
        ns:SelectPreset(ns.PRESET_BY_TAG[word])
        ns:Print(L.CHAT_APPLIED:format(ns.PRESET_BY_TAG[word].name))
    elseif word:match("^p?%d+$") then
        ns:Print(L.CHAT_BAD_NUMBER)
    elseif COMMANDS[word] then
        COMMANDS[word]()
    else
        for i = 1, 4 do ns:Print(L["HELP_" .. i]) end
    end
end
