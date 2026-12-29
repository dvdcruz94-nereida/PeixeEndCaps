# PeixeEndCaps — Guía de Handoff para Antigravity

> **Cómo usar este archivo con Antigravity:**
> Abre la carpeta `PeixeEndCaps` como workspace en Antigravity y escribe:
> *"Lee `ANTIGRAVITY_HANDOFF.md` para ponerte al día con el proyecto y ayúdame a [añadir el Set 6 de Guerreros Troll / modificar X / añadir una nueva función]."*

---

## 1. Resumen del proyecto

**PeixeEndCaps** (v1.2.0) es un addon para **World of Warcraft: Forever** (cliente `1.60.1`, `## Interface: 16001`) que reemplaza los adornos laterales clásicos (grifos/wyverns) de la barra de acción primaria por estatuas de guerreros esculpidas en **plata/peltre y bronce envejecido** siguiendo la estética clásica de la UI de WoW.

### Funcionalidades actuales
- **5 sets completos (10 ilustraciones individuales sin bordes laterales verticales):**
  1. **Set 1 — Murlocs: Guardianes de Escudo** (`set1_left.tga`, `set1_right.tga`)
  2. **Set 2 — Murlocs: Berserkers de Furia** (`set2_left.tga`, `set2_right.tga`)
  3. **Set 3 — Murlocs: Señores de la Guerra** (`set3_left.tga`, `set3_right.tga`)
  4. **Set 4 — Guerreros Tauren** (`set4_left.tga`, `set4_right.tga`)
  5. **Set 5 — Guerreros Orco** (`set5_left.tga`, `set5_right.tga`)
- **Combinación libre 10×10:** se puede elegir **cualquiera de las ilustraciones** de forma independiente en el lado izquierdo o en el derecho (incluso repetir la misma en ambos lados).
- **Espejado automático inteligente (`ns:ShouldFlipArtwork`):** si una textura nativa izquierda se coloca en el lado derecho (o viceversa), se voltea horizontalmente de forma automática para mirar hacia afuera de forma simétrica y mantenerse pegada al borde de la barra sin huecos. Los checkboxes manuales invierten ese espejado si el usuario quiere.
- **Panel visual in-game (`/peixe`, `/pec`, `/peixeendcaps`)** y registro en **Esc → Opciones → AddOns → PeixeEndCaps**, con:
  - Tarjetas visuales de sets rápidos (cuadrícula 3×2).
  - Miniaturas clicables por lado (Izquierda / Derecha) con tooltips y botón «Igualar ambos (Izq.)».
  - Botones para volver al arte de Blizzard (`default`) u ocultar ambos laterales (`hidden`).
  - Sliders en tiempo real: **Escala** (`40%–200%`), **Opacidad** (`10%–100%`), **Separación X** (`-100..+100 px`), **Altura Y** (`-100..+100 px`).
  - Opciones: voltear izquierda/derecha, mostrar aunque el arte de barra esté oculto en Modo Edición (`forceShow`), y perfil por cuenta (`PeixeEndCapsDB`) o por personaje (`PeixeEndCapsCharDB`).

---

## 2. Estructura de archivos

```text
PeixeEndCaps/
├── PeixeEndCaps.toc         # Metadatos del addon (Interface: 16001 para WoW Forever)
├── Core.lua                 # Registro de artworks/sets, hooks zero-taint, posicionamiento y comandos /peixe
├── Options.lua              # Panel de opciones standalone movible + integración en Esc -> Opciones -> AddOns
├── README.md                # Instrucciones de instalación y comandos para el usuario final
├── ANTIGRAVITY_HANDOFF.md   # Este documento de contexto para continuar con Antigravity
└── Textures/
    ├── set1_left.tga        # Murloc Espada y Escudo Redondo (512x512 RGBA TGA)
    ├── set1_right.tga       # Murloc Maza y Escudo Torre
    ├── set2_left.tga        # Murloc Mandoble 2M
    ├── set2_right.tga       # Murloc Doble Hacha
    ├── set3_left.tga        # Murloc Martillo y Corona
    ├── set3_right.tga       # Murloc Tridente y Cuerno
    ├── set4_left.tga        # Tauren Gran Martillo 2M
    ├── set4_right.tga       # Tauren Hacha y Escudo Tribal
    ├── set5_left.tga        # Orco Gran Hacha
    └── set5_right.tga       # Orco Espada y Hacha de Furia
```

