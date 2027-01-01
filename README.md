# PeixeEndCaps

Addon para **World of Warcraft: Forever** (`1.60.1`) que cambia los grifos de los lados de la barra de acción por otras figuras. Escribe **`/peixe`** y elige.

*[English below](#english)*

## Qué puedes hacer

- **Elegir viendo el resultado.** Al pasar el ratón por un diseño, se ve en grande y con movimiento antes de ponerlo.
- **Combinar a tu gusto.** Pon un set completo o una figura distinta en cada lado.
- **Colocarlas donde quieras.** Con los deslizadores o arrastrándolas con el ratón sobre la barra. Cada figura recuerda su tamaño y su posición.
- **Cambio automático por situación.** En la pestaña **Automático** puedes asignar diseños distintos para cada actitud/forma/sigilo/aura de tu clase, especialización (Spec 1 / Spec 2), montura, combate, ciudad, banda, mazmorra, PvP o muerto.
- **Volver a los grifos de Blizzard**, o no llevar nada, con un clic.

## Diseños

**Clásicos** (11 sets): estatuas de bronce y plata, como los grifos originales. Murlocs (con escudo, de furia y señores de la guerra), tauren, orcos, trolls, no-muertos, emblemas de la Horda, dragones con jinete murloc, ogros y lobos de guerra.

**Temáticos animados** (3 sets genéricos nuevos en sus propias pestañas):
- **Fantasía:** Camino al Cadáver (fantasma con farolillo espectral + Ángel de la Resurrección, ideal para el modo automático de Muerto/Fantasma).
- **Cómic:** ¡El Tiempo es Oro! (goblin banquero mordiendo moneda + mercader con cofre del tesoro).
- **Artísticos:** Descanso en la Posada (tauren dormilón + murloc con peluche en acuarela cálida, con **ZZZ** flotantes animadas — ideal para el modo automático de Ciudad/Descansando).

**Personalizados**: diseños hechos para un personaje concreto, que puede usar cualquiera. Se elige primero el personaje.

- **Nonteño Maná** (9 sets, todos con movimiento): Luz y Sombra, Los dos loas, Antes y después, OOM, El gran robo del maná, El santo troll, La gran ola de maná, Torneo de caracoles y Teatro de sombras.
- **Peixe** (6 sets, todos con movimiento): Guardia del Bastión (pintura épica), Noche de Raid (cómic), Cuento de Papel (diorama de papel recortado 3D), Tótem de Peixe (madera tiki tallada y pintada a mano), Furia Urbana (street art estilo Spider-Verse) y Metal y Furia (portada heavy metal de los 80).
- **La manada** (23 sets para 13 personajes, todos con movimiento y cada uno con su propio estilo: fieltro, porcelana, papel recortado, tapiz, cartel de cine…):
  - Chosalove Iv: Barra libre y Noventa vidas
  - Croca Apedra: ¿Hombre o toro? y Hibernando
  - Cunca Dalvarinho: El cocinero de la Horda y Nos vemos en primavera
  - Echenique Bocaseca: Conduce él y Otro huso horario
  - Foguete Nocú: Propulsión trasera
  - Koldo Elhumilde: Un gnomo me robó la bici
  - Manteka Deburra: Doce horas de clics y El submarinista
  - Porco Jönes: Agua para beber y Somos lo que comemos
  - Tito Ethel: Me salgo y El chamán risueño
  - Tori Biano: El cuco
  - Toxo Docarallo: Doctor en peleas y El violín más pequeño del mundo
  - Valamir Tenebra: De acampada y El cruzado sin mandíbula
  - Xabaril Sengrelo: Tres, dos, uno… y El jabalí sigue vivo

## Instalación

1. Copia la carpeta **`PeixeEndCaps`** completa en la carpeta de addons:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\PeixeEndCaps
   ```
2. Abre el juego. Si ya lo tenías abierto, basta con escribir `/reload`.

## Cómo se abre

Con **`/peixe`** (o `/pec`), con el **botón del minimapa** o desde **Esc → Opciones → AddOns**. El botón del minimapa se puede mover arrastrándolo, y ocultar desde el panel.

El panel se mueve arrastrándolo y cambia de tamaño desde su esquina inferior derecha. Recuerda las dos cosas; con doble clic en la esquina vuelve al tamaño de serie.

### Otros comandos

| Comando | Qué hace |
|---|---|
| `/peixe mover` | Arrastrar las figuras con el ratón |
| `/peixe auto` | Enciende o apaga el cambio automático de este personaje |
| `/peixe default` | Vuelven las figuras de Blizzard |
| `/peixe ocultar` | Sin figuras |
| `/peixe movimiento` | Enciende o apaga el movimiento suave |
| `/peixe minimapa` | Muestra u oculta el botón del minimapa |
| `/peixe reset` | Todo vuelve a los valores de fábrica |

### Para macros

Cada diseño tiene un número, que sale en el panel al pasar el ratón por encima. Los personalizados llevan una `p` delante.

- `/peixe 7` o `/peixe p3` — Pone un set.
- `/peixe izq 5`, `/peixe der p4` o `/peixe ambos 9` — Pone una figura a la izquierda, a la derecha o en los dos lados.

---

## English

Addon for **World of Warcraft: Forever** that replaces the gryphons at the ends of the action bar with other figures. Type **`/peixe`** and choose.

- **See it before you use it**: hover a design to see it large and animated.
- **Mix freely**: a full set, or a different figure on each side.
- **Put them where you want**: with the sliders or by dragging them on the bar. Each figure remembers its size and position.
- **Automatic switching**: in the **Auto** tab, assign different figures per class stance/form/stealth/aura, specialization, mount, combat, resting, raid, dungeon, PvP, or dead/ghost.
- **Classic** (11 bronze and silver sets), **Animated Generic Sets** (3 new full-color sets across **Fantasy**, **Comic** and **Artistic**: Corpse Run ghost & Spirit Healer, Time Is Money greedy goblins, and Rested at the Inn with animated floating ZZZ), and **Custom** (38 animated sets made for 15 specific characters, which anyone can use).

Open it with `/peixe`, the **minimap button** (which you can hide) or **Esc → Options → AddOns**. Drag the panel to move it and its bottom right corner to resize it. Other commands: `/peixe move | auto | default | hide | motion | minimap | reset`. For macros, use the number shown in the panel: `/peixe 7`, `/peixe p3`, `/peixe left 5`, `/peixe right p4`, `/peixe both 9`.

The addon is in Spanish on Spanish clients and in English on every other one.
