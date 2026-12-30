local ADDON_NAME, ns = ...

--[[--------------------------------------------------------------------------
    MOVIMIENTO SUAVE DE LOS ADORNOS

    Cada diseno puede llevar una lista "fx" en Sets.lua. Tipos de efecto:
      glow     una capa de luz que late            file, min, max, period, [phase]
      flicker  una capa que se enciende y se apaga file, on, off, period, cuts = { { inicio, duracion }, ... }
      float    una pieza suelta que flota          file, [box], [dx], [dy], period, [phase], [min], [max]
      drop     una gota que se forma y cae         file, [box] o [x, y, size], fall, period
      motes    motas o burbujas que suben          [file], x, y, w, rise, n, size, period, color
               (con rise negativo caen: nieve, hojas)
      spin     una pieza cuadrada que gira         file, box, period, [back] (al reves)
               o que se balancea                   con "arc" (grados a cada lado)
               eje: el centro, o pivot = { x, y }  [dy, beat, beatPhase]: ademas sube y baja

    Posiciones y tamanos en % de la imagen, desde arriba a la izquierda. "step" mueve la
    pieza a saltos de un pixel dibujado (para el pixel art): true son 3, o el numero que sea. "blend" vale "ADD" (luz) o "BLEND".

    Todo son texturas propias sobre el marco del addon: nunca se toca un marco de Blizzard.
----------------------------------------------------------------------------]]

local FX = {}
ns.Effects = FX

local TICK = 1 / 30          -- como mucho 30 actualizaciones por segundo
local PIXEL = 3 / 512        -- un pixel dibujado del pixel art, en proporcion de la imagen
local FULL = { 0, 0, 100, 100 }
local WHITE = { 1, 1, 1 }
local SOLID = { float = true, drop = true, spin = true }   -- piezas del dibujo; lo demas es luz

local cos, sin, pi, floor = math.cos, math.sin, math.pi, math.floor

local function Wave(t, period, phase)
    return 0.5 - 0.5 * cos(2 * pi * (t / period + (phase or 0)))
end

local function Snap(v, step)
    local unit = step == true and PIXEL or step / 512
    return floor(v / unit + 0.5) * unit
end

-- Coloca la pieza con su centro en (x, y), en proporcion de la imagen y ya espejada si hace falta
local function Place(slot, run, x, y)
    if slot.flip then x = 1 - x end
    run.tex:SetPoint("CENTER", slot.frame, "TOPLEFT", x * slot.size, -y * slot.size)
end

local RUN = {}

function RUN.glow(slot, run, t)
    local e = run.e
    run.tex:SetAlpha(e.min + (e.max - e.min) * Wave(t, e.period, e.phase))
end

function RUN.flicker(slot, run, t)
    local e = run.e
    local now, alpha = t % e.period, e.on
    for i = 1, #e.cuts do
        local cut = e.cuts[i]
        if now >= cut[1] and now < cut[1] + cut[2] then
            alpha = e.off
            break
        end
    end
    run.tex:SetAlpha(alpha)
end

function RUN.float(slot, run, t)
    local e = run.e
    local wave = Wave(t, e.period, e.phase)
    local k = wave * 2 - 1
    local dx, dy = (e.dx or 0) / 100 * k, (e.dy or 0) / 100 * k
    if e.step then
        dx, dy = Snap(dx, e.step), Snap(dy, e.step)
    end
    Place(slot, run, run.x + dx, run.y + dy)
    if e.min then
        run.tex:SetAlpha(e.min + (e.max - e.min) * wave)
    end
end

function RUN.drop(slot, run, t)
    local e = run.e
    local p = (t / e.period + (e.phase or 0)) % 1
    local alpha, fall = 1, 0
    if p < 0.30 then
        alpha = p / 0.30
    elseif p > 0.88 then
        alpha = 0
    elseif p > 0.55 then
        local q = (p - 0.55) / 0.33
        fall = e.fall / 100 * q * q
        if e.step then fall = Snap(fall, e.step) end
    end
    Place(slot, run, run.x, run.y + fall)
    run.tex:SetAlpha(alpha)
end

function RUN.motes(slot, run, t)
    local e = run.e
    local p = (t / run.period + run.seed) % 1
    local x = run.x + 0.012 * sin(2 * pi * (p + run.seed))
    local y = run.y - e.rise / 100 * p
    if e.step then
        x, y = Snap(x, e.step), Snap(y, e.step)
    end
    Place(slot, run, x, y)
    run.tex:SetAlpha((p < 0.2 and p / 0.2 or (1 - p) / 0.8) * 0.9)
end

-- Gira la imagen con sus coordenadas de textura: vale tambien espejada, cosa que SetRotation no asegura
local function Turn(slot, tex, angle)
    local c, s = cos(angle) / 2, sin(angle) / 2
    local ax, ay, bx, by = 0.5 - c - s, 0.5 + s - c, 0.5 - c + s, 0.5 + s + c      -- arriba y abajo a la izquierda
    local dx, dy, ex, ey = 0.5 + c - s, 0.5 - s - c, 0.5 + c + s, 0.5 - s + c      -- arriba y abajo a la derecha
    if slot.flip then
        tex:SetTexCoord(dx, dy, ex, ey, ax, ay, bx, by)
    else
        tex:SetTexCoord(ax, ay, bx, by, dx, dy, ex, ey)
    end