---

## 3. Detalles técnicos clave (¡no romper!)

1. **Compatibilidad con WoW Forever (`1.60.1`) y detección automática de EndCaps (`Core.lua`):**
   - `ns:DetectBlizzEndCaps()` busca en orden de prioridad:
     1. `MainActionBar.EndCaps` (`LeftEndCap`, `RightEndCap`) — Edit Mode moderno / Forever.
     2. `MainMenuBar.EndCaps` (`LeftEndCap`, `RightEndCap`) — Variante Dragonflight / Forever.
     3. `MainMenuBarArtFrame` (`LeftEndCap`, `RightEndCap`).
     4. `MainMenuBarLeftEndCap` / `MainMenuBarRightEndCap` — Clásico.
   - Si el arte de la barra está oculto en Modo Edición (o se marca `forceShow`), hace respaldo anclando a `ActionButton1` y `ActionButton12`.
2. **Cero taint en combate:**
   - **Nunca** llamar a `:Hide()` sobre las texturas/frames protegidos de Blizzard. En su lugar se usa `:SetAlpha(0)` sobre las regiones `LeftEndCap`/`RightEndCap` junto a `hooksecurefunc` (`SetAlpha`, `Show`, `SetAtlas`, `UpdateEndCaps`, `UpdateGridLayout`) con guardia de reentrada `isAdjustingBlizz`.
3. **Plantillas UI obsoletas en clientes modernos (11.x / 12.x / Forever):**
   - `OptionsSliderTemplate` fue eliminada en clientes modernos. Por eso `CreateStyledSlider` en `Options.lua` construye un `Slider` plano sin heredar plantillas obsoletas. Mantener ese enfoque.
   - Para el registro en opciones de Blizzard se usa `Settings.RegisterCanvasLayoutCategory` con respaldo a `InterfaceOptions_AddCategory`.
4. **Anclaje desde la base:**
   - Los frames custom se anclan por `BOTTOMRIGHT` (izquierda) y `BOTTOMLEFT` (derecha) para que al cambiar la escala las estatuas crezcan **hacia arriba** desde la barra y nunca se hundan fuera de pantalla.

---

## 4. Tarea pendiente inmediata: Añadir el Set 6 (Guerreros Troll)

Quedó pendiente únicamente el **Set 6 — Guerreros Troll** (por límite temporal de cuota de generación de imágenes). Para añadirlo (o añadir cualquier otro set futuro):

### Paso A: Generar las 2 ilustraciones (`set6_left` y `set6_right`)
Usa exactamente estos prompts con el generador de imágenes para mantener 100% la coherencia visual (misma paleta bronce/plata, **sin bordes laterales verticales**, solo pedestal horizontal abajo, fondo verde `#00FF00` plano):

