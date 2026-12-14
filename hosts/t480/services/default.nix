{
  imports = [
    ./wireguard.nix
    ./mixxx.nix
    ./teleport.nix
    ./desktop
  ];
  services = {
    gnome.gnome-keyring.enable = true;

    logind = {
      settings.Login = {
        HandleLidSwitch = "ignore";
        HandleLidSwitchDocked = "ignore";
        HandleLidSwitchExternalPower = "ignore";
      };
    };
  };
}
