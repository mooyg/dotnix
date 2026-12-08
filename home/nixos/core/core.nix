{pkgs, ...}: {
  home.packages = with pkgs; [
    iputils
    btop
    discord
    brave
    spotify
    kitty
    proton-pass
    anomaly-hex # Hex voice dictation
  ];
}
