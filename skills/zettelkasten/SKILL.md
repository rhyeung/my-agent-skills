---
name: zettelkasten
description: Create, organise, search, link, and maintain Zettelkasten slipbox notes in ~/zettelkasten/ for engineering knowledge, architectures, runbooks, and meetings.
---

# Zettelkasten Knowledge Base Skill

This skill provides comprehensive instructions for authoring, organising, cross-linking, and maintaining engineering knowledge within the `~/zettelkasten/` repository, with a primary focus on technical architectures, LZ2 migration runbooks, and infrastructure discoveries.

---

## 🎨 Note Style & Formatting Guidelines

- **Language Style**: All documentation, notes, and commit messages MUST use **Australian English** (e.g., `standardise`, `organisation`, `prioritise`, `synthesise`, `categorise`).
- **Plain ASCII Punctuation**: NEVER use typographic or "AI" Unicode punctuation characters when creating or editing documents. Always use plain ASCII equivalents:
  - Use `-` (hyphen-minus) instead of em-dash (`—`) or en-dash (`–`).
  - Use straight quotes (`"`, `'`) instead of curly/smart quotes (`“`, `”`, `‘`, `’`).
  - Use `...` instead of Unicode ellipsis (`…`), and `->` instead of Unicode arrows (`→`).
- **Location Structure**:
  - `~/zettelkasten/work/ea/`: Primary repository for EA engineering notes, architecture patterns, domain services, and technical discoveries.
  - `~/zettelkasten/daily/`: Daily logs and scratch notes.
  - `~/zettelkasten/weekly/`: Weekly summaries.
  - `~/zettelkasten/templates/`: Standup and meeting note templates.
- **Document Title**:
  - Single `#` H1 title on line 1. Do NOT include hashtags or classification tags on line 1; all tags belong strictly in the `## Zettelkasten Metadata` section at the bottom of the note.
- **Technical Precision & Depth**:
  - Avoid shallow or generic summaries.
  - Always include concrete technical specifications: exact AWS Account IDs, DNS names, Kong route paths, VPC CIDRs, OpenTofu version references, Azure Key Vault secret names, and CLI commands.
- **Confluence Links**:
  - Whenever documenting information extracted from Confluence or organisational design documents, include direct markdown links to the source pages for traceability.
- **Mermaid Diagram Validation**:
  - All Mermaid diagrams created in notes MUST be validated for syntactic correctness using the `mermaid-val` CLI tool (`mermaid-val <path-to-note.md>`) or `mmdc`.
  - Always quote edge labels containing parentheses, brackets, or special characters (e.g., `-->|"Label (Details)"|`) to prevent parser failures.

---

## 🔗 Zettelkasten Metadata & Bi-directional Linking Standard

Every note in `~/zettelkasten/work/ea/` MUST conclude with a standardized **Zettelkasten Metadata** section:

```markdown
---

## Zettelkasten Metadata

### Tags
#tag1 #tag2 #tag3

### Forward Links
* [[Target Note Title]]
* [[Another Related Note]]

### Backward Links
* [[Source Note Title]]
```

### Bi-directional Linking Workflow:
Whenever creating a new note or substantially updating an existing one:
1. **Discover Related Notes**: Search `~/zettelkasten/work/ea/` for related keywords and topics using search tools.
2. **Add Forward Links**: Add `* [[Related Note Name]]` to the new note's `### Forward Links` section.
3. **Update Backward Links in Existing Notes**: Open the relevant referenced notes and append `* [[New Note Name]]` under their `### Backward Links` (replacing `*None*` if present).

---

## 🛠️ Note Authoring Workflow

When instructed to record or update notes:

1. **Check for Existing Documentation**:
   - Inspect `~/zettelkasten/work/ea/` to avoid redundant duplicate notes and identify the most cohesive filename (e.g., `ea-tech-apiperimeter-services.md` or `customermanagement-lz2.md`).
2. **Structure the Content**:
   - **Document Title**: Single `# <Title>` on line 1 (no header tags on line 1).
   - **Executive Architecture Overview**: Problem domain, role, and key abstractions.
   - **Technical Deep Dive**: Tables for endpoint mappings, environments, authentication models, ports, and protocols.
   - **Operational CLI / Runbook**: Concrete commands (e.g., `az keyvault secret show`, `curl`, `terraform`/`tofu` plan).
   - **Zettelkasten Metadata Block**: Tags, Forward Links, and Backward Links.
3. **Validate Mermaid Diagrams**:
   - If the note contains Mermaid diagrams, execute `mermaid-val <path-to-note.md>` to verify error-free rendering. All parser errors must be resolved before completing the note.
4. **Execute Link Reconciliation**:
   - Edit the linked existing documents to maintain a fully connected bi-directional graph.
5. **Git Hygiene**:
   - Commit messages must follow the single-line format: `docs: <description>`.
   - Never mention "talisman" in commit messages.
