-- /etc/qsgreet/hyprland.lua
--
-- Edit the monitor lines to match your setup. Every monitor gets the greeter,
-- the biggest one gets the login form.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
-- the laptop panel, if there is one (see "Laptop lid" below)
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })

-- Laptop lid: while the lid is closed and another monitor is connected, turn
-- the laptop's own panel off, so the cursor and the login form stay on the
-- monitors you can see. Opening the lid (or unplugging the last other
-- monitor) turns it back on. PANEL is the "output" of the panel's monitor
-- rule above; the rule keeps its mode, position and scale either way.
local PANEL = "eDP-1"

local function lid_closed()
    local f = io.popen("cat /proc/acpi/button/lid/*/state 2>/dev/null")
    if not f then return false end
    local state = f:read("*a") or ""
    f:close()
    return state:find("closed", 1, true) ~= nil
end

local function is_panel(name)
    return name:match("^eDP") or name:match("^LVDS") or name:match("^DSI")
end

local function has_other_monitor()
    for _, m in ipairs(hl.get_monitors({ all = true })) do
        if not is_panel(m.name) and m.name ~= "FALLBACK" and not m.name:match("^HEADLESS") then
            return true
        end
    end
    return false
end

local panel_off = false

local function update_panel()
    local off = lid_closed() and has_other_monitor()
    if off ~= panel_off then
        panel_off = off
        hl.monitor({ output = PANEL, disabled = off })
    end
end

hl.on("hyprland.start", update_panel)
hl.on("monitor.added", update_panel)
-- a removed monitor is still listed while its event runs: check a moment later
hl.on("monitor.removed", function()
    hl.timer(update_panel, { timeout = 200, type = "oneshot" })
end)
hl.bind("switch:on:Lid Switch", update_panel, { locked = true })
hl.bind("switch:off:Lid Switch", update_panel, { locked = true })

-- Multi-GPU laptops: Hyprland renders on the GPU that the panel is wired to, so
-- the other one can stay asleep. To choose it yourself, list that one first and
-- the other second, so monitors wired to it still work. The paths are in
-- /dev/dri/by-path; readlink turns them into the short ones Hyprland wants.
-- hl.env("AQ_DRM_DEVICES", io.popen("cd /dev/dri/by-path && readlink -f pci-0000:00:02.0-card pci-0000:01:00.0-card | paste -sd:"):read("l"))

-- Cursor and background while nothing is on screen yet (and after login):
--   invisible: start with no cursor; qsgreet shows it once the greeter has
--     faded in, and hides it again when you log in.
--   no_hardware_cursors: draw the cursor in software. A hardware cursor on
--     a monitor driven by the other GPU (Optimus laptops) can show up with
--     a box of wrong color around it.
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
    -- A theme switcher can name a cursor theme next to theme.toml; it has to
    -- be installed system-wide. Without the file the system default is used.
    local f = io.open("/var/lib/qsgreet/theme/cursor")
    if f then
        local name = f:read("l")
        f:close()
        if name and name:match("^[%w_.-]+$") then
            hl.exec_cmd("hyprctl setcursor " .. name .. " 28")
        end
    end

    hl.exec_cmd("quickshell -p /usr/share/qsgreet; hyprctl dispatch 'hl.dsp.exit()'")
end)
