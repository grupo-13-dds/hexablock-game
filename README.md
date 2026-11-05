# HexaBlock Suite

[![CI](https://github.com/grupo-13-dds/hexablock-game/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/grupo-13-dds/hexablock-game/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

TODO: one badge per kind of test (unit, integration, widget), once each exists.

## Description

HexaBlock Suite is one mobile app holding four hexagonal puzzle games: Hexa Lines, Hexa Fit, Hexa Sort and Hexa Merge. All of them run on a **single generic engine**: each game is an instantiation of the engine, never a copy of it. The app is built with Flutter and Dart, with a pure-Dart domain layer organized in Clean Architecture layers. A separate NestJS REST API handles users, progress, leaderboards and level definitions.

Status: Hexa Lines and Hexa Merge are complete in the domain layer, with tests. Hexa Fit and Hexa Sort, the outer layers and the app are not built yet; [docs/requirements.md](docs/requirements.md) tracks every requirement.

TODO: link to the backend repository.

### Scoring and rules

The assignment leaves each game's scoring to the team (§5.1.6). These are the team's rules for the two games built so far.

**Hexa Lines** (endless): a hexagon of radius 4 (61 cells) and a tray of three pieces.

| Rule | Value |
|---|---|
| Cells placed | 1 point per cell |
| Lines cleared in one turn (combo) | `n` lines score `10 × n × n`: 10 for one line, 40 for two, 90 for three |
| Streak | from the second turn in a row that clears at least one line, the whole turn's points are doubled; a turn that clears nothing resets the streak |
| Pieces | six, equally likely: one cell, straight lines of 2, 3, 4 and 5 cells, and a 3-cell triangle |
| End | when no piece in the tray fits anywhere |

The combo is part of the scoring Strategy (`LinesScoring`). The streak is a Decorator: `LinesFactory` wraps the rules in `BonusMultiplierDecorator`. That way the same decorator can give any game a bonus, and the scoring policy stays a plain formula.

**Hexa Merge** (endless): the game 2048, on a hexagon of radius 2 (19 cells) with six slide directions instead of four.

| Rule | Value |
|---|---|
| Slide | every tile moves as far as it can in the chosen direction; two equal tiles that collide merge into one of double value, and each tile merges at most once per move, the leading pair first |
| Points | the sum of the tiles the merges produce (two 8s merging score 16) |
| Start | two tiles |
| Spawn | after each move that changes the board, one new tile on a random empty cell: a 2 with probability 9/10, a 4 with probability 1/10 |
| End | victory when a 2048 tile appears; defeat when no slide changes the board |
| Undo | one move |

**Random, yet repeatable.** §1.4 requires the spawns to be "injectable and reproducible (seeded)", and the project's rules forbid the domain from reading the clock or the operating system's randomness. So each game state holds a `SeededRandom`, a mulberry32 generator started from a seed. The seed comes from outside the domain: the play CLI takes it from `--seed` or the current time, and the app will take it in its composition root. A given seed always yields the same sequence, so the same moves replay the same game, and tests use fixed seeds. A spawn draws twice: `nextInt(10)` picks the tile (0 to 8 give a 2, 9 gives a 4), then `nextInt(empty cells)` picks the cell. The generator is part of the state and is cloned with it. Undoing and replaying a move therefore spawns the same tile on the same cell; undo cannot be used to reroll a spawn.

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
