{
  darwin-modules,
  home-modules ? [],
  inputs,
  myvars,
  system,
  ...
}: let
  inherit (inputs) nixpkgs home-manager darwin;
in
  darwin.lib.darwinSystem {
    inherit system;
    modules =
      darwin-modules
      ++ [
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          # Rename files that would be overwritten instead of failing activation
          home-manager.backupFileExtension = "hm-backup";
          home-manager.extraSpecialArgs = {inherit inputs myvars;};
          home-manager.users."${myvars.username}".imports = home-modules;
        }
      ];
  }
