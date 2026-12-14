{
  config,
  lib,
  pkgs,
  privateSshSettings,
  ...
}:

let
  tpmPackage = pkgs.tpm2-pkcs11.override { fapiSupport = false; };
  tpmProvider = "${tpmPackage}/lib/libtpm2_pkcs11.so";
  tpmPublicKey = "${config.home.homeDirectory}/.ssh/tpm-ecdsa.pub";
  tpmKeySource = config.home.file.".ssh/tpm-ecdsa.pub".source;
  sshPackage = pkgs.opensshWithKerberos;
  sshKeygen = lib.getExe' sshPackage "ssh-keygen";
  sshAdd = lib.getExe' sshPackage "ssh-add";
  withTpmAgent =
    name: command:
    let
      run = pkgs.writeShellScript name ''
        if (: </dev/tty) 2>/dev/null; then
          export SSH_ASKPASS_REQUIRE=never
        fi
        ${sshAdd} -s ${lib.escapeShellArg tpmProvider} || exit
        exec ${command} "$@"
      '';
    in
    "${lib.getExe' sshPackage "ssh-agent"} -P ${lib.escapeShellArg "${tpmProvider}*"} ${run}";
  signWithTpm = withTpmAgent "sign-with-tpm" sshKeygen;
  gitSshProgram = pkgs.writeShellScript "git-ssh-signing" ''
    if [[ "$1" == -Y && "$2" == sign ]]; then
      exec ${signWithTpm} "$@"
    fi
    exec ${sshKeygen} "$@"
  '';
in
{
  # ssh-add -T signs and verifies a challenge against the pinned public key.
  lib.tpm.verifyKey = withTpmAgent "verify-tpm-key" "${sshAdd} -T ${tpmKeySource}";

  home.packages = with pkgs; [
    autossh
    mosh
    openssh-askpass
    rsync
    sshfs
    tpmPackage
    tpm2-tools
  ];

  services.ssh-agent = {
    enable = true;
    package = sshPackage;
  };

  programs.bash.initExtra = ''
    if [[ -z "''${SSH_CONNECTION:-}" || -z "''${SSH_AUTH_SOCK:-}" ]]; then
      export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/${config.services.ssh-agent.socket}"
    fi
  '';

  programs.git.settings = {
    user.signingkey = tpmPublicKey;
    gpg.ssh.program = "${gitSshProgram}";
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    package = sshPackage;
    settings =
      lib.mapAttrs
        (
          _: options:
          if options ? PKCS11Provider then
            options
            // {
              IdentityAgent = "none";
              AddKeysToAgent = "no";
              ControlPath = "none";
            }
          else
            options
        )
        (privateSshSettings {
          inherit tpmPublicKey tpmProvider;
        });
  };
}
