# PeixeEndCaps — Guía de Handoff para Antigravity

> **Cómo usar este archivo con Antigravity:**
> Abre la carpeta `PeixeEndCaps` como workspace en Antigravity y escribe:
> *"Haz `git pull`, lee `ANTIGRAVITY_HANDOFF.md` para ponerte al día con el proyecto y ayúdame a [añadir un nuevo set / modificar X / mejorar Y]."*

---

## 1. Resumen del proyecto

**PeixeEndCaps** (v1.3.0) es un addon para **World of Warcraft: Forever** (cliente `1.60.1`, `## Interface: 16001`) que reemplaza los adornos laterales clásicos (grifos/wyverns) de la barra de acción primaria por **11 sets (22 estatuas individuales)** esculpidas en **plata/peltre y bronce envejecido** siguiendo la estética clásica de la UI de WoW.

- **Repositorio GitHub:** https://github.com/dvdcruz94-nereida/PeixeEndCaps (rama `main`).

### Sets actuales (11 sets / 22 texturas `.tga` de 512×512 RGBA sin bordes verticales)
1. **Murlocs — Guardianes de Escudo** (`set1_left.tga`, `set1_right.tga`)
2. **Murlocs — Berserkers de Furia** (`set2_left.tga`, `set2_right.tga`)
3. **Murlocs — Señores de la Guerra** (`set3_left.tga`, `set3_right.tga`)
4. **Guerreros Tauren** (`set4_left.tga`, `set4_right.tga`)
5. **Guerreros Orco** (`set5_left.tga`, `set5_right.tga`)
6. **Guerreros Troll** (`set6_left.tga`, `set6_right.tga`)
7. **Guerreros No-Muerto** (`set7_left.tga`, `set7_right.tga`)
8. **Horda Guerrero (Emblemas)** (`set8_left.tga`, `set8_right.tga`)
9. **Dragones Clásicos con Murloc Jinete** (`set9_left.tga`, `set9_right.tga`)
10. **Ogros Guerreros** (`set10_left.tga`, `set10_right.tga`)
11. **Lobos de Guerra (Bustos acorazados)** (`set11_left.tga`, `set11_right.tga`)

### Funcionalidades del addon
- **Combinación libre 22×22:** cualquiera de los 22 diseños se puede poner en la izquierda o en la derecha (incluso repetir el mismo en ambos lados).
- **Espejado automático (`ns:ShouldFlipArtwork`):** al poner un diseño nativo izquierdo en la derecha (o viceversa), se espeja automáticamente para mirar hacia afuera y pegarse al borde de la barra sin huecos.
- **Panel visual (`/peixe`, `/pec`, `/peixeendcaps`)** y **Esc → Opciones → AddOns → PeixeEndCaps**:
  - Cuadrícula **4×3** de sets rápidos (hasta 12 sets sin cambiar tamaño de ventana `620×676`).
  - Dos cuadrículas **8×3** de miniaturas clicables (hasta 24 diseños por lado).
  - Sliders de **Escala**, **Opacidad**, **Separación X**, **Altura Y**, checkboxes de volteo manual, soporte cuando el arte está oculto en Modo Edición (`forceShow`) y perfil por cuenta o por personaje.

---

## 2. Detalles técnicos clave (¡no romper!)

1. **Detección multi-versión (`Core.lua` -> `ns:DetectBlizzEndCaps`):** soporta `MainActionBar.EndCaps`, `MainMenuBar.EndCaps`, `MainMenuBarArtFrame` y `MainMenuBarLeftEndCap`/`RightEndCap`, con respaldo a `ActionButton1`/`ActionButton12`.
2. **Cero taint en combate:** nunca llamar a `:Hide()` en frames/regiones protegidas de Blizzard; usar `:SetAlpha(0)` + `hooksecurefunc` con la bandera `isAdjustingBlizz`.
3. **Sin `OptionsSliderTemplate`:** eliminada en clientes modernos (11.x / 12.x / Forever). `CreateStyledSlider` en `Options.lua` construye sliders planos propios.
4. **`.gitattributes` y `.pkgmeta`:** los `.tga` están marcados como `binary` en `.gitattributes` para que `core.autocrlf` nunca los corrompa; `.pkgmeta` excluye `ANTIGRAVITY_HANDOFF.md` y archivos de Git al empaquetar para CurseForge.

---

## 3. Cómo añadir nuevos sets en el futuro

### A) Reglas de estilo visual (para prompts de generación)
- Paleta estrictamente **pewter-silver + antiqued bronze** (sin colores vivos ni piel verde/azul).
- Solo **pedestal horizontal inferior** esculpido estilo Warcraft (**SIN** bordes/marcos laterales verticales).
- Fondo **verde chroma `#00FF00` completamente plano**, sin degradados ni sombras.

### B) Especificación de conversión a `.tga` (512×512, 32-bit BGRA sin comprimir)
- Tamaño exacto `1,048,594` bytes (cabecera TGA tipo 2 + descriptor `0x28` top-left + 512×512×4 BGRA).
- Chroma-key `#00FF00` con despill (`g <= max(r,b) + 0.012`), píxeles transparentes con RGB `(22, 20, 18)` para mipmaps limpios.
- Margen `10 px`: `*_left.tga` alineado a `BOTTOMRIGHT`, `*_right.tga` alineado a `BOTTOMLEFT`.

### C) Registro en Lua
- Añadir `setN_left` y `setN_right` a `ns.ARTWORKS` en `Core.lua`.
- Añadir el set a `ns.PRESETS` y su alias a `SLASH_ALIASES` en `Core.lua`.
- *(Nota: la cuadrícula de `Options.lua` soporta automáticamente hasta **12 sets / 24 diseños** sin cambiar ningún tamaño; a partir del set 13 habría que añadir paginación o un `ScrollFrame`).*
- Subir `Version` en `PeixeEndCaps.toc` y `Core.lua`, actualizar `README.md`, hacer commit y `git push`.

---

## 4. Publicación automática en CurseForge (Project ID: `1916328`)

El repositorio está conectado a CurseForge mediante `.github/workflows/release.yml` (`BigWigsMods/packager@v2`), `.pkgmeta` y `## X-Curse-Project-ID: 1916328` en `PeixeEndCaps.toc`.

- Los commits normales a `main` **no** publican nada en CurseForge (para poder probar tranquilos).
- Para publicar una nueva versión a todos los jugadores:
  ```powershell
  git tag v1.3.0
  git push origin v1.3.0
  ```
  *(O crear una Release desde GitHub con el tag `vX.Y.Z`.)*
- GitHub Actions empaquetará el `.zip` limpio (excluyendo `ANTIGRAVITY_HANDOFF.md` y archivos de Git), lo adjuntará a la Release de GitHub y lo subirá automáticamente a CurseForge usando el secreto `CF_API_KEY`.
