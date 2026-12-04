---
name: code-hygiene
description: Enforce standards for code comments, essential developer markers (TODO/FIXME/NOTE), whitespace hygiene, and noise reduction across all source code.
---

# Code Commenting & Hygiene Standards

This skill governs the standards for inline documentation, technical notes, and whitespace hygiene across all codebases.

## When to Use This Skill

Activate this skill when:
- Writing or editing source code files.
- Adding technical explanations or inline comments.
- Refactoring, cleaning up, or reviewing pull requests.

---

## 1. Code Commenting Standards

### 1.1 Technical Focus & Signal-to-Noise
- Comments must explain **why** an atypical decision or workaround was implemented, not what the code does. Self-documenting code with clear variable and function names is preferred over redundant comments.
- Use Australian English spelling in all comments and documentation (e.g., `behaviour`, `initialise`, `serialise`).

### 1.2 Zero Noise Rules
- **No Emojis**: Never include emojis in comments, docstrings, or log statements.
- **No Numbering**: Never use ordered lists or step numbers (e.g., `1.`, `2.`, `Step 1:`) inside inline code comments.
- **No AI Attribution**: Do not add comments indicating that code was written, refactored, or suggested by an AI, subagent, or persona.

### 1.3 Essential Markers
- **Preserve Critical Annotations**: Never delete existing `TODO`, `FIXME`, or `NOTE` comments unless the underlying issue has been explicitly resolved in the current changeset.
- **Standard Format**: When introducing markers, use standard uppercase conventions:
  - `// TODO: brief technical description`
  - `// FIXME: description of known defect`
  - `// NOTE: essential technical consideration or constraint`

---

## 2. File & Whitespace Hygiene

- **Empty Lines**: Blank lines must be completely empty (containing zero whitespace, no trailing spaces, and no tabs).
- **Line Endings**: Maintain consistent Unix line endings (`LF`).
- **File Termination**: Ensure source files end with a single newline.
