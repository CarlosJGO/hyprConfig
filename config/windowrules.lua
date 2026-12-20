-- Window rules wiki https://wiki.hypr.land/Configuring/Basics/Window-Rules/

local HYPR_DIR = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr"
local WOBBLE_SHADER = HYPR_DIR .. "/shaders/wobble.glsl"

hl.window_rule({
    name = "wobbly-windows",
    match = { class = "negative:^com\\.jugoo\\.Shell$" },
    tag = "+shader_move:" .. WOBBLE_SHADER .. "@0.6",
})

hl.window_rule({
    name = "wobbly-windows-resize",
    match = { class = "negative:^com\\.jugoo\\.Shell$" },
    tag = "+shader_resize:" .. WOBBLE_SHADER .. "@0.6",
})

-- Jugoo popups: positioned by the shell, not Hyprland.
-- Must accept focus so an outside click changes the active window and
-- PopupOutsideDismiss can close without eating that click.
-- popin fijo (no el windowsIn aleatorio). Reglas más específicas (mazo,
-- toasts…) pueden volver a poner no_anim.
hl.window_rule({
    name = "shell-popups",
    match = { title = "^Jugoo " },
    float = true,
    center = false,
    persistent_size = false,
    no_focus = false,
    no_initial_focus = false,
    focus_on_activate = true,
    no_anim = false,
    animation = "popin 70%",
})

hl.window_rule({
    name = "NO-FOCUS-SHELL-NOTIFICATIONS",
    match = {
        class = "^com\\.jugoo\\.Shell$",
        title = "^Jugoo Notification Toast",
    },
    no_focus = true,
    no_initial_focus = true,
    focus_on_activate = false,
    suppress_event = "activate activatefocus",
})

hl.window_rule({
    name = "NO-FOCUS-SHELL-PASSIVE",
    match = {
        class = "^com\\.jugoo\\.Shell$",
        title = "^Jugoo (Volume OSD|Memory Popup|Assistant)$",
    },
    no_focus = true,
    no_initial_focus = true,
    focus_on_activate = false,
    suppress_event = "activate activatefocus",
})

-- Grouped-notifications card: kept under the notifications popup. A border or
-- shadow would show around the popup while the card rests behind it. No
-- animation by default (mapping and sinking it behind the popup are instant);
-- Jugoo lifts no_anim per move so Hyprland slides it out and back with
-- windowsMove.
hl.window_rule({
    name = "SHELL-NOTIFICATION-DECK",
    match = {
        class = "^com\\.jugoo\\.Shell$",
        title = "^Jugoo Notification Deck$",
    },
    float = true,
    center = false,
    persistent_size = false,
    -- Focusable so the pointer (and the scroll wheel) stays on it instead of
    -- going to the window behind; it still never takes focus by itself.
    no_focus = false,
    no_initial_focus = true,
    -- Hovering it keeps keyboard focus on the popup: losing it would swap the
    -- popup's border to the inactive colours on every crossing.
    no_follow_mouse = true,
    focus_on_activate = false,
    suppress_event = "activate activatefocus",
    border_size = 0,
    no_shadow = true,
    no_anim = true,
})

hl.window_rule({
    name = "SHELL-APP-LAUNCHER",
    match = {
        title = "^Jugoo Launcher$",
    },
    float = true,
    center = false,
    persistent_size = false,
    no_focus = false,
    no_initial_focus = false,
    focus_on_activate = true,
})

hl.window_rule({
    name = "SHELL-CLIPBOARD-PICKER",
    match = {
        title = "^Jugoo Clipboard$",
    },
    float = true,
    center = false,
    persistent_size = false,
    no_focus = false,
    no_initial_focus = false,
    focus_on_activate = true,
})

hl.window_rule({
    name = "SHELL-EMOJI-PICKER",
    match = {
        title = "^Jugoo Emoji$",
    },
    float = true,
    center = false,
    persistent_size = false,
    no_focus = false,
    no_initial_focus = false,
    focus_on_activate = true,
})

