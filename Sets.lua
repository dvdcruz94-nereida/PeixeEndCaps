local ADDON_NAME, ns = ...

--[[--------------------------------------------------------------------------
    REGISTRO DE DISENOS

    Para anadir un set nuevo basta con tocar este archivo:
      1. Copia las imagenes a Textures\ (setN_left.tga y setN_right.tga).
      2. Anade una entrada AL FINAL de ns.SETS. El orden importa: la posicion es
         el numero que usa el jugador (/peixe N, /peixe izq N).
    Todo lo demas (pestanas, tarjetas, miniaturas, comandos) sale de aqui.

    Campos de un set:
      id        identificador unico, en minusculas y sin espacios (no se cambia nunca)
      category  id de una categoria de ns.CATEGORIES
      name      nombre visible
      desc      texto del tooltip
      aliases   otras palabras para el comando /peixe (sin acentos)
      left / right:
        file    nombre de la imagen sin ".tga"; tambien es el id del diseno
        short   nombre corto (panel)
        name    nombre largo (tooltip y chat)
        base    opcional: imagen de fondo mientras hay movimiento (sin las piezas sueltas)
        fx      opcional: lista de efectos de movimiento (ver Effects.lua)
        mirror  opcional: false si lleva texto, para que no se espeje solo al cambiar de lado

    Las posiciones de los efectos van en % de la imagen, desde arriba a la izquierda.
----------------------------------------------------------------------------]]

-- El orden de esta lista es el orden de las pestanas del panel
ns.CATEGORIES = {
    { id = "clasicos",   name = "Clásicos",   desc = "Bronce y plata, como los grifos originales" },
    { id = "fantasia",   name = "Fantasía",   desc = "Ilustración a todo color" },
    { id = "pixel",      name = "Píxel art",  desc = "Como en las consolas de 16 bits" },
    { id = "realistas",  name = "Realistas",  desc = "Objetos y muñecos que parecen de verdad" },
    { id = "artisticos", name = "Artísticos", desc = "Vidriera, estampa japonesa, códice medieval, marionetas…" },
}

