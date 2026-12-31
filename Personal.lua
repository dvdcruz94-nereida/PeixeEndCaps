local ADDON_NAME, ns = ...

--[[--------------------------------------------------------------------------
    DISENOS PERSONALIZADOS: los hechos para un personaje concreto

    Salen en la pestana "Personalizados", donde se elige primero el personaje.
    Los puede usar cualquiera, pero van aparte de los genericos (Sets.lua).

    Para anadir un personaje: una linea en ns.CHARACTERS.
    Para anadirle un set: una entrada AL FINAL de ns.PERSONAL_SETS, con los mismos
    campos que en Sets.lua, pero con estos dos en lugar de "category":
      character  id del personaje
      style      etiqueta de la tarjeta: el id de una categoria de Sets.lua, o { es = "Fieltro", en = "Felt" }
    Su numero para macros lleva una "p" delante: /peixe p3, /peixe izq p5.
----------------------------------------------------------------------------]]

ns.CHARACTERS = {
    { id = "nonteno", name = "Nonteño Maná" },
    { id = "peixe", name = "Peixe" },
    { id = "chosalove", name = "Chosalove Iv" },
    { id = "croca", name = "Croca Apedra" },
    { id = "cunca", name = "Cunca Dalvarinho" },
    { id = "echenique", name = "Echenique Bocaseca" },
    { id = "foguete", name = "Foguete Nocú" },
    { id = "koldo", name = "Koldo Elhumilde" },
    { id = "manteka", name = "Manteka Deburra" },
    { id = "porco", name = "Porco Jönes" },
    { id = "tito", name = "Tito Ethel" },
    { id = "tori", name = "Tori Biano" },
    { id = "toxo", name = "Toxo Docarallo" },
    { id = "valamir", name = "Valamir Tenebra" },
    { id = "xabaril", name = "Xabaril Sengrelo" },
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
    -- ------------------------------------------------ la manada
    {
        id = "barralibre", character = "chosalove", style = { es = "Ilustración", en = "Illustration" },
        name = { es = "Barra libre", en = "Open Bar" },
        desc = { es = "Mago no-muerto que bebe y se le sale todo + montaña de botellas con alguien dentro", en = "Undead mage whose drinks leak right out + a mountain of bottles with someone inside" },
        left = {
            file = "set101_left", name = { es = "Barra Libre: Mago sin Fondo", en = "Open Bar: Bottomless Mage" },
            fx = {
                { kind = "glow", file = "set101_left_fx1", min = 0.00, max = 0.85, period = 1.6 },
                { kind = "glow", file = "set101_left_fx2", min = 0.00, max = 0.85, period = 1.6, phase = 0.5 },
                { kind = "motes", x = 66, y = 46, w = 5, rise = -38, n = 5, size = 1.6, period = 1.5, color = { 0.45, 0.80, 1.00 } },
            },
        },
        right = {
            file = "set101_right", base = "set101_right_base", name = { es = "Barra Libre: ¡Otra Ronda!", en = "Open Bar: Another Round!" },
            fx = {
                { kind = "spin", file = "set101_right_p1", box = "set101_right_p1", pivot = { 50.5, 57.0 }, arc = 3, period = 2.4 },
                { kind = "glow", file = "set101_right_fx1", min = 0.10, max = 1.00, period = 3.0 },
            },
        },
    },
    {
        id = "noventavidas", character = "chosalove", style = "pixel",
        name = { es = "Noventa vidas", en = "Ninety Lives" },
        desc = { es = "Mago con bola de fuego y jarra + su fantasma en una torre de lápidas", en = "Mage with a fireball and a mug + his ghost on a tower of tombstones" },
        left = {
            file = "set102_left", name = { es = "Mago Osado: Vida 89", en = "Daring Mage: Life 89" },
            fx = {
                { kind = "glow", file = "set102_left_fx1", min = 0.10, max = 0.85, period = 1.2 },
                { kind = "motes", file = "fx_pixel", x = 21, y = 28, w = 14, rise = 18, n = 6, size = 0.8, period = 2.2, step = 2, color = { 1.00, 0.62, 0.22 } },
            },
        },
        right = {
            file = "set102_right", base = "set102_right_base", name = { es = "Mago Osado: Vida 90", en = "Daring Mage: Life 90" },
            fx = {
                { kind = "float", file = "set102_right_p1", box = "set102_right_p1", dy = 0.8, period = 4.2, step = 2 },
                { kind = "glow", file = "set102_right_fx1", min = 0.00, max = 0.60, period = 4.2 },
            },
        },
    },
    {
        id = "hombretoro", character = "croca", style = { es = "Cartel de circo", en = "Circus Poster" },
        name = { es = "¿Hombre o toro?", en = "Man or Bull?" },
        desc = { es = "Tauren con careta de calvo + calvo con careta de tauren y pezuñas que lo delatan", en = "Tauren with a bald man's mask + bald man with a tauren mask and telltale hooves" },
        left = {
            file = "set103_left", base = "set103_left_base", name = { es = "Circo: Tauren con Careta", en = "Circus: Tauren with a Mask" },
            fx = {
                { kind = "spin", file = "set103_left_p1", box = "set103_left_p1", pivot = { 29.4, 38.0 }, arc = 3.5, period = 2.8 },
                { kind = "glow", file = "set103_left_fx1", min = 0.00, max = 0.80, period = 3.2 },
            },
        },
        right = {
            file = "set103_right", base = "set103_right_base", name = { es = "Circo: Hombre con Pezuñas", en = "Circus: Man with Hooves" },
            fx = {
                { kind = "spin", file = "set103_right_p1", box = "set103_right_p1", pivot = { 66.4, 38.0 }, arc = 3, period = 3.0 },
                { kind = "spin", file = "set103_right_p2", box = "set103_right_p2", pivot = { 19.4, 56.6 }, arc = 6, period = 2.2 },
                { kind = "glow", file = "set103_right_fx1", min = 0.00, max = 0.80, period = 3.2, phase = 0.5 },
            },
        },
    },
    {
        id = "hibernando", character = "croca", style = { es = "Fieltro", en = "Needle Felt" },
        name = { es = "Hibernando", en = "Hibernating" },
        desc = { es = "Muñecos de fieltro: tauren dormido hasta primavera + ordenador nevado", en = "Felt dolls: tauren asleep until spring + snowed-in computer" },
        left = {
            file = "set104_left", base = "set104_left_base", name = { es = "Fieltro: Tauren en Plena Siesta", en = "Felt: Tauren Taking a Nap" },
            fx = {
                { kind = "spin", file = "set104_left_p1", box = "set104_left_p1", pivot = { 38.6, 35.4 }, arc = 6, period = 5.2 },
                { kind = "motes", x = 62, y = 2, w = 72, rise = -84, n = 9, size = 1.5, period = 9.0, color = { 0.92, 0.96, 1.00 } },
            },
        },
        right = {
            file = "set104_right", name = { es = "Fieltro: Ordenador Hibernando", en = "Felt: Hibernating Computer" },
            fx = {
                { kind = "spin", file = "set104_right_p1", box = "set104_right_p1", period = 2.6 },
                { kind = "spin", file = "set104_right_p2", box = "set104_right_p2", period = 2.6, phase = 0.4 },
                { kind = "spin", file = "set104_right_p3", box = "set104_right_p3", period = 2.6, phase = 0.7 },
                { kind = "glow", file = "set104_right_fx1", min = 0.05, max = 0.65, period = 4.4 },
                { kind = "motes", x = 38, y = 2, w = 72, rise = -84, n = 9, size = 1.5, period = 9.0, color = { 0.92, 0.96, 1.00 } },
            },
        },
    },
    {
        id = "cocinero", character = "cunca", style = { es = "Bodegón al óleo", en = "Still Life in Oils" },
        name = { es = "El cocinero de la Horda", en = "The Cook of the Horde" },
        desc = { es = "Trol removiendo el caldero + diablillo a remojo en una cunca de albariño", en = "Troll stirring the cauldron + imp soaking in a bowl of white wine" },
        left = {
            file = "set105_left", base = "set105_left_base", name = { es = "Cocina: Caldero de Brujo", en = "Kitchen: Warlock's Cauldron" },
            fx = {
                { kind = "float", file = "set105_left_p1", dx = 0.5, dy = 0.5, period = 5.0, min = 1.00, max = 0.70 },
                { kind = "motes", x = 38, y = 46, w = 9, rise = 26, n = 6, size = 1.8, period = 3.6, color = { 0.80, 0.50, 1.00 } },
                { kind = "glow", file = "set105_left_fx1", min = 0.10, max = 1.00, period = 2.4 },
            },
        },
        right = {
            file = "set105_right", name = { es = "Cocina: Diablillo al Albariño", en = "Kitchen: Imp in White Wine" },
            fx = {
                { kind = "glow", file = "set105_right_fx1", min = 0.00, max = 0.85, period = 3.2 },
                { kind = "glow", file = "set105_right_fx2", min = 0.00, max = 0.60, period = 4.6 },
                { kind = "motes", x = 40, y = 32, w = 26, rise = 14, n = 7, size = 1.5, period = 3.2, color = { 1.00, 0.92, 0.55 } },
            },
        },
    },
    {
        id = "primavera", character = "cunca", style = { es = "Art nouveau", en = "Art Nouveau" },
        name = { es = "Nos vemos en primavera", en = "See You in Spring" },
        desc = { es = "Trol dormido en un bloque de hielo + el mismo trol, despierto y con hambre", en = "Troll asleep in a block of ice + the same troll, awake and hungry" },
        left = {
            file = "set106_left", base = "set106_left_base", name = { es = "Invierno: Brujo en Hielo", en = "Winter: Warlock on Ice" },
            fx = {
                { kind = "spin", file = "set106_left_p1", box = "set106_left_p1", pivot = { 92.6, 60.4 }, arc = 6, period = 3.4 },
                { kind = "spin", file = "set106_left_p2", box = "set106_left_p2", pivot = { 35.6, 72.8 }, arc = 6, period = 3.8, phase = 0.3 },
                { kind = "spin", file = "set106_left_p3", box = "set106_left_p3", pivot = { 94.4, 74.8 }, arc = 6, period = 3.1, phase = 0.6 },
                { kind = "glow", file = "set106_left_fx1", min = 0.00, max = 0.60, period = 4.6 },
                { kind = "glow", file = "set106_left_fx2", min = 0.00, max = 0.55, period = 3.4 },
                { kind = "motes", x = 62, y = 4, w = 64, rise = -82, n = 8, size = 1.5, period = 9.0, color = { 0.92, 0.96, 1.00 } },
            },
        },
        right = {
            file = "set106_right", base = "set106_right_base", name = { es = "Primavera: Brujo con Hambre", en = "Spring: Hungry Warlock" },
            fx = {
                { kind = "spin", file = "set106_right_p1", box = "set106_right_p1", pivot = { 10.4, 22.6 }, arc = 3, period = 0.9 },
                { kind = "spin", file = "set106_right_p2", box = "set106_right_p2", pivot = { 67.2, 27.4 }, arc = 3, period = 0.9, phase = 0.5 },
                { kind = "glow", file = "set106_right_fx1", min = 0.00, max = 0.45, period = 4.6 },
                { kind = "motes", file = "fx_petal", blend = "BLEND", x = 38, y = 6, w = 64, rise = -78, n = 7, size = 4.2, period = 8.0 },
            },
        },
    },
    {
        id = "conduceel", character = "echenique", style = { es = "Chapa antigua", en = "Enamel Sign" },
        name = { es = "Conduce él", en = "He's Driving" },
        desc = { es = "Caballo esquelético tuneado + el carro donde viaja la tropa", en = "Customized skeletal horse + the cart where the crew rides" },
        left = {
            file = "set107_left", base = "set107_left_base", name = { es = "Chófer: Caballo con Respaldo", en = "Chauffeur: Horse with Backrest" },
            fx = {
                { kind = "float", file = "set107_left_p1", dy = 0.45, period = 1.5 },
                { kind = "spin", file = "set107_left_p2", box = "set107_left_p2", pivot = { 14.8, 4.8 }, arc = 6, period = 3.0, dy = 0.45, beat = 1.5 },
            },
        },
        right = {
            file = "set107_right", base = "set107_right_base", name = { es = "Pasajeros: Carro de Cervezas", en = "Passengers: Beer Cart" },
            fx = {
                { kind = "float", file = "set107_right_p1", dy = 0.45, period = 1.5, phase = 0.35 },
            },
        },
    },
    {
        id = "otrohuso", character = "echenique", style = { es = "Cobre y piedra", en = "Copper and Stone" },
        name = { es = "Otro huso horario", en = "Another Time Zone" },
        desc = { es = "Estatua de pícaro con su vaso de agua a pleno sol + faro donde ya duermen los demás", en = "Statue of a rogue with a glass of water in broad daylight + lighthouse where everyone else is asleep" },
        left = {
            file = "set108_left", name = { es = "Mediodía: Estatua con Pañuelo", en = "Noon: Statue with a Bandana" },
            fx = {
                { kind = "glow", file = "set108_left_fx1", min = 0.00, max = 0.75, period = 6.0 },
                { kind = "glow", file = "set108_left_fx2", min = 0.00, max = 0.75, period = 6.0, phase = -0.3333 },
                { kind = "glow", file = "set108_left_fx3", min = 0.00, max = 0.75, period = 6.0, phase = -0.6667 },
                { kind = "glow", file = "set108_left_fx4", min = 0.15, max = 1.00, period = 3.0 },
                { kind = "glow", file = "set108_left_fx5", min = 0.00, max = 0.80, period = 3.6 },
            },
        },
        right = {
            file = "set108_right", name = { es = "Medianoche: Faro de los Dormidos", en = "Midnight: Lighthouse of the Sleepers" },
            fx = {
                { kind = "glow", file = "set108_right_fx1", min = 0.00, max = 0.90, period = 4.8 },
                { kind = "glow", file = "set108_right_fx2", min = 0.00, max = 0.90, period = 4.8, phase = -0.25 },
                { kind = "glow", file = "set108_right_fx3", min = 0.00, max = 0.90, period = 4.8, phase = -0.50 },
                { kind = "glow", file = "set108_right_fx4", min = 0.00, max = 0.85, period = 4.8, phase = -0.55 },
                { kind = "motes", file = "fx_zeta", blend = "BLEND", x = 23, y = 62, w = 5, rise = 13, n = 2, size = 3.6, period = 4.6 },
                { kind = "motes", file = "fx_zeta", blend = "BLEND", x = 48, y = 34, w = 4, rise = 12, n = 2, size = 3.2, period = 5.2 },
            },
        },
    },
    {
        id = "propulsion", character = "foguete", style = "comic",
        name = { es = "Propulsión trasera", en = "Rear Propulsion" },
        desc = { es = "Elfo de la noche con cohete a la espalda + el zorro que aprieta el detonador", en = "Night elf with a rocket on his back + the fox pushing the plunger" },
        left = {
            file = "set109_left", name = { es = "Cómic: Elfo a Propulsión", en = "Comic: Rocket-Powered Elf" },
            fx = {
                { kind = "glow", file = "set109_left_fx1", min = 0.05, max = 0.75, period = 0.7 },
                { kind = "glow", file = "set109_left_fx2", min = 0.00, max = 0.85, period = 1.1 },
                { kind = "motes", file = "fx_puff", blend = "BLEND", x = 82, y = 76, w = 26, rise = 22, n = 4, size = 8, period = 3.0 },
            },
        },
        right = {
            file = "set109_right", name = { es = "Cómic: Zorro Pirotécnico", en = "Comic: Fireworks Fox" },
            fx = {
                { kind = "glow", file = "set109_right_fx2", min = 0.10, max = 1.00, period = 1.4 },
                { kind = "glow", file = "set109_right_fx1", min = 0.00, max = 0.55, period = 3.2 },
                { kind = "motes", file = "fx_puff", blend = "BLEND", x = 6.5, y = 32, w = 7, rise = 22, n = 3, size = 7, period = 3.6 },
            },
        },
    },
    {
        id = "labici", character = "koldo", style = { es = "Dibujos de 1930", en = "1930s Cartoon" },
        name = { es = "Un gnomo me robó la bici", en = "A Gnome Stole My Bike" },
        desc = { es = "Gnomo a la fuga en bicicleta + orco con lupa y candado roto", en = "Gnome getting away on a bicycle + orc with magnifier and broken lock" },
        left = {
            file = "set110_left", base = "set110_left_base", name = { es = "Sospechoso: Gnomo a la Fuga", en = "Suspect: Gnome on the Run" },
            fx = {
                { kind = "spin", file = "set110_left_p2", box = "set110_left_p2", period = 2.4, back = true },
                { kind = "spin", file = "set110_left_p2", box = "set110_left_p3", period = 2.4, back = true },
                { kind = "float", file = "set110_left_p1", box = "set110_left_p1", dx = 1.4, period = 1.3, min = 1.00, max = 0.45 },
            },
        },
        right = {
            file = "set110_right", base = "set110_right_base", name = { es = "Detective: Orco sin Bici", en = "Detective: Orc without a Bike" },
            fx = {
                { kind = "spin", file = "set110_right_p1", box = "set110_right_p1", pivot = { 7.8, 65.6 }, arc = 9, period = 2.6 },
                { kind = "glow", file = "set110_right_fx1", min = 0.00, max = 0.80, period = 3.6 },
            },
        },
    },
    {
        id = "docehoras", character = "manteka", style = "pixel",
        name = { es = "Doce horas de clics", en = "Twelve Hours of Clicking" },
        desc = { es = "Tauren que tira la puerta con un dedo + el pájaro que hizo clic por él toda la noche", en = "Tauren breaking the door down with one finger + the bird that clicked for him all night" },
        left = {
            file = "set111_left", base = "set111_left_base", name = { es = "Píxel: Dedo Ariete", en = "Pixel: Battering Finger" },
            fx = {
                { kind = "glow", file = "set111_left_fx1", min = 0.00, max = 0.80, period = 1.2 },
                { kind = "float", file = "set111_left_p1", box = "set111_left_p1", dx = -0.8, dy = -0.8, period = 1.2, step = 2 },
                { kind = "float", file = "set111_left_p2", box = "set111_left_p2", dx = -0.8, dy = 0.8, period = 1.2, step = 2 },
            },
        },
        right = {
            file = "set111_right", base = "set111_right_base", name = { es = "Píxel: Pájaro Clicador", en = "Pixel: Clicking Bird" },
            fx = {
                { kind = "flicker", file = "set111_right_p1", box = "set111_right_p1", blend = "BLEND", on = 1, off = 0, period = 1.6, cuts = { { 0.40, 1.20 } } },
                { kind = "flicker", file = "set111_right_p2", box = "set111_right_p2", blend = "BLEND", on = 0, off = 1, period = 1.6, cuts = { { 0.40, 0.15 }, { 1.45, 0.15 } } },
                { kind = "flicker", file = "set111_right_p3", box = "set111_right_p3", blend = "BLEND", on = 0, off = 1, period = 1.6, cuts = { { 0.55, 0.90 } } },
                { kind = "float", file = "set111_right_p4", box = "set111_right_p4", dy = 0.9, period = 3.2, step = 2, min = 1.00, max = 0.35 },
            },
        },
    },
    {
        id = "submarinista", character = "manteka", style = { es = "Aparato de vapor", en = "Steampunk" },
        name = { es = "El submarinista", en = "The Diver" },
        desc = { es = "Tauren con escafandra + kodo con tubo, manguitos y un cangrejo de polizón", en = "Tauren in a diving helmet + kodo with a snorkel, armbands and a stowaway crab" },
        left = {
            file = "set112_left", base = "set112_left_base", name = { es = "Submarinista: Tauren con Escafandra", en = "Diver: Tauren in a Helmet" },
            fx = {
                { kind = "spin", file = "set112_left_p1", box = "set112_left_p1", pivot = { 82.6, 60.0 }, arc = 2.2, period = 3.8 },
                { kind = "glow", file = "set112_left_fx1", min = 0.10, max = 0.80, period = 2.8 },
                { kind = "motes", x = 44, y = 9, w = 10, rise = 9, n = 4, size = 2.0, period = 3.0, color = { 0.75, 0.92, 1.00 } },
            },
        },
        right = {
            file = "set112_right", name = { es = "Submarinista: Kodo Anfibio", en = "Diver: Amphibious Kodo" },
            fx = {
                { kind = "float", file = "set112_right_p1", box = "set112_right_p1", dx = 0.5, period = 1.8 },
                { kind = "glow", file = "set112_right_fx1", min = 0.00, max = 0.70, period = 3.6 },
                { kind = "motes", x = 56, y = 14, w = 5, rise = 13, n = 5, size = 2.0, period = 2.8, color = { 0.75, 0.92, 1.00 } },
            },
        },
    },
    {
        id = "ellago", character = "porco", style = { es = "Diorama de resina", en = "Resin Diorama" },
        name = { es = "Agua para beber", en = "Drinking Water" },
        desc = { es = "Orco que se bebe el lago con una pajita + el mismo orco respirando debajo", en = "Orc drinking the lake through a straw + the same orc breathing underwater" },
        left = {
            file = "set113_left", base = "set113_left_base", name = { es = "Resina: Adiós al Lago", en = "Resin: Goodbye, Lake" },
            fx = {
                { kind = "spin", file = "set113_left_p1", box = "set113_left_p1", arc = 5, period = 0.9 },
                { kind = "glow", file = "set113_left_fx1", min = 0.00, max = 0.85, period = 1.8 },
            },
        },
        right = {
            file = "set113_right", base = "set113_right_base", name = { es = "Resina: Orco Sumergido", en = "Resin: Submerged Orc" },
            fx = {
                { kind = "float", file = "set113_right_p1", box = "set113_right_p1", dx = 1.6, dy = 0.4, period = 5.0 },
                { kind = "float", file = "set113_right_p2", box = "set113_right_p2", dx = -1.4, dy = 0.5, period = 6.2, phase = 0.3 },
                { kind = "motes", x = 50, y = 38, w = 5, rise = 20, n = 7, size = 1.8, period = 2.8, color = { 0.80, 0.96, 1.00 } },
                { kind = "glow", file = "set113_right_fx2", min = 0.00, max = 0.75, period = 3.4 },
                { kind = "glow", file = "set113_right_fx1", min = 0.10, max = 1.00, period = 2.4 },
            },
        },
    },
    {
        id = "banquete", character = "porco", style = { es = "Óleo barroco", en = "Baroque Oil Painting" },
        name = { es = "Somos lo que comemos", en = "We Are What We Eat" },
        desc = { es = "Dos retratos de orco: uno hecho de comida y el otro de bebida", en = "Two orc portraits: one made of food and the other of drink" },
        left = {
            file = "set114_left", base = "set114_left_base", name = { es = "Bodegón: Orco de Comer", en = "Still Life: Edible Orc" },
            fx = {
                { kind = "spin", file = "set114_left_p1", box = "set114_left_p1", pivot = { 48.6, 13.0 }, arc = 1.8, period = 5.0 },
            },
        },
        right = {
            file = "set114_right", name = { es = "Bodegón: Orco de Beber", en = "Still Life: Drinkable Orc" },
            fx = {
                { kind = "glow", file = "set114_right_fx2", min = 0.00, max = 0.80, period = 4.2 },
                { kind = "glow", file = "set114_right_fx1", min = 0.00, max = 1.00, period = 2.8 },
                { kind = "motes", x = 36, y = 9, w = 16, rise = 9, n = 6, size = 1.4, period = 3.0, color = { 1.00, 0.93, 0.72 } },
            },
        },
    },
    {
        id = "mesalgo", character = "tito", style = { es = "Papel recortado", en = "Cut Paper" },
        name = { es = "Me salgo", en = "I'm Leaving" },
        desc = { es = "Orco con la maleta que se va para siempre + el mismo orco cinco minutos después", en = "Orc with a suitcase leaving forever + the same orc five minutes later" },
        left = {
            file = "set115_left", base = "set115_left_base", name = { es = "Portazo: Me Voy", en = "Door Slam: I'm Off" },
            fx = {
                { kind = "spin", file = "set115_left_p1", box = "set115_left_p1", pivot = { 25.0, 62.0 }, arc = 1.6, period = 2.6 },
                { kind = "glow", file = "set115_left_fx1", min = 0.05, max = 0.80, period = 3.0 },
            },
        },
        right = {
            file = "set115_right", base = "set115_right_base", name = { es = "Portazo: Ya He Vuelto", en = "Door Slam: I'm Back" },
            fx = {
                { kind = "spin", file = "set115_right_p1", box = "set115_right_p1", pivot = { 85.2, 87.7 }, arc = 4, period = 3.2 },
                { kind = "glow", file = "set115_right_fx1", min = 0.05, max = 0.80, period = 3.0 },
                { kind = "glow", file = "set115_right_fx2", min = 0.00, max = 0.80, period = 4.4 },
            },
        },
    },
    {
        id = "chamanrisueno", character = "tito", style = "comic",
        name = { es = "El chamán risueño", en = "The Laughing Shaman" },
        desc = { es = "Orco muerto de risa con su tótem + gato egipcio empapado que no le ve la gracia", en = "Orc in fits of laughter with his totem + soaked sphynx cat that doesn't get the joke" },
        left = {
            file = "set116_left", base = "set116_left_base", name = { es = "Tormenta: Chamán Risueño", en = "Storm: Laughing Shaman" },
            fx = {
                { kind = "float", file = "set116_left_p1", box = "set116_left_p1", dy = 0.7, period = 0.8, min = 1.00, max = 0.25 },
                { kind = "flicker", file = "set116_left_fx1", on = 0.75, off = 0.00, period = 3.7, cuts = { { 0.35, 0.12 }, { 0.60, 0.08 }, { 1.70, 0.30 }, { 2.20, 0.08 }, { 3.10, 0.16 } } },
                { kind = "flicker", file = "set116_left_fx2", on = 0.90, off = 0.00, period = 2.9, cuts = { { 0.20, 0.25 }, { 1.10, 0.15 }, { 1.90, 0.40 } } },
            },
        },
        right = {
            file = "set116_right", base = "set116_right_base", name = { es = "Tormenta: Gato Empapado", en = "Storm: Soaked Cat" },
            fx = {
                { kind = "spin", file = "set116_right_p1", box = "set116_right_p1", pivot = { 19.4, 72.0 }, arc = 3.0, period = 3.4 },
                { kind = "flicker", file = "set116_right_fx1", on = 0.85, off = 0.05, period = 3.1, cuts = { { 0.30, 0.10 }, { 0.55, 0.20 }, { 1.60, 0.08 }, { 2.40, 0.30 } } },
                { kind = "glow", file = "set116_right_fx2", min = 0.00, max = 0.70, period = 4.0 },
                { kind = "drop", file = "fx_drop", x = 70.3, y = 28.4, size = 3.0, fall = 30, period = 2.8, color = { 0.55, 0.88, 1.00 } },
            },
        },
    },
    {
        id = "elcuco", character = "tori", style = { es = "Madera tallada", en = "Wood Carving" },
        name = { es = "El cuco", en = "The Cuckoo" },
        desc = { es = "Reloj de cuco con enano cervecero + huevo ajeno en nido de la Horda", en = "Cuckoo clock with a beer-loving dwarf + someone else's egg in a Horde nest" },
        left = {
            file = "set117_left", base = "set117_left_base", name = { es = "Reloj: Enano de Cuco", en = "Clock: Cuckoo Dwarf" },
            fx = {
                { kind = "spin", file = "set117_left_p1", box = "set117_left_p1", period = 40.0 },
                { kind = "spin", file = "set117_left_p2", box = "set117_left_p2", pivot = { 43.5, 38.0 }, arc = 2.4, period = 2.8 },
                { kind = "motes", file = "fx_note", blend = "BLEND", x = 27, y = 17, w = 14, rise = 13, n = 3, size = 4.2, period = 4.0, color = { 1.00, 0.86, 0.55 } },
            },
        },
        right = {
            file = "set117_right", name = { es = "Nido: Enano Infiltrado", en = "Nest: Undercover Dwarf" },
            fx = {
                { kind = "float", file = "set117_right_p1", box = "set117_right_p1", dy = 0.5, period = 0.9 },
            },
        },
    },
    {
        id = "doctor", character = "toxo", style = { es = "Grabado de época", en = "Period Engraving" },
        name = { es = "Doctor en peleas", en = "Doctor of Brawling" },
        desc = { es = "Trol catedrático con su pizarra + murlocs recién graduados", en = "Troll professor with his blackboard + freshly graduated murlocs" },
        left = {
            file = "set118_left", base = "set118_left_base", name = { es = "Academia: El Catedrático", en = "Academy: The Professor" },
            fx = {
                { kind = "spin", file = "set118_left_p1", box = "set118_left_p1", pivot = { 62.0, 11.2 }, arc = 9, period = 2.8 },
                { kind = "glow", file = "set118_left_fx1", min = 0.00, max = 0.85, period = 3.6 },
            },
        },
        right = {
            file = "set118_right", base = "set118_right_base", name = { es = "Academia: Los Graduados", en = "Academy: The Graduates" },
            fx = {
                { kind = "float", file = "set118_right_p1", box = "set118_right_p1", dy = 1.4, period = 1.8 },
                { kind = "glow", file = "set118_right_fx1", min = 0.00, max = 0.80, period = 3.4 },
            },
        },
    },
    {
        id = "violin", character = "toxo", style = { es = "Porcelana rococó", en = "Rococo Porcelain" },
        name = { es = "El violín más pequeño del mundo", en = "The World's Smallest Violin" },
        desc = { es = "Porcelana fina: trol violinista entre lápidas + su majestad el pez", en = "Fine porcelain: troll violinist among tombstones + His Majesty the Fish" },
        left = {
            file = "set119_left", name = { es = "Porcelana: Violinista de Entierros", en = "Porcelain: Funeral Violinist" },
            fx = {
                { kind = "glow", file = "set119_left_fx1", min = 0.00, max = 0.75, period = 3.4 },
                { kind = "motes", file = "fx_note", blend = "BLEND", x = 32, y = 26, w = 20, rise = 20, n = 4, size = 4.0, period = 5.2, color = { 0.62, 0.80, 0.92 } },
            },
        },
        right = {
            file = "set119_right", name = { es = "Porcelana: Su Majestad el Pez", en = "Porcelain: His Majesty the Fish" },
            fx = {
                { kind = "glow", file = "set119_right_fx1", min = 0.00, max = 0.75, period = 3.4 },
                { kind = "motes", x = 37, y = 15, w = 18, rise = 9, n = 5, size = 1.8, period = 3.2, color = { 1.00, 0.90, 0.55 } },
            },
        },
    },
    {
        id = "acampada", character = "valamir", style = { es = "Parche bordado", en = "Embroidered Patch" },
        name = { es = "De acampada", en = "Camping Out" },
        desc = { es = "Paladín no-muerto tostando una nube + su tienda con toda la colección", en = "Undead paladin toasting a marshmallow + his tent with the whole collection" },
        left = {
            file = "set120_left", name = { es = "Campamento: Nube a la Espada", en = "Campsite: Marshmallow on a Sword" },
            fx = {
                { kind = "glow", file = "set120_left_fx1", min = 0.05, max = 0.70, period = 1.5 },
                { kind = "glow", file = "set120_left_fx2", min = 0.00, max = 0.65, period = 0.9, phase = 0.3 },
                { kind = "motes", x = 23, y = 60, w = 16, rise = 26, n = 7, size = 1.6, period = 2.8, color = { 1.00, 0.62, 0.25 } },
            },
        },
        right = {
            file = "set120_right", name = { es = "Campamento: Tienda del Coleccionista", en = "Campsite: Collector's Tent" },
            fx = {
                { kind = "glow", file = "set120_right_fx1", min = 0.10, max = 0.85, period = 2.6 },
            },
        },
    },
    {
        id = "cruzado", character = "valamir", style = { es = "Tapiz medieval", en = "Medieval Tapestry" },
        name = { es = "El cruzado sin mandíbula", en = "The Jawless Crusader" },
        desc = { es = "Paladín no-muerto dando el sermón, mandíbula en mano + caballero con maza prestada", en = "Undead paladin preaching with his jaw in his hand + knight with a borrowed mace" },
        left = {
            file = "set121_left", base = "set121_left_base", name = { es = "Tapiz: El Sermón", en = "Tapestry: The Sermon" },
            fx = {
                { kind = "spin", file = "set121_left_p1", box = "set121_left_p1", pivot = { 46.0, 35.6 }, arc = 3.5, period = 2.2 },
                { kind = "glow", file = "set121_left_fx1", min = 0.05, max = 1.00, period = 2.8 },
                { kind = "glow", file = "set121_left_fx2", min = 0.00, max = 0.60, period = 2.8, phase = 0.5 },
            },
        },
        right = {
            file = "set121_right", base = "set121_right_base", name = { es = "Tapiz: Una Mano Amiga", en = "Tapestry: A Helping Hand" },
            fx = {
                { kind = "spin", file = "set121_right_p1", box = "set121_right_p1", pivot = { 20.0, 50.6 }, arc = 1.4, period = 3.4 },
            },
        },
    },
    {
        id = "tresdosuno", character = "xabaril", style = { es = "Cartel de cine", en = "Movie Poster" },
        name = { es = "Tres, dos, uno…", en = "Three, Two, One…" },
        desc = { es = "Orco con la cuenta atrás más temida de la selva + tiranosaurio con una pinza en la nariz", en = "Orc with the most feared countdown in the jungle + tyrannosaur with a clothes peg on its nose" },
        left = {
            file = "set122_left", base = "set122_left_base", name = { es = "Selva: Cuenta Atrás", en = "Jungle: Countdown" },
            fx = {
                { kind = "spin", file = "set122_left_p1", box = "set122_left_p1", pivot = { 65.0, 44.6 }, arc = 1.6, period = 1.1 },
                { kind = "glow", file = "set122_left_fx1", min = 0.00, max = 0.70, period = 1.1 },
                { kind = "motes", file = "fx_puff", blend = "BLEND", x = 84, y = 19, w = 22, rise = 14, n = 3, size = 6.5, period = 2.6, color = { 0.74, 0.90, 0.36 } },
            },
        },
        right = {
            file = "set122_right", base = "set122_right_base", name = { es = "Selva: Tiranosaurio con Pinza", en = "Jungle: Tyrannosaur with a Peg" },
            fx = {
                { kind = "spin", file = "set122_right_p1", box = "set122_right_p1", pivot = { 76.0, 15.0 }, arc = 3, period = 1.3 },
                { kind = "spin", file = "set122_right_p2", box = "set122_right_p2", pivot = { 66.6, 53.2 }, arc = 6, period = 0.5 },
                { kind = "glow", file = "set122_right_fx1", min = 0.00, max = 0.70, period = 2.6 },
                { kind = "glow", file = "set122_right_fx2", min = 0.00, max = 0.70, period = 2.6, phase = 0.5 },
                { kind = "motes", x = 28, y = 78, w = 46, rise = 36, n = 7, size = 2.2, period = 4.0, color = { 0.72, 0.95, 0.32 } },
            },
        },
    },
    {
        id = "siguevivo", character = "xabaril", style = { es = "Loza gallega", en = "Galician Ceramics" },
        name = { es = "El jabalí sigue vivo", en = "The Boar Is Still Alive" },
        desc = { es = "Orco cocinero leyendo la receta + jabalí dándose un baño en la olla", en = "Orc chef reading the recipe + boar taking a bath in the pot" },
        left = {
            file = "set123_left", name = { es = "Loza: Orco Cocinero", en = "Ceramics: Orc Chef" },
            fx = {
                { kind = "glow", file = "set123_left_fx1", min = 0.00, max = 0.85, period = 3.4 },
            },
        },
        right = {
            file = "set123_right", base = "set123_right_base", name = { es = "Loza: Jabalí al Baño María", en = "Ceramics: Boar in a Bain-Marie" },
            fx = {
                { kind = "spin", file = "set123_right_p1", box = "set123_right_p1", pivot = { 65.5, 32.6 }, arc = 4, period = 1.4 },
                { kind = "glow", file = "set123_right_fx1", min = 0.00, max = 0.90, period = 2.6 },
                { kind = "motes", x = 38, y = 58, w = 50, rise = 24, n = 7, size = 3.0, period = 4.2, color = { 0.85, 0.90, 0.96 } },
            },
        },
    },
    -- ------------------------------------------------ Peixe (Guerrero Furia)
    {
        id = "furiaurbana", character = "peixe", style = { es = "Street Art", en = "Street Art" },
        name = { es = "Furia Urbana", en = "Urban Fury" },
        desc = { es = "Street art estilo Spider-Verse: carga con estela de fuego + tajo doble en llamas", en = "Spider-Verse street art: fiery charge trail + blazing twin-blade cross-slash" },
        left = {
            file = "set25_left", name = { es = "Furia Urbana: Carga Ardiente", en = "Urban Fury: Blazing Charge" },
            fx = {
                { kind = "glow", file = "set25_left_fx1", min = 0.15, max = 0.95, period = 2.0 },
                { kind = "motes", x = 22, y = 56, w = 22, rise = 24, n = 8, size = 2.2, period = 3.0, color = { 1.00, 0.62, 0.18 } },
            },
        },
        right = {
            file = "set25_right", name = { es = "Furia Urbana: Tajo Doble", en = "Urban Fury: Twin Cross-Slash" },
            fx = {
                { kind = "glow", file = "set25_right_fx1", min = 0.15, max = 0.95, period = 1.8 },
                { kind = "motes", x = 74, y = 44, w = 20, rise = 22, n = 8, size = 2.2, period = 2.8, color = { 1.00, 0.42, 0.16 } },
            },
        },
    },
    {
        id = "metalyfuria", character = "peixe", style = { es = "Heavy Metal 80s", en = "80s Heavy Metal" },
        name = { es = "Metal y Furia", en = "Metal & Fury" },
        desc = { es = "Portada de vinilo heavy metal de los 80: relámpagos en los cuernos + choque de hojas sobre lava", en = "80s heavy metal album cover: lightning across the bone horns + clashing chrome blades over lava" },
        left = {
            file = "set26_left", name = { es = "Heavy Metal: Señor del Trueno", en = "Heavy Metal: Thunder Lord" },
            fx = {
                { kind = "glow", file = "set26_left_fx1", min = 0.15, max = 0.95, period = 2.2 },
                { kind = "motes", x = 52, y = 88, w = 52, rise = 26, n = 7, size = 2.0, period = 3.8, color = { 1.00, 0.52, 0.15 } },
                { kind = "motes", x = 56, y = 24, w = 26, rise = 12, n = 5, size = 1.7, period = 2.4, color = { 0.55, 0.92, 1.00 } },
            },
        },
        right = {
            file = "set26_right", name = { es = "Heavy Metal: Furia Desatada", en = "Heavy Metal: Unleashed Fury" },
            fx = {
                { kind = "glow", file = "set26_right_fx1", min = 0.15, max = 0.95, period = 1.9 },
                { kind = "motes", x = 50, y = 88, w = 58, rise = 26, n = 7, size = 2.0, period = 3.6, color = { 1.00, 0.50, 0.14 } },
                { kind = "motes", x = 72, y = 48, w = 18, rise = 18, n = 6, size = 1.9, period = 2.5, color = { 1.00, 0.80, 0.28 } },
            },
        },
    },
}

