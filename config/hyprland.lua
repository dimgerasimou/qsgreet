-- /etc/qsgreet/hyprland.lua
--
-- Edit the monitor lines to match your setup. Every monitor gets the greeter,
-- the biggest one gets the login form.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Multi-GPU laptops: render on the iGPU so the dGPU can stay asleep, and
-- list the dGPU second so monitors wired to it still work. Find the paths
-- with `ls -l /dev/dri/by-path/`.
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/by-path/pci-0000:00:02.0-card:/dev/dri/by-path/pci-0000:01:00.0-card")

hl.config({
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true },
})

hl.layer_rule({ name = "qsgreet-in", match = { namespace = "^qsgreet$" }, animation = "fade" })

hl.on("hyprland.start", function()
    hl.exec_cmd("quickshell -p /usr/share/qsgreet; hyprctl dispatch 'hl.dsp.exit()'")
end)
