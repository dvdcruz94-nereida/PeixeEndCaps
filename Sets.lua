local ADDON_NAME, ns = ...

--[[--------------------------------------------------------------------------
    DISENOS GENERICOS: los que puede usar cualquiera
    (los hechos para un personaje concreto van en Personal.lua)

    Para anadir un set:
      1. Copia las imagenes a Textures\ (setN_left.tga y setN_right.tga).
      2. Anade una entrada AL FINAL de ns.SETS. El orden importa: la posicion es
         el numero que usa el jugador en sus macros (/peixe N, /peixe izq N).
    Todo lo demas (pestanas, tarjetas, vista previa y numeros) sale de aqui.
    Una categoria sin sets no se ve; aparece sola al anadir el primero.

    Campos de un set:
      id        identificador unico, en minusculas y sin espacios (no se cambia nunca)
      category  id de una categoria de ns.CATEGORIES
      name      nombre visible        { es = "...", en = "..." }
      desc      descripcion corta     { es = "...", en = "..." }
      left / right:
        file    nombre de la imagen sin ".tga"; tambien es el id de la figura (no se cambia nunca)
        name    nombre de la figura   { es = "...", en = "..." }
        base    opcional: imagen de fondo mientras hay movimiento (sin las piezas sueltas)
        fx      opcional: lista de efectos de movimiento (ver Effects.lua)
        mirror  opcional: false si lleva texto, para que no se espeje solo al cambiar de lado

    Las posiciones de los efectos van en % de la imagen, desde arriba a la izquierda.
----------------------------------------------------------------------------]]

-- El orden de esta lista es el orden de las pestanas del panel
ns.CATEGORIES = {
    { id = "clasicos",   name = { es = "Clásicos", en = "Classic" },
        desc = { es = "Bronce y plata, como los grifos originales", en = "Bronze and silver, like the original gryphons" } },
    { id = "fantasia",   name = { es = "Fantasía", en = "Fantasy" },
        desc = { es = "Ilustración a todo color", en = "Full-color illustration" } },
    { id = "pixel",      name = { es = "Píxel art", en = "Pixel art" },
        desc = { es = "Como en las consolas de 16 bits", en = "Like on the 16-bit consoles" } },
    { id = "realistas",  name = { es = "Realistas", en = "Realistic" },
        desc = { es = "Objetos y muñecos que parecen de verdad", en = "Objects and puppets that look real" } },
    { id = "artisticos", name = { es = "Artísticos", en = "Artistic" },
        desc = { es = "Vidrieras, estampas, códices y otras técnicas de arte", en = "Stained glass, prints, manuscripts and other art techniques" } },
    { id = "comic",      name = { es = "Cómic", en = "Comic" },
        desc = { es = "Caricatura e historieta con tinta expresiva", en = "Expressive inked comic and cartoon" } },
}

