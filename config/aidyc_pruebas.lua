-- Pruebas en este PC: las mismas reglas de AidyC que pone AidyCOS
-- (packaging/hyprland/aidycos.lua). Solo flotante + centrada; el tamaño lo
-- decide AidyC y lo demás (pantalla completa, maximizar…) también.
-- Se carga desde config/local.lua. Para quitarlo, borra ese require.
--
-- Aquí no corre ventanas.py de AidyCOS, así que los diálogos de AidyC
-- (clase Tk «Toplevel», sin «AidyC» en el título) no se centran.

-- Clase marcada por aidyc-window-brand («aidyc») o la del paquete.
hl.window_rule({
    name = "pruebas-aidyc",
    match = { class = "(?i)^(aidyc|com\\.aidyc\\.aidyc)$" },
    float = true,
    center = true,
})

-- Sin marcar (desarrollo): Tk llama «Tk» a la ventana principal.
hl.window_rule({
    name = "pruebas-aidyc-tk",
    match = { class = "^(Tk|tk)$", title = "^AidyC( [0-9].*| (Login|Bienvenido|Welcome).*)?$" },
    float = true,
    center = true,
})

-- Diálogo «Buscar Cliente» (Tk lo llama «Toplevel»).
hl.window_rule({
    name = "pruebas-aidyc-buscar-cliente",
    match = { class = "^(Toplevel|Tk|tk|aidyc|com\\.aidyc\\.aidyc)$", title = "^Buscar Cliente$" },
    float = true,
    center = true,
})
