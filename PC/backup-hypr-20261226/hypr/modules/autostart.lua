---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function ()
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
    hl.exec_cmd("pgrep -x waybar >/dev/null || waybar")
    hl.exec_cmd("pgrep -x nm-applet >/dev/null || nm-applet")
    -- Agente polkit: diálogos gráficos de autenticación (udisks, apps admin)
    hl.exec_cmd("pgrep -f '^/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1' >/dev/null || /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
--   hl.exec_cmd("hyprpaper")
--   hl.exec_cmd("firefox")
    -- Idle/lock (lock_cmd: waylock, ver hypridle.conf)
    hl.exec_cmd("pgrep -x hypridle >/dev/null || hypridle")
    -- Portapapeles: historial cliphist (texto e imágenes)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)




-------------------------------