-- Recuadro de cada pieza suelta en % de la imagen: { x, y, ancho, alto }, medido desde arriba a la izquierda
ns.PIECES = {
    set101_right_p1 = { 32.6172, 17.3828, 50, 50 },
    set102_right_p1 = { 0, 0, 100, 100 },
    set103_left_p1 = { 1.5625, 4.8828, 50, 50 },
    set103_right_p1 = { 45.3125, 0.3906, 50, 50 },
    set103_right_p2 = { -1.9531, 45.7031, 25, 25 },
    set104_left_p1 = { 25.1953, 28.7109, 25, 25 },
    set104_right_p1 = { 44.727, 34.375, 9.766, 9.766 },
    set104_right_p2 = { 44.727, 48.828, 9.766, 9.766 },
    set104_right_p3 = { 44.531, 63.086, 9.766, 9.766 },
    set106_left_p1 = { 86.5234, 57.6172, 12.5, 12.5 },
    set106_left_p2 = { 28.5156, 69.7266, 12.5, 12.5 },
    set106_left_p3 = { 88.8672, 71.6797, 12.5, 12.5 },
    set106_right_p1 = { -13.2812, -5.4688, 50, 50 },
    set106_right_p2 = { 39.0625, -2.1484, 50, 50 },
    set107_left_p2 = { -8.9844, -0.9766, 50, 50 },
    set110_left_p1 = { 79.2969, 62.6953, 25, 25 },
    set110_left_p2 = { 24.8, 66.6, 21.2, 21.2 },
    set110_left_p3 = { 64, 68.2, 18.8, 18.8 },
    set110_right_p1 = { -5.6641, 62.5, 25, 25 },
    set111_left_p1 = { -2.1484, 18.3594, 25, 25 },
    set111_left_p2 = { -3.3203, 48.4375, 25, 25 },
    set111_right_p1 = { -2.7344, 2.7344, 50, 50 },
    set111_right_p2 = { -2.7344, 2.7344, 50, 50 },
    set111_right_p3 = { -2.7344, 2.7344, 50, 50 },
    set111_right_p4 = { 78.3203, 32.2266, 12.5, 12.5 },
    set112_left_p1 = { 57.2266, 50.1953, 50, 50 },
    set112_right_p1 = { 59.375, 11.3281, 25, 25 },
    set113_left_p1 = { 41.2109, 60.5469, 25, 25 },
    set113_right_p1 = { 54.4922, 18.1641, 25, 25 },
    set113_right_p2 = { 58.7891, 31.4453, 25, 25 },
    set114_left_p1 = { 37.3047, -9.1797, 50, 50 },
    set115_left_p1 = { 8.0078, 60.1562, 25, 25 },
    set115_right_p1 = { 74.6094, 66.9922, 25, 25 },
    set116_left_p1 = { 16.9922, -9.9609, 50, 50 },
    set116_right_p1 = { -11.3281, 28.3203, 50, 50 },
    set117_left_p1 = { 45.898, 52.539, 24.023, 24.023 },
    set117_left_p2 = { 3.9062, 6.6406, 50, 50 },
    set117_right_p1 = { 30.2734, 24.2188, 50, 50 },
    set118_left_p1 = { 55.8594, 9.1797, 12.5, 12.5 },
    set118_right_p1 = { 51.5625, -4.2969, 25, 25 },
    set121_left_p1 = { 16.7969, -1.1719, 50, 50 },
    set121_right_p1 = { 0, 0, 100, 100 },
    set122_left_p1 = { 56.0547, 7.4219, 50, 50 },
    set122_right_p1 = { 65.2344, -4.4922, 25, 25 },
    set122_right_p2 = { 65.4297, 44.3359, 12.5, 12.5 },
    set123_right_p1 = { 34.7656, 3.9062, 50, 50 },
    set14_left_p1 = { 83.9844, 14.4531, 12.5, 25 },
    set14_left_p2 = { 33.5938, 12.6953, 12.5, 25 },
    set14_right_p1 = { 29.2969, 0, 25, 50 },
    set14_right_p2 = { 56.25, 64.4531, 6.25, 6.25 },
}
