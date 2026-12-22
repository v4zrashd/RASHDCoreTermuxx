# V4Z Core — Modular Termux Dev Environment

One CLI to install and manage a Termux development setup: languages, everyday tools, an editor, databases, AI coding assistants, automation, terminal styling and the shell — module by module, with simple commands. Version 2 is a multi-file framework: one command file per command, one module file per module, one install script per tool — so a new tool is a new file, not a new edit in a giant script.

Built by **V4Z RASHD** — Telegram: [@ZeroTeam12](https://t.me/ZeroTeam12)

## Install (Termux)

```bash
curl -fsSL https://raw.githubusercontent.com/v4zrashd/RASHDCoreTermuxx/main/install.sh | bash
v4zcore
```

Or install from a clone:

```bash
git clone https://github.com/v4zrashd/RASHDCoreTermuxx.git
cd RASHDCoreTermuxx
bash install.sh
v4zcore
```

Re-running `install.sh` updates an existing install. Remove it with `bash uninstall.sh` (or `v4zcore uninstall self`).

## Commands

| Command | What it does |
|---|---|
| `v4zcore` | Help screen |
| `v4zcore list` | List all modules |
| `v4zcore list <module>` | Tools inside a module, with installed/not-installed status |
| `v4zcore show <module>` | What a module contains and how each tool is installed |
| `v4zcore install <module>` | Install a module (AI shows a selector: pick one, or all) |
| `v4zcore install <module> --<tool>` | Install only the picked tools |
| `v4zcore update` | `pkg update` + `pkg upgrade`, plus updates for installed npm tools |
| `v4zcore update <module> [--tool]` | Update a module or specific tools |
| `v4zcore uninstall <module> [--tool]` | Remove module tools |
| `v4zcore uninstall self` | Remove V4Z Core completely (asks first; notes are kept) |
| `v4zcore reinstall <module> [--tool]` | Uninstall + install |
| `v4zcore open [tool]` | Open documentation in the browser |
| `v4zcore env set` | Add/update a shell variable (value typed hidden, stored in `.bashrc`/`.zshrc`) |
| `v4zcore env unset [NAME]` | Remove a v4zcore-managed variable |
| `v4zcore env ls` | List managed variable names (values never printed) |
| `v4zcore brain save <title>` | Save a note (body from stdin) into `~/.v4zcore/brain/` |
| `v4zcore brain search <word>` | Find notes containing a word |
| `v4zcore brain ls` / `show <slug>` | List notes / print one note |
| `v4zcore pg init` | Create the PostgreSQL data directory (once) |
| `v4zcore pg start` / `stop` / `status` | Manage the local PostgreSQL server |
| `v4zcore init python [dir]` | Create a small Python starter project |
| `v4zcore init node [dir]` | Create a small Node starter project |
| `v4zcore init react [dir]` | Create a React (Vite) starter: package.json, index.html, src/main.jsx |
| `v4zcore init express [dir]` | Create an Express starter: package.json, index.js |
| `v4zcore init next [dir]` | Create a Next.js starter: app/layout.js, app/page.js, next.config.js |
| `v4zcore init nest [dir]` | Create a NestJS starter: src/main.ts, app.module, app.controller |
| `v4zcore voice [agent]` | Speak into the mic, review in nvim, send to an AI agent |
| `v4zcore version` | Print version |

Add `--dry-run` anywhere to print the pkg/npm commands without running them:

```bash
v4zcore install ai --claude --dry-run
```

## Modules

| Module | Contents |
|---|---|
| `lang` | python, nodejs, php, golang, rust, perl, clang |
| `dev` | git, curl, wget, jq, fzf, bat, lsd, gh |
| `editor` | neovim |
| `db` | sqlite, postgresql, mariadb |
| `ai` | opencode, cline, claude, codex, gemini, qwen, crush, kilocode (installed globally via npm; needs Node.js first) |
| `shell` | zsh, zsh-autosuggestions, zsh-syntax-highlighting (plugins installed, source lines printed) |
| `npm` | typescript, prettier, nodemon, live-server, vercel (global npm packages) |
| `auto` | n8n workflow automation (global npm package; run `n8n start`, open http://localhost:5678) |
| `ui` | figlet, termux-styling (terminal look and banner tools) |

## AI agents

`v4zcore install ai` shows an arrow-key selector — pick the one you need, or "All 8 tools". Each agent is installed globally via npm:

| Agent | npm package | Binary |
|---|---|---|
| OpenCode | `opencode-ai` | `opencode` |
| Cline | `cline` | `cline` |
| Claude Code | `@anthropic-ai/claude-code` | `claude` |
| Codex | `@openai/codex` | `codex` |
| Gemini CLI | `@google/gemini-cli` | `gemini` |
| Qwen Code | `@qwen-code/qwen-code` | `qwen` |
| Crush | `@charmland/crush` | `crush` |
| Kilo Code CLI | `@kilocode/cli` | `kilo` |

Installing OpenCode asks for a Gonka API key and writes the free Gonka provider config to `~/.config/opencode/opencode.json` (press Enter to skip; the key is never printed).

Cline has no Android build (`@cline/cli-android-arm64` does not exist on npm), so v4zcore installs it inside a proot Ubuntu (linux-arm64, where the platform package exists) and puts a `cline` wrapper in `$PREFIX/bin` — `cline` just works afterwards. The first Cline install downloads Ubuntu (a few hundred MB, a few minutes).

`v4zcore voice` sends a spoken prompt to an agent: `opencode run`, `claude -p`, `kilo run`, `cline`. It needs the Termux:API package + app, and Neovim. `v4zcore voice text` just prints the transcribed prompt.

## Notes

- Termux only: packages come from the Termux `pkg` repositories and global `npm`.
- Every install auto-installs what it needs (Node.js for npm agents, proot-distro + Ubuntu for Cline) and verifies the tool actually runs (`--version` must exit 0) — a shim that exists but crashes is reinstalled, never reported as "already installed".
- `env` values are written only to your own rc file and are never printed back.
- The AI module needs Node.js: run `v4zcore install lang --nodejs` first.
- Installing a database package does not start any server; for PostgreSQL use the `v4zcore pg` helper, other databases are run the usual Termux way.
- The help screen shows one rotating tip per day (banner tips).
- `v4zcore open` also knows n8n, next, nest, react, express and figlet docs.
- Brain notes are plain markdown files in `~/.v4zcore/brain/` — yours to edit, copy or delete any time.
- V4Z Core checks for updates once a day in the background and shows an "Update Available" banner when a new version exists. Update by re-running the installer.

## Project structure

```
.
├── install.sh            6-step installer (deps, framework, binary link, verify)
├── uninstall.sh          removes the binary link + framework (notes kept by default)
├── README.md
└── core
    ├── bin
    │   └── v4zcore       entry point: location, bootstrap, update check, dispatch
    ├── cli
    │   ├── core.sh       dispatcher + help screen
    │   └── commands      one file per command (install, update, uninstall,
    │                     reinstall, list, show, open, env, brain, pg,
    │                     init, voice)
    ├── modules           one file per module (ai, lang, dev, editor, db, shell, npm, auto, ui)
    ├── tools
    │   ├── ai            all.sh registry + one install.sh per agent (8)
    │   ├── lang/dev/editor/db/shell/npm
    │   │                 all.sh registry + one install.sh per tool
    └── utils             bootstrap (import), env (version + paths),
                          colors, banner, log (UI: boxes, tables,
                          arrow-key selector, spinner, progress bar)
```

To add a tool: create `core/tools/<module>/<tool>/install.sh` with `install_<tool>`, `uninstall_<tool>`, `update_<tool>`, `reinstall_<tool>`, then register it in `core/tools/<module>/all.sh`. Nothing else changes.

---

© V4Z RASHD — [@ZeroTeam12](https://t.me/ZeroTeam12)

## Credits

Feature benchmark and inspiration: **W8SOJIB** (W8Core-Termux-Modedd, MIT License).

V4Z Core itself is an original implementation, designed and written from scratch for **V4Z RASHD** ([@ZeroTeam12](https://t.me/ZeroTeam12)). Version 2 follows the same architecture (multi-file framework, per-tool install scripts, arrow-key selector, UI library, voice command, daily update check) with its own code; no code is shared between the two projects.
