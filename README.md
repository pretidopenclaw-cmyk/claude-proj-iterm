# claude-proj

Switch between [Claude Code](https://claude.com/claude-code) project sessions in **iTerm2**, with per-project visuals: tab title, tab color, and a badge.

Running several `claude` sessions across different repos in different tabs gets confusing fast — they all look the same. `claude-proj` keeps a small registry of your projects and, for each one, colors the tab, sets the title, and stamps a badge so you always know which project a tab belongs to. It can also open a fresh iTerm2 tab, `cd` into a project, and launch `claude` for you in one command.

## Features

- **Per-project tab styling** — colored tab (iTerm2 tab color), title, and iTerm2 badge.
- **One-command launch** — `claude-proj sendy` opens a new iTerm2 tab in `~/repo/sendy`, styles it, and runs `claude`.
- **Auto-restyle on `cd`** — a zsh hook re-applies the right visuals whenever you `cd` into a registered project (and clears them when you leave).
- **`fzf` picker** — run `claude-proj` with no arguments to pick a project interactively.
- **Bulk import** — `claude-proj import ~/repo` scans a directory and registers projects (with deterministic auto-colors).
- **Zero dependencies** — pure Python 3.11+ standard library. `fzf` is optional (only for the interactive picker / import). iTerm2 + `osascript` are needed only for `launch`.

## Requirements

- macOS with [iTerm2](https://iterm2.com/)
- Python 3.11+ (uses `tomllib` from the stdlib)
- `zsh` (for the auto-restyle integration)
- [`fzf`](https://github.com/junegunn/fzf) — optional, for interactive selection and `import`

## Install

```sh
git clone https://github.com/pretidopenclaw-cmyk/claude-proj-iterm.git ~/repo/claude-proj
```

Put the `claude-proj` script on your `PATH` (symlink it somewhere already on your `PATH`):

```sh
ln -s ~/repo/claude-proj/claude-proj /opt/homebrew/bin/claude-proj   # or /usr/local/bin, ~/.local/bin, ...
```

Source the zsh integration from your `~/.zshrc`:

```sh
echo 'source ~/repo/claude-proj/claude-proj.zsh' >> ~/.zshrc
```

Open a new shell (or `source ~/.zshrc`) and you're set.

## Usage

```
claude-proj [launch] [name]   Open a new iTerm2 tab for <name>, cd there, style it, run `claude`.
                              No name → pick with fzf.  --no-claude to skip launching claude.
claude-proj list | ls         List registered projects.
claude-proj add [name]        Register a project (defaults to the current directory).
                              --path --icon --color --badge --force
claude-proj remove | rm <name>   Remove a project.
claude-proj here [name]       Style the *current* tab (auto-detects the project from $PWD if no name).
claude-proj reset             Remove styling from the current tab.
claude-proj import <dir>      Scan <dir> (e.g. ~/repo) and register projects. --all to skip fzf, --force to overwrite.
claude-proj edit              Open the registry in $EDITOR.
```

Tip: the first word doesn't have to be a subcommand — `claude-proj sendy` is the same as `claude-proj launch sendy`.

### Quick start

```sh
cd ~/repo/my-project
claude-proj add --icon 🚀 --color '#10b981'
claude-proj my-project          # opens a styled iTerm2 tab and starts claude
```

## How it works

Three pieces:

### 1. `claude-proj` — the CLI (Python)

A single-file script (stdlib only). Its state lives in a TOML registry at `~/.config/claude-proj/projects.toml`, one section per project:

```toml
[sendy]
path = "/Users/you/repo/sendy"
icon = "📧"
color = "#10b981"
badge = "SENDY"
```

- **Styling** is done with terminal escape sequences: `ESC]0;…` (window/tab title — OSC 0), `ESC]1337;SetBadgeFormat=<base64>` (iTerm2 badge — OSC 1337), and `ESC]6;1;bg;{red,green,blue};brightness;N` (iTerm2 *tab color* — OSC 6, one sequence per RGB component; `reset` sends `ESC]6;1;bg;*;default`).
- **`launch`** drives iTerm2 via AppleScript (`osascript`): it creates a new tab and writes `cd <path> && claude-proj here <name> && clear && claude` into it.
- **`import`** derives a stable color per project from `md5(name)` → HSL → hex, so the same name always gets the same color.
- **`_lookup`** is a hidden subcommand that prints `icon|name|color|badge` for the current directory — it's what the zsh integration calls.

### 2. `claude-proj.zsh` — the shell integration

Source it from `~/.zshrc`. It registers two `zsh` hooks:

- `chpwd` → on every directory change, calls `claude-proj _lookup`; if `$PWD` is a registered project it applies the title, badge, color, and sets an iTerm2 *user variable* `projectName` (so the tab title format can use it); otherwise it clears everything.
- `precmd` → re-emits the tab title before each prompt, because most commands overwrite it.

It also runs once when the shell starts, so existing tabs pick up their visuals.

### 3. `~/.config/claude-proj/projects.toml` — your registry

Created/edited by `add`, `remove`, `import`, `edit`. Not part of this repo — see [`projects.toml.example`](projects.toml.example) for the format.

## Notes / limitations

- iTerm2-specific (uses iTerm2 proprietary escape codes and AppleScript). The styling escape codes are harmless no-ops in other terminals, but `launch` won't work.
- `launch` opens the tab in the **current** iTerm2 window.
- Tested on macOS with `zsh`. Other shells would need their own equivalent of `claude-proj.zsh`.

## License

[MIT](LICENSE)
