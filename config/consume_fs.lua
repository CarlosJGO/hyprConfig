-- Maximize / fullscreen sin esconder hermanas de golpe.
-- layout_aware=false: la ventana crece encima; las demás siguen en el layout
-- y al salir vuelven a su sitio (sin tocar geometrías a mano).

function toggle_maximize_consume()
    hl.dispatch(hl.dsp.window.fullscreen({
        mode = 1,
        layout_aware = false,
    }))
end

local function plain_fullscreen(addr)
    hl.dispatch(hl.dsp.window.fullscreen({
        layout_aware = false,
        window = addr,
    }))
end

-- Fullscreen a mano (SUPER+F) con animación:
--   Entrada: la ventana se hace flotante, se encoge mientras viaja al centro
--   del monitor y ahí deja de ser flotante y entra a fullscreen (Hyprland la
--   hace crecer desde ese punto).
--   Salida: sale del fullscreen como flotante, se encoge hacia el centro y
--   luego crece viajando a su sitio de antes; al llegar vuelve al layout.
-- Las ventanas que nacen en fullscreen (juegos) no pasan por aquí: no hay
-- caja recordada, así que su salida es la de siempre.
local FS_FRAME_MS = 14           -- duración de cada paso
local FS_ENTER_FRAMES = 9        -- entrada: ~125 ms
-- Salida: el encogimiento va al ritmo de la barra de Jugoo, que vuelve a bajar
-- en ~250 ms tras recibir el aviso de Hyprland; luego el regreso va rápido.
local FS_EXIT_SHRINK_FRAMES = 22 -- salida, encoger al centro: ~310 ms
local FS_EXIT_GROW_FRAMES = 8    -- salida, crecer hasta su sitio: ~110 ms
local FS_SHRINK_SCALE = 0.4      -- tamaño en el punto de encogimiento
local fsBusy = false
local fsHomeBox = {}             -- address -> caja antes del fullscreen

local function vec2(v)
    if type(v) ~= "table" then
        return 0, 0
    end
    return tonumber(v.x or v[1]) or 0, tonumber(v.y or v[2]) or 0
end

local function ease_out_cubic(t)
    local u = 1 - t
    return 1 - u * u * u
end

-- Avance parejo de principio a fin: no "termina" antes que la barra.
local function ease_in_out_sine(t)
    return (1 - math.cos(math.pi * t)) / 2
end

local function place(addr, box)
    hl.dispatch(hl.dsp.window.resize({
        window = addr,
        x = math.floor(box.w + 0.5),
        y = math.floor(box.h + 0.5),
        relative = false,
    }))
    hl.dispatch(hl.dsp.window.move({
        window = addr,
        x = math.floor(box.x + 0.5),
        y = math.floor(box.y + 0.5),
        relative = false,
    }))
end

-- Caja de tamaño ``scale`` de ``box`` centrada en el monitor.
local function shrunk_center(box, mon, scale)
    local w, h = box.w * scale, box.h * scale
    return { x = mon.x + (mon.w - w) / 2, y = mon.y + (mon.h - h) / 2, w = w, h = h }
end

-- Interpola centro y tamaño de ``from`` a ``to`` en ``frames`` pasos.
local function animate(addr, from, to, frames, on_done, ease, on_abort)
    ease = ease or ease_out_cubic
    on_abort = on_abort or function()
        fsBusy = false
    end
    local fcx, fcy = from.x + from.w / 2, from.y + from.h / 2
    local tcx, tcy = to.x + to.w / 2, to.y + to.h / 2
    local frame = 0
    local function step()
        if not hl.get_window(addr) then
            on_abort()
            return
        end
        frame = frame + 1
        local e = ease(frame / frames)
        local w = from.w + (to.w - from.w) * e
        local h = from.h + (to.h - from.h) * e
        local cx = fcx + (tcx - fcx) * e
        local cy = fcy + (tcy - fcy) * e
        place(addr, { x = cx - w / 2, y = cy - h / 2, w = w, h = h })
        if frame >= frames then
            on_done()
            return
        end
        hl.timer(step, { timeout = FS_FRAME_MS, type = "oneshot" })
    end
    hl.timer(step, { timeout = FS_FRAME_MS, type = "oneshot" })
