{
  config,
  pkgs,
  antigravity-nix,
  agy-conductor,
  agy-postgres,
  llm-agents,
  ...
}:
let
  antigravity = antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system};
  agy = antigravity.google-antigravity-cli;
  inherit (llm-agents.packages.${pkgs.stdenv.hostPlatform.system}) codex chatgpt;
in
{
  targets.genericLinux.nixGL.packages = pkgs.nixgl;

  home.packages = [
    (config.lib.nixGL.wrap antigravity.google-antigravity)
    agy
    (pkgs.writeShellApplication {
      name = "antigravity-acp";
      text = ''
        exec "${pkgs.lib.getExe agy}" acp "$@"
      '';
    })
    (config.lib.nixGL.wrap chatgpt)
    (pkgs.callPackage ../packages/openai-cli/package.nix { })
  ];

  programs.codex = {
    enable = true;
    package = codex;
  };

  systemd.user.services.codex-app-server = {
    Unit.Description = "Codex app server";
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.lib.getExe codex} app-server --listen unix://";
      WorkingDirectory = "%h";
      UMask = "0077";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "default.target" ];
  };

  home.file = {
    ".codex/nix.config.toml".source = (pkgs.formats.toml { }).generate "codex-nix-profile.toml" {
      model = "gpt-6.3-astra";
      features.tui_workspace = false;
    };
    ".gemini/config/plugins/conductor".source = agy-conductor;
    ".gemini/config/plugins/postgres".source = agy-postgres;
  };
}
