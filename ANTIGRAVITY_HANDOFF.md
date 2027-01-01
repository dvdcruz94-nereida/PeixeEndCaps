# PeixeEndCaps — Guía de Handoff para Antigravity

> **Cómo usar este archivo con Antigravity:**
> Abre la carpeta `PeixeEndCaps` como workspace en Antigravity y escribe:
> *"Haz `git pull`, lee `ANTIGRAVITY_HANDOFF.md` para ponerte al día con el proyecto y ayúdame a [añadir un nuevo set / modificar X / mejorar Y]."*

---

## 1. Resumen del proyecto

**PeixeEndCaps** (v2.6.0) es un addon para **World of Warcraft: Forever** (cliente `1.60.1`, `## Interface: 16001`) que cambia los grifos de los lados de la barra de acción por otras figuras. Hay **diseños genéricos** (por categorías de estilo) y **diseños personalizados** (hechos para un personaje concreto).

- **Repositorio GitHub:** https://github.com/dvdcruz94-nereida/PeixeEndCaps (rama `main`).
- **Colaboramos dos personas:** haz siempre `git pull` antes de tocar nada y otra vez antes de `git push`.

### Archivos (en el orden del `.toc`)

| Archivo | Qué contiene |
|---|---|
| `Locales.lua` | Todos los textos de la interfaz, en español e inglés. |
| `Sets.lua` | **Diseños genéricos**: categorías y sets. |
| `Personal.lua` | **Diseños personalizados**: personajes y sus sets. |
| `Effects.lua` | Motor de movimiento suave (luces, chispas, gotas, piezas que flotan, giran o se balancean, neón). |
| `Core.lua` | Registro, configuración guardada, colocación en la barra y comandos `/peixe`. |
| `Auto.lua` | Cambio automático por situación (actitud/forma/aura/sigilo de clase, especialización, montura, combate, ciudad, instancia, muerto), guardado por personaje en `PeixeEndCapsCharDB.auto`. |
| `Widgets.lua` | Piezas del panel: botones, casillas, deslizadores y textos. |
| `Mover.lua` | Modo de arrastrar las figuras con el ratón. |
| `Minimap.lua` | Botón del minimapa y menú de addons. |
| `Options.lua` | El panel: pestañas, galería, vista previa y ajustes. |
| `Textures/` | `setN_left.tga` y `setN_right.tga` (512×512), capas de efectos (`_fx1`, `_off`, `_p1`…), dibujitos sueltos para los efectos (`fx_drop`, `fx_note`, `fx_puff`, `fx_petal`, `fx_zeta`…), `icon.tga` y `ui_stage.tga`. |

### Cómo funciona
- **Pestañas:** una por categoría de `Sets.lua` que tenga algún set (las vacías no se ven y aparecen solas con el primero), **Personalizados** (lista de personajes a la izquierda) y **Automático** (reglas por personaje con botón «Usar actual» y prioridad de arriba abajo).
- **Galería:** reparte el hueco sola; cuantos menos diseños, más grandes. Si no caben, sale una barra para desplazarse. No hay que recolocar nada al añadir sets.
- **Ventana:** el contenido mide siempre 1240×780 y cambiar el tamaño cambia la escala. De serie se coloca por encima de las figuras, para verlas puestas mientras se elige.
- **Vista previa:** pasar el ratón enseña el diseño en grande y animado; el clic lo pone.
- **Ajuste por figura:** cada figura guarda su tamaño, separación, altura y volteo (`fits`). Las que no se han tocado usan `general`.
- **Espejado automático (`ns:ShouldFlip`):** una figura nativa de un lado se espeja al ponerla en el otro. Las que llevan texto usan `mirror = false` (si no, «OOM» se lee «MOO»).
- **Los diseños no llevan comando con nombre**, a propósito: se eligen en el panel. Para macros queda el número, que sale solo del orden: `/peixe 7` (genérico) y `/peixe p3` (personalizado).

---

## 2. Detalles técnicos clave (¡no romper!)

1. **Detección multi-versión (`ns:DetectBlizzEndCaps`):** soporta `MainActionBar.EndCaps`, `MainMenuBar.EndCaps`, `MainMenuBarArtFrame` y `MainMenuBarLeftEndCap`/`RightEndCap`. Si el arte de la barra está oculto en Modo Edición, las figuras se anclan a `ActionButton1`/`ActionButton12`.
2. **Cero taint en combate:** nunca llamar a `:Hide()` en frames/regiones de Blizzard; usar `:SetAlpha(0)` + `hooksecurefunc` con la bandera `isAdjustingBlizz`. Todo lo demás toca solo marcos propios. Mover con el ratón se cierra solo al entrar en combate.
3. **Sin `OptionsSliderTemplate`:** eliminada en clientes modernos. `UI.Slider` construye los suyos.
4. **`.gitattributes` y `.pkgmeta`:** los `.tga` están marcados como `binary`; `.pkgmeta` excluye `ANTIGRAVITY_HANDOFF.md` y los archivos de Git al empaquetar.
5. **El orden de `ns.SETS` y de `ns.PERSONAL_SETS` es el número del jugador.** Los sets nuevos van **siempre al final de su lista**. El `id` y el `file` de un set publicado no se cambian nunca: se guardan en la configuración de cada jugador.
6. **Configuración antigua:** `PrepareProfile` convierte la de las versiones 1.x sin mover las figuras de nadie. Si cambias lo que se guarda, conviértelo ahí también.
7. **Textos:** todo lo que ve el jugador va en `Locales.lua`, o como `{ es = "...", en = "..." }` en los sets. Nada de textos sueltos en el código.