- **Prompt `set6_left` (Troll Guerrero — Lanza/Glaive y Escudo Tribal):**
  > Generate a single 1:1 square World of Warcraft classic UI action bar LEFT end-cap ornamental sculpture asset.
  > Subject: A fierce Jungle Troll Warrior sculpted as an ornate pewter-silver and antiqued bronze metallic relief statue — matching the exact weathered metallic silver-and-bronze color palette, relief shading, and hand-painted Blizzard Warcraft HUD sculpture aesthetic of the classic WoW action bar gryphon/wyvern end-caps.
  > Pose & Gear (Set 6 Left - Jungle Troll Spear & Tribal Warshield Warrior): Standing firmly atop a flat, straight horizontal carved bronze-and-silver Warcraft scrollwork pedestal along the bottom edge ONLY (STRICTLY NO vertical side walls, NO vertical border pillars, NO picture frame around the sides — ONLY a flat horizontal bottom pedestal). Crouching and lunging dynamically toward the LEFT side of the frame. The lean, muscular Warcraft Jungle Troll warrior has long curved lower tusks, wild spiky mohawk crest, long pointed ears, tribal skull-and-tusk bronze-trimmed warrior shoulder pauldrons, armored bracers, and bare clawed troll feet (two toes forward) braced on the pedestal. One hand thrusts a long barbed war-spear/glaive forward to the left, and the other arm braces a rugged notched tribal bronze-and-iron warshield carved with a voodoo mask motif.
  > Framing & Style: Full Troll warrior + spear + shield + flat horizontal pedestal completely contained inside the square frame with clean margin on all edges; nothing cut off. Classic Blizzard hand-painted 2D/2.5D UI metallic relief sculpture, ONLY pewter silver steel and aged warm bronze/gold trim (zero green or blue skin or bright colors).
  > Background: Completely flat, solid, uniform pure bright chroma-key green (#00FF00) background with ZERO gradients, ZERO lighting on background, ZERO drop shadow, ZERO vignette, crisp sharp outer edges.

- **Prompt `set6_right` (Troll Berserker — Doble Hacha de Guerra):**
  > Generate a single 1:1 square World of Warcraft classic UI action bar RIGHT end-cap ornamental sculpture asset.
  > Subject: A fierce Jungle Troll Berserker Warrior sculpted as an ornate pewter-silver and antiqued bronze metallic relief statue — matching the exact weathered metallic silver-and-bronze color palette, relief shading, and hand-painted Blizzard Warcraft HUD sculpture aesthetic of the classic WoW action bar gryphon/wyvern end-caps.
  > Pose & Gear (Set 6 Right - Jungle Troll Dual Battleaxes Berserker): Standing firmly atop a flat, straight horizontal carved bronze-and-silver Warcraft scrollwork pedestal along the bottom edge ONLY (STRICTLY NO vertical side walls, NO vertical border pillars, NO picture frame around the sides — ONLY a flat horizontal bottom pedestal). Lunging aggressively toward the RIGHT side of the frame. The lean, muscular Warcraft Jungle Troll warrior has tall spiked mohawk crest, long curved tusks roaring fiercely, pointed ears, tribal tusk-and-bronze plate shoulder pauldrons, armored bracers, and bare clawed troll feet braced on the pedestal. It dual-wields two jagged tribal troll war-axes — one raised high overhead ready to strike and the other swung forward toward the right.
  > Framing & Style: Full Troll warrior + both axes + flat horizontal pedestal completely contained inside the square frame with clean margin on all edges; nothing cut off. Classic Blizzard hand-painted 2D/2.5D UI metallic relief sculpture, ONLY pewter silver steel and aged warm bronze/gold trim (zero green or blue skin or bright colors).
  > Background: Completely flat, solid, uniform pure bright chroma-key green (#00FF00) background with ZERO gradients, ZERO lighting on background, ZERO drop shadow, ZERO vignette, crisp sharp outer edges.

### Paso B: Convertir las imágenes a `.tga` compatibles con WoW
Especificación obligatoria de las texturas de `PeixeEndCaps`:
- **Tamaño:** `512×512` px (potencia de 2).
- **Formato:** `.tga` sin comprimir de **32 bits BGRA** (tipo 2, byte descriptor `0x28` = 8 bits alfa + origen superior-izquierdo, tamaño exacto `1,048,594` bytes).
- **Chroma-key + despill:** eliminar `#00FF00`, des-premultiplicar bordes y neutralizar cualquier reflejo verde (`g <= max(r, b) + 0.012`), rellenando el RGB de píxeles con `alpha == 0` a `(22, 20, 18)` para que los mipmaps de WoW no generen halos.
- **Alineación en el lienzo 512×512 (margen 10 px):**
  - `*_left.tga`: alineado **abajo-derecha** (`BOTTOMRIGHT`) para pegarse al borde izquierdo de la barra.
  - `*_right.tga`: alineado **abajo-izquierda** (`BOTTOMLEFT`) para pegarse al borde derecho de la barra.

Script de Python de referencia (requiere `pillow` y `numpy`):

```python
import struct
import numpy as np
from PIL import Image

def convert_to_wow_tga(src_path: str, out_tga: str, side: str, size: int = 512, margin: int = 10):
    arr = np.asarray(Image.open(src_path).convert("RGB"), dtype=np.float32) / 255.0
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]

    max_rb = np.maximum(r, b)
    green_excess = g - max_rb
    alpha = 1.0 - np.clip((green_excess - 0.06) / (0.28 - 0.06), 0.0, 1.0)
    alpha = np.where(alpha < 0.03, 0.0, alpha)

    safe_a = np.maximum(alpha, 0.08)
    is_edge = (alpha > 0.0) & (alpha < 0.995)
    r_out = np.where(is_edge, np.clip(r / safe_a, 0.0, 1.0), r)
    b_out = np.where(is_edge, np.clip(b / safe_a, 0.0, 1.0), b)
    g_out = np.where(is_edge, np.clip((g - (1.0 - alpha)) / safe_a, 0.0, 1.0), g)

    g_despill = np.minimum(g_out, np.maximum(r_out, b_out) + 0.012)
    g_out = np.where(green_excess > 0.015, g_despill, g_out)

    r_out = np.where(alpha <= 0.0, 22.0 / 255.0, r_out)
    g_out = np.where(alpha <= 0.0, 20.0 / 255.0, g_out)
    b_out = np.where(alpha <= 0.0, 18.0 / 255.0, b_out)

    rgba = np.stack([
        np.clip(r_out * 255.0, 0, 255).astype(np.uint8),
        np.clip(g_out * 255.0, 0, 255).astype(np.uint8),
        np.clip(b_out * 255.0, 0, 255).astype(np.uint8),
        np.clip(alpha * 255.0, 0, 255).astype(np.uint8),
    ], axis=-1)
    img = Image.fromarray(rgba, mode="RGBA")

    ys, xs = np.where(rgba[:, :, 3] > 20)
    cropped = img.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    cw, ch = cropped.size
    scale = min((size - 2 * margin) / cw, (size - 2 * margin) / ch)
    resized = cropped.resize((int(round(cw * scale)), int(round(ch * scale))), Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", (size, size), (22, 20, 18, 0))
    py = size - margin - resized.height
    px = (size - margin - resized.width) if side == "left" else margin
    canvas.paste(resized, (px, py), resized)

    out_rgba = np.asarray(canvas, dtype=np.uint8)
    bgra = out_rgba[:, :, [2, 1, 0, 3]]
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, size, size, 32, 0x28)
    with open(out_tga, "wb") as f:
        f.write(header)
        f.write(bgra.tobytes())
```

### Paso C: Registrar el Set 6 en Lua
1. En **`Core.lua`**:
   - Añadir `set6_left` y `set6_right` al final de `ns.ARTWORKS`.
   - Añadir el preset `{ id = "troll", name = "Guerreros Troll", leftId = "set6_left", rightId = "set6_right", ... }` a `ns.PRESETS` (encaja automáticamente en el hueco 6 de la cuadrícula 3×2 de tarjetas).
   - Añadir `elseif cmd == "6" or cmd == "troll" then ns:SelectPreset("troll") ...` en `SlashCmdList["PEIXEENDCAPS"]`.
2. En **`Options.lua`**:
   - En `CreateSideArtworkPicker`, cambiar `cols = 5`, `tileSize = 44`, `tileGap = 5` por **`cols = 6`, `tileSize = 38`, `tileGap = 4`** (`6*38 + 5*4 = 248 px`, cabe exactamente en las dos columnas de 12 miniaturas sin ensanchar la ventana de `574 px`).
   - Actualizar el texto de ayuda al pie (`/peixe 1..6 | /peixe izq/der/ambos 1..12`).
3. En **`PeixeEndCaps.toc`** y **`Core.lua`**: subir `Version` a `1.3.0`.

---

## 5. Pruebas y depuración en WoW Forever

- Copiar la carpeta `PeixeEndCaps/` en `World of Warcraft\_forever_\Interface\AddOns\PeixeEndCaps`.
- Comandos útiles:
  - `/peixe` — Abre el panel de opciones.
  - `/peixe debug` — Imprime en chat qué marco Blizzard detectó (`MainActionBar.EndCaps`, `MainMenuBar.EndCaps`, etc.) y si está visible.
  - `/reload` — Recarga el código Lua. *(Nota: si se sustituye un `.tga` existente con el mismo nombre mientras el juego está abierto, WoW cachea texturas y requiere reiniciar el cliente completo para ver el cambio).*
