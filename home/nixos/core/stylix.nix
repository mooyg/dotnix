{
  pkgs,
  specialArgs,
  ...
}: {
  imports = [
    specialArgs.inputs.stylix.homeModules.stylix
  ];

  stylix = {
    enable = true;
    # Stylix overlays conflict with home-manager.useGlobalPkgs
    overlays.enable = false;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
    polarity = "dark";
    opacity.terminal = 1.0;
    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 24;
    };
    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrains Mono";
      };
      sansSerif = {
        package = pkgs.montserrat;
        name = "JetBrains Mono";
      };
      serif = {
        package = pkgs.montserrat;
        name = "JetBrains Mono";
      };
      sizes = {
        applications = 12;
        terminal = 15;
        desktop = 11;
        popups = 12;
      };
    };
  };
}
