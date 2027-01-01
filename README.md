# Narayam Config (`joreb/narayam-config`)

Self-contained local workspace for [**Narayam**](https://github.com/Ezhuthachan-Industries/narayam) (Ezhuthachan Industries' lazy-loaded fork of Paperclip AI), wired to Ollama (local + `:cloud` via OpenCode) and Google Antigravity (`agy`).

By default, `./narayam.sh` (and compatibility wrapper `./paperclip.sh`) runs your local Narayam checkout at `~/Github/narayam` (overridable via `NARAYAM_DIR` or `PAPERCLIP_FORK_DIR`) with `PAPERCLIP_UI_DEV_MIDDLEWARE=false` so it serves prebuilt static `ui/dist` without Vite dev-server overhead. If the local fork isn't built yet, it falls back to `node_modules/.bin/paperclipai`. Optional adapter filtering is supported via `PAPERCLIP_ENABLED_ADAPTERS` in `.env`.

## Quickstart (with `joreb/nix-config`)

If you use [`joreb/nix-config`](https://github.com/joreb/nix-config), run:

```bash
narayam-up        # Clones/builds Narayam & narayam-config (if missing), onboards, and starts server
narayam doctor    # Run diagnostics from any directory
```

## Standalone Setup on Another PC

Runtime state (`data/`), secrets (`.env`), and dependencies (`node_modules/`) are excluded via `.gitignore`.

### Option A: NixOS module

Add this repo as a flake input in your NixOS `flake.nix`:

```nix
inputs.narayam-config.url = "github:joreb/narayam-config";
```

Import `inputs.narayam-config.nixosModules.default` in your host configuration:

```nix
{
  services.narayam-local = {
    enable = true;
    service = {
      enable = false; # set to true after cloning & installing
      user = "youruser";
      workDir = "/home/youruser/Github/narayam-config";
    };
  };
}
```

Then clone and bootstrap:

```bash
git clone -b custom-slim https://github.com/Ezhuthachan-Industries/narayam.git ~/Github/narayam
(cd ~/Github/narayam && pnpm install && pnpm build)

git clone https://github.com/joreb/narayam-config.git ~/Github/narayam-config
cd ~/Github/narayam-config
cp -n .env.example .env
./narayam.sh onboard --yes
./narayam.sh run
```

### Option B: Nix devShell / FHS (any Linux with Nix)

```bash
git clone https://github.com/joreb/narayam-config.git ~/Github/narayam-config
cd ~/Github/narayam-config

# On NixOS without global nix-ld:
nix run .#fhs
# (or on non-NixOS Linux with Nix: `nix develop`)

cp -n .env.example .env
./narayam.sh onboard --yes
./narayam.sh run
```

## Migrate Existing Database & Secrets (`data/` + `.env`)

Do **not** commit `data/` or `.env` to GitHub. Stop Narayam on the source PC and transfer them over SSH:

```bash
rsync -avh --progress \
  --exclude='data/instances/default/data/backups' \
  --exclude='data/instances/default/runtime/paperclip-runner' \
  ~/Github/narayam-config/data \
  ~/Github/narayam-config/.env \
  user@NEW_PC:~/Github/narayam-config/
```

If the home path changed on the new PC, update stored paths in `config.json`:

```bash
sed -i 's|/home/jsr/Github/narayam-config|/home/user/Github/narayam-config|g' \
  ~/Github/narayam-config/data/instances/default/config.json
./narayam.sh doctor
./narayam.sh run
```

## External Logins on a New PC

- **Ollama:** sign in if using `:cloud` models (`ollama signin`)
- **Antigravity (`agy`):** install & sign in, then run `./narayam.sh runtime setup antigravity` if needed
