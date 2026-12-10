{...}: {
  system.stateVersion = "24.05";

  time.timeZone = "Asia/Kolkata";
  imports = [
    ./base/hyprland.nix
    ./base/nix.nix
    ./base/packages.nix
    ./base/nix-ld.nix
    ./base/users.nix
    ./base/docker.nix
    ./base/tailscale.nix
    ./base/remote-agent.nix
    ./base/fonts.nix
  ];
}
