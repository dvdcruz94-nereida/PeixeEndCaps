# PeixeEndCaps — Guía de Handoff para Antigravity

> **Cómo usar este archivo con Antigravity:**
> Abre la carpeta `PeixeEndCaps` como workspace en Antigravity y escribe:
> *"Haz `git pull`, lee `ANTIGRAVITY_HANDOFF.md` para ponerte al día con el proyecto y ayúdame a [añadir un nuevo set / modificar X / mejorar Y]."*

---

## 1. Resumen del proyecto

**PeixeEndCaps** (v1.5.1) es un addon para **World of Warcraft: Forever** (cliente `1.60.1`, `## Interface: 16001`) que cambia los adornos laterales clásicos (grifos/wyverns) de la barra de acción primaria por **20 sets (40 ilustraciones)** repartidos en **5 categorías de estilo**.

- **Repositorio GitHub:** https://github.com/dvdcruz94-nereida/PeixeEndCaps (rama `main`).
- **Colaboramos dos personas:** haz siempre `git pull` antes de tocar nada y otra vez antes de `git push`.

### Archivos

| Archivo | Qué contiene |
|---|---|
| `Sets.lua` | **El registro de diseños.** Categorías y sets. Para añadir un diseño solo se toca este archivo. |
| `Effects.lua` | Motor de movimiento suave (luces, chispas, gotas, piezas que flotan, neón). |
| `Core.lua` | Detección de la barra, colocación, configuración guardada y comandos `/peixe`. |
| `Options.lua` | Panel con una pestaña por categoría, más la entrada en Esc → Opciones → AddOns. |
| `Textures/` | `setN_left.tga` y `setN_right.tga` (512×512) más las capas de efectos (`_fx1`, `_off`, `_p1`…). |

### Categorías y sets

| Categoría (`id`) | Sets |
|---|---|
| Clásicos (`clasicos`) | 1–11: Murlocs Escudo, Murlocs Furia, Murlocs Guerra, Tauren, Orco, Troll, No-Muertos, Horda, Dragones Murloc, Ogros, Lobos |
| Fantasía (`fantasia`) | 12 Luz y Sombra · 13 Los dos loas |
| Píxel art (`pixel`) | 14 Antes y después |
| Realistas (`realistas`) | 15 OOM (neón) · 16 El gran robo del maná (plastilina) |
| Artísticos (`artisticos`) | 17 El santo troll (vidriera) · 18 La gran ola de maná (estampa japonesa) · 19 Torneo de caracoles (códice medieval) · 20 Teatro de sombras (marionetas) |

### Funcionalidades del addon
- **Combinación libre 40×40:** cualquier diseño en la izquierda o en la derecha, aunque sean de categorías distintas.
- **Espejado automático (`ns:ShouldFlipArtwork`):** al poner un diseño nativo izquierdo en la derecha (o viceversa), se espeja para mirar hacia afuera y pegarse a la barra. Los diseños con texto llevan `mirror = false` (si no, «OOM» se lee «MOO»).
- **Movimiento suave**, con casilla en el panel y `/peixe movimiento`.
- **Panel (`/peixe`)**: una pestaña por categoría. Las tarjetas y miniaturas cambian de tamaño según cuántos sets haya, y con más de 12 en una categoría salen flechas de página. No hay que recolocar nada al añadir sets.
- **Los diseños no llevan comando con nombre**, a propósito: se eligen en el panel. Para macros queda el número (`/peixe 18`, `/peixe izq 23`), que sale solo del orden de `ns.SETS`.

---

## 2. Detalles técnicos clave (¡no romper!)

1. **Detección multi-versión (`Core.lua` -> `ns:DetectBlizzEndCaps`):** soporta `MainActionBar.EndCaps`, `MainMenuBar.EndCaps`, `MainMenuBarArtFrame` y `MainMenuBarLeftEndCap`/`RightEndCap`, con respaldo a `ActionButton1`/`ActionButton12`.
2. **Cero taint en combate:** nunca llamar a `:Hide()` en frames/regiones protegidas de Blizzard; usar `:SetAlpha(0)` + `hooksecurefunc` con la bandera `isAdjustingBlizz`. El movimiento solo toca texturas propias.
3. **Sin `OptionsSliderTemplate`:** eliminada en clientes modernos (11.x / 12.x / Forever). `CreateStyledSlider` en `Options.lua` construye sliders planos propios.
4. **`.gitattributes` y `.pkgmeta`:** los `.tga` están marcados como `binary` para que `core.autocrlf` nunca los corrompa; `.pkgmeta` excluye `ANTIGRAVITY_HANDOFF.md` y archivos de Git al empaquetar para CurseForge.
5. **El orden de `ns.SETS` es el número del jugador** (`/peixe 12`, `/peixe izq 23`). Los sets nuevos van **siempre al final de la lista**, sea cual sea su categoría. El `id` y el `file` de un set publicado no se cambian nunca: se guardan en la configuración de cada jugador.
6. **Orden de carga en el `.toc`:** `Sets.lua`, `Effects.lua`, `Core.lua`, `Options.lua`.

