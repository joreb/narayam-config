# Narayam / Paperclip Local Workspace

Self-contained local workspace for [**Narayam**](https://github.com/Ezhuthachan-Industries/narayam) (Ezhuthachan Industries' lazy-loaded fork of Paperclip AI), wired to Ollama (local + `:cloud` via OpenCode) and Google Antigravity (`agy`).

By default, `paperclip.sh` runs your local Narayam checkout at `~/Github/narayam` (overridable via `PAPERCLIP_FORK_DIR`) with `PAPERCLIP_UI_DEV_MIDDLEWARE=false` so it serves prebuilt static `ui/dist` without Vite dev-server overhead, and falls back to `node_modules/.bin/paperclipai` if the fork isn't present. Optional adapter filtering is supported via `PAPERCLIP_ENABLED_ADAPTERS` in `.env`.

## 1. Push this build to GitHub

Runtime state (`data/`), secrets (`.env`), and dependencies (`node_modules/`) are excluded via `.gitignore`.

```bash
git init
git add .
git commit -m "Initial Paperclip local workspace + Nix flake"
git branch -M main
git remote add origin git@github.com:<YOUR_USER>/<YOUR_REPO>.git
git push -u origin main
```

## 2. Set up on another PC

### Option A: NixOS module (recommended on NixOS)

Add this repo as a flake input in your NixOS `flake.nix`:

```nix
inputs.paperclip.url = "github:<YOUR_USER>/<YOUR_REPO>";
```

Import `inputs.paperclip.nixosModules.default` in your host configuration:

```nix
{
  services.paperclip-local = {
    enable = true;
    # Enables Node 24, pnpm, Ollama, and nix-ld (for embedded-postgres/opencode-ai/agy).
    # Once cloned and `pnpm install` has succeeded, you can optionally enable the service:
    service = {
      enable = false; # set to true after cloning & installing
      user = "youruser";
      workDir = "/home/youruser/paperclip";
    };
  };
}
```

Then clone and bootstrap:

```bash
git clone git@github.com:<YOUR_USER>/<YOUR_REPO>.git ~/paperclip
cd ~/paperclip
pnpm install
cp .env.example .env
./paperclip.sh onboard --yes
./paperclip.sh run
```

### Option B: Nix devShell / FHS (any Linux with Nix)

```bash
git clone git@github.com:<YOUR_USER>/<YOUR_REPO>.git ~/paperclip
cd ~/paperclip

# On NixOS without global nix-ld:
nix run .#fhs
# (or on non-NixOS Linux with Nix: `nix develop`)

pnpm install
cp .env.example .env
./paperclip.sh onboard --yes
./paperclip.sh run
```

## 3. Optional: Migrate your existing database & secrets (`data/` + `.env`)

Do **not** commit `data/` or `.env` to GitHub. Instead, stop Paperclip on the source PC and transfer them directly over SSH:

```bash
rsync -avh --progress \
  --exclude='data/instances/default/data/backups' \
  --exclude='data/instances/default/runtime/paperclip-runner' \
  /home/jsr/paperclip/data \
  /home/jsr/paperclip/.env \
  user@NEW_PC:/home/user/paperclip/
```

If the folder path changed on the new PC, update the stored paths in `config.json` (and `.env` if set):

```bash
sed -i 's|/home/jsr/paperclip|/home/user/paperclip|g' \
  ~/paperclip/data/instances/default/config.json \
  ~/paperclip/.env
./paperclip.sh doctor
./paperclip.sh run
```

## External logins to sign into on the new PC

- **Ollama**: sign in if using `:cloud` models (`ollama signin` / Ollama account)
- **Antigravity (`agy`)**: install & sign in, then run `./paperclip.sh runtime setup antigravity` if needed
