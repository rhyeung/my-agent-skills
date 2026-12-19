#!/usr/bin/env bash
set -euo pipefail

# Stage skills and plugins from this repo into a common XDG directory
# (~/.config/agent-skills) and link/register them only for installed
# CLI clients (agy, qwen, opencode).

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$REPO_DIR/skills"
PLUGINS_DIR="$REPO_DIR/plugins"
INSTALL_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/agent-skills"
PLUGINS_INSTALL_DIR="$INSTALL_DIR/plugins"

AGENT="all"
TARGET_NAME=""
UNINSTALL=false
FORCE=false

usage() {
  cat << 'EOF'
Usage: install.sh [OPTIONS]

Stages skills and plugins into ~/.config/agent-skills (or
$XDG_CONFIG_HOME/agent-skills) and links them to installed CLI clients
(checked via `command -v`).

Options:
  -a, --agent <target>   Target CLI: all (default), agy, qwen, or opencode
  -s, --skill <name>     Install/remove only a single skill or plugin (default: all)
  -u, --uninstall        Remove client symlinks/extensions (and staged copy when agent=all)
  -f, --force            Link/configure even if the CLI binary is not in PATH
  -h, --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -a|--agent)
      [[ $# -lt 2 ]] && { echo "ERROR: --agent requires a value" >&2; exit 1; }
      AGENT="$2"
      shift 2
      ;;
    -s|--skill)
      [[ $# -lt 2 ]] && { echo "ERROR: --skill requires a value" >&2; exit 1; }
      TARGET_NAME="$2"
      shift 2
      ;;
    -u|--uninstall)
      UNINSTALL=true
      shift
      ;;
    -f|--force)
      FORCE=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

case "$AGENT" in
  all|agy|qwen|opencode) ;;
  *) echo "ERROR: Invalid --agent '$AGENT' (expected: all, agy, qwen, opencode)" >&2; exit 1 ;;
esac

if [[ -n "$TARGET_NAME" && ! -d "$SKILLS_DIR/$TARGET_NAME" && ! -d "$PLUGINS_DIR/$TARGET_NAME" ]]; then
  echo "ERROR: Skill or plugin '$TARGET_NAME' not found in $SKILLS_DIR or $PLUGINS_DIR" >&2
  exit 1
fi

collect_repo_skills() {
  [[ -d "$SKILLS_DIR" ]] || return 0
  if [[ -n "$TARGET_NAME" ]]; then
    [[ -d "$SKILLS_DIR/$TARGET_NAME" ]] && echo "$SKILLS_DIR/$TARGET_NAME" || true
  else
    find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d | sort
  fi
}

collect_repo_plugins() {
  [[ -d "$PLUGINS_DIR" ]] || return 0
  if [[ -n "$TARGET_NAME" ]]; then
    [[ -d "$PLUGINS_DIR/$TARGET_NAME" ]] && echo "$PLUGINS_DIR/$TARGET_NAME" || true
  else
    find "$PLUGINS_DIR" -mindepth 1 -maxdepth 1 -type d | sort
  fi
}

has_cli() {
  local bin="$1"
  if [[ "$FORCE" == true ]]; then
    return 0
  fi
  command -v "$bin" >/dev/null 2>&1
}

ensure_plugin_mcp() {
  local name="$1"
  if [[ "$name" == "nvim" ]]; then
    if command -v nvim-mcp >/dev/null 2>&1; then
      echo "  [mcp]      nvim-mcp already installed ($(command -v nvim-mcp))"
    elif command -v uv >/dev/null 2>&1; then
      echo "  [mcp]      Installing nvim-mcp via uv tool install..."
      uv tool install nvim-mcp
    else
      echo "  [mcp]      WARNING: 'uv' not found in PATH; install nvim-mcp manually (uv tool install nvim-mcp)" >&2
    fi
  fi
}

