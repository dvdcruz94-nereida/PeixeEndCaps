# PeixeEndCaps

Addon para **World of Warcraft: Forever** (`1.60.1`) que reemplaza los adornos laterales clásicos (grifos/wyverns) de la barra de acción primaria por **11 sets (22 adornos esculpidos en bronce y plata)** combinables libremente en cualquier lado.

## Diseños incluidos (11 sets / 22 ilustraciones)

1. **Murlocs — Guardianes de Escudo**: Espada ancha y escudo redondo (Izq.) / Maza con púas y escudo torre (Der.).
2. **Murlocs — Berserkers de Furia**: Mandoble a dos manos con runas (Izq.) / Doble hacha de guerra (Der.).
3. **Murlocs — Señores de la Guerra**: Martillo de guerra y corona (Izq.) / Tridente y cuerno de batalla (Der.).
4. **Guerreros Tauren**: Gran martillo de guerra a dos manos (Izq.) / Hacha de batalla y escudo tribal (Der.).
5. **Guerreros Orco**: Gran hacha de batalla (Izq.) / Espada y hacha de furia a dos armas (Der.).
6. **Guerreros Troll**: Lanza y escudo vudú (Izq.) / Berserker con doble hacha (Der.).
7. **Guerreros No-Muerto**: Mandoble a dos manos (Izq.) / Escudo ataúd con calavera y hacha (Der.).
8. **Horda Guerrero**: Emblema de la Horda con hachas cruzadas y cadenas (Izq.) / Escudo de la Horda con yelmo y espadas (Der.).
9. **Dragones Murloc**: Dragón clásico con Murloc jinete y espada (Izq.) / Dragón clásico con Murloc jinete con hacha y escudo (Der.).
10. **Ogros Guerreros**: Señor de guerra ogro con gran maza de pinchos (Izq.) / Ogro gladiador de dos cabezas con hacha y escudo (Der.).
11. **Lobos de Guerra**: Bustos acorazados de lobos de guerra en bronce y plata.

Permite **combinar cualquiera de las 22 ilustraciones en el lado izquierdo o derecho** (incluso repetir la misma en ambos lados con espejado automático), restaurar los adornos originales de Blizzard u ocultarlos por completo.

## Instalación en WoW Forever

1. Copia la carpeta **`PeixeEndCaps`** completa dentro de tu carpeta de addons de WoW Forever, normalmente:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\PeixeEndCaps
   ```
2. Reinicia el juego o escribe `/reload`.

## Uso y comandos

- `/peixe` (o `/pec` o `/peixeendcaps`) — Abre el panel de configuración visual (también en **Esc → Opciones → AddOns → PeixeEndCaps**).
- `/peixe 1..11` (o `escudo`, `furia`, `guerra`, `tauren`, `orco`, `troll`, `nomuerto`, `horda`, `dragon`, `ogro`, `lobos`) — Aplica un set predefinido.
- `/peixe izq <1-22>` — Elige cualquiera de los 22 adornos para la izquierda.
- `/peixe der <1-22>` — Elige cualquiera de los 22 adornos para la derecha.
- `/peixe ambos <1-22>` — Coloca el mismo adorno en ambos lados (espejado automáticamente).
- `/peixe default` — Restaura los adornos originales de Blizzard.
- `/peixe ocultar` — Oculta los adornos laterales.
- `/peixe reset` — Restablece la escala, posición y opacidad por defecto.
- `/peixe debug` — Muestra qué marco de barra detectó el addon.
