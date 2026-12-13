# HexaBlock Suite

[![CI](https://github.com/grupo-13-dds/hexablock-game/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/grupo-13-dds/hexablock-game/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Tests: unit](https://img.shields.io/badge/tests-unit-informational.svg)](packages/domain/test)
[![Tests: integration](https://img.shields.io/badge/tests-integration-informational.svg)](packages/adapters/test/integration)
[![Tests: widget](https://img.shields.io/badge/tests-widget-informational.svg)](app/test)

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

HexaBlock Suite is one mobile app holding three hexagonal puzzle games: Hexa Lines, Hexa Merge and Hexa Fit. The assignment describes a fourth, Hexa Sort; the teacher confirmed on 2026-12-08 that three games are enough, so Sort is out of scope, and the [Generic Engine](#generic-engine) shows where it would plug in. All of them run on a **single generic engine**: each game is an instantiation of the engine, never a copy of it. The app is built with Flutter and Dart, with a pure-Dart domain layer organized in Clean Architecture layers. A separate NestJS REST API handles users, progress, leaderboards and level definitions.

Status: Hexa Lines, Hexa Merge and Hexa Fit are playable in the Flutter app (`app/`), with saved progress; Fit ships 15 generated levels, which the team chose on 2026-12-10 to keep as they are, and, since 2026-12-10, downloads the levels the backend publishes, five more today. Each game's progress syncs with the backend after every save and at launch once a player is signed in, and an account screen, opened from the home screen, registers, signs in and signs out, and a leaderboard screen ranks each game, and each Fit level; Hexa Sort is out of scope; [docs/requirements.md](docs/requirements.md) tracks every requirement.

**Download:** the Android app is published as [release v1.0.0](https://github.com/grupo-13-dds/hexablock-game/releases/tag/v1.0.0) (`HexaBlock-v1.0.0.apk`, Android 7.0 or newer); [Getting Started](#install-the-release) says how to install it.

The backend lives in its own repository: [grupo-13-dds/hexablock-backend](https://github.com/grupo-13-dds/hexablock-backend).

### Features

| Feature | Lines | Merge | Fit | Rules |
|---|---|---|---|---|
| One generic engine, each game an instantiation of it | yes | yes | yes | [Generic Engine](#generic-engine) |
| Endless play with a best score kept on the device | yes | yes | | LIN-12, MRG-12 |
| Hand-made levels that unlock in order, with up to three stars for moves and time | | | yes | FIT-12, FIT-13, FIT-16 |
| Undo and redo | no undo (§1.5) | one move | without limit | LIN-10, MRG-10, FIT-09 |
| The match is kept when the player leaves or the app closes, and reopens where it was | yes | yes | a level pauses when left | LIN-13, MRG-13, FIT-11 |
| Every move animated with its sound; music per screen; separate switches for music, sound effects, visual effects and gesture help | yes | yes | yes | |
| Spanish and English, following the phone or chosen in the settings | yes | yes | yes | |
| Levels downloaded from the backend at launch, played offline from the next one | | | yes | FIT-18 |
| An account (register, sign in, sign out) that syncs the bests, and a leaderboard per game and per Fit level | yes | yes | yes | |

Everything but the account, the leaderboard and the level download works without a network: the app opens, plays and saves in airplane mode.

### Levels: bundled, downloaded and offline

Fit's levels are data, not code. The app ships them in [app/assets/levels/fit.json](app/assets/levels/fit.json), 15 levels whose revisions match the backend's records, and reads them with one generic catalog, `JsonLevelCatalog`, and Fit's mapper, `FitLevelJsonMapper` (FIT-17).

When the app opens, it asks the backend for Fit's levels (`GET /api/v1/games/fit/levels`) without a player signed in and without making the player wait (FIT-18). It keeps the answer only when the backend's revision is higher than the levels in use and every published level in it loads; it writes the copy apart first and then puts it in place in one step, so a failure leaves the previous levels. The levels in use are the newer of the bundled file and that copy, read when the app opens, so a download is played from the next launch. Without a network, or when the backend does not answer within 10 seconds, nothing changes and the app plays the levels it has. Since 2026-12-10 the deployed backend publishes 20 levels, five more than the bundled file, to show the sync: a fresh install shows 15 levels and, after one relaunch with a network, 20.

The classes are `RefreshLevelsUseCase` over two ports, `ILevelGateway` (`HttpLevelGateway`) and `ILevelCopyRepository` (`JsonFileLevelCopyRepository`), drawn in the [adapters diagram](#the-outer-layers).

### Tech stack and project structure

Flutter for the app, with the domain, application and adapters layers as pure Dart packages; the domain and application packages use no package at all, the adapters only `http`, and the app adds `audioplayers`, `path_provider`, `intl` and `flutter_localizations`. The backend, in its own repository, is NestJS in TypeScript with Prisma over PostgreSQL, deployed on Render with the database on Neon. CI runs on GitHub Actions; the diagrams are Mermaid.

```text
hexablock-game/
├── packages/
│   ├── domain/        pure Dart: contracts, capabilities, geometry, board, engine, shared, variants (lines, merge, fit)
│   ├── application/   use cases, the ports they declare, the aspects over IUseCase
│   └── adapters/      presenters, mappers, repositories, the HTTP gateways, the clock and the logger
├── app/               the Flutter app: screens, widgets, theme, audio, translations; main.dart is the composition root
│   └── assets/        audio, fonts and the bundled levels (levels/fit.json)
├── docs/              requirements.md, EXTENSIBILITY.md, one rule spec per game (specs/) and the diagrams (diagrams/)
├── tools/             render-diagrams and the audio generator
├── .claude/           the project's skills and review agents for Claude Code
├── .github/workflows/ ci.yml
├── AGENTS.md          instructions for coding agents
└── AI_USAGE.md        the AI use log (§7.2)
```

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

The combo and the streak are scored by a [Strategy](#strategy), `LinesScoring`, with a [Decorator](#decorator) around it, `BonusMultiplierScoring`.

**Hexa Merge** (won at 2048, then endless): the game 2048, on a hexagon of radius 2 (19 cells) with six slide directions instead of four.

| Rule | Value |
|---|---|
| Slide | every tile moves as far as it can in the chosen direction; two equal tiles that collide merge into one of double value, and each tile merges at most once per move, the leading pair first |
| Points | the sum of the tiles the merges produce (two 8s merging score 16) |
| Start | two tiles |
| Spawn | after each move that changes the board, one new tile on a random empty cell: a 2 with probability 9/10, a 4 with probability 1/10 |
| End | victory with the game's first 2048 tile, celebrated over the tile; its pop-up offers to keep playing the same game, endless, or a new one. A later 2048 tile is neither celebrated nor a win. Defeat when no slide changes the board |
| Undo | one move |

**Random, yet repeatable.** Spawns are random but seeded, as §1.4 requires: `main` draws each match's seed with `Random.secure()`, and the same seed with the same moves always replays the same game. A Merge spawn gives a 2 nine times in ten and a 4 otherwise, on a random empty cell. Undo restores the generator with the board, so undo cannot reroll a spawn. How the seed reaches the games without the domain reading the clock or the operating system: [Dependency Inversion](#dependency-inversion-dip) and [Null Object](#null-object).

**Hexa Fit** (levels): fill a level's figure exactly with the level's pieces. Its score is its stars.

| Rule | Value |
|---|---|
| Pieces | the level's own list, every piece offered at once, placed in any order; a placed piece leaves its slot empty |
| Placement | every cell of the piece on an empty cell of the figure; a piece can be turned 60° either way before it is placed, never mirrored |
| End | victory when every piece is placed, which fills the figure; a level cannot be lost |
| Undo | unlimited undo and redo |
| Moves | only placements by hand count; undo never lowers the count and redo never raises it |
| Stars | 3, minus 1 over the level's minimum moves (2 over its second move limit), minus 1 over its first time limit (2 over its second); never below 1. Paused time is not counted |

Moves and time take stars on their own: undo and redo never change the move count, and paused time is not counted. `FitScoring`, a [Strategy](#strategy), gives the stars, wrapped in `TimedScoring`, a [Decorator](#decorator) that reads the playing time; the level holds only its limits (`StarBrackets`).

## Demo / Screenshots

Captured on an Android phone from the release build, in English.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="200" alt="Home screen with the three games"><br>Home</td>
    <td align="center"><img src="docs/screenshots/lines.png" width="200" alt="Hexa Lines board with three pieces placed"><br>Hexa Lines</td>
    <td align="center"><img src="docs/screenshots/merge.png" width="200" alt="Hexa Merge board with numbered tiles"><br>Hexa Merge</td>
    <td align="center"><img src="docs/screenshots/fit.png" width="200" alt="Hexa Fit level 12 with one piece placed"><br>Hexa Fit</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/fit-levels.png" width="200" alt="Hexa Fit level grid with stars"><br>Fit's levels</td>
    <td align="center"><img src="docs/screenshots/leaderboard-merge.png" width="200" alt="Online leaderboard for Hexa Merge"><br>Leaderboard</td>
    <td></td>
    <td></td>
  </tr>
</table>

## Architecture

HexaBlock Suite follows Clean Architecture: four layers, and every dependency points inward, toward the domain. The inner layers know nothing about the outer ones, so a framework, a database or a REST client can be replaced without touching the rules of the games.

![The four Clean Architecture layers of HexaBlock Suite](docs/diagrams/layers-diagram.png)

Editable source: [docs/diagrams/layers-diagram.mmd](docs/diagrams/layers-diagram.mmd). Each box is a group of classes named as in the code, and each arrow points inward; ports sit in the application layer, with the repositories and gateways that implement them one layer out. Everything drawn is built. The PNG is rendered from it with `bash tools/render-diagrams`.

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
| The order of moves for undo and redo | [`IMoveHistory`](packages/domain/lib/engine/commands/i_move_history.dart), owned by [`UndoableGameSession`](packages/domain/lib/engine/undoable_game_session.dart), which hands its match states only the narrow [`IUndoHistory`](packages/domain/lib/engine/commands/i_undo_history.dart) | Undo is a capability of the match, so only a match that can undo has a history; Lines' [`GameSession`](packages/domain/lib/engine/game_session.dart) has none. The states take moves back and put them back; only the session records them, and only the saved match reads and refills them. |
| The phase (Menu, Playing, Resolving, Paused, Victory, GameOver) and which request it accepts | each session | The match owns its phase: the session is the State pattern's context and passes itself to the phases. |
| The clock | each session | It measures the match: it runs or stops when the session changes phase (`clockRuns`). |
| The move counter | each session | It counts the match's moves: the session adds one when a turn is accepted, and undo and redo never change it (FIT-10). |
| The observers, and announcing to them | each session | Events describe the match (what a move did, a refusal, an undo, the end), so observers subscribe to the match, on three typed channels. The session also refuses requests while it is announcing, and keeps an observer's error from stopping the others. |
| What to announce, and when | the match phases and the rules | Phases announce phase changes and refusals; the rules return each turn's events. Neither the engine nor the session decides it. |

The engine therefore asks nothing and decides nothing: it holds the board and does the work it is asked to do. Its interface, [`IGameEngine`](packages/domain/lib/engine/i_game_engine.dart), is the board's state, its rules, `capture`, `restore` and `commit`. The outer layers never hold it: a factory hands it to the session it builds. Outside the domain, only the use cases see a session, and only through its roles, [`IGameSession`](packages/domain/lib/engine/i_game_session.dart) and, for Fit and Merge, [`IUndoable`](packages/domain/lib/capabilities/i_undoable.dart). They find it through the game's active-match slot ([Ports and adapters](#ports-and-adapters)), so no presenter or screen holds a session.

#### Why the undoable session owns the history

| Candidate owner | Verdict |
|---|---|
| The game state (`LinesState`, `FitState`, …) | Not possible. The history is a list of copies of the state: inside the state, each copy would contain the history, and restoring an old copy would also restore an old history, losing the moves that redo needs. Lines' state would carry one too. |
| The engine | Every match would have a history, and Lines would need a history that never has a move to take back (a Null Object). That was the design until 2026-11-23, and it met §3.2 only by documentation. |
| The application layer (the undo use case) | It can't reach the phases, so an undo would skip the State pattern (fact 2) and AGENTS.md rule 9. |
| **`UndoableGameSession`** | Chosen. It is the only object that both owns the phases, so an undo goes through them, and exists only for games that can undo. It also plays each turn, so it records the move before any event is announced, and a screen refreshing on events already sees the right `canUndo`. |

#### How a move travels

```
Screen → IMatchControls.play(FitInput) → MatchPresenter
  ReadMatchUseCase → IInputMapper.toMove(input, state) → FitPlacement
  SaveProgressOnMatchEndUseCase → LoggedUseCase → ApplyMoveUseCase          (Decorator)
    IActiveMatch.current.play(move)
      UndoableGameSession → current phase.play(this, move)          (State)
        PlayingState → ResolvingState.resolvePlay(ctx, move)
          ctx.playTurn(move) → MoveCommand(engine, move).execute()  (Command)
            engine.capture() · rules.takeTurn(engine.state, move) · engine.commit(result) · engine.capture()   (Memento)
          session: count the move; UndoableGameSession also records the command
          result.outcome.leave(ctx, events) → next phase, events announced by the session   (Observer)
          Won or Lost → ActionResult.ended(result)
    result.reportEndingTo(...) → SaveProgressUseCase, only when the move ended the match   (Observer)
  ActionResult accepted → ReadMatchUseCase → MatchSnapshot → IViewModelMapper → IMatchView.show
```

The screen sends only its game's input, made of indexes and cell keys (a tray slot, a cell, a turn), and gets back whether the move was accepted; it names no domain type. The presenter holds no session: every use case finds the match through the game's `IActiveMatch` slot, which `StartGameUseCase` filled when the match started.

An undo travels the same way: `IUndoControls.undo()` → `MatchPresenter.apply` with the wrapped `UndoMoveUseCase` → `IUndoable.undo()` → the current phase with the session's history → `ResolvingState.resolveUndo` → `history.undo()` → the command restores its "before" snapshot through the engine → the restored board's outcome picks the next phase, announcing `StateRestored`.

Fit's clock ticks once a second between moves, and reads only the time: `IMatchControls.elapsed()` → `MatchPresenter` → [`ReadElapsedTimeUseCase`](packages/application/lib/use_cases/read_elapsed_time_use_case.dart) → `ITimed.elapsed`. It copies no game state, and `main` leaves it unlogged.

The costs of this split, the two sessions' repeated code, the concrete sessions' public `IMatchContext` members and the factories' sixth type parameter, are rows of the [trade-offs table](#trade-offs-accepted).

### The domain, one diagram per area

Six smaller diagrams split the domain by the question each one answers. Each shows the members only of the classes it is about, writes generics in UML template notation and names each class's pattern role as a stereotype in its box.

**Engine and sessions.** Who owns what in a match. `GameEngine`, through `IGameEngine`, owns the board: the game state and the rules, the snapshots (Memento originator) and `commit`; it is the receiver of each `MoveCommand`. The two sessions own the match: `GameSession` (Lines) implements `IGameSession` and `IMatchContext`; `UndoableGameSession` (Fit, Merge) also implements `IUndoable` and holds the `IUndoHistory`. Each session holds the engine, the current phase, the observers, the timer and the move counter. Neither the engine nor a session sees the factory.

![Engine and sessions diagram: GameEngine and IGameEngine own the board; GameSession and UndoableGameSession, with IGameSession, IMatchContext and IUndoable, own the phase, observers, timer, move counter and, for the undoable one, the history](docs/diagrams/engine.png)

Editable source: [docs/diagrams/engine.mmd](docs/diagrams/engine.mmd).

**Variants.** The abstractions every variant implements: `IGameVariantFactory` with its type parameters `TEvent` and `TSession` and `createSession`, `IGameRules` through `TurnTemplate`, `IGameState`, `IScoringPolicy` with its decorators, `IPieceSource` and `IProgressModel`, and the two sessions a factory can bind as `TSession`.

![Variants diagram: the abstract factory, the abstractions it creates and the session it binds as TSession](docs/diagrams/variants.png)

Editable source: [docs/diagrams/variants.mmd](docs/diagrams/variants.mmd).

**States.** `IMatchState`, its states (one per phase, and `ContinuableVictoryState`, a victory the player can keep playing from), the `playTurn`, `transitionTo` and `reject` they call on `IMatchContext`, the history that `undo` and `redo` are handed, and the outcomes (`IOutcome`: `StillPlaying`, `Won`, `ContinuableWon`, `Lost`) that choose the phase after Resolving.

![States diagram: the match states, the outcomes StillPlaying, Won, ContinuableWon and Lost, and the transitions between them](docs/diagrams/states.png)

Editable source: [docs/diagrams/states.mmd](docs/diagrams/states.mmd).

**Rules.** `TurnTemplate` and the three rules classes that extend it, with the type each one binds to `TCell`, `TMove` and `TState`, and the `IOutcome` that `evaluate` returns.

![Rules diagram: TurnTemplate and LinesRules, MergeRules and FitRules with their generic bindings](docs/diagrams/rules.png)

Editable source: [docs/diagrams/rules.mmd](docs/diagrams/rules.mmd).

**Moves.** The `MoveCommand` a session's `playTurn` creates, with the engine as its receiver, the `StateMemento`s it keeps (one copy of the game state each), the `TurnResult` it returns with its `ActionResult` verdict and `IOutcome`, and the `IUndoHistory` that only `UndoableGameSession` owns, with `CommandHistory`. `GameSession` keeps no command.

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

### The outer layers

The adapters diagram draws the classes of the three outer layers that carry a match and a level between the screen, the use cases, the files and the backend, in one package per folder of `packages/adapters` (green), with the app (blue) and the application's use cases and ports they meet (pink). Lines is the example for the screen and the saved match, and Fit for the level download; the other games bind the same interfaces with their own mappers. The screen's state is the `IMatchView` that `MatchPresenter` shows, and the screen holds only `IMatchControls`; the presenter reaches the match through use cases, and each port is implemented by one adapter that `main` chooses.

![Adapters: a screen's input through MatchPresenter and its mappers to the use cases, and the ports implemented by the file repositories and the HTTP gateway](docs/diagrams/adapters.png)

Editable source: [docs/diagrams/adapters.mmd](docs/diagrams/adapters.mmd).

### The full class diagram

The class diagram draws every main class of the domain in one package per area, with the generics and how each variant instantiates them, including the engine, the two sessions and the session each factory binds. Since 2026-11-26 it also draws the application and adapter classes of the saved match (pink and green): the port, the two use cases, the mappers, the file repository and the presenter's `restart`. It uses its own layout setting (`nodePlacementStrategy: NETWORK_SIMPLEX`), because with the shared one it rendered too large for the headless browser and came out blank below two thirds. It is large, so it is collapsed here; open the [full-size PNG](docs/diagrams/class-diagram.png) to zoom in.

<details>
<summary>Full class diagram of the domain layer, with the saved match's application and adapter classes</summary>

![Class diagram of the domain layer, with the saved match's application and adapter classes](docs/diagrams/class-diagram.png)

</details>

Editable source: [docs/diagrams/class-diagram.mmd](docs/diagrams/class-diagram.mmd). Every diagram is Mermaid, in [docs/diagrams/](docs/diagrams/), and shares the config in [mermaid-config.json](docs/diagrams/mermaid-config.json); `bash tools/render-diagrams` renders them all.

The diagrams are Mermaid, rendered to PNG by the pinned Mermaid CLI 12.0.0 through `bash tools/render-diagrams` (it needs Node.js; the first run downloads the CLI and a headless Chrome), with the shared config [docs/diagrams/mermaid-config.json](docs/diagrams/mermaid-config.json). Generics render as `Board<TCell>` (written `Board~TCell~` in the source). The reason: the team preferred Mermaid's look, and the sources stay text, reviewed in pull requests like code. The PNG is committed beside each source.

### The layers

| Layer | Holds | Repository | Status |
|---|---|---|---|
| Domain (entities) | The hexagonal geometry, the generic engine and the abstractions every variant implements. Pure Dart, no packages | `packages/domain` | Built: Hexa Lines, Hexa Merge and Hexa Fit, with tests; Hexa Sort is out of scope ([ARC-02](docs/requirements.md#clean-architecture-34)) |
| Application (use cases) | Generic use cases (`StartGame`, `ApplyMove`, `UndoMove`, `SaveProgress`, `SyncLeaderboard`), each implementing `IUseCase<TInput, TOutput>`, their requests and responses, the ports they declare, and the decorators over `IUseCase` | `packages/application` | Built: [`IUseCase`](packages/application/lib/i_use_case.dart) and the generic use cases, among them `StartGameUseCase`, `ApplyMoveUseCase`, `UndoMoveUseCase`, [`ReadMatchUseCase`](packages/application/lib/use_cases/read_match_use_case.dart) (which answers a [`MatchSnapshot`](packages/application/lib/use_cases/match_snapshot.dart)) and `SaveProgressUseCase`, over the ports [`IActiveMatch`](packages/application/lib/ports/i_active_match.dart), [`IActiveMatchSetter`](packages/application/lib/ports/i_active_match_setter.dart), [`IProgressRepository`](packages/application/lib/ports/i_progress_repository.dart), [`ILevelCatalog`](packages/application/lib/ports/i_level_catalog.dart) and `ILogger`; the decorator base [`UseCaseDecorator`](packages/application/lib/use_case_decorator.dart), with the logging aspect, [`SaveProgressOnMatchEndUseCase`](packages/application/lib/use_cases/decorators/save_progress_on_match_end_use_case.dart) and [`SyncProgressAfterSaveUseCase`](packages/application/lib/use_cases/decorators/sync_progress_after_save_use_case.dart). For the backend: `LogInUseCase`, `RegisterPlayerUseCase`, `ReadSessionUseCase`, `SignOutUseCase`, the decorator `SyncProgressAfterSignInUseCase` (syncs every game after a sign-in), [`SyncProgressUseCase`](packages/application/lib/use_cases/sync_progress_use_case.dart) (the assignment's `SyncLeaderboard`) and `ReadLeaderboardUseCase`, over the ports `IAuthGateway`, `ITokenStore`, `IPlayerNameStore`, `IProgressSyncGateway` and `ILeaderboardReader`; a network port answers a [`RemoteResult`](packages/application/lib/ports/remote_result.dart), its value or a `RemoteFailure` such as being offline, never null and never an exception |
| Interface adapters | Repository implementations, mappers (including per-variant state serialization), presenters and view models | `packages/adapters` | Built, in pure Dart: the progress stores, each game's active-match slot ([`InMemoryActiveMatch`](packages/adapters/lib/repositories/in_memory_active_match.dart)), [`JsonLevelCatalog`](packages/adapters/lib/repositories/json_level_catalog.dart) for levels, [`JsonFileLevelCopyRepository`](packages/adapters/lib/repositories/json_file_level_copy_repository.dart) for the levels last downloaded from the backend, the JSON mappers (progress, levels and, per game, the match record), [`JsonFileSavedMatchRepository`](packages/adapters/lib/repositories/json_file_saved_match_repository.dart) for each game's unfinished match, the HTTP gateways over [`BackendApi`](packages/adapters/lib/remote/backend_api.dart) (`HttpAuthGateway`, `HttpLeaderboardReader`, `HttpProgressSyncGateway`, [`HttpLevelGateway`](packages/adapters/lib/remote/http_level_gateway.dart)) with `JsonFileTokenStore`, [`MatchPresenter`](packages/adapters/lib/presenters/match_presenter.dart) (one for every game) with an input mapper and a view-model mapper per game, the controls a screen holds ([`IMatchControls`](packages/adapters/lib/presenters/i_match_controls.dart), [`IUndoControls`](packages/adapters/lib/presenters/i_undo_controls.dart) and `UndoControls`), `LevelGridPresenter`, `AccountPresenter` (signing in, registering and out), `JsonFilePlayerNameStore`, `LeaderboardPresenter` with one `RankedGame` and one `IResultLabel` per game, the clock and the logger ([ARC-04](docs/requirements.md#clean-architecture-34)); Hexa Sort is out of scope |
| Frameworks and `main` | The Flutter app and the composition root, which chooses the factories, repositories, adapters and aspects | `app` | Built: [`main.dart`](app/lib/main.dart) wires Lines, Merge and Fit, builds one active-match slot per game, wraps every use case but the clock's `ReadElapsedTimeUseCase` with the logging aspect and each game's moves, undos and redos with `SaveProgressOnMatchEndUseCase`, and Lines' and Merge's start, moves, undos, redos and pauses with `KeepMatchAfterActionUseCase`, follows each game's save with `SyncProgressAfterSaveUseCase` and the login and the registration with `SyncProgressAfterSignInUseCase`, opening those two games through `OpenGameUseCase` so they continue where the player left; the screens and widgets import only the adapters and Flutter; [`HomeScreen`](app/lib/screens/home_screen.dart) opens [`LinesScreen`](app/lib/screens/lines_screen.dart), [`MergeScreen`](app/lib/screens/merge_screen.dart) and Fit's [`LevelGridScreen`](app/lib/screens/level_grid_screen.dart), whose levels [`FitScreen`](app/lib/screens/fit_screen.dart) plays, its `AccountButton` opens [`AccountScreen`](app/lib/screens/account_screen.dart) and its `LeaderboardButton` opens [`LeaderboardScreen`](app/lib/screens/leaderboard_screen.dart) ([ARC-05](docs/requirements.md#clean-architecture-34)) |

### The domain's folders

Inside `packages/domain/lib`, each folder preferably imports only the folders before it, and every folder may import `shared`. This is a best-practice guideline, not a hard rule: the domain may import from itself, and only imports between layers are hard rules.

`contracts` ← `capabilities` ← `geometry` ← `board` ← `engine` ← `variants/<name>`, with `shared` open to all of them

`shared` holds what the engine and the variants have in common: the scoring policy that `TurnTemplate` asks for points, the piece source, the progress models and the factory interface. Sharing them is its point, so `engine` imports it (`TurnTemplate` and the scoring decorators import `IScoringPolicy`) and it imports `engine` back (the factory names `IGameRules`; the progress models read `GameResult`). The two folders depend on each other on purpose.

Two capabilities import against the order, from `engine`. `IPausable` and `IUndoable` name `ActionResult`, because they answer with it, and `IObservable` names the event types its channels carry (`IDomainEvent`, `IMatchEvent`, `ListenerFailed`) and `IObserver`. Moving those types down to `contracts` would remove the imports, but it would edit dozens of imports across four packages for a guideline, so the import checker reports them as advice and the team keeps them.

A variant folder (`variants/lines`, `variants/merge`, `variants/fit`) may import the core folders and itself, never another variant. A new variant needs no change to this rule.

### How the dependency rule is enforced

- **Package dependencies.** [`packages/domain/pubspec.yaml`](packages/domain/pubspec.yaml) lists no dependencies, only `test` and `lints` for development. Each outer package lists only the layers it may depend on: [`packages/application/pubspec.yaml`](packages/application/pubspec.yaml) depends on `domain` alone, and [`packages/adapters/pubspec.yaml`](packages/adapters/pubspec.yaml) depends on `application` and `domain` and on no Flutter package.
- **Import checker.** [`check_imports.dart`](.claude/skills/hexa-clean-architecture-check/scripts/check_imports.dart) reads every `import` and `export` and reports a layer that depends outward, a domain file that imports `dart:io`, `dart:convert` or UI code, and, as advice that never fails the check, a domain folder that imports against the order above. It reads the three Dart packages and `app/lib`, where only `main`, the composition root, may import the domain or the application layer: a screen or widget that imports either is reported (ARC-05). It runs by hand through the `hexa-clean-architecture-check` skill, and CI runs it on every pull request, in the Flutter app's job.
- **Rules without a script yet.** That the engine has no conditional on the variant, and that only `main` chooses the factories, repositories, adapters and aspects, are checked by review.

### Ports and adapters

A use case declares the port it needs, for example [`IProgressRepository`](packages/application/lib/ports/i_progress_repository.dart), and an adapter implements it: [`JsonFileProgressRepository`](packages/adapters/lib/repositories/json_file_progress_repository.dart) keeps each game's progress in a JSON file on the device, and `InMemoryProgressRepository` keeps it in memory for integration tests. The use case receives the port through its constructor and never names the adapter.

The match being played is kept the same way. [`StartGameUseCase`](packages/application/lib/use_cases/start_game_use_case.dart) holds each new match through the [`IActiveMatchSetter`](packages/application/lib/ports/i_active_match_setter.dart) port, and the other use cases of the match (play, undo, redo, pause, resume, read) find it through [`IActiveMatch`](packages/application/lib/ports/i_active_match.dart). [`InMemoryActiveMatch`](packages/adapters/lib/repositories/in_memory_active_match.dart) implements both; `main` builds one per game, typed by that game's session, so the undo use cases accept Merge's and Fit's slots and not Lines' (§3.2). The use cases own the match, and no presenter or screen holds a domain session (AGENTS.md rule 9).

The domain already follows this idea at its own scale: the rules draw randomness from the `IRandomSource` their state holds, and a session's clock (`MatchTimer`) reads time through an `IClock`, never through `Random()` or `DateTime.now()`. See [`i_random_source.dart`](packages/domain/lib/contracts/i_random_source.dart) and [`i_clock.dart`](packages/domain/lib/contracts/i_clock.dart).

### What changes to swap a framework or a database (ARC-05)

- **Another database or storage:** write a new class that implements the port (for example `IProgressRepository`) in `packages/adapters`, and register it in `main`. The use cases, the engine and the games do not change.
- **Another UI framework:** replace the screens, the widgets and the composition root. The presenters, the mappers, the use cases and the domain do not change. A screen speaks only adapter types: it sends its game's input (`LinesInput`, `MergeInput`, `FitInput`, made of indexes and cell keys) through [`IMatchControls`](packages/adapters/lib/presenters/i_match_controls.dart), the game's [`IInputMapper`](packages/adapters/lib/mappers/i_input_mapper.dart) builds the move, and the view models carry only presentation values (`PhaseView`, cells by key and directions by index, fills as palette indexes). The import checker keeps it so: only `main` may import the domain or the application layer ([ARC-05](docs/requirements.md#clean-architecture-34)).

## Generic Engine

One engine runs every game. The engine, its rules and the two sessions are written once against `TCell`, `TMove`, `TState` and `TEvent`; the piece source adds `TPiece` and the factory adds `TSession`. Each game fills them in:

| Parameter | Meaning | Lines | Merge | Fit |
|---|---|---|---|---|
| `TCell` | what a board cell holds | `PieceColor` | `MergeTile` | `PieceId` |
| `TMove` | what the player does | `PlacePiece` | `SlideMove` | `FitPlacement` |
| `TPiece` | what the piece source deals | `Piece<PieceColor>` | `MergeTile` | `Piece<PieceId>` |
| `TState` | the whole game state | `LinesState` | `MergeState` | `FitState` |
| `TEvent` | the family of events a turn reports | `ILinesEvent` | `IMergeEvent` | `IFitEvent` |
| `TSession` | the session a match runs in | `GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>` | `UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>` | `UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>` |

### Bounds, and why each exists

Every type parameter was checked for a reason it should **not** be bounded; it is left unbounded only when such a reason holds.

| Parameter | Bound | Why |
|---|---|---|
| `TCell` (board, iterators, builders, `Piece`, and through them the engine and rules) | `extends IClonable<TCell>` | The board clones itself for undo, previews and iterators, so its cells must be clonable. `clone()` always returns a new object (`MergeTile` builds a new tile), except for `PieceColor`: a Dart enum has exactly one instance per value. |
| `TMove` | `extends Object` | Nothing is called on a move (the rules interpret it), but a nullable move type would let `null` be played. |
| `TPiece` | `extends Object` | No generic code inspects a piece; a `null` piece would be ambiguous with an exhausted source. |
| `TState` (engine, sessions, rules, match states, commands, factory) | `extends IGameState<TCell, TState>` | The engine clones states for its copies and snapshots, and the generic turn reads their score and adds to it through `addPoints` (`TurnTemplate`, `ResolvingState`); the second `TState` makes `clone()` return the concrete type without a cast. |
| `TEvent` (rules, `TurnResult`, engine, sessions, commands, factory) | `extends IDomainEvent` | A turn reports what it did as events of its game's own family (`ILinesEvent`, `IMergeEvent`, `IFitEvent`), each a closed set with a Visitor (`accept`), so an observer reacts per kind without a type check (AGENTS.md rule 7). The bound keeps every family a domain event, with its `name`. Without the parameter the turn would hand out bare `IDomainEvent`s, and only a type check could tell a cleared line from a placed piece. |
| `TSession` (factory) | `extends IGameSession<TCell, TMove, TState, TEvent>` | The session must run a match of this game: the bound ties its moves, its state and its events to the factory's own `TMove`, `TState` and `TEvent`, so a factory can't hand out a session of another game. It also lets generic code (`StartGameUseCase` and the domain's tests) start, play and read any variant's session through `IGameSession`, while the concrete type, with `IUndoable` or without it, still reaches the active-match slot `main` types for that game. |
| `TState` in `StateMemento` | `extends IClonable<TState>` | It only calls `clone()`. |
| `TPiece` in `FixedPieceSource` | `extends IClonable<TPiece>` | Each piece is dealt as a copy, so a piece the game changes never changes the list, and a replay after undo deals the original again. |
| `TState` in `IScoringPolicy`, `TurnResult` | none | Neither calls anything on the state. |
| `T` in `IClonable`, `IMergeable`, `IRotatable`, `IBoardIterator` | none | These interfaces are the bounds; bounding them again would be circular. |

The coordinate is not a type parameter. `Board<TCell>` holds [`ICoord`](packages/domain/lib/geometry/i_coord.dart), an interface, so a grid shape does not add another type parameter to the engine, the rules and every variant. [The grid abstraction](#the-grid-abstraction) gives the cost of that choice.

### The generic types

| Type | What it is |
|---|---|
| [`Board<TCell>`](packages/domain/lib/board/board.dart) | The board: cells addressed by [`ICoord`](packages/domain/lib/geometry/i_coord.dart) on any [`IShape`](packages/domain/lib/geometry/i_shape.dart) outline, with axis walks and rings. One class for every variant and every grid shape; see [The grid abstraction](#the-grid-abstraction) |
| [`IGameRules<TCell, TMove, TState, TEvent>`](packages/domain/lib/engine/i_game_rules.dart) | The rules of a variant: validate a move, take a turn, evaluate the match |
| [`TurnTemplate<TCell, TMove, TState, TEvent>`](packages/domain/lib/engine/turn_template.dart) | An `IGameRules` that fixes the order of a turn; each variant fills in the steps |
| [`IGameState<TCell, TState>`](packages/domain/lib/engine/i_game_state.dart) | What every state has: a board, a score that grows only through `addPoints`, which refuses a negative number, and a typed `clone()` |
| [`GameEngine<TCell, TMove, TState, TEvent>`](packages/domain/lib/engine/game_engine.dart) | The board of one match of any variant, created from its rules and its start state: it keeps the state, saves and restores snapshots, and commits each accepted turn. It answers no request and never sees the factory; see [Who owns what in a match](#who-owns-what-in-a-match) |
| [`IGameEngine<TCell, TMove, TState, TEvent>`](packages/domain/lib/engine/i_game_engine.dart) | The engine as the sessions and the move commands see it: `state`, `copyState()`, `rules`, `capture()`, `restore()` and `commit()`. The outer layers never hold it |
| [`IGameSession<TCell, TMove, TState, TEvent>`](packages/domain/lib/engine/i_game_session.dart) | One match as the outer layers see it: the requests `start` and `play`, plus `pause` and `resume` from [`IPausable`](packages/domain/lib/capabilities/i_pausable.dart), then read `phase`, `copyState()`, the moves and the time, and listen to events |
| [`GameSession<TCell, TMove, TState, TEvent>`](packages/domain/lib/engine/game_session.dart), [`UndoableGameSession<TCell, TMove, TState, TEvent>`](packages/domain/lib/engine/undoable_game_session.dart) | The two sessions. Each owns its match's phase, listeners, clock and move counter, and plays turns on an engine. `UndoableGameSession` also holds an `IUndoHistory` and implements [`IUndoable`](packages/domain/lib/capabilities/i_undoable.dart) (`undo`, `redo`, `canUndo`, `canRedo`) |
| [`IPieceSource<TPiece>`](packages/domain/lib/shared/i_piece_source.dart) | Decides which piece comes next: weighted random or a fixed list |
| [`IScoringPolicy<TState>`](packages/domain/lib/shared/i_scoring_policy.dart) | Decides how many points a turn earns |
| [`IProgressModel`](packages/domain/lib/shared/i_progress_model.dart) | Decides whether a finished play beats the best kept for its stage: the game's ranking rule |
| [`IGameVariantFactory<TCell, TMove, TPiece, TState, TEvent, TSession>`](packages/domain/lib/shared/i_game_variant_factory.dart) | Makes everything one variant is made of, its session included |

### How each variant instantiates the engine

| | Hexa Lines | Hexa Merge | Hexa Fit | Hexa Sort |
|---|---|---|---|---|
| `TCell` | `PieceColor` | `MergeTile` | `PieceId` | out of scope |
| `TMove` | `PlacePiece` | `SlideMove` | `FitPlacement` | out of scope |
| `TPiece` | `Piece<PieceColor>` | `MergeTile` | `Piece<PieceId>` | out of scope |
| `TState` | [`LinesState`](packages/domain/lib/variants/lines/lines_state.dart) | [`MergeState`](packages/domain/lib/variants/merge/merge_state.dart) | [`FitState`](packages/domain/lib/variants/fit/fit_state.dart) | out of scope |
| Rules | [`LinesRules`](packages/domain/lib/variants/lines/lines_rules.dart) (a `TurnTemplate`) | [`MergeRules`](packages/domain/lib/variants/merge/merge_rules.dart) (a `TurnTemplate`) | [`FitRules`](packages/domain/lib/variants/fit/fit_rules.dart) (a `TurnTemplate`) | out of scope |
| Scoring | `LinesScoring`, wrapped in `BonusMultiplierScoring` | `MergeScoring` | `FitScoring` (stars), wrapped in `TimedScoring` | out of scope |
| Piece source | `LinesPieceSource` (weighted) | `MergeTileSource` (weighted) | `FixedPieceSource` (the level's list) | out of scope |
| Grid | `HexGeometry` | `HexGeometry` | `HexGeometry` | out of scope |
| Board builder | `RadialBoardBuilder`, radius 4 | `RadialBoardBuilder`, radius 2 | `FixedBoardBuilder`, the level's figure | out of scope |
| Progress model | `HighScoreProgress` | `HighScoreProgress` | `LevelStarsProgress` | out of scope |
| Session (`TSession`) | `GameSession`: no history and no undo | `UndoableGameSession` with `CommandHistory.limited(1)` | `UndoableGameSession` with `CommandHistory()`, unlimited | out of scope |
| Factory | [`LinesFactory`](packages/domain/lib/variants/lines/lines_factory.dart) | [`MergeFactory`](packages/domain/lib/variants/merge/merge_factory.dart) | [`FitFactory`](packages/domain/lib/variants/fit/fit_factory.dart) | out of scope |

All three variants run on the same `GameEngine`, inside one of the two sessions; they differ only through what their factory produces.

### The grid abstraction

The three games are played on hexagons, but the board, the shapes, the iterators, the pieces and the moves do not know it. They hold four interfaces from [`geometry/`](packages/domain/lib/geometry), and only the hexagonal classes know what the numbers mean:

| Interface | What it is | Hexagonal implementation |
|---|---|---|
| [`ICoord`](packages/domain/lib/geometry/i_coord.dart) | One cell address: it adds, subtracts, rotates and has an order | [`HexCoord`](packages/domain/lib/geometry/hex_coord.dart), axial `(q, r)` |
| [`IAxis`](packages/domain/lib/geometry/i_axis.dart) | A line direction: the step from one cell of a line to the next | [`HexAxis`](packages/domain/lib/geometry/hex_axis.dart), three values |
| [`IDirection`](packages/domain/lib/geometry/i_direction.dart) | One way to move: its step, its axis, and which end of the line it heads for | [`HexDirection`](packages/domain/lib/geometry/hex_direction.dart), six values |
| [`IGridGeometry`](packages/domain/lib/geometry/i_grid_geometry.dart) | What a kind of grid has: its directions, its axes, its origin, how a level file's two numbers become a cell, and how a ring is walked | [`HexGeometry`](packages/domain/lib/geometry/hex_geometry.dart) |

```dart
abstract interface class IGridGeometry {
  List<IDirection> get directions;

  List<IAxis> get axes;

  ICoord get origin;

  ICoord cellAt(int column, int row);

  List<ICoord> ring(ICoord center, int distance);
}
```

[`i_grid_geometry.dart`](packages/domain/lib/geometry/i_grid_geometry.dart), without its comments. Each variant's factory chooses the geometry and hands it on: `LinesFactory` gives `const HexGeometry().axes` to `LinesRules`, `MergeFactory` gives `const HexGeometry().directions` to `MergeRules`, and all three pass `const HexGeometry()` to their board builder. A slide in Merge is a `SlideMove(IDirection)`, so a move can only name a direction of the grid (MRG-03).

A game on a square grid adds a coordinate, its axes, its directions and a geometry, and passes that geometry to the game's factory: `const MergeFactory(squareGeometry)` instead of `const MergeFactory(HexGeometry())`. Every factory receives its grid in its constructor and builds the board (`RadialBoardBuilder` walks the grid's rings around its `origin`, so it builds a square on a square grid), the pieces (`LinesPieceSource` builds its shapes from the grid's origin and directions) and the rules' axes or directions from it. `Board`, `IShape`, the iterators, `Piece`, the builders, the rules and the engine do not change; a test plays a whole Merge match through `MergeFactory` on a test square grid.

This is not listed as a GoF pattern. It is close to Bridge, because the board works through a geometry it is given, but the board has no family of its own that varies apart from the grid, so the team calls it what it is: the board depends on an abstraction of the grid (DIP), and the factory picks the implementation.

The trade-off: "both coordinates belong to the same grid" is checked when the program runs, not when it compiles. `HexCoord.from` is the one place that reads another coordinate's numbers, and it throws an `ArgumentError` when their count is not two. A match has one grid, chosen once by its factory, so a coordinate of another grid has no way in. The alternative, a coordinate type parameter, was rejected: it would add a parameter to the board, the engine, the rules, the states and every variant to prevent a mix that cannot happen. No second grid is built in `lib/`, and no variant is played on one. The tests do run `Board`, its iterators and the rules of the three games on a small square grid written for them ([`fake_square_grid.dart`](packages/domain/test/geometry/fake_square_grid.dart)), so the path is tested with a test grid, not with a real variant. The check counts components, so a square coordinate would pass it; that gap closes when a second grid is added ([docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md#small-rule-changes)).

### Adding a variant

[docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md) walks through adding a fifth variant, which files are created and which are never touched, and where a small rule change goes.

![The three games, the extension points they supply or choose, highlighted in orange, and the closed engine at the center: GameEngine and the two sessions](docs/diagrams/extensibility-diagram.png)

Editable source: [docs/diagrams/extensibility-diagram.mmd](docs/diagrams/extensibility-diagram.mmd). The dashed box is Hexa Fill, the example fifth variant of [docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md), which is not built. Each game supplies a factory, which binds one of the two shared sessions as `TSession` and creates the other parts; the closed engine, `GameEngine` and the two sessions, sits between the factory and the parts the engine calls. Every orange box is an extension point a game supplies or chooses: in the domain, the factory, the rules, the state with its piece source and cell bounds, the scoring policy and progress model, the board builder and grid, the undo history and the event family; in the adapters, the input and view-model mappers, the choreographer, the saved-match mapper (only for a game without levels) and one board layout per grid, which every game today reuses.


## Design Patterns

The table lists every pattern the code plays, one line each, taken from the pattern-role lines in the doc comments of `packages/domain`, `packages/application`, `packages/adapters` and `app/lib`. Each pattern then has its own section below, with a snippet from the code, why it is there and what it costs. Strategy and Abstract Factory are the two the assignment requires.

| Pattern | Category | Where | Role |
|---|---|---|---|
| Strategy | Behavioral | [`IGameRules`](packages/domain/lib/engine/i_game_rules.dart), [`IScoringPolicy`](packages/domain/lib/shared/i_scoring_policy.dart), [`IPieceSource`](packages/domain/lib/shared/i_piece_source.dart), [`IProgressModel`](packages/domain/lib/shared/i_progress_model.dart); in the outer layers each game's mappers and [`ICellStyle`](app/lib/widgets/i_cell_style.dart) | Each game plays, scores, deals pieces, saves and is drawn its own way, and the engine and the presenter never know which one they hold |
| Abstract Factory | Creational | [`IGameVariantFactory`](packages/domain/lib/shared/i_game_variant_factory.dart), [`LinesFactory`](packages/domain/lib/variants/lines/lines_factory.dart), [`MergeFactory`](packages/domain/lib/variants/merge/merge_factory.dart), [`FitFactory`](packages/domain/lib/variants/fit/fit_factory.dart), with [`FitLevelFactorySource`](packages/domain/lib/variants/fit/fit_level_factory_source.dart) | One factory per game builds its whole family: board, pieces, scoring, rules, first state, session and progress model |
| Builder | Creational | [`IBoardBuilder`](packages/domain/lib/board/i_board_builder.dart), [`RadialBoardBuilder`](packages/domain/lib/board/radial_board_builder.dart), [`FixedBoardBuilder`](packages/domain/lib/board/fixed_board_builder.dart); Fit's levels from JSON through [`JsonLevelCatalog`](packages/adapters/lib/repositories/json_level_catalog.dart) and [`FitLevelJsonMapper`](packages/adapters/lib/mappers/fit_level_json_mapper.dart) | A board is a plain hexagon or a level's figure, and the factories never know how it was made |
| Prototype | Creational | [`IClonable`](packages/domain/lib/contracts/i_clonable.dart), [`Board`](packages/domain/lib/board/board.dart), [`IGameState`](packages/domain/lib/engine/i_game_state.dart) | Undo, previews and iterators clone boards and states instead of sharing them |
| Composite | Structural | [`IShape`](packages/domain/lib/geometry/i_shape.dart), [`ShapeCell`](packages/domain/lib/geometry/shape_cell.dart), [`ShapeComposite`](packages/domain/lib/geometry/shape_composite.dart) | A board's outline or a piece is a tree of cells, used as one shape |
| Decorator | Structural | [`ScoringPolicyDecorator`](packages/domain/lib/engine/decorators/scoring_policy_decorator.dart), [`BonusMultiplierScoring`](packages/domain/lib/engine/decorators/bonus_multiplier_scoring.dart), [`TimedScoring`](packages/domain/lib/engine/decorators/timed_scoring.dart); [`UseCaseDecorator`](packages/application/lib/use_case_decorator.dart), [`LoggedUseCase`](packages/application/lib/aspects/logged_use_case.dart) and four more use case decorators | A bonus or a time penalty is added to any scoring; logging (the AOP aspect), saving, keeping a match and syncing to any use case |
| Proxy | Structural | [`EffectsCellStyle`](app/lib/widgets/effects_cell_style.dart) | Stands in for a look's cell style and draws it with or without its glow, as the visual effects setting says |
| Adapter | Structural | [`JsonFileProgressRepository`](packages/adapters/lib/repositories/json_file_progress_repository.dart), [`StopwatchClock`](packages/adapters/lib/clock/stopwatch_clock.dart), [`BackendApi`](packages/adapters/lib/remote/backend_api.dart) and the HTTP gateways, among others | Files, the clock and the network sit behind the application's ports, so no use case names a library |
| Facade | Structural | [`IAudioFacade`](packages/adapters/lib/presenters/i_audio_facade.dart), [`AudioMixer`](packages/adapters/lib/presenters/audio_mixer.dart) | One small interface for every sound, the music and muting |
| Observer | Behavioral | [`IObservable`](packages/domain/lib/capabilities/i_observable.dart), [`IObserver`](packages/domain/lib/engine/events/i_observer.dart), [`GameSession`](packages/domain/lib/engine/game_session.dart), [`UndoableGameSession`](packages/domain/lib/engine/undoable_game_session.dart), [`IMatchEndListener`](packages/domain/lib/engine/i_match_end_listener.dart) | Sounds, animations and saving hear what each move did, typed per game, without the rules knowing them |
| Visitor | Behavioral | [`IMatchEvent`](packages/domain/lib/engine/events/i_match_event.dart) and [`IMatchEventVisitor`](packages/domain/lib/engine/events/i_match_event_visitor.dart), one event family per game, [`IBoardMotion`](packages/adapters/lib/presenters/i_board_motion.dart) and [`IMotionPlayer`](packages/adapters/lib/presenters/i_motion_player.dart) | An observer reacts to each kind of event, and a screen plays each kind of motion, without asking its class |
| Command (with Memento) | Behavioral | [`ICommand`](packages/domain/lib/engine/commands/i_command.dart), [`MoveCommand`](packages/domain/lib/engine/commands/move_command.dart), [`CommandHistory`](packages/domain/lib/engine/commands/command_history.dart), [`StateMemento`](packages/domain/lib/engine/commands/state_memento.dart) | Each move is a command, so a history can undo and redo it; the memento keeps the state before the move |
| State | Behavioral | [`IMatchState`](packages/domain/lib/engine/states/i_match_state.dart) and its seven states | Each phase of a match decides what every action means in it, so no session branches on the phase |
| Template Method | Behavioral | [`TurnTemplate`](packages/domain/lib/engine/turn_template.dart), [`LinesRules`](packages/domain/lib/variants/lines/lines_rules.dart), [`MergeRules`](packages/domain/lib/variants/merge/merge_rules.dart), [`FitRules`](packages/domain/lib/variants/fit/fit_rules.dart) | The order of a turn is fixed once; each game supplies only its steps |
| Iterator | Behavioral | [`IBoardIterator`](packages/domain/lib/board/i_board_iterator.dart), [`AxisLineIterator`](packages/domain/lib/board/axis_line_iterator.dart), [`RingIterator`](packages/domain/lib/board/ring_iterator.dart) | Lines and Merge walk a board's lines without seeing how it stores its cells |
| Null Object | Behavioral | [`NoRandom`](packages/domain/lib/engine/no_random.dart), [`SilentAudio`](packages/adapters/lib/presenters/silent_audio.dart), [`NoMotion`](packages/adapters/lib/presenters/no_motion.dart), the empty [`Optional`](packages/domain/lib/shared/optional.dart) | Fit runs without randomness, a test without sound, and an absence takes a branch instead of a null check |
| Value Object (not in the assignment's list) | Domain modeling | [`HexCoord`](packages/domain/lib/geometry/hex_coord.dart), [`GameId`](packages/domain/lib/shared/game_id.dart), [`LevelId`](packages/domain/lib/engine/level_id.dart), [`MergeTile`](packages/domain/lib/variants/merge/merge_tile.dart), [`CellKey`](packages/adapters/lib/presenters/cell_key.dart) | Immutable and compared by value, so they serve as map keys and cannot be mixed up |
| Repository (not in the assignment's list) | Persistence | [`JsonFileSettingsRepository`](packages/adapters/lib/repositories/json_file_settings_repository.dart) behind [`ISettingsRepository`](packages/application/lib/ports/i_settings_repository.dart) | The app's settings read and written as one record, whatever stores them |

### Considered and not applied

| Pattern | Why not |
|---|---|
| Singleton (AudioManager, SessionManager) | Replaced by single-scope dependency injection. The composition root, [`main`](app/lib/main.dart), builds one [`AudioMixer`](packages/adapters/lib/presenters/audio_mixer.dart) (the app's audio manager), one `ScreenMusic`, one clock, one logger, one progress store and one settings store, and passes each to whoever needs it; each game's active match is one `InMemoryActiveMatch` shared by that game's use cases (the session manager). No class has a static instance, so a test builds its own and nothing global leaks between tests. |
| Flyweight (for `HexCoord`) | [`HexCoord`](packages/domain/lib/geometry/hex_coord.dart) is two integers, cheaper to create than to look up in a shared pool. |
| Adapter for analytics | The app uses no analytics library; the assignment names analytics only as an example of what an Adapter wraps (§3.3). |

### Strategy

The engine plays any variant through `IGameRules`, and the rules call an `IScoringPolicy` and an `IPieceSource` they were given. Each variant picks its own implementation, so a different scoring or a different way to deal pieces is a new class, not a change to the engine.

```dart
abstract interface class IScoringPolicy<TState> {
  int pointsFor(TState before, TState after);
}
```

What the turn did is in `after`: Lines' and Merge's rules tell their state what happened (`LinesState.placed`, `cleared`, `clearedNothing`; `MergeState.slid`) and the state records it in `lastTurn` (a `LinesTurn` with the cells placed and the lines cleared, a `MergeTurn` with the merged tiles), so no policy tells events apart by type. The rules decide when a line clears; the state decides how its streak and its turn record change, so no caller can leave them out of step.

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

**In the outer layers.** The same idea runs one presenter for every game: [`ISavedMatchJsonMapper`](packages/adapters/lib/mappers/i_saved_match_json_mapper.dart) is each game's saved match as JSON, [`IResultLabel`](packages/adapters/lib/presenters/leaderboard/i_result_label.dart) each game's play on the leaderboard, [`IViewModelMapper`](packages/adapters/lib/mappers/i_view_model_mapper.dart) each game's view model, [`IInputMapper`](packages/adapters/lib/mappers/i_input_mapper.dart) each game's move from a screen's input, and [`IBoardLayout`](packages/adapters/lib/presenters/i_board_layout.dart) each grid's drawing. In the app, [`ICellStyle`](app/lib/widgets/i_cell_style.dart) is how a look draws one cell from its outline and color ([`NeonCellStyle`](app/lib/widgets/neon_cell_style.dart), the neon 2.5D cell, reached through the [Proxy](#proxy) `EffectsCellStyle`), so the board, its motions and the tray draw any cell shape in any look, and [`GameTheme`](app/lib/theme/game_theme.dart), built in `main`, gives every screen its colors and style; a game's own colors are not part of the look but a palette file of its own ([`lines_palette.dart`](app/lib/theme/lines_palette.dart) and the others), so a new game changes no look.

### Abstract Factory

A variant is a family of objects that must fit together. One factory makes all of them, so the rest of the code asks the factory and never names a concrete class. The factory is created once, in `main`.

```dart
abstract interface class IGameVariantFactory<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
> {
  // ...
  TSession createSession(
    IGameEngine<TCell, TMove, TState, TEvent> engine,
    IMatchState<TCell, TMove, TState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  });
```

[`i_game_variant_factory.dart`](packages/domain/lib/shared/i_game_variant_factory.dart), trimmed. The other products are `createBoardBuilder()`, `createPieceSource()`, `createScoringPolicy(moves, time)`, `createRules(scoring, moves, time)`, `createInitialState(board, pieces, seed)` and `createProgressModel()`. [`LinesFactory`](packages/domain/lib/variants/lines/lines_factory.dart), [`MergeFactory`](packages/domain/lib/variants/merge/merge_factory.dart) and [`FitFactory`](packages/domain/lib/variants/fit/fit_factory.dart) implement it.

The session is a product of the family, and `TSession` is its type. Each factory binds its own session class, so the session's real type reaches the game's active-match slot, which `StartGameUseCase` holds it in: a Lines match is a `GameSession`, with no undo request at all, and a Fit or Merge match is an `UndoableGameSession`, which implements `IUndoable`. The factory also chooses the history's depth:

```dart
  @override
  UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
  createSession(
    IGameEngine<MergeTile, SlideMove, MergeState, IMergeEvent> engine,
    IMatchState<MergeTile, SlideMove, MergeState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  }) => UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>(
    engine,
    initial,
    moveCounter: moveCounter,
    timer: timer,
    history: CommandHistory.limited(1),
  );
```

[`merge_factory.dart`](packages/domain/lib/variants/merge/merge_factory.dart). Fit passes `CommandHistory()`, and Lines builds a `GameSession`, which takes no history. The caller passes the starting state (normally `MenuState`), so no factory names a concrete match state.

The engine never sees the factory. A match is assembled outside it, in this order: a new move counter and a new timer (from an `IClock`) for the match; then `createScoringPolicy(counter, timer)` and `createRules(scoring, counter, timer)`; then the board from `createBoardBuilder().build()` and the pieces from `createPieceSource()`, which `createInitialState(board, pieces, seed)` combines the game's own way with the generator it makes from the seed (which the state keeps). The client combines the products, as the pattern intends, so every product of the family has a caller; then `GameEngine(rules, initialState)`; then `createSession(engine, MenuState(), ...)` with the same counter and timer. The application layer's generic [`StartGameUseCase`](packages/application/lib/use_cases/start_game_use_case.dart) does it once for every variant, then starts the match; the domain's own tests do the same with the helpers `initialStateOf` and `sessionFor` in [`match_support.dart`](packages/domain/test/support/match_support.dart). No factory keeps state. [Who owns what in a match](#who-owns-what-in-a-match) explains why the engine and the session are two objects.

The rejected alternative was the engine building itself: receiving the factory and asking it for its own rules and state. It mixed creating a match with running one, and it tied the engine to `IGameVariantFactory`. The engine now takes its rules and its start state through its constructor: neither `GameEngine` nor the two sessions import `IGameVariantFactory`. The one file of `engine/` that names it is [`SavedMatchConverter`](packages/domain/lib/engine/saved_match_converter.dart), which assembles a reopened match from the factory, as `StartGameUseCase` assembles a new one ([Command and Memento](#command-and-memento)). A factory making only a history (`createHistory()`, a Null Object for Lines) instead of the session was rejected; the [Interface Segregation](#interface-segregation-isp) section tells why. The trade-off: every factory has a sixth type parameter.

**Level-based games get their factory from a source.** A Fit factory is built for one level (`FitFactory(level, geometry)`): the level's figure, pieces, star limits and id shape five of its seven products. The player picks the level long after `main` has run, and only `main` may choose a concrete factory, so `main` hands the start code an [`ILevelFactorySource`](packages/domain/lib/shared/i_level_factory_source.dart) instead: [`FitLevelFactorySource`](packages/domain/lib/variants/fit/fit_level_factory_source.dart) makes a new, immutable `FitFactory` for whichever level it is given. The generic [`StartLevelUseCase`](packages/application/lib/use_cases/start_level_use_case.dart) loads the level by its id, asks the source for its factory, and runs the start that its start function gives for that factory, so a new match's assembly is written once, in `StartGameUseCase`; `SavedMatchConverter` repeats it for a reopened match ([trade-offs](#trade-offs-accepted)).

```dart
@override
Future<ActionResult> execute(LevelId input) async {
  final level = await _catalog.level(input);
  final factory = _source.forLevel(level);
  return _startFor(factory).execute(const StartGameRequest(seed: _levelSeed));
}
```

[`start_level_use_case.dart`](packages/application/lib/use_cases/start_level_use_case.dart). The start function is written in `main`, so the use case builds no other use case (COMPOSITION-ROOT) and the inner start is logged like every other:

```dart
      (factory) => LoggedUseCase(
        StartGameUseCase(factory, clock, fitMatch),
        logger,
        clock,
        name: 'StartGame',
      ),
```

[`main.dart`](app/lib/main.dart), the third argument of Fit's `StartLevelUseCase`. Three alternatives were rejected. A level parameter on the factory's methods would make Lines and Merge take a level they do not have in five methods each, and change the shared interface. One factory whose level is changed at runtime would make the factory stateful, and the setter would need code that knows the game is Fit. One factory per level built at startup works, but loads every level at launch and has to be rebuilt when a level changes. The difference with the seed, which the factory does take as a parameter: a seed reaches one product, a level reaches five.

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

**Levels from files.** Fit's levels are built from JSON: [`JsonLevelCatalog`](packages/adapters/lib/repositories/json_level_catalog.dart) and [`FitLevelJsonMapper`](packages/adapters/lib/mappers/fit_level_json_mapper.dart) read the levels in use into `FitLevel`s, the newer of `app/assets/levels/fit.json` and the copy [`HttpLevelGateway`](packages/adapters/lib/remote/http_level_gateway.dart) last downloaded from the backend, which [`JsonFileLevelCopyRepository`](packages/adapters/lib/repositories/json_file_level_copy_repository.dart) keeps (FIT-18); `FixedBoardBuilder` then builds each board from the level's figure.

### Prototype

States and boards are mutable, and undo needs copies that share nothing with the original.

```dart
abstract interface class IClonable<T> {
  T clone();
}
```

[`i_clonable.dart`](packages/domain/lib/contracts/i_clonable.dart). Among its implementers are `Board`, `IGameState`, `Piece`, `SeededRandom` and `FixedPieceSource`.

A generator is also a prototype of its own kind for a saved match: [`IRandomSource.at(seed:, step:)`](packages/domain/lib/contracts/i_random_source.dart) gives a source of the same kind that starts where a saved one left off, from its `seed` and `step` (the draws so far). The code that reopens a match asks the source the factory just made, so it never names `SeededRandom`, and `NoRandom` answers with itself.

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

The application layer uses the same shape for use cases. [`UseCaseDecorator`](packages/application/lib/use_case_decorator.dart) is the base decorator: it is an `IUseCase` and holds another one, so decorators stack on any use case.

```dart
abstract base class UseCaseDecorator<TInput, TOutput>
    implements IUseCase<TInput, TOutput> {
  UseCaseDecorator(this.inner);

  final IUseCase<TInput, TOutput> inner;

  @override
  Future<TOutput> execute(TInput input) => inner.execute(input);
}
```

[`use_case_decorator.dart`](packages/application/lib/use_case_decorator.dart), without its comments. Five concrete decorators extend it. [`LoggedUseCase`](packages/application/lib/aspects/logged_use_case.dart) is the logging aspect ([AOP](#aop)). [`SaveProgressOnMatchEndUseCase`](packages/application/lib/use_cases/decorators/save_progress_on_match_end_use_case.dart) applies an application policy, "progress is saved when a match ends", around any action that can end a match:

```dart
@override
Future<ActionResult> execute(TInput input) async {
  final result = await inner.execute(input);
  final endings = _Endings();
  result.reportEndingTo(endings);
  for (final ending in endings.results) {
    await _save.execute(ending);
  }
  return result;
}
```

[`save_progress_on_match_end_use_case.dart`](packages/application/lib/use_cases/decorators/save_progress_on_match_end_use_case.dart). `main` wraps each game's move, undo and redo with it and that game's `RetryProgressSaveUseCase` (over its `SaveProgressUseCase`), so no presenter has to remember to save. The save it is given is a [`RetryProgressSaveUseCase`](packages/application/lib/use_cases/decorators/retry_progress_save_use_case.dart), which never throws: a best that cannot be written (a full disk, say) is kept in the game's [`IPendingSaves`](packages/application/lib/ports/i_pending_saves.dart) store (`InMemoryPendingSaves`, which closing the app forgets) and saved again silently, every 10 seconds while one is pending and when the app is hidden or returns to the foreground, through `SavePendingProgressUseCase`, which retries each pending best and tells the store how it went; neither use case keeps a best itself (each failed try is logged once, by the `LoggedUseCase` around the save; a best whose retry still fails 30 times, five minutes of the 10-second retry or sooner when other runs add tries, is given up by that run, which throws so its own `LoggedUseCase` logs it, so a corrupt file is not retried forever; a bug in the save is retried the same way, so it never fails a move or blocks the others), and each save that works is followed by the usual sync. It is not an aspect: saving is the application's own rule, not a cross-cutting concern. Saving in the presenter was the earlier design and was rejected: the rule lived in an adapter, and the presenter told the endings apart by the event's class ([Observer](#observer)).

[`KeepMatchAfterActionUseCase`](packages/application/lib/use_cases/decorators/keep_match_after_action_use_case.dart) is the third: after an action the match accepted, it keeps the match as it stands through [`KeepMatchUseCase`](packages/application/lib/use_cases/keep_match_use_case.dart) and the game's [`ISavedMatchRepository`](packages/application/lib/ports/i_saved_match_repository.dart), so Lines and Merge reopen where the player left (LIN-13, MRG-13); when the action won the match, it forgets it instead (MRG-14); a Merge match the player keeps playing is kept again by its next move or pause. `main` wraps the start, the move, the undo, the redo and the pause of each game without levels with it. A save that fails never fails the action: the move still shows, and the failure, already logged by the `LoggedUseCase` `main` puts around `KeepMatchUseCase`, stops there. Opening a game is [`OpenGameUseCase`](packages/application/lib/use_cases/open_game_use_case.dart): it restores the kept match, or runs the wrapped start when nothing is kept; a kept match that cannot be read or rebuilt is forgotten and a new one starts. The two policies stay apart on purpose: a kept match never touches the high score, which `SaveProgressOnMatchEndUseCase` saves only when a match ends. For a move, an undo or a redo, `main` puts `SaveProgressOnMatchEndUseCase` inside `KeepMatchAfterActionUseCase`: the progress is saved first and the match is kept or forgotten after it. The progress save `main` gives it is a `RetryProgressSaveUseCase`, which never fails the move: a best it cannot write yet is retried silently, so the match is always kept or forgotten as LIN-13 and MRG-13/14 say. That save is followed by a sync (`SyncProgressAfterSaveUseCase`), which starts once the local save is done and is not waited for: a move never waits for the network, and a sync that throws is logged by the `LoggedUseCase` around it and goes no further. `SyncProgressAfterSaveUseCase` is the fourth decorator: it follows each game's save with the sync, so no caller remembers it. [`SyncProgressAfterSignInUseCase`](packages/application/lib/use_cases/decorators/sync_progress_after_sign_in_use_case.dart) is the fifth: after a login or a registration that succeeds, it syncs every game's progress, and a sync that throws, logged by its own `LoggedUseCase`, does not fail the sign-in. Neither is an aspect: each applies a rule of the application, like the two before.

The names follow one convention. A use case that does an action is named for what it does, Verb + Noun + `UseCase` (`SaveProgressUseCase`, `LogInUseCase`). A wrapper is named for the step it adds and when that step runs (`SaveProgressOnMatchEndUseCase`, `SyncProgressAfterSaveUseCase`, `KeepMatchAfterActionUseCase`). The wrappers live in [`use_cases/decorators/`](packages/application/lib/use_cases/decorators/), with `RetryProgressSaveUseCase`, which wraps a save too but is not a Decorator, since it changes the output type.

### Proxy

[`EffectsCellStyle`](app/lib/widgets/effects_cell_style.dart) stands in for a look's cell style. It holds the rich style and the plain one and, at each paint, draws with the one the visual effects setting asks for, so the setting turns every cell's blurred glow on or off at once and no painter or screen changes:

```dart
final class EffectsCellStyle implements ICellStyle {
  final ValueListenable<bool> effects;
  final ICellStyle rich;
  final ICellStyle plain;

  @override
  void paintCell(Canvas canvas, Path outline, Color color) =>
      (effects.value ? rich : plain).paintCell(canvas, outline, color);
}
```

[`effects_cell_style.dart`](app/lib/widgets/effects_cell_style.dart), trimmed. It is a Proxy rather than a Decorator because it adds nothing to the style it forwards to: it only chooses which real style receives the call. Two proxies over the same three parts are equal, so a painter given a new one does not repaint for that alone.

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

[`json_file_progress_repository.dart`](packages/adapters/lib/repositories/json_file_progress_repository.dart). Each game's progress is one JSON file, in a format only [`ProgressJsonMapper`](packages/adapters/lib/mappers/progress_json_mapper.dart) knows. The new file replaces the old one only once it is fully written, so a crash while saving never leaves half a file. A game's loads, saves and updates run in turn, and the port's `update(gameId, change)` reads, changes and writes the progress inside one turn, so `SaveProgressUseCase` and the sync that merges the backend's bests never overwrite each other. [`JsonFileTokenStore`](packages/adapters/lib/repositories/json_file_token_store.dart) queues its operations the same way, so `ITokenStore.forgetIfKept(token)`, which the sync uses when the backend refuses a token, never forgets a token kept meanwhile.

[`JsonFileSavedMatchRepository`](packages/adapters/lib/repositories/json_file_saved_match_repository.dart) keeps a game's unfinished match the same way, one file per game, behind `ISavedMatchRepository`. It writes what every saved match shares and hands each state and move to the game's [`ISavedMatchJsonMapper`](packages/adapters/lib/mappers/i_saved_match_json_mapper.dart) (a Strategy: [`LinesSavedMatchJsonMapper`](packages/adapters/lib/mappers/lines_saved_match_json_mapper.dart), [`MergeSavedMatchJsonMapper`](packages/adapters/lib/mappers/merge_saved_match_json_mapper.dart)), so it never asks which game it keeps. A match is saved after every action, and the screen does not wait for one save before the next, so the repository runs its writes in turn: each save, clear and load waits for the ones before it, which a test that fires a dozen saves at once pins. A missing, empty or unreadable file, or one in another format version, reads as nothing saved, and the game starts a new match. No save needs the network.

[`StopwatchClock`](packages/adapters/lib/clock/stopwatch_clock.dart) wraps Dart's `Stopwatch` behind the domain's `IClock` in the same way. The adapters are pure Dart: Flutter is the outermost layer, so an adapter that imported it would point outward (ARC-01). Swapping the JSON file for another storage means one new class and one changed line in `main` (ARC-05).

**Also adapted.** The level download ([`HttpLevelGateway`](packages/adapters/lib/remote/http_level_gateway.dart), behind `ILevelGateway`) and its device copy ([`JsonFileLevelCopyRepository`](packages/adapters/lib/repositories/json_file_level_copy_repository.dart), behind `ILevelCopyRepository`), the player's name ([`JsonFilePlayerNameStore`](packages/adapters/lib/repositories/json_file_player_name_store.dart)) and the console ([`ConsoleLogger`](packages/adapters/lib/logging/console_logger.dart), behind `ILogger`) follow the same rule.

### Facade

The app asks the sound for very little: play a cue, play a screen's music, lower it while a match is paused, mute either. [`IAudioFacade`](packages/adapters/lib/presenters/i_audio_facade.dart) is that small interface, and the presenters and screens know nothing else about audio:

```dart
abstract interface class IAudioFacade {
  void play(SoundCue cue);
  void afterBeats(SoundCue cue);
  void beatsOver();
  void playMusic(MusicTrack track);
  void lowerMusic(MusicTrack track);
  void raiseMusic(MusicTrack track);
  void muteMusic();
  void unmuteMusic();
  void muteSounds();
  void unmuteSounds();
}
```

[`i_audio_facade.dart`](packages/adapters/lib/presenters/i_audio_facade.dart), without its doc comments. Behind it, [`AudioMixer`](packages/adapters/lib/presenters/audio_mixer.dart) decides what plays and when (a jingle held until a move's beats are over, the screen's track, its volume lowered while a match is paused, mute) over the device's [`ISoundOutput`](packages/adapters/lib/presenters/i_sound_output.dart), which the app implements with `audioplayers` ([`AudioPlayersOutput`](app/lib/audio/audio_players_output.dart)). Tests use the Null Object [`SilentAudio`](packages/adapters/lib/presenters/silent_audio.dart). The cost: a new kind of sound request is a new method here and in both implementations.

### Observer

Each session is the subject: [`GameSession`](packages/domain/lib/engine/game_session.dart) and [`UndoableGameSession`](packages/domain/lib/engine/undoable_game_session.dart) keep the observers and announce to them, through the capability [`IObservable`](packages/domain/lib/capabilities/i_observable.dart), which every [`IGameSession`](packages/domain/lib/engine/i_game_session.dart) has. The rules stay pure and only return their events; the engine announces nothing. A session announces on three typed channels, each to observers implementing [`IObserver<TEvent>`](packages/domain/lib/engine/events/i_observer.dart):

- **turns:** what a move did, as events of the game's own family, `TEvent` (`ILinesEvent`, `IMergeEvent`, `IFitEvent`). The session announces them in `playTurn`, right after the move is committed and counted, so an observer that reads the match sees the move done;
- **match:** the events every game shares, [`IMatchEvent`](packages/domain/lib/engine/events/i_match_event.dart): `MatchStarted`, `MatchPaused`, `MatchResumed`, `MoveRejected`, `StateRestored` (an undo or a redo), `MatchWon` and `MatchLost`;
- **failures:** a [`ListenerFailed`](packages/domain/lib/engine/events/listener_failed.dart) for each error an observer threw.

```dart
abstract interface class IObservable<TEvent extends IDomainEvent> {
  void subscribeTurns(IObserver<TEvent> observer);
  void subscribeMatch(IObserver<IMatchEvent> observer);
  void subscribeFailures(IObserver<ListenerFailed> observer);
  // ... and one unsubscribe per channel
}
```

[`i_observable.dart`](packages/domain/lib/capabilities/i_observable.dart), trimmed. A move is heard in order: its own events first, then `MatchWon` or `MatchLost` when it ended the match. Each family is closed and read through a Visitor ([`ILinesEventVisitor`](packages/domain/lib/variants/lines/events/i_lines_event_visitor.dart), [`IMatchEventVisitor`](packages/domain/lib/engine/events/i_match_event_visitor.dart), ...): an event's `accept` calls the visit method for its own kind, so an observer reacts per kind without asking an event its class (AGENTS.md rule 7).

The observers come in through the use cases that create a match: [`StartGameUseCase`](packages/application/lib/use_cases/start_game_use_case.dart) and [`OpenGameUseCase`](packages/application/lib/use_cases/open_game_use_case.dart) take them as one [`SessionObservers`](packages/application/lib/use_cases/session_observers.dart) per game, a Parameter Object with one list per channel, whose `connect` subscribes them before the match is held or started, so none misses `MatchStarted`. `main` chooses them: each game's choreographer ([`LinesChoreographer`](packages/adapters/lib/presenters/lines/lines_choreographer.dart), `MergeChoreographer`, `FitChoreographer`) hears the turns, [`MatchSoundObserver`](packages/adapters/lib/presenters/match_sound_observer.dart) the match and [`ObserverFailureLogger`](packages/adapters/lib/logging/observer_failure_logger.dart) the failures. A choreographer only keeps a move's events; after each action [`MatchPresenter`](packages/adapters/lib/presenters/match_presenter.dart) takes them as beats (`IBeatSource.takeBeats()`), each a motion and a sound. A motion names its cells by [`CellKey`](packages/adapters/lib/presenters/cell_key.dart), the cell's own coordinate and the same key the view model's cells carry, so a choreographer needs nothing from the match and no class depends on the order of the board's cells. The presenter starts each beat's sound on the [`IAudioFacade`](packages/adapters/lib/presenters/i_audio_facade.dart), waits for the screen to play its motion (`IMatchView.play`, through the app's `BoardMotionPlayer`), and then shows the match. While a move, an undo, a redo or a restart is shown, another is ignored; pause and resume never are, so leaving the app always pauses. Undo and redo only click. The audio is [`AudioMixer`](packages/adapters/lib/presenters/audio_mixer.dart): each screen plays the music of its context, the menus' or its game's ([`ScreenMusic`](app/lib/audio/screen_music.dart)), a match's pause lowers it to a third of its volume, and the settings screen behind the home screen's Settings entry mutes everything, remembered on the device (APP-10). The same screen credits where the sounds come from and opens the license of every package the app uses.

Decisions and the alternatives the team rejected:

- **Typed channels, not one.** The earlier design had one untyped channel (`IDomainEventListener.onEvent(IDomainEvent)`): an observer could tell a cleared line from a placed piece only with a type check. The failures got their own channel so a logger hears only them.
- **`MatchStateChanged` and `PointsScored` were removed.** They were built for a UI that would lock input from "resolving" to the next phase and show the points. The UI reads the match after each action instead, every phase change that matters has its own event, and the score comes from the match itself.
- **One visitor interface per family**, not one for every game: one shared visitor would make Lines' observers implement Merge's methods (Interface Segregation) and the shared code depend on the games. The trade-off of the Visitor: a new kind of event in a family adds a method to its visitor, so every visitor of that family changes; the compiler lists them. A new game adds its own family and changes nothing else.

The end of a match reaches the application layer through a second, typed channel, without reading events. The request that ended the match gives back `ActionResult.ended(result)`: `Won`, `ContinuableWon` and `Lost` return it, and still announce `MatchWon` and `MatchLost`. The result tells an [`IMatchEndListener`](packages/domain/lib/engine/i_match_end_listener.dart) the `GameResult`:

```dart
  ActionResult.ended(GameResult result)
    : accepted = true,
      reason = 'accepted',
      _ending = Optional.of(result);
  // ...
  void reportEndingTo(IMatchEndListener listener) =>
      _ending.fold(some: listener.onMatchEnded, none: () {});
```

[`action_result.dart`](packages/domain/lib/engine/action_result.dart), trimmed. Every other result holds an empty [`Optional`](#null-object), which reports nothing, so no caller checks which kind of result it holds. `SaveProgressOnMatchEndUseCase` is the listener's caller and saves each ending it hears ([Decorator](#decorator)). The rejected design: `MatchPresenter` subscribed to the session and switched on the event's class (`MatchWon`, `MatchLost`). It was a type check (AGENTS.md rule 7), a new kind of ending would have gone unsaved in silence, and the presenter had to hold the session to subscribe.

The session is the subject itself, with its own observer lists, because events describe the match it owns ([Who owns what in a match](#who-owns-what-in-a-match)). A separate event bus (a change manager between the session and its observers) was rejected: one match has one source of events, so a bus would be one more object to create, pass around and keep in sync, with nothing to route. The trade-off: the session also owns the observer lists and guards them, so a request an observer makes during an announcement is refused, and an observer's error never reaches the caller of a request: the session catches it and goes on, so every observer still hears every event and the request returns what the match decided. Once the request's own events are announced, the session announces a `ListenerFailed` for each error on the failure channel, with the event it was thrown on, so an observer in the outer layers (a logger) can report it; an error thrown while hearing a `ListenerFailed` is dropped, so a failing observer cannot start an endless chain. A separate error-sink port passed to every session was rejected: announcing the error uses the channel the session already has, without a parameter every factory would only pass along. Both sessions hold this code, written twice on purpose, and the same tests run against both.

### Visitor

Each family of events is closed: a match event is one of seven kinds, a Lines event one of its game's kinds. An observer reacts per kind through a visitor, and each event calls the method for its own kind, so no observer asks an event its class (AGENTS.md rule 7):

```dart
abstract interface class IMatchEvent implements IDomainEvent {
  void accept(IMatchEventVisitor visitor);
}

abstract interface class IMatchEventVisitor {
  void visitStarted(MatchStarted event);
  void visitPaused(MatchPaused event);
  void visitResumed(MatchResumed event);
  void visitRejected(MoveRejected event);
  void visitRestored(StateRestored event);
  void visitWon(MatchWon event);
  void visitLost(MatchLost event);
}
```

[`i_match_event.dart`](packages/domain/lib/engine/events/i_match_event.dart) and [`i_match_event_visitor.dart`](packages/domain/lib/engine/events/i_match_event_visitor.dart), without their doc comments. Each game has its own family the same way ([`ILinesEventVisitor`](packages/domain/lib/variants/lines/events/i_lines_event_visitor.dart), [`IMergeEventVisitor`](packages/domain/lib/variants/merge/events/i_merge_event_visitor.dart), [`IFitEventVisitor`](packages/domain/lib/variants/fit/events/i_fit_event_visitor.dart)), which the game's choreographer implements to turn a move into beats, while [`MatchSoundObserver`](packages/adapters/lib/presenters/match_sound_observer.dart) implements the match family's; and a screen plays the board's animations the same way: each [`IBoardMotion`](packages/adapters/lib/presenters/i_board_motion.dart) calls its own method of the screen's [`IMotionPlayer`](packages/adapters/lib/presenters/i_motion_player.dart). The cost is the usual one for Visitor: a new kind of event adds a method to its visitor, and the compiler then lists every visitor to update, which is why each family stays small and per game (see [Observer](#observer)).

### Command and Memento

```dart
abstract interface class ICommand<TResult> {
  TResult execute();
  void undo();
  void redo();
}
```

[`i_command.dart`](packages/domain/lib/engine/commands/i_command.dart). The session is the invoker: `ResolvingState.resolvePlay` calls `ctx.playTurn(move)`, and the session's `playTurn` creates a `MoveCommand`, executes it and reads the turn's result straight from `execute`. When the move was accepted, the session counts it, and `UndoableGameSession` also records the command in its history (`IMoveHistory.record`), all before any event is announced. The history has two views: the states get [`IUndoHistory`](packages/domain/lib/engine/commands/i_undo_history.dart) (`canUndo`, `canRedo`, `undo`, `redo`), and the session holds [`IMoveHistory`](packages/domain/lib/engine/commands/i_move_history.dart), which adds `record` and, for the saved match, `done`, `undone` and `refill`. It is typed by its commands (`CommandHistory<MoveCommand<…>>`), so whoever reads it gets each `MoveCommand`'s `move`, `before` and `after` without a cast; the two snapshots stay sealed. `MoveCommand.done(engine, move, before:, after:)` makes a command that was already played, so a reopened match can be undone and redone without running the rules. The engine is the receiver: the command asks it for a snapshot, runs the rules on its state and commits the result. `MoveCommand` wraps a move and keeps two `StateMemento`s, snapshots of the state and the generator before and after the move. Undo restores the first and redo the second, so a redo never runs the rules again. A rejected move restores the first snapshot, so it draws nothing. Only `UndoableGameSession` keeps a history: Merge's has depth 1 and Fit's is unbounded. Lines' `GameSession` has none, so its commands are dropped once played ([Who owns what in a match](#who-owns-what-in-a-match)).

```dart
  @override
  TurnResult<TState, TEvent> execute() {
    final before = _engine.capture();
    _before = before;
    // ...
    _engine.commit(result);
    _after = _engine.capture();
    return result;
  }
```

[`move_command.dart`](packages/domain/lib/engine/commands/move_command.dart), trimmed. The command is the Memento's caretaker and the engine its originator: [`StateMemento`](packages/domain/lib/engine/commands/state_memento.dart) is a part of `game_engine.dart`, so only the engine reads what a snapshot holds.

A saved match keeps the Memento sealed too. [`SavedMatchConverter`](packages/domain/lib/engine/saved_match_converter.dart) turns a live match into a [`SavedMatch`](packages/domain/lib/engine/saved_match.dart), a timeline of states with the moves between them, and back. To read a command's snapshots it restores each one on a short-lived `GameEngine` and copies its state; to rebuild them from a saved state it builds a short-lived engine on that state and captures it. Those engines never run a rule and never touch the match's own engine. An engine role that let the converter read snapshots directly was rejected: a second class would read what only the originator should. The trade-off: the converter names the concrete `GameEngine`, as `StartGameUseCase` does, and makes one set of rules it never runs. The timeline holds one state per move because a command's after snapshot is always the next command's before snapshot: nothing outside a command changes the engine's state (only `MoveCommand` calls `commit` and `restore`), and a test pins it. A change that happens by itself, such as a timed event, must therefore be a new request played as a command.

Three alternatives were rejected:

- **The history as the invoker.** An earlier version had `history.run(command)` execute the command and return only whether it took effect, so the turn's result had to be parked in a nullable field and read back with `!`. With `playTurn` as the invoker, the result is the return value of `execute`, and nothing is ever "not yet set". The session, not `ResolvingState`, creates and records the command, so a session without undo has no history to record in.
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

`NoRandom` has behavior of its own: it draws, it copies, it has a seed. When the absence is only absence, the code uses [`Optional<T>`](packages/domain/lib/shared/optional.dart) instead, whose empty case is a private Null Object:

```dart
abstract interface class Optional<T> {
  const factory Optional.of(T value) = _Some<T>;
  const factory Optional.none() = _None<T>;

  TResult fold<TResult>({
    required TResult Function(T value) some,
    required TResult Function() none,
  });
}

final class _None<T> implements Optional<T> {
  const _None();

  @override
  TResult fold<TResult>({
    required TResult Function(T value) some,
    required TResult Function() none,
  }) => none();
}
```

[`optional.dart`](packages/domain/lib/shared/optional.dart), without its comments and its `_Some`. It has no `isPresent` and no `value`: those would be a nullable under another name (AGENTS.md rule 7), and reading the value of an empty one would fail. The caller hands `fold` both branches and the optional runs the one that applies. It holds an `ActionResult`'s ending, the match slot of `InMemoryActiveMatch`, a `MoveCommand`'s two saved points before the move is played, the start of a `MatchTimer`'s running stretch and a `CommandHistory`'s limit. Until 2026-11-26 each of these had its own answer: two hand-written private Null Objects (three small types each) and four nullable fields. The trade-off: a branch with nothing to do is written out (`none: () {}`).

**Outside the domain.** [`SilentAudio`](packages/adapters/lib/presenters/silent_audio.dart) plays nothing, [`NoMotion`](packages/adapters/lib/presenters/no_motion.dart) is a beat with no animation, only a sound, [`NoGestureHelp`](app/lib/widgets/no_gesture_help.dart) a game without a gesture hint and [`NoFeaturedCard`](packages/adapters/lib/presenters/home/no_featured_card.dart) a game without stats on the home screen, so each caller treats every game alike.

### State

The match lifecycle is a set of states, and each session is their context ([Who owns what in a match](#who-owns-what-in-a-match)). A session has one method per request it accepts (`start`, `pause`, `resume` and `play(move)` in both, plus `undo` and `redo` in `UndoableGameSession`), and each one calls the method of the same name of the current [`IMatchState`](packages/domain/lib/engine/states/i_match_state.dart), together with the session itself as its [`IMatchContext`](packages/domain/lib/engine/i_match_context.dart). `undo` and `redo` also hand the state the session's `IUndoHistory`, so only `UndoableGameSession` can call them. This is the classic GoF State: an `IMatchState` has `phase`, `clockRuns` and one method per request, and each method changes the context directly. `ctx.transitionTo(next, events: ...)` announces the match events and makes another state current. `ctx.reject(reason)` announces `MoveRejected` and returns a rejected result. States are const and have no fields.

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
  IUndoHistory history,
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

A parametrised test in [`match_states_test.dart`](packages/domain/test/engine/match_states_test.dart) makes every request in every state and checks every cell: an accepted request leaves the match in the phase it leads to (back in Playing once Resolving is done, with the test's rules), and a refused one is rejected and changes nothing. It fails when a `MatchPhase` has no state or no row, or when a request it lists has no column.

Decisions and the alternatives the team rejected:

- **Each session is the State context; the engine is not.** The phases live in two sessions, `GameSession` and `UndoableGameSession`, with a one-way dependency: a session holds an engine, and the engine knows no session. The reason is undo: only a match that owns its phases can own a history and still send every undo through them, so the owner of the phases comes in two kinds and Lines' kind lacks undo ([Who owns what in a match](#who-owns-what-in-a-match)). One session holding the match's memory beside the engine was rejected: the two forwarded to each other (the engine passed twelve members on), so it saved nothing. The trade-off: the two sessions repeat the match code, and the same tests run against both.
- **States change the context directly**, through `transitionTo` and `reject` on `IMatchContext`. An earlier design had states return `Transition` values that the engine applied, with a hand-over loop that passed an action on to Resolving. It was a second mechanism for one job, and one move was spread across Playing, the engine's loop and Resolving. The trade-off: states and the session share the phase change, but only through the context's two methods, which outer layers never see.
- **One method per request, no `allows`.** A separate `allows` would list each state's accepted requests a second time, and the two lists could drift apart. `IUndoable.canUndo` and `canRedo`, which only `UndoableGameSession` implements, return the history's answer. The UI combines them with `phase`, which it already shows, to enable its buttons; only Playing accepts an undo or a redo.
- **Each state says whether the clock runs.** `IMatchState.clockRuns` is true for Playing and Resolving and false for Menu, Paused, Victory and GameOver. Before switching, `transitionTo` calls `next.clockRuns ? _timer.resume() : _timer.pause();`, so a session never decides by phase and a new state needs no session edit. `MatchTimer.resume()` starts a clock that has never run, and `resume()` and `pause()` do nothing when the clock is already running or already stopped, so a session needs no separate start and no special cases. An earlier version switched on the entered phase inside `transitionTo`; a new state would have meant editing the context, then the engine.
- **The phase is the [`MatchPhase`](packages/domain/lib/engine/states/match_phase.dart) enum**, not a string. Comparing text let a renamed state compile and still break the checks; the enum is checked by the compiler. The domain holds no display text for a phase.
- **Undo and redo go through `ResolvingState`**, like a move, so it stays the single place where the board changes and where the outcome takes the match to its next phase. A shared helper function and an `IHistoryNavigator` class were rejected: both would duplicate what `ResolvingState` already does.
- **Victory and GameOver are final**, except Merge's victory. Ending a game can't be undone (MRG-10); a new game, a retry or the next level creates a new engine and a new session, so there is no restart request. Merge's first 2048 wins through `ContinuableWon`, a new outcome, into `ContinuableVictoryState`, a new state with the victory phase whose `resume` goes back to playing (MRG-08): keeping playing uses a request every state already answers, so no engine file changed.
- **Two kinds of refusal.** A request the phase doesn't accept gets a technical reason built from the phase's name and the request's name, such as `'gameOver: play not allowed'`. The domain holds no display text, and the presentation layer will map each `MatchPhase` to translated words. Tests compare phases, never this text. A move the rules reject keeps the rules' own reason ("nothing moves"), so a player learns why.
- **Closed requests, open variants.** A new game brings its own `TMove`, rules, scoring and factory, and never changes the engine or the sessions. The requests are closed, like `MatchPhase`: a new request is a new method on `IMatchState` and on the session's interface (`IGameSession`, or `IUndoable` for a request only matches with undo accept), and every state that does not answer it fails to compile. Open requests were rejected: each a class implementing an `IMatchAction`, which every state switched on by class with a default refusal. That was a type check in the engine (AGENTS.md rule 7), a request forgotten by a state was refused in silence, and a request without a move had to be typed `IMatchAction<Never>`. The trade-offs:
  - Thirty-five of the forty-two state methods only refuse. They are written out in each state rather than inherited from a base class, because a default refusal in a base class would bring the silent refusal back.
  - A new request for every match edits eleven files: `IMatchState`, the seven states, `IGameSession`, `GameSession` and `UndoableGameSession`. A request only for matches with undo edits `IUndoable` and `UndoableGameSession` instead of the last three. The compiler lists every one of them.
  - The outer layers call one method per request instead of passing request objects, so a request can no longer be stored, queued or logged as a value. The application layer's use cases (`ApplyMove`, `UndoMove`) are the request objects of the outer layers, and the AOP decorators wrap those.
- **Outcomes are objects, not a closed enum.** A closed `Outcome` enum with a switch in `ResolvingState` was rejected: a draw or a cleared level would edit the enum and the switch. Each outcome implements `IOutcome` and its `leave` names the next phase (Replace Conditional with Polymorphism), so `ResolvingState` has no switch and a new way to end a match is a new class. The outcome also tells `conclude` whether the match was won, so the rules never judge the end twice. The trade-offs: each outcome creates the state it leads to, as the states already create theirs, and no code can switch over outcomes any more.
- **Playing validates a move before Resolving takes it.** `PlayingState.play` asks the rules' `validate` first, so a refused move is announced as `MoveRejected` alone: it never enters Resolving, the command is never created and the state is never copied. Before, a refused move was heard as `MatchStateChanged(resolving)`, `MatchStateChanged(playing)`, `MoveRejected`, which a UI that locks input during Resolving would show as a flicker, and it cost two copies of the state. The trade-off: `takeTurn` validates again, so an accepted move is validated twice. It is kept because `takeTurn` is a public contract that must stay safe for any caller, and `validate` has no side effects; for Merge the second call is one trial slide on a copy of the board. Validating only in Playing and letting `takeTurn` trust its caller was rejected: any other caller of `takeTurn` could then apply an illegal move.
- **Event order.** A transition's own events are announced while the phase being left is still current. A move is heard in Resolving: its own events on the turn channel, as soon as it is committed, then `MatchWon` or `MatchLost` when it ends the match. A move `validate` refuses is heard as `MoveRejected` alone, since the match stays in Playing. Until 2026-12-01 every transition also ended with a `MatchStateChanged` for the next phase, for a UI that would lock input while resolving; it was removed with no consumer ([Observer](#observer)).

**In the adapters.** The private slot of [`InMemoryActiveMatch`](packages/adapters/lib/repositories/in_memory_active_match.dart) answers by whether a match is held, the same way, instead of checking for a missing match.

### Template Method

The order of a turn is written once and variants cannot change it.

```dart
    final next = state.clone();
    final events = <TEvent>[];
    apply(next, move, events);
    resolve(next, events);
    final points = _scoring.pointsFor(state, next);
    next.addPoints(points);
    replenish(next, events);
    return TurnResult<TState, TEvent>.accepted(
      state: next,
      events: events,
      points: points,
      outcome: evaluate(next),
    );
```

[`turn_template.dart`](packages/domain/lib/engine/turn_template.dart), inside `takeTurn`. `LinesRules`, `MergeRules` and `FitRules` fill in `validate`, `apply`, `replenish` and `evaluate`, and Lines also `resolve`. Every game deals what comes next in the same step, `replenish`, after the turn is scored and before it is evaluated: Lines a new tray, Fit a refilled slot, Merge a spawned tile. The match validates a move in Playing, and `takeTurn` validates it again so the rules are safe for any caller; `validate` has no side effects, so the second call costs only time. The points come only from the scoring policy the template receives, so no rules class holds points logic.

The decorators wrap the scoring policy (Lines' streak doubles the points), so the points the template gets are already final. The template adds them to the score once and only then evaluates the outcome, so the outcome always sees the final score, and returns both in the `TurnResult`. The session announces the turn's events as soon as the move is committed; the points reach the screen through the score it reads. One class adds the points, through the state's `addPoints` (`IGameState` has no score setter), and decorators only change the points they return.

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

[`lines_rules.dart`](packages/domain/lib/variants/lines/lines_rules.dart). `MergeRules` walks the lines of one axis the same way; `ring` is there for a variant that walks rings, such as the out-of-scope Sort.

The team rejected Dart's own protocols as language shortcuts (hard rule 7 in [AGENTS.md](AGENTS.md)): `dart:core`'s `Iterator` and `Iterable` with `for-in`, `sync*` generators, and `Stream`. Each hides the pattern behind the language, so the iterator would no longer be a class the team wrote and can explain. The trade-off: callers write a `while` loop instead of `for-in`, and the board's walks get none of `Iterable`'s methods (`map`, `where`, `length`).

### Value Object

Not one of the assignment's patterns, but the domain leans on it. [`HexCoord`](packages/domain/lib/geometry/hex_coord.dart) (behind [`ICoord`](packages/domain/lib/geometry/i_coord.dart)), [`GameId`](packages/domain/lib/shared/game_id.dart), [`LevelId`](packages/domain/lib/engine/level_id.dart) and [`MergeTile`](packages/domain/lib/variants/merge/merge_tile.dart), and in the adapters [`CellKey`](packages/adapters/lib/presenters/cell_key.dart), are immutable and compared by value, so they serve as map keys and a game id cannot be passed where a level id is expected. `LevelId.none` is a Special Case: the level of a match outside any level, so a `GameResult` always has one and no reader handles a missing level.

### Repository

Also outside the assignment's list: [`JsonFileSettingsRepository`](packages/adapters/lib/repositories/json_file_settings_repository.dart) keeps the app's settings (music, sounds, effects, gesture help, language, the featured game) as one record behind [`ISettingsRepository`](packages/application/lib/ports/i_settings_repository.dart), so the settings use cases never know it is a file.

## SOLID Principles

Each example is real code from the repository, from `packages/domain` unless the text names another layer.

### Single Responsibility (SRP)

Each class has one reason to change. In Hexa Lines, [`LinesScoring`](packages/domain/lib/variants/lines/lines_scoring.dart) only computes points, [`LinesRules`](packages/domain/lib/variants/lines/lines_rules.dart) only plays a turn, [`LinesPieceSource`](packages/domain/lib/variants/lines/lines_piece_source.dart) only decides which piece comes next, and [`LinesFactory`](packages/domain/lib/variants/lines/lines_factory.dart) only makes them. `GameEngine` owns the board and a session runs the match ([Who owns what in a match](#who-owns-what-in-a-match)); neither assembles one: turning a factory into the match's parts is the job of `StartGameUseCase`, the match's assembler, so a change in how a variant is put together never touches them. The geometry and the board ([`Board`](packages/domain/lib/board/board.dart)) know nothing about any game, and they are split the same way: a coordinate ([`HexCoord`](packages/domain/lib/geometry/hex_coord.dart)) does the arithmetic, the geometry ([`HexGeometry`](packages/domain/lib/geometry/hex_geometry.dart)) lists what a grid has, the board holds what is on each cell, and the iterators give positions. Changing the scoring touches one file, and the rules do not change.

```dart
final class LinesScoring implements IScoringPolicy<LinesState> {
  /// Creates the policy with its point values.
  const LinesScoring({this.pointsPerCell = 1, this.pointsPerLine = 10})
```

### Open/Closed (OCP)

A new variant is new classes; `GameEngine`, the two sessions and `Board` do not change. The engine depends only on `IGameRules`, and the order of a turn is fixed in `TurnTemplate`, so a variant extends the turn by filling in steps. A variant on another grid shape adds a geometry next to `HexGeometry`; the board, the shapes and the iterators hold `ICoord` and do not change (see [The grid abstraction](#the-grid-abstraction)). Merge was added next to Lines without editing the engine. Adding Fit once edited the engine; [docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md) keeps that record, lists what a new variant adds, and checks that it changes no engine file.

```dart
final class GameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements IGameEngine<TCell, TMove, TState, TEvent> {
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

Hexa Merge's rules are written for its own tile, `MergeTile`, as Lines' are for `PieceColor` and Fit's for `PieceId`. They merge tiles only through what `MergeTile` promises as an [`IMergeable`](packages/domain/lib/contracts/i_mergeable.dart) (`canMergeWith`, `mergeWith`), and the win check reads the tile's number:

```dart
MergeRules(super.scoring, this._directions, {int target = 2048})
  : _target = target;
```

[`merge_rules.dart`](packages/domain/lib/variants/merge/merge_rules.dart). The rules are written for `MergeTile` alone, which implements `IMergeable`; the engine's own bounds are what GEN-06 justifies. Whether a slide moved anything is still decided without comparing tiles: the slide keeps one `changed` flag, set when a merge happens or a tile is written to a position other than the one it was read from. Positional records of index and tile, read through `$1` and `$2`, were rejected as a language shortcut (hard rule 7). The trade-off: another mergeable tile type would need its own rules, or a type parameter on them.

### Interface Segregation (ISP)

Capabilities are small, separate interfaces, so a type implements only what it can do. [`IUndoable`](packages/domain/lib/capabilities/i_undoable.dart), [`IPausable`](packages/domain/lib/capabilities/i_pausable.dart), [`ITimed`](packages/domain/lib/capabilities/i_timed.dart), [`IRotatable`](packages/domain/lib/capabilities/i_rotatable.dart) and [`IMoveCounted`](packages/domain/lib/capabilities/i_move_counted.dart) are five different interfaces. Every session is `IPausable`, through `IGameSession`, so the pause and resume use cases ask for those two requests and nothing else of the match. A seed is not a capability: every random source reports one through [`IRandomSource`](packages/domain/lib/contracts/i_random_source.dart).

A session has a face per client. The outer layers hold [`IGameSession`](packages/domain/lib/engine/i_game_session.dart) (`start`, `pause`, `resume`, `play`, `phase`, `copyState()`, the moves, the time, and the `subscribe` methods of `IObservable`), and the match states hold [`IMatchContext`](packages/domain/lib/engine/i_match_context.dart). `IUndoable` (`undo`, `redo`, `canUndo`, `canRedo`) is a third face, and only the session of a game with undo has it:

```dart
final class UndoableGameSession<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements
        IGameSession<TCell, TMove, TState, TEvent>,
        IUndoable,
        IMatchContext<TCell, TMove, TState> {
```

[`undoable_game_session.dart`](packages/domain/lib/engine/undoable_game_session.dart). Lines' [`GameSession`](packages/domain/lib/engine/game_session.dart) implements only `IGameSession` and `IMatchContext`, so §3.2's example, "Lines doesn't implement `IUndoable`", holds by type: the outer layers cannot even ask a Lines match for an undo, and `should_offer_no_undo_when_a_lines_match_is_assembled` in [`lines_factory_test.dart`](packages/domain/test/variants/lines/lines_factory_test.dart) checks it (LIN-10). Undo is a request like a move: it goes through the match states, so it is refused while paused and always announced. The history that keeps the moves, [`IUndoHistory`](packages/domain/lib/engine/commands/i_undo_history.dart), declares its own members and is not an `IUndoable`; it is the session's own.

`MatchTimer` implements `ITimed`, so code that only needs the elapsed time, such as `TimedScoring`, can depend on that one capability. In the same way, `FitScoring` reads only `IMoveCounted`, implemented by the match's `MoveCounter`. Each session holds them through [`IMatchTimer`](packages/domain/lib/engine/i_match_timer.dart) and [`IMoveCounter`](packages/domain/lib/engine/i_move_counter.dart), implemented by [`MatchTimer`](packages/domain/lib/engine/match_timer.dart) and [`MoveCounter`](packages/domain/lib/engine/move_counter.dart), and is the only caller of their controls (`pause`, `resume`, `increment`); everyone else reads them through `ITimed` and `IMoveCounted`, which those two interfaces extend.

The outer layers split their interfaces the same way. Only `StartGameUseCase` and `OpenGameUseCase` put a match in the slot, through [`IActiveMatchSetter`](packages/application/lib/ports/i_active_match_setter.dart); the other use cases read it through [`IActiveMatch`](packages/application/lib/ports/i_active_match.dart) and cannot replace it. Lines' screen holds [`IMatchControls`](packages/adapters/lib/presenters/i_match_controls.dart) (play, pause, resume, the clock), and Merge's and Fit's screens hold [`IUndoControls`](packages/adapters/lib/presenters/i_undo_controls.dart), which adds undo and redo, so Lines' screen has no undo to call. [`UndoControls`](packages/adapters/lib/presenters/undo_controls.dart) holds the presenter as [`IMatchPresenter`](packages/adapters/lib/presenters/i_match_presenter.dart), the controls plus `apply`, the one way to run another use case on the match; no screen holds that interface. The clock's query, `ReadElapsedTimeUseCase`, reads the match through `ITimed` alone.

Two alternatives were rejected:

- **One combined metrics interface** for the moves and the time. `FitScoring` needs only the moves and `TimedScoring` only the time, so each would depend on a member it never reads. The factory receives `IMoveCounted` and `ITimed` as two parameters instead.
- **A private context adapter** that each session would hand to its states, with the context members hidden behind Dart privacy. Each session implements its faces itself and protects them by interface: outer layers hold `IGameSession` (and `IUndoable`), and the states hold `IMatchContext`. The adapter would be one more class and one more object per match.

The trade-off accepted: the concrete `GameSession` and `UndoableGameSession` expose the `IMatchContext` members publicly (the live `state`, `rules`, `elapsed`, `playTurn`, `transitionTo` and `reject`). Outer layers are kept off them only because they hold a role: only `main`, the composition root, should hold a concrete session, and generic code sees `TSession` only through its bound, `IGameSession`. `main` names the concrete session once per game, as the type of its active-match slot; the presenters and screens hold no session at all.

Lines' session, `GameSession`, does not implement `IUndoable`; only `UndoableGameSession`, the session of Merge and Fit, does. So §3.2's example, "Lines doesn't implement `IUndoable`", holds by type, without inheritance ([Who owns what in a match](#who-owns-what-in-a-match)).

### Dependency Inversion (DIP)

High-level code depends on abstractions, and the abstraction belongs to the layer whose policy needs it. A use case declares the port it saves through, and an adapter implements it: [`SaveProgressUseCase`](packages/application/lib/use_cases/save_progress_use_case.dart) receives the application's [`IProgressRepository`](packages/application/lib/ports/i_progress_repository.dart) and the game's `IProgressModel`, never a storage class or a variant; `main` hands it `JsonFileProgressRepository`, and the integration tests `InMemoryProgressRepository`.

```dart
  SaveProgressUseCase(this._repository, this._gameId, this._model);

  final IProgressRepository _repository;
  final GameId _gameId;
  final IProgressModel _model;
```

[`save_progress_use_case.dart`](packages/application/lib/use_cases/save_progress_use_case.dart), trimmed. The use cases of the match read it through a port the application declares, typed by the role each one needs: [`UndoMoveUseCase`](packages/application/lib/use_cases/undo_move_use_case.dart) and `RedoMoveUseCase` take an `IActiveMatch<IUndoable>`, [`PauseGameUseCase`](packages/application/lib/use_cases/pause_game_use_case.dart) and `ResumeGameUseCase` an `IActiveMatch<IPausable>`, `ApplyMoveUseCase` and `ReadMatchUseCase` an `IActiveMatch<IGameSession<...>>`, and `StartGameUseCase` takes the factory interface, an `IClock` and an `IActiveMatchSetter`. `main` hands each of them the game's `InMemoryActiveMatch`.

```dart
  const UndoMoveUseCase(this._match);

  final IActiveMatch<IUndoable> _match;

  @override
  Future<ActionResult> execute(CurrentMatchRequest input) async =>
      _match.current.undo();
```

[`undo_move_use_case.dart`](packages/application/lib/use_cases/undo_move_use_case.dart), trimmed.

The domain follows the same rule at its own scale. [`LinesRules`](packages/domain/lib/variants/lines/lines_rules.dart) receives an `IScoringPolicy` (passed on to `TurnTemplate`) and the grid's `IAxis` list (`LinesRules(super.scoring, this._axes)`), and draws from the `IPieceSource` and the `IRandomSource` its state holds; `Board` walks rings through the `IGridGeometry` it was built with; `GameEngine` receives an `IGameRules` and its start state; each session receives an `IGameEngine`, its first `IMatchState` and the match's move count and clock through [`IMoveCounter`](packages/domain/lib/engine/i_move_counter.dart) and [`IMatchTimer`](packages/domain/lib/engine/i_match_timer.dart), and `UndoableGameSession` also an `IUndoHistory`. `StartGameUseCase` assembles each match from the factory and injects them (`MoveCounter` and `MatchTimer`; fakes in tests), giving the same counter and timer to the factory's scoring policy and rules; `main`, the composition root, chooses the factories, repositories, adapters and aspects. Time and randomness arrive through `IClock` and `IRandomSource` (`MatchTimer` takes an `IClock`), so tests inject a fixed clock and a seeded generator.

### Trade-offs accepted

The principles above hold in the examples shown. These are the places where the team accepted a cost against one of them, each explained in full where the decision is made.

| Principle | Trade-off | Why it was accepted | Explained in |
|---|---|---|---|
| OCP | The set of requests is closed: a new request (a timer tick, for example) is a new method on `IMatchState` and `IGameSession` (or `IUndoable`), answered by every state and written in the sessions that accept it | The compiler makes every state answer every request; the earlier open design needed a type check on the request and refused a forgotten one silently | [State](#state) |
| OCP | `MatchPhase` is a closed enum: a new phase edits it and adds a state. A new way for a match to end is open (a new `IOutcome` whose `leave` returns `ActionResult.ended`, saved with no other change), but it needs a phase of its own | The compiler checks that every phase has a state | [`match_phase.dart`](packages/domain/lib/engine/states/match_phase.dart), [`i_outcome.dart`](packages/domain/lib/engine/i_outcome.dart) |
| OCP | One `GameResult` shape for every game: a result that needs a fact besides the score, the level and the time adds a field to it | A generic result would make `MatchWon`, `MatchLost`, `IProgressModel` and its two implementations generic too. Listeners receive every event as an `IDomainEvent`: one that serves every game would get the final state untyped and gain nothing, and one that reads it typed would need a type check or a generic event system. A game that must report another fact at the end can announce its own event, as Lines does with `LinesCleared` | [`game_result.dart`](packages/domain/lib/engine/game_result.dart) |
| SRP | Each session is the State context, the event subject and the command invoker, and keeps the clock and the move counter (and, in `UndoableGameSession`, the history) | Each is a part of the match the session owns; the engine, which owns the board, needs none of them | [Who owns what in a match](#who-owns-what-in-a-match), [State](#state) |
| ISP | The factory passes the move count and the playing time to every game's `createScoringPolicy` and `createRules`; only Fit's scoring reads them | The scoring policies and the rules are Strategies, and the Strategy pattern lists this among its consequences: some concrete strategies don't use all the information passed to them. It bends AGENTS.md rule 8 on purpose. In exchange, each factory is created once and keeps nothing of a match: the start code makes a new counter and timer per match and hands them to the policy and rules it builds. Rules with a move or time limit need no interface change | [`i_game_variant_factory.dart`](packages/domain/lib/shared/i_game_variant_factory.dart) |
| ISP | `IInputMapper.toMove(input, state)` gives every game's input mapper the state; `MergeInputMapper` never reads it, since a slide needs only its direction | The input mappers are Strategies, the same consequence as the row above. Fit's mapper needs the state to turn a drop into a `FitPlacement`, and one signature keeps one path from input to move in `MatchPresenter`; splitting the interface would give the presenter two | [`merge_input_mapper.dart`](packages/adapters/lib/presenters/merge/merge_input_mapper.dart) |
| ISP | The concrete `GameSession` and `UndoableGameSession` expose the `IMatchContext` members publicly, and `UndoableGameSession` also its `history` getter (the wide `IMoveHistory`) | A private context adapter would be one more class per match; the use cases hold `IGameSession`, `IUndoable` or `IPausable`, and only `main` names a concrete session, as the type of each game's active-match slot. Only `main` reads `history`, to hand it to the code that saves and reopens a match | [Interface Segregation](#interface-segregation-isp) |
| Duplication (no SOLID principle) | `GameSession` and `UndoableGameSession` repeat the match code: the phases, announcing with its guard and error handling, the clock and the counter | The member chose it over a shared helper class or inheritance, so each session reads on its own and owns its phase; the same tests run against both sessions to keep the two copies in step | [Who owns what in a match](#who-owns-what-in-a-match) |
| Generics (no SOLID principle) | Every factory has a sixth type parameter, `TSession` | It carries the session's real type, and with it `IUndoable`, to `main` without a type check (hard rule 7) | [Abstract Factory](#abstract-factory) |
| Type safety (no SOLID principle) | Coordinates of two grids are told apart at run time, by their number of components | A match has one grid; a coordinate type parameter would spread through most of the domain | [The grid abstraction](#the-grid-abstraction) |
| Clean Architecture (no SOLID principle) | [`MatchSnapshot`](packages/application/lib/use_cases/match_snapshot.dart), the response model of `ReadMatchUseCase`, carries a copy of the game state, a domain type (`LinesState`, `MergeState`, `FitState`), to the adapters' view-model mappers | It is a clone, so a mapper cannot change the match through it. A response model per game would repeat each view model's fields in the application layer, and the mappers would copy them twice | [How a move travels](#how-a-move-travels) |
| Clean Architecture (no SOLID principle) | [`LevelView`](packages/adapters/lib/presenters/levels/level_view.dart) relays a `LevelId`, a domain value, through the level grid screen to `main`, which starts that level with it | The screen never reads it and imports no domain file: it only hands the view back when the player opens a level. The team approved `LevelView` as it is | [`level_view.dart`](packages/adapters/lib/presenters/levels/level_view.dart) |
| Clean Architecture (no SOLID principle) | `MatchPresenter` and `UndoControls` receive `ActionResult`, a domain value, from the use cases that act on the match | `ActionResult` is already what the use cases answer, and it carries the ending that `SaveProgressOnMatchEndUseCase` reads; the screens see only a `bool` through `IMatchControls` and `IUndoControls` | [`match_presenter.dart`](packages/adapters/lib/presenters/match_presenter.dart) |
| Duplication (no SOLID principle) | [`SavedMatchConverter`](packages/domain/lib/engine/saved_match_converter.dart) repeats the assembly of `StartGameUseCase` (a counter, a timer, the scoring and the rules from the factory, an engine, the factory's session) for a reopened match | A reopened match starts from saved values (the moves, the time, the phase, the history), which a new match never has; one shared assembler would need those as options that a new match leaves empty. The cost: a change to how a match is assembled is made in both, and each must give the scoring and the session the same move counter and timer, which a test of a Fit level won over its minimum moves through `StartLevelUseCase` checks ([`start_level_use_case_test.dart`](packages/application/test/use_cases/start_level_use_case_test.dart)) | [Command and Memento](#command-and-memento) |
| SRP | [`MatchPresenter`](packages/adapters/lib/presenters/match_presenter.dart) runs one request at a time, plays each change's beats with their sounds, starts the game's music and shows the match, and lets a pause or a resume through only in the phases that can accept it | It is the one class between a screen and its match for every game; splitting the sequencing from the showing would add a class every screen goes through, for one presenter. The cost: the phases that accept a pause or a resume are written both in the match states and in the presenter, which asks only to avoid announcing a refusal | [`match_presenter.dart`](packages/adapters/lib/presenters/match_presenter.dart) |

## AOP

An aspect, in this project, is a cross-cutting concern such as logging, timing or retries that wraps a use case without being written inside it. One aspect exists: logging, as [`LoggedUseCase`](packages/application/lib/aspects/logged_use_case.dart). The app's `main` wraps every use case it builds with it, for every game, the start of a level's match included: `StartLevelUseCase` receives that start from `main`, already wrapped, instead of building it ([Abstract Factory](#abstract-factory)). One is left unwrapped because it would only fill the log: `ReadElapsedTimeUseCase`, the clock's read, which runs once a second. `SavePendingProgressUseCase`, the silent retry, is wrapped too: `main` runs it only while a best is pending (`IPendingSaves.hasPending`) and its last run has ended, so it writes nothing every 10 seconds, and it logs the run that gives a best up. [docs/requirements.md](docs/requirements.md) tracks it as AOP-01.

### The strategy

- **No AOP library.** Aspects are decorators over the generic use case. Every use case implements `IUseCase<TInput, TOutput>`, and `LoggedUseCase<TInput, TOutput>` extends [`UseCaseDecorator`](packages/application/lib/use_case_decorator.dart), the Decorator base that implements it too, so it can wrap any of them and the caller cannot tell the difference. `SaveProgressOnMatchEndUseCase`, `KeepMatchAfterActionUseCase`, `SyncProgressAfterSaveUseCase` and `SyncProgressAfterSignInUseCase` extend the same base, but none is an aspect: they apply the application's own rules that a match's end is saved, that an unfinished match is kept and that a save or a sign-in is followed by a sync ([Decorator](#decorator)).
- **Built in `main`.** The composition root, [`app/lib/main.dart`](app/lib/main.dart), wraps each use case with its aspects when it assembles the app. Business code, the use cases and the domain, contains no logger call: the aspect writes through the [`ILogger`](packages/application/lib/ports/i_logger.dart) port, which [`ConsoleLogger`](packages/adapters/lib/logging/console_logger.dart) implements. The aspect logs each run's start, then its result (as the result describes itself, `toString`) or the kind of error it threw, with the time taken, so it is the one place a use case's run is logged. A class that tolerates a failure on purpose, to keep it from hurting the player, catches it silently, since the `LoggedUseCase` around the step that failed has logged it once: `KeepMatchAfterActionUseCase` (a keep that failed after the move was accepted, LIN-13 and MRG-13), `SyncProgressAfterSaveUseCase` and `SyncProgressAfterSignInUseCase` (a sync that failed after a save or a sign-in), `RetryProgressSaveUseCase` (a save it will try again), and the account and leaderboard presenters (what their catch-all catches, still shown to the player as a plain message). One class tolerates a failure that no `LoggedUseCase` has seen: [`OpenGameUseCase`](packages/application/lib/use_cases/open_game_use_case.dart) forgets a kept match it cannot read or rebuild and starts a new one without logging why (LIN-13, MRG-13), since the player can do nothing about it and a new game is the answer either way. The cost: a bug in rebuilding a saved match would show only as a game that starts fresh. One other class writes to the port: [`ObserverFailureLogger`](packages/adapters/lib/logging/observer_failure_logger.dart), the session's handler for an observer that failed during an event, which no use case sees. [`JsonLevelCatalog`](packages/adapters/lib/repositories/json_level_catalog.dart) leaves a broken level out silently (FIT-17): the player sees only the playable levels, and the tests check that every level bundled with the app loads.
- **One aspect, every variant.** The use cases are generic, never one per variant, so one decorator covers Lines, Merge and Fit, and would cover any variant added later. That is the placement the assignment recommends. The tests wrap `ApplyMoveUseCase`, §3.5's own example, and play a real Fit move through it.
- **Why it is SOLID.** The use case stays closed to modification (OCP) and the aspect has one job (SRP). Both depend on the `IUseCase` abstraction (DIP).

```dart
@override
Future<TOutput> execute(TInput input) async {
  _logger.log('$_name started');
  final start = _clock.now();
  try {
    final output = await inner.execute(input);
    _logger.log(
      '$_name finished in ${_millisecondsSince(start)} ms: $output',
    );
    return output;
  } catch (error) {
    _logger.log(
      '$_name failed in ${_millisecondsSince(start)} ms: '
      '${error.runtimeType}',
    );
    rethrow;
  }
}
```

[`logged_use_case.dart`](packages/application/lib/aspects/logged_use_case.dart), the method. It logs the name `main` gives it, the time the run took, read from the `IClock` port, and the result as the result describes itself: each result type gives a short `toString` that holds no secret (`ActionResult` prints `accepted` or `refused: ` and the reason, `Progress` how many bests it holds, `AccessToken` `hidden`), so the aspect stays generic and needs no describer per type. It never logs the input, which can hold a password, and of an error only its type, whose text can hold a path or an email. A failure is passed on unchanged.

```dart
  final startLines = KeepMatchAfterActionUseCase(
    LoggedUseCase(
      StartGameUseCase(
        linesGame,
        clock,
        linesMatch,
        SessionObservers(
          turns: [linesChoreographer],
          match: linesSounds,
          failures: observerFailures,
        ),
      ),
      logger,
      clock,
      name: 'StartGame',
    ),
    keepLines,
  );
```

[`main.dart`](app/lib/main.dart), where the aspect is applied: the logging aspect wraps the start, and the policy that keeps the match wraps both. The presenter receives the wrapped use case as an `IUseCase` and cannot tell it from the plain one.

### The same technique in the domain

The domain already uses the same technique, for scoring policies instead of use cases: [`ScoringPolicyDecorator`](packages/domain/lib/engine/decorators/scoring_policy_decorator.dart) wraps any `IScoringPolicy` (see the Decorator pattern above). `BonusMultiplierScoring` and `TimedScoring` add behavior without editing the policies they wrap. These are domain decorators, not the AOP aspect the assignment asks for, which wraps use cases.

## Getting Started

### Install the release

To play without building, download `HexaBlock-v1.0.0.apk` from [release v1.0.0](https://github.com/grupo-13-dds/hexablock-game/releases/tag/v1.0.0) on an Android phone (Android 7.0 or newer), open it, and allow the browser or file manager to install unknown apps when Android asks. It is signed with the team's release key, so an earlier test build, signed with Flutter's debug key, must be uninstalled first; that deletes its local records. The release notes give the APK's SHA-256 and the signing certificate's.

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

The games play offline. They sync progress with the [backend](https://github.com/grupo-13-dds/hexablock-backend) at an address chosen by the build: a debug build calls `http://localhost:3000`, a backend running on the same computer, and a release or profile build calls the deployed backend. `--dart-define=HEXA_API_BASE_URL=<url>` replaces either:

```bash
flutter run -d windows                                             # debug: the backend on this computer
flutter run --dart-define=HEXA_API_BASE_URL=http://10.0.2.2:3000   # Android emulator: 10.0.2.2 is the computer
flutter build apk --release                                        # the deployed backend, no flag needed
```

A release build is signed with the team's release key when `app/android/key.properties` names it, and with Flutter's debug key otherwise, so anyone can still build one. The keystore and `key.properties` hold the key and its password, so they stay out of git (`app/android/.gitignore`); the member who publishes releases keeps them and a backup. To set one up, create a keystore with the JDK's `keytool` (Android Studio ships one in `jbr/bin`) and write `key.properties` in `app/android/`. Its `storeFile` is an absolute path or one relative to `app/android/`, and a missing entry stops the build with its name:

```bash
keytool -genkeypair -v -keystore <path>/hexablock-release.jks -alias hexablock -keyalg RSA -keysize 2048 -validity 10000
```

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=hexablock
storeFile=<path>/hexablock-release.jks
```

`apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk` (Android SDK `build-tools`) shows which key signed an APK: `CN=Android Debug` means the release key was not found.

The deployed backend is `https://hexablock-api-pro5.onrender.com`; `hexablock-api.onrender.com` is another project's service. Its free plan sleeps after 15 minutes idle, so the first call after that can take a minute. Only debug Android builds may use plain `http://`; a release build needs `https://`. A sync needs a signed-in player: the account screen, opened from the home screen, registers, signs in and signs out, and until a player signs in the app never calls the backend.

## Running Tests

Inside each package folder, for example `packages/domain`:

```bash
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```

Inside `app/`:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

From the repository root, the layer check:

```bash
dart .claude/skills/hexa-clean-architecture-check/scripts/check_imports.dart
```

These are the commands CI runs, so a local pass means a CI pass.

The [CI workflow](.github/workflows/ci.yml) runs `dart format --output=none --set-exit-if-changed .`, `dart analyze --fatal-infos` and `dart test` on every pull request and every push to `main`, for each package under `packages/`, on Dart 3.11.0 (the minimum the packages support) and on the latest stable SDK.

The Flutter app's widget tests run from `app/` with `flutter test`. CI runs them too, in its own job (Flutter 3.47.9): the layer check, format, `flutter analyze` and `flutter test`.

## Documentation

| Document | What it holds |
|---|---|
| [docs/EXTENSIBILITY.md](docs/EXTENSIBILITY.md) | How to add a fifth variant or change a rule without touching the engine |
| [docs/requirements.md](docs/requirements.md) | Every requirement of the assignment and its status |
| [docs/specs/](docs/specs/) | One rule spec per game (`lines.md`, `merge.md`, `fit.md`), with the rule IDs the tests cite |
| [docs/diagrams/](docs/diagrams/) | The Mermaid source of every diagram (`.mmd`) with its PNG beside it, among them the three §4 asks for: [class-diagram.mmd](docs/diagrams/class-diagram.mmd), [layers-diagram.mmd](docs/diagrams/layers-diagram.mmd) and [extensibility-diagram.mmd](docs/diagrams/extensibility-diagram.mmd) |
| [AGENTS.md](AGENTS.md) | The rules every coding agent follows in this repository |
| [AI_USAGE.md](AI_USAGE.md) | How the team used AI tools, entry by entry, and the critical evaluation |
| [HANDOFF.md](HANDOFF.md) | Historical: the backend integration it planned is merged; only the agreed Fit level format (section 3) is still cited. Deleted once that format moves to `docs/specs/fit.md` |

## AI Usage Documentation

The team uses Claude Code (models `claude-opus-5-5` and `claude-fable-5-2`) and Claude projects on claude.ai for design consultation and for writing code, tests and documentation. Claude Code subagents (mostly `claude-sonnet-5-5`) write and review bounded pieces of work, and Gemini audited merged pull requests; each audit was checked against the code before anything changed. César Sánchez also uses Engram for memory between sessions; the other members work without it. Every result is reviewed by the member who ran the session. As of 2026-12-10 every commit that touches the code carries Claude's trailer, 100 % of the Dart lines added; [AI_USAGE.md](AI_USAGE.md) measures that share from git and logs every use. Outside the app, the two Dart helper scripts of the project's Claude Code skills were written by Claude. [AI_USAGE.md](AI_USAGE.md) opens with a summary, the prompts that worked best and an index of the log by phase, then holds the full log and the critical evaluation, with the AI's mistakes counted by kind.

## Contributing

### Commits

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), written in English: `type(scope): description`. The scope, the word in parentheses, names the part of the project that changed. Scopes are free; the usual ones are `engine`, `domain`, `application`, `adapters`, `app`, `lines`, `merge`, `fit`, `audio`, `readme`, `diagrams`, `ai-usage`, `specs` and `ci`. For example:

- `feat(engine): add generic Board with axial coordinates`
- `test(engine): add unit tests for GameEngine with fake cell type`
- `docs(readme): add extensibility guide`

On every pull request, CI checks each commit message with [commitlint](https://commitlint.js.org) (`commitlint.config.mjs`): the type and the format, not the scope. No local commit-msg hook is installed. To check a message by hand, run `npm ci` once, then:

```bash
echo "feat(engine): add generic Board" | npx commitlint
```

### Branches

Every change reaches `main` through a pull request; nobody pushes to `main` directly. Branch names start with the change's type: `feat/…`, `fix/…`, `docs/…`, `refactor/…`, `perf/…`, `chore/…`, `ci/…`, and `merge/…` for a branch that joins stacks of pull requests. The member's name at the end is optional (`feat/remote-fit-levels-cesar-sanchez`).

### Pull requests

A pull request is merged only when it has all four:

1. **CI green.** Three jobs: format, analyze and test every Dart package; the layer check and the same for the Flutter app; commitlint on each commit message.
2. **The pre-PR checks of [`AGENTS.md`](AGENTS.md#before-opening-a-pull-request)**, run by the author over the whole branch before opening it: the `verifier`, the `extensibility-reviewer`, the Clean Architecture check and a bug review. Every finding the author chose to keep is listed in the description, with its reason.
3. **Tried on a phone**, when the change touches what the player sees or hears.
4. **One approval** from another member.

The reviewer who approves it merges it.

## Team

UCAB · Desarrollo de Software · NRC 15671 · 2026

- César Reyes — [@cereandel](https://github.com/cereandel)
- César Sánchez — [@aerolinko](https://github.com/aerolinko)
- [@g-mendez](https://github.com/g-mendez)

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

The sounds and music in `app/assets/audio/` are generated by [`tools/generate_audio.py`](tools/generate_audio.py), with no outside source: the sound effects are plain synthesized tones (WAV), and the music, composed by the team with Claude, is about two minutes per context that loops seamlessly (OGG, encoded with `oggenc`): synthwave for the menus, soft chiptune for Lines, a lo-fi beat for Merge and a soft minimal beat (deep focus) for Fit. Replacing a file with one of the same name needs no code change. The look is the team's own, inspired by casual block-puzzle games such as Block Blast, with nothing copied; display text uses the Fredoka font and body text the Nunito font, both bundled with their SIL Open Font License in `app/assets/fonts/` and listed on the app's license page. The Spanish texts were written by the team with Claude and are translated through Flutter's `flutter_localizations` and the `intl` package (BSD license). The settings screen's Credits panel says the same in the app; any asset from outside the team gets its line there before it ships.
