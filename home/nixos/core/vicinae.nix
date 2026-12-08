{...}: {
  # Vicinae launcher (https://github.com/vicinaehq/vicinae); Stylix themes it.
  programs.vicinae = {
    enable = true;
    # Run the daemon so `vicinae toggle` opens instantly.
    systemd.enable = true;
    # Vim-style navigation: Ctrl+J / Ctrl+K to move down / up the list.
    settings.keybinding = "vim";
  };
}
