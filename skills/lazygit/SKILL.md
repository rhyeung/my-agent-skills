---
name: lazygit
description: Consult when answering questions about lazygit keybindings, panel navigation, configuration (config.yml), custom commands, staging lines or hunks, commits, rebasing, branching, stash, and reflog operations.
---

# Lazygit Operational & Configuration Guide

This skill guides the agent in answering questions about navigating, configuring, and performing git actions within the Lazygit terminal UI.

## 🎯 When to Use This Skill

Activate this skill whenever the user asks:
- How to execute specific git workflows in Lazygit (e.g., interactive rebase, squashing commits, line-by-line staging, resolving merge conflicts).
- What shortcut or keybinding to use for an action in Lazygit.
- Which panel or view context is required to perform an operation.
- How to configure Lazygit (`config.yml`), customize diff pagers (e.g. delta), or define custom commands and keybindings.

---

## 📖 Primary References

### Keybindings & Configuration
- **[references/Keybindings_en.md](references/Keybindings_en.md)**: Full keybindings dictionary across all 24 panel and sub-mode contexts.
- **[references/Config.md](references/Config.md)**: Official configuration manual covering all `config.yml` options and overrides.

### Workflow Recipes & How-To Guides
- **[references/Fixup_Commits.md](references/Fixup_Commits.md)**: Creating fixup commits (`shift-F`), amend commits, autosquash (`shift-S`), and finding base commits (`ctrl-f`).
- **[references/Undoing.md](references/Undoing.md)**: Undo actions (`z`), redo (`Z`), reflog recovery, discarding uncommitted changes, and rollbacks.
- **[references/Stacked_Branches.md](references/Stacked_Branches.md)**: Managing and rebasing stacked branches and interdependent PR chains.
- **[references/Range_Select.md](references/Range_Select.md)**: Range selection mode (`v`, `<shift+up>`, `<shift+down>`) for bulk squashing, moving, or dropping commits.
- **[references/Searching.md](references/Searching.md)**: Fuzzy searching and filtering commits and files (`/`).
- **[references/Custom_Command_Keybindings.md](references/Custom_Command_Keybindings.md)**: Defining custom menu shortcuts, user prompts, and shell command runners in `config.yml`.
- **[references/Custom_DiffRenderers.md](references/Custom_DiffRenderers.md)**: Integrating side-by-side or syntax-highlighted diff tools (Delta, Difftastic) into Lazygit.

When answering questions, consult the relevant reference file above to provide exact, authoritative key sequences and configuration syntax.

---

## ⚙️ Configuration File Locations

Lazygit configuration paths:
- **macOS (Default)**: `~/Library/Application Support/lazygit/config.yml`
- **Linux**: `~/.config/lazygit/config.yml`
- **Repo-specific override**: `<repo>/.git/lazygit.yml` or `.lazygit.yml` in any parent directory.

---

## 🗂️ Core Panels & Key Contexts

Lazygit operations are context-dependent based on the active panel:

| Number / Panel | Scope | Key Operations |
| :---: | :--- | :--- |
| **`1` Status** | Repository status, remotes, working tree info | Refresh (`R`), view command log (`@`), check repo info. |
| **`2` Files** | Working tree changes, staging, diff view | Stage file (`<space>`), stage line/hunk (`<enter>` then `<space>`), discard (`d`), commit (`c`), amend (`A`). |
| **`3` Branches** | Local branches, remotes, tags, worktrees | Checkout (`<space>`), new branch (`n`), pull (`p`), push (`P`), merge/rebase menu (`m`), fast-forward (`f`). |
| **`4` Commits** | Commit history, branch commits, reflog | Reword (`r`), squash down (`s`), fixup (`f`), drop commit (`d`), move commit up/down (`<ctrl+j>` / `<ctrl+k>`), cherry-pick (`c` / `v`). |
| **`5` Stash** | Stashed changes | Apply (`<space>`), pop (`g`), drop (`d`), new stash from files (`s`). |

---

## 💡 Guidance for Answering User Inquiries

1. **State the Panel Context**: Always tell the user which panel must be focused (e.g. `Files (2)`, `Commits (4)`).
2. **Provide the Exact Key Sequence**: Clearly format keys using code formatting (e.g. `<space>`, `c`, `s`, `d`).
3. **Detail Multi-Step Workflows**: If an action requires entering a sub-view (such as pressing `<enter>` on a file to enter line-by-line staging mode before pressing `<space>`), explain the step-by-step progression.
4. **Offer Safe Alternatives**: For destructive actions (e.g., discarding changes `d` or dropping commits), mention confirmation prompts or how to undo via the reflog (`z` in Lazygit).