---

## 3. Cómo añadir diseños

### A) Reglas de estilo (para los prompts de generación)
- **Siempre:** dos figuras a juego, la izquierda mirando a la izquierda y la derecha a la derecha; base inferior plana y horizontal, que llegue hasta el lado de la barra; **sin** marcos ni columnas laterales; silueta grande y clara, porque en el juego se ve a unos 150–300 píxeles.
- **Clásicos:** paleta estrictamente **pewter-silver + antiqued bronze** (sin colores vivos ni piel verde/azul).
- **Resto de categorías y personalizados:** color libre, con un estilo artístico claro y reconocible.
- **Fondo de chroma completamente plano**, sin degradados, sombras ni resplandores: verde `#00FF00` por defecto, o magenta `#FF00FF` si el dibujo lleva verdes.

### B) Conversión a `.tga` (512×512, 32-bit BGRA sin comprimir)
- Tamaño exacto `1,048,594` bytes (cabecera TGA tipo 2 + descriptor `0x28` top-left + 512×512×4 BGRA).
- Margen `10 px`: `*_left.tga` alineado a `BOTTOMRIGHT`, `*_right.tga` alineado a `BOTTOMLEFT`, los dos con la misma escala.
- En los clásicos vale el despill fuerte (`g <= max(r,b) + 0.012`). En los diseños a color **no**: borraría los verdes del dibujo. Ahí hay que limpiar solo la franja del borde.
- Píxeles transparentes con el color del borde vecino (o `(22, 20, 18)` en los clásicos) para que no salgan halos.
- Las capas de efectos pueden ser más pequeñas (256×256), siempre potencia de 2.

### C) Un set genérico
1. Copia las imágenes a `Textures/` como `setN_left.tga` y `setN_right.tga` (el siguiente número libre es el **30**; del **101** al **123** son los personalizados de la manada).
2. Añade una entrada **al final** de `ns.SETS`, en `Sets.lua`:
   ```lua
   {
       id = "miset", category = "fantasia",
       name = { es = "Mi set", en = "My set" },
       desc = { es = "Qué se ve a la izquierda + a la derecha", en = "What is on the left + on the right" },
       left  = { file = "set21_left", name = { es = "Quién: qué lleva", en = "Who: what it carries" } },
       right = { file = "set21_right", name = { es = "Quién: qué lleva", en = "Who: what it carries" } },
   },
   ```
3. **Categoría nueva:** una línea más en `ns.CATEGORIES`.

### D) Un set personalizado
1. Si el personaje es nuevo, añade una línea en `ns.CHARACTERS`, en `Personal.lua`: `{ id = "fulano", name = "Fulano" },`
2. Añade el set **al final** de `ns.PERSONAL_SETS`, igual que uno genérico pero con `character = "fulano", style = "fantasia"` en lugar de `category`. El `style` sale como etiqueta en la tarjeta: el `id` de una categoría de `Sets.lua`, o un estilo propio, `style = { es = "Fieltro", en = "Felt" }`.

### E) Movimiento (opcional)
Lista `fx` en `left` o `right`. Los tipos (`glow`, `flicker`, `float`, `drop`, `motes`, `spin`) están explicados al principio de `Effects.lua`, y los sets de `Personal.lua` sirven de ejemplo. Las capas de luz son imágenes sobre transparente que se suman al dibujo.

- **Piezas que se mueven** (`float` y `spin`): el set lleva `base = "setN_left_base"` (el dibujo sin la pieza) y la pieza aparte, con su sitio en `ns.PIECES`. `file` sigue siendo el dibujo entero: es el que se ve con el movimiento apagado.
- **`spin`** gira (ruedas, aspas) o, con `arc`, se balancea alrededor de `pivot` (colas, brazos). La pieza tiene que ser **cuadrada** y de 64, 128, 256 o 512 px justos, recortada sin reescalar: si no, se nota el corte.
- **Dos dibujos que se alternan** (un parpadeo, una bombilla): `flicker` con `blend = "BLEND"`.
- **Nieve, hojas o pétalos:** `motes` con `rise` negativo.

### F) Publicar
Sube `Version` en `PeixeEndCaps.toc` y `ns.VERSION` en `Core.lua`, actualiza `README.md`, haz commit y `git push`: se publica sola (ver el apartado 4).

---

## 4. Publicación automática en CurseForge (Project ID: `1916328`)

El repositorio está conectado a CurseForge mediante `.github/workflows/release.yml` (`BigWigsMods/packager@v2`), `.pkgmeta` y `## X-Curse-Project-ID: 1916328` en `PeixeEndCaps.toc`.

- **Para publicar basta con subir el número de versión** en `PeixeEndCaps.toc` y en `Core.lua` (los dos iguales) y hacer `git push` a `main`. `.github/workflows/auto-tag.yml` ve que esa versión no tiene etiqueta, crea `vX.Y.Z` y lanza la publicación. No hace falta crear etiquetas a mano.
- Los commits que **no** cambian la versión no publican nada (para poder probar tranquilos).
- Si las dos versiones no coinciden, la ejecución falla con un aviso y no se publica.
- También sigue valiendo subir la etiqueta a mano (`git tag vX.Y.Z` y `git push origin vX.Y.Z`): no se publica dos veces.
- GitHub Actions empaquetará el `.zip` limpio (excluyendo `ANTIGRAVITY_HANDOFF.md` y archivos de Git), lo adjuntará a la Release de GitHub y lo subirá automáticamente a CurseForge usando el secreto `CF_API_KEY`.
