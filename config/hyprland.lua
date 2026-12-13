-- /etc/qsgreet/hyprland.lua
--
-- Edit the monitor lines to match your setup. Every monitor gets the greeter,
-- the biggest one gets the login form.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Multi-GPU laptops: render on the iGPU so the dGPU can stay asleep, and
-- list the dGPU second so monitors wired to it still work. Find the paths
-- with `ls -l /dev/dri/by-path/`.
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/by-path/pci-0000:00:02.0-card:/dev/dri/by-path/pci-0000:01:00.0-card")

-- Cursor and background while nothing is on screen yet (and after login):
--   invisible: start with no cursor; qsgreet shows it once the greeter has
--     faded in, and hides it again when you log in.
--   no_hardware_cursors: draw the cursor in software. A hardware cursor on
--     a monitor driven by the other GPU (Optimus laptops) can show up with
--     a box of wrong colour around it.
--   hide_on_key_press: typing hides it, moving the mouse brings it back.
--   background_color: black, so the screen is black before the greeter
--     fades in and after it fades out (the default is dark grey).
hl.config({
    cursor = { invisible = true, no_hardware_cursors = 1, hide_on_key_press = true },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        background_color = "#000000",
    },
})

hl.layer_rule({ name = "qsgreet-in", match = { namespace = "^qsgreet$" }, animation = "fade" })

hl.on("hyprland.start", function()
    hl.exec_cmd("quickshell -p /usr/share/qsgreet; hyprctl dispatch 'hl.dsp.exit()'")
end)