-- Puertas (launcher / clipboard / emoji): la animación puerta vive en GTK.
-- Sin esto, Hyprland aplica layers→slide y parece que caen desde arriba.
hl.layer_rule({
    name = "jugoo-puertas-no-anim",
    match = {
        namespace = "^shell-(app-launcher|clipboard-picker|emoji-picker|steam-games)$",
    },
    no_anim = true,
})

-- Overlay de desintegración: sin anim de layer (si hubiera slide, “subiría” la captura).
hl.layer_rule({
    name = "hypr-disintegrate-passthrough",
    match = {
        namespace = "^hypr-window-disintegrate",
    },
    no_anim = true,
})

hl.window_rule({
    name = "SHELL-SETTINGS",
    match = {
        title = "^Jugoo Configuraciones$",
    },
    float = true,
    center = false,
    persistent_size = false,
    no_focus = false,
    no_initial_focus = false,
    focus_on_activate = true,
})

hl.window_rule({
    name = "SHELL-TASKS",
    match = {
        title = "^Jugoo Tasks$",
    },
    float = true,
    center = false,
    persistent_size = false,
    no_focus = false,
    no_initial_focus = false,
    focus_on_activate = true,
})

-- Picture-in-Picture
hl.window_rule({
    match             = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
    float             = true,
    keep_aspect_ratio = true,
    size              = { "max(monitor_w, monitor_h)*0.25", "min(monitor_w, monitor_h)*0.25" },
    pin               = true,
})

-- Gaming
-- Allowlist: content=game, steam_app*/gamescope, Steam "Launching..."/"Iniciando..." splash,
-- Picture-in-Picture (pinned overlay — must stay while gaming).
-- Everything else that opens on or is moved into name:gaming is ejected.
local gamingApps = "^(steam_app.*|gamescope)$"
local gamingWorkspace = "name:gaming"
local gamingWsName = "gaming"
local gamingEjectDelayMs = 250
local gamingEjectInFlight = {}
local pipTitlePattern = "^[Pp]icture[-%s]?[Ii]n[-%s]?[Pp]icture"

hl.window_rule({ match = { content = "game" }, workspace = gamingWorkspace })
hl.window_rule({ match = { xdg_tag = "^(.*game.*)$" }, workspace = gamingWorkspace, fullscreen_state = 2, content = "game", sync_fullscreen = true })
hl.window_rule({ match = { class = gamingApps }, workspace = gamingWorkspace })

hl.window_rule({
    match = {
        class = "^(steam)$",
        title = "negative:^(Steam)$",
    },
    float = true,
})

-- The splash title follows Steam's UI language. It waits for the game on the
-- gaming workspace without switching to it or taking focus.
hl.window_rule({
    match = { class = "^(steam)$", title = "^(Launching|Iniciando)(\\.{3}|…)$" },
    float             = true,
    center            = true,
    workspace         = gamingWorkspace .. " silent",
    no_initial_focus  = true,
    focus_on_activate = false,
    suppress_event    = "activate activatefocus",
})
hl.window_rule({
    match = {
        class         = gamingApps,
        title         = "^(.+)$",
        initial_title = "negative:^(.*\\\\home\\\\.*)$",
    },
    content          = "game",
    decorate         = false,
    fullscreen_state = 2,
    size             = { "monitor_w", "monitor_h" },
    sync_fullscreen  = true,
})
hl.window_rule({
    match = {
        class         = "^(steam_app.*)$",
        initial_title = "^$",
    },
    center           = true,
    float            = true,
    fullscreen       = false,
    fullscreen_state = 0,
    workspace        = gamingWorkspace,
})

local function on_gaming_workspace(window)
    local ws = window and window.workspace
    return ws and ws.name == gamingWsName
end

