---
name: hexa-clean-architecture-check
description: Read-only Clean Architecture review of HexaBlock Suite's code. It runs the analyzer and a bundled import checker, then reviews what a script can't judge (concrete choices made only in main, what the application layer holds, generic use cases, no variant conditionals in the engine) and reports each finding with its rule ID (ARC-01…06 from docs/requirements.md, plus COMPOSITION-ROOT, APP-LAYER and FOLDERS defined in this skill). Use it whenever HexaBlock code in packages/ or the app is written, changed or reviewed, before a commit or pull request, when someone asks "does this respect the layers?", "check the architecture", "is this the right layer for X?" or "review my use case or engine code", and when a defense rehearsal touches the dependency rule, even if nobody says "Clean Architecture".
---

# hexa-clean-architecture-check

This skill only reports. It never edits code: the team writes HexaBlock's code and fixes what this check finds. Its job is to say which rule a piece of code breaks, where, and why, using the rule IDs below, so the team can defend every boundary at the defense.

## Why it matters

§2 of the assignment grades one engine, not four games, and §3.4 requires that dependencies always point inward. The teacher will change parts of the system live at the defense, such as swapping the database or a service. That only works if the inner layers know nothing about the outer ones. A boundary that leaks today becomes a rewrite during the defense.

## The rules

| ID | Rule | Checked by |
|---|---|---|
| ARC-01 | Dependencies between layers point inward only: domain ← application ← adapters ← app (frameworks and `main`) | Script for the three packages; review for `app/` until the script covers it <!-- doc-owed: checker-covers-app --> |
| ARC-02 | The domain (`packages/domain`) depends on no package and imports no I/O, JSON or UI (`dart:io`, `dart:convert`, `dart:html`, `dart:ui`, Flutter) | Script |
| ARC-03 | Use cases depend only on the domain and on ports declared in the application layer; they are generic, never one per variant | Script (external imports) and review |
| ARC-05 | The application layer imports no Flutter or I/O, so the frameworks layer can be replaced | Script |
| FOLDERS | Guideline, not a hard rule (only layer imports are hard rules): inside the domain, folders preferably import in order: `contracts` ← `capabilities` ← `geometry` ← `board` ← `engine` ← each variant, and every folder may import `shared`, which holds what the engine and the variants share (the scoring policy, the piece source, the factory interface); a variant never imports another variant. The domain may import from itself, so the script reports these as advice and they never fail the check; move a file only when the move makes the design clearer | Script (advice) |
| APP-LAYER | The application layer holds only use cases and what they declare: ports, inputs and outputs, plus the aspects (decorators) over `IUseCase` | Review |
| COMPOSITION-ROOT | `main` (the composition root) chooses which factory, repository, adapter and aspect is used. A factory builds its own products and scoring decorators. A use case builds domain entities, but never another use case, a repository or an adapter: it receives those through its constructor | Review |
| ARC-04 | Mappers and serialization live in the adapters layer | Review |
| GEN-03, §3.2 LSP | The engine has no conditionals on the variant | Review |
| AOP-01 | Cross-cutting concerns (logging, retries, timing) wrap use cases as decorators; use cases contain no logger calls (§3.5) | Review |

## Workflow

### 1. Run the tools

From the repository root:

```bash
dart analyze packages/domain        # repeat for each package with a pubspec.yaml, and the app
dart .claude/skills/hexa-clean-architecture-check/scripts/check_imports.dart
```

`check_imports.dart` reads each package's `dependencies` and every `import` and `export` in its `lib/`. It prints one line per finding (`ARC-02  packages/domain/lib/engine/x.dart:3  imports dart:io`) and exits with 1 when it finds anything. It skips `dev_dependencies` and `test/`, because tests may use `package:test` and `dart:io`.

If the team has written tests that guard the architecture, run them too, for example `dart test` in `packages/domain`.

When a package or a domain folder has no rule yet, the script prints `MAP` or "has no import rule". Their names are the team's choice, so ask where the new package or folder sits in the layers. Then add it to the `_layers` or `_domainFolders` map at the top of the script.

### 2. Review what the script can't judge

Read the changed files with these questions, and cite the rule ID for each problem you find:

- **APP-LAYER:** Does every class in the application layer play one of the allowed roles? Classes named after a mechanism (`*Assembly`, `*Manager`, `*Helper`) usually mean the logic belongs in a use case or in `main`. The team rejected `MatchAssembly` for this reason.
- **COMPOSITION-ROOT:** Does code outside `main` choose a concrete factory, repository, adapter or aspect? Does a use case construct another use case, a repository or an adapter instead of receiving it through its constructor? A factory building its own products and scoring decorators is allowed, and so is a use case building domain entities (`GameEngine`, `MatchTimer`). Domain value objects (`HexCoord`, `TurnResult`) may be constructed anywhere.
- **ARC-03:** Is there a use case per variant, such as `StartLinesGame`? Does a use case reach for a concrete class instead of a port?
- **GEN-03 and LSP:** Does the engine or shared code test the variant, for example `is LinesState`, `gameId == …` or a `switch` over variants? Each variant's behavior belongs in its own rules, factory or strategies.
- **ARC-04:** Does JSON or DTO mapping appear outside the adapters?
- **AOP-01:** Is there a logger, timer or retry call inside a use case's business code?
- **ARC-01 in `app/`:** <!-- doc-owed: checker-covers-app --> <!-- doc-owed: screens-adapter-types --> The script does not read `app/` yet. Does a screen or widget import the domain, or anything but the adapters and Flutter?

### 3. Report

Report in this shape, most severe first, without fixing anything:

| Rule | Where | Finding | Why it matters |
|---|---|---|---|
| ARC-01 | `packages/application/pubspec.yaml` | depends on `adapters` | an inner layer would know an outer one |

Close with what you ran and its result (analyzer, script exit code, tests), and say "No findings" when there are none. If a finding shows that the rule itself is wrong or silent, say so to the team. Don't bend the rule to fit the code.

## Scope

- Naming, file layout and comment conventions are `hexa-code-conventions`' job; test structure is `hexa-test-conventions`'. This skill checks only boundaries.
- The backend repository has its own layers and doesn't use this script.
