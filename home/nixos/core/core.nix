{pkgs, ...}: {
  home.packages = with pkgs; [
    iputils
    btop
    discord
    brave
    spotify
    kitty
    proton-pass
    t3code
  ];
}
