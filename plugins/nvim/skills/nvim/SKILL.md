---
name: nvim
description: >-
  Personal Neovim (AstroNvim v6) assistant for keybindings, plugin workflows,
  live config/plugin syncing, and full health/log diagnostics. Use whenever the
  user asks how to do something in Neovim, asks for a keybind or plugin
  workflow, asks to sync/update Neovim skill knowledge, or asks to diagnose
  Neovim config, plugins, Mason, or log issues.
---

# Personal Neovim (AstroNvim v6) Skill

Guides the user on their **AstroNvim v6** (`NVIM v0.12+`) setup at `~/.config/nvim/`, keeps references in sync with installed plugins, and runs read-only diagnostics.

> **Leader:** `<Space>` | **LocalLeader:** `,`

---

## Mode Routing

Depending on what the user asks, follow the corresponding mode:

### 1. Keybindings & How-To Questions (Default)
When the user asks *"how do I do XYZ in nvim"* or asks about a plugin/shortcut:
1. Check [references/astronvim-core.md](references/astronvim-core.md) for core navigation, LSP, Git, files, buffers, and terminal workflows.
2. Check [references/plugins-custom.md](references/plugins-custom.md) for `telekasten`, `calendar-vim`, `vim-tabby`, `whichpy`, `flash.nvim`, `nvim-surround`, `gitlinker`, `octo`, `gopher`, and `render-markdown`.
3. For exact resolved runtime bindings (or if unsure whether a keybind is overridden), search [references/keymaps-resolved.md](references/keymaps-resolved.md) or [references/plugins-installed.md](references/plugins-installed.md).
4. Always state:
   - The **exact key sequence** (e.g. `<Space>ff`, `<C-\>`, `]b`).
   - The **required mode/context** (Normal, Visual, Insert, Neo-tree, Calendar buffer, etc.).
   - Any **user-specific customisation** (e.g. Tabby is in `manual` mode by default).

### 2. Sync / Update Skill Knowledge (`sync nvim`)
When the user asks to **sync**, **update**, or **refresh** Neovim skill knowledge after adding/removing plugins or changing config:
1. Run [scripts/sync-nvim.sh](scripts/sync-nvim.sh) (located inside this skill's directory, e.g. `~/Projects/my-agent-skills/plugins/nvim/skills/nvim/scripts/sync-nvim.sh`):
   ```bash
   ~/Projects/my-agent-skills/plugins/nvim/skills/nvim/scripts/sync-nvim.sh
   ```
2. Inspect what changed in `references/plugins-installed.md` and `references/keymaps-resolved.md`, plus `~/.config/nvim/lua/`.
3. For any newly added plugins, read their local docs in `~/.local/share/nvim/lazy/<plugin>/README.md` (or `doc/*.txt`) and update [references/plugins-custom.md](references/plugins-custom.md) or [references/astronvim-core.md](references/astronvim-core.md).

### 3. Full Diagnostics (`nvim doctor` / `diagnose nvim`)
When the user asks to **diagnose**, **check health**, **check logs**, or **troubleshoot** Neovim/AstroNvim/Mason/LSP issues:
1. Run [scripts/diagnose-nvim.sh](scripts/diagnose-nvim.sh) (strictly read-only).
2. Review its output covering:
   - Startup errors (`nvim --headless +qa`)
   - `:checkhealth` `ERROR` and `WARNING` sections
   - Log files in `~/.local/state/nvim/` and `~/.cache/nvim/` (`lsp.log`, `mason.log`, etc.)
   - Missing CLI dependencies (`rg`, `fd`, `lazygit`, `stylua`, `selene`, `tabby-agent`, etc.)
   - Lazy plugin count and Mason packages
3. Present a prioritised summary (**Errors → Warnings → Suggested fixes**) without modifying `~/.config/nvim/` unless the user asks.

### 4. Live Neovim Session (`nvim-mcp`)
When `nvim-mcp` tools are available and a live Neovim instance is listening on an RPC socket (e.g. `nvim --listen /tmp/nvim.sock` or `NVIM_LISTEN_ADDRESS`):
- Prefer `nvim-mcp` for live buffer reads/edits, buffer-local keymaps, and active LSP diagnostics.
- If no live Neovim socket is running, fall back to `references/` and `scripts/diagnose-nvim.sh`.

---

## Core Prefix Quick Reference

| Prefix | Domain | Examples |
| :--- | :--- | :--- |
| `<Space>f` | Find / Search (`snacks.picker` / `telescope`) | `<Space>ff` files, `<Space>fw` live grep, `<Space>fb` buffers |
| `<Space>e` | File Explorer (`neo-tree`) | Toggle explorer |
| `<Space>b` | Buffers | `<Space>bd` pick & close buffer, `]b` / `[b` next/prev buffer |
| `<Space>g` | Git (`gitsigns` / `lazygit` / `gitlinker` / `octo`) | `<Space>gg` lazygit, `]g` / `[g` next/prev hunk |
| `<Space>l` | LSP (`astrolsp`) | `<Space>la` code action, `<Space>lr` rename, `<Space>lf` format |
| `<Space>a` | Tabby AI (`vim-tabby`) | `<Space>at` toggle auto/manual, `<C-\>` trigger, `<Tab>` accept |
| `<Space>t` | Terminal (`toggleterm`) | `<Space>tf` float, `<Space>th` horizontal, `<Space>tv` vertical |
| `<Space>d` | Debug (`nvim-dap`) | `<Space>db` breakpoint, `<Space>dc` continue |
| `<Space>u` | UI Toggles | `<Space>uw` wrap, `<Space>ul` line numbers, `<Space>ud` diagnostics |
| `:Telekasten` / `<Space>cal` | Zettelkasten (`telekasten` / `calendar-vim`) | `:Telekasten panel`, `W` in Calendar buffer (see [references/plugins-custom.md](references/plugins-custom.md)) |
