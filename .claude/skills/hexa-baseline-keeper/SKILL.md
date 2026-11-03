---
name: hexa-baseline-keeper
description: The only editor of HexaBlock Suite's design baseline, docs/design-baseline.md. It records each design change as a delta (what it replaces, which assignment requirement or named principle forces it, what it removes), appends decisions to the append-only section 6, opens and closes OPEN items, and updates requirement statuses. Use it whenever a HexaBlock design decision is made, changed or questioned, for example when a class, interface, pattern placement, type parameter, package or layer is added, renamed or removed, when an OPEN-xx item is settled, or when a requirement ID (GEN, SOL, PAT, ARC, AOP, TST, DIA, APP, API, REP, DOC, AI, DEL) changes status. Also use it when someone asks to "update the baseline" or "record this decision", asks whether something "is in the baseline", or wants a proposal checked for design drift, even if they don't name the file.
---

# hexa-baseline-keeper

`docs/design-baseline.md` is the design the team has agreed on, checked against the assignment ("Proyecto Semestral HexaBlock Suite", v1.0). Only this skill edits it. Other `hexa-*` skills read it and hand changes over to this one.

## Why the baseline is guarded

The team has to defend the design live, and the teacher will change critical parts during the defense. Early design sessions drifted: each critique got patched by adding a type, and earlier claims were quietly reversed until nobody could say what the design was. The baseline stops that by turning every change into an explicit, traceable delta. Two consequences follow:

- **The team owns the design.** This skill records and reviews decisions against the assignment; it doesn't redesign. When you have an idea, present it as a proposal and let the team decide.
- **Removing beats adding.** A change that only adds types needs a stronger reason than one that removes them (rule 2 of section 1). If you're about to add a type to answer a critique, look first for one to remove or merge.

## The baseline's sections

| Section | Holds | How it changes |
|---|---|---|
| 1. How this baseline changes | The change rules | Only through a decision in section 6 |
| 2. Scope | Variants, stack, team, due date | Updated in place |
| 3. Requirements checklist | One row per requirement ID: what the assignment asks, where it lives, its status | Updated in place |
| 4. Domain design | Packages and their dependencies, class tables per folder, variants, assignment name → baseline name | Updated in place, so it always shows the current design |
| 5. Outer layers | Application, adapters, frameworks, main | Updated in place |
| 6. Decisions | `D-nn` rows: decision and why | **Append-only** |
| 7. Open items | `OPEN-nn` questions | New rows appended; closed rows stay, marked |

The status values in section 3 are **Designed**, **Partial**, **Open** (with the OPEN item that blocks it) and **Not started**. Don't invent new ones.

## Workflow

### 1. State the delta

Before you edit anything, write the change in this form:

```text
Delta: <one line>
Replaces: <rows, classes or decisions it changes, with their IDs>
Forced by: <requirement ID and assignment section, e.g. "PAT-05, §3.3 Composite: pieces as compositions of cells">, or a named principle (e.g. "DIP", "Clean Architecture dependency rule", "team rule: composition over inheritance")
Removes: <types, rows or rules that go away, or "nothing">
Adds: <types or rows that appear, or "nothing">
```

"Forced by" must point to a requirement or a principle. "Claude suggested it" or "it seemed cleaner" don't count.

### 2. Check it against the assignment and the decisions

- Re-read the assignment section the delta touches (map below), not only the baseline's summary of it. The baseline paraphrases, and some requirements (the `I` prefix, the expected pattern placements, the state names) depend on the exact text.
- Search section 6 for decisions the delta contradicts. A contradiction means the new decision supersedes the old one, and you must name it.
- Check whether the delta settles or opens an OPEN item.

### 3. Get approval, or cite it

If the team already made the decision (an answer to a question, a request in an ODD document, a review comment), quote it with its date. Otherwise show the delta and ask, offering two or three options with one recommended. A new name (class, interface, file, folder) is always the team's choice. Applying an agreed rule to existing names, such as adding the `I` prefix to an interface that already exists, isn't a new name, but list every such rename in your report.

### 4. Edit

1. **Section 6.** Append one `D-nn` row per decision, numbered after the last row. Keep the table's three columns: put "Replaces …; removes …" inside the Decision cell and "Forced by …" in the Why cell. Never reword, renumber or delete an existing row. When a decision is replaced, the only change allowed to the old row is a marker at the start of its Decision cell: `*(Superseded by D-nn.)*`.
2. **Sections 2–5.** Update them to the new state. Rename or remove the classes, fix the "Where" and "Candidate examples" columns, and update section 4.6's name map. These sections describe the current design, not its history; section 6 holds the history.
3. **Section 7.** Close an item by starting its Question cell with `**Closed by D-nn.**` and keeping the question, because other documents cite OPEN IDs. Append new items as `OPEN-nn` after the last one.
4. **Statuses.** Update every section 3 row the delta affects.
5. **Header.** Update the "Last change" line with the date and the decision IDs.

### 5. Read back

- Search sections 2–5 for every name the delta removed or renamed. None may remain there; sections 6 and 7 keep them as history.
- Check that every `D-nn` and `OPEN-nn` cited anywhere in the file exists.
- Check that each edited table row still has the right number of `|` cells.
- Tell the team which IDs changed (new D rows, closed or new OPEN items, statuses), and list any mechanical renames.

If the change came from an AI session, `hexa-ai-usage-log` records that session; this skill only records the decision.

## The assignment

The assignment isn't in the repository. Each member keeps the HTML `Enunciado_ProyectoSemestral_HexaBlockSuite_v1.0_2026-10-23.html` (in Spanish). Ask for its path if you don't know it, and extract its text by stripping the tags, for example:

```bash
sed -E 's/<img[^>]*>//g; s/<[^>]+>/ /g' Enunciado_*.html | tr -s ' \t' ' ' | grep -v '^\s*$' > enunciado.txt
```

| § | Topic | Baseline IDs |
|---|---|---|
| 1–2 | Context, the four variants, what is graded | Section 2, OPEN-01 |
| 3.1 | Generic engine, bounded generics, `EXTENSIBILITY.md` | GEN-01…08 |
| 3.2 | SOLID with code examples; the ISP example (`IUndoable`, `ITimed`, `IRandomSeeded`) | SOL-01 |
| 3.3 | GoF patterns: Strategy and Abstract Factory mandatory, plus where the others are expected | PAT-01…15 |
| 3.4 | Clean Architecture: four layers, generic use cases, ports | ARC-01…06 |
| 3.5 | AOP with decorators or proxies | AOP-01 |
| 3.6 | Tests: names, AAA, fake cell type, CI | TST-01…08 |
| 4 | Class, layer and extensibility diagrams | DIA-01…04 |
| 5.1 / 5.2 | App features / backend | APP-01…11 / API-01…06 |
| 6 | README sections, Conventional Commits | DOC-01, DOC-02 |
| 7 | AI usage | AI-01, AI-02 |
| 8–9 | Deliverables, academic integrity | DEL-01, REP-01, REP-02 |

## Scope

- This skill changes only `docs/design-baseline.md`. It doesn't edit code, run architecture checks (`hexa-clean-architecture-check`) or write the README's design sections (`hexa-design-docs`, `hexa-generic-engine-docs`).
- When a code change contradicts the baseline, either the code is wrong or the baseline needs a delta. Ask the team which, and don't silently align one with the other.
