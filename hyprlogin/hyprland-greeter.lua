-- Hyprland config for the hyprlogin greeter session.
-- https://wiki.hypr.land/Configuring/Start/
-- Lives in /etc/hyprlogin so hyprlogin package updates/rebuilds don't overwrite it.

hl.on("hyprland.start", function()
	hl.exec_cmd("hyprlogin --verbose; hyprctl dispatch 'hl.dsp.exit()'")
end)

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

hl.config({
	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		disable_hyprland_guiutils_check = true,
	},
})
