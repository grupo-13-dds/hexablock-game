---
name: hexa-design-docs
description: Writes and checks four sections of HexaBlock Suite's README, namely Architecture (Clean Architecture with the layer and class diagrams), Design Patterns (each GoF pattern with its justification, a real code snippet and a link, PAT-15), SOLID Principles (one real example per principle, SOL-01) and AOP (the aspects as decorators over the generic use case, AOP-01). Use it whenever one of those sections is written, updated or reviewed, when code that plays a pattern role or holds an aspect changes, when someone asks "how do I explain pattern X in the README?" or "which class shows SRP?", or before delivery and defense rehearsals that cover patterns, SOLID or layers, even if the README isn't mentioned.
---

# hexa-design-docs

These four README sections are where the course's main criteria (SOLID, GoF, Clean Architecture, AOP) are graded on paper. They must describe the code that exists, in words the team can repeat at the defense. `hexa-readme-structure` owns the README's skeleton; this skill owns the content of these sections.

## Rules for every section

- **Real code only.** Every snippet is copied from a file in the repository, trimmed to the lines that show the point (about 15 at most), with a relative link to the file. If the code doesn't exist yet, the section says what's planned, marked as planned, and shows no snippet. Never write example code that looks like the project's.
- **Same names as the code and the baseline.** Use the class names in the code and the requirement IDs and decisions in `docs/design-baseline.md`. When the code and the baseline disagree, stop and hand it to `hexa-baseline-keeper`.
- **Justify in the game's terms.** "Strategy lets Lines and Fit score differently without the engine knowing" beats a textbook definition. Say why the alternative was rejected when the baseline records it (for example D-02 for Template Method behind an interface).
- **Keep snippets in sync.** When code that a section quotes changes, update the snippet in the same change.

## Architecture (ARC-01…06)

- The four layers and what each holds, mapped to the repository: `packages/domain`, `packages/application`, `packages/adapters` and the Flutter app (frameworks and `main`), following the baseline's section 5.
- The dependency rule (§3.4), and how it's enforced: package dependencies, the import checker from `hexa-clean-architecture-check`, and any tests the team adds.
- The ports and their adapters, such as `IProgressRepository` with its local-storage implementation.
- What would change to swap a framework or a database (ARC-05). The teacher may ask for exactly this at the defense.
- Embed `docs/layers-diagram.svg` and `docs/class-diagram.svg` from `hexa-diagrams`, each with a link to its `.mmd` source.

## Design Patterns (PAT-01…15)

Start with a table, then one short subsection per pattern:

| Pattern | Category | Where | Why here |
|---|---|---|---|
| Strategy | Behavioral | [`IScoringPolicy`](packages/domain/lib/shared/i_scoring_policy.dart) | Each variant scores differently; the engine doesn't know which policy it holds |

(The path above shows the form; use the real file.)

- Cover Strategy and Abstract Factory first: they're mandatory (§3.3).
- For each pattern in the baseline's section 3.3, use the placement the assignment expects. Where the team's design differs (for example the match states, D-12 and OPEN-09), say so and why.
- The "Where" column comes from the pattern-role lines in the code's doc comments (`hexa-code-conventions`). Check both directions: every pattern claimed in the README has its role in a doc comment, and every role in the code appears in the table.
- Each subsection holds the justification, the snippet and the link. That's PAT-15.

## SOLID Principles (SOL-01)

One subsection per principle, each with a class or module from the code, a snippet and the reason. §3.2's examples guide the choice (the baseline's SOL-01 row lists candidates):

- **SRP:** geometry, rules, rendering and repositories in separate classes.
- **OCP:** a new variant is a new factory and new rules; `GameEngine` and the screens don't change.
- **LSP:** any `IGameRules` works in `GameEngine`, which has no conditionals on the variant.
- **ISP:** `IUndoable`, `ITimed` and `IRandomSeeded` are separate, and Lines doesn't implement `IUndoable`.
- **DIP:** use cases depend on `IProgressRepository` and `IPieceSource`, not on concrete classes.

## AOP (AOP-01)

- Which aspects exist (at least one of §3.5's list), and which use cases they wrap.
- The strategy: a decorator over `IUseCase<TInput, TOutput>` (for example `Logged<TInput, TOutput>`), built in `main`, with no AOP library and no logger calls in business code.
- Why it's SOLID: the use case stays closed to modification (OCP) and the aspect has one job (SRP).
- Why one aspect covers every variant: it wraps the generic use case (§3.5 counts this as evidence of good design).
- A snippet of the decorator and of the line in `main` that applies it.

## Checking the sections

Compare each section with the code: every link resolves, every snippet matches its file, every class named exists, and every requirement ID cited is in the baseline. Report mismatches with the section and the file.