local function is_picture_in_picture(window)
    local title = window.title or ""
    if title:match(pipTitlePattern) then
        return true
    end
    local initial = window.initial_title or ""
    return initial:match(pipTitlePattern) ~= nil
end

local function gaming_allowed(window)
    if not window then
        return false
    end

    -- A user-marked game may have no usable WM_CLASS or content hint.
    if require("config.jugoo_gaming").is_game(window) then
        return true
    end

    if is_picture_in_picture(window) then
        return true
    end

    local content = window.content_type or window.content
    if content == "game" then
        return true
    end

    local class = window.class or ""
    if class:match("^steam_app") or class == "gamescope" then
        return true
    end

    -- Keep the Steam launch splash with the game during startup.
    if class == "steam" then
        local title = window.title or ""
        if title:match("^Launching") or title:match("^Iniciando") then
            return true
        end
    end

    return false
end

local function gaming_eject_destination()
    local last = hl.get_last_workspace()
    if last and last.name ~= gamingWsName and not last.special then
        -- Named workspaces may have no numeric id in Hyprland 0.57.
        if last.addressable_name and last.addressable_name ~= "" then
            return last.addressable_name
        end
        if last.id then
            return last.id
        end
        if last.name and last.name ~= "" then
            return tonumber(last.name) or ("name:" .. last.name)
        end
    end
    return 1
end

local function eject_from_gaming(window)
    if not window or not window.address or not window.mapped then
        return
    end
    if not on_gaming_workspace(window) or gaming_allowed(window) then
        return
    end
    if gamingEjectInFlight[window.address] then
        return
    end

    gamingEjectInFlight[window.address] = true
    local addr = "address:" .. window.address
    hl.dispatch(hl.dsp.window.move({
        window = addr,
        workspace = gaming_eject_destination(),
        follow = false,
    }))
    hl.timer(function()
        gamingEjectInFlight[window.address] = nil
    end, { timeout = 400, type = "oneshot" })
end

local function schedule_gaming_eject(window)
    if not window or not window.address then
        return
    end
    local addr = window.address
    hl.timer(function()
        local w = hl.get_window("address:" .. addr)
        if w then
            eject_from_gaming(w)
        end
    end, { timeout = gamingEjectDelayMs, type = "oneshot" })
end

local function sweep_gaming_workspace()
    local wins = hl.get_workspace_windows(gamingWorkspace) or {}
    for _, w in ipairs(wins) do
        eject_from_gaming(w)
    end
end

-- Open: delay so class/content can settle (steam_app often starts empty).
hl.on("window.open", schedule_gaming_eject)
-- Manual / rule moves onto gaming.
hl.on("window.move_to_workspace", function(window, workspace)
    if workspace and workspace.name == gamingWsName then
        schedule_gaming_eject(window)
    end
end)
-- Late classification (content/class/title updates while already on gaming).
hl.on("window.class", schedule_gaming_eject)
hl.on("window.title", schedule_gaming_eject)
hl.on("workspace.active", function(workspace)
    if workspace and workspace.name == gamingWsName then
        sweep_gaming_workspace()
    end
end)

-- Never stay on an empty gaming workspace: leave for the first numbered
-- workspace with windows; else workspace 1, with scratch open if it has any.
local scratchName = "scratch"
-- A game switches to gaming just before its window counts as open there.
local gamingEnterCheckMs = 60
-- Lets a launcher hand over to the game without bouncing in between.
local gamingCloseCheckMs = 300

local function is_real_window(window)
    return window.mapped
        and not window.pinned
        and window.class ~= "com.jugoo.Shell"
        and not is_picture_in_picture(window)
end

local function workspace_in_use(selector)
    for _, w in ipairs(hl.get_workspace_windows(selector) or {}) do
        if is_real_window(w) then
            return true
        end
    end
    return false
end

local function first_workspace_in_use()
    local first
    for _, ws in ipairs(hl.get_workspaces() or {}) do
        if not ws.special and ws.id and ws.id > 0
            and (not first or ws.id < first)
            and workspace_in_use(tostring(ws.id)) then
            first = ws.id
        end
    end
    return first
