# Dotfiles — laghab/dotfiles

> **Clean. Minimal. Reproducible.**  
> This is not a museum of every config I've ever touched. It's the 400 KB that actually matter — window manager, terminal, shell, editor, and the scripts that glue it together. Everything else? `paru -S` gets it back.

---

## What's Here

```
├── .config/
│   ├── niri/              # Wayland compositor — animations, focus, noctalia integration
│   ├── noctalia/          # Status bar — monitor layout, widgets, idle behavior
│   ├── kitty/             # GPU terminal — fonts, opacity, resize hints
│   ├── ghostty/           # Modern terminal — matugen colors, shaders (submodules)
│   ├── atuin/             # Shell history — encrypted sync, search
│   ├── gh/                # GitHub CLI — auth, aliases
│   ├── git/               # Global gitignore
│   └── yadm/              # This repo's meta: .yadmignore, bootstrap, pkglist
├── .local/bin/            # 30 scripts — dotsync, agents, fanmon, t3, omp helpers, etc.
├── .zshrc / .bashrc / .bash_profile
├── .gitconfig
├── .config/starship.toml
├── pkglist-explicit.txt   # 242 packages — `paru -S --needed $(cat pkglist-explicit.txt)`
└── README.md              # This file
```

---

## Quick Start (Fresh Machine)

```bash
# 1. Base + AUR helper
sudo pacman -Syu --needed git base-devel yadm
tmp=$(mktemp -d) && git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin" && (cd "$tmp/paru-bin" && makepkg -si --noconfirm) && rm -rf "$tmp"

# 2. Clone dotfiles
yadm clone https://github.com/laghab/dotfiles.git

# 3. Secrets FIRST (from encrypted offsite backup)
#    ~/.ssh/  ~/.gnupg/  ~/.config/handy-android/release.jks

# 4. Decrypt yadm secrets (if any)
yadm decrypt

# 5. Run bootstrap — installs packages, targets, globals
~/.config/yadm/bootstrap

# 6. Manual steps (can't automate)
gh auth login
# Brave Sync → passwords/extensions
# Discord login
# Zoho Mail MCP (in jobs repo)
# Syncthing device pairing
```

---

## The `dotsync` Command

```bash
dotsync              # full sync: pull → commit local → push
dotsync pull         # only pull
dotsync push         # only push
dotsync status       # show status
dotsync diff         # show diff
dotsync add <files>  # stage files
dotsync commit       # commit
dotsync encrypt      # encrypt secrets
dotsync decrypt      # decrypt secrets
dotsync bootstrap    # run bootstrap after fresh clone
```

---

## What's NOT Here (And Why)

| Category | Restore Command |
|----------|-----------------|
| All 242 packages | `paru -S --needed $(cat pkglist-explicit.txt)` |
| npm globals (21st, astryx, vercel, freebuff) | `npm install -g @21st-dev/cli @astryxdesign/cli vercel freebuff` |
| pip user (openai, jiter, httpx2, youtube-transcript-api) | `pip install --user openai jiter httpx2 httpcore2 youtube-transcript-api` |
| uv tools (yt-dlp) | `uv tool install yt-dlp` |
| Rust targets | `rustup target add aarch64-linux-android i686-linux-android x86_64-linux-android` |
| Playwright browsers | `npx playwright install chromium` (or use Brave via MCP) |
| T3 Code tools | Auto on first run |
| oh-my-pi sessions | Regenerates on use |
| HuggingFace models | Auto on first Handy run |

---

## The Stack (What Actually Runs)

| Layer | Tool | Why |
|-------|------|-----|
| WM | **niri** | Scrollable-tiling Wayland, stable, scriptable |
| Bar | **noctalia** | Rust, declarative, widgets as plugins |
| Terminal | **kitty** / **ghostty** | GPU, ligatures, fast startup |
| Shell | **fish** (interactive) + **zsh** (scripts) | Atuin history, starship prompt |
| History | **atuin** | Encrypted sync, context-aware search |
| Editor | **zed** (primary) + **neovim** (remote) | Collaborative, fast, LSP-native |
| Agent | **kilo** / **t3code** / **opencode** / **omp** | Coding agents, different strengths |
| Browser | **Brave-Origin** | Privacy, jobs profile separate |
| Sync | **syncthing** | 47 GB across devices, no cloud |
| LaTeX | **texlive** | Resume pipeline, docs |
| Python | **uv** | Fast, isolated, replaces pip/venv |
| Node | **pnpm** + **bun** | Disk-efficient, fast |
| Rust | **rustup stable** | No toolchain sprawl |

---

## Secrets (Not In This Repo)

| Secret | Location | Recovery |
|--------|----------|----------|
| SSH keys | `~/.ssh/` | Encrypted offsite backup |
| GPG keys | `~/.gnupg/` | Encrypted offsite backup |
| Android keystore | `~/.config/handy-android/release.jks` | **Never lose this** — app updates impossible without it |
| GitHub token | `gh auth login` | Re-auth |
| Brave passwords | Brave Sync or re-enter | Sync chain |
| Discord | Re-login | — |
| Zoho MCP token | `.mcp.json` in jobs repo (gitignored) | Re-auth via Zoho |
| API keys | `.env` files, `~/.config/*/settings.json` | Password manager |

---

## Minimal Backup List (Only What Cannot Be Reinstalled)

```
~/.ssh/                          # SSH keys
~/.gnupg/                        # GPG keys
~/.config/handy-android/         # Android keystore + passwords
~/syncthing/                     # 47 GB — actual shared data
~/work/ ~/projects/              # Code, research
~/Documents/ ~/Pictures/         # Personal files
~/Videos/ ~/Desktop/ ~/Downloads/
~/trading/ ~/freellmapi/         # Projects with local state
```

**That's it.** Everything else is `paru -S` / `npm i -g` / `pip install` / `cargo install` away.

---

## Philosophy

> **You don't own your configs. You borrow them from the upstream.**  
> If a package maintainer changes a default, let them. If you need a tweak, put it here.  
> This repo is the *delta* between upstream and your workflow — nothing more.

---

## License

MIT — use what you want, improve what you can.

---

*Generated 2026-12-16. Regenerate after major changes: `yadm ls-files > manifest.txt`*
