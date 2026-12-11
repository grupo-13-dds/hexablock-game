# HexaBlock Suite: instructions for coding agents

HexaBlock Suite is a mobile app with three hexagonal puzzle games (Lines, Merge, Fit; the assignment's fourth, Sort, is out of scope since 2026-12-08) built on **one generic engine**. Each game is an instantiation of the engine, never a copy of it. The app is Flutter/Dart, organized in Clean Architecture layers. The REST backend (NestJS) lives in a separate repository.

## Repository map

| Path | Holds | May depend on |
|---|---|---|
| `packages/domain/` | Entities and the generic engine, in pure Dart: `lib/contracts`, `lib/capabilities`, `lib/geometry`, `lib/board`, `lib/engine`, `lib/shared`, `lib/variants` | nothing |
| `packages/application/` | Use cases and the ports they declare | `domain` |
| `packages/adapters/` | Repository implementations, mappers, presenters | `application`, `domain` |
| `app/` | The Flutter app: the frameworks layer (screens, widgets) and the composition root, `lib/main.dart` | `adapters`, `application`, `domain`, Flutter packages |
| `docs/` | Diagrams and project documentation | |

Only `app/` may import Flutter or Flutter plugins; the three packages stay pure Dart.

## Commands

Run these inside a package folder, for example `packages/domain`:

- `dart pub get`
- `dart format --output=none --set-exit-if-changed .`
- `dart analyze --fatal-infos`
- `dart test`

Run these inside `app/`:

- `flutter pub get`
- `dart format --output=none --set-exit-if-changed lib test`
- `flutter analyze`
- `flutter test`

Both lists are the commands CI runs (`.github/workflows/ci.yml`); change them together.

## Hard rules

1. The domain knows nothing about UI, storage or network: no Flutter, `dart:io`, HTTP or JSON imports, and no `toJson` or ORM annotations.
2. No switching on the game (gameId or variant type) outside the composition root (`main`). Variants differ only through their factories.
3. Every use case implements `IUseCase<TInput, TOutput>`.
4. Randomness and time reach the domain only through ports, never through `Random()` or `DateTime.now()`.
5. A change to a game rule updates that variant's spec first, whatever its size. Each variant has its own spec file, `docs/specs/<game>.md`, with numbered rule IDs (`LIN-01`, `MRG-01`, `FIT-01`: a three-letter prefix per game).
6. Never invent a business rule. When the assignment is unclear, ask.
7. No language shortcuts, only SOLID design. Solve a design problem with the design (an interface, a pattern, a responsibility in the right class), never with a language feature that hides it: no nullable return, parameter or field for a case a type should model (use a Null Object when the absence has behavior of its own, or `Optional<T>` from `packages/domain/lib/shared/optional.dart` when it is only absence; never `isPresent`/`value` checks), no override that narrows a type to dodge an interface, no positional record or `$1`/`$2` standing in for a named concept, no type check (`is`) to discover a capability.
8. A parameter asks only for what the method uses: no whole object passed to read one field, and no nullable parameter standing in for a default (use a non-null parameter with a default value).
9. Go through the layers one at a time. An adapter may import application and domain types (the repository map), but at run time a driving adapter (a presenter, a view model, a CLI controller) never creates or calls `GameEngine` itself: every action goes through an application use case. Prefer reaching the layer directly inside; skipping one is discussed with the team first.

## Conventions

- Tests are named `should_[expected]_when_[condition]`, written in Arrange–Act–Assert, and reference the rule ID they protect on the first line of their body (`// Rule: LIN-05.`).
- Commits follow Conventional Commits, in English.
- Interfaces take an `I` prefix, type parameters are `T` plus their role (`TCell`, `TMove`, `TState`), and file names are snake_case.
- When a change closes a row of a "Doc updates owed by pending code changes" table, if one exists in `docs/requirements.md`, update every spot marked `doc-owed: <key>` in that commit, remove the markers and delete the row.
- Before each commit, include in that same commit: the AI use logged in `AI_USAGE.md`, the requirement statuses the change moves in `docs/requirements.md`, and fixes to any claim in `README.md` or `AI_USAGE.md` that the change makes false. These updates belong to the commit and need no follow-up commit of their own.

## Before opening a pull request

Run these four checks on the finished branch, over its whole diff against `main`:

| Check | What it answers | Where it lives |
|---|---|---|
| `verifier` | Do format, analyze and the tests pass, as CI runs them? | `.claude/agents/verifier.md` |
| `extensibility-reviewer` | Was the engine touched, and could the change have been a new class instead? | `.claude/agents/extensibility-reviewer.md` |
| Clean Architecture check | Does every import respect the layers (ARC-01…06)? | `.claude/skills/hexa-clean-architecture-check/SKILL.md` |
| Bug review | Does the diff hold correctness bugs? | Claude Code: `/code-review` (medium suggested; whoever runs it picks the level for the change). Any other agent: an equivalent review of the whole diff for correctness bugs. |

Fix every blocker before opening the pull request: a failing command, a broken hard rule, or a bug the review confirms. List any other finding you chose to keep in the pull request description, each with its reason.

An agent other than Claude Code reads the agent or skill file and follows it, as with the skills table.

## Project skills

The skills live in `.claude/skills/hexa-*/SKILL.md`. Claude Code loads them on its own; any other agent must read the matching file before the task.

| Before you… | Read |
|---|---|
| write or review tests | `.claude/skills/hexa-test-conventions/SKILL.md` |
| write or review Dart code | `.claude/skills/hexa-code-conventions/SKILL.md` |
| check layer boundaries | `.claude/skills/hexa-clean-architecture-check/SKILL.md` |
| log AI use | `.claude/skills/hexa-ai-usage-log/SKILL.md` |
| edit the README structure | `.claude/skills/hexa-readme-structure/SKILL.md` |
| write Architecture, Patterns, SOLID or AOP docs | `.claude/skills/hexa-design-docs/SKILL.md` |
| write Generic Engine docs or EXTENSIBILITY.md | `.claude/skills/hexa-generic-engine-docs/SKILL.md` |
| make a diagram | `.claude/skills/hexa-diagrams/SKILL.md` |
| build, restyle or review a screen or widget | `.claude/skills/hexa-ui-reference/SKILL.md` |

## Ask before

- adding a dependency
- changing an engine interface
- pushing
- naming anything: a class, file, folder, branch or type parameter

This file and the `hexa-*` skills win over any personal agent workflow (its naming habits or its test discipline, for example). The one exception is working notes under the gitignored `odd/` folder, which the agent may name itself.
