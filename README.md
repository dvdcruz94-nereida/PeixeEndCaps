# PeixeEndCaps

Addon para **World of Warcraft: Forever** (`1.60.1`) que reemplaza los adornos laterales clásicos (grifos/wyverns) de la barra de acción primaria por **Guerreros** esculpidos en bronce y plata, todos combinables libremente en cualquier lado.

## Diseños incluidos (5 sets / 10 ilustraciones individuales)

1. **Murlocs — Guardianes de Escudo**: Espada ancha y escudo redondo (izquierda) / Maza con púas y escudo torre (derecha).
2. **Murlocs — Berserkers de Furia**: Mandoble a dos manos con runas (izquierda) / Doble hacha de guerra (derecha).
3. **Murlocs — Señores de la Guerra**: Martillo de guerra y corona (izquierda) / Tridente y cuerno de batalla (derecha).
4. **Guerreros Tauren**: Gran martillo de guerra a dos manos (izquierda) / Hacha de batalla y escudo tribal (derecha).
5. **Guerreros Orco**: Gran hacha de batalla (izquierda) / Espada y hacha de furia a dos armas (derecha).

Permite **combinar cualquiera de las 10 ilustraciones en el lado izquierdo o derecho** (incluso repetir la misma en ambos lados con espejado automático), restaurar los adornos originales de Blizzard u ocultarlos por completo.

## Instalación en WoW Forever

1. Copia la carpeta **`PeixeEndCaps`** completa dentro de tu carpeta de addons de WoW Forever, normalmente:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\PeixeEndCaps
   ```
2. Reinicia el juego o escribe `/reload`.

## Uso y comandos

- `/peixe` (o `/pec` o `/peixeendcaps`) — Abre el panel de configuración visual (también en **Esc → Opciones → AddOns → PeixeEndCaps**).
- `/peixe 1..5` (o `escudo`, `furia`, `guerra`, `tauren`, `orco`) — Aplica un set predefinido.
- `/peixe izq <1-10>` — Elige cualquiera de los 10 guerreros para la izquierda.
- `/peixe der <1-10>` — Elige cualquiera de los 10 guerreros para la derecha.
- `/peixe ambos <1-10>` — Coloca el mismo guerrero en ambos lados (espejado automáticamente).
- `/peixe default` — Restaura los adornos originales de Blizzard.
- `/peixe ocultar` — Oculta los adornos laterales.
- `/peixe reset` — Restablece la escala, posición y opacidad por defecto.
- `/peixe debug` — Muestra qué marco de barra detectó el addon.
