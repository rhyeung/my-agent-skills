#!/usr/bin/env bash
set -euo pipefail

# Stage skills from this repo into a common XDG directory (~/.local/share/agent-skills)
# and link/register them only for installed CLI clients (agy, qwen, opencode).

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$REPO_DIR/skills"
INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/agent-skills"

AGENT="all"
SKILL=""
UNINSTALL=false
FORCE=false

usage() {
  cat << 'EOF'
Usage: install.sh [OPTIONS]

Stages skills into ~/.local/share/agent-skills (or $XDG_DATA_HOME/agent-skills)
and links them to installed CLI clients (checked via `command -v`).

Options:
  -a, --agent <target>   Target CLI: all (default), agy, qwen, or opencode
  -s, --skill <name>     Install/remove only a single skill (default: all)
  -u, --uninstall        Remove client symlinks (and staged copy when agent=all)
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
      SKILL="$2"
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

if [[ -n "$SKILL" && ! -d "$SKILLS_DIR/$SKILL" ]]; then
  echo "ERROR: Skill '$SKILL' not found in $SKILLS_DIR" >&2
  exit 1
fi

collect_repo_skills() {
  if [[ -n "$SKILL" ]]; then
    echo "$SKILLS_DIR/$SKILL"
  else
    find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d | sort
  fi
}

has_cli() {
  local bin="$1"
  if [[ "$FORCE" == true ]]; then
    return 0
  fi
  command -v "$bin" >/dev/null 2>&1
}

stage_skills() {
  mkdir -p "$INSTALL_DIR"
  while IFS= read -r src; do
    local name
    name="$(basename "$src")"
    rm -rf "${INSTALL_DIR:?}/$name"
    cp -R "$src" "$INSTALL_DIR/$name"
    echo "  [stage]    $name -> $INSTALL_DIR/$name"
  done < <(collect_repo_skills)
}

unstage_skills() {
  [[ -d "$INSTALL_DIR" ]] || return 0
  while IFS= read -r src; do
    local name
    name="$(basename "$src")"
    rm -rf "${INSTALL_DIR:?}/$name"
    echo "  [unstage]  Removed $INSTALL_DIR/$name"
  done < <(collect_repo_skills)
}

link_client_skills() {
  local label="$1"
  local bin="$2"
  local target_dir="$3"

  if ! has_cli "$bin"; then
    echo "  [$label] SKIPPED ('$bin' not found in PATH; pass --force to link anyway)"
    return 0
  fi

  mkdir -p "$target_dir"
  while IFS= read -r src; do
    local name
    name="$(basename "$src")"
    if [[ "$UNINSTALL" == true ]]; then
      if [[ -L "$target_dir/$name" ]]; then
        rm -f "$target_dir/$name"
        echo "  [$label] Removed $target_dir/$name"
      fi
    else
      if [[ -e "$target_dir/$name" && ! -L "$target_dir/$name" ]]; then
        rm -rf "${target_dir:?}/$name"
      fi
      ln -sfn "$INSTALL_DIR/$name" "$target_dir/$name"
      echo "  [$label] Linked $name -> $target_dir/$name"
    fi
  done < <(collect_repo_skills)
}

echo "==> Repo skills: $SKILLS_DIR"
echo "==> Stage dir:   $INSTALL_DIR (agent=$AGENT, skill=${SKILL:-all}, uninstall=$UNINSTALL)"

if [[ "$UNINSTALL" == false ]]; then
  stage_skills
fi

if [[ "$AGENT" == "all" || "$AGENT" == "agy" ]]; then
  link_client_skills "agy     " "agy" "$HOME/.gemini/config/skills"
fi

if [[ "$AGENT" == "all" || "$AGENT" == "qwen" ]]; then
  link_client_skills "qwen    " "qwen" "$HOME/.qwen/skills"
fi

if [[ "$AGENT" == "all" || "$AGENT" == "opencode" ]]; then
  link_client_skills "opencode" "opencode" "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills"
fi

if [[ "$UNINSTALL" == true && "$AGENT" == "all" ]]; then
  unstage_skills
fi

echo "==> Done."
