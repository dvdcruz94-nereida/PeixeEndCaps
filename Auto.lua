local ADDON_NAME, ns = ...
if not ns.TABS then return end

--[[--------------------------------------------------------------------------
    CAMBIO AUTOMATICO POR SITUACION (por personaje)

    Cambia los adornos automaticamente segun el estado del personaje:
      1. Muerto / Fantasma
      2. En montura
      3. Actitud / Forma / Aura / Sigilo / Lobo fantasmal (detectado segun clase)
      4. En combate
      5. En ciudad (descansando)
      6. En banda (Raid) / Mazmorra / PvP
      7. Especializacion activa (Spec 1 / Spec 2 / ...)

    Siempre se guarda en PeixeEndCapsCharDB.auto (cada personaje tiene sus
    actitudes, formas y especializaciones). Todo es seguro en combate (cero taint).
----------------------------------------------------------------------------]]

local L = ns.L
local Auto = {}
ns.Auto = Auto

local GHOST_WOLF_SPELL_ID = 2645

local state = {
    inCombat = false,
    activeKey = nil,
    lastSig = nil,
}

local function GetStore()
    if type(PeixeEndCapsCharDB) ~= "table" then PeixeEndCapsCharDB = {} end
    if type(PeixeEndCapsCharDB.auto) ~= "table" then
        PeixeEndCapsCharDB.auto = { enabled = false, rules = {} }
    end
    if type(PeixeEndCapsCharDB.auto.rules) ~= "table" then
        PeixeEndCapsCharDB.auto.rules = {}
    end
    return PeixeEndCapsCharDB.auto
end

local function SpellName(spellID)
    if not spellID then return nil end
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(spellID)
    end
    if GetSpellInfo then
        return (GetSpellInfo(spellID))
    end
    return nil
end

local function SpellIcon(spellID)
    if not spellID then return nil end
    if C_Spell and C_Spell.GetSpellTexture then
        return C_Spell.GetSpellTexture(spellID)
    end
    if GetSpellInfo then
        return select(3, GetSpellInfo(spellID))
    end
    return nil
end

local function HasPlayerBuffBySpellID(targetID)
    if not targetID then return false end
    if C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
        return C_UnitAuras.GetPlayerAuraBySpellID(targetID) ~= nil
    end
    if AuraUtil and AuraUtil.FindAuraBySpellID then
        return AuraUtil.FindAuraBySpellID(targetID, "player", "HELPFUL") ~= nil
    end
    if UnitBuff then
        for i = 1, 40 do
            local name, _, _, _, _, _, _, _, _, spellID = UnitBuff("player", i)
            if not name then break end
            if spellID == targetID then return true end
        end
    end
    return false
end

local function PlayerClass()
    return UnitClass and select(2, UnitClass("player")) or ""
end

-- Especializacion activa (soporta Dual Spec clasico/Forever y sistema moderno)
local function GetActiveSpecIndex()
    if GetActiveTalentGroup then
        local group = GetActiveTalentGroup()
        if group and group > 0 then return group end
    end
    if C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup then
        local group = C_SpecializationInfo.GetActiveSpecGroup()
        if group and group > 0 then return group end
    end
    if GetActiveSpecGroup then
        local group = GetActiveSpecGroup()
        if group and group > 0 then return group end
    end
    if GetSpecialization then
        local spec = GetSpecialization()
        if spec and spec > 0 then return spec end
    end
    return 1
end

