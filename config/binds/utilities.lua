return function(ctx)
    local hl = ctx.hl
    local mainMod = ctx.mainMod
    local MUSIC = ctx.MUSIC

    -------------------
    ---- UTILITIES ----
    -------------------

    -- Close only Unity's 20x20 floating XWayland windows.
    hl.bind(mainMod .. " + minus", function()
        for _, window in ipairs(hl.get_windows()) do
            if window.mapped and window.floating and window.xwayland
                and window.class == window.title
                and window.class and window.class:match("^Unity%-%d")
                and window.size and window.size.x == 20 and window.size.y == 20
                and window.address and window.address:match("^0x[0-9a-fA-F]+$")
            then
                hl.dispatch(hl.dsp.window.close({ window = "address:" .. window.address }))
            end
        end
    end)

    -- Screen Capture
    hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("hyprpicker -a -n"))

    -- Capturas de Jugoo. SUPER+SHIFT+C: congela la pantalla para elegir una zona.
    -- Con Espacio antes de soltar la C: la pantalla completa, sin congelar nada.
    -- Por eso la zona espera a que se suelte la C (o un momento, si se mantiene).
    -- El Espacio lo atiende el atajo de minimizar (binds/workspaces.lua).
    local captura_pendiente = 0     -- 0: ninguna
    local captura_numero = 0
    local function capturar_zona(numero)
        if captura_pendiente == 0 or (numero and numero ~= captura_pendiente) then return end
        captura_pendiente = 0
        hl.dispatch(ctx.jugoo_action("screenshot"))
    end
    function ctx.capturar_pantalla()
        captura_pendiente = 0
        hl.dispatch(ctx.jugoo_action("screenshot-full"))
    end
    hl.bind(mainMod .. " + SHIFT + C", function()
        captura_numero = captura_numero + 1
        captura_pendiente = captura_numero
        local numero = captura_numero
        hl.timer(function() capturar_zona(numero) end, { timeout = 200, type = "oneshot" })
    end)
    hl.bind(mainMod .. " + SHIFT + C", function() capturar_zona() end, { release = true })

    hl.bind(
        mainMod .. " + SHIFT + X",
        hl.dsp.exec_cmd("~/.local/bin/ocr-wayland.sh")
    )

    hl.bind(
        mainMod .. " + SHIFT + P",
        function() ctx.capturar_pantalla() end
    )


    -- Wallpaper
    hl.bind(
        mainMod .. " + SHIFT + W",
        hl.dsp.exec_cmd("waywallen"),
        { locked = true }
    )

    -- Focus Rustica's existing window, or launch the music player.
    hl.bind(
        mainMod .. " + SHIFT + Z",
        function()
            for _, window in ipairs(hl.get_windows()) do
                if window.mapped and window.address
                    and window.class == "rustica"
                then
                    hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
                    return
                end
            end
            hl.dispatch(hl.dsp.exec_cmd(MUSIC))
        end,
        { locked = true }
    )

    hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("busctl --user call org.waywallen.waywallen.Daemon /org/waywallen/waywallen/Daemon org.waywallen.waywallen.Daemon1 Next"))
end