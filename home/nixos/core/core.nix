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
    ffmpeg # video renders and test footage (needs libass for captions)
    openssl # key generation in project setup scripts
    trayscale # tailscale GUI / tray icon
    google-cloud-sdk # gcloud CLI
  ];
}
