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
}