stage_items() {
  mkdir -p "$INSTALL_DIR"
  while IFS= read -r src; do
    [[ -z "$src" ]] && continue
    local name
    name="$(basename "$src")"
    rm -rf "${INSTALL_DIR:?}/$name"
    cp -R "$src" "$INSTALL_DIR/$name"
    echo "  [stage]    skill:  $name -> $INSTALL_DIR/$name"
  done < <(collect_repo_skills)

  mkdir -p "$PLUGINS_INSTALL_DIR"
  while IFS= read -r src; do
    [[ -z "$src" ]] && continue
    local name
    name="$(basename "$src")"
    rm -rf "${PLUGINS_INSTALL_DIR:?}/$name"
    cp -R "$src" "$PLUGINS_INSTALL_DIR/$name"
    echo "  [stage]    plugin: $name -> $PLUGINS_INSTALL_DIR/$name"
    ensure_plugin_mcp "$name"
  done < <(collect_repo_plugins)
}

unstage_items() {
  if [[ -d "$INSTALL_DIR" ]]; then
    while IFS= read -r src; do
      [[ -z "$src" ]] && continue
      local name
      name="$(basename "$src")"
      rm -rf "${INSTALL_DIR:?}/$name"
      echo "  [unstage]  Removed $INSTALL_DIR/$name"
    done < <(collect_repo_skills)
  fi

  if [[ -d "$PLUGINS_INSTALL_DIR" ]]; then
    while IFS= read -r src; do
      [[ -z "$src" ]] && continue
      local name
      name="$(basename "$src")"
      rm -rf "${PLUGINS_INSTALL_DIR:?}/$name"
      echo "  [unstage]  Removed $PLUGINS_INSTALL_DIR/$name"
    done < <(collect_repo_plugins)
  fi
}

link_client_skills() {
  local label="$1"
  local bin="$2"
  local target_dir="$3"
  local include_plugin_skills="${4:-false}"
  local mode="${5:-symlink}"

  if ! has_cli "$bin"; then
    echo "  [$label] SKIPPED ('$bin' not found in PATH; pass --force to link anyway)"
    return 0
  fi

  mkdir -p "$target_dir"
  while IFS= read -r src; do
    [[ -z "$src" ]] && continue
    local name
    name="$(basename "$src")"
    if [[ "$UNINSTALL" == true ]]; then
      if [[ -L "$target_dir/$name" || ( "$mode" == "copy" && -e "$target_dir/$name" ) ]]; then
        rm -rf "${target_dir:?}/$name"
        echo "  [$label] Removed skill $target_dir/$name"
      fi
    else
      if [[ "$mode" == "copy" ]]; then
        rm -rf "${target_dir:?}/$name"
        cp -r "$INSTALL_DIR/$name" "$target_dir/$name"
        echo "  [$label] Copied skill $name -> $target_dir/$name"
      else
        if [[ -e "$target_dir/$name" && ! -L "$target_dir/$name" ]]; then
          rm -rf "${target_dir:?}/$name"
        fi
        ln -sfn "$INSTALL_DIR/$name" "$target_dir/$name"
        echo "  [$label] Linked skill $name -> $target_dir/$name"
      fi
    fi
  done < <(collect_repo_skills)

  if [[ "$include_plugin_skills" == true ]]; then
    while IFS= read -r psrc; do
      [[ -z "$psrc" ]] && continue
      local pname
      pname="$(basename "$psrc")"
      [[ -d "$psrc/skills" ]] || continue
      while IFS= read -r ssrc; do
        [[ -z "$ssrc" ]] && continue
        local sname
        sname="$(basename "$ssrc")"
        if [[ "$UNINSTALL" == true ]]; then
          if [[ -L "$target_dir/$sname" ]]; then
            rm -f "$target_dir/$sname"
            echo "  [$label] Removed plugin skill $target_dir/$sname"
          fi
        else
          if [[ -e "$target_dir/$sname" && ! -L "$target_dir/$sname" ]]; then
            rm -rf "${target_dir:?}/$sname"
          fi
          ln -sfn "$PLUGINS_INSTALL_DIR/$pname/skills/$sname" "$target_dir/$sname"
          echo "  [$label] Linked plugin skill $sname -> $target_dir/$sname"
        fi
      done < <(find "$psrc/skills" -mindepth 1 -maxdepth 1 -type d | sort)
    done < <(collect_repo_plugins)
  fi
}

