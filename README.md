# PeixeEndCaps

Addon para **World of Warcraft: Forever** (`1.60.1`) que cambia los adornos laterales clásicos (grifos/wyverns) de la barra de acción primaria por **20 sets (40 adornos)** en **5 estilos distintos**, combinables libremente en cualquier lado.

## Diseños incluidos (20 sets / 40 ilustraciones)

### Clásicos — bronce y plata, como los grifos originales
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

### Fantasía — ilustración a todo color
12. **Luz y Sombra**: Sacerdote troll sanador con el sol en la mano (Izq.) / El mismo sacerdote en Forma de las Sombras (Der.).
13. **Los dos loas**: Serpiente emplumada del amanecer (Izq.) / Cuervo murciélago de la noche (Der.).

### Píxel art — como en las consolas de 16 bits
14. **Antes y después**: Sanador con el maná a tope al empezar el combate (Izq.) / El mismo sanador al terminarlo (Der.).

### Realistas — objetos y muñecos que parecen de verdad
15. **OOM**: Letrero de neón de un troll agotado (Izq.) / Letrero de neón de un frasco vacío (Der.).
16. **El gran robo del maná**: Troll de plastilina apurando la última gota (Izq.) / Murloc de plastilina que se escapa con el maná (Der.).

### Artísticos — vidriera, estampa japonesa, códice medieval y marionetas
17. **El santo troll**: Vidriera del santo de la Luz (Izq.) / Vidriera del santo de las Sombras (Der.).
18. **La gran ola de maná**: Estampa japonesa de un troll surfista (Izq.) / Carpa gigante con colmillos de troll (Der.).
19. **Torneo de caracoles**: Santo troll de códice medieval montado en un caracol (Izq.) / Murloc caballero en el suyo (Der.).
20. **Teatro de sombras**: Marioneta javanesa del sol (Izq.) / Marioneta javanesa del eclipse (Der.).

Permite **combinar cualquiera de las 40 ilustraciones en el lado izquierdo o derecho**, aunque sean de estilos distintos (incluso repetir la misma en ambos lados con espejado automático), restaurar los adornos originales de Blizzard u ocultarlos por completo.

## Movimiento suave

Los sets del 12 al 20 están vivos: laten luces, suben chispas y burbujas, cae una gota, parpadea el neón, flotan los cristales de maná… Se apaga con la casilla **Movimiento suave** del panel o con `/peixe movimiento`. Los clásicos son imágenes fijas.

## Instalación en WoW Forever

1. Copia la carpeta **`PeixeEndCaps`** completa dentro de tu carpeta de addons de WoW Forever, normalmente:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\PeixeEndCaps
   ```
2. **Reinicia el juego por completo.** Con `/reload` no basta cuando una versión trae imágenes nuevas.

## Uso y comandos

- `/peixe` (o `/pec` o `/peixeendcaps`) — Abre el panel de configuración visual (también en **Esc → Opciones → AddOns → PeixeEndCaps**).
- `/peixe 1..20` (o `escudo`, `furia`, `guerra`, `tauren`, `orco`, `troll`, `nomuerto`, `horda`, `dragon`, `ogro`, `lobos`, `luz`, `loas`, `pixel`, `neon`, `plastilina`, `vidriera`, `ola`, `caracoles`, `marionetas`) — Aplica un set predefinido.
- `/peixe izq <1-40>` — Elige cualquiera de los 40 adornos para la izquierda.
- `/peixe der <1-40>` — Elige cualquiera de los 40 adornos para la derecha.
- `/peixe ambos <1-40>` — Coloca el mismo adorno en ambos lados (espejado automáticamente).
- `/peixe default` — Restaura los adornos originales de Blizzard.
- `/peixe ocultar` — Oculta los adornos laterales.
- `/peixe movimiento` — Enciende o apaga el movimiento suave.
- `/peixe reset` — Restablece la escala, posición y opacidad por defecto.
- `/peixe debug` — Muestra qué marco de barra detectó el addon.
