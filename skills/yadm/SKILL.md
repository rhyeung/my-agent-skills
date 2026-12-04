---
name: yadm
description: Guidelines and procedures for managing multi-machine dotfiles with yadm, including alternate file resolution, OS/arch tagging, and keeping common files shared across machines.
---

# Yadm Dotfiles Management Skill

Use this skill when managing, adding, updating, or troubleshooting dotfiles tracked by `yadm`.

---

## 1. File Classification: Common vs. Alternate

When creating or modifying dotfiles, determine whether the file is **Common** or **Alternate**:

### Common Files (Never Tagged — Root of Repo)
Common files are portable across all platforms (Linux, macOS, WSL, x86_64, aarch64) without changes.
* **Locations**: Directly in `$HOME` (e.g. `~/.vimrc`, `~/.tmux.conf`, `~/.config/nvim/init.lua`, `~/bin/*`).
* **Examples**:
  - Editor configs: `.vimrc`, Neovim configurations.
  - Terminal configs: `.tmux.conf`, base `.config/kitty/kitty.conf`.
  - Base Git configuration: `.gitconfig` (global aliases, colors, diff settings).
  - General helper scripts: Portable Python and Bash scripts in `~/bin/` or `~/.gemini/antigravity-cli/scripts/`.

### Alternate Files (Tagged — Stored in `~/.config/yadm/alt/`)
Alternate files contain machine-, OS-, or architecture-specific settings.
* **Location**: MUST be placed in `~/.config/yadm/alt/<path>##<conditions>`.
* **Never** place raw `##` files directly in `$HOME` to prevent directory clutter.
* **Tagging Syntax**:
  - `##os.<OS>` (e.g., `##os.Darwin`, `##os.Linux`)
  - `##os.<OS>,arch.<ARCH>` (e.g., `##os.Linux,arch.aarch64`)
  - `##hostname.<HOSTNAME>` (e.g., `##hostname.neptune`)
* **Examples**:
  - Shell startup files that depend on OS/distro skeletons (e.g. `~/.config/yadm/alt/.bashrc##os.Linux,arch.aarch64`).
  - Architecture-specific shell paths or agents (e.g. `~/.config/yadm/alt/.shellrc##os.Linux,arch.aarch64`).
  - Hardware/machine-specific settings (e.g. `~/.config/yadm/alt/.gemini/antigravity-cli/settings.json##hostname.neptune`).
  - OS-specific package manager loaders (e.g. `~/.config/yadm/alt/.homebrew.sh##os.Darwin`).

---

## 2. Heuristic to Classify Any File

Ask the following questions in order:
1. Does the file reference filesystem paths unique to an OS (e.g. `/opt/homebrew`, `/etc/debian_chroot`, `/System/Library`)?
   -> **Alternate**
2. Does the file reference architecture-specific binaries or libraries (e.g. `arm64`, `aarch64`, `x86_64`)?
   -> **Alternate**
3. Does the file bind to specific hostnames, local IPs, display servers, or hardware devices?
   -> **Alternate**
4. Does the file configure portable tool options, keybindings, aliases, or generic code?
   -> **Common**

---

## 3. Standard Yadm Commands Runbook

* **Check status**:
  ```bash
  yadm status
  ```
* **Process / Link alternates**:
  ```bash
  yadm alt
  ```
* **Add a new common file**:
  ```bash
  yadm add ~/.tmux.conf
  ```
* **Add a new alternate file**:
  ```bash
  mkdir -p ~/.config/yadm/alt/$(dirname <file>)
  mv <file>##<tags> ~/.config/yadm/alt/<path>##<tags>
  yadm add ~/.config/yadm/alt/<path>##<tags>
  yadm alt
  ```
* **Push with SSH Agent**:
  Ensure `ssh-agent` has your git key loaded (e.g. via `bw-load-ssh`), then:
  ```bash
  yadm push origin master
  ```