-- Devuelve lista ordenada por prioridad de todas las reglas aplicables a este personaje
-- Cada entrada: { key, label, icon, group, isActive() }
function Auto:GetDefinitions()
    local defs = {}
    local classToken = PlayerClass()

    local function Add(key, label, icon, group, check)
        defs[#defs + 1] = { key = key, label = label, icon = icon, group = group, isActive = check }
    end

    -- 1. Muerto / Fantasma
    Add("dead", L.AUTO_RULE_DEAD, "Interface\\Icons\\INV_Misc_Bone_Skull_01", "state", function()
        return UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") and true or false
    end)

    -- 2. En montura
    Add("mounted", L.AUTO_RULE_MOUNTED, "Interface\\Icons\\Ability_Mount_RidingHorse", "state", function()
        return IsMounted and IsMounted() and true or false
    end)

    -- 3. Formas / Actitudes / Auras / Sigilo de clase (dinamico desde la barra de formas)
    local numForms = GetNumShapeshiftForms and GetNumShapeshiftForms() or 0
    local hasStealthForm, hasGhostWolfForm = false, false
    for i = 1, numForms do
        local icon, _, _, spellID = GetShapeshiftFormInfo(i)
        local name = SpellName(spellID) or L.AUTO_RULE_FORM:format(i)
        local key = "form_" .. tostring(spellID or i)
        if spellID == 1784 or spellID == 1785 or spellID == 1786 or spellID == 1787 then
            hasStealthForm = true
        end
        if spellID == GHOST_WOLF_SPELL_ID then
            hasGhostWolfForm = true
        end
        local formIndex, formSpell = i, spellID
        Add(key, name, icon or "Interface\\Icons\\INV_Misc_QuestionMark", "class", function()
            local active = GetShapeshiftForm and GetShapeshiftForm() or 0
            if active == 0 then return false end
            if formSpell then
                local _, _, _, activeSpell = GetShapeshiftFormInfo(active)
                if activeSpell then return activeSpell == formSpell end
            end
            return active == formIndex
        end)
    end

    -- Respaldo para Sigilo de picaro si no aparece en barra de formas
    if classToken == "ROGUE" and not hasStealthForm then
        Add("stealth", SpellName(1784) or L.AUTO_RULE_STEALTH, SpellIcon(1784) or "Interface\\Icons\\Ability_Stealth", "class", function()
            return IsStealthed and IsStealthed() and true or false
        end)
    end

    -- Respaldo para Lobo fantasmal de chaman (buff en Classic/Forever)
    if classToken == "SHAMAN" and not hasGhostWolfForm then
        Add("ghostwolf", SpellName(GHOST_WOLF_SPELL_ID) or L.AUTO_RULE_GHOSTWOLF, SpellIcon(GHOST_WOLF_SPELL_ID) or "Interface\\Icons\\Spell_Nature_SpiritWolf", "class", function()
            return HasPlayerBuffBySpellID(GHOST_WOLF_SPELL_ID)
        end)
    end

    -- 4. En combate
    Add("combat", L.AUTO_RULE_COMBAT, "Interface\\Icons\\Ability_DualWield", "state", function()
        return state.inCombat or (UnitAffectingCombat and UnitAffectingCombat("player") and true or false)
    end)

    -- 5. En ciudad (zona de descanso)
    Add("resting", L.AUTO_RULE_RESTING, "Interface\\Icons\\INV_Drink_05", "zone", function()
        return IsResting and IsResting() and true or false
    end)

    -- 6. Tipo de estancia: Banda, Mazmorra, PvP
    Add("raid", L.AUTO_RULE_RAID, "Interface\\Icons\\INV_Helmet_06", "zone", function()
        local _, instanceType = IsInInstance()
        return instanceType == "raid"
    end)
    Add("party", L.AUTO_RULE_DUNGEON, "Interface\\Icons\\INV_Misc_Key_03", "zone", function()
        local _, instanceType = IsInInstance()
        return instanceType == "party"
    end)
    Add("pvp", L.AUTO_RULE_PVP, "Interface\\Icons\\INV_BannerPVP_01", "zone", function()
        local _, instanceType = IsInInstance()
        return instanceType == "pvp" or instanceType == "arena"
    end)

    -- 7. Especializacion activa (Dual Spec o especializaciones modernas)
    local useModernSpecs = (not GetActiveTalentGroup) and GetNumSpecializations and GetSpecializationInfo
    if useModernSpecs then
        local count = GetNumSpecializations() or 0
        for i = 1, count do
            local _, name, _, icon = GetSpecializationInfo(i)
            local specIndex = i
            Add("spec_" .. i, name or L.AUTO_RULE_SPEC:format(i), icon or "Interface\\Icons\\Ability_Marksmanship", "spec", function()
                return GetActiveSpecIndex() == specIndex
            end)
        end
    else
        local count = math.max(2, (GetNumTalentGroups and GetNumTalentGroups()) or 2)
        for i = 1, count do
            local specIndex = i
            Add("spec_" .. i, L.AUTO_RULE_SPEC:format(i), i == 1 and "Interface\\Icons\\Ability_Warrior_OffensiveStance" or "Interface\\Icons\\Ability_Warrior_DefensiveStance", "spec", function()
                return GetActiveSpecIndex() == specIndex
            end)
        end
    end

    return defs
end

function Auto:IsEnabled()
    return GetStore().enabled == true
end

function Auto:SetEnabled(enabled)
    GetStore().enabled = enabled and true or false
    state.lastSig = nil
    ns.autoManualPreview = nil
    ns:Refresh()
end

function Auto:GetRule(key)
    local rule = GetStore().rules[key]
    if type(rule) ~= "table" then return nil end
    if rule.mode == "custom" and (not ns.ART[rule.left] or not ns.ART[rule.right]) then
        return nil
    end
    return rule
end

function Auto:CountConfigured()
    local n, rules = 0, GetStore().rules
    for key in pairs(rules) do
        if self:GetRule(key) then n = n + 1 end
    end
    return n
end

-- Guarda la seleccion manual actual (profile) en la regla indicada
function Auto:SaveCurrentToRule(key)
    local db = ns:GetDB()
    GetStore().rules[key] = {
        mode = db.mode,
        left = db.leftArt,
        right = db.rightArt,
    }
    state.lastSig = nil
    ns.autoManualPreview = nil
    ns:Refresh()
end

function Auto:ClearRule(key)
    GetStore().rules[key] = nil
    state.lastSig = nil
    ns:Refresh()
end

function Auto:ClearAllRules()
    wipe(GetStore().rules)
    state.lastSig = nil
    ns:Refresh()
end

-- Devuelve la regla ganadora ahora mismo (si el modo automatico esta encendido): rule, def
function Auto:Resolve()
    if not self:IsEnabled() then
        state.activeKey = nil
        return nil, nil
    end
    local defs = self:GetDefinitions()
    for _, def in ipairs(defs) do
        local rule = self:GetRule(def.key)
        if rule and def.isActive() then
            state.activeKey = def.key
            return rule, def
        end
    end
    state.activeKey = nil
    return nil, nil
end

function Auto:GetActiveRuleKey()
    return state.activeKey
end

function Auto:Evaluate(force)
    if not ns:GetDB() then return end
    local rule, def = self:Resolve()
    local sig = rule and (def.key .. ":" .. rule.mode .. ":" .. tostring(rule.left) .. ":" .. tostring(rule.right)) or "none"
    if force or sig ~= state.lastSig then
        state.lastSig = sig
        ns:Refresh()
    end
end

--------------------------------------------------------------------------------
-- Eventos (todos ligeros y seguros en combate)
--------------------------------------------------------------------------------
local watcher = CreateFrame("Frame")

local function SafeRegister(eventName)
    pcall(watcher.RegisterEvent, watcher, eventName)
end

local AUTO_EVENTS = {
    "PLAYER_LOGIN",
    "PLAYER_ENTERING_WORLD",
    "UPDATE_SHAPESHIFT_FORM",
    "UPDATE_SHAPESHIFT_FORMS",
    "PLAYER_MOUNT_DISPLAY_CHANGED",
    "PLAYER_REGEN_DISABLED",
    "PLAYER_REGEN_ENABLED",
    "PLAYER_UPDATE_RESTING",
    "PLAYER_DEAD",
    "PLAYER_ALIVE",
    "PLAYER_UNGHOST",
    "ZONE_CHANGED_NEW_AREA",
    "ACTIVE_TALENT_GROUP_CHANGED",
    "PLAYER_SPECIALIZATION_CHANGED",
    "SPELLS_CHANGED",
    "UPDATE_STEALTH",
}

for _, ev in ipairs(AUTO_EVENTS) do
    SafeRegister(ev)
end
pcall(watcher.RegisterUnitEvent, watcher, "UNIT_AURA", "player")

watcher:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        state.inCombat = true
        ns.autoManualPreview = nil
    elseif event == "PLAYER_REGEN_ENABLED" then
        state.inCombat = false
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        state.inCombat = UnitAffectingCombat and UnitAffectingCombat("player") and true or false
    end

    if event == "UPDATE_SHAPESHIFT_FORMS" or event == "SPELLS_CHANGED" then
        -- Si cambian las formas/talentos aprendidos, refrescar tambien la pestana Automatico si esta abierta
        Auto:Evaluate(true)
        return
    end
    Auto:Evaluate(false)
end)
