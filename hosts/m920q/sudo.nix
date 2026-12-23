# Passwordless `nh os switch`.
#
# nh elevates once, by running:
#   sudo env VAR=... <nh> __privileged '{"log_level":..,"op":{"NixosActivate":{..}}}'
# A bare NOPASSWD rule for `env` would allow any command as root, so the
# arguments are matched too. Anything that doesn't match (other nh actions,
# extra nix args, a changed request format) falls back to asking for a password.
#
# This narrows what runs without a password; it is not a security boundary.
# Whoever can switch to a configuration they wrote can become root.
{
  config,
  lib,
  ...
}: let
  user = "rocksus";
  nh = lib.escapeRegex "${config.programs.nh.package}/bin/nh";
  system = "/nix/store/[a-z0-9]{32}-nixos-system-${config.networking.hostName}-[A-Za-z0-9._+-]+";
  envVars = lib.concatStringsSep "|" [
    "HOME_MANAGER_BACKUP_EXT"
    "LOCALE_ARCHIVE"
    "NH_[A-Z_]+"
    "NIXOS_INSTALL_BOOTLOADER"
    "NIXOS_NO_CHECK"
    "NIX_(CONFIG|PATH|REMOTE|SSHOPTS|SSL_CERT_FILE|USER_CONF_FILES)"
    "PATH"
    "USER"
  ];
  bool = "(true|false)";
  request = lib.concatStrings [
    ''[{]"log_level":"[a-z]+","op":[{]"NixosActivate":[{]"action":"Switch",''
    ''"switch_to_configuration":"${system}/bin/switch-to-configuration",''
    ''"system":"${system}",''
    ''"continue_on_activation_failure":${bool},"install_bootloader":${bool},''
    ''"systemd_run":${bool},"nix_args":\[\][}][}][}]''
  ];
  args = "^((${envVars})=[^ ]* )*${nh} __privileged ${request}$";
in {
  security.sudo.extraRules = [
    {
      users = [user];
      runAs = "root";
      # sudo resolves `env` through the caller's PATH, so cover both locations.
      commands =
        map (env: {
          command = "${env} ${args}";
          options = ["NOPASSWD"];
        }) [
          "/etc/profiles/per-user/${user}/bin/env"
          "/run/current-system/sw/bin/env"
        ];
    }
  ];
}
