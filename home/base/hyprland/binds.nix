{...}: {
  # Loaded via require() at the top of hyprland.lua, before the generated settings.
  wayland.windowManager.hyprland.extraLuaFiles.binds = ''
    local mod = "ALT"

    -- Apps
    hl.bind(mod .. " + Return", hl.dsp.exec_cmd("alacritty"))
    hl.bind(mod .. " + Space", hl.dsp.exec_cmd("vicinae toggle"))
    hl.bind(mod .. " + SHIFT + Q", hl.dsp.exec_cmd("brave"))
    hl.bind(mod .. " + SHIFT + D", hl.dsp.exec_cmd("discord"))

    -- Screenshots: copied to clipboard and saved to ~/Pictures/Screenshots
    local shot = "mkdir -p ~/Pictures/Screenshots && XDG_SCREENSHOTS_DIR=~/Pictures/Screenshots grimblast --notify copysave "
    hl.bind("Print", hl.dsp.exec_cmd(shot .. "area"))
    hl.bind("SHIFT + Print", hl.dsp.exec_cmd(shot .. "output"))
    hl.bind(mod .. " + Print", hl.dsp.exec_cmd(shot .. "active"))
    hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd(shot .. "area"))
    hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd("grimblast save area - | swappy -f -"))

    -- Windows
    hl.bind(mod .. " + Q", hl.dsp.window.close())
    hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))

    -- Focus (vim keys)
    hl.bind(mod .. " + h", hl.dsp.focus({ direction = "left" }))
    hl.bind(mod .. " + l", hl.dsp.focus({ direction = "right" }))
    hl.bind(mod .. " + j", hl.dsp.focus({ direction = "down" }))
    hl.bind(mod .. " + k", hl.dsp.focus({ direction = "up" }))

    -- Move windows (vim keys)
    hl.bind(mod .. " + SHIFT + h", hl.dsp.window.move({ direction = "left" }))
    hl.bind(mod .. " + SHIFT + l", hl.dsp.window.move({ direction = "right" }))
    hl.bind(mod .. " + SHIFT + j", hl.dsp.window.move({ direction = "down" }))
    hl.bind(mod .. " + SHIFT + k", hl.dsp.window.move({ direction = "up" }))

    -- Workspaces 1-4
    for i = 1, 4 do
      hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
      hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
    end

    -- Alt+Tab: cycle windows and raise the focused one
    hl.bind("ALT + Tab", function()
      hl.dispatch(hl.dsp.window.cycle_next())
      hl.dispatch(hl.dsp.window.bring_to_top())
    end)

    -- Mouse: drag to move, right-drag to resize
    hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
    hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
  '';
}
