{
  pkgs,
  identityFile ? "inv-self.key",
}:

pkgs.writeShellScript "read-syncthing-api-key" ''
  identity="''${XDG_CONFIG_HOME:-$HOME/.config}/age/${identityFile}"
  exec ${pkgs.age}/bin/age --decrypt --identity "$identity" ${./syncthing-api-key.age}
''
