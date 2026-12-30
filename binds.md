# Binds de Hyprland

`mainMod` = **SUPER** (tecla Windows).

Fuente principal: `~/.config/hypr/config/binds.lua`  
Juguetes: `~/.config/hypr/config/juguetes.lua`  
Gestos: `~/.config/hypr/config/inputs.lua`

---

## Destacados / poco obvios

| Bind | Qué hace |
|------|----------|
| `SUPER + P` | **hyprpicker** — selector de color (copia al clipboard, `-a -n`) |
| `SUPER + SHIFT + C` | Captura de una **zona** (Jugoo): se ajusta con el ratón; `Ctrl+C` copia (sin elegir zona, todo), `Ctrl+S` guarda |
| `SUPER + SHIFT + C + Espacio` | Captura de la pantalla **completa** (sin soltar la C): la guarda y la copia |
| `SUPER + SHIFT + P` | Lo mismo que la anterior |
| `SUPER + SHIFT + X` | OCR de pantalla (`~/.local/bin/ocr-wayland.sh`) |
| `SUPER + M` | Toggle salida de audio (auriculares ↔ parlantes) |
| `SUPER + Home` | Toggle **juguetes** tiled (reparte partiendo la ventana más grande; no sigue el mouse) |
| `SUPER + SHIFT + Home` | Toggle **juguetes** en rejilla flotante fija |
| `SUPER + Escape` | Modo kill de Hyprland (click para matar ventana) |
| `SUPER + Delete` | **Apagar el PC** (`systemctl poweroff`, apagado limpio) |
| `SUPER + SHIFT + SPACE` | Minimizar / scratchpad “minimizados” |
| `SUPER + ALT + CONTROL + SPACE` | Toggle special workspace `minimizados` |
| `SUPER + CONTROL + SHIFT + Up/Down` | Mueve **todo** el contenido del workspace al siguiente/anterior |

---

## Ventanas

| Bind | Qué hace |
|------|----------|
| `SUPER + Q` | Desintegrar y cerrar (no bloquea foco; se pueden cerrar varias a la vez) |
| `SUPER + ALT + Space` | Toggle float |
| `SUPER + D` | Maximize (`layout_aware=false`: crece encima, al salir restaura el layout) |
| `SUPER + F` | Fullscreen (igual) |
| `SUPER + J` | Dwindle: togglesplit |
| `SUPER + Left/Right/Up/Down` | Mover foco |
| `ALT + Tab` | Ciclar ventanas |
| `SUPER + Tab` | Espacios de trabajo como soles, con sus ventanas en órbita (Jugoo) |
| `SUPER + SHIFT + flechas` | Mover ventana en esa dirección |
| `SUPER + SHIFT + 1/2/3` | Mover ventana al monitor 1/2/3 |
| `SUPER + SHIFT + scroll` | Mover ventana a monitor ±1 |
| `SUPER + CONTROL + SHIFT + Left/Right` | Mover ventana a workspace m±1 |
| `SUPER + CONTROL + SHIFT + scroll` | Idem con rueda |
| `SUPER + CONTROL + SHIFT + 1..N` | Mover a workspace relativo del monitor (`m~N`) |
| `SUPER + SHIFT + M` | Llevar la ventana al workspace **Musica** (la mascota de Jugoo baila con lo que suene ahí) |
| `SUPER + click izq` | Arrastrar ventana |
| `SUPER + click der` | Redimensionar ventana |

El gesto de tres dedos hacia abajo usa el mismo launcher de desintegración que
`SUPER + Q`. `SUPER + Escape` conserva su comportamiento de kill interactivo.
Flujo no bloqueante: captura → overlay click-through (Quickshell) → `close` con
`noanim`. Jugoo (layers GtkLayerShell) usa el mismo efecto vía
`shell/ui/disintegrate_hide.py` al cerrar pickers/settings/etc. (puertas siguen
con animación puerta). Kill / muerte de proceso usa `windowsOut` popin 65%.
Layers usan fade. Overlay disintegrate con `no_anim`.
Scripts viejos: `Deprecados/`.

---

## Launchers / apps

| Bind | Qué hace |
|------|----------|
| `SUPER + Return` | Jugoo: preguntar a la IA (`jugoo action ask`) |
| `SUPER + E` | File manager (AidyCExplorer) |
| `SUPER + T` | Editor de texto |
| `SUPER + C` | Calculadora |
| `SUPER + K` | Cámara (Snapshot) |
| `SUPER + O` | Obsidian |
| `SUPER + W` | Navegador (Zen) |
| `SUPER + Space` | Jugoo launcher (`jugoo action launcher`) |
| `SUPER + .` (period) | Jugoo emoji picker |
| `SUPER + V` | Jugoo clipboard |
| Double-tap Super | Terminal (kitty vía uwsm) |
| `SUPER + Z` | Jugoo settings (también desde Search) |
| `SUPER + X` | Jugoo control center |
| `SUPER + A` | Jugoo notificaciones |
| `SUPER + L` | Bloquear sesión (`loginctl lock-session`) |
| `SUPER + ALT + C` | Jugoo menú de sesión / power |
| `SUPER + CONTROL + J` | Reiniciar Jugoo (también si está colgado o cerrado) |
| `SUPER + Delete` | Apagar el sistema (`systemctl poweroff`) |
| `SUPER + SHIFT + W` | Wallpaper (`waywallen`; no es panel Jugoo) |

---

## Workspaces y monitores

| Bind | Qué hace |
|------|----------|
| `SUPER + 1..N` | Ir al workspace N (`NUM_WPM` en `variables.lua`) |
| `SUPER + TAB + 1..N` | Idem (absoluto) |
| `SUPER + CONTROL + 1..N` | Workspace relativo del monitor (`m~N`) |
| `SUPER + CONTROL + Left/Right` | Workspace m±1 |
| `SUPER + CONTROL + Down` | Siguiente workspace vacío del monitor |
| `SUPER + scroll` | Cambiar workspace m±1 |
| `SUPER + CONTROL + scroll` | Idem |
| `SUPER + S` | Toggle special (scratchpad) |
| `SUPER + SHIFT + S` | Enviar ventana al special |
| `SUPER + SHIFT + CONTROL + Space` | Restaurar todos los minimizados |

`N` = `NUM_WPM` (ahora 3) en `config/variables.lua`.

---

## Hardware / media

| Bind | Qué hace |
|------|----------|
| Teclas de volumen / mute / mic | `wpctl` (sink/source por defecto) |
| `SUPER + F9 / F10 / F11` | Media: `playerctl` prev / Jugoo play-stop / `playerctl` next |
| `SUPER + SHIFT + F9 / F11` | Jugoo: bajar / subir volumen de Rustica |
| `SUPER + SHIFT + F10` | Jugoo: toggle popup del reproductor (`jugoo action media`) |
| Brillo ± | `brightnessctl` |

---

## Gestos (trackpad)

| Gesto | Qué hace |
|-------|----------|
| 4 dedos horizontal | Cambiar workspace |
| 3 dedos ↓ | Cerrar ventana |
| 3 dedos ↑ | Fullscreen |
| 3 dedos ← | Toggle float |

---

## Juguetes (resumen)

- **Tiled:** `SUPER + Home` (parte siempre la más grande; no sigue el mouse)
- **Floating grid:** `SUPER + SHIFT + Home`
- Segunda pulsación cierra todos.
- Lista editable: ver `curiosidades.md`.