end

local function leave_empty_gaming()
    local active = hl.get_active_workspace()
    if not active or active.name ~= gamingWsName or workspace_in_use(gamingWorkspace) then
        return
    end
    local target = first_workspace_in_use()
    hl.dispatch(hl.dsp.focus({ workspace = target or 1 }))
    if target or not workspace_in_use("special:" .. scratchName) then
        return
    end
    local shown = hl.get_active_special_workspace()
    if not shown or shown.name ~= "special:" .. scratchName then
        hl.dispatch(hl.dsp.workspace.toggle_special(scratchName))
    end
end

local function schedule_leave_gaming(delayMs)
    hl.timer(leave_empty_gaming, { timeout = delayMs, type = "oneshot" })
end

hl.on("workspace.active", function(workspace)
    if workspace and workspace.name == gamingWsName then
        schedule_leave_gaming(gamingEnterCheckMs)
    end
end)
hl.on("window.close", function() schedule_leave_gaming(gamingCloseCheckMs) end)
hl.on("window.move_to_workspace", function() schedule_leave_gaming(gamingCloseCheckMs) end)
-- Gaming is the monitor's default workspace, so a session can start on it.
hl.on("hyprland.start", function() schedule_leave_gaming(gamingCloseCheckMs) end)

-- Apps que tú lanzas y suelen flotar: tag para float_place.
-- Diálogos de Steam/Audacity/etc. NO entran aquí.
hl.window_rule({
    name = "gnome-text-editor-small",
    match = { class = "^org\\.gnome\\.TextEditor$" },
    float = true,
    persistent_size = true,
    size = { "365", "245" },
    tag = "+autoplace",
})

hl.window_rule({
    name = "gnome-snapshot-camera",
    match = { class = "^org\\.gnome\\.Snapshot$" },
    float = true,
    persistent_size = true,
    size = { "1110", "625" },
    center = true,
    tag = "+autoplace",
    opacity = "1.0 override",
})

hl.window_rule({
    name = "gnome-snapshot-camera-wobble-move",
    match = { class = "^org\\.gnome\\.Snapshot$" },
    tag = "+shader_move:" .. WOBBLE_SHADER .. "@2.0",
})

hl.window_rule({
    name = "gnome-snapshot-camera-wobble-resize",
    match = { class = "^org\\.gnome\\.Snapshot$" },
    tag = "+shader_resize:" .. WOBBLE_SHADER .. "@2.0",
})

hl.window_rule({
    name = "kclock-small",
    match = { class = "^org\\.kde\\.kclock$" },
    float = true,
    persistent_size = true,
    size = { "300", "301" },
    tag = "+autoplace",
})


-- Unity modal dialogs
hl.window_rule({
    name = "unity-modal-dialogs",
    match = {
        class = "^Unity$",
        title = "^Unity$",
        xwayland = true,
    },
    float = true,
    center = false,
    move = {
        "max(20, min(cursor_x - (window_w * 0.50), monitor_w - window_w - 20))",
               "max(20, min(cursor_y - 50, monitor_h - window_h - 20))",
    },
})

hl.window_rule({ match = { class = "^(.*\\.exe)$", float = true }, monitor = PRIMARY_MONITOR, center = true, fullscreen_state = 0 })
hl.window_rule({ match = { class = "^(.*[Ll]auncher.*)$" }, float = true, monitor = PRIMARY_MONITOR })

