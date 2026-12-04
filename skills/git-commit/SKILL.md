---
name: git-commit
description: Guide the creation of clean, conventional, and technically precise git commits following industry best practices. Enforces natural human technical tone, bans AI-generated jargon and agent meta-references, and details atomic commit workflows.
---

# Git Commit Standards & Best Practice

This skill establishes standards for writing git commit messages and executing commits following Git industry best practices.

## When to Use This Skill

Activate this skill when:
- Staging changes and forming commits.
- Drafting, reviewing, or revising commit messages.
- Ensuring commit messages are free from AI jargon, agent personas, and fluff.

---

## 1. Commit Message Structure (Git Best Practice)

Follow standard Git commit formatting:

```text
<type>: <imperative summary>

[optional body: explain the 'why' and 'technical rationale', wrapped at 72 characters]

[optional footer: issue references, breaking changes]
```

### 1.1 Commit Types
Do not use scopes in the subject line (format strictly as `<type>: <summary>`). Valid types are:
- `feat`: Adds a new feature or user-facing functionality.
- `fix`: Resolves a bug, defect, or regression.
- `refactor`: Restructures code without changing external behaviour.
- `chore`: Tooling, build configuration, dependency updates, or routine maintenance.
- `docs`: Documentation additions or revisions.
- `test`: Adds, updates, or fixes test suites.
- `ci`: Changes to CI/CD pipelines, workflows, or infrastructure scripts.

### 1.2 Summary Line Best Practices
- **Imperative Mood**: Use imperative present tense (e.g., `add support for`, `fix null pointer in auth handler`, `refactor config parser`). Do not use past tense (`added`, `fixed`) or continuous tense (`adding`, `fixing`).
- **Capitalisation & Punctuation**: Keep type lowercase. Keep the summary concise, starting with a lowercase character (unless referencing proper nouns or acronyms), and do not end the subject line with a full stop.
- **Length Constraint**: Keep the summary line under 50 characters where practical, with a hard maximum of 72 characters.

### 1.3 Simple vs. Non-Trivial Commits
- **Simple / Routine** (single-file tweaks, typos, minor config bumps): Use `<type>: <summary>` only — omit the body.
- **Non-Trivial** (multi-file changes, pipeline/infra updates, bug fixes with non-obvious root causes): Include a body separated from the summary by a blank line.
- Focus the body on **why** the change was made and the technical context, rather than narrating **how** line by line (the diff already documents the code).
- Hard-wrap all body paragraphs at 72 characters.

---

## 2. Tone & Vocabulary Constraints

### 2.1 Language Standard
- Write all messages in **Australian English** (e.g., `standardise`, `optimise`, `behaviour`, `synchronise`, `initialise`).

### 2.2 Prohibited AI Personas & Meta-References
Commit history is a permanent engineering audit log. **NEVER** mention:
- **Internal Agent Personas & Swarm Roles**: No references to `goldfish`, `critic`, `synthesizer`, `coordinator`, `worker`, `reviewer`, `auditor`, etc.
- **AI Automation Terms**: No references to `subagent`, `agent`, `copilot`, `assistant`, `LLM`, `prompt`, `AI`, or `model`.
- **Review Meta-Commentary**: Never write phrases like:
  - `address goldfish feedback`
  - `resolve AI review comments`
  - `per prompt request`
  - `automated changes by assistant`
  - `implement suggested improvements from review agent`
- Frame all commits strictly around the **system**, **component**, or **business requirement** being updated (e.g., instead of `address goldfish review on error handling`, write `fix: improve unhandled rejection logging in auth service`).

### 2.3 Prohibited Clichés & Hype Words
Avoid flowery, marketing-like, or overly decorative language. Use direct, factual technical descriptions.
- **Do Not Use**:
  - `surgical` / `surgically`
  - `seamless` / `seamlessly`
  - `robust` / `robustly`
  - `comprehensive` / `comprehensively`
  - `streamlined` / `streamline`
  - `leverage` / `leveraging`
  - `revolutionise`
  - `effortless` / `pivotal` / `meticulous` / `delve` / `holistic`
- **Security & Organisational Restrictions**:
  - Never mention `talisman` in commit messages.

---

## 3. Commit Execution Best Practices

### 3.1 Logical Grouping & Cherry-Pickability
When a task involves changes across multiple concerns, break them into separate, staged commits rather than a single monolithic commit:
- **Group by Concern**:
  - Separate refactoring from behaviour changes.
  - Separate configuration, tooling, or dependency updates from business logic.
  - Group bug fixes and feature additions by their specific subsystem or component.
- **Independently Buildable**: Each individual commit must be self-contained and pass build/test checks so it can be safely cherry-picked or reverted in isolation without breaking the tree.
- **Selective Staging**: Use `git add <file>` (or stage specific hunks) to craft each commit incrementally rather than staging everything with blanket `git add .`.

### 3.2 Pre-Commit Hygiene & Verification
1. **Pre-Staging Review**: Run `git diff` and `git status` prior to staging to confirm only intended files and hunks are included.
2. **Verify Clean Diffs**: Ensure no accidental test artifacts, local environment files (`.env`), credentials, or temporary debugging statements are staged.
3. **Build & Test Validation**: Ensure local tests, linters, and type checks pass before committing. Do not commit broken code that fails downstream CI/CD pipelines.
4. **Clean History**: Maintain linear and clean branch history when preparing changes for pull requests.
