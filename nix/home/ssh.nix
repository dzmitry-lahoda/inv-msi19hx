{
  config,
  lib,
  pkgs,
  privateSshSettings,
  ...
}:

let
  tpmProvider = "${pkgs.tpm2-pkcs11}/lib/libtpm2_pkcs11.so";
  tpmPublicKey = "${config.home.homeDirectory}/.ssh/tpm-ecdsa.pub";
  sshPackage = pkgs.opensshWithKerberos;
  sshAdd = lib.getExe' sshPackage "ssh-add";
  addTpmKey = "${sshAdd} -s ${lib.escapeShellArg tpmProvider}";
in
{
  home.packages = with pkgs; [
    autossh
    mosh
    openssh-askpass
    rsync
    sshfs
    tpm2-pkcs11
    tpm2-tools
  ];

  services.ssh-agent = {
    enable = true;
    package = sshPackage;
    pkcs11Whitelist = [ "${tpmProvider}*" ];
  };

  home.shellAliases.ssh-add-tpm = ''SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/${config.services.ssh-agent.socket}" SSH_ASKPASS_REQUIRE=never ${addTpmKey}'';

  programs.bash.initExtra = ''
    if [[ -z "''${SSH_CONNECTION:-}" || -z "''${SSH_AUTH_SOCK:-}" ]]; then
      export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/${config.services.ssh-agent.socket}"
    fi

    if [[ -z "''${SSH_CONNECTION:-}" && -n "''${XDG_RUNTIME_DIR:-}" && -t 0 && -t 2 ]]; then
      (
        # Another terminal may already be prompting for the token PIN.
        ${lib.getExe' pkgs.util-linux "flock"} -n 9 || exit 0
        if [[ ! -S "$SSH_AUTH_SOCK" ]]; then
          ${lib.getExe' pkgs.systemd "systemctl"} --user start ssh-agent.service || exit 1
        fi
        if ! ${sshAdd} -T ${lib.escapeShellArg tpmPublicKey} 2>/dev/null; then
          SSH_ASKPASS_REQUIRE=never ${addTpmKey} && ${sshAdd} -T ${lib.escapeShellArg tpmPublicKey}
        fi
      ) 9>"$XDG_RUNTIME_DIR/ssh-agent-tpm.lock" || true
    fi
  '';

  programs.git.settings = {
    user.signingkey = tpmPublicKey;
    gpg.ssh.program = lib.getExe' sshPackage "ssh-keygen";
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    package = sshPackage;
    settings = privateSshSettings { inherit tpmPublicKey tpmProvider; };
  };
}
