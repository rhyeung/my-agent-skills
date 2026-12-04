# Personal Agent Skills

Portable `SKILL.md` collection for **Antigravity CLI (`agy`)**, **Qwen Code**, and **OpenCode** (no `npx` required — uses Bash and standard Linux/macOS tools).

---

## Installation (No `npx`)

Clone the repository once:

```bash
git clone <your-github-repo-url> ~/Projects/my-agent-skills
```

Run [install.sh](install.sh) to copy skills and plugins into `~/.local/share/agent-skills` (or `$XDG_DATA_HOME/agent-skills`) and link them only for CLI clients found in `PATH` (`agy`, `qwen`, `opencode`):

```bash
~/Projects/my-agent-skills/install.sh
```

### Installer Parameters

| Flag | Default | Description |
| :--- | :--- | :--- |
| `-a, --agent <target>` | `all` | Target CLI: `all`, `agy`, `qwen`, or `opencode` |
| `-s, --skill <name>` | `all` | Install or uninstall a single skill or plugin by folder name |
| `-u, --uninstall` | `false` | Remove client symlinks/extensions (and staged copy when `agent=all`) |
| `-f, --force` | `false` | Link/configure even if the CLI binary is not in `PATH` |
| `-h, --help` | — | Show usage help |

Examples:

```bash
# Stage all skills to ~/.local/share/agent-skills and link installed CLIs
~/Projects/my-agent-skills/install.sh

# Install only the nvim skill for Qwen Code
~/Projects/my-agent-skills/install.sh --agent qwen --skill nvim

# Uninstall lazygit from OpenCode
~/Projects/my-agent-skills/install.sh --agent opencode --skill lazygit --uninstall
```

### How It Works

1. **Staging**: Copies `skills/<name>` into `~/.local/share/agent-skills/<name>` and `plugins/<name>` into `~/.local/share/agent-skills/plugins/<name>` so clients never symlink directly into your Git working tree.
2. **MCP Tool Installation**: Installs `nvim-mcp` via `uv tool install nvim-mcp` (`~/.local/bin/nvim-mcp`) when staging the `nvim` plugin.
3. **CLI Detection**: Checks `command -v agy`, `command -v qwen`, and `command -v opencode` before creating links or configs.
4. **Client Linking**:
   - **Antigravity CLI (`agy`)**: Symlinks skills to `~/.gemini/config/skills/<name>` and plugins to `~/.gemini/config/plugins/<name>`.
   - **Qwen Code**: Symlinks skills to `~/.qwen/skills/<name>` and links plugins containing `qwen-extension.json` via `qwen extensions link`.
   - **OpenCode**: Symlinks skills (including skills nested inside `plugins/<name>/skills/`) to `~/.config/opencode/skills/<name>`.

---

## Included Plugins (1)

### `nvim`
- **Purpose**: Personal AstroNvim v6 (`NVIM v0.12+`) plugin bundle combining the `nvim` skill (`SKILL.md`, keybinding/plugin references, `scripts/sync-nvim.sh`, and `scripts/diagnose-nvim.sh`) with [`nvim-mcp`](https://github.com/paulburgess1357/nvim-mcp) for live buffer, keymap, and LSP diagnostics over Neovim's msgpack-RPC socket.
- **Manifests**: `plugin.json` + `mcp_config.json` (Antigravity) and `qwen-extension.json` (Qwen Code).
- **When it activates**: Asking how to do something in Neovim, inspecting live buffers/diagnostics via `nvim-mcp`, syncing config/plugin changes, or running `nvim doctor` diagnostics.

---

## Included Skills (5)

### `code-hygiene`
- **Purpose**: Enforces clean code commenting, `TODO`/`FIXME`/`NOTE` marker formatting, Australian English spelling, and whitespace/line-ending hygiene (`LF`, no trailing spaces).
- **When it activates**: Writing, editing, refactoring, or reviewing source code.

### `git-commit`
- **Purpose**: Guides atomic, conventional Git commits (`<type>: <summary>`), Australian English tone, imperative mood, and strict removal of AI meta-references or hype language.
- **When it activates**: Staging changes, drafting commit messages, or splitting multi-concern diffs.

### `lazygit`
- **Purpose**: Operational and configuration guide for Lazygit across all panels (`Status`, `Files`, `Branches`, `Commits`, `Stash`), with `references/` covering keybindings, fixup commits, stacked branches, range select, undoing, custom commands, and diff renderers (e.g. `delta`).
- **When it activates**: Asking how to perform Git workflows or configure `config.yml` in Lazygit.

### `yadm`
- **Purpose**: Multi-machine dotfiles management with `yadm`, including Common vs. Alternate file classification (`~/.config/yadm/alt/<path>##<conditions>`), OS/arch/hostname tagging heuristics, and standard `yadm` commands.
- **When it activates**: Adding, updating, or troubleshooting dotfiles tracked by `yadm`.

### `zettelkasten`
- **Purpose**: Authoring, searching, bi-directional linking (`[[wikilinks]]`), and Mermaid diagram validation (`mermaid-val` / `mmdc`) for Zettelkasten slipbox notes in `~/zettelkasten/`.
- **When it activates**: Creating, linking, or maintaining engineering notes, daily/weekly logs, and runbooks in `~/zettelkasten/`.
