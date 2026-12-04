# Custom Plugins & AstroCommunity Packs

Configured in `~/.config/nvim/lua/community.lua` and `~/.config/nvim/lua/plugins/*.lua`.

---

## 1. Tabby AI Inline Completion (`vim-tabby` + `astrocommunity.completion.tabby-nvim`)

Configured in `~/.config/nvim/lua/plugins/vim-tabby.lua` and `which-key.lua`:
- **Server**: `/opt/homebrew/opt/node@22/bin/node /opt/homebrew/bin/tabby-agent --stdio` pointing to `http://localhost:8080`.
- **Default mode**: `manual` (adaptive debounce).
- **Keybindings**:
  - `<C-\>`: Trigger or dismiss inline completion.
  - `<Tab>`: Accept inline completion.
  - `<Space>at`: Toggle Tabby between `manual` and `auto` mode (`ToggleTabbyMode()`).

---

## 2. Zettelkasten & Calendar (`telekasten.nvim` + `calendar-vim`)

Configured in `~/.config/nvim/lua/plugins/telekasten.lua` and `calendar-vim.lua`:
- **Vault root**: `~/zettelkasten`
- **Dailies**: `~/zettelkasten/daily`
- **Weeklies**: `~/zettelkasten/weekly`
- **Calendar integration**: Monday start (`calendar_monday = 1`), ISO week numbers (`weeknm = 1`).
- **Keybindings & Commands**:
  - `:Telekasten panel` — open Telekasten command palette (all actions).
  - `:Telekasten find_notes` / `:Telekasten search_notes` — Telescope note search.
  - `:Telekasten goto_today` / `:Telekasten goto_thisweek` — open today's / this week's note.
  - `:Telekasten new_note` / `:Telekasten follow_link` — create or follow `[[wikilink]]`.
  - `:Calendar` (or `:CalendarVR`, `:CalendarH`) — open calendar sidebar.
  - **`W` (inside Calendar buffer)**: Custom buffer-local keybind → `:Telekasten goto_thisweek`.

---

## 3. Python Environment Picker (`whichpy.nvim`)

Configured in `~/.config/nvim/lua/plugins/whichpy.lua` (with `telescope.nvim`):
- `:WhichPy select` — interactively pick the Python virtual environment / interpreter for LSP (`pyright` / `basedpyright`) and `dap`.
- `:WhichPy reset` — reset to default interpreter.

---

## 4. Motion & Editing (`flash.nvim` + `nvim-surround`)

Imported from `astrocommunity.motion.*`:
- **`flash.nvim`**:
  - `s` (Normal/Visual/Operator): Jump to any 2+ char target with labels.
  - `S` (Normal/Visual/Operator): Flash Treesitter node selection.
  - `r` (Operator-pending): Remote Flash (operate on distant target without moving cursor).
  - `R` (Operator/Visual): Treesitter search.
  - `<C-s>` (Search mode `/`): Toggle Flash labels during `/` search.
- **`nvim-surround`**:
  - `ys{motion}{char}`: Add surround (e.g. `ysiw"` wraps word in `"`).
  - `ds{char}`: Delete surround (e.g. `ds"`).
  - `cs{old}{new}`: Change surround (e.g. `cs"'`).
  - `S{char}` (Visual): Surround visual selection.

---

## 5. Git Sharing & GitHub (`gitlinker.nvim` + `octo.nvim`)

Imported from `astrocommunity.git.*`:
- **`gitlinker.nvim`**:
  - `<Space>gy` (Normal/Visual): Copy permalink URL for current line/selection to clipboard.
- **`octo.nvim`**:
  - `:Octo pr list` / `:Octo issue list` — browse and review GitHub PRs and issues inside Neovim.

---

## 6. Language Packs & Markdown (`community.lua`)

- **`astrocommunity.pack.lua`**: `lua_ls`, `stylua`, `selene` support.
- **`astrocommunity.pack.yaml`**: `yamlls` with SchemaStore JSON catalog (`https://www.schemastore.org/api/json/catalog.json`).
- **`astrocommunity.pack.terraform`**: `terraformls`, `tflint`, HCL syntax & formatting.
- **`astrocommunity.pack.golangci-lint`**: Go linting + `gopher.nvim` / `nvim-dap-go` helpers.
- **`astrocommunity.markdown-and-latex.render-markdown-nvim`**: Renders Markdown headings, tables, checkboxes, and code blocks inline in Normal mode.

---

## 7. Which-Key (`which-key.nvim`)

Configured in `~/.config/nvim/lua/plugins/which-key.lua`:
- Uses `"classic"` preset (bottom bar).
- `<C-d>` / `<C-u>`: Scroll which-key popup down/up.
- Custom group: `<Space>a` → `Tabby`.