---

## 3. Cómo añadir un set nuevo

### A) Reglas de estilo (para los prompts de generación)
- **Todas las categorías:** dos figuras a juego, la izquierda mirando a la izquierda y la derecha a la derecha; base inferior plana y horizontal, que llegue hasta el lado de la barra; **sin** marcos ni columnas laterales; silueta grande y clara, porque en el juego se ve a unos 150–300 píxeles.
- **Clásicos:** paleta estrictamente **pewter-silver + antiqued bronze** (sin colores vivos ni piel verde/azul).
- **Resto de categorías:** color libre, con un estilo artístico claro y reconocible.
- **Fondo de chroma completamente plano**, sin degradados, sombras ni resplandores: verde `#00FF00` por defecto, o magenta `#FF00FF` si el dibujo lleva verdes.

### B) Conversión a `.tga` (512×512, 32-bit BGRA sin comprimir)
- Tamaño exacto `1,048,594` bytes (cabecera TGA tipo 2 + descriptor `0x28` top-left + 512×512×4 BGRA).
- Margen `10 px`: `*_left.tga` alineado a `BOTTOMRIGHT`, `*_right.tga` alineado a `BOTTOMLEFT`, los dos con la misma escala.
- En los clásicos vale el despill fuerte (`g <= max(r,b) + 0.012`). En los diseños a color **no**: borraría los verdes del dibujo. Ahí hay que limpiar solo la franja del borde.
- Píxeles transparentes con el color del borde vecino (o `(22, 20, 18)` en los clásicos) para que no salgan halos.
- Las capas de efectos pueden ser más pequeñas (256×256), siempre potencia de 2.

### C) Registro
1. Copia las imágenes a `Textures/` como `setN_left.tga` y `setN_right.tga`.
2. Añade una entrada **al final** de `ns.SETS` en `Sets.lua`:
   ```lua
   {
       id = "miset", category = "fantasia",
       name = "Mi set", desc = "Qué se ve a la izquierda + qué se ve a la derecha",
       left  = { file = "set21_left",  short = "Nombre corto", name = "Nombre largo" },
       right = { file = "set21_right", short = "Nombre corto", name = "Nombre largo" },
   },
   ```
   Las pestañas, tarjetas, miniaturas y números salen solos.
3. **Categoría nueva:** una línea más en `ns.CATEGORIES`. Las pestañas se reparten el ancho.
4. **Movimiento (opcional):** lista `fx` en `left` o `right`. Los tipos (`glow`, `flicker`, `float`, `drop`, `motes`) están explicados al principio de `Effects.lua`, y los sets 12–20 sirven de ejemplo. Las capas de luz son imágenes sobre transparente que se suman al dibujo.
5. Sube `Version` en `PeixeEndCaps.toc` y `ns.VERSION` en `Core.lua`, actualiza `README.md`, haz commit y `git push`: se publica sola (ver el apartado 4).

---

## 4. Publicación automática en CurseForge (Project ID: `1916328`)

El repositorio está conectado a CurseForge mediante `.github/workflows/release.yml` (`BigWigsMods/packager@v2`), `.pkgmeta` y `## X-Curse-Project-ID: 1916328` en `PeixeEndCaps.toc`.

- **Para publicar basta con subir el número de versión** en `PeixeEndCaps.toc` y en `Core.lua` (los dos iguales) y hacer `git push` a `main`. `.github/workflows/auto-tag.yml` ve que esa versión no tiene etiqueta, crea `vX.Y.Z` y lanza la publicación. No hace falta crear etiquetas a mano.
- Los commits que **no** cambian la versión no publican nada (para poder probar tranquilos).
- Si las dos versiones no coinciden, la ejecución falla con un aviso y no se publica.
- También sigue valiendo subir la etiqueta a mano (`git tag vX.Y.Z` y `git push origin vX.Y.Z`): no se publica dos veces.
- GitHub Actions empaquetará el `.zip` limpio (excluyendo `ANTIGRAVITY_HANDOFF.md` y archivos de Git), lo adjuntará a la Release de GitHub y lo subirá automáticamente a CurseForge usando el secreto `CF_API_KEY`.
