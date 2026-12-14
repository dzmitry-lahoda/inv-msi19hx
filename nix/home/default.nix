{
  config,
  pkgs,
  ...
}:

let

  oculante-wrapper = pkgs.writeShellApplication {
    name = "oculante";
    text = ''
      ${pkgs.lib.meta.getExe pkgs.nixgl.nixGLIntel} ${pkgs.lib.meta.getExe pkgs.oculante}
    '';
  };

  ledger-wrapper = pkgs.writeShellApplication {
    name = "ledger";
    text = ''
      ${pkgs.lib.meta.getExe pkgs.nixgl.nixGLIntel} ${pkgs.lib.meta.getExe pkgs.ledger-live-desktop} "$@"
    '';
  };

  freetube-wrapper = pkgs.writeShellApplication {
    name = "freetube";
    text = ''
      ${pkgs.lib.meta.getExe pkgs.nixgl.nixGLIntel} ${pkgs.lib.meta.getExe pkgs.freetube} "$@"
    '';
  };

in
#anki-wrapper = pkgs.writeShellApplication {
#  name = "anki";
#  text = ''
#    ${pkgs.lib.meta.getExe pkgs.nixgl.nixGLIntel} ${pkgs.lib.meta.getExe pkgs.anki}
#  '';
#};
#slack-wrapper = pkgs.writeShellApplication {
#  name = "slack";
#  text = ''
#    ${pkgs.lib.meta.getExe pkgs.nixgl.nixGLIntel} ${pkgs.lib.meta.getExe pkgs.slack}
#  '';
#};
#brave-wrapper = pkgs.writeShellApplication {
#  name = "brave";
#  text = ''
#    ${pkgs.lib.meta.getExe pkgs.nixgl.nixGLIntel} ${pkgs.lib.meta.getExe pkgs.brave}
#  '';
#};
{

  imports = [
    ./ai.nix
    ./ssh.nix
    ./syncthing.nix
  ];

  #xdg = {
  #  enable = true;
  #};
  programs =
    let
      myname = "dz";
    in
    {
      go.enable = true;
      helix = {
        enable = true;
        defaultEditor = true;
      };

      gpg = {
        enable = true;
        package = pkgs.gnupg.override { withTpm2Tss = true; };
      };

      bash = {
        enable = true;
        shellAliases = {
          pten = "trans pt:en";
          ll = "ls -la";
          nidex = toString (
            pkgs.writeShellScript "nidex" ''
              # Finish the TPM check before starting Codex so it never inherits this agent.
              ${config.lib.tpm.verifyKey} || {
                echo "nidex: TPM signature verification failed. Codex was not started." >&2
                exit 1
              }
              # Trust only the launch directory for this session.
              directory=$(${pkgs.jq}/bin/jq -n '$ENV.PWD') || exit 1
              exec ${pkgs.lib.getExe config.programs.codex.package} --yolo --profile nix \
                -c "projects={ $directory = { trust_level = 'trusted' } }" "$@"
            ''
          );
        };
        bashrcExtra = ''
          . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"
        '';
      };
      #bash = {
      #enable = true;
      #enableCompletion = true;
      #enableLsColors = true;
      #blesh.enable = true;
      #enableAutosuggestions = true;
      #enableSyntaxHighlighting = true;
      # oh-my-bash = {
      #   enable = true;
      #   plugins = [
      #     "command-not-found"
      #     "history"
      #     "history-substring-search"
      #   ];
      #   custom = "$HOME/.config/bash/custom";
      # };
      #};
      #obs-studio.enable = true;

      #brave = {
      #  enable = true;
      #};

      #chromium.enable = true;
      git = {
        enable = true;
        settings = {
          user = {
            email = "dzmitry@lahoda.pro";
            name = "dzmitry-lahoda";
          };
          commit.gpgsign = true;
          core.editor = "${pkgs.helix}/bin/hx";
          gpg.format = "ssh";
        };
      };
      jujutsu = {
        enable = true;
        settings.user = {
          inherit (config.programs.git.settings.user) name email;
        };
      };
      # vscode = {
      #   enable = true;
      #   extensions = with pkgs.vscode-extensions; [

      #     #wmaurer.change-case

      #     matklad.rust-analyzer
      #     yzhang.markdown-all-in-one
      #     #ms-azuretools.vscode-docker
      #     ms-vscode-remote.remote-ssh
      #     jnoortheen.nix-ide
      #     github.copilot
      #     vscode-extensions.reditorsupport.r

      #     mads-hartmann.bash-ide-vscode

      #     donjayamanne.githistory

      #     mhutchie.git-graph

      #     #janisdd.vscode-edit-csv

      #     mechatroner.rainbow-csv
      #     # nomicfoundation.hardhat-solidity

      #     streetsidesoftware.code-spell-checker

      #     serayuzgur.crates

      #     # yo1dog.cursor-align

      #     editorconfig.editorconfig

      #     ms-vscode.hexeditor

      #     # dtsvet.vscode-wasm

      #     # alexcvzz.vscode-sqlite
      #     foam.foam-vscode
      #     golang.go
      #     haskell.haskell
      #     ziglang.vscode-zig
      #   ];
      # };
    }
    // (import ./mail.nix);
  # note in home-manager
  # environment.etc = {
  #   "resolv.conf".text = "nameserver ns-207.awsdns-25.com\n";
  # };

  nix = {
    package = pkgs.nix;
    settings = {
      sandbox = "relaxed";
      experimental-features = [
        "flakes"
        "nix-command"
      ];
      narinfo-cache-negative-ttl = 0;
      system-features = [ "kvm" ];
      max-jobs = 2;
      cores = 24;
      auto-optimise-store = true;
      allow-import-from-derivation = true;
      gc-reserved-space = 18388608;
      http-connections = 32;
      http2 = true;
      min-free = 100000000000;
      max-free = 1000000000000;
      # keep-outputs = true;
      # keep-derivations = true;

      substitute = true;
      trusted-users = [
        "dz"
        "root"
        "dzmitry-lahoda"
        "dzmitry"
      ];

      substituters = [
        "https://nix-community.cachix.org/"
        "https://cache.nixos.org/"
        "https://nixpkgs-update.cachix.org"
      ];

      trusted-public-keys = [
        "nixpkgs-update.cachix.org-1:6y6Z2JdoL3APdu6/+Iy8eZX2ajf09e4EE9SnxSML1W8="
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="      
      ];
    };
  };
  # nixpkgs = {
  #   config = {
  #     allowUnfree = true;
  #     extra-substituters = true;

  #     allowUnfreePredicate =
  #       pkg:
  #       builtins.elem (pkgs.lib.getName pkg) [
  #         "vscode"
  #         "vscode-extension-github-copilot"
  #         "vscode-extension-ms-vscode-remote-remote-ssh"
  #         "slack"
  #         "gh"
  #         "nvidia"
  #         "vscode-extensions.reditorsupport.r"
  #         "vscode-extensions.davidlday.languagetool-linter"
  #         "claude-code"
  #       ];
  #   };
  # };
  # not in home
  # networking.nameservers = [ "ns-207.awsdns-25.com" ];

  # not in home
  #virtualisation.docker.enable = true;
  #systemd = {
  #  user = {
  #    services = {
  #      github-runner = {
  #        Service = {
  #          ExecStart = "${pkgs.github-runner}";
  #          WorkingDirectory = "~/";
  #          Restart = "Always";
  #        };
  #     };
  #    };
  #  };
  #};
  services = {
    gpg-agent = {
      enable = true;
      extraConfig = ''
        tpm2daemon-program ${config.programs.gpg.package}/libexec/tpm2daemon
      '';
    };

    # nginx.virtualHosts = {
    #   "_" = {
    #     addSSL = true;
    #     enableACME = true;
    #     root = "/var/www/default";
    #     locations."/" = {
    #       root = pkgs.runCommand "testdir" { } ''
    #         mkdir "$out"
    #         echo "love is all you need" > "$out/index.html"
    # :      '';
    #     };
    #     locations."/substrate/client" = {
    #       proxyPass = "ws://34.88.1.226:9944";
    #       proxyWebsockets = true;
    #     };
    #   };
    # };

    # this requiest boot and kernel, so cannot do like that - need custom service
    #kubo = {
    # enable = true;
    # user = "dz";
    # group = "dz";
    # autoMount = true;
    # localDiscovery = true;
    #};
  };
  home = {
    file.".ssh/tpm-ecdsa.pub".text = "${(import ./identity.nix).sshPublicKey}\n";
    sessionVariables = {
      SSH_ASKPASS = "${pkgs.openssh-askpass}/libexec/gtk-ssh-askpass";
      SSH_ASKPASS_REQUIRE = "force";
    };
    stateVersion = "24.05";
    username = "dz";
    homeDirectory = "/home/dz";
    packages =
      let

        netboot = [
          pkgs.ipxe
          pkgs.cdrtools
          pkgs.qemu
          pkgs.mtools
        ];
        python-packages =
          ps: with ps; [
            numpy
            cvxpy
            wheel
            virtualenv
            pillow
            opencv-python-headless
            (buildPythonPackage rec {
              pname = "augraphy";
              version = "8.2.6";
              pyproject = true;
              src = pkgs.fetchPypi {
                inherit pname version;
                hash = "sha256-vN28pbGKPzCUcMofPSLJq89d/26GqD/9RWBC9iba+hw=";
              };
              build-system = [ setuptools wheel ];
              postPatch = ''
                substituteInPlace setup.py --replace-fail '"opencv-python >=' '"opencv-python-headless >='
              '';
              dependencies = [
                matplotlib
                numba
                numpy
                opencv-python-headless
                pillow
                requests
                scikit-image
                scikit-learn
                scipy
              ];
              pythonImportsCheck = [ "augraphy" ];
            })
          ];
        python = pkgs.python3.withPackages python-packages;
        ide = import ../packages/ide.nix { inherit pkgs; };
        chats = import ../packages/chat.nix { inherit pkgs; };
        docs = with pkgs; [
          pandoc
          mermaid-cli
          graphviz
          (typst.withPackages (ps: [
            ps.diagraph_0_3_7
            ps.merman_0_3_0
          ]))
          typstyle
          poppler-utils
          qpdf
          tectonic
        ];
        images = with pkgs; [
          graphicsmagick
          photoqt
          digikam
        ];
      in
      with pkgs;
      netboot

      ++ [
        freetube-wrapper
        invidious
      ]
      ++ chats
      ++ ide
      ++ docs
      ++ images
      ++ [
        nodejs
        bun
      ]
      ++ [
        pgcli
      ]
      ++ [
        lean4 # contains elan
        poetry
        maturin
        python
        zed-editor
        uv
        (rWrapper.override {
          packages = with rPackages; [
            devtools
            OpenRepGrid
            rgl
          ];
        })
        # dust
        ledger-wrapper
        # rmesg
        #glib.dev
        #libiconv
        #tp-note
        # xz
        act
        alejandra
        ast-grep
        attr
        bandwhich
        bat
        bottom
        cachix
        cargo-limit
        cmake
        dasel
        delta
        direnv
        eza
        fd
        fzf
        ripgrep-all
        fsearch
        gh
        oculante-wrapper
        nasm
        git-lfs
        gopls
        google-chrome
        grpcurl
        haskell.compiler.ghcHEAD
        languagetool
        languagetool-rust
        fasttext
        opentofu
        kdePackages.dolphin
        home-manager
        hwinfo
        nurl
        hyperfine
        jq
        kubo
        languagetool
        lazygit
        llvm
        nginx
        nix
        nix-tree
        nixd
        nixfmt
        nixgl.nixGLIntel
        openssl
        openssl.dev
        pijul
        pkg-config
        procs
        protobuf
        radianWrapper
        rclone
        rclone-browser
        remmina
        ripgrep
        rocksdb
        rust-script
        rust-toolchain
        ryubing
        sad
        sd
        shadow
        sqlfluff
        starship
        tigervnc
        translate-shell
        watchexec
        websocat
        xan
        yarn
        yt-dlp
        zoxide
      ];

  };
}

# [Desktop Entry]
# Name=ledger
# Exec=/usr/bin/ledger %u
# NoDisplay=true
# Type=Application
# MimeType=x-scheme-handler/ledgerlive;
