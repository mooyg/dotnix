{lib, ...}: let
  myvars = import ../../../vars {inherit lib;};
in {
  services.tailscale = {
    enable = true;
    # let the GUI (trayscale) control tailscale without sudo
    extraSetFlags = ["--operator=${myvars.username}"];
  };
}
