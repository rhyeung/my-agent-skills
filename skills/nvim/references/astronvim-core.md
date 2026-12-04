# AstroNvim v6 Core & Built-in Plugins

Config root: `~/.config/nvim/` (`lazy_setup.lua`, `lua/community.lua`, `lua/plugins/astrocore.lua`).

> **Leader:** `<Space>` | **LocalLeader:** `,`
> **Note:** `astrolsp.lua`, `astroui.lua`, `mason.lua`, `none-ls.lua`, `treesitter.lua`, `user.lua`, and `polish.lua` currently have `if true then return {} end` (or `return end`), so AstroNvim defaults apply.

---

## User Core Customisations (`astrocore.lua`)

- **Options**: `relativenumber = true`, `number = true`, `spell = false`, `signcolumn = "yes"`, `wrap = false`.
- **Buffer navigation**:
  - `]b` / `[b`: Next / previous buffer (`astrocore.buffer.nav`).
  - `<Space>bd`: Interactive buffer picker to close a buffer from the tabline.

## Window & Split Navigation (`smart-splits.nvim`)

- `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>`: Move cursor between splits (and seamlessly across tmux/wezterm if configured).
- `<C-Up>` / `<C-Down>` / `<C-Left>` / `<C-Right>`: Resize splits.

## File Explorer (`neo-tree.nvim`)

- `<Space>e`: Toggle Neo-tree sidebar.
- `<Space>o`: Focus Neo-tree (or toggle focus back to editor).
- Inside Neo-tree: `a` add file/dir, `d` delete, `r` rename, `c` copy, `m` move, `H` toggle hidden files, `<CR>` open.

## Fuzzy Finding & Pickers (`snacks.nvim` / `telescope.nvim` / `fzf-lua`)

- `<Space>ff`: Find files.
- `<Space>fF`: Find all files (including hidden/ignored).
- `<Space>fw`: Live grep (word/pattern across workspace).
- `<Space>fW`: Live grep (including hidden/ignored).
- `<Space>fb`: Open buffers.
- `<Space>fo`: Recent (old) files.
- `<Space>fh`: Help tags.
- `<Space>fk`: Keymaps search.
- `<Space>fc`: Word under cursor.

## LSP & Diagnostics (`astrolsp` + `nvim-lspconfig` + `none-ls`)

- `K`: Hover documentation.
- `gd`: Go to definition.
- `gD`: Go to declaration.
- `gr` / `gI`: References / Implementation.
- `<Space>la`: Code action.
- `<Space>lr`: Rename symbol.
- `<Space>lf`: Format buffer (format-on-save is enabled by default in AstroLSP).
- `<Space>ld`: Hover line diagnostics.
- `]d` / `[d`: Next / previous diagnostic.
- `<Space>lS`: Document symbols (or `<Space>lG` workspace symbols).

## Git (`gitsigns.nvim` + `snacks` / `lazygit`)

- `<Space>gg`: Open Lazygit floating terminal.
- `]g` / `[g`: Next / previous Git hunk.
- `<Space>gs`: Stage hunk (or `<Space>gS` stage buffer).
- `<Space>gr`: Reset hunk.
- `<Space>gp`: Preview hunk.
- `<Space>gl`: Blame line.

## Terminal (`toggleterm.nvim`)

- `<C-'>` / `<F7>`: Toggle terminal (AstroNvim v6 default; does not conflict with `vim-tabby`'s `<C-\>`).
- `<Space>tf`: Floating terminal.
- `<Space>th`: Horizontal split terminal.
- `<Space>tv`: Vertical split terminal.
- `<Space>tl`: Lazygit / `<Space>tp`: Python / `<Space>tn`: Node (if configured by AstroNvim).

## Completion (`blink.cmp` + `LuaSnip`)

- `<Tab>` / `<S-Tab>` or `<C-n>` / `<C-p>`: Navigate completion items (note: `<Tab>` is also bound to accept `vim-tabby` inline completion).
- `<CR>` or `<C-y>`: Confirm completion.
- `<C-Space>`: Trigger completion menu manually.

## Code Outline (`aerial.nvim`) & Comments (`todo-comments.nvim`)

- `<Space>lS`: Toggle Aerial symbol outline.
- `<Space>xt` / `]t` / `[t`: Jump through `TODO` / `FIXME` / `NOTE` comments.