ns.SETS = {
    ---------------------------------------------------------------- Clasicos
    {
        id = "escudo", category = "clasicos",
        name = "Murlocs Escudo", desc = "Espada/escudo + Maza/escudo",
        left  = { file = "set1_left",  short = "Murloc: Espada y Escudo", name = "Murloc Guardián: Espada y Escudo Redondo" },
        right = { file = "set1_right", short = "Murloc: Maza y Escudo",   name = "Murloc Guardián: Maza y Escudo Torre" },
    },
    {
        id = "furia", category = "clasicos", aliases = { "berserker" },
        name = "Murlocs Furia", desc = "Mandoble 2M + Doble hacha",
        left  = { file = "set2_left",  short = "Murloc: Mandoble 2M", name = "Murloc Berserker: Mandoble a Dos Manos" },
        right = { file = "set2_right", short = "Murloc: Doble Hacha", name = "Murloc Berserker: Doble Hacha de Furia" },
    },
    {
        id = "guerra", category = "clasicos", aliases = { "warlord" },
        name = "Murlocs Guerra", desc = "Martillo + Tridente/cuerno",
        left  = { file = "set3_left",  short = "Murloc: Martillo", name = "Murloc Señor de Guerra: Martillo y Corona" },
        right = { file = "set3_right", short = "Murloc: Tridente", name = "Murloc Señor de Guerra: Tridente y Cuerno" },
    },
    {
        id = "tauren", category = "clasicos",
        name = "Guerreros Tauren", desc = "Martillo 2M + Hacha y escudo",
        left  = { file = "set4_left",  short = "Tauren: Martillo 2M",     name = "Guerrero Tauren: Gran Martillo a Dos Manos" },
        right = { file = "set4_right", short = "Tauren: Hacha y Escudo", name = "Guerrero Tauren: Hacha y Escudo Tribal" },
    },
    {
        id = "orco", category = "clasicos", aliases = { "orc" },
        name = "Guerreros Orco", desc = "Gran hacha + Doble arma furia",
        left  = { file = "set5_left",  short = "Orco: Gran Hacha",       name = "Guerrero Orco: Gran Hacha de Batalla" },
        right = { file = "set5_right", short = "Orco: Furia Doble Arma", name = "Guerrero Orco: Espada y Hacha de Furia" },
    },
    {
        id = "troll", category = "clasicos",
        name = "Guerreros Troll", desc = "Lanza/escudo vudú + Doble hacha",
        left  = { file = "set6_left",  short = "Troll: Lanza y Escudo", name = "Guerrero Troll: Lanza y Escudo Vudú" },
        right = { file = "set6_right", short = "Troll: Doble Hacha",    name = "Guerrero Troll: Berserker Doble Hacha" },
    },
    {
        id = "nomuerto", category = "clasicos", aliases = { "undead", "forsaken" },
        name = "No-Muertos", desc = "Mandoble 2M + Escudo ataúd y hacha",
        left  = { file = "set7_left",  short = "No-Muerto: Mandoble",     name = "Guerrero No-Muerto: Mandoble a Dos Manos" },
        right = { file = "set7_right", short = "No-Muerto: Escudo Ataúd", name = "Guerrero No-Muerto: Escudo Ataúd y Hacha" },
    },
    {
        id = "horda", category = "clasicos", aliases = { "horde" },
        name = "Horda Guerrero", desc = "Emblema Horda con hachas, escudo y yelmo",
        left  = { file = "set8_left",  short = "Horda: Hachas Cruzadas",  name = "Emblema Horda Guerrero: Hachas y Cadenas" },
        right = { file = "set8_right", short = "Horda: Escudo y Espadas", name = "Emblema Horda Guerrero: Escudo, Yelmo y Espadas" },
    },
    {
        id = "murloc_dragon", category = "clasicos", aliases = { "dragon" },
        name = "Dragones Murloc", desc = "Dragones clásicos montados por Murlocs Guerreros",
        left  = { file = "set9_left",  short = "Dragón Murloc: Espada", name = "Dragón Clásico con Murloc Jinete (Espada)" },
        right = { file = "set9_right", short = "Dragón Murloc: Hacha",  name = "Dragón Clásico con Murloc Jinete (Hacha y Escudo)" },
    },
    {
        id = "ogro", category = "clasicos", aliases = { "ogre" },
        name = "Ogros Guerreros", desc = "Ogro con gran maza + Ogro gladiador de dos cabezas",
        left  = { file = "set10_left",  short = "Ogro: Gran Maza 2M", name = "Ogro Guerrero: Señor de Guerra con Maza de Pinchos" },
        right = { file = "set10_right", short = "Ogro Dos Cabezas",   name = "Ogro Guerrero: Gladiador de Dos Cabezas" },
    },
    {
        id = "lobos", category = "clasicos", aliases = { "lobo", "wolf" },
        name = "Lobos de Guerra", desc = "Bustos acorazados de lobos de guerra en bronce y plata",
        left  = { file = "set11_left",  short = "Lobo: Collar Pinchos",    name = "Lobo de Guerra: Busto Acorazado Encadenado" },
        right = { file = "set11_right", short = "Lobo: Aullido de Guerra", name = "Lobo de Guerra: Busto Rugiente con Barda" },
    },

    ---------------------------------------------------------------- Fantasia
    {
        id = "luzysombra", category = "fantasia", aliases = { "luz", "sombra", "sacerdote" },
        name = "Luz y Sombra", desc = "Las dos caras de un sacerdote troll: sanador de la Luz + Forma de las Sombras",
        left = {
            file = "set12_left", short = "Sacerdote: Luz", name = "Sacerdote Troll: Sanador de la Luz",
            fx = {
                { kind = "glow", file = "set12_left_fx2", min = 0.00, max = 0.45, period = 5.0 },
                { kind = "glow", file = "set12_left_fx1", min = 0.15, max = 0.85, period = 2.6 },
                { kind = "motes", x = 40, y = 24, w = 15, rise = 20, n = 7, size = 2.6, period = 3.8, color = { 1.00, 0.80, 0.35 } },
            },
        },
        right = {
            file = "set12_right", short = "Sacerdote: Sombra", name = "Sacerdote Troll: Forma de las Sombras",
            fx = {
                { kind = "glow", file = "set12_right_fx2", min = 0.05, max = 0.60, period = 5.0 },
                { kind = "glow", file = "set12_right_fx1", min = 0.15, max = 0.90, period = 2.1 },
                { kind = "motes", x = 32, y = 84, w = 56, rise = 26, n = 9, size = 2.4, period = 4.8, color = { 0.66, 0.38, 1.00 } },
            },
        },
    },
    {
        id = "loas", category = "fantasia", aliases = { "loa" },
        name = "Los dos loas", desc = "Serpiente emplumada del amanecer + Cuervo murciélago de la noche",
        left = {
            file = "set13_left", short = "Loa del Amanecer", name = "Loa del Amanecer: Serpiente Emplumada",
            fx = {
                { kind = "glow", file = "set13_left_fx1", min = 0.00, max = 0.50, period = 6.0 },
                { kind = "motes", x = 58, y = 56, w = 66, rise = 34, n = 9, size = 2.4, period = 5.2, color = { 1.00, 0.84, 0.45 } },
            },
        },
        right = {
            file = "set13_right", short = "Loa de la Noche", name = "Loa de la Noche: Cuervo Murciélago",
            fx = {
                { kind = "glow", file = "set13_right_fx1", min = 0.15, max = 1.00, period = 2.4 },
                { kind = "motes", x = 42, y = 66, w = 66, rise = 34, n = 9, size = 2.4, period = 5.2, color = { 0.62, 0.38, 0.95 } },
            },
        },
    },

    ---------------------------------------------------------------- Pixel art
    {
        id = "antesydespues", category = "pixel", aliases = { "pixel", "antes", "despues" },
        name = "Antes y después", desc = "Un sanador al empezar el combate + el mismo sanador al terminarlo",
        left = {
            file = "set14_left", base = "set14_left_base", short = "Píxel: Con maná", name = "Sanador Troll: Maná a Tope",
            fx = {
                { kind = "float", file = "set14_left_p0", dy = 0.9, period = 5.0, step = true },
                { kind = "float", file = "set14_left_p1", box = "set14_left_p1", dy = 1.8, period = 3.4, phase = 0.30, step = true },
                { kind = "float", file = "set14_left_p2", box = "set14_left_p2", dy = 1.8, period = 3.0, phase = 0.75, step = true },
                { kind = "motes", file = "fx_pixel", x = 65, y = 84, w = 40, rise = 14, n = 6, size = 0.9, period = 3.4, step = true, color = { 0.40, 0.78, 1.00 } },
            },
        },
        right = {
            file = "set14_right", base = "set14_right_base", short = "Píxel: Sin maná", name = "Sanador Troll: Sin Maná",
            fx = {
                { kind = "float", file = "set14_right_p1", box = "set14_right_p1", dx = 0.6, dy = 1.0, period = 4.2, min = 0.72, max = 1.00, step = true },
                { kind = "drop", file = "set14_right_p2", box = "set14_right_p2", fall = 15, period = 3.2, step = true },
            },
        },
    },

    ---------------------------------------------------------------- Realistas
    {
        id = "oom", category = "realistas", aliases = { "neon" },
        name = "OOM", desc = "Letreros de neón de una taberna para sanadores sin maná",
        left = {
            file = "set15_left", short = "Neón: Troll", name = "Letrero de Neón: Troll Agotado",
            fx = {
                { kind = "glow", file = "set15_left_fx1", min = 0.35, max = 0.75, period = 3.6 },
            },
        },
        right = {
            file = "set15_right", mirror = false, short = "Neón: OOM", name = "Letrero de Neón: Frasco Vacío (OOM)",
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
        id = "robomana", category = "realistas", aliases = { "robo", "plastilina" },
        name = "El gran robo del maná", desc = "Muñecos de plastilina: troll sediento + murloc ladrón de maná",
        left = {
            file = "set16_left", short = "Plastilina: Troll", name = "Plastilina: Troll y la Última Gota",
            fx = {
                { kind = "drop", file = "fx_drop", x = 47.6, y = 27.0, size = 3.4, fall = 17, period = 3.4, color = { 0.36, 0.78, 0.95 } },
            },
        },
        right = {
            file = "set16_right", short = "Plastilina: Murloc", name = "Plastilina: Murloc Ladrón de Maná",
            fx = {
                { kind = "glow", file = "set16_right_fx1", min = 0.00, max = 0.55, period = 3.0 },
                { kind = "motes", x = 58, y = 66, w = 11, rise = 9, n = 5, size = 1.7, period = 2.6, color = { 0.80, 0.95, 1.00 } },
            },
        },
    },

    ---------------------------------------------------------------- Artisticos
    {
        id = "santotroll", category = "artisticos", aliases = { "santo", "vidriera" },
        name = "El santo troll", desc = "Vidrieras góticas: santo de la Luz + santo de las Sombras",
        left = {
            file = "set17_left", short = "Vidriera: Luz", name = "Vidriera: Santo de la Luz",
            fx = {
                { kind = "glow", file = "set17_left_fx1", min = 0.00, max = 0.75, period = 4.8 },
            },
        },
        right = {
            file = "set17_right", short = "Vidriera: Sombra", name = "Vidriera: Santo de las Sombras",
            fx = {
                { kind = "glow", file = "set17_right_fx1", min = 0.00, max = 0.85, period = 4.8 },
                { kind = "glow", file = "set17_right_fx2", min = 0.10, max = 1.00, period = 2.2 },
            },
        },
    },
    {
        id = "granola", category = "artisticos", aliases = { "ola", "japon", "surf" },
        name = "La gran ola de maná", desc = "Estampa japonesa: troll surfista + carpa con colmillos de troll",
        left = {
            file = "set18_left", short = "Ola: Troll Surfista", name = "Gran Ola de Maná: Troll Surfista",
            fx = {
                { kind = "glow", file = "set18_left_fx1", min = 0.00, max = 0.85, period = 4.6, phase = 0.00 },
                { kind = "glow", file = "set18_left_fx2", min = 0.00, max = 0.85, period = 4.6, phase = 0.67 },
                { kind = "glow", file = "set18_left_fx3", min = 0.00, max = 0.85, period = 4.6, phase = 0.33 },
                { kind = "motes", x = 55, y = 80, w = 66, rise = 16, n = 8, size = 1.7, period = 3.6, color = { 0.90, 0.96, 1.00 } },
            },
        },
        right = {
            file = "set18_right", short = "Ola: Carpa Troll", name = "Gran Ola de Maná: Carpa con Colmillos",
            fx = {
                { kind = "glow", file = "set18_right_fx1", min = 0.00, max = 0.85, period = 4.6, phase = 0.00 },
                { kind = "glow", file = "set18_right_fx2", min = 0.00, max = 0.85, period = 4.6, phase = 0.67 },
                { kind = "glow", file = "set18_right_fx3", min = 0.00, max = 0.85, period = 4.6, phase = 0.33 },
                { kind = "motes", x = 45, y = 80, w = 66, rise = 16, n = 8, size = 1.7, period = 3.6, color = { 0.90, 0.96, 1.00 } },
            },
        },
    },
    {
        id = "caracoles", category = "artisticos", aliases = { "caracol", "codice" },
        name = "Torneo de caracoles", desc = "Códice medieval: santo troll en caracol + murloc caballero en caracol",
        left = {
            file = "set19_left", short = "Códice: Santo Troll", name = "Códice Medieval: Santo Troll en Caracol",
            fx = {
                { kind = "glow", file = "set19_left_fx1", min = 0.00, max = 0.60, period = 5.0 },
                { kind = "glow", file = "set19_left_fx2", min = 0.10, max = 0.95, period = 2.6 },
            },
        },
        right = {
            file = "set19_right", short = "Códice: Murloc", name = "Códice Medieval: Murloc Caballero en Caracol",
            fx = {
                { kind = "glow", file = "set19_right_fx1", min = 0.00, max = 0.80, period = 2.6 },
                { kind = "motes", x = 58.5, y = 51, w = 7, rise = 6, n = 4, size = 1.3, period = 2.4, color = { 0.75, 0.90, 1.00 } },
            },
        },
    },
    {
        id = "marionetas", category = "artisticos", aliases = { "marioneta", "teatro" },
        name = "Teatro de sombras", desc = "Marionetas javanesas: marioneta del sol + marioneta del eclipse",
        left = {
            file = "set20_left", short = "Marioneta: Sol", name = "Teatro de Sombras: Marioneta del Sol",
            fx = {
                { kind = "glow", file = "set20_left_fx1", min = 0.10, max = 0.85, period = 3.0 },
                { kind = "motes", x = 29.5, y = 28, w = 15, rise = 17, n = 6, size = 2.2, period = 3.8, color = { 1.00, 0.82, 0.42 } },
            },
        },
        right = {
            file = "set20_right", short = "Marioneta: Eclipse", name = "Teatro de Sombras: Marioneta del Eclipse",
            fx = {
                { kind = "glow", file = "set20_right_fx2", min = 0.00, max = 0.70, period = 5.2 },
                { kind = "glow", file = "set20_right_fx1", min = 0.10, max = 0.95, period = 1.9 },
                { kind = "motes", x = 46.5, y = 21, w = 8, rise = 14, n = 5, size = 1.8, period = 3.0, color = { 0.72, 0.42, 1.00 } },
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
