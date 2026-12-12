-- Hyprland configuration entry point.
--
-- This file only loads the modules below; edit the module that matches what
-- you want to change:
--
--   variables.lua   program choices (terminal, file manager, launcher)
--   appearance.lua  gaps, borders, colours, opacity, layouts, misc, layers
--   animations.lua  curves, springs and animation timings
--   input.lua       keyboard, touchpad, gestures and devices
--   keybinds.lua    key bindings
--   rules.lua       window / workspace / layer rules
--   autostart.lua   programs started together with Hyprland
--
-- Docs: https://wiki.hypr.land/configuring/
-- Reload after edits with `hyprctl reload` (or the bind in keybinds.lua).

require("variables")
require("appearance")
require("animations")
require("input")
require("keybinds")
require("rules")
require("autostart")

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Permission changes here require a Hyprland restart and are not applied on the fly
-- for security reasons.

-- hl.config({
-- 	ecosystem = {
-- 		enforce_permissions = true,
-- 	},
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")