end

local function set_no_anim(addr, on)
    hl.dispatch(hl.dsp.window.set_prop({
        window = addr,
        prop = "no_anim",
        value = on and "1" or "unset",
    }))
end

local function enter_fullscreen(win, addr, mon)
    local x0, y0 = vec2(win.at)
    local w0, h0 = vec2(win.size)
    if w0 <= 1 or h0 <= 1 then
        plain_fullscreen(addr)
        return
    end
    local home = { x = x0, y = y0, w = w0, h = h0 }
    local was_floating = win.floating
    fsHomeBox[win.address] = home
    fsBusy = true

    -- Pasos manuales: sin animación de Hyprland, y flotante en su misma caja.
    set_no_anim(addr, true)
    if not was_floating then
        hl.dispatch(hl.dsp.window.float({ action = "set", window = addr }))
    end
    place(addr, home)

    animate(addr, home, shrunk_center(home, mon, FS_SHRINK_SCALE), FS_ENTER_FRAMES, function()
        -- La animación normal vuelve para que el fullscreen crezca suave.
        set_no_anim(addr, false)
        if not was_floating then
            hl.dispatch(hl.dsp.window.float({ action = "unset", window = addr }))
        end
        plain_fullscreen(addr)
        fsBusy = false
    end)
end

local function exit_fullscreen(win, addr, mon)
    local home = fsHomeBox[win.address]
    fsHomeBox[win.address] = nil
    if not home then
        plain_fullscreen(addr)
        return
    end
    local was_floating = win.floating
    local full = { x = mon.x, y = mon.y, w = mon.w, h = mon.h }
    fsBusy = true

    -- Sale del fullscreen como flotante, en la caja del monitor (sin salto).
    set_no_anim(addr, true)
    plain_fullscreen(addr)
    if not was_floating then
        hl.dispatch(hl.dsp.window.float({ action = "set", window = addr }))
    end
    place(addr, full)

    local small = shrunk_center(home, mon, FS_SHRINK_SCALE)
    animate(addr, full, small, FS_EXIT_SHRINK_FRAMES, function()
        animate(addr, small, home, FS_EXIT_GROW_FRAMES, function()
            -- Si el layout cambió mientras tanto, Hyprland la lleva suave a su sitio.
            set_no_anim(addr, false)
            if not was_floating then
                hl.dispatch(hl.dsp.window.float({ action = "unset", window = addr }))
            end
            fsBusy = false
        end)
    end, ease_in_out_sine)
end

function toggle_fullscreen_consume()
    local win = hl.get_active_window()
    if not win or fsBusy then
        return
    end
    local addr = "address:" .. win.address
    local monitor = win.monitor
    local mon = monitor and {
        x = tonumber(monitor.x) or 0,
        y = tonumber(monitor.y) or 0,
        w = tonumber(monitor.width) or 0,
        h = tonumber(monitor.height) or 0,
    }

    -- Ventanas fijadas, sin monitor o maximizadas (SUPER+D): lo de siempre.
    if win.pinned or not mon or mon.w <= 0 or mon.h <= 0 or win.fullscreen == 1 then
        plain_fullscreen(addr)
        return
    end
    if win.fullscreen ~= 0 then
        exit_fullscreen(win, addr, mon)
    else
        enter_fullscreen(win, addr, mon)
    end
end

-- Piezas compartidas con otras animaciones de ventana (p. ej. mover la ventana
-- a otro workspace en config/binds/window.lua).
JugooWinAnim = {
    FRAME_MS = FS_FRAME_MS,
    SHRINK_SCALE = FS_SHRINK_SCALE,
    vec2 = vec2,
    place = place,
    animate = animate,
    shrunk_center = shrunk_center,
    set_no_anim = set_no_anim,
}