link_agy_plugins() {
  local label="agy     "
  local target_dir="$HOME/.gemini/config/plugins"
  local skills_dir="$HOME/.gemini/config/skills"

  if ! has_cli "agy"; then
    return 0
  fi

  mkdir -p "$target_dir"
  while IFS= read -r src; do
    [[ -z "$src" ]] && continue
    local name
    name="$(basename "$src")"
    if [[ "$UNINSTALL" == true ]]; then
      if [[ -L "$target_dir/$name" ]]; then
        rm -f "$target_dir/$name"
        echo "  [$label] Removed plugin $target_dir/$name"
      fi
    else
      # Remove legacy skill symlink if this item was migrated to a plugin
      if [[ -L "$skills_dir/$name" ]]; then
        rm -f "$skills_dir/$name"
        echo "  [$label] Cleaned legacy skill symlink $skills_dir/$name"
      fi
      if [[ -e "$target_dir/$name" && ! -L "$target_dir/$name" ]]; then
        rm -rf "${target_dir:?}/$name"
      fi
      ln -sfn "$PLUGINS_INSTALL_DIR/$name" "$target_dir/$name"
      echo "  [$label] Linked plugin $name -> $target_dir/$name"
    fi
  done < <(collect_repo_plugins)
}

link_qwen_extensions() {
  local label="qwen    "
  local ext_dir="$HOME/.qwen/extensions"
  local skills_dir="$HOME/.qwen/skills"

  if ! has_cli "qwen"; then
    return 0
  fi

  while IFS= read -r src; do
    [[ -z "$src" ]] && continue
    local name
    name="$(basename "$src")"
    [[ -f "$src/qwen-extension.json" ]] || continue

    if [[ "$UNINSTALL" == true ]]; then
      if [[ -d "$ext_dir/$name" || -L "$ext_dir/$name" ]]; then
        qwen extensions uninstall "$name" >/dev/null 2>&1 || rm -rf "${ext_dir:?}/$name"
        echo "  [$label] Uninstalled extension $name"
      fi
    else
      if [[ -L "$skills_dir/$name" ]]; then
        rm -f "$skills_dir/$name"
        echo "  [$label] Cleaned legacy skill symlink $skills_dir/$name"
      fi
      rm -rf "${ext_dir:?}/$name"
      printf 'y\n' | qwen extensions link "$PLUGINS_INSTALL_DIR/$name" >/dev/null
      echo "  [$label] Linked extension $name -> $ext_dir/$name"
    fi
  done < <(collect_repo_plugins)
}

echo "==> Repo root:   $REPO_DIR"
echo "==> Stage dir:   $INSTALL_DIR (agent=$AGENT, target=${TARGET_NAME:-all}, uninstall=$UNINSTALL)"

if [[ "$UNINSTALL" == false ]]; then
  stage_items
fi

if [[ "$AGENT" == "all" || "$AGENT" == "agy" ]]; then
  link_client_skills "agy     " "agy" "$HOME/.gemini/config/skills" "false" "copy"
  link_agy_plugins
fi

if [[ "$AGENT" == "all" || "$AGENT" == "qwen" ]]; then
  link_client_skills "qwen    " "qwen" "$HOME/.qwen/skills" "false"
  link_qwen_extensions
fi

if [[ "$AGENT" == "all" || "$AGENT" == "opencode" ]]; then
  link_client_skills "opencode" "opencode" "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills" "true"
fi

if [[ "$UNINSTALL" == true && "$AGENT" == "all" ]]; then
  unstage_items
fi

echo "==> Done."
