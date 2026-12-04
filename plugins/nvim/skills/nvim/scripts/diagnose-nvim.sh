#!/usr/bin/env bash
set -euo pipefail

# Read-only diagnostic runner for Neovim / AstroNvim config, plugins, Mason, and logs.

NVIM_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
NVIM_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
NVIM_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/nvim"
NVIM_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/nvim"

TMP_HEALTH="$(mktemp /tmp/nvim-health.XXXXXX.txt)"
TMP_STARTUP_ERR="$(mktemp /tmp/nvim-startup.XXXXXX.txt)"
trap 'rm -f "$TMP_HEALTH" "$TMP_STARTUP_ERR"' EXIT

echo "========================================"
echo " Neovim / AstroNvim Diagnostic Report"
echo "========================================"
echo "Date:   $(date '+%Y-%m-%d %H:%M:%S %z')"
echo "TERM:   ${TERM:-unset} (COLORTERM=${COLORTERM:-unset})"
echo "tmux:   ${TMUX:-no}"
echo ""

echo "## 1. Neovim & External CLI Tools"
if command -v nvim >/dev/null 2>&1; then
  nvim --version | head -n 3
else
  echo "ERROR: nvim not found in PATH"
fi
echo ""
for tool in git rg fd lazygit node python3 stylua selene tree-sitter tabby-agent; do
  if p="$(command -v "$tool" 2>/dev/null)"; then
    printf "  [OK]      %-13s -> %s\n" "$tool" "$p"
  else
    printf "  [MISSING] %-13s\n" "$tool"
  fi
done
echo ""

echo "## 2. Headless Startup Check"
if nvim --headless "+qa" 2>"$TMP_STARTUP_ERR"; then
  if [[ -s "$TMP_STARTUP_ERR" ]]; then
    echo "Startup exited 0 with stderr output:"
    cat "$TMP_STARTUP_ERR"
  else
    echo "OK: Clean headless startup (0 errors)."
  fi
else
  echo "ERROR: Headless startup failed:"
  cat "$TMP_STARTUP_ERR"
fi
echo ""

echo "## 3. :checkhealth Summary (ERROR / WARNING)"
if nvim --headless "+checkhealth" "+w! $TMP_HEALTH" "+qa" 2>/dev/null; then
  python3 - "$TMP_HEALTH" << 'PY'
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8", errors="replace") as f:
    lines = f.readlines()

current_section = "(top)"
findings = []
for i, raw in enumerate(lines, 1):
    line = raw.rstrip("\n")
    if line and not line.startswith(" ") and not line.startswith("-") and not line.startswith("="):
        current_section = line
    if "ERROR" in line or "WARNING" in line:
        findings.append((current_section, i, line.strip()))

if not findings:
    print("OK: No ERROR or WARNING lines in :checkhealth.")
else:
    last_sec = None
    for sec, lineno, text in findings:
        if sec != last_sec:
            print(f"\n[{sec}]")
            last_sec = sec
        print(f"  L{lineno}: {text}")
PY
else
  echo "WARNING: Failed to run :checkhealth headlessly."
fi
echo ""

echo "## 4. Log Files ($NVIM_STATE & $NVIM_CACHE)"
for dir in "$NVIM_STATE" "$NVIM_CACHE"; do
  if [[ -d "$dir" ]]; then
    while IFS= read -r logfile; do
      size="$(du -h "$logfile" | awk '{print $1}')"
      echo "--- $logfile ($size) ---"
      grep -inE 'error|warn|fail|traceback|panic|exception' "$logfile" 2>/dev/null | tail -n 20 || echo "  (no error/warn lines)"
    done < <(find "$dir" -maxdepth 2 -type f -name '*.log' 2>/dev/null | sort)
  fi
done
echo ""

echo "## 5. Lazy Plugins & Mason Packages"
if [[ -d "$NVIM_DATA/lazy" ]]; then
  echo "Lazy plugins installed: $(ls -1 "$NVIM_DATA/lazy" | wc -l | tr -d ' ')"
else
  echo "WARNING: $NVIM_DATA/lazy not found"
fi
if [[ -d "$NVIM_DATA/mason/packages" ]]; then
  echo "Mason packages: $(ls -1 "$NVIM_DATA/mason/packages" | tr '\n' ' ')"
else
  echo "Mason packages: (none installed)"
fi
echo ""

echo "## 6. Config Lint (stylua / selene)"
if command -v stylua >/dev/null 2>&1 && [[ -f "$NVIM_CONFIG/.stylua.toml" ]]; then
  if stylua --check "$NVIM_CONFIG/lua" >/dev/null 2>&1; then
    echo "stylua: OK"
  else
    echo "stylua: formatting differences found (run 'stylua --check ~/.config/nvim/lua' for details)"
  fi
fi
if command -v selene >/dev/null 2>&1 && [[ -f "$NVIM_CONFIG/selene.toml" ]]; then
  selene "$NVIM_CONFIG/lua" 2>&1 | tail -n 20 || true
fi
