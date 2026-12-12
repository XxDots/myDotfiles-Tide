------------------
---- AUTOSTART ----
------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

local vars = require("variables")

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function()
-- 	hl.exec_cmd(vars.terminal)
-- 	hl.exec_cmd("nm-applet")
-- 	hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

-- Quickshell status bar
hl.on("hyprland.start", function()
	hl.exec_cmd("qs -n -c oreo")
end)

-- Clipboard history watcher (cliphist). The script is idempotent, so
-- restarting Hyprland won't spawn duplicate watchers.
hl.on("hyprland.start", function()
	hl.exec_cmd("sh -c '~/.config/hypr/scripts/clipboard-watch.sh'")
end)

-- awww for wallpaper
hl.on("hyprland.start", function()
	hl.exec_cmd("awww-daemon")
end)

-- GNOME keyring untuk kredential Zed (login/key)
hl.on("hyprland.start", function()
	hl.exec_cmd("/usr/bin/gnome-keyring-daemon --start --components=secrets")
end)
