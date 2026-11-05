# HexaBlock Suite

[![CI](https://github.com/grupo-13-dds/hexablock-game/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/grupo-13-dds/hexablock-game/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

TODO: one badge per kind of test (unit, integration, widget), once each exists.

## Description

HexaBlock Suite is one mobile app holding several hexagonal puzzle games: Hexa Lines, Hexa Fit and Hexa Sort. All of them run on a **single generic engine**: each game is an instantiation of the engine, never a copy of it. The app is built with Flutter and Dart, with a pure-Dart domain layer organized in Clean Architecture layers. A separate NestJS REST API handles users, progress, leaderboards and level definitions.

TODO: link to the backend repository.

TODO: explain why Hexa Merge, the assignment's fourth variant, is not included, once the teacher confirms the reduction to three games in writing.

## Demo / Screenshots

TODO: one screenshot or GIF per game, once the screens exist.

## Architecture

TODO: Clean Architecture as applied here, with the layer diagram and the class diagram.

The code is split into one package per inner layer, so each package's `pubspec.yaml` lists only the layers it may depend on:

| Package | Layer | May depend on |
|---|---|---|
| `packages/domain` | Entities and the generic engine (`lib/geometry`, `lib/engine`, `lib/shared`) | nothing |
| `packages/application` | Use cases and the ports they declare | `domain` |
| `packages/adapters` | Repository implementations, mappers, presenters | `application`, `domain` |

The Flutter app (frameworks layer and composition root) is not created yet.

TODO: `packages/application` and `packages/adapters` have no `pubspec.yaml` yet, so their dependency limits are not enforced until those files exist.

## Generic Engine

One engine runs every game. It is written once against four type parameters, and each game fills them in:

| Parameter | Meaning | Lines | Merge |
|---|---|---|---|
| `TCell` | what a board cell holds | `Color` | `MergeTile` |
| `TMove` | what the player does | `PlacePiece` | `SlideMove` |
| `TPiece` | what the piece source deals | `Piece<Color>` | `MergeTile` |
| `TState` | the whole game state | `LinesState` | `MergeState<MergeTile>` |

### Bounds, and why each exists

Every type parameter was checked for a reason it should **not** be bounded; it is left unbounded only when such a reason holds.

| Parameter | Bound | Why |
|---|---|---|
| `TCell` (board, iterators, builders, `Piece`, and through them the engine and rules) | `extends IClonable<TCell>` | The board clones itself for undo, previews and iterators, so its cells must be clonable. `clone()` always returns a new object (`MergeTile` builds a new tile), except for `Color`: a Dart enum has exactly one instance per value. |
| `TMove` | `extends Object` | Nothing is called on a move (the rules interpret it), but a nullable move type would let `null` be played. |
| `TPiece` | `extends Object` | No generic code inspects a piece; a `null` piece would be ambiguous with an exhausted source. |
| `TState` (engine, rules, decorators, commands, factory) | `extends IGameState<TCell, TState>` | The engine clones states and reads their board and score; the second `TState` makes `clone()` return the concrete type without a cast. |
| `TState` in `StateMemento` | `extends IClonable<TState>` | It only calls `clone()`. |
| `TTile` (all Merge types) | `extends IMergeable<TTile>` | `MergeRules` merges tiles only through `canMergeWith` and `mergeWith`. `IMergeable<T>` extends `IClonable<T>`, because Dart has no "A and B" bounds and a tile must be both. |
| `TState` in `IScoringPolicy`, `TurnResult` | none | Neither calls anything on the state. |
| `T` in `IClonable`, `IMergeable`, `IRotatable`, `IHexIterator` | none | These interfaces are the bounds; bounding them again would be circular. |

TODO: `docs/EXTENSIBILITY.md` (how to add a fifth variant, with real class names) and the extensibility diagram.

## Design Patterns

TODO: each pattern used, with a short justification, a representative code snippet and a link to its code. Strategy and Abstract Factory are required.

## SOLID Principles

TODO: each principle with a concrete example from the code: the class or module where it applies, and why.

## AOP

TODO: the aspects implemented as decorators over the generic use case, and the SOLID-based strategy behind them.

## Getting Started

### Prerequisites

- Flutter, stable channel, which includes Dart. The domain package needs Dart 3.11 or later.
- Git

### Install

```bash
git clone https://github.com/grupo-13-dds/hexablock-game.git
cd hexablock-game/packages/domain
dart pub get
```

TODO: the exact Flutter version, `dart pub get` for `packages/application` and `packages/adapters` once they have a `pubspec.yaml`, and the command that runs the app, once the Flutter app exists.

## Running Tests

Inside each package folder, for example `packages/domain`:

```bash
dart analyze
dart test
```

The [CI workflow](.github/workflows/ci.yml) runs `dart format --output=none --set-exit-if-changed .`, `dart analyze --fatal-infos` and `dart test` on every pull request and every push to `main`, for each package under `packages/`, on Dart 3.11.0 (the minimum the packages support) and on the latest stable SDK.

TODO: the Flutter app's tests (`flutter test`), and a single command for the whole repository if the team adds one.

## AI Usage Documentation

The team uses Claude Code (model `claude-opus-5-5`) for design consultation and for writing documentation, with Engram for memory between sessions and gentle-ai to configure that workflow. Every result is reviewed by the member who ran the session. As of 2026-11-03 the app holds no Dart code yet; the AI-assisted share will be measured from git once app code is committed. Outside the app, the two Dart helper scripts of the project's Claude Code skills were written by Claude. The full log, prompts and critical evaluation are in [AI_USAGE.md](AI_USAGE.md).

## Contributing

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), written in English. For example:

- `feat(engine): add generic HexBoard with axial coordinates`
- `test(engine): add unit tests for GameEngine with fake cell type`
- `docs(readme): add extensibility guide`

On every pull request, CI checks each commit message with [commitlint](https://commitlint.js.org) (`commitlint.config.mjs`). To check a message locally, run `npm ci` once, then:

```bash
echo "feat(engine): add generic HexBoard" | npx commitlint
```

TODO: the list of allowed scopes, the branch workflow (protected `main`, branch naming), the pull-request process (reviewers, required checks), and whether to add a local commit-msg hook.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
