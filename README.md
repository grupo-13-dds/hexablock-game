# HexaBlock Suite

[![CI](https://github.com/grupo-13-dds/hexablock-game/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/grupo-13-dds/hexablock-game/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

TODO: one badge per kind of test (unit, integration, widget), once each exists.

## Contents

- [Description](#description)
- [Demo / Screenshots](#demo--screenshots)
- [Architecture](#architecture)
- [Generic Engine](#generic-engine)
- [Design Patterns](#design-patterns)
- [SOLID Principles](#solid-principles)
- [AOP](#aop)
- [Getting Started](#getting-started)
- [Running Tests](#running-tests)
- [Documentation](#documentation)
- [AI Usage Documentation](#ai-usage-documentation)
- [Contributing](#contributing)
- [Team](#team)
- [License](#license)

## Description

HexaBlock Suite is one mobile app holding four hexagonal puzzle games: Hexa Lines, Hexa Fit, Hexa Sort and Hexa Merge. All of them run on a **single generic engine**: each game is an instantiation of the engine, never a copy of it. The app is built with Flutter and Dart, with a pure-Dart domain layer organized in Clean Architecture layers. A separate NestJS REST API handles users, progress, leaderboards and level definitions.

Status: Hexa Lines, Hexa Merge and Hexa Fit are complete in the domain layer, with tests; Fit's 15 levels are still to be designed. Hexa Lines is playable in the Flutter app (`app/`), with drag and drop and a saved high score; the Merge and Fit screens, Hexa Sort and the backend integration are not built yet; [docs/requirements.md](docs/requirements.md) tracks every requirement.

The backend lives in its own repository: [grupo-13-dds/hexablock-backend](https://github.com/grupo-13-dds/hexablock-backend).

### Scoring and rules

The assignment leaves each game's scoring to the team (§5.1.6). These are the team's rules for the three games built so far. The full rules, each with an ID that its tests cite, are in [docs/specs/lines.md](docs/specs/lines.md), [docs/specs/merge.md](docs/specs/merge.md) and [docs/specs/fit.md](docs/specs/fit.md); when a rule changes, the spec changes first.

**Hexa Lines** (endless): a hexagon of radius 4 (61 cells) and a tray of three pieces.

| Rule | Value |
|---|---|
| Cells placed | 1 point per cell |
| Lines cleared in one turn (combo) | `n` lines score `10 × n × n`: 10 for one line, 40 for two, 90 for three |
| Streak | from the second turn in a row that clears at least one line, the whole turn's points are doubled; a turn that clears nothing resets the streak |
| Pieces | ten shapes, equally likely: one cell; straight lines of 2, 3, 4 and 5 cells; the 3-cell triangle and bent line; the 4-cell rhombus, arch and zigzag. Each comes in one of the six turns, also equally likely, all drawn from the game's seed (LIN-03, LIN-11) |
| End | when no piece in the tray fits anywhere |

The combo is part of the scoring Strategy (`LinesScoring`). The streak is a Decorator: `LinesFactory` wraps the scoring policy in `BonusMultiplierScoring`. That way the same decorator can give any game a bonus, and `LinesScoring` stays a plain formula.

**Hexa Merge** (endless): the game 2048, on a hexagon of radius 2 (19 cells) with six slide directions instead of four.

| Rule | Value |
|---|---|
| Slide | every tile moves as far as it can in the chosen direction; two equal tiles that collide merge into one of double value, and each tile merges at most once per move, the leading pair first |
| Points | the sum of the tiles the merges produce (two 8s merging score 16) |
| Start | two tiles |
| Spawn | after each move that changes the board, one new tile on a random empty cell: a 2 with probability 9/10, a 4 with probability 1/10 |
| End | victory when a 2048 tile appears; defeat when no slide changes the board |
| Undo | one move |

**Random, yet repeatable.** §1.4 requires the spawns to be "injectable and reproducible (seeded)", and the project's rules forbid the domain from reading the clock or the operating system's randomness. So each match has one `SeededRandom`, a mulberry32 generator started from a seed, and it lives in the game state, beside the piece source it feeds. Everyone sees it as an [`IRandomSource`](packages/domain/lib/contracts/i_random_source.dart) (`nextInt`, the `seed` every source must report, and `clone`). The seed comes from outside the domain, as a number: `StartGameUseCase` takes it in its request, the app's adapters will draw it, and the tests pass fixed seeds. The variant's factory makes the generator from it, since only the variant knows whether it is random: `createInitialState(board, pieces, seed)` seeds a `SeededRandom` for Lines and Merge, and Fit's factory ignores the seed and gives its match [`NoRandom`](packages/domain/lib/engine/no_random.dart), the Null Object whose every draw is 0. The caller never needs to know which games are random, and every variant is built and played the same way. A given seed always yields the same sequence, so the same moves replay the same game, and tests use fixed seeds. A spawn draws twice: `nextInt(10)` picks the tile (0 to 8 give a 2, 9 gives a 4), then `nextInt(empty cells)` picks the cell. A snapshot of a move is a copy of the game state, so it copies the generator and the piece source with the board: undoing and replaying a move spawns the same tile on the same cell, and undo cannot be used to reroll a spawn.

**Hexa Fit** (levels): fill a level's figure exactly with the level's pieces. Its score is its stars.

| Rule | Value |
|---|---|
| Pieces | the level's own list, in a fixed order, three offered at a time; a placed piece's slot is refilled at once |
| Placement | every cell of the piece on an empty cell of the figure; a piece can be turned 60° either way before it is placed, never mirrored |
| End | victory when every piece is placed, which fills the figure; a level cannot be lost |
| Undo | unlimited undo and redo |
| Moves | only placements by hand count; undo never lowers the count and redo never raises it |
| Stars | 3, minus 1 over the level's minimum moves (2 over its second move limit), minus 1 over its first time limit (2 over its second); never below 1. Paused time is not counted |

Moves and time take stars on their own. `FitScoring` gives the winning turn its stars after the moves have taken theirs; it reads the move count through `IMoveCounted`, implemented by the match's `MoveCounter`, which the session raises only for an accepted move: undo and redo never change it (see [Who owns what in a match](#who-owns-what-in-a-match)). The winning move is scored before the session counts it, so `FitScoring` adds that move itself (`moves + 1`). The time is a Decorator: `FitFactory` wraps `FitScoring` in `TimedScoring`, which reads the playing time and hands it to `FitScoring.starsAfterTime`, where the time penalty and the one-star floor are written. The level only holds its limits, as a `StarBrackets` a screen can show in the level's description.

## Demo / Screenshots

TODO: one screenshot or GIF per game, once the screens exist.

## Architecture

HexaBlock Suite follows Clean Architecture: four layers, and every dependency points inward, toward the domain. The inner layers know nothing about the outer ones, so a framework, a database or a REST client can be replaced without touching the rules of the games.

![The four Clean Architecture layers of HexaBlock Suite](docs/diagrams/layers-diagram.png)

Editable source: [docs/diagrams/layers-diagram.mmd](docs/diagrams/layers-diagram.mmd). Dashed boxes and arrows are **planned**: only the domain exists today.

### Who owns what in a match

A match is split between two objects: the **engine**, which owns the board, and a **session**, which owns the match. The split is what makes the assignment's ISP example, "Lines doesn't implement `IUndoable`" (§3.2), true by type instead of by convention, so every other part of the domain is placed around it.

#### Three facts decide the split

1. **Undo differs between games.** Lines has none ([LIN-10](docs/specs/lines.md)); Fit undoes and redoes without limit ([FIT-09](docs/specs/fit.md)); Merge undoes one move ([MRG-10](docs/specs/merge.md)).
2. **Undo has to go through the match phases.** Only Playing accepts an undo, Resolving performs it and picks the next phase, and it is announced like a move (see the State pattern's decisions below). A history that bypassed the phases could undo a paused or finished match.
3. **Working on the board doesn't differ between games or capabilities.** Taking a turn, committing it, copying the board and restoring a copy are the same code for Lines, Fit and Merge, with or without undo.

From facts 1 and 2, the object that owns the phases must exist in two kinds, one that can undo and one that can't: that is the session. From fact 3, the object that owns the board needs only one kind: that is the engine. The split separates what varies with a game's capabilities from what never varies. If one of the three facts stopped being true, the split would go with it: with undo in every game there would be one kind of session and no reason for two objects; with undo outside the phases, a separate history object would do; with board work that depended on undo, the board would belong to the sessions and the engine would be empty.

#### The owners

| Responsibility | Owner | Why |
|---|---|---|
| The board: the game state, with its cells, tray, score and random generator | [`GameEngine`](packages/domain/lib/engine/game_engine.dart) | It is what the rules change and every turn commits. |
| Running a turn on the board: the rules, then commit or roll back | `GameEngine`, driven by [`MoveCommand`](packages/domain/lib/engine/commands/move_command.dart) | Work on the board, identical for every game. |
| Snapshots: copying the board and putting a copy back | `GameEngine` | Memento pattern: only the owner of the state, the originator, may copy it and restore it, which is why only the engine can read a `StateMemento`. |
| One move's two snapshots, before and after | `MoveCommand` | A command is one move that can be taken back and done again; it carries its own two copies. |
| The order of moves for undo and redo | [`ICommandHistory`](packages/domain/lib/engine/commands/i_command_history.dart), owned by [`UndoableGameSession`](packages/domain/lib/engine/undoable_game_session.dart) | Undo is a capability of the match, so only a match that can undo has a history; Lines' [`GameSession`](packages/domain/lib/engine/game_session.dart) has none. |
| The phase (Menu, Playing, Resolving, Paused, Victory, GameOver) and which request it accepts | each session | The match owns its phase: the session is the State pattern's context and passes itself to the phases. |
| The clock | each session | It measures the match: it runs or stops when the session changes phase (`clockRuns`). |
| The move counter | each session | It counts the match's moves: the session adds one when a turn is accepted, and undo and redo never change it (FIT-10). |
| The listeners, and announcing to them | each session | Events describe the match (a phase changed, a move was refused, points were scored), so listeners subscribe to the match. The session also refuses requests while it is announcing, and keeps a listener's error from stopping the others. |
| What to announce, and when | the match phases and the rules | Phases announce phase changes and refusals; the rules return each turn's events. Neither the engine nor the session decides it. |

The engine therefore asks nothing and decides nothing: it holds the board and does the work it is asked to do. Its interface, [`IGameEngine`](packages/domain/lib/engine/i_game_engine.dart), is the board's state, its rules, `capture`, `restore` and `commit`. The outer layers never hold it: a factory hands it to the session it builds, and the screens and use cases see only the session's roles, [`IGameSession`](packages/domain/lib/engine/i_game_session.dart) and, for Fit and Merge, [`IUndoable`](packages/domain/lib/capabilities/i_undoable.dart).

#### Why the undoable session owns the history

| Candidate owner | Verdict |
|---|---|
| The game state (`LinesState`, `FitState`, …) | Not possible. The history is a list of copies of the state: inside the state, each copy would contain the history, and restoring an old copy would also restore an old history, losing the moves that redo needs. Lines' state would carry one too. |
| The engine | Every match would have a history, and Lines would need a history that never has a move to take back (a Null Object). That was the design until this change, and it met §3.2 only by documentation. |
| The application layer (the undo use case) | It can't reach the phases, so an undo would skip the State pattern (fact 2) and AGENTS.md rule 9. |
| **`UndoableGameSession`** | Chosen. It is the only object that both owns the phases, so an undo goes through them, and exists only for games that can undo. It also plays each turn, so it records the move before any event is announced, and a screen refreshing on events already sees the right `canUndo`. |

#### How a move travels

```
Screen → use case → IGameSession.play(move)
  UndoableGameSession → current phase.play(this, move)              (State)
    PlayingState → ResolvingState.resolvePlay(ctx, move)
      ctx.playTurn(move) → MoveCommand(engine, move).execute()     (Command)
        engine.capture() · rules.takeTurn(engine.state, move) · engine.commit(result) · engine.capture()   (Memento)
      session: count the move; UndoableGameSession also records the command
      result.outcome.leave(ctx, events) → next phase, events announced by the session   (Observer)
```

An undo travels the same way: `IUndoable.undo()` → the current phase with the session's history → `ResolvingState.resolveUndo` → `history.undo()` → the command restores its "before" snapshot through the engine → the restored board's outcome picks the next phase, announcing `StateRestored`.

#### Costs accepted

- The two sessions each contain the match code (the phases, announcing with its guard and error handling, the clock and the counter). The member chose that over a shared helper class or inheritance, so the match stays the owner of its phase; the same tests run against both sessions to keep the two copies in step.
- The concrete `GameSession` and `UndoableGameSession` expose the `IMatchContext` members the phases use. Only `main`, the composition root, holds a concrete session; everything else holds a role. The [trade-offs table](#trade-offs-accepted) records it.
- Each game's factory gains a fifth type parameter, `TSession`, so the session's real type (and with it `IUndoable`) reaches `main` without a type check. See [Abstract Factory](#abstract-factory).

### The domain, one diagram per area

Six smaller diagrams split the domain by the question each one answers. Each shows the members only of the classes it is about, writes generics in UML template notation and names each class's pattern role as a stereotype in its box.

**Engine and sessions.** Who owns what in a match. `GameEngine`, through `IGameEngine`, owns the board: the game state and the rules, the snapshots (Memento originator) and `commit`; it is the receiver of each `MoveCommand`. The two sessions own the match: `GameSession` (Lines) implements `IGameSession` and `IMatchContext`; `UndoableGameSession` (Fit, Merge) also implements `IUndoable` and holds the `ICommandHistory`. Each session holds the engine, the current phase, the listeners with the listener error sink, the timer and the move counter. Neither the engine nor a session sees the factory.

![Engine and sessions diagram: GameEngine and IGameEngine own the board; GameSession and UndoableGameSession, with IGameSession, IMatchContext and IUndoable, own the phase, listeners, timer, move counter and, for the undoable one, the history](docs/diagrams/engine.png)

Editable source: [docs/diagrams/engine.mmd](docs/diagrams/engine.mmd).

**Variants.** The abstractions every variant implements: `IGameVariantFactory` with its fifth type parameter `TSession` and `createSession`, `IGameRules` through `TurnTemplate`, `IGameState`, `IScoringPolicy` with its decorators, `IPieceSource` and `IProgressModel`, and the two sessions a factory can bind as `TSession`.

![Variants diagram: the abstract factory, the abstractions it creates and the session it binds as TSession](docs/diagrams/variants.png)

Editable source: [docs/diagrams/variants.mmd](docs/diagrams/variants.mmd).

**States.** `IMatchState`, the six states, the `playTurn`, `transitionTo` and `reject` they call on `IMatchContext`, the history that `undo` and `redo` are handed, and the outcomes (`IOutcome`: `StillPlaying`, `Won`, `Lost`) that choose the phase after Resolving.

![States diagram: the six match states, the outcomes StillPlaying, Won and Lost, and the transitions between them](docs/diagrams/states.png)

Editable source: [docs/diagrams/states.mmd](docs/diagrams/states.mmd).

**Rules.** `TurnTemplate` and the three rules classes that extend it, with the type each one binds to `TCell`, `TMove` and `TState`, and the `IOutcome` that `evaluate` returns.

![Rules diagram: TurnTemplate and LinesRules, MergeRules and FitRules with their generic bindings](docs/diagrams/rules.png)

Editable source: [docs/diagrams/rules.mmd](docs/diagrams/rules.mmd).

**Moves.** The `MoveCommand` a session's `playTurn` creates, with the engine as its receiver, the `StateMemento`s it keeps (one copy of the game state each), the `TurnResult` it returns with its `ActionResult` verdict and `IOutcome`, and the `ICommandHistory` that only `UndoableGameSession` owns, with `CommandHistory`. `GameSession` keeps no command.

![Moves diagram: MoveCommand with IGameEngine as its receiver, StateMemento, TurnResult, and the CommandHistory owned by UndoableGameSession](docs/diagrams/moves.png)

Editable source: [docs/diagrams/moves.mmd](docs/diagrams/moves.mmd).

**Board.** The board, its two builders (`RadialBoardBuilder`, `FixedBoardBuilder`), its iterators, the shapes, the grid geometry every factory is given, and the `PieceTray` of the tray games.

![Board diagram: Board, its builders and iterators, the shapes, IGridGeometry and PieceTray](docs/diagrams/board.png)

Editable source: [docs/diagrams/board.mmd](docs/diagrams/board.mmd).

**Implemented variants.** Hexa Lines, Hexa Merge and Hexa Fit, one diagram each, with its factory, the types it binds to the engine's generics and the session it binds as `TSession`: Lines binds `GameSession`, with no history; Merge and Fit bind `UndoableGameSession`, with `CommandHistory.limited(1)` and `CommandHistory()`.

![Hexa Lines: its factory, the types it binds to the engine's generics and its session, GameSession](docs/diagrams/lines.png)

Editable source: [docs/diagrams/lines.mmd](docs/diagrams/lines.mmd).

![Hexa Merge: its factory, the types it binds to the engine's generics and its session, UndoableGameSession with a one-move history](docs/diagrams/merge.png)

Editable source: [docs/diagrams/merge.mmd](docs/diagrams/merge.mmd).

![Hexa Fit: its factory, the types it binds to the engine's generics and its session, UndoableGameSession with an unlimited history](docs/diagrams/fit.png)

Editable source: [docs/diagrams/fit.mmd](docs/diagrams/fit.mmd).

### The full class diagram

The class diagram draws every main class of the domain in one package per area, with the generics and how each variant instantiates them, including the engine, the two sessions and the session each factory binds. It is large, so it is collapsed here; open the [full-size PNG](docs/diagrams/class-diagram.png) to zoom in.

<details>
<summary>Full class diagram of the domain layer</summary>

![Class diagram of the domain layer](docs/diagrams/class-diagram.png)

</details>

Editable source: [docs/diagrams/class-diagram.mmd](docs/diagrams/class-diagram.mmd). Every diagram is Mermaid, in [docs/diagrams/](docs/diagrams/), and shares the config in [mermaid-config.json](docs/diagrams/mermaid-config.json); `bash tools/render-diagrams` renders them all.

On 2026-11-11 the team moved back to Mermaid, rendered to PNG by the pinned Mermaid CLI 12.0.0 through `bash tools/render-diagrams` (it needs Node.js; the first run downloads the CLI and a headless Chrome), with the shared config [docs/diagrams/mermaid-config.json](docs/diagrams/mermaid-config.json). Generics render as `Board<TCell>` (written `Board~TCell~` in the source). The reason: the team preferred Mermaid's look, and the sources stay text, reviewed in pull requests like code. The PNG is committed beside each source.

### The layers

| Layer | Holds | Repository | Status |
|---|---|---|---|
| Domain (entities) | The hexagonal geometry, the generic engine and the abstractions every variant implements. Pure Dart, no packages | `packages/domain` | Built; Hexa Lines, Hexa Merge and Hexa Fit complete, with tests (Fit's levels still to be designed) |
| Application (use cases) | Generic use cases (`StartGame`, `ApplyMove`, `UndoMove`, `SaveProgress`, `SyncLeaderboard`), each implementing `IUseCase<TInput, TOutput>`, and the ports they declare | `packages/application` | Started: [`IUseCase`](packages/application/lib/i_use_case.dart) and six generic use cases, `StartGameUseCase`, `ApplyMoveUseCase`, `UndoMoveUseCase`, `RedoMoveUseCase`, `PauseGameUseCase` and `ResumeGameUseCase`, with tests that play a whole game of each variant through them; `SaveProgressUseCase` and `LoadProgressUseCase` over the [`IProgressRepository`](packages/application/lib/ports/i_progress_repository.dart) port; `ListLevelsUseCase` over the [`ILevelCatalog`](packages/application/lib/ports/i_level_catalog.dart) port and the domain's `LevelUnlockRule`; `StartLevelUseCase`, which starts a level by its id through the game's `ILevelFactorySource`; the logging aspect over the `ILogger` port |
| Interface adapters | Repository implementations, mappers (including per-variant state serialization), presenters and view models | `packages/adapters` | Started, in pure Dart: [`StopwatchClock`](packages/adapters/lib/clock/stopwatch_clock.dart) for the domain's `IClock`; [`JsonFileProgressRepository`](packages/adapters/lib/repositories/json_file_progress_repository.dart) (one JSON file per game) and [`InMemoryProgressRepository`](packages/adapters/lib/repositories/in_memory_progress_repository.dart) (for integration tests) for `IProgressRepository`; [`ProgressJsonMapper`](packages/adapters/lib/mappers/progress_json_mapper.dart); [`MatchPresenter`](packages/adapters/lib/presenters/match_presenter.dart), one presenter for every game, which keeps each game's session type so undo reaches only undoable games, with Lines' and Merge's view models and a layout per grid shape. Fit's view model and per-variant state serialization are pending |
| Frameworks and `main` | The Flutter app and the composition root, the only place that names concrete classes | `app` | Started: [`main.dart`](app/lib/main.dart) wires Lines with its adapters and wraps every use case with the logging aspect; [`LinesScreen`](app/lib/screens/lines_screen.dart) plays it by drag and drop through [`DraggablePiece`](app/lib/widgets/draggable_piece.dart) and [`BoardPainter`](app/lib/widgets/board_painter.dart). It opens on [`HomeScreen`](app/lib/screens/home_screen.dart), the game selector, and a finished match opens [`VictoryScreen`](app/lib/screens/victory_screen.dart) or [`DefeatScreen`](app/lib/screens/defeat_screen.dart). [`MergeScreen`](app/lib/screens/merge_screen.dart) plays Merge by swipes, and Fit opens on [`LevelGridScreen`](app/lib/screens/level_grid_screen.dart), whose levels [`FitScreen`](app/lib/screens/fit_screen.dart) plays by turning and dragging pieces |

### The domain's folders

Inside `packages/domain/lib`, each folder preferably imports only the folders before it, and every folder may import `shared`. This is a best-practice guideline, not a hard rule: the domain may import from itself, and only imports between layers are hard rules.

`contracts` ← `capabilities` ← `geometry` ← `board` ← `engine` ← `variants/<name>`, with `shared` open to all of them

`shared` holds what the engine and the variants have in common: the scoring policy that `TurnTemplate` asks for points, the piece source, the progress models and the factory interface. Sharing them is its point, so `engine` imports it (`TurnTemplate` and the scoring decorators import `IScoringPolicy`) and it imports `engine` back (the factory names `IGameRules`; the progress models read `GameResult`). The two folders depend on each other on purpose.

A variant folder (`variants/lines`, `variants/merge`, `variants/fit`) may import the core folders and itself, never another variant. A new variant needs no change to this rule.

### How the dependency rule is enforced

- **Package dependencies.** [`packages/domain/pubspec.yaml`](packages/domain/pubspec.yaml) lists no dependencies, only `test` and `lints` for development. Each outer package lists only the layers it may depend on: [`packages/application/pubspec.yaml`](packages/application/pubspec.yaml) depends on `domain` alone, and [`packages/adapters/pubspec.yaml`](packages/adapters/pubspec.yaml) depends on `application` and `domain` and on no Flutter package.
- **Import checker.** [`check_imports.dart`](.claude/skills/hexa-clean-architecture-check/scripts/check_imports.dart) reads every `import` and `export` and reports a layer that depends outward, a domain file that imports `dart:io`, `dart:convert` or UI code, and, as advice that never fails the check, a domain folder that imports against the order above. It is run by hand, through the `hexa-clean-architecture-check` skill; CI does not run it yet.
- **Rules without a script yet.** That the engine has no conditional on the variant, and that only `main` names concrete classes, are checked by review.

### Ports and adapters

A use case declares the port it needs, for example [`IProgressRepository`](packages/application/lib/ports/i_progress_repository.dart), and an adapter implements it: [`JsonFileProgressRepository`](packages/adapters/lib/repositories/json_file_progress_repository.dart) keeps each game's progress in a JSON file on the device, and `InMemoryProgressRepository` keeps it in memory for integration tests. The use case receives the port through its constructor and never names the adapter. The domain already follows this idea at its own scale: the rules draw randomness from the `IRandomSource` their state holds, and a session's clock (`MatchTimer`) reads time through an `IClock`, never through `Random()` or `DateTime.now()`. See [`i_random_source.dart`](packages/domain/lib/contracts/i_random_source.dart) and [`i_clock.dart`](packages/domain/lib/contracts/i_clock.dart).

### What changes to swap a framework or a database (ARC-05)

Planned design, since the outer layers do not exist yet:

- **Another database or storage:** write a new class that implements the port (for example `IProgressRepository`) in `packages/adapters`, and register it in `main`. The use cases, the engine and the games do not change.
- **Another UI framework:** replace the screens and the composition root. The presenters, the use cases and the domain do not change.
- **Today:** the domain imports no framework, storage or network code, so there is nothing in it to replace.

### Pending in this layer

The use cases, their ports, the first adapters (the clock, the logger, the progress stores and the match presenter) and the Flutter app with its composition root are built; the app plays Lines so far. The layer diagram draws what is built and marks the rest as planned and [docs/requirements.md](docs/requirements.md) tracks them (ARC-03, ARC-04, ARC-05).

## Generic Engine

One engine runs every game. The engine, its rules and the two sessions are written once against `TCell`, `TMove` and `TState`; the piece source adds `TPiece` and the factory adds `TSession`. Each game fills them in:

| Parameter | Meaning | Lines | Merge | Fit |
|---|---|---|---|---|
| `TCell` | what a board cell holds | `Color` | `MergeTile` | `PieceId` |
| `TMove` | what the player does | `PlacePiece` | `SlideMove` | `FitPlacement` |
| `TPiece` | what the piece source deals | `Piece<Color>` | `MergeTile` | `Piece<PieceId>` |
| `TState` | the whole game state | `LinesState` | `MergeState` | `FitState` |
| `TSession` | the session a match runs in | `GameSession<Color, PlacePiece, LinesState>` | `UndoableGameSession<MergeTile, SlideMove, MergeState>` | `UndoableGameSession<PieceId, FitPlacement, FitState>` |

### Bounds, and why each exists

Every type parameter was checked for a reason it should **not** be bounded; it is left unbounded only when such a reason holds.

| Parameter | Bound | Why |
|---|---|---|
| `TCell` (board, iterators, builders, `Piece`, and through them the engine and rules) | `extends IClonable<TCell>` | The board clones itself for undo, previews and iterators, so its cells must be clonable. `clone()` always returns a new object (`MergeTile` builds a new tile), except for `Color`: a Dart enum has exactly one instance per value. |
| `TMove` | `extends Object` | Nothing is called on a move (the rules interpret it), but a nullable move type would let `null` be played. |
| `TPiece` | `extends Object` | No generic code inspects a piece; a `null` piece would be ambiguous with an exhausted source. |
| `TState` (engine, sessions, rules, match states, commands, factory) | `extends IGameState<TCell, TState>` | The engine clones states for its copies and snapshots, and the generic turn reads and writes their score (`TurnTemplate`, `ResolvingState`); the second `TState` makes `clone()` return the concrete type without a cast. |
| `TSession` (factory) | `extends IGameSession<TCell, TMove, TState>` | The session must run a match of this game: the bound ties its moves and its state to the factory's own `TMove` and `TState`, so a factory can't hand out a session of another game. It also lets generic code (the tests today, `StartGameUseCase` later) start, play and read any variant's session through `IGameSession`, while the concrete type, with `IUndoable` or without it, still reaches its caller. |
| `TState` in `StateMemento` | `extends IClonable<TState>` | It only calls `clone()`. |
| `TPiece` in `FixedPieceSource` | `extends IClonable<TPiece>` | Each piece is dealt as a copy, so a piece the game changes never changes the list, and a replay after undo deals the original again. |
| `TState` in `IScoringPolicy`, `TurnResult` | none | Neither calls anything on the state. |
| `T` in `IClonable`, `IMergeable`, `IRotatable`, `IBoardIterator` | none | These interfaces are the bounds; bounding them again would be circular. |

The coordinate is not a type parameter. `Board<TCell>` holds [`ICoord`](packages/domain/lib/geometry/i_coord.dart), an interface, so a grid shape does not add another type parameter to the engine, the rules and every variant. [The grid abstraction](#the-grid-abstraction) gives the cost of that choice.

### The generic types

| Type | What it is |
|---|---|
| [`Board<TCell>`](packages/domain/lib/board/board.dart) | The board: cells addressed by [`ICoord`](packages/domain/lib/geometry/i_coord.dart) on any [`IShape`](packages/domain/lib/geometry/i_shape.dart) outline, with axis walks and rings. One class for every variant and every grid shape; see [The grid abstraction](#the-grid-abstraction) |
| [`IGameRules<TCell, TMove, TState>`](packages/domain/lib/engine/i_game_rules.dart) | The rules of a variant: validate a move, take a turn, evaluate the match |
| [`TurnTemplate<TCell, TMove, TState>`](packages/domain/lib/engine/turn_template.dart) | An `IGameRules` that fixes the order of a turn; each variant fills in the steps |
| [`IGameState<TCell, TState>`](packages/domain/lib/engine/i_game_state.dart) | What every state has: a board and a score, and a typed `clone()` |
| [`GameEngine<TCell, TMove, TState>`](packages/domain/lib/engine/game_engine.dart) | The board of one match of any variant, created from its rules and its start state: it keeps the state, saves and restores snapshots, and commits each accepted turn. It answers no request and never sees the factory; see [Who owns what in a match](#who-owns-what-in-a-match) |
| [`IGameEngine<TCell, TMove, TState>`](packages/domain/lib/engine/i_game_engine.dart) | The engine as the sessions and the move commands see it: `state`, `copyState()`, `rules`, `capture()`, `restore()` and `commit()`. The outer layers never hold it |
| [`IGameSession<TCell, TMove, TState>`](packages/domain/lib/engine/i_game_session.dart) | One match as the outer layers see it: the requests `start` and `play`, plus `pause` and `resume` from [`IPausable`](packages/domain/lib/capabilities/i_pausable.dart), then read `phase`, `copyState()`, the moves and the time, and listen to events |
| [`GameSession<TCell, TMove, TState>`](packages/domain/lib/engine/game_session.dart), [`UndoableGameSession<TCell, TMove, TState>`](packages/domain/lib/engine/undoable_game_session.dart) | The two sessions. Each owns its match's phase, listeners, clock and move counter, and plays turns on an engine. `UndoableGameSession` also holds an `ICommandHistory` and implements [`IUndoable`](packages/domain/lib/capabilities/i_undoable.dart) (`undo`, `redo`, `canUndo`, `canRedo`) |
| [`IPieceSource<TPiece>`](packages/domain/lib/shared/i_piece_source.dart) | Decides which piece comes next: weighted random or a fixed list |
| [`IScoringPolicy<TState>`](packages/domain/lib/shared/i_scoring_policy.dart) | Decides how many points a turn earns |
| [`IProgressModel`](packages/domain/lib/shared/i_progress_model.dart) | Decides whether a finished play beats the best kept for its stage: the game's ranking rule |
| [`IGameVariantFactory<TCell, TMove, TPiece, TState, TSession>`](packages/domain/lib/shared/i_game_variant_factory.dart) | Makes everything one variant is made of, its session included |

### How each variant instantiates the engine

| | Hexa Lines | Hexa Merge | Hexa Fit | Hexa Sort |
|---|---|---|---|---|
| `TCell` | `Color` | `MergeTile` | `PieceId` | not built |
| `TMove` | `PlacePiece` | `SlideMove` | `FitPlacement` | not built |
| `TPiece` | `Piece<Color>` | `MergeTile` | `Piece<PieceId>` | not built |
| `TState` | [`LinesState`](packages/domain/lib/variants/lines/lines_state.dart) | [`MergeState`](packages/domain/lib/variants/merge/merge_state.dart) | [`FitState`](packages/domain/lib/variants/fit/fit_state.dart) | not built |
| Rules | [`LinesRules`](packages/domain/lib/variants/lines/lines_rules.dart) (a `TurnTemplate`) | [`MergeRules`](packages/domain/lib/variants/merge/merge_rules.dart) (a `TurnTemplate`) | [`FitRules`](packages/domain/lib/variants/fit/fit_rules.dart) (a `TurnTemplate`) | not built |
| Scoring | `LinesScoring`, wrapped in `BonusMultiplierScoring` | `MergeScoring` | `FitScoring` (stars), wrapped in `TimedScoring` | not built |
| Piece source | `LinesPieceSource` (weighted) | `MergeTileSource` (weighted) | `FixedPieceSource` (the level's list) | not built |
| Grid | `HexGeometry` | `HexGeometry` | `HexGeometry` | not built |
| Board builder | `RadialBoardBuilder`, radius 4 | `RadialBoardBuilder`, radius 2 | `FixedBoardBuilder`, the level's figure | not built |
| Progress model | `HighScoreProgress` | `HighScoreProgress` | `LevelStarsProgress` | not built |
| Session (`TSession`) | `GameSession`: no history and no undo | `UndoableGameSession` with `CommandHistory.limited(1)` | `UndoableGameSession` with `CommandHistory()`, unlimited | not built |
| Factory | [`LinesFactory`](packages/domain/lib/variants/lines/lines_factory.dart) | [`MergeFactory`](packages/domain/lib/variants/merge/merge_factory.dart) | [`FitFactory`](packages/domain/lib/variants/fit/fit_factory.dart) | not built |

All three variants run on the same `GameEngine`, inside one of the two sessions; they differ only through what their factory produces.

### The grid abstraction

The three games are played on hexagons, but the board, the shapes, the iterators, the pieces and the moves do not know it. They hold four interfaces from [`geometry/`](packages/domain/lib/geometry), and only the hexagonal classes know what the numbers mean:

| Interface | What it is | Hexagonal implementation |
|---|---|---|
| [`ICoord`](packages/domain/lib/geometry/i_coord.dart) | One cell address: it adds, subtracts, rotates and has an order | [`HexCoord`](packages/domain/lib/geometry/hex_coord.dart), axial `(q, r)` |
| [`IAxis`](packages/domain/lib/geometry/i_axis.dart) | A line direction: the step from one cell of a line to the next | [`HexAxis`](packages/domain/lib/geometry/hex_axis.dart), three values |
| [`IDirection`](packages/domain/lib/geometry/i_direction.dart) | One way to move: its step, its axis, and which end of the line it heads for | [`HexDirection`](packages/domain/lib/geometry/hex_direction.dart), six values |
| [`IGridGeometry`](packages/domain/lib/geometry/i_grid_geometry.dart) | What a kind of grid has: its directions, its axes, how a text layout becomes cells, and how a ring is walked | [`HexGeometry`](packages/domain/lib/geometry/hex_geometry.dart) |

```dart
abstract interface class IGridGeometry {
  List<IDirection> get directions;

  List<IAxis> get axes;

  ICoord cellAt(int column, int row);

  List<ICoord> ring(ICoord center, int distance);
}
```

[`i_grid_geometry.dart`](packages/domain/lib/geometry/i_grid_geometry.dart), without its comments. Each variant's factory chooses the geometry and hands it on: `LinesFactory` gives `const HexGeometry().axes` to `LinesRules`, `MergeFactory` gives `const HexGeometry().directions` to `MergeRules`, and all three pass `const HexGeometry()` to their board builder. A slide in Merge is a `SlideMove(IDirection)`, so a move can only name a direction of the grid (MRG-03).

A game on a square grid adds a coordinate, its axes, its directions and a geometry, and passes that geometry to the game's factory: `const MergeFactory(squareGeometry)` instead of `const MergeFactory(HexGeometry())`. Every factory receives its grid in its constructor and builds the board (`RadialBoardBuilder` walks the grid's rings around its `origin`, so it builds a square on a square grid), the pieces (`LinesPieceSource` builds its shapes from the grid's origin and directions) and the rules' axes or directions from it. `Board`, `IShape`, the iterators, `Piece`, the builders, the rules and the engine do not change; a test plays a whole Merge match through `MergeFactory` on a test square grid.

This is not listed as a GoF pattern. It is close to Bridge, because the board works through a geometry it is given, but the board has no family of its own that varies apart from the grid, so the team calls it what it is: the board depends on an abstraction of the grid (DIP), and the factory picks the implementation.

The trade-off: "both coordinates belong to the same grid" is checked when the program runs, not when it compiles. `HexCoord.from` is the one place that reads another coordinate's numbers, and it throws an `ArgumentError` when their count is not two. A match has one grid, chosen once by its factory, so a coordinate of another grid has no way in. The alternative, a coordinate type parameter, was rejected: it would add a parameter to the board, the engine, the rules, the states and every variant to prevent a mix that cannot happen. No second grid is built in `lib/`, and no variant is played on one. The tests do run `Board`, its iterators and the rules of the three games on a small square grid written for them ([`fake_square_grid.dart`](packages/domain/test/geometry/fake_square_grid.dart)), so the path is tested with a test grid, not with a real variant. The run-time check has a known gap: it counts components, and a square coordinate also has two, so `HexCoord.from` would accept one without an error. That cannot happen while `lib/` has one grid, so the gap is closed when the second grid is added: its coordinate and `HexCoord` each report which grid they belong to, and `from` compares that instead of the count (see [docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md#small-rule-changes)).

### Adding a variant

[docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md) walks through adding a fifth variant, which files are created and which are never touched, and where a small rule change goes.

![The generic engine at the center, the variants around it and the extension points highlighted](docs/diagrams/extensibility-diagram.png)

Editable source: [docs/diagrams/extensibility-diagram.mmd](docs/diagrams/extensibility-diagram.mmd). Dashed boxes are variants that are not built, and the presentation's extension points (one view-model mapper per variant, one board layout per grid) are drawn beside the engine's. Inside the engine, `GameEngine` owns the board and the two sessions own the match; the session a variant binds as `TSession` and the `ICommandHistory` of `UndoableGameSession` are among the highlighted extension points.


## Design Patterns

The table lists every pattern the code plays, taken from the pattern-role lines in the doc comments of `packages/domain` and `packages/adapters`. Patterns that are not built yet are listed after it, as pending. Strategy and Abstract Factory are the two the assignment requires.

| Pattern | Category | Where | Why here |
|---|---|---|---|
| Strategy | Behavioral | [`IGameRules`](packages/domain/lib/engine/i_game_rules.dart), [`IScoringPolicy`](packages/domain/lib/shared/i_scoring_policy.dart), [`IPieceSource`](packages/domain/lib/shared/i_piece_source.dart), [`IProgressModel`](packages/domain/lib/shared/i_progress_model.dart) | Lines, Merge and Fit score, deal pieces and save progress differently, and the engine never knows which one it holds. In the adapters, [`IViewModelMapper`](packages/adapters/lib/mappers/i_view_model_mapper.dart) is each game's view model and [`IBoardLayout`](packages/adapters/lib/presenters/i_board_layout.dart) each grid's drawing, so one presenter shows any game on any grid |
| Abstract Factory | Creational | [`IGameVariantFactory`](packages/domain/lib/shared/i_game_variant_factory.dart), [`LinesFactory`](packages/domain/lib/variants/lines/lines_factory.dart), [`MergeFactory`](packages/domain/lib/variants/merge/merge_factory.dart), [`FitFactory`](packages/domain/lib/variants/fit/fit_factory.dart), with [`ILevelFactorySource`](packages/domain/lib/shared/i_level_factory_source.dart) and [`FitLevelFactorySource`](packages/domain/lib/variants/fit/fit_level_factory_source.dart) for Fit's one factory per level | One factory per variant makes the whole family: board builder, piece source, scoring, rules, initial state, session and progress model |
| Builder | Creational | [`IBoardBuilder`](packages/domain/lib/board/i_board_builder.dart), [`RadialBoardBuilder`](packages/domain/lib/board/radial_board_builder.dart), [`FixedBoardBuilder`](packages/domain/lib/board/fixed_board_builder.dart) | A board can be a plain hexagon or a fixed layout; the factories ask for a builder and never know how the board was made |
| Prototype | Creational | [`IClonable`](packages/domain/lib/contracts/i_clonable.dart), [`Board`](packages/domain/lib/board/board.dart), [`IGameState`](packages/domain/lib/engine/i_game_state.dart) | Boards and states are mutable; undo, previews and iterators clone them instead of sharing them |
| Composite | Structural | [`IShape`](packages/domain/lib/geometry/i_shape.dart), [`ShapeCell`](packages/domain/lib/geometry/shape_cell.dart), [`ShapeComposite`](packages/domain/lib/geometry/shape_composite.dart) | A hexagon, a parallelogram or a piece is built from cells; the board does not know which |
| Decorator | Structural | [`ScoringPolicyDecorator`](packages/domain/lib/engine/decorators/scoring_policy_decorator.dart), [`BonusMultiplierScoring`](packages/domain/lib/engine/decorators/bonus_multiplier_scoring.dart), [`TimedScoring`](packages/domain/lib/engine/decorators/timed_scoring.dart); [`LoggedUseCase`](packages/application/lib/aspects/logged_use_case.dart) in the application layer | A bonus or a time penalty is added to any scoring policy without editing it; logging is added to any use case the same way (the AOP aspect) |
| Observer | Behavioral | [`IDomainEventPublisher`](packages/domain/lib/engine/events/i_domain_event_publisher.dart), [`IDomainEventListener`](packages/domain/lib/engine/events/i_domain_event_listener.dart), [`GameSession`](packages/domain/lib/engine/game_session.dart), [`UndoableGameSession`](packages/domain/lib/engine/undoable_game_session.dart) | Screens, sound or analytics will hear what happened without the rules knowing them. [`MatchPresenter`](packages/adapters/lib/presenters/match_presenter.dart) listens for the end of a match to save it, and screens implement [`IMatchView`](packages/adapters/lib/presenters/i_match_view.dart) to be shown each change |
| Command (with Memento) | Behavioral | [`ICommand`](packages/domain/lib/engine/commands/i_command.dart), [`MoveCommand`](packages/domain/lib/engine/commands/move_command.dart), [`CommandHistory`](packages/domain/lib/engine/commands/command_history.dart), [`StateMemento`](packages/domain/lib/engine/commands/state_memento.dart) | Each move is a command, so a history can undo and redo it; the memento keeps the state before the move |
| State | Behavioral | [`IMatchState`](packages/domain/lib/engine/states/i_match_state.dart) and its six states (`MenuState`, `PlayingState`, `ResolvingState`, `PausedState`, `GameOverState`, `VictoryState`) | Each phase decides what every action means in it and changes the match through `IMatchContext` (`transitionTo`, `reject`), so neither session has `if` chains on the phase to decide what an action does |
| Null Object | Behavioral | [`NoRandom`](packages/domain/lib/engine/no_random.dart) | Fit has no randomness, yet every game state is dealt from a generator: `FitFactory` gives its match the one whose every draw is 0, so Fit is started like any variant, with no null and no question of whether a game is random |
| Template Method | Behavioral | [`TurnTemplate`](packages/domain/lib/engine/turn_template.dart), [`LinesRules`](packages/domain/lib/variants/lines/lines_rules.dart), [`MergeRules`](packages/domain/lib/variants/merge/merge_rules.dart), [`FitRules`](packages/domain/lib/variants/fit/fit_rules.dart) | The order of a turn is fixed once; each variant supplies only its steps |
| Iterator | Behavioral | [`IBoardIterator`](packages/domain/lib/board/i_board_iterator.dart), [`AxisLineIterator`](packages/domain/lib/board/axis_line_iterator.dart), [`RingIterator`](packages/domain/lib/board/ring_iterator.dart), created by [`Board`](packages/domain/lib/board/board.dart) | Lines and Merge walk every line on an axis, and Sort will need rings, without seeing how the board stores its cells; the iterator is written by hand (`hasNext`/`next`) |
| Adapter | Structural | [`JsonFileProgressRepository`](packages/adapters/lib/repositories/json_file_progress_repository.dart), [`StopwatchClock`](packages/adapters/lib/clock/stopwatch_clock.dart) | The file system and Dart's `Stopwatch` are wrapped behind the ports `IProgressRepository` and `IClock`, so the use cases and the domain never name a library, and the storage can be swapped without touching them |
| Value Object (not in the assignment's list) | Domain modeling | [`HexCoord`](packages/domain/lib/geometry/hex_coord.dart) (behind [`ICoord`](packages/domain/lib/geometry/i_coord.dart)), [`GameId`](packages/domain/lib/shared/game_id.dart), [`LevelId`](packages/domain/lib/engine/level_id.dart), [`MergeTile`](packages/domain/lib/variants/merge/merge_tile.dart) | Immutable and compared by value, so they can be map keys and cannot be mixed up. `LevelId.none` is a Special Case: the level of a match outside any level, so a `GameResult` always has one and no reader handles a missing level |

### Pending or not applied

| Pattern | Status |
|---|---|
| Singleton, or single-scope DI (AudioManager, SessionManager) | Planned. It belongs in the composition root, [`main`](app/lib/main.dart), which builds one clock, one logger and one progress store for the whole app; no service needs more than that yet. |
| Adapter for analytics and the network | Planned, in `packages/adapters`. Storage and time are adapted already (see the table above). |
| Facade (audio, persistence or network) | Planned. It belongs in the application and adapters layers, which have no code for it yet. |
| Builder for Fit and Sort levels from files | Planned. `IBoardBuilder` is the abstraction a file-based builder would implement. Fit's levels are `FitLevel` objects, built today by hand in the tests; Sort is not built, and the level file format is an open question (Q-4 in [docs/requirements.md](docs/requirements.md)). |
| Flyweight (for `HexCoord`) | Analyzed and **not applied**: [`HexCoord`](packages/domain/lib/geometry/hex_coord.dart) is two integers, cheaper to create than to look up in a shared pool. |

### Strategy

The engine plays any variant through `IGameRules`, and the rules call an `IScoringPolicy` and an `IPieceSource` they were given. Each variant picks its own implementation, so a different scoring or a different way to deal pieces is a new class, not a change to the engine.

```dart
abstract interface class IScoringPolicy<TState> {
  int pointsFor(TState before, TState after);
}
```

What the turn did is in `after`: Lines' and Merge's rules record it in their state's `lastTurn` (a `LinesTurn` with the cells placed and the lines cleared, a `MergeTurn` with the merged tiles), so no policy tells events apart by type.

[`i_scoring_policy.dart`](packages/domain/lib/shared/i_scoring_policy.dart) has three implementations, [`LinesScoring`](packages/domain/lib/variants/lines/lines_scoring.dart), [`MergeScoring`](packages/domain/lib/variants/merge/merge_scoring.dart) and [`FitScoring`](packages/domain/lib/variants/fit/fit_scoring.dart). The factories choose them:

```dart
  @override
  IScoringPolicy<LinesState> createScoringPolicy(
    IMoveCounted moves,
    ITimed time,
  ) => BonusMultiplierScoring<LinesState>(
    const LinesScoring(),
    factor: LinesScoring.streakFactor,
    when: LinesScoring.streakApplies,
  );
```

[`lines_factory.dart`](packages/domain/lib/variants/lines/lines_factory.dart)

**Progress is the best play of each stage, and the progress model is only the ranking.** [`Progress`](packages/domain/lib/shared/progress.dart) keeps the best `GameResult` of each stage: each Fit level, or `LevelId.none` for Lines and Merge, whose one best is the high score. Every game fills that same shape fully, and the games differ only in what "better" means, which is the Strategy each factory makes:

```dart
@override
bool beats(GameResult candidate, GameResult best) =>
    candidate.score > best.score ||
    (candidate.score == best.score && candidate.elapsed < best.elapsed);
```

[`level_stars_progress.dart`](packages/domain/lib/shared/level_stars_progress.dart): more stars, or the same stars in less time (FIT-14). [`HighScoreProgress`](packages/domain/lib/shared/high_score_progress.dart) compares the score alone (LIN-12, MRG-12). `Progress.record(result, model)` keeps the result when the model says it beats the stage's best, so storing is written once. Two other shapes were rejected: one `Progress` with a field per kind of game (a high score Fit never uses and per-level stars Lines never uses: a looser type and an edit for every new kind), and a progress type per game (a sixth type parameter on `IGameVariantFactory` and generics through the repository and the progress use cases). It is the same shape as the backend's progress, the best mark per stage.

### Abstract Factory

A variant is a family of objects that must fit together. One factory makes all of them, so the rest of the code asks the factory and never names a concrete class. The factory is created once, in `main` (planned).

```dart
abstract interface class IGameVariantFactory<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
> {
  // ...
  TSession createSession(
    IGameEngine<TCell, TMove, TState> engine,
    IMatchState<TCell, TMove, TState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  });
```

[`i_game_variant_factory.dart`](packages/domain/lib/shared/i_game_variant_factory.dart), trimmed. The other products are `createBoardBuilder()`, `createPieceSource()`, `createScoringPolicy(moves, time)`, `createRules(scoring, moves, time)`, `createInitialState(board, pieces, seed)` and `createProgressModel()`. [`LinesFactory`](packages/domain/lib/variants/lines/lines_factory.dart), [`MergeFactory`](packages/domain/lib/variants/merge/merge_factory.dart) and [`FitFactory`](packages/domain/lib/variants/fit/fit_factory.dart) implement it.

The session is a product of the family, and `TSession` is its type. Each factory binds its own session class, so the session's real type reaches whoever starts the match: a Lines match is a `GameSession`, with no undo request at all, and a Fit or Merge match is an `UndoableGameSession`, which implements `IUndoable`. The factory also chooses the history's depth:

```dart
  @override
  UndoableGameSession<MergeTile, SlideMove, MergeState> createSession(
    IGameEngine<MergeTile, SlideMove, MergeState> engine,
    IMatchState<MergeTile, SlideMove, MergeState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  }) => UndoableGameSession<MergeTile, SlideMove, MergeState>(
    engine,
    initial,
    moveCounter: moveCounter,
    timer: timer,
    history: CommandHistory.limited(1),
  );
```

[`merge_factory.dart`](packages/domain/lib/variants/merge/merge_factory.dart). Fit passes `CommandHistory()`, and Lines builds a `GameSession`, which takes no history. The caller passes the starting state (normally `MenuState`), so no factory names a concrete match state.

The engine never sees the factory. A match is assembled outside it, in this order: a new move counter and a new timer (from an `IClock`) for the match; then `createScoringPolicy(counter, timer)` and `createRules(scoring, counter, timer)`; then the board from `createBoardBuilder().build()` and the pieces from `createPieceSource()`, which `createInitialState(board, pieces, seed)` combines the game's own way with the generator it makes from the seed (which the state keeps). The client combines the products, as the pattern intends, so every product of the family has a caller; then `GameEngine(rules, initialState)`; then `createSession(engine, MenuState(), ...)` with the same counter and timer. The application layer's generic [`StartGameUseCase`](packages/application/lib/use_cases/start_game_use_case.dart) does it once for every variant, then starts the match; the domain's own tests do the same with the helpers `initialStateOf` and `sessionFor` in [`match_support.dart`](packages/domain/test/support/match_support.dart). No factory keeps state. [Who owns what in a match](#who-owns-what-in-a-match) explains why the engine and the session are two objects.

The rejected alternative was the engine building itself: receiving the factory and asking it for its own rules and state. It mixed creating a match with running one, and it tied the engine to `IGameVariantFactory`. The engine now takes its rules and its start state through its constructor, and `grep -rn IGameVariantFactory packages/domain/lib/engine` finds nothing. Until 2026-11-23 the factory made a history (`createHistory()`) instead of a session, and Lines' was a Null Object; the [Interface Segregation](#interface-segregation-isp) section tells why that changed. The trade-off: every factory has a fifth type parameter.

**Level-based games get their factory from a source.** A Fit factory is built for one level (`FitFactory(level, geometry)`): the level's figure, pieces, star limits and id shape five of its seven products. The player picks the level long after `main` has run, and only `main` may choose a concrete factory, so `main` hands the start code an [`ILevelFactorySource`](packages/domain/lib/shared/i_level_factory_source.dart) instead: [`FitLevelFactorySource`](packages/domain/lib/variants/fit/fit_level_factory_source.dart) makes a new, immutable `FitFactory` for whichever level it is given. The generic [`StartLevelUseCase`](packages/application/lib/use_cases/start_level_use_case.dart) loads the level by its id, asks the source for its factory, and runs `StartGameUseCase` with it, so the assembly is written once.

```dart
@override
Future<TSession> execute(LevelId input) async {
  final level = await _catalog.level(input);
  final factory = _source.forLevel(level);
  return StartGameUseCase(
    factory,
    _clock,
  ).execute(const StartGameRequest(seed: _levelSeed));
}
```

[`start_level_use_case.dart`](packages/application/lib/use_cases/start_level_use_case.dart). Three alternatives were rejected. A level parameter on the factory's methods would make Lines and Merge take a level they do not have in five methods each, and change the shared interface. One factory whose level is changed at runtime would make the factory stateful, and the setter would need code that knows the game is Fit. One factory per level built at startup works, but loads every level at launch and has to be rebuilt when a level changes. The difference with the seed, which the factory does take as a parameter: a seed reaches one product, a level reaches five.

### Builder

A board is assembled step by step through an interface, so a plain hexagon and a fixed layout are two builders behind the same contract.

```dart
abstract interface class IBoardBuilder<TCell extends IClonable<TCell>> {
  IBoardBuilder<TCell> place(ICoord coord, TCell cell);
  // ...
  Board<TCell> build();
}
```

[`i_board_builder.dart`](packages/domain/lib/board/i_board_builder.dart), trimmed. Lines and Merge use `RadialBoardBuilder` with radius 4 and radius 2. `FixedBoardBuilder` builds exactly the cells it is given; it is the second implementation, and Fit uses it for its level figures (`FitFactory.createBoardBuilder` gives it the geometry and `level.figure`). The domain reads no text: the adapters read a level's file into cells.

### Prototype

States and boards are mutable, and undo needs copies that share nothing with the original.

```dart
abstract interface class IClonable<T> {
  T clone();
}
```

[`i_clonable.dart`](packages/domain/lib/contracts/i_clonable.dart). `Board`, `IGameState`, `Piece`, `SeededRandom` and `FixedPieceSource` implement it.

### Composite

Every figure is an `IShape`: a leaf is one cell, a composite is a list of shapes. Callers never ask which one they hold.

```dart
final class ShapeComposite implements IShape {
  ShapeComposite(List<IShape> children)
    : children = List.unmodifiable(children),
      cells = Set.unmodifiable({for (final c in children) ...c.cells});
```

[`shape_composite.dart`](packages/domain/lib/geometry/shape_composite.dart), first lines. [`ShapeCell`](packages/domain/lib/geometry/shape_cell.dart) is the leaf.

### Decorator

`ScoringPolicyDecorator` is itself an `IScoringPolicy` and holds another one, so decorators stack on any variant's policy:

```dart
abstract base class ScoringPolicyDecorator<TState>
    implements IScoringPolicy<TState> {
  ScoringPolicyDecorator(this.inner);

  final IScoringPolicy<TState> inner;

  @override
  int pointsFor(TState before, TState after) =>
      inner.pointsFor(before, after);
}
```

[`scoring_policy_decorator.dart`](packages/domain/lib/engine/decorators/scoring_policy_decorator.dart). Lines' streak bonus, [`BonusMultiplierScoring`](packages/domain/lib/engine/decorators/bonus_multiplier_scoring.dart), is one (see the Strategy snippet above); Fit's [`TimedScoring`](packages/domain/lib/engine/decorators/timed_scoring.dart) is the second: it reads the playing time through `ITimed` and lowers the winning turn's stars with `FitScoring.starsAfterTime`, which the factory passes to it. Each rule is written in its scoring class (the streak condition in `LinesScoring.streakApplies`, the time penalty and the one-star floor in `FitScoring`); a factory only wires them. It never refuses a move; the team decided time should affect a game's score, not whether a move is legal.

The assignment places these decorators on the rules (PAT-06). They wrap the scoring policy instead, as the teacher allowed on 2026-11-09: a decorator only returns points, so it never rebuilds a `TurnResult`, and the rules stay free of points logic. Decorators on the rules were rejected because each one had to unwrap and rebuild the turn's result to change its points. The trade-off: a scoring decorator can change only points, never whether a move is legal. A rule such as "no moves after the time runs out" would have to live in the rules themselves.

### Adapter

The adapters wrap a library behind a port the inner layers declare, so the domain and the use cases never name the library. `JsonFileProgressRepository` wraps the file system (`dart:io`) behind the application's `IProgressRepository`:

```dart
@override
Future<void> save(GameId gameId, Progress progress) async {
  await Directory(_folderPath).create(recursive: true);
  final file = _fileOf(gameId);
  final temporary = File('${file.path}.tmp');
  await temporary.writeAsString(_mapper.toJson(progress), flush: true);
  await temporary.rename(file.path);
}
```

[`json_file_progress_repository.dart`](packages/adapters/lib/repositories/json_file_progress_repository.dart). Each game's progress is one JSON file, in a format only [`ProgressJsonMapper`](packages/adapters/lib/mappers/progress_json_mapper.dart) knows. The new file replaces the old one only once it is fully written, so a crash while saving never leaves half a file. [`StopwatchClock`](packages/adapters/lib/clock/stopwatch_clock.dart) wraps Dart's `Stopwatch` behind the domain's `IClock` in the same way. The adapters are pure Dart: Flutter is the outermost layer, so an adapter that imported it would point outward (ARC-01). Swapping the JSON file for another storage means one new class and one changed line in `main` (ARC-05).

### Observer

Each session is the subject: [`GameSession`](packages/domain/lib/engine/game_session.dart) and [`UndoableGameSession`](packages/domain/lib/engine/undoable_game_session.dart) keep the listeners and announce to them. Anyone who implements `IDomainEventListener` hears every event of a match; the rules stay pure and only return their events, and the engine announces nothing. The outer layers hold the session as [`IGameSession`](packages/domain/lib/engine/i_game_session.dart), which extends [`IDomainEventPublisher`](packages/domain/lib/engine/events/i_domain_event_publisher.dart), so they make requests, `subscribe` and `unsubscribe` through the same interface.

```dart
abstract interface class IDomainEventListener {
  void onEvent(IDomainEvent event);
}
```

[`i_domain_event_listener.dart`](packages/domain/lib/engine/events/i_domain_event_listener.dart). The only listeners today are in tests; the UI, audio and analytics listeners are planned.

The session is the subject itself, with its own listener list, because events describe the match it owns ([Who owns what in a match](#who-owns-what-in-a-match)). A separate event bus (a change manager between the session and its listeners) was rejected: one match has one source of events, so a bus would be one more object to create, pass around and keep in sync, with nothing to route. The trade-off: the session also owns the listener list and guards it, so a request a listener makes during an announcement is refused, and a listener's error never reaches the caller of a request: the session catches it and goes on, so every listener still hears every event and the request returns what the match decided. Once the request's own events are announced, the session announces a [`ListenerFailed`](packages/domain/lib/engine/events/listener_failed.dart) for each error, with the event it was thrown on, so a listener in the outer layers (a logger) can report it; an error thrown while hearing a `ListenerFailed` is dropped, so a failing listener cannot start an endless chain. Until 2026-11-23 the session handed each error to an `IListenerErrorSink` port passed to every session; announcing it uses the channel the session already has, and removed the port, a parameter every factory only passed along, and the code for a sink that throws. Both sessions hold this code, written twice on purpose, and the same tests run against both.

### Command and Memento

```dart
abstract interface class ICommand<TResult> {
  TResult execute();
  void undo();
  void redo();
}
```

[`i_command.dart`](packages/domain/lib/engine/commands/i_command.dart). The session is the invoker: `ResolvingState.resolvePlay` calls `ctx.playTurn(move)`, and the session's `playTurn` creates a `MoveCommand`, executes it and reads the turn's result straight from `execute`. When the move was accepted, the session counts it, and `UndoableGameSession` also records the command in its history (`ICommandHistory.record`), all before any event is announced. The engine is the receiver: the command asks it for a snapshot, runs the rules on its state and commits the result. `MoveCommand` wraps a move and keeps two `StateMemento`s, snapshots of the state and the generator before and after the move. Undo restores the first and redo the second, so a redo never runs the rules again. A rejected move restores the first snapshot, so it draws nothing. Only `UndoableGameSession` keeps a history: Merge's has depth 1 and Fit's is unbounded. Lines' `GameSession` has none, so its commands are dropped once played ([Who owns what in a match](#who-owns-what-in-a-match)).

```dart
  @override
  TurnResult<TState> execute() {
    final before = _engine.capture();
    _before = before;
    // ...
    _engine.commit(result);
    _after = _engine.capture();
    return result;
  }
```

[`move_command.dart`](packages/domain/lib/engine/commands/move_command.dart), trimmed. The command is the Memento's caretaker and the engine its originator: [`StateMemento`](packages/domain/lib/engine/commands/state_memento.dart) is a part of `game_engine.dart`, so only the engine reads what a snapshot holds.

Three alternatives were rejected:

- **The history as the invoker.** An earlier version had `history.run(command)` execute the command and return only whether it took effect, so the turn's result had to be parked in a nullable field and read back with `!`. With `playTurn` as the invoker, the result is the return value of `execute`, and nothing is ever "not yet set". Until 2026-11-23 `ResolvingState` created the command and recorded it itself; it moved into the session so a session without undo has no history to record in.
- **Plain mementos**, a history of snapshots with no command objects. The session would have to decide itself when to take a snapshot and which one a redo restores, so keeping the history would move into it. A command keeps both snapshots together with the move they belong to.
- **Reversing operations**, where each move knows how to undo itself. Every variant would need an inverse for each of its moves, including the tiles Merge spawns and the pieces Fit deals, and the generator would have to be wound back by hand.

The trade-off: every accepted move keeps two clones of the state and the generator, so an unbounded history (Fit) grows with the moves played. Undo and redo never touch the move counter or the timer, because the session owns those and they are not in the snapshot.

### Null Object

Every game state is dealt from the match's generator, and Hexa Fit, whose pieces come in the level's fixed order, never draws from it. [`NoRandom`](packages/domain/lib/engine/no_random.dart) is the generator of a game with no randomness: every draw is 0.

```dart
final class NoRandom implements IRandomSource {
  const NoRandom();

  @override
  int get seed => 0;

  @override
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max', 'must be positive');
    return 0;
  }

  @override
  NoRandom clone() => this;
}
```

[`no_random.dart`](packages/domain/lib/engine/no_random.dart), without its comments. It keeps the contract every source keeps (a positive `max`, a `seed`, a `clone`), so every game state holds a generator, and nobody asks whether a game is random. It has no position to keep, so a copy is the same object. [`FitFactory.createInitialState`](packages/domain/lib/variants/fit/fit_factory.dart) gives it to every Fit match and ignores the seed it is given.

Until 2026-11-23 the project had a second Null Object, `NoHistory`: Lines' factory made a history that never recorded a move, so every match could answer undo. It was deleted when the match moved into two sessions and Lines' `GameSession` stopped having a history at all ([Who owns what in a match](#who-owns-what-in-a-match)). The cost it carried, an undo request in Lines that could never succeed, went with it.

### State

The match lifecycle is a set of states, and each session is their context ([Who owns what in a match](#who-owns-what-in-a-match)). A session has one method per request it accepts (`start`, `pause`, `resume` and `play(move)` in both, plus `undo` and `redo` in `UndoableGameSession`), and each one calls the method of the same name of the current [`IMatchState`](packages/domain/lib/engine/states/i_match_state.dart), together with the session itself as its [`IMatchContext`](packages/domain/lib/engine/i_match_context.dart). `undo` and `redo` also hand the state the session's `ICommandHistory`, so only `UndoableGameSession` can call them. This is the classic GoF State: an `IMatchState` has `phase`, `clockRuns` and one method per request, and each method changes the context directly. `ctx.transitionTo(next, events: ...)` announces the events, makes another state current and announces `MatchStateChanged` last. `ctx.reject(reason)` announces `MoveRejected` and returns a rejected result. States are const and have no fields.

Every state answers every request: it does the work of the ones its phase accepts and refuses the rest, so no state asks which request it was given. `PlayingState` hands a move, an undo or a redo to [`ResolvingState`](packages/domain/lib/engine/states/resolving_state.dart), the one place where the board changes:

```dart
@override
ActionResult play(IMatchContext<TCell, TMove, TState> ctx, TMove move) {
  final check = ctx.rules.validate(ctx.state, move);
  return check.accepted
      ? ResolvingState<TCell, TMove, TState>().resolvePlay(ctx, move)
      : ctx.reject(check.reason);
}

@override
ActionResult undo(
  IMatchContext<TCell, TMove, TState> ctx,
  ICommandHistory history,
) => history.canUndo
    ? ResolvingState<TCell, TMove, TState>().resolveUndo(ctx, history)
    : ctx.reject('no move to undo');

@override
ActionResult start(IMatchContext<TCell, TMove, TState> ctx) =>
    ctx.reject('${phase.name}: start not allowed');
```

[`playing_state.dart`](packages/domain/lib/engine/states/playing_state.dart), three of its six requests. Playing filters every request: a move the rules' `validate` refuses is refused here, with the rules' reason, and never enters Resolving. `resolvePlay` enters Resolving and plays the move through `ctx.playTurn`, where the session runs it as a `MoveCommand`, so the rules take the turn exactly once (validate again, apply, resolve, score, replenish, evaluate). If the rules still refuse the move (a rule that checks more than `validate`, such as a time limit), the command has already restored the state; the match goes back to Playing and is refused with the rules' reason. Otherwise the turn's outcome takes over: the rules answer an [`IOutcome`](packages/domain/lib/engine/i_outcome.dart) (`StillPlaying`, `Won` or `Lost`), and its `leave` moves the match to Playing, Victory or GameOver with the turn's events. `Won` and `Lost` add `MatchWon` or `MatchLost`, carrying the `GameResult` the rules build with `conclude`, which the outcome tells whether the match was won (the score, whether it was won, the playing time, and a Fit level's id; Fit's score is its stars, FIT-14), for the layers that save progress and scores. `resolveUndo` and `resolveRedo` walk the history they were handed and ask the rules to evaluate the restored state. While the match is in Resolving, every request is refused: the session refuses a listener's request itself while it announces events, so none actually reaches `ResolvingState`. If the rules throw, the match goes back to Playing and the error reaches the caller.

| State | start | play | undo | redo | pause | resume |
|---|---|---|---|---|---|---|
| Menu | → Playing | refused | refused | refused | refused | refused |
| Playing | refused | → Resolving (resolvePlay) | → Resolving if canUndo, else refused | → Resolving if canRedo, else refused | → Paused | refused |
| Paused | refused | refused | refused | refused | refused | → Playing |
| Resolving | refused | refused | refused | refused | refused | refused |
| Victory | refused | refused | refused | refused | refused | refused |
| GameOver | refused | refused | refused | refused | refused | refused |

The undo and redo columns are reached only through `UndoableGameSession`; Lines' `GameSession` has no undo or redo request to make.

A parametrised test in [`match_states_test.dart`](packages/domain/test/engine/match_states_test.dart) makes every request in every state and checks every cell. It fails when a `MatchPhase` has no state or no row, or when a request it lists has no column.

Decisions and the alternatives the team rejected:

- **Each session is the State context; the engine is not.** This was decided twice. A session that held the match's memory (the state, the phase, the history, the count and the time) was built and dropped on 2026-11-12: the engine and that session forwarded to each other (the engine passed twelve members on to it, and every request would have gone from the engine to the session and back to the engine), so it saved nothing, and the engine stayed the context. On 2026-11-23 the phases moved into two sessions, `GameSession` and `UndoableGameSession`, with a one-way dependency: a session holds an engine, and the engine knows no session. The reason was undo: only a match that owns its phases can own a history and still send every undo through them, so the owner of the phases had to come in two kinds for Lines' to lack undo ([Who owns what in a match](#who-owns-what-in-a-match)). The trade-off: the two sessions repeat the match code, and the same tests run against both.
- **States change the context directly**, through `transitionTo` and `reject` on `IMatchContext`. An earlier design had states return `Transition` values that the engine applied, with a hand-over loop that passed an action on to Resolving. It was a second mechanism for one job, and one move was spread across Playing, the engine's loop and Resolving. The trade-off: states and the session share the phase change, but only through the context's two methods, which outer layers never see.
- **One method per request, no `allows`.** A separate `allows` would list each state's accepted requests a second time, and the two lists could drift apart. `IUndoable.canUndo` and `canRedo`, which only `UndoableGameSession` implements, return the history's answer. The UI combines them with `phase`, which it already shows, to enable its buttons; only Playing accepts an undo or a redo.
- **Each state says whether the clock runs.** `IMatchState.clockRuns` is true for Playing and Resolving and false for Menu, Paused, Victory and GameOver. Before switching, `transitionTo` calls `next.clockRuns ? _timer.resume() : _timer.pause();`, so a session never decides by phase and a new state needs no session edit. `MatchTimer.resume()` starts a clock that has never run, and `resume()` and `pause()` do nothing when the clock is already running or already stopped, so a session needs no separate start and no special cases. An earlier version switched on the entered phase inside `transitionTo`; a new state would have meant editing the context, then the engine.
- **The phase is the [`MatchPhase`](packages/domain/lib/engine/states/match_phase.dart) enum**, not a string. Comparing text let a renamed state compile and still break the checks; the enum is checked by the compiler. The domain holds no display text for a phase.
- **Undo and redo go through `ResolvingState`**, like a move, so it stays the single place where the board changes and where the outcome takes the match to its next phase. A shared helper function and an `IHistoryNavigator` class were rejected: both would duplicate what `ResolvingState` already does.
- **Victory and GameOver are final.** Ending a game can't be undone (MRG-10); a new game, a retry or the next level creates a new engine and a new session, so there is no restart request.
- **Two kinds of refusal.** A request the phase doesn't accept gets a technical reason built from the phase's name and the request's name, such as `'gameOver: play not allowed'`. The domain holds no display text, and the presentation layer will map each `MatchPhase` to translated words. Tests compare phases, never this text. A move the rules reject keeps the rules' own reason ("nothing moves"), so a player learns why.
- **Closed requests, open variants.** A new game brings its own `TMove`, rules, scoring and factory, and never changes the engine or the sessions. The requests are closed, like `MatchPhase`: a new request is a new method on `IMatchState` and on the session's interface (`IGameSession`, or `IUndoable` for a request only matches with undo accept), and every state that does not answer it fails to compile. Until 2026-11-12 each request was a class implementing an open `IMatchAction`, and each state switched on the request's class with a default refusal. That was a type check in the engine (AGENTS.md rule 7), a request forgotten by a state was refused in silence, and a request without a move had to be typed `IMatchAction<Never>`. The trade-offs:
  - Thirty of the thirty-six state methods only refuse. They are written out in each state rather than inherited from a base class, because a default refusal in a base class would bring the silent refusal back.
  - A new request for every match edits ten files: `IMatchState`, the six states, `IGameSession`, `GameSession` and `UndoableGameSession`. A request only for matches with undo edits `IUndoable` and `UndoableGameSession` instead of the last three. The compiler lists every one of them.
  - The outer layers call one method per request instead of passing request objects, so a request can no longer be stored, queued or logged as a value. The application layer's use cases (`ApplyMove`, `UndoMove`) are the request objects of the outer layers, and the AOP decorators wrap those.
- **Outcomes are objects, not a closed enum.** Until 2026-11-23 the rules answered an `Outcome` enum and `ResolvingState` switched over it to pick the next phase; a draw or a cleared level edited the enum and the switch. Now each outcome implements `IOutcome` and its `leave` names the next phase (Replace Conditional with Polymorphism), so `ResolvingState` has no switch and a new way to end a match is a new class. The outcome also tells `conclude` whether the match was won, so the rules never judge the end twice. The trade-offs: each outcome creates the state it leads to, as the states already create theirs, and no code can switch over outcomes any more.
- **Playing validates a move before Resolving takes it.** `PlayingState.play` asks the rules' `validate` first, so a refused move is announced as `MoveRejected` alone: it never enters Resolving, the command is never created and the state is never copied. Before, a refused move was heard as `MatchStateChanged(resolving)`, `MatchStateChanged(playing)`, `MoveRejected`, which a UI that locks input during Resolving would show as a flicker, and it cost two copies of the state. The trade-off: `takeTurn` validates again, so an accepted move is validated twice. It is kept because `takeTurn` is a public contract that must stay safe for any caller, and `validate` has no side effects; for Merge the second call is one trial slide on a copy of the board. Validating only in Playing and letting `takeTurn` trust its caller was rejected: any other caller of `takeTurn` could then apply an illegal move.
- **Event order.** A transition's own events are announced first, while the phase being left is still current, and `MatchStateChanged` for the next phase comes last. A move is heard as `MatchStateChanged(resolving)`, the turn's events, `PointsScored`, `MatchWon` or `MatchLost` when the match ends, and then `MatchStateChanged` for playing, victory or game over. A UI that locks input from `MatchStateChanged(MatchPhase.resolving)` to the next one therefore hears everything the turn did while input is locked. The order changed on 2026-11-13: before, the next phase was announced first, so a UI unlocked before it heard the turn. A move `validate` refuses is heard as `MoveRejected` alone, since the match stays in Playing.

### Template Method

The order of a turn is written once and variants cannot change it.

```dart
    final next = state.clone();
    final events = <IDomainEvent>[];
    apply(next, move, events);
    resolve(next, events);
    final points = _scoring.pointsFor(state, next);
    next.score += points;
    replenish(next, events);
    return TurnResult<TState>.accepted(
      state: next,
      events: events,
      points: points,
      outcome: evaluate(next),
    );
```

[`turn_template.dart`](packages/domain/lib/engine/turn_template.dart), inside `takeTurn`. `LinesRules`, `MergeRules` and `FitRules` fill in `validate`, `apply`, `replenish` and `evaluate`, and Lines also `resolve`. Every game deals what comes next in the same step, `replenish`, after the turn is scored and before it is evaluated: Lines a new tray, Fit a refilled slot, Merge a spawned tile. The match validates a move in Playing, and `takeTurn` validates it again so the rules are safe for any caller; `validate` has no side effects, so the second call costs only time. The points come only from the scoring policy the template receives, so no rules class holds points logic.

The decorators wrap the scoring policy (Lines' streak doubles the points), so the points the template gets are already final. The template adds them to the score once and only then evaluates the outcome, so the outcome always sees the final score, and returns both in the `TurnResult`. `ResolvingState` then adds `PointsScored(points, score)` to the turn's events, and the session announces them. One class writes the score, and decorators only change the points they return.

### Iterator

The board's iterators walk positions worked out from the outline when they are created, so walking and changing the board at once cannot break a walk; a caller reads what a position holds from the board. The iterator is the GoF one, written by hand: it uses no language iterator protocol.

```dart
abstract interface class IBoardIterator<T> {
  bool hasNext();

  T next();
}
```

[`i_board_iterator.dart`](packages/domain/lib/board/i_board_iterator.dart), without its comments. [`AxisLineIterator`](packages/domain/lib/board/axis_line_iterator.dart) walks every line along the given axes and [`RingIterator`](packages/domain/lib/board/ring_iterator.dart) the cells at a distance from a center. `Board.axisLines` and `Board.ring` return them typed as `IBoardIterator`, so callers depend on the interface, not on the concrete class. `next()` past the end throws a `StateError`. `LinesRules` walks every line to find the complete ones:

```dart
    final lines = state.board.axisLines(_axes);
    while (lines.hasNext()) {
      final line = lines.next();
      if (line.every((at) => !state.board.isEmpty(at))) {
        lineCount++;
        cleared.addAll(line);
      }
    }
```

[`lines_rules.dart`](packages/domain/lib/variants/lines/lines_rules.dart). `MergeRules` walks the lines of one axis the same way; `ring` is planned for Sort.

The team rejected Dart's own protocols as language shortcuts (hard rule 7 in [AGENTS.md](AGENTS.md)): `dart:core`'s `Iterator` and `Iterable` with `for-in`, `sync*` generators, and `Stream`. Each hides the pattern behind the language, so the iterator would no longer be a class the team wrote and can explain. The trade-off: callers write a `while` loop instead of `for-in`, and the board's walks get none of `Iterable`'s methods (`map`, `where`, `length`).

## SOLID Principles

Each example is real code from `packages/domain`. Where a principle will also apply to a layer that is not built, the text says so.

### Single Responsibility (SRP)

Each class has one reason to change. In Hexa Lines, [`LinesScoring`](packages/domain/lib/variants/lines/lines_scoring.dart) only computes points, [`LinesRules`](packages/domain/lib/variants/lines/lines_rules.dart) only plays a turn, [`LinesPieceSource`](packages/domain/lib/variants/lines/lines_piece_source.dart) only decides which piece comes next, and [`LinesFactory`](packages/domain/lib/variants/lines/lines_factory.dart) only makes them. `GameEngine` owns the board and a session runs the match ([Who owns what in a match](#who-owns-what-in-a-match)); neither assembles one: turning a factory into the match's parts is the composition root's job, so a change in how a variant is put together never touches them. The geometry and the board ([`Board`](packages/domain/lib/board/board.dart)) know nothing about any game, and they are split the same way: a coordinate ([`HexCoord`](packages/domain/lib/geometry/hex_coord.dart)) does the arithmetic, the geometry ([`HexGeometry`](packages/domain/lib/geometry/hex_geometry.dart)) lists what a grid has, the board holds what is on each cell, and the iterators give positions. Changing the scoring touches one file, and the rules do not change.

```dart
final class LinesScoring implements IScoringPolicy<LinesState> {
  /// Creates the policy with its point values.
  const LinesScoring({this.pointsPerCell = 1, this.pointsPerLine = 10})
```

### Open/Closed (OCP)

A new variant is new classes; `GameEngine`, the two sessions and `Board` do not change. The engine depends only on `IGameRules`, and the order of a turn is fixed in `TurnTemplate`, so a variant extends the turn by filling in steps. A variant on another grid shape adds a geometry next to `HexGeometry`; the board, the shapes and the iterators hold `ICoord` and do not change (see [The grid abstraction](#the-grid-abstraction)). Merge was added next to Lines without editing the engine. Adding Fit did edit it at the time (the state interface, the engine and the history); the guide keeps that record, and the refactor of 2026-11-09 removed the cause: the match states now receive one `IMatchContext` instead of each service as a separate parameter. [docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md) lists what a new variant adds and checks that it changes no engine file.

```dart
final class GameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IGameEngine<TCell, TMove, TState> {
  GameEngine(this._rules, TState initialState) : _state = initialState.clone();
```

[`game_engine.dart`](packages/domain/lib/engine/game_engine.dart): the engine names no variant, and it receives its rules and its start state already made, so it never imports `IGameVariantFactory`. The sessions are generic in the same way: a variant chooses one of them through its factory and edits neither.

### Liskov Substitution (LSP)

Any `IGameRules` works in `GameEngine`, because every implementation keeps the contract (`takeTurn` never changes the state it receives and always returns a `TurnResult`). The engine has no conditional on the variant (no `is LinesState`, no `gameId` check), which a search of `engine/`, `board/` and `geometry/` confirms. In the same way, any `IScoringPolicy` works in `TurnTemplate`, so `BonusMultiplierScoring` can stand in for `LinesScoring`:

```dart
abstract base class ScoringPolicyDecorator<TState>
    implements IScoringPolicy<TState> {
  ScoringPolicyDecorator(this.inner);
```

[`scoring_policy_decorator.dart`](packages/domain/lib/engine/decorators/scoring_policy_decorator.dart)

Hexa Merge's rules are written for its own tile, `MergeTile`, as Lines' are for `Color` and Fit's for `PieceId`. They merge tiles only through what `MergeTile` promises as an [`IMergeable`](packages/domain/lib/contracts/i_mergeable.dart) (`canMergeWith`, `mergeWith`), and the win check reads the tile's number:

```dart
MergeRules(super.scoring, this._directions, {int target = 2048})
  : _target = target;
```

[`merge_rules.dart`](packages/domain/lib/variants/merge/merge_rules.dart). Until 2026-11-13 the rules, the state, the scoring, the turn record and the two events were generic over any tile bounded by `IMergeable`, with the win check and the tile's number passed in as functions. Only `MergeTile` ever used them, so the type parameter, the `TilePredicate` typedef and the two functions were removed; `MergeTile` still implements `IMergeable`, and the engine's own bounds are what GEN-06 justifies. Whether a slide moved anything is still decided without comparing tiles: the slide keeps one `changed` flag, set when a merge happens or a tile is written to a position other than the one it was read from. Positional records of index and tile, read through `$1` and `$2`, were rejected as a language shortcut (hard rule 7). The trade-off: another mergeable tile type would need its own rules, or the type parameter back.

### Interface Segregation (ISP)

Capabilities are small, separate interfaces, so a type implements only what it can do. [`IUndoable`](packages/domain/lib/capabilities/i_undoable.dart), [`IPausable`](packages/domain/lib/capabilities/i_pausable.dart), [`ITimed`](packages/domain/lib/capabilities/i_timed.dart), [`IRotatable`](packages/domain/lib/capabilities/i_rotatable.dart) and [`IMoveCounted`](packages/domain/lib/capabilities/i_move_counted.dart) are five different interfaces. Every session is `IPausable`, through `IGameSession`, so the pause and resume use cases ask for those two requests and nothing else of the match. A seed is not a capability: every random source reports one through [`IRandomSource`](packages/domain/lib/contracts/i_random_source.dart).

A session has a face per client. The outer layers hold [`IGameSession`](packages/domain/lib/engine/i_game_session.dart) (`start`, `pause`, `resume`, `play`, `phase`, `copyState()`, the moves, the time, and `subscribe`), and the match states hold [`IMatchContext`](packages/domain/lib/engine/i_match_context.dart). `IUndoable` (`undo`, `redo`, `canUndo`, `canRedo`) is a third face, and only the session of a game with undo has it:

```dart
final class UndoableGameSession<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IGameSession<TCell, TMove, TState>,
        IUndoable,
        IMatchContext<TCell, TMove, TState> {
```

[`undoable_game_session.dart`](packages/domain/lib/engine/undoable_game_session.dart). Lines' [`GameSession`](packages/domain/lib/engine/game_session.dart) implements only `IGameSession` and `IMatchContext`, so §3.2's example, "Lines doesn't implement `IUndoable`", holds by type: the outer layers cannot even ask a Lines match for an undo, and `should_offer_no_undo_when_a_lines_match_is_assembled` in [`lines_factory_test.dart`](packages/domain/test/variants/lines/lines_factory_test.dart) checks it (LIN-10). Undo is a request like a move: it goes through the match states, so it is refused while paused and always announced. The history that keeps the moves, [`ICommandHistory`](packages/domain/lib/engine/commands/i_command_history.dart), declares its own members and is not an `IUndoable`; it is the session's own.

`MatchTimer` implements `ITimed`, so code that only needs the elapsed time, such as `TimedScoring`, can depend on that one capability. In the same way, `FitScoring` reads only `IMoveCounted`, implemented by the match's `MoveCounter`. Each session holds them through [`IMatchTimer`](packages/domain/lib/engine/i_match_timer.dart) and [`IMoveCounter`](packages/domain/lib/engine/i_move_counter.dart), implemented by [`MatchTimer`](packages/domain/lib/engine/match_timer.dart) and [`MoveCounter`](packages/domain/lib/engine/move_counter.dart), and is the only caller of their controls (`pause`, `resume`, `increment`); everyone else reads them through `ITimed` and `IMoveCounted`, which those two interfaces extend.

Two alternatives were rejected:

- **One combined metrics interface** for the moves and the time. `FitScoring` needs only the moves and `TimedScoring` only the time, so each would depend on a member it never reads. The factory receives `IMoveCounted` and `ITimed` as two parameters instead.
- **A private context adapter** that each session would hand to its states, with the context members hidden behind Dart privacy. Each session implements its faces itself and protects them by interface: outer layers hold `IGameSession` (and `IUndoable`), and the states hold `IMatchContext`. The adapter would be one more class and one more object per match.

The trade-off accepted: the concrete `GameSession` and `UndoableGameSession` expose the `IMatchContext` members publicly (the live `state`, `rules`, `elapsed`, `playTurn`, `transitionTo` and `reject`). Outer layers are kept off them only because they hold a role: only `main`, the composition root, should hold a concrete session, and generic code sees `TSession` only through its bound, `IGameSession`.

§3.2's example was not always literal. Until 2026-11-23 every match was the one `GameEngine`, which answered undo, and Lines' factory gave it `NoHistory`, a Null Object history that never had a move to take back. Lines held an `IUndoable` that always refused, and the example held only by documentation. Making it literal was considered and rejected on 2026-11-13: it meant a second engine class (a subclass of `GameEngine`) for the undoable games and four changed engine interfaces, to remove a refusal the Null Object already gave. It was adopted on 2026-11-23 in another form: the match left the engine for two sessions that depend on it one way, so the engine stays one class, no inheritance is needed, and a game still differs only through its factory, which binds its session. [Who owns what in a match](#who-owns-what-in-a-match) gives the reasons.

### Dependency Inversion (DIP)

High-level code depends on abstractions. `LinesRules` receives an `IScoringPolicy` (passed on to `TurnTemplate`) and the grid's axes, and draws from the `IPieceSource` and the `IRandomSource` its state holds, never a concrete class; `GameEngine` receives an `IGameRules` and its start state; each session receives an `IGameEngine`, its first `IMatchState` and the match's move count and clock through [`IMoveCounter`](packages/domain/lib/engine/i_move_counter.dart) and [`IMatchTimer`](packages/domain/lib/engine/i_match_timer.dart), and `UndoableGameSession` also an `ICommandHistory`. Whoever assembles the match injects them (`MoveCounter` and `MatchTimer` in the game, fakes in tests); the same counter and timer go to the factory's scoring policy and rules, which the assembler keeps true; the generic `StartGameUseCase` (planned) is that composition root, the only place that turns a factory into the parts. Time and randomness arrive through `IClock` and `IRandomSource` (`MatchTimer` takes an `IClock`), so tests inject a fixed clock and a seeded generator.

```dart
  LinesRules(
    this._pieces,
    IScoringPolicy<LinesState> scoring,
    this._random,
    this._axes,
  ) : super(scoring);

  final List<IAxis> _axes;
```

[`lines_rules.dart`](packages/domain/lib/variants/lines/lines_rules.dart), trimmed. The axes are abstractions too: the rules clear lines along whatever `IAxis` list the factory hands them, and `Board` walks rings through the `IGridGeometry` it was built with. The use cases depend on abstractions in the same way: [`UndoMoveUseCase`](packages/application/lib/use_cases/undo_move_use_case.dart) and `RedoMoveUseCase` take only `IUndoable`, [`PauseGameUseCase`](packages/application/lib/use_cases/pause_game_use_case.dart) and `ResumeGameUseCase` take only `IPausable`, and `StartGameUseCase` takes the factory interface and an `IClock`. [`SaveProgressUseCase`](packages/application/lib/use_cases/save_progress_use_case.dart) takes the `IProgressRepository` port and the game's `IProgressModel`, never a storage class or a variant.

### Trade-offs accepted

The principles above hold in the examples shown. These are the places where the team accepted a cost against one of them, each explained in full where the decision is made.

| Principle | Trade-off | Why it was accepted | Explained in |
|---|---|---|---|
| OCP | The set of requests is closed: a new request (a timer tick, for example) is a new method on `IMatchState` and `IGameSession` (or `IUndoable`), answered by every state and written in the sessions that accept it | The compiler makes every state answer every request; the earlier open design needed a type check on the request and refused a forgotten one silently | [State](#state) |
| OCP | `MatchPhase` is a closed enum: a new phase edits it and adds a state. A new way for a match to end is open (a new `IOutcome`), but it needs a phase of its own | The compiler checks that every phase has a state | [`match_phase.dart`](packages/domain/lib/engine/states/match_phase.dart), [`i_outcome.dart`](packages/domain/lib/engine/i_outcome.dart) |
| OCP | One `GameResult` shape for every game: a result that needs a fact besides the score, the level and the time adds a field to it | A generic result would make `MatchWon`, `MatchLost`, `IProgressModel` and its two implementations generic too. Listeners receive every event as an `IDomainEvent`: one that serves every game would get the final state untyped and gain nothing, and one that reads it typed would need a type check or a generic event system. A game that must report another fact at the end can announce its own event, as Lines does with `LinesCleared` | [`game_result.dart`](packages/domain/lib/engine/game_result.dart) |
| SRP | Each session is the State context, the event subject and the command invoker, and keeps the clock and the move counter (and, in `UndoableGameSession`, the history) | Each is a part of the match the session owns; the engine, which owns the board, needs none of them | [Who owns what in a match](#who-owns-what-in-a-match), [State](#state) |
| ISP | The factory passes the move count and the playing time to every game's `createScoringPolicy` and `createRules`; only Fit's scoring reads them | The scoring policies and the rules are Strategies, and the Strategy pattern lists this among its consequences: some concrete strategies don't use all the information passed to them. It bends AGENTS.md rule 8 on purpose. In exchange, each factory is created once and keeps nothing of a match: the start code makes a new counter and timer per match and hands them to the policy and rules it builds. Rules with a move or time limit need no interface change | [`i_game_variant_factory.dart`](packages/domain/lib/shared/i_game_variant_factory.dart) |
| ISP | The concrete `GameSession` and `UndoableGameSession` expose the `IMatchContext` members publicly | A private context adapter would be one more class per match; outer layers hold `IGameSession` and `IUndoable`, and only `main` holds a concrete session | [Interface Segregation](#interface-segregation-isp) |
| Duplication (no SOLID principle) | `GameSession` and `UndoableGameSession` repeat the match code: the phases, announcing with its guard and error handling, the clock and the counter | The member chose it over a shared helper class or inheritance, so each session reads on its own and owns its phase; the same tests run against both sessions to keep the two copies in step | [Who owns what in a match](#who-owns-what-in-a-match) |
| Type safety (no SOLID principle) | Coordinates of two grids are told apart at run time, by their number of components | A match has one grid; a coordinate type parameter would spread through most of the domain | [The grid abstraction](#the-grid-abstraction) |

## AOP

An aspect, in this project, is a cross-cutting concern such as logging, timing or retries that wraps a use case without being written inside it. One aspect exists: logging, as [`LoggedUseCase`](packages/application/lib/aspects/logged_use_case.dart). The app's `main`, which will apply it, does not exist yet, so today only its tests wrap use cases with it. [docs/requirements.md](docs/requirements.md) tracks it as AOP-01.

### The strategy

- **No AOP library.** Aspects are decorators over the generic use case. Every use case implements `IUseCase<TInput, TOutput>`, and `LoggedUseCase<TInput, TOutput>` implements it too, so it can wrap any of them and the caller cannot tell the difference.
- **Built in `main`.** The composition root, [`app/lib/main.dart`](app/lib/main.dart), wraps each use case with its aspects when it assembles the app. Business code contains no logger call: the aspect writes through the [`ILogger`](packages/application/lib/ports/i_logger.dart) port, which [`ConsoleLogger`](packages/adapters/lib/logging/console_logger.dart) implements.
- **One aspect, every variant.** The use cases are generic, never one per variant, so one decorator covers Lines, Merge, Fit and Sort. That is the placement the assignment recommends. The tests wrap `ApplyMoveUseCase`, §3.5's own example, and play a real Fit move through it.
- **Why it is SOLID.** The use case stays closed to modification (OCP) and the aspect has one job (SRP). Both depend on the `IUseCase` abstraction (DIP).

```dart
@override
Future<TOutput> execute(TInput input) async {
  _logger.log('$_name started');
  try {
    final output = await _inner.execute(input);
    _logger.log('$_name finished');
    return output;
  } catch (error) {
    _logger.log('$_name failed: $error');
    rethrow;
  }
}
```

[`logged_use_case.dart`](packages/application/lib/aspects/logged_use_case.dart), the method. It logs only the name `main` gives it, never the input or the output, since a generic aspect knows nothing about what they hold. A failure is logged and passed on unchanged.

### What exists today

The domain already uses the same technique, for scoring policies instead of use cases: [`ScoringPolicyDecorator`](packages/domain/lib/engine/decorators/scoring_policy_decorator.dart) wraps any `IScoringPolicy` (see the Decorator pattern above). `BonusMultiplierScoring` and `TimedScoring` add behavior without editing the policies they wrap. These are domain decorators, not the AOP aspect the assignment asks for, which wraps use cases.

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

Run `dart pub get` the same way in `packages/application` and `packages/adapters`.

To run the app (built with Flutter 3.47.9), from `app/`:

```bash
flutter pub get
flutter run -d windows   # or an Android device or emulator
```

On Windows, Flutter's plugins (such as `path_provider`) need Developer Mode turned on (`start ms-settings:developers`) before `flutter pub get` and the Windows build succeed.

To run it on an Android phone, install [Android Studio](https://developer.android.com/studio) (it brings the Android SDK; the first build also downloads the NDK), turn on USB debugging on the phone (Settings → About phone → tap Build number 7 times, then Developer options → USB debugging), connect it by USB and run `flutter run --release`. A Windows build also needs Visual Studio (not VS Code) with the "Desktop development with C++" workload.

## Running Tests

Inside each package folder, for example `packages/domain`:

```bash
dart analyze
dart test
```

The [CI workflow](.github/workflows/ci.yml) runs `dart format --output=none --set-exit-if-changed .`, `dart analyze --fatal-infos` and `dart test` on every pull request and every push to `main`, for each package under `packages/`, on Dart 3.11.0 (the minimum the packages support) and on the latest stable SDK.

The Flutter app's widget tests run from `app/` with `flutter test`. CI runs them too, in its own job (Flutter 3.47.9): format, `flutter analyze` and `flutter test`.

TODO: a single command for the whole repository if the team adds one.

## Documentation

| Document | What it holds |
|---|---|
| [docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md) | How to add a fifth variant or change a rule without touching the engine |
| [docs/requirements.md](docs/requirements.md) | Every requirement of the assignment and its status |
| [docs/specs/](docs/specs/) | One rule spec per game (`lines.md`, `merge.md`, `fit.md`), with the rule IDs the tests cite |
| [docs/diagrams/](docs/diagrams/) | The Mermaid source of every diagram (`.mmd`) with its PNG beside it, among them the three §4 asks for: [class-diagram.mmd](docs/diagrams/class-diagram.mmd), [layers-diagram.mmd](docs/diagrams/layers-diagram.mmd) and [extensibility-diagram.mmd](docs/diagrams/extensibility-diagram.mmd) |
| [AGENTS.md](AGENTS.md) | The rules every coding agent follows in this repository |
| [AI_USAGE.md](AI_USAGE.md) | How the team used AI tools, entry by entry, and the critical evaluation |

## AI Usage Documentation

The team uses Claude Code (models `claude-opus-5-5` and `claude-fable-5-2`) and Claude projects on claude.ai for design consultation and for writing code, tests and documentation. César Sánchez also uses Engram for memory between sessions and gentle-ai to configure that workflow; the other members work without them. Every result is reviewed by the member who ran the session. The domain package's code and tests were all written with Claude's assistance; [AI_USAGE.md](AI_USAGE.md) measures that share from git and logs every use. Outside the app, the two Dart helper scripts of the project's Claude Code skills were written by Claude. The full log, prompts and critical evaluation are in [AI_USAGE.md](AI_USAGE.md).

## Contributing

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), written in English. For example:

- `feat(engine): add generic Board with axial coordinates`
- `test(engine): add unit tests for GameEngine with fake cell type`
- `docs(readme): add extensibility guide`

On every pull request, CI checks each commit message with [commitlint](https://commitlint.js.org) (`commitlint.config.mjs`). To check a message locally, run `npm ci` once, then:

```bash
echo "feat(engine): add generic Board" | npx commitlint
```

Every change reaches `main` through a pull request; nobody pushes to `main` directly. Branch names start with the change's type: `feat/…`, `fix/…`, `docs/…`, `refactor/…`, `chore/…`, `ci/…`.

TODO: the list of allowed scopes, who reviews pull requests, which CI checks must pass before merging, and whether to add a local commit-msg hook.

## Team

UCAB · Desarrollo de Software · NRC 15671 · 2026

- César Reyes — [@cereandel](https://github.com/cereandel)
- César Sánchez — [@aerolinko](https://github.com/aerolinko)
- [@g-mendez](https://github.com/g-mendez)

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
