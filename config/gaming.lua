-- Workspace gaming: los juegos van a name:gaming y lo demás sale de ahí.
-- Solo se carga con Configuración → Juegos → Funciones de juego encendida
-- (lo decide windowrules.lua con config.jugoo_gaming.enabled).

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
hl.window_rule({ match = { xdg_tag = "^(.*game.*)$" }, workspace = gamingWorkspace, float = true, center = true, content = "game", sync_fullscreen = true })
hl.window_rule({ match = { class = gamingApps }, workspace = gamingWorkspace })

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
-- A game keeps the mode of its own settings: windowed, it floats at its size
-- (forcing fullscreen makes it fight Hyprland over the size, without end);
-- fullscreen, it asks for it by itself.
hl.window_rule({
    match = {
        class         = gamingApps,
        title         = "^(.+)$",
        initial_title = "negative:^(.*\\\\home\\\\.*)$",
    },
    content          = "game",
    decorate         = false,
    float            = true,
    center           = true,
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

-- Nothing is see-through in gaming. The rule matches the place, not the window:
-- it applies on the way in and is gone on the way out.
hl.window_rule({
    name = "gaming-opaque",
    match = { workspace = gamingWorkspace },
    opacity = "1.0 override 1.0 override 1.0 override",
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

-- Not on title changes: some games write their FPS there, and leaving fullscreen
-- by hand would not last.
local function schedule_gaming_fill(window)
    if not window or not window.address then
        return
    end
    local addr = window.address
    hl.timer(function()
        local w = hl.get_window("address:" .. addr)
        local gaming = require("config.jugoo_gaming")
        -- A marked game is seen to by mark_active.
        if w and on_gaming_workspace(w) and gaming_allowed(w)
            and not gaming.is_game(w) and not is_picture_in_picture(w) then
            gaming.fill_if_covering(w)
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
hl.on("window.open", schedule_gaming_fill)
-- Manual / rule moves onto gaming.
hl.on("window.move_to_workspace", function(window, workspace)
    if workspace and workspace.name == gamingWsName then
        schedule_gaming_eject(window)
        schedule_gaming_fill(window)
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
