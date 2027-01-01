local ADDON_NAME, ns = ...

-- Textos del addon en espanol e ingles. El idioma sale del cliente: espanol si el juego
-- esta en espanol, ingles en cualquier otro caso.
local locale = GetLocale()
ns.LANG = (locale == "esES" or locale == "esMX") and "es" or "en"

-- Texto de un campo { es = "...", en = "..." } (o de una cadena normal, igual en los dos idiomas)
function ns.T(value)
    if type(value) == "table" then
        return value[ns.LANG] or value.en or value.es
    end
    return value
end

local TEXT = {
    -- Panel
    TAB_PERSONAL      = { es = "Personalizados", en = "Custom" },
    TAB_PERSONAL_DESC = { es = "Hechos para un personaje concreto. Los puede usar cualquiera.", en = "Designs made for a specific character. Anyone can use them." },
    TAB_AUTO          = { es = "Automático", en = "Auto" },
    TAB_AUTO_DESC     = { es = "Cambia los adornos según tu actitud, forma, especialización, montura o combate.", en = "Switches end-caps automatically by stance, form, spec, mount, or combat." },
    PICK_SET          = { es = "Set completo", en = "Full set" },
    PICK_LEFT         = { es = "Solo izquierda", en = "Left only" },
    PICK_RIGHT        = { es = "Solo derecha", en = "Right only" },
    PICK_SET_TIP      = { es = "Cada tarjeta pone las dos figuras del set.", en = "Each card sets both figures of the set." },
    PICK_LEFT_TIP     = { es = "Elige una figura suelta para el lado izquierdo. La derecha no cambia.", en = "Pick a single figure for the left side. The right one stays." },
    PICK_RIGHT_TIP    = { es = "Elige una figura suelta para el lado derecho. La izquierda no cambia.", en = "Pick a single figure for the right side. The left one stays." },
    NOW               = { es = "Puesto ahora", en = "In use" },
    PREVIEW           = { es = "Vista previa", en = "Preview" },
    PREVIEW_HINT      = { es = "Pasa el ratón por un diseño para verlo aquí. Haz clic para ponerlo.", en = "Hover a design to see it here. Click to use it." },
    MIXED             = { es = "Combinación propia", en = "Your own mix" },
    MOTION_TAG        = { es = "Con movimiento", en = "Animated" },
    FLIP              = { es = "Voltear", en = "Flip" },
    FLIP_TIP          = { es = "Hace que esta figura mire hacia el otro lado.", en = "Makes this figure face the other way." },
    MACRO             = { es = "Para macros: %s", en = "For macros: %s" },
    CLICK_SET         = { es = "Clic: poner el set", en = "Click: use this set" },
    CLICK_LEFT        = { es = "Clic: poner a la izquierda", en = "Click: put on the left" },
    CLICK_RIGHT       = { es = "Clic: poner a la derecha", en = "Click: put on the right" },

    RESIZE            = { es = "Cambiar el tamaño", en = "Resize" },
    RESIZE_TIP        = { es = "Arrastra esta esquina. Doble clic: tamaño y sitio de serie.", en = "Drag this corner. Double-click: default size and place." },

    SHOW_TITLE        = { es = "En la barra", en = "On the bar" },
    SHOW_MINE         = { es = "Mis figuras", en = "My figures" },
    SHOW_BLIZZARD     = { es = "Las de Blizzard", en = "Blizzard's" },
    SHOW_NONE         = { es = "Ninguna", en = "None" },

    FIT_TITLE         = { es = "Tamaño y posición", en = "Size and position" },
    FIT_BOTH          = { es = "Las dos", en = "Both" },
    FIT_LEFT          = { es = "Izquierda", en = "Left" },
    FIT_RIGHT         = { es = "Derecha", en = "Right" },
    FIT_TIP           = { es = "Cada figura recuerda su tamaño y su posición.", en = "Each figure remembers its own size and position." },
    SCALE             = { es = "Tamaño", en = "Size" },
    OFFSET_X          = { es = "Separación", en = "Distance" },
    OFFSET_Y          = { es = "Altura", en = "Height" },
    ALPHA             = { es = "Opacidad", en = "Opacity" },
    ALPHA_TIP         = { es = "Es la misma para todas las figuras.", en = "Shared by every figure." },
    SLIDER_TIP        = { es = "Rueda del ratón o botones: paso fino.", en = "Mouse wheel or buttons: fine steps." },
    MOVE              = { es = "Mover con el ratón", en = "Move with the mouse" },
    MOVE_TIP          = { es = "Cierra el panel un momento para arrastrar las figuras sobre la barra.", en = "Closes the panel for a moment so you can drag the figures on the bar." },
    FIT_RESET         = { es = "Restablecer", en = "Reset" },
    FIT_RESET_TIP     = { es = "Devuelve estas figuras a su tamaño y posición de fábrica.", en = "Puts these figures back to their factory size and position." },
    FIT_ALL           = { es = "Usar en todas", en = "Use for all" },
    FIT_ALL_TIP       = { es = "Copia este tamaño y esta posición a todas las figuras, y borra lo que hubieras ajustado en las demás.", en = "Copies this size and position to every figure, replacing any adjustment you made to the others." },
    FIT_ALL_DONE      = { es = "Todas las figuras usan ahora este tamaño y esta posición.", en = "Every figure now uses this size and position." },

    OPTIONS_TITLE     = { es = "Opciones", en = "Options" },
    OPT_MOTION        = { es = "Movimiento suave", en = "Soft motion" },
    OPT_MOTION_TIP    = { es = "Luces, chispas y piezas que flotan, en los diseños que lo tienen.", en = "Lights, sparks and floating parts, in the designs that have them." },
    OPT_MINIMAP       = { es = "Botón en el minimapa", en = "Minimap button" },
    OPT_MINIMAP_TIP   = { es = "Si lo ocultas, el panel se abre con /peixe.", en = "If you hide it, open the panel with /peixe." },
    OPT_CHAR          = { es = "Ajustes solo para este personaje", en = "Settings only for this character" },
    OPT_CHAR_TIP      = { es = "Este personaje tendrá sus propias figuras y ajustes, sin cambiar los demás.", en = "This character gets its own figures and settings, without changing the others." },

    -- Cambio automatico
    AUTO_ENABLE       = { es = "Activar cambio automático (solo este personaje)", en = "Enable automatic switching (this character)" },
    AUTO_ENABLE_TIP   = { es = "Cambia tus figuras automáticamente según las reglas de abajo, sin tocar tu diseño base.", en = "Automatically switches your figures based on the rules below without overwriting your base design." },
    AUTO_HINT         = { es = "Prioridad de arriba abajo. Elige un diseño en el panel y pulsa «Usar actual» en la situación que quieras.", en = "Priority runs top to bottom. Pick a design in the panel and click 'Use current' on any situation." },
    AUTO_USE_CURRENT  = { es = "Usar actual", en = "Use current" },
    AUTO_USE_TIP      = { es = "Guarda en esta situación la combinación que tienes elegida ahora en el panel.", en = "Saves your currently selected combination to this situation." },
    AUTO_CLEAR        = { es = "Quitar", en = "Clear" },
    AUTO_CLEAR_ALL    = { es = "Borrar todas", en = "Clear all" },
    AUTO_CLEAR_ALL_TIP= { es = "Elimina todas las reglas automáticas de este personaje.", en = "Removes all automatic rules for this character." },
    AUTO_NONE         = { es = "Sin cambio (usa el diseño base)", en = "No change (uses base design)" },
    AUTO_ACTIVE_NOW   = { es = "Activa ahora", en = "Active now" },
    AUTO_COND_TRUE    = { es = "Situación actual", en = "Current state" },
    AUTO_PRIORITY     = { es = "Prioridad #%d", en = "Priority #%d" },
    AUTO_STAGE_ACTIVE = { es = "Auto: %s", en = "Auto: %s" },
    AUTO_STAGE_RULE   = { es = "Regla: %s", en = "Rule: %s" },
    AUTO_RULE_DEAD    = { es = "Muerto / Fantasma", en = "Dead / Ghost" },
    AUTO_RULE_MOUNTED = { es = "En montura", en = "Mounted" },
    AUTO_RULE_FORM    = { es = "Forma / Actitud %d", en = "Form / Stance %d" },
    AUTO_RULE_STEALTH = { es = "Sigilo", en = "Stealth" },
    AUTO_RULE_GHOSTWOLF = { es = "Lobo fantasmal", en = "Ghost Wolf" },
    AUTO_RULE_COMBAT  = { es = "En combate", en = "In combat" },
    AUTO_RULE_RESTING = { es = "En ciudad (descansando)", en = "Resting (city / inn)" },
    AUTO_RULE_RAID    = { es = "En banda (Raid)", en = "In a Raid" },
    AUTO_RULE_DUNGEON = { es = "En mazmorra", en = "In a Dungeon" },
    AUTO_RULE_PVP     = { es = "En PvP (BG / Arena)", en = "In PvP (BG / Arena)" },
    AUTO_RULE_SPEC    = { es = "Especialización %d", en = "Specialization %d" },
    CHAT_AUTO_ON      = { es = "Cambio automático activado para este personaje.", en = "Automatic switching enabled for this character." },
    CHAT_AUTO_OFF     = { es = "Cambio automático desactivado.", en = "Automatic switching disabled." },

    -- Mover con el raton
    MOVER_TITLE       = { es = "Mover las figuras", en = "Move the figures" },
    MOVER_HELP        = { es = "Arrastra para mover  ·  Rueda para el tamaño  ·  Escape para terminar", en = "Drag to move  ·  Wheel to resize  ·  Escape to finish" },
    MOVER_LINK        = { es = "Las dos a la vez", en = "Both at once" },
    MOVER_DONE        = { es = "Listo", en = "Done" },
    MOVER_COMBAT      = { es = "No se pueden mover las figuras en combate.", en = "The figures can't be moved in combat." },

    -- Minimapa y opciones de Blizzard
    MINIMAP_CLICK     = { es = "Clic: abrir el panel", en = "Click: open the panel" },
    MINIMAP_RIGHT     = { es = "Clic derecho: mover las figuras", en = "Right-click: move the figures" },
    MINIMAP_DRAG      = { es = "Arrastrar: mover este botón", en = "Drag: move this button" },
    MINIMAP_ON        = { es = "Botón del minimapa visible.", en = "Minimap button shown." },
    MINIMAP_OFF       = { es = "Botón del minimapa oculto. El panel se abre con /peixe.", en = "Minimap button hidden. Open the panel with /peixe." },
    BLIZZ_TEXT        = { es = "Cambia los grifos de la barra de acción por otras figuras. Todo se elige en su propio panel.", en = "Replaces the action bar gryphons with other figures. Everything is chosen in its own panel." },
    BLIZZ_OPEN        = { es = "Abrir el panel", en = "Open the panel" },

    -- Chat
    CHAT_APPLIED      = { es = "Diseño puesto: %s.", en = "Design in use: %s." },
    CHAT_LEFT         = { es = "Izquierda: %s.", en = "Left: %s." },
    CHAT_RIGHT        = { es = "Derecha: %s.", en = "Right: %s." },
    CHAT_BOTH         = { es = "En los dos lados: %s.", en = "On both sides: %s." },
    CHAT_BAD_NUMBER   = { es = "Ese número no existe. El panel muestra el número de cada diseño al pasar el ratón: /peixe", en = "That number doesn't exist. The panel shows each design's number on hover: /peixe" },
    CHAT_DEFAULT      = { es = "Vuelven las figuras de Blizzard.", en = "Blizzard's figures are back." },
    CHAT_HIDDEN       = { es = "Figuras ocultas.", en = "Figures hidden." },
    CHAT_RESET        = { es = "Todo vuelve a los valores de fábrica.", en = "Everything is back to factory settings." },
    CHAT_MOTION_ON    = { es = "Movimiento suave activado.", en = "Soft motion on." },
    CHAT_MOTION_OFF   = { es = "Movimiento suave desactivado.", en = "Soft motion off." },
    HELP_1            = { es = "/peixe  -  Abre el panel, donde se elige todo", en = "/peixe  -  Opens the panel, where everything is chosen" },
    HELP_2            = { es = "/peixe mover | auto | default | ocultar | movimiento | minimapa | reset", en = "/peixe move | auto | default | hide | motion | minimap | reset" },
    HELP_3            = { es = "Para macros, con el número que muestra el panel:", en = "For macros, with the number shown in the panel:" },
    HELP_4            = { es = "/peixe 7  -  Pone un set      /peixe izq 7, der 7, ambos 7  -  Pone una figura", en = "/peixe 7  -  Uses a set      /peixe left 7, right 7, both 7  -  Uses one figure" },
}

ns.L = setmetatable({}, {
    __index = function(self, key)
        local text = TEXT[key]
        text = text and ns.T(text) or key
        rawset(self, key, text)
        return text
    end,
})
