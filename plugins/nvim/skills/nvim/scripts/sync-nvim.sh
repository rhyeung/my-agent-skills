#!/usr/bin/env bash
set -euo pipefail

# Sync Neovim config, installed plugins, and resolved runtime keymaps
# into this skill's references/ directory. Strictly read-only on ~/.config/nvim.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REF_DIR="$(cd "$SCRIPT_DIR/.." && pwd)/references"
NVIM_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
NVIM_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
LAZY_DIR="$NVIM_DATA/lazy"

mkdir -p "$REF_DIR"

if ! command -v nvim >/dev/null 2>&1; then
  echo "ERROR: nvim not found in PATH" >&2
  exit 1
fi

echo "==> Syncing Neovim skill references"
echo "    Config: $NVIM_CONFIG"
echo "    Lazy:   $LAZY_DIR"
echo "    Output: $REF_DIR"

# 1. Export installed plugins & lazy-lock summary
PLUGINS_OUT="$REF_DIR/plugins-installed.md"
{
  echo "# Installed Neovim Plugins"
  echo ""
  echo "_Generated on $(date '+%Y-%m-%d %H:%M:%S %z') from \`${LAZY_DIR/#$HOME/~}\`._"
  echo ""
  echo "| Plugin Directory | Readme / Docs Available |"
  echo "| :--- | :--- |"
  if [[ -d "$LAZY_DIR" ]]; then
    while IFS= read -r pdir; do
      plugin_name="$(basename "$pdir")"
      docs=""
      [[ -f "$pdir/README.md" ]] && docs="README.md"
      if [[ -d "$pdir/doc" ]]; then
        doc_count="$(find "$pdir/doc" -maxdepth 1 -name '*.txt' 2>/dev/null | wc -l | tr -d ' ')"
        if [[ "$doc_count" -gt 0 ]]; then
          docs="${docs:+$docs, }doc/*.txt ($doc_count)"
        fi
      fi
      [[ -z "$docs" ]] && docs="-"
      echo "| \`$plugin_name\` | $docs |"
    done < <(find "$LAZY_DIR" -mindepth 1 -maxdepth 1 -type d | sort -f)
  fi
} > "$PLUGINS_OUT"

# 2. Export resolved runtime keymaps via headless Neovim
KEYMAPS_OUT="$REF_DIR/keymaps-resolved.md"
TMP_LUA="$(mktemp /tmp/nvim-sync-keymaps.XXXXXX.lua)"
trap 'rm -f "$TMP_LUA"' EXIT

cat > "$TMP_LUA" << 'EOF'
local out_path = vim.env.NVIM_KEYMAPS_OUT
local modes = {
  { code = "n", label = "Normal Mode (`n`)" },
  { code = "v", label = "Visual & Select Mode (`v`)" },
  { code = "x", label = "Visual Mode (`x`)" },
  { code = "i", label = "Insert Mode (`i`)" },
  { code = "t", label = "Terminal Mode (`t`)" },
  { code = "o", label = "Operator-Pending Mode (`o`)" },
}

local lines = {
  "# Resolved Runtime Keymaps",
  "",
  string.format("_Generated on %s via headless Neovim._", os.date("%Y-%m-%d %H:%M:%S")),
  "",
  "> **Leader:** `<Space>` | **LocalLeader:** `,`",
  "",
}

local function sanitize_text(s)
  if not s then return "" end
  s = tostring(s):gsub("\n", " "):gsub("|", "\\|"):gsub("%s+", " ")
  return vim.trim(s)
end

local function format_lhs(s)
  if not s or s == "" then return "" end
  s = tostring(s):gsub("\n", "<CR>"):gsub("|", "\\|")
  -- Preserve <Space> leader instead of trimming leading whitespace
  if s:sub(1, 1) == " " then
    s = "<Space>" .. s:sub(2)
  end
  return s
end

for _, m in ipairs(modes) do
  local maps = vim.api.nvim_get_keymap(m.code)
  table.sort(maps, function(a, b)
    return (a.lhs or "") < (b.lhs or "")
  end)

  table.insert(lines, "## " .. m.label)
  table.insert(lines, "")
  table.insert(lines, "| Key (`lhs`) | Description / Mapping |")
  table.insert(lines, "| :--- | :--- |")

  for _, km in ipairs(maps) do
    local lhs = format_lhs(km.lhs)
    local desc = sanitize_text(km.desc)
    local rhs = sanitize_text(km.rhs)
    local detail = desc ~= "" and desc or (rhs ~= "" and ("`" .. rhs .. "`") or "<Lua callback>")
    if lhs ~= "" then
      table.insert(lines, string.format("| `%s` | %s |", lhs, detail))
    end
  end
  table.insert(lines, "")
end

vim.fn.writefile(lines, out_path)
EOF

NVIM_KEYMAPS_OUT="$KEYMAPS_OUT" nvim --headless -c "luafile $TMP_LUA" +qa 2>/dev/null || {
  echo "WARNING: Headless keymap export returned non-zero; retrying with stderr visible:" >&2
  NVIM_KEYMAPS_OUT="$KEYMAPS_OUT" nvim --headless -c "luafile $TMP_LUA" +qa || true
}

# 3. Summary
plugin_count=0
[[ -d "$LAZY_DIR" ]] && plugin_count="$(find "$LAZY_DIR" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
echo "==> Done."
echo "    Plugins found:  $plugin_count -> $PLUGINS_OUT"
if [[ -f "$KEYMAPS_OUT" ]]; then
  echo "    Keymaps file:   $KEYMAPS_OUT ($(wc -l < "$KEYMAPS_OUT" | tr -d ' ') lines)"
else
  echo "    WARNING: Keymaps file was not generated." >&2
fi

if [[ -d "$NVIM_CONFIG/.git" ]]; then
  echo "    Config git status:"
  git -C "$NVIM_CONFIG" status -s || true
fi
