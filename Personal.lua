local ADDON_NAME, ns = ...

--[[--------------------------------------------------------------------------
    DISENOS PERSONALIZADOS: los hechos para un personaje concreto

    Salen en la pestana "Personalizados", donde se elige primero el personaje.
    Los puede usar cualquiera, pero van aparte de los genericos (Sets.lua).

    Para anadir un personaje: una linea en ns.CHARACTERS.
    Para anadirle un set: una entrada AL FINAL de ns.PERSONAL_SETS, con los mismos
    campos que en Sets.lua, pero con estos dos en lugar de "category":
      character  id del personaje
      style      id de una categoria de Sets.lua: se ve como etiqueta en la tarjeta
    Su numero para macros lleva una "p" delante: /peixe p3, /peixe izq p5.
----------------------------------------------------------------------------]]

ns.CHARACTERS = {
    { id = "nonteno", name = "Nonteño Maná" },
    { id = "peixe", name = "Peixe" },
}

ns.PERSONAL_SETS = {
    {
        id = "luzysombra", character = "nonteno", style = "fantasia",
        name = { es = "Luz y Sombra", en = "Light and Shadow" },
        desc = { es = "Las dos caras de un sacerdote troll: sanador de la Luz + Forma de las Sombras", en = "The two sides of a troll priest: healer of the Light + Shadowform" },
        left = {
            file = "set12_left", name = { es = "Sacerdote Troll: Sanador de la Luz", en = "Troll Priest: Healer of the Light" },
            fx = {
                { kind = "glow", file = "set12_left_fx2", min = 0.00, max = 0.45, period = 5.0 },
                { kind = "glow", file = "set12_left_fx1", min = 0.15, max = 0.85, period = 2.6 },
                { kind = "motes", x = 40, y = 24, w = 15, rise = 20, n = 7, size = 2.6, period = 3.8, color = { 1.00, 0.80, 0.35 } },
            },
        },
        right = {
            file = "set12_right", name = { es = "Sacerdote Troll: Forma de las Sombras", en = "Troll Priest: Shadowform" },
            fx = {
                { kind = "glow", file = "set12_right_fx2", min = 0.05, max = 0.60, period = 5.0 },
                { kind = "glow", file = "set12_right_fx1", min = 0.15, max = 0.90, period = 2.1 },
                { kind = "motes", x = 32, y = 84, w = 56, rise = 26, n = 9, size = 2.4, period = 4.8, color = { 0.66, 0.38, 1.00 } },
            },
        },
    },
    {
        id = "loas", character = "nonteno", style = "fantasia",
        name = { es = "Los dos loas", en = "The Two Loa" },
        desc = { es = "Serpiente emplumada del amanecer + Cuervo murciélago de la noche", en = "Feathered serpent of dawn + Bat-raven of night" },
        left = {
            file = "set13_left", name = { es = "Loa del Amanecer: Serpiente Emplumada", en = "Loa of Dawn: Feathered Serpent" },
            fx = {
                { kind = "glow", file = "set13_left_fx1", min = 0.00, max = 0.50, period = 6.0 },
                { kind = "motes", x = 58, y = 56, w = 66, rise = 34, n = 9, size = 2.4, period = 5.2, color = { 1.00, 0.84, 0.45 } },
            },
        },
        right = {
            file = "set13_right", name = { es = "Loa de la Noche: Cuervo Murciélago", en = "Loa of Night: Bat-Raven" },
            fx = {
                { kind = "glow", file = "set13_right_fx1", min = 0.15, max = 1.00, period = 2.4 },
                { kind = "motes", x = 42, y = 66, w = 66, rise = 34, n = 9, size = 2.4, period = 5.2, color = { 0.62, 0.38, 0.95 } },
            },
        },
    },

    {
        id = "antesydespues", character = "nonteno", style = "pixel",
        name = { es = "Antes y después", en = "Before and After" },
        desc = { es = "Un sanador al empezar el combate + el mismo sanador al terminarlo", en = "A healer when the fight starts + the same healer when it ends" },
        left = {
            file = "set14_left", base = "set14_left_base", name = { es = "Sanador Troll: Maná a Tope", en = "Troll Healer: Full Mana" },
            fx = {
                { kind = "float", file = "set14_left_p0", dy = 0.9, period = 5.0, step = true },
                { kind = "float", file = "set14_left_p1", box = "set14_left_p1", dy = 1.8, period = 3.4, phase = 0.30, step = true },
                { kind = "float", file = "set14_left_p2", box = "set14_left_p2", dy = 1.8, period = 3.0, phase = 0.75, step = true },
                { kind = "motes", file = "fx_pixel", x = 65, y = 84, w = 40, rise = 14, n = 6, size = 0.9, period = 3.4, step = true, color = { 0.40, 0.78, 1.00 } },
            },
        },
        right = {
            file = "set14_right", base = "set14_right_base", name = { es = "Sanador Troll: Sin Maná", en = "Troll Healer: Out of Mana" },
            fx = {
                { kind = "float", file = "set14_right_p1", box = "set14_right_p1", dx = 0.6, dy = 1.0, period = 4.2, min = 0.72, max = 1.00, step = true },
                { kind = "drop", file = "set14_right_p2", box = "set14_right_p2", fall = 15, period = 3.2, step = true },
            },
        },
    },

    {
        id = "oom", character = "nonteno", style = "realistas",
        name = { es = "OOM", en = "OOM" },
        desc = { es = "Letreros de neón de una taberna para sanadores sin maná", en = "Neon signs from a tavern for healers out of mana" },
        left = {
            file = "set15_left", name = { es = "Letrero de Neón: Troll Agotado", en = "Neon Sign: Exhausted Troll" },
            fx = {
                { kind = "glow", file = "set15_left_fx1", min = 0.35, max = 0.75, period = 3.6 },
            },
        },
        right = {
            file = "set15_right", mirror = false, name = { es = "Letrero de Neón: Frasco Vacío (OOM)", en = "Neon Sign: Empty Flask (OOM)" },
            fx = {
                { kind = "glow", file = "set15_right_fx2", min = 0.35, max = 0.70, period = 3.6 },
                { kind = "flicker", file = "set15_right_off", blend = "BLEND", on = 0.00, off = 1.00, period = 9.0,
                    cuts = { { 1.20, 0.10 }, { 1.42, 0.06 }, { 1.60, 0.22 }, { 6.30, 0.08 } } },
                { kind = "flicker", file = "set15_right_fx1", on = 0.60, off = 0.00, period = 9.0,
                    cuts = { { 1.20, 0.10 }, { 1.42, 0.06 }, { 1.60, 0.22 }, { 6.30, 0.08 } } },
            },
        },
    },
    {
        id = "robomana", character = "nonteno", style = "realistas",
        name = { es = "El gran robo del maná", en = "The Great Mana Robbery" },
        desc = { es = "Muñecos de plastilina: troll sediento + murloc ladrón de maná", en = "Clay puppets: thirsty troll + mana-thief murloc" },
        left = {
            file = "set16_left", name = { es = "Plastilina: Troll y la Última Gota", en = "Clay: Troll and the Last Drop" },
            fx = {
                { kind = "drop", file = "fx_drop", x = 47.6, y = 27.0, size = 3.4, fall = 17, period = 3.4, color = { 0.36, 0.78, 0.95 } },
            },
        },
        right = {
            file = "set16_right", name = { es = "Plastilina: Murloc Ladrón de Maná", en = "Clay: Mana-Thief Murloc" },
            fx = {
                { kind = "glow", file = "set16_right_fx1", min = 0.00, max = 0.55, period = 3.0 },
                { kind = "motes", x = 58, y = 66, w = 11, rise = 9, n = 5, size = 1.7, period = 2.6, color = { 0.80, 0.95, 1.00 } },
            },
        },
    },

    {
        id = "santotroll", character = "nonteno", style = "artisticos",
        name = { es = "El santo troll", en = "The Troll Saint" },
        desc = { es = "Vidrieras góticas: santo de la Luz + santo de las Sombras", en = "Gothic stained glass: saint of the Light + saint of Shadow" },
        left = {
            file = "set17_left", name = { es = "Vidriera: Santo de la Luz", en = "Stained Glass: Saint of the Light" },
            fx = {
                { kind = "glow", file = "set17_left_fx1", min = 0.00, max = 0.75, period = 4.8 },
            },
        },
        right = {
            file = "set17_right", name = { es = "Vidriera: Santo de las Sombras", en = "Stained Glass: Saint of Shadow" },
            fx = {
                { kind = "glow", file = "set17_right_fx1", min = 0.00, max = 0.85, period = 4.8 },
                { kind = "glow", file = "set17_right_fx2", min = 0.10, max = 1.00, period = 2.2 },
            },
        },
    },
    {
        id = "granola", character = "nonteno", style = "artisticos",
        name = { es = "La gran ola de maná", en = "The Great Wave of Mana" },
        desc = { es = "Estampa japonesa: troll surfista + carpa con colmillos de troll", en = "Japanese print: surfing troll + carp with troll tusks" },
        left = {
            file = "set18_left", name = { es = "Gran Ola de Maná: Troll Surfista", en = "Great Wave of Mana: Surfing Troll" },
            fx = {
                { kind = "glow", file = "set18_left_fx1", min = 0.00, max = 0.85, period = 4.6, phase = 0.00 },
                { kind = "glow", file = "set18_left_fx2", min = 0.00, max = 0.85, period = 4.6, phase = 0.67 },
                { kind = "glow", file = "set18_left_fx3", min = 0.00, max = 0.85, period = 4.6, phase = 0.33 },
                { kind = "motes", x = 55, y = 80, w = 66, rise = 16, n = 8, size = 1.7, period = 3.6, color = { 0.90, 0.96, 1.00 } },
            },
        },
        right = {
            file = "set18_right", name = { es = "Gran Ola de Maná: Carpa con Colmillos", en = "Great Wave of Mana: Tusked Carp" },
            fx = {
                { kind = "glow", file = "set18_right_fx1", min = 0.00, max = 0.85, period = 4.6, phase = 0.00 },
                { kind = "glow", file = "set18_right_fx2", min = 0.00, max = 0.85, period = 4.6, phase = 0.67 },
                { kind = "glow", file = "set18_right_fx3", min = 0.00, max = 0.85, period = 4.6, phase = 0.33 },
                { kind = "motes", x = 45, y = 80, w = 66, rise = 16, n = 8, size = 1.7, period = 3.6, color = { 0.90, 0.96, 1.00 } },
            },
        },
    },
    {
        id = "caracoles", character = "nonteno", style = "artisticos",
        name = { es = "Torneo de caracoles", en = "Snail Joust" },
        desc = { es = "Códice medieval: santo troll en caracol + murloc caballero en caracol", en = "Medieval manuscript: troll saint on a snail + murloc knight on a snail" },
        left = {
            file = "set19_left", name = { es = "Códice Medieval: Santo Troll en Caracol", en = "Medieval Manuscript: Troll Saint on a Snail" },
            fx = {
                { kind = "glow", file = "set19_left_fx1", min = 0.00, max = 0.60, period = 5.0 },
                { kind = "glow", file = "set19_left_fx2", min = 0.10, max = 0.95, period = 2.6 },
            },
        },
        right = {
            file = "set19_right", name = { es = "Códice Medieval: Murloc Caballero en Caracol", en = "Medieval Manuscript: Murloc Knight on a Snail" },
            fx = {
                { kind = "glow", file = "set19_right_fx1", min = 0.00, max = 0.80, period = 2.6 },
                { kind = "motes", x = 58.5, y = 51, w = 7, rise = 6, n = 4, size = 1.3, period = 2.4, color = { 0.75, 0.90, 1.00 } },
            },
        },
    },
    {
        id = "marionetas", character = "nonteno", style = "artisticos",
        name = { es = "Teatro de sombras", en = "Shadow Theater" },
        desc = { es = "Marionetas javanesas: marioneta del sol + marioneta del eclipse", en = "Javanese puppets: puppet of the sun + puppet of the eclipse" },
        left = {
            file = "set20_left", name = { es = "Teatro de Sombras: Marioneta del Sol", en = "Shadow Theater: Puppet of the Sun" },
            fx = {
                { kind = "glow", file = "set20_left_fx1", min = 0.10, max = 0.85, period = 3.0 },
                { kind = "motes", x = 29.5, y = 28, w = 15, rise = 17, n = 6, size = 2.2, period = 3.8, color = { 1.00, 0.82, 0.42 } },
            },
        },
        right = {
            file = "set20_right", name = { es = "Teatro de Sombras: Marioneta del Eclipse", en = "Shadow Theater: Puppet of the Eclipse" },
            fx = {
                { kind = "glow", file = "set20_right_fx2", min = 0.00, max = 0.70, period = 5.2 },
                { kind = "glow", file = "set20_right_fx1", min = 0.10, max = 0.95, period = 1.9 },
                { kind = "motes", x = 46.5, y = 21, w = 8, rise = 14, n = 5, size = 1.8, period = 3.0, color = { 0.72, 0.42, 1.00 } },
            },
        },
    },

    ---------------------------------------------------------------- Peixe
    {
        id = "guardiabastion", character = "peixe", style = "fantasia",
        name = { es = "Guardia del Bastión", en = "Bastion Guard" },
        desc = { es = "Pintura épica: escudo creciente con orbe esmeralda + maza espiral con rayos", en = "Epic painting: emerald-orb crescent shield + lightning-charged spiral mace" },
        left = {
            file = "set21_left", name = { es = "Peixe: El Bastión", en = "Peixe: The Bastion" },
            fx = {
                { kind = "glow", file = "set21_left_fx1", min = 0.10, max = 0.85, period = 3.2 },
                { kind = "motes", x = 22, y = 58, w = 18, rise = 24, n = 7, size = 2.2, period = 4.0, color = { 0.35, 0.95, 0.62 } },
            },
        },
        right = {
            file = "set21_right", name = { es = "Peixe: Golpe Espiral", en = "Peixe: Spiral Strike" },
            fx = {
                { kind = "glow", file = "set21_right_fx1", min = 0.15, max = 0.95, period = 2.0 },
                { kind = "motes", x = 68, y = 32, w = 22, rise = 18, n = 8, size = 2.0, period = 3.0, color = { 0.55, 0.92, 1.00 } },
            },
        },
    },
    {
        id = "nochedraid", character = "peixe", style = "comic",
        name = { es = "Noche de Raid", en = "Raid Night" },
        desc = { es = "Cómic: presumiendo de palo «legendario» + escondido tras el escudo bajo lluvia de flechas", en = "Comic: showing off his 'legendary' stick + hiding behind his shield under a hail of arrows" },
        left = {
            file = "set22_left", name = { es = "Peixe: Palo «Legendario»", en = "Peixe: 'Legendary' Stick" },
            fx = {
                { kind = "glow", file = "set22_left_fx1", min = 0.10, max = 0.95, period = 2.2 },
                { kind = "motes", x = 20, y = 26, w = 16, rise = 16, n = 6, size = 2.0, period = 3.2, color = { 1.00, 0.88, 0.35 } },
            },
        },
        right = {
            file = "set22_right", name = { es = "Peixe: ¡Que me pegan!", en = "Peixe: Stop Hitting Me!" },
            fx = {
                { kind = "glow", file = "set22_right_fx1", min = 0.05, max = 0.90, period = 1.8 },
                { kind = "drop", file = "fx_drop", x = 57.5, y = 23.0, size = 2.8, fall = 12, period = 2.8, color = { 0.45, 0.85, 1.00 } },
            },
        },
    },
    {
        id = "cuentodepapel", character = "peixe", style = "artisticos",
        name = { es = "Cuento de Papel", en = "Papercraft Tale" },
        desc = { es = "Diorama de papel recortado 3D: navegante bajo la luna + murloc de origami", en = "3D layered cut-paper diorama: moonlit navigator + leaping origami murloc" },
        left = {
            file = "set23_left", name = { es = "Papel 3D: El Navegante", en = "3D Papercraft: The Navigator" },
            fx = {
                { kind = "glow", file = "set23_left_fx1", min = 0.05, max = 0.70, period = 4.5 },
                { kind = "motes", x = 42, y = 78, w = 54, rise = 22, n = 6, size = 1.8, period = 4.8, color = { 1.00, 0.88, 0.55 } },
            },
        },
        right = {
            file = "set23_right", name = { es = "Papel 3D: Murloc de Origami", en = "3D Papercraft: Origami Murloc" },
            fx = {
                { kind = "glow", file = "set23_right_fx1", min = 0.10, max = 0.75, period = 4.5 },
                { kind = "motes", x = 52, y = 76, w = 56, rise = 22, n = 7, size = 1.8, period = 4.6, color = { 1.00, 0.86, 0.50 } },
            },
        },
    },
    {
        id = "totempeixe", character = "peixe", style = "realistas",
        name = { es = "Tótem de Peixe", en = "Peixe's Totem" },
        desc = { es = "Madera tiki tallada y pintada a mano con gemas incrustadas y antorchas", en = "Hand-carved painted tiki wood figurines with inlaid gems and torches" },
        left = {
            file = "set24_left", name = { es = "Madera Tiki: Guardián", en = "Tiki Wood: Guardian" },
            fx = {
                { kind = "glow", file = "set24_left_fx1", min = 0.15, max = 0.90, period = 2.4 },
                { kind = "motes", x = 14.5, y = 72, w = 6, rise = 16, n = 5, size = 1.8, period = 2.8, color = { 1.00, 0.62, 0.20 } },
            },
        },
        right = {
            file = "set24_right", name = { es = "Madera Tiki: Campeón", en = "Tiki Wood: Champion" },
            fx = {
                { kind = "glow", file = "set24_right_fx1", min = 0.15, max = 0.90, period = 2.4 },
                { kind = "motes", x = 85.5, y = 66, w = 6, rise = 16, n = 5, size = 1.8, period = 2.8, color = { 1.00, 0.62, 0.20 } },
                { kind = "motes", x = 81.5, y = 28, w = 8, rise = 10, n = 4, size = 1.6, period = 3.4, color = { 0.35, 0.92, 0.98 } },
            },
        },
    },
}

-- Recuadro de cada pieza suelta en % de la imagen: { x, y, ancho, alto }, medido desde arriba a la izquierda
ns.PIECES = {
    set14_left_p1 = { 83.9844, 14.4531, 12.5, 25 },
    set14_left_p2 = { 33.5938, 12.6953, 12.5, 25 },
    set14_right_p1 = { 29.2969, 0, 25, 50 },
    set14_right_p2 = { 56.25, 64.4531, 6.25, 6.25 },
}