end

function RUN.spin(slot, run, t)
    local e = run.e
    local turn
    if e.arc then
        turn = sin(2 * pi * (t / e.period + (e.phase or 0))) * e.arc * pi / 180
    else
        turn = 2 * pi * ((t / e.period + (e.phase or 0)) % 1)
        if e.back then turn = -turn end
    end
    Turn(slot, run.tex, turn)
    local x, y = run.x, run.y
    if e.pivot then
        local px, py = e.pivot[1] / 100, e.pivot[2] / 100
        local c, s = cos(turn), sin(turn)
        x, y = px + (run.x - px) * c - (run.y - py) * s, py + (run.x - px) * s + (run.y - py) * c
    end
    if e.dy then
        y = y + e.dy / 100 * (Wave(t, e.beat, e.beatPhase) * 2 - 1)
    end
    Place(slot, run, x, y)
end

local function Update(frame, elapsed)
    local slot = frame.peixeFx
    slot.wait = slot.wait - elapsed
    if slot.wait > 0 then return end
    slot.wait = TICK
    local t = GetTime()
    for i = 1, #slot.runs do
        local run = slot.runs[i]
        RUN[run.e.kind](slot, run, t)
    end
end

local function Acquire(slot, e, file, w, h)
    slot.used = slot.used + 1
    local tex = slot.pool[slot.used]
    if not tex then
        tex = slot.frame:CreateTexture(nil, "OVERLAY")
        slot.pool[slot.used] = tex
    end
    tex:SetDrawLayer("OVERLAY", math.min(slot.used, 7))
    tex:SetTexture(ns.TEX_PATH .. file .. ".tga")
    tex:SetBlendMode(e.blend or (SOLID[e.kind] and "BLEND" or "ADD"))
    local color = e.color or WHITE
    tex:SetVertexColor(color[1], color[2], color[3])
    if slot.flip then
        tex:SetTexCoord(1, 0, 0, 1)
    else
        tex:SetTexCoord(0, 1, 0, 1)
    end
    tex:SetAlpha(1)
    tex:ClearAllPoints()
    tex:SetSize(w * slot.size, h * slot.size)
    tex:Show()
    return tex
end

local function Build(slot, fx)
    for _, e in ipairs(fx) do
        if e.kind == "motes" then
            for i = 1, e.n do
                local seed = (i * 0.618034) % 1
                local size = e.size / 100 * (0.7 + 0.6 * ((i * 0.37) % 1))
                if e.step then size = e.size / 100 end
                slot.runs[#slot.runs + 1] = {
                    e = e, seed = seed,
                    tex = Acquire(slot, e, e.file or "fx_spark", size, size),
                    x = (e.x + ((i * 0.7548777) % 1 - 0.5) * e.w) / 100,
                    y = e.y / 100,
                    w = size, h = size,
                    period = e.period * (0.8 + 0.5 * ((i * 0.29) % 1)),
                }
            end
        else
            local box = e.box and ns.PIECES[e.box] or FULL
            if e.size then
                box = { e.x - e.size / 2, e.y - e.size / 2, e.size, e.size }
            end
            local run = {
                e = e,
                tex = Acquire(slot, e, e.file, box[3] / 100, box[4] / 100),
                x = (box[1] + box[3] / 2) / 100,
                y = (box[2] + box[4] / 2) / 100,
                w = box[3] / 100, h = box[4] / 100,
            }
            Place(slot, run, run.x, run.y)
            slot.runs[#slot.runs + 1] = run
        end
    end
end

-- Pone un diseno en un marco del addon, con o sin movimiento. Si nada ha cambiado, no hace nada.
function FX:Show(frame, mainTex, art, flip, size, animate)
    local slot = frame.peixeFx
    if not slot then
        slot = { frame = frame, pool = {}, runs = {}, used = 0, wait = 0 }
        frame.peixeFx = slot
    end
    animate = (animate and art.fx) and true or false
    if slot.art == art and slot.flip == flip and slot.animate == animate then
        if slot.size ~= size then
            -- solo cambia el tamano: se reajusta lo que ya hay, sin volver a montarlo
            slot.size = size
            for _, run in ipairs(slot.runs) do
                run.tex:SetSize(run.w * size, run.h * size)
                Place(slot, run, run.x, run.y)
            end
        end
        return
    end
    slot.art, slot.flip, slot.size, slot.animate = art, flip, size, animate

    for i = 1, slot.used do
        slot.pool[i]:Hide()
    end
    slot.used, slot.runs, slot.wait = 0, {}, 0

    mainTex:SetTexture((animate and art.base) or art.texture)
    if flip then
        mainTex:SetTexCoord(1, 0, 0, 1)
    else
        mainTex:SetTexCoord(0, 1, 0, 1)
    end

    if animate then
        Build(slot, art.fx)
        Update(frame, 0)
        frame:SetScript("OnUpdate", Update)
    else
        frame:SetScript("OnUpdate", nil)
    end
end
