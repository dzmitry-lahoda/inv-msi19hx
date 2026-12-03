{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.syncthing = {
    enable = true;
    guiAddress = "127.0.0.1:8384";
    overrideDevices = true;
    overrideFolders = true;
  };

  # Reuse the updater's API headers and PATCH to preserve the local reporting ID.
  systemd.user.services.syncthing-init.Service.ExecStartPost = lib.escapeShellArgs [
    (lib.getExe pkgs.curl)
    "--fail"
    "--silent"
    "--show-error"
    "--header"
    "@%t/syncthing-init/headers"
    "--request"
    "PATCH"
    "--json"
    (builtins.toJSON {
      urAccepted = 3;
      urSeen = 3;
    })
    "http://${config.services.syncthing.guiAddress}/rest/config/options"
  ];
}