-- Discord vive en el scratchpad (SUPER+S / SUPER+SHIFT+S); Hyprland lo crea si no existe.
-- Debe ser un special con nombre: el "special" a secas usa un id fijo y la regla crearía un duplicado.
hl.window_rule({ match = { class = "^(vesktop|discord)$" }, monitor = PRIMARY_MONITOR, workspace = "special:scratch" })
hl.window_rule({ match = { class = "^(.*[Cc]alc.*)$" }, float = true, size = { "max(monitor_w, monitor_h)*0.17", "min(monitor_w, monitor_h)*0.43" }, tag = "+autoplace" })
hl.window_rule({ match = { class = "^(org\\.kde\\.keditfiletype)$" }, float = true })
hl.window_rule({ match = { class = "^(org\\.kde\\.ark)$" }, size = { "max(monitor_w, monitor_h)*0.40", "min(monitor_w, monitor_h)*0.40" }, tag = "+autoplace" })

hl.window_rule({
    name = "dolphin-file-exists-dialog",
    match = {
        class = "^org\\.kde\\.dolphin$",
        title = "^El archivo ya existe.*Dolphin$",
    },
    float = true,
    persistent_size = false,
    size = { "696", "385" },
    move = { "612", "392" },
})

hl.window_rule({
    name = "dolphin-progress-dialog",
    match = {
        class = "^org\\.kde\\.dolphin$",
        title = "^Diálogo de progreso.*Dolphin$",
    },
    float = true,
    persistent_size = false,
    size = { "823", "208" },
    move = { "539", "178" },
})

hl.window_rule({
    match = {
        class = "^(org\\.kde\\.dolphin)$",
        title = "negative:^(Moving.*|Create New.*|Extract.*|Compress.*|Copying.*|Progress.*|Configure.*|Properties.*|Choose\\sApplication.*|El archivo ya existe.*Dolphin|Diálogo de progreso.*Dolphin)$",
    },
    float = true,
    center = true,
    size = { "max(monitor_w, monitor_h)*0.50", "min(monitor_w, monitor_h)*0.55" },
    tag = "+autoplace",
})

-- Opacity Overrides
local terminals = "^(kitty|ghostty|[Kk]onsole|Alacritty|gnome-terminal|xfce[0-9]?-terminal)$"

hl.window_rule({ match = { class = "^(firefox|zen)$" }, opacity = "1.0 override" })
-- Terminals: keep Kitty/Ghostty transparency, but let Hyprland apply a very light blur
-- behind them so the wallpaper is softened and the text remains readable.
hl.window_rule({ match = { class = terminals }, opacity = "1.0 override" })


hl.window_rule({ match = { class = "^(mpv|org.kde.haruna|.*plex.*|org\\.kde\\.gwenview|.*vlc.*)$" }, opacity = "1.0 override" })

-- Float Utility Windows (las que sueles abrir tú)
hl.window_rule({ match = { class = "^(com\\.gabm\\.satty)$" }, float = true, opacity = "1.0 override" })

local floatApps = {
    { class = "^(kvantummanager|qt[56]ct|nwg-look)$" },
    { class = "^(org.pulseaudio.pavucontrol|blueman-manager|nm-applet|nm-connection-editor)$" },
    { title = "^(Winetricks.*|Protontricks.*)$" },
}
for _, m in ipairs(floatApps) do
    hl.window_rule({ match = m, float = true, tag = "+autoplace" })
end

-- Float Common Modals (apps hijas: NO autoplace)
local modalMatches = {
    { title = "^(Open|Authentication Required|Add Folder to Workspace|Choose Files|Save As|Confirm to replace files|File Operation Progress)$" },
    { initial_title = "^(Open File)$" },
    { class = "^([Xx]dg-desktop-portal-gtk)$" },
    { title = "^(File Upload|Choose wallpaper|Library)(.*)$" },
    { class = "^(.*dialog.*)$" },
    { title = "^(.*dialog.*)$" },
    { class = "^(hyprland-share-picker)$"},
}
for _, m in ipairs(modalMatches) do hl.window_rule({ match = m, float = true }) end

-- Ignore maximize requests from all apps. You'll probably like this.
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Special workspace backgrounds (scripts/special_backgrounds.py) below desktop widgets
hl.layer_rule({ match = { namespace = "hypr-special-bg" }, order = -1 })