ns.SETS = {
    {
        id = "escudo", category = "clasicos",
        name = { es = "Murlocs Escudo", en = "Shield Murlocs" },
        desc = { es = "Espada/escudo + Maza/escudo", en = "Sword and shield + Mace and shield" },
        left  = { file = "set1_left", name = { es = "Murloc Guardián: Espada y Escudo Redondo", en = "Murloc Guardian: Sword and Round Shield" } },
        right = { file = "set1_right", name = { es = "Murloc Guardián: Maza y Escudo Torre", en = "Murloc Guardian: Mace and Tower Shield" } },
    },
    {
        id = "furia", category = "clasicos",
        name = { es = "Murlocs Furia", en = "Fury Murlocs" },
        desc = { es = "Mandoble 2M + Doble hacha", en = "Greatsword + Dual axes" },
        left  = { file = "set2_left", name = { es = "Murloc Berserker: Mandoble a Dos Manos", en = "Murloc Berserker: Two-Handed Greatsword" } },
        right = { file = "set2_right", name = { es = "Murloc Berserker: Doble Hacha de Furia", en = "Murloc Berserker: Dual Fury Axes" } },
    },
    {
        id = "guerra", category = "clasicos",
        name = { es = "Murlocs Guerra", en = "Warlord Murlocs" },
        desc = { es = "Martillo + Tridente/cuerno", en = "Hammer + Trident and horn" },
        left  = { file = "set3_left", name = { es = "Murloc Señor de Guerra: Martillo y Corona", en = "Murloc Warlord: Hammer and Crown" } },
        right = { file = "set3_right", name = { es = "Murloc Señor de Guerra: Tridente y Cuerno", en = "Murloc Warlord: Trident and Horn" } },
    },
    {
        id = "tauren", category = "clasicos",
        name = { es = "Guerreros Tauren", en = "Tauren Warriors" },
        desc = { es = "Martillo 2M + Hacha y escudo", en = "Great hammer + Axe and shield" },
        left  = { file = "set4_left", name = { es = "Guerrero Tauren: Gran Martillo a Dos Manos", en = "Tauren Warrior: Two-Handed Great Hammer" } },
        right = { file = "set4_right", name = { es = "Guerrero Tauren: Hacha y Escudo Tribal", en = "Tauren Warrior: Axe and Tribal Shield" } },
    },
    {
        id = "orco", category = "clasicos",
        name = { es = "Guerreros Orco", en = "Orc Warriors" },
        desc = { es = "Gran hacha + Doble arma furia", en = "Greataxe + Dual-wield fury" },
        left  = { file = "set5_left", name = { es = "Guerrero Orco: Gran Hacha de Batalla", en = "Orc Warrior: Great Battle Axe" } },
        right = { file = "set5_right", name = { es = "Guerrero Orco: Espada y Hacha de Furia", en = "Orc Warrior: Fury Sword and Axe" } },
    },
    {
        id = "troll", category = "clasicos",
        name = { es = "Guerreros Troll", en = "Troll Warriors" },
        desc = { es = "Lanza/escudo vudú + Doble hacha", en = "Spear and voodoo shield + Dual axes" },
        left  = { file = "set6_left", name = { es = "Guerrero Troll: Lanza y Escudo Vudú", en = "Troll Warrior: Spear and Voodoo Shield" } },
        right = { file = "set6_right", name = { es = "Guerrero Troll: Berserker Doble Hacha", en = "Troll Warrior: Dual-Axe Berserker" } },
    },
    {
        id = "nomuerto", category = "clasicos",
        name = { es = "No-Muertos", en = "Undead" },
        desc = { es = "Mandoble 2M + Escudo ataúd y hacha", en = "Greatsword + Coffin shield and axe" },
        left  = { file = "set7_left", name = { es = "Guerrero No-Muerto: Mandoble a Dos Manos", en = "Undead Warrior: Two-Handed Greatsword" } },
        right = { file = "set7_right", name = { es = "Guerrero No-Muerto: Escudo Ataúd y Hacha", en = "Undead Warrior: Coffin Shield and Axe" } },
    },
    {
        id = "horda", category = "clasicos",
        name = { es = "Horda Guerrero", en = "Horde Crests" },
        desc = { es = "Emblema Horda con hachas, escudo y yelmo", en = "Horde emblem with axes, shield and helm" },
        left  = { file = "set8_left", name = { es = "Emblema Horda Guerrero: Hachas y Cadenas", en = "Horde Warrior Crest: Axes and Chains" } },
        right = { file = "set8_right", name = { es = "Emblema Horda Guerrero: Escudo, Yelmo y Espadas", en = "Horde Warrior Crest: Shield, Helm and Swords" } },
    },
    {
        id = "murloc_dragon", category = "clasicos",
        name = { es = "Dragones Murloc", en = "Murloc Dragons" },
        desc = { es = "Dragones clásicos montados por Murlocs Guerreros", en = "Classic dragons ridden by Murloc Warriors" },
        left  = { file = "set9_left", name = { es = "Dragón Clásico: Murloc Jinete con Espada", en = "Classic Dragon: Murloc Rider with Sword" } },
        right = { file = "set9_right", name = { es = "Dragón Clásico: Murloc con Hacha y Escudo", en = "Classic Dragon: Murloc with Axe and Shield" } },
    },
    {
        id = "ogro", category = "clasicos",
        name = { es = "Ogros Guerreros", en = "Ogre Warriors" },
        desc = { es = "Ogro con gran maza + Ogro gladiador de dos cabezas", en = "Ogre with great mace + Two-headed ogre gladiator" },
        left  = { file = "set10_left", name = { es = "Ogro Guerrero: Señor de Guerra con Maza de Pinchos", en = "Ogre Warrior: Warlord with Spiked Mace" } },
        right = { file = "set10_right", name = { es = "Ogro Guerrero: Gladiador de Dos Cabezas", en = "Ogre Warrior: Two-Headed Gladiator" } },
    },
    {
        id = "lobos", category = "clasicos",
        name = { es = "Lobos de Guerra", en = "War Wolves" },
        desc = { es = "Bustos acorazados de lobos de guerra en bronce y plata", en = "Armored war wolf busts in bronze and silver" },
        left  = { file = "set11_left", name = { es = "Lobo de Guerra: Busto Acorazado Encadenado", en = "War Wolf: Chained Armored Bust" } },
        right = { file = "set11_right", name = { es = "Lobo de Guerra: Busto Rugiente con Barda", en = "War Wolf: Roaring Barded Bust" } },
    },
    {
        id = "caminocadaver", category = "fantasia",
        name = { es = "Camino al Cadáver", en = "Corpse Run" },
        desc = { es = "Fantasma con farolillo espectral + Ángel de la Resurrección", en = "Lantern-bearing ghost + Mystical Spirit Healer" },
        left  = {
            file = "set27_left",
            name = { es = "Fantasma: Camino al Cadáver con Farolillo", en = "Ghost: Lantern Corpse Run" },
            fx = {
                { kind = "glow", file = "set27_left_fx1", min = 0.25, max = 0.85, period = 2.6 },
                { kind = "motes", x = 34, y = 78, w = 44, rise = 45, n = 5, size = 4.5, period = 3.8, color = { 0.35, 0.96, 0.92 } },
            },
        },
        right = {
            file = "set27_right",
            name = { es = "Ángel de la Resurrección: Espíritu del Cementerio", en = "Spirit Healer: Graveyard Angel" },
            fx = {
                { kind = "glow", file = "set27_right_fx1", min = 0.30, max = 0.90, period = 3.0 },
                { kind = "motes", x = 50, y = 84, w = 68, rise = 55, n = 6, size = 4.2, period = 4.2, color = { 0.55, 0.94, 1.00 } },
            },
        },
    },
    {
        id = "tiempoesoro", category = "comic",
        name = { es = "¡El Tiempo es Oro!", en = "Time Is Money!" },
        desc = { es = "Goblin banquero mordiendo moneda + Mercader con cofre del tesoro", en = "Coin-biting goblin banker + Treasure-juggling goblin merchant" },
        left  = {
            file = "set28_left",
            name = { es = "Goblin Banquero: Mordiendo el Oro", en = "Goblin Banker: Biting the Gold" },
            fx = {
                { kind = "glow", file = "set28_left_fx1", min = 0.12, max = 0.62, period = 2.1 },
                { kind = "motes", x = 46, y = 86, w = 54, rise = 24, n = 5, size = 4.6, period = 2.4, color = { 1.00, 0.88, 0.30 } },
            },
        },
        right = {
            file = "set28_right",
            name = { es = "Goblin Mercader: Lluvia de Monedas", en = "Goblin Merchant: Rain of Coins" },
            fx = {
                { kind = "glow", file = "set28_right_fx1", min = 0.12, max = 0.65, period = 2.0 },
                { kind = "motes", x = 64, y = 76, w = 40, rise = 28, n = 5, size = 4.6, period = 2.3, color = { 1.00, 0.90, 0.35 } },
            },
        },
    },
    {
        id = "descansoposada", category = "artisticos",
        name = { es = "Descanso en la Posada", en = "Rested at the Inn" },
        desc = { es = "Tauren dormilón con vela + Murloc con peluche y ZZZ animadas", en = "Sleepy Tauren with candle + Plush-hugging Murloc with animated ZZZ" },
        left  = {
            file = "set29_left",
            name = { es = "Tauren Descansado: Siesta con Vela (ZZZ)", en = "Rested Tauren: Candlelight Nap (ZZZ)" },
            fx = {
                { kind = "glow", file = "set29_left_fx1", min = 0.30, max = 0.85, period = 1.9 },
                { kind = "motes", file = "fx_zeta", blend = "BLEND", x = 31, y = 40, w = 10, rise = 28, n = 3, size = 6.5, period = 4.5, color = { 0.65, 0.88, 1.00 } },
                { kind = "motes", x = 21, y = 70, w = 6, rise = 16, n = 2, size = 3.2, period = 3.2, color = { 1.00, 0.82, 0.40 } },
            },
        },
        right = {
            file = "set29_right",
            name = { es = "Murloc Descansado: Siesta con Peluche (ZZZ)", en = "Rested Murloc: Plush-Fish Nap (ZZZ)" },
            fx = {
                { kind = "glow", file = "set29_right_fx1", min = 0.30, max = 0.85, period = 2.1 },
                { kind = "motes", file = "fx_zeta", blend = "BLEND", x = 64, y = 44, w = 10, rise = 28, n = 3, size = 6.5, period = 4.8, color = { 0.65, 0.88, 1.00 } },
                { kind = "motes", x = 76, y = 66, w = 8, rise = 15, n = 2, size = 3.2, period = 3.4, color = { 1.00, 0.80, 0.38 } },
            },
        },
    },
}
