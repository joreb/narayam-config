{
  description = "Local Narayam (Ezhuthachan-Industries/narayam) workspace (OpenCode + Ollama + Antigravity)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs supportedSystems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # Development shell: `nix develop`
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            nodejs_24
            pnpm
            git
            curl
          ];

          shellHook = ''
            echo "Narayam dev shell ready (node $(node -v), pnpm $(pnpm -v))"
            echo "First run: pnpm install && cp -n .env.example .env && ./narayam.sh onboard --yes"
            echo "Start:     ./narayam.sh run"
          '';
        };
      });

      # FHS runner for NixOS without needing global nix-ld: `nix run .#fhs`
      packages = forAllSystems (pkgs: {
        fhs = pkgs.buildFHSEnv {
          name = "narayam-fhs";
          targetPkgs = p: with p; [
            nodejs_24
            pnpm
            git
            curl
            bash
            coreutils
            stdenv.cc.cc.lib
            zlib
            openssl
            libuuid
          ];
          runScript = "bash";
        };
      });

      # NixOS module: import `inputs.narayam-config.nixosModules.default` in your NixOS config
      nixosModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.services.narayam-local;
        in
        {
          options.services.narayam-local = {
            enable = lib.mkEnableOption "Narayam local AI workspace dependencies";

            enableOllama = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Enable the local Ollama service required by config/opencode.json.";
            };

            enableNixLd = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Enable nix-ld with libraries needed by embedded-postgres, opencode-ai, and agy.";
            };

            service = {
              enable = lib.mkEnableOption "systemd service for Narayam (enable after cloning & building)";

              user = lib.mkOption {
                type = lib.types.str;
                default = "jsr";
                description = "System user that owns the narayam-config directory.";
              };

              workDir = lib.mkOption {
                type = lib.types.str;
                default = "/home/jsr/Github/narayam-config";
                description = "Absolute path to the cloned narayam-config repository.";
              };
            };
          };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = with pkgs; [
              nodejs_24
              pnpm
            ];

            services.ollama.enable = lib.mkIf cfg.enableOllama true;

            programs.nix-ld = lib.mkIf cfg.enableNixLd {
              enable = true;
              libraries = with pkgs; [
                stdenv.cc.cc.lib
                zlib
                openssl
                libuuid
              ];
            };

            systemd.services.narayam = lib.mkIf cfg.service.enable {
              description = "Narayam Local Server";
              after = [ "network.target" ] ++ lib.optional cfg.enableOllama "ollama.service";
              wantedBy = [ "multi-user.target" ];

              path = with pkgs; [
                nodejs_24
                pnpm
                bash
                coreutils
                git
                curl
              ];

              serviceConfig = {
                Type = "simple";
                User = cfg.service.user;
                WorkingDirectory = cfg.service.workDir;
                ExecStart = "${cfg.service.workDir}/narayam.sh run";
                Restart = "on-failure";
                RestartSec = "5s";
              };
            };
          };
        };
    };
}
