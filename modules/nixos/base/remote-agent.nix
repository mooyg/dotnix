# keep this laptop reachable as a T3 Code environment (prompts from phone)
{lib, ...}: let
  myvars = import ../../../vars {inherit lib;};
in {
  # start the user's t3code.service at boot, without a login session
  users.users."${myvars.username}".linger = true;

  # closing the lid while plugged in shouldn't suspend and kill running agents;
  # on battery it still suspends
  services.logind.settings.Login = {
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
}
