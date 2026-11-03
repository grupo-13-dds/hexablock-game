# HexaBlock Suite: instructions for coding agents

HexaBlock Suite is a mobile app with three hexagonal puzzle games (Lines, Fit, Sort) built on **one generic engine**. Each game is an instantiation of the engine, never a copy of it. The app is Flutter/Dart, organized in Clean Architecture layers. The REST backend (NestJS) lives in a separate repository.

## Repository map

| Path | Holds | May depend on |
|---|---|---|
| `packages/domain/` | Entities and the generic engine, in pure Dart: `lib/geometry`, `lib/engine`, `lib/shared` | nothing |
| `packages/application/` | Use cases and the ports they declare | `domain` |
| `packages/adapters/` | Repository implementations, mappers, presenters | `application`, `domain` |
| `docs/` | Diagrams and project documentation | |

The Flutter app (frameworks layer and composition root) doesn't exist yet.

## Commands

Run these inside a package folder, for example `packages/domain`:

- `dart pub get`
- `dart format --output=none --set-exit-if-changed .`
- `dart analyze --fatal-infos`
- `dart test`

## Hard rules

1. The domain knows nothing about UI, storage or network: no Flutter, `dart:io`, HTTP or JSON imports, and no `toJson` or ORM annotations.
2. No switching on the game (gameId or variant type) outside the composition root (`main`). Variants differ only through their factories.
3. Every use case implements `IUseCase<TInput, TOutput>`.
4. Randomness and time reach the domain only through ports, never through `Random()` or `DateTime.now()`.
5. A change to a game rule updates that variant's spec first, whatever its size. Each variant has its own spec file with numbered rule IDs (the folder and ID format are not decided yet).
6. Never invent a business rule. When the assignment is unclear, ask.

## Conventions

- Tests are named `should_[expected]_when_[condition]`, written in Arrange–Act–Assert, and reference the rule ID they protect.
- Commits follow Conventional Commits, in English.
- Interfaces take an `I` prefix, type parameters are `T` plus their role (`TCell`, `TMove`, `TState`), and file names are snake_case.
- After each commit, before reporting the work as done, log the AI use in `AI_USAGE.md`, update the requirement statuses the commit moved in `docs/design-baseline.md`, and re-check `README.md` and `AI_USAGE.md` for any claim the commit made false.

## Ask before

- adding a dependency
- changing an engine interface
- pushing
- naming anything: a class, file, folder, branch or type parameter
