{pkgs, ...}: {
  imports = [./animations-def.nix ./waybar.nix ./binds.nix ./hypridle.nix];
  home.packages = with pkgs; [grimblast swappy swaynotificationcenter wlogout libnotify pavucontrol];
  xdg.configFile."swappy/config".text = ''
    [Default]
    save_dir=$HOME/Pictures/Screenshots
    early_exit=true
  '';
  wayland.windowManager.hyprland = {
    enable = true;
    package = pkgs.hyprland;
    # Hyprland 0.57+ only reads ~/.config/hypr/hyprland.lua; hyprland.conf is no longer supported.
    configType = "lua";
    systemd = {
      enable = true;
      enableXdgAutostart = true;
      variables = ["--all"];
    };
    xwayland = {
      enable = true;
    };
    # Rendered as hl.config({ ... }); Stylix adds its colors here too.
    settings.config.input = {
      repeat_delay = 300;
      touchpad = {
        natural_scroll = true;
        disable_while_typing = true;
        scroll_factor = 0.8;
      };
    };
    extraConfig = ''
      -- Native resolution at 1x; Hyprland otherwise auto-picks 1.5x on the 1080p panel.
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

      hl.on("hyprland.start", function()
        hl.exec_cmd("killall -q waybar; sleep .5 && waybar")
      end)
    '';
  };
}
