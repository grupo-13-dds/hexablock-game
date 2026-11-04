# HexaBlock Suite — Design Baseline

> **Status:** draft v0, 2026-11-02, for the team to review. Once the three of you agree on it, freeze it and change it only as described in section 1.
>
> **Last change:** 2026-11-04, D-40 (states only decide) and D-41 (builders). Before that: D-25 to D-39 the same day; 2026-11-03, statuses; 2026-11-02, D-16 to D-24.
>
> **Requirements source:** the assignment "Proyecto Semestral HexaBlock Suite", version 1.0, 2026-10-23. Every "§" below refers to a section of that document.
>
> **Provenance:** drafted with Claude (Anthropic, model Opus 5.5) from design sessions held between 2026-10-29 and 2026-11-02.

## 1. How this baseline changes

1. Every change is a delta: what it replaces, which requirement ID (section 3) or named principle forces it, and what it removes.
2. A change that only adds types needs a stronger reason than one that removes them.
3. Before proposing or defending a change, re-read the assignment section it touches.
4. Record every decision as a row of section 6. That section is append-only: a replaced row only gets a "Superseded by" marker (D-22).

## 2. Scope

| Item | Decision |
|---|---|
| Variants | Hexa Lines, Hexa Fit, Hexa Sort, Hexa Merge (D-25). Lines and Merge are implemented first |
| App | Flutter / Dart. The domain is a pure Dart package with no framework or library dependencies |
| Backend | NestJS, in a separate repository |
| Team | 3 members |
| Due date | Monday 2026-12-14 |

## 3. Requirements checklist

Status values: **Designed** (described in sections 4–5), **Partial**, **Open** (see section 7), **Not started**.

### 3.1 Generic engine and extensibility (§3.1)

| ID | Requirement | Where | Status |
|---|---|---|---|
| GEN-01 | `HexBoard<TCell>`: axial coordinates, configurable shape, neighbors, axis walks, rotation; one class reused by every variant | `HexBoard<TCell>`, `IHexShapeComponent`, `HexCoord`, `HexAxis`, `AxisLineIterator`, `RingIterator` | Designed |
| GEN-02 | `IGameRules<TCell, TMove, TState>`: valid moves, apply, resolve, end condition; one implementation per variant | `IGameRules<TCell, TMove, TState>`, `TurnTemplate` | Designed |
| GEN-03 | `GameEngine<TCell, TMove, TState>`: orchestrates initialize → receive move → validate → apply → resolve → evaluate → notify; independent of the variant and of the UI framework | `GameEngine<TCell, TMove, TState>` | Designed |
| GEN-04 | `IPieceSource<TPiece>`: seeded random generator, fixed list per level | `IPieceSource<TPiece>`, `WeightedPieceSource<TPiece>` | Partial (OPEN-05) |
| GEN-05 | `IScoringPolicy<TState>` and `IProgressModel`, interchangeable | `IScoringPolicy<TState>`, `IProgressModel` (`HighScoreProgress`, `LevelStarsProgress`) | Designed |
| GEN-06 | Bounded generics where the engine needs capabilities of the content; the README justifies each bound | Section 4.9: `TCell extends IClonable<TCell>`, `TMove`/`TPiece extends Object`, `TState extends IGameState<TCell, TState>`, `TTile extends IMergeable<TTile>` (D-38) | Partial (README justification pending) |
| GEN-07 | `docs/EXTENSIBILITY.md`: which files to create and which not to touch for a 5th variant, with real class names | — | Not started |
| GEN-08 | At the defense, a small rule change (board size, scoring policy, piece shape) stays in new classes or configuration | `LinesConfig`, `MergeConfig`, `BonusMultiplierDecorator`, a new `IScoringPolicy`, `ShapeOutlines` and `IHexShapeComponent` | Designed |

### 3.2 SOLID (§3.2)

| ID | Requirement | Candidate examples | Status |
|---|---|---|---|
| SOL-01 | The README documents each principle with a concrete example from the code: class or module, and why | SRP: geometry vs. rules vs. rendering vs. repositories. OCP: a new variant is a new factory. LSP: any `IGameRules` works in `GameEngine`, with no variant conditionals. ISP: `IUndoable`, `ITimed`, `IRandomSeeded`; Lines has no `IUndoable`. DIP: use cases depend on ports | Not started |

### 3.3 Design patterns (§3.3)

Strategy and Abstract Factory are mandatory. The assignment also says where it expects each of the others. Every pattern needs a justification, a representative code snippet and a README entry (PAT-15).

| ID | Pattern | Assignment's placement | Where | Status |
|---|---|---|---|---|
| PAT-01 | Abstract Factory | One factory per variant: rules, piece source, scoring, board shape | `IGameVariantFactory<TCell, TMove, TPiece, TState>`; `LinesFactory`, `MergeFactory` (later `FitFactory`, `SortFactory`) (D-31) | Designed |
| PAT-02 | Builder | Fit and Sort levels from JSON/YAML | `IBoardBuilder<TCell>` with `FixedBoardBuilder` (a board from a fixed text layout); the level builders that assemble figure, pieces and goals arrive with Fit and Sort, fed by `FileBoardBuilder` in adapters (D-41) | Partial (one builder; level builders pending) |
| PAT-03 | Singleton, or single-scope DI | AudioManager, SessionManager | `main` creates one instance of each service and injects it | Designed (outline) |
| PAT-04 | Prototype | Clone pieces and board states for rotation, preview, undo | `IClonable<T>` on `HexBoard`, the game states and `SeededRandom`; `StateMemento` and previews clone the state; `Piece.rotated` (D-26) | Designed |
| PAT-05 | Composite | Pieces as compositions of cells; level figures as compositions of regions | `IHexShapeComponent` (component), `HexCell` (leaf), `CompositeShape`; `ShapeOutlines`; a `Piece` has a footprint (D-28) | Designed |
| PAT-06 | Decorator | Add behavior to rules at runtime (`TimedRulesDecorator`, `BonusMultiplierDecorator`) | `GameRulesDecorator`; `TimedRulesDecorator`, `BonusMultiplierDecorator` (D-33) | Designed |
| PAT-07 | Adapter | Wrap external database, analytics and network libraries | `HttpJsonSource`, the local-storage `IProgressRepository`, the audio library behind `IDomainEventListener` | Designed (outline) |
| PAT-08 | Facade | Simplified interface to audio, persistence or network | `GameSession` (over the engine, for the screens); `BackendFacade` (HTTP client, token, retries) | Designed (outline) |
| PAT-09 | Strategy | Rules, scoring and piece source swappable at runtime | `IGameRules`, `IScoringPolicy`, `IStarPolicy`, `IPieceSource`, `IProgressModel` | Designed |
| PAT-10 | Observer | Notify UI, scoring, audio, analytics on events (LineCleared, StackMerged, GameOver) | Subject `GameEngine` (`IDomainEventPublisher`); `IDomainEventListener`; `IDomainEvent` (D-34) | Designed |
| PAT-11 | Command | Each move as a Command, for history, undo and redo | `ICommand`, `MoveCommand` with `StateMemento`, `CommandHistory` | Designed |
| PAT-12 | State | Match lifecycle: Menu, Playing, Resolving, Paused, GameOver, Victory | `IMatchState<TMove>`: `MenuState`, `PlayingState`, `ResolvingState`, `PausedState`, `VictoryState`, `GameOverState` (D-32) | Designed |
| PAT-13 | Template Method | Turn skeleton (validate, apply, resolve, evaluate) in an abstract class | `TurnTemplate.takeTurn` (D-35) | Designed |
| PAT-14 | Iterator | Walk the board by axes, rings, neighbors without exposing its representation | `IHexIterator<T>`: `AxisLineIterator`, `RingIterator`, created by `HexBoard` (D-29) | Designed |
| PAT-15 | README entry per pattern: justification + snippet | — | — | Not started |

### 3.4 Clean Architecture (§3.4)

| ID | Requirement | Where | Status |
|---|---|---|---|
| ARC-01 | Four layers; dependencies point inward only | Section 5 | Designed (outline) |
| ARC-02 | Entities have no external dependencies and can be tested without UI or database | Domain package | Designed |
| ARC-03 | Use cases (StartGame, ApplyMove, UndoMove, SaveProgress, SyncLeaderboard) are generic, none duplicated per variant, and depend only on ports defined in the application layer | `StartGame`, `SaveResult` designed; ApplyMove and UndoMove: OPEN-02 | Partial |
| ARC-04 | Interface adapters: presenters, view models and controllers per screen; repository implementations; mappers, including per-variant state serialization | Section 5 | Designed (outline) |
| ARC-05 | The frameworks layer can be replaced without touching the inner layers | Section 5 | Designed (outline) |
| ARC-06 | Clean Architecture diagram: 4 concentric layers, dependency arrows, legend, ports and adapters; image in the README and editable source in `/docs` | — | Not started |

### 3.5 AOP (§3.5)

| ID | Requirement | Where | Status |
|---|---|---|---|
| AOP-01 | At least one aspect implemented with decorators or proxies over use cases, without an AOP library, documented in the README. Best placed on the generic use case so it covers every variant | `Logged<TInput, TOutput>` over `IUseCase<TInput, TOutput>`. The assignment's example intercepts `ApplyMoveUseCase.execute()` | Partial (OPEN-02) |

### 3.6 Tests (§3.6)

| ID | Requirement | Status |
|---|---|---|
| TST-01 | Unit tests per entity and use case; rule tests per variant (lines on 3 axes, exact coverage, cascade) | Partial (unit tests for most core types and for the Lines and Merge rules; `GameResult` has no direct test; Fit and Sort pending) |
| TST-02 | The generic engine tested with a test-double cell type | Partial (the engine is tested with a fake counter game; variant rule tests pending) |
| TST-03 | Mocks or stubs for repositories, network and the seeded generator | Partial (a stub random source; repositories and network not yet built) |
| TST-04 | AAA structure; names `should_[expected]_when_[condition]`; test behavior, not implementation | Partial (core tests follow AAA and the naming rule) |
| TST-05 | Integration: use cases with in-memory repositories; save and restore progress end to end, per variant | Not started |
| TST-06 | Widget tests: rendering, interaction, navigation (home, game select, level select, match, victory, defeat) | Not started |
| TST-07 | Contract tests with Pact (recommended) | Not started |
| TST-08 | Tests run in CI on every pull request | Partial (CI runs on every pull request; no tests yet) |

### 3.7 Diagrams (§4)

| ID | Requirement | Status |
|---|---|---|
| DIA-01 | Class diagram: main classes, generics in UML template notation and how each variant instantiates them, every relationship kind, the layer of each class, the patterns | Partial (`docs/class-diagram.mmd`/`.svg` covers the 86 domain classes; other layers not built yet) |
| DIA-02 | Layer diagram (same deliverable as ARC-06) | Not started |
| DIA-03 | Extensibility diagram: engine at the center, variants as extensions, extension points highlighted; accompanies `EXTENSIBILITY.md` | Not started |
| DIA-04 | Each diagram as a high-resolution image in the README plus an editable source (`.drawio`, `.puml`, …) in `/docs` | Partial (class diagram source and SVG in `/docs`; layer and extensibility diagrams and README embedding pending) |

### 3.8 App features (§5.1)

| ID | Requirement | Status |
|---|---|---|
| APP-01 | Home screen: suite name, settings, game selector | Not started |
| APP-02 | Level selection for Fit and Sort, with a progress indicator and locked levels | Not started |
| APP-03 | One working generic engine shared by all variants | Designed |
| APP-04 | Lines (and, per the text, Merge) fully playable in endless mode, with high score | Partial (Lines and Merge rules complete and tested in the domain; no screens yet) |
| APP-05 | Fit with at least 15 levels and Sort with at least 10, hand-designed, loaded from configuration files, with progressive difficulty | Not started |
| APP-06 | A scoring system per variant, defined and documented by the team | Partial (Lines, Fit) |
| APP-07 | Victory screen (score, next level or new game); defeat screen (retry) | Not started |
| APP-08 | Undo and redo in Fit (and, per the text, one-move undo in Merge) | Designed (Fit) |
| APP-09 | Local persistence of progress per variant: completed levels, stars, scores | Partial (`IProgressRepository` port) |
| APP-10 | Sound effects and background music, with a mute option | Not started |
| APP-11 | At least two languages: Spanish and English | Not started |

### 3.9 Backend (§5.2)

These live in the separate backend repository. They're listed here because the app's ports must match them.

| ID | Requirement | Status |
|---|---|---|
| API-01 | User registration and login with JWT | Not started |
| API-02 | Progress sync with `gameId` as a mandatory dimension: one progress entry per user and per variant | Not started |
| API-03 | Global leaderboard per `gameId`, and per level in the level-based variants | Not started |
| API-04 | Get and update level definitions for Fit and Sort; one generic schema with a section per `gameId` | Not started (OPEN-07) |
| API-05 | API documentation with Swagger / OpenAPI | Not started |
| API-06 | Proper HTTP error handling and consistent responses | Not started |

### 3.10 Repository, documentation, AI use, deliverables (§2, §6–§9)

| ID | Requirement | Status |
|---|---|---|
| REP-01 | GitHub, protected branches, pull requests, a clean semantic commit history | Partial (pull requests and Conventional Commits history; branch protection needs a public repository or a paid GitHub plan) |
| REP-02 | Every member has significant commits (§9) | — |
| DOC-01 | README in English with the sections listed in §6.1 | Partial (all 13 sections, several still TODO) |
| DOC-02 | Conventional Commits in English; a commitlint pre-commit hook is recommended | Partial (commitlint runs in CI on pull requests; no local hook yet) |
| AI-01 | `AI_USAGE.md` at the root: tools and roles; a log per task (task, tool, prompt, result, team changes, lessons); critical evaluation | Partial (log started 2026-11-03; team reflection pending) |
| AI-02 | Cite non-trivial algorithms or explanations that came from AI or third parties (for example the mulberry32 generator) | Partial (mulberry32 cited in `SeededRandom`) |
| DEL-01 | A working Android (or iOS) build published as a GitHub release | Not started |

## 4. Domain design

### 4.1 Packages and their dependencies

`contracts` ← `geometry` ← `board` ← `engine` ← `shared` ← `variants/lines`, `variants/merge` (later `variants/fit`, `variants/sort`)

- The domain is the pure Dart package `packages/domain`. Its folders sit directly under `lib/` (D-23), in the layout of D-27: `contracts`, `capabilities`, `geometry`, `board`, `engine`, `shared`, and `variants/<name>`.
- Each folder imports only the folders to its left. `capabilities` imports only `contracts` and may be imported by any folder. A variant imports everything except another variant.
- Nothing in the domain imports Flutter, `dart:io`, HTTP, JSON or any package: no runtime dependencies at all (`test` and `lints` are dev-only).
- Interfaces take the assignment's `I` prefix and type parameters its names: `TCell`, `TMove`, `TState`, `TPiece` (D-16); every other type parameter is `T` plus its role (D-24).
- Boards, stacks and states are **mutable**; objects that must be copied implement `IClonable<T>` (D-26). Shapes, coordinates, pieces' footprints and small values stay immutable.

### 4.2 `contracts` and `capabilities`

| Type | Folder | Kind | Pattern | Responsibility |
|---|---|---|---|---|
| `IClonable<T>` | contracts | interface (bound) | Prototype | `clone() → T`: an independent copy |
| `IMergeable<T>` | contracts | interface (bound), extends `IClonable<T>` | — | `canMergeWith(T other)`, `mergeWith(T other) → T` |
| `IUndoable` | capabilities | interface | ISP capability | `canUndo`, `canRedo`, `undo() → bool`, `redo() → bool` |
| `ITimed` | capabilities | interface | ISP capability | `elapsed` (playing time, pauses excluded) |
| `IRandomSeeded` | capabilities | interface | ISP capability | `seed`: the seed a random sequence started from |
| `IRotatable<T>` | capabilities | interface | ISP capability | `rotated(int steps) → T`, in steps of 60° |

### 4.3 `geometry`

| Class | Kind | Pattern | Responsibility |
|---|---|---|---|
| `HexCoord` | final class (value) | Value Object | One axial address: `q`, `r`, `s = −q − r`; `+`, `-`, `scaled(n)`, `neighbors` (six), `distanceTo`, `rotated(steps)` around the origin; `HexCoord.directions` (the six unit steps). Value equality. Not a Flyweight (D-36) |
| `HexAxis` | final class (value) | — | One line direction across the grid (`step`, a unit `HexCoord`). `HexAxis.q`, `.r`, `.s`; `HexAxis.standard` = all three. Iterators take a list of axes, so an outline can use more or fewer |
| `IHexShapeComponent` | interface | Composite (component); implements `IRotatable` | A set of coordinates: `cells`, `size`, `contains`, `translated(offset)`, `rotated(steps)` |
| `HexCell` | final class | Composite (leaf) | Exactly one coordinate |
| `CompositeShape` | final class | Composite | A shape made of child components; its cells are the union of theirs |
| `ShapeOutlines` | final class (static factory) | — | Ready-made outlines built from `HexCell`s: `hexagon(radius)`, `parallelogram(width, height)`, `triangle(size)`. A hexagon is one outline among several (D-28) |

### 4.4 `board`

| Class | Kind | Pattern | Responsibility |
|---|---|---|---|
| `HexBoard<TCell extends IClonable<TCell>>` | final class | Iterator (aggregate), Prototype | One `IHexShapeComponent` (its outline) plus the cells placed on it. `operator []`, `place`, `remove`, `isEmpty`, `contains`, `emptyCoords`, `cellCount`; rejects coordinates outside the outline. `clone()` clones every cell through its bound. Creates the iterators below over a copy of its cells (D-29) |
| `IHexIterator<T>` | interface | Iterator | `moveNext() → bool`, `current`. Extends Dart's core `Iterator<T>` |
| `AxisLineIterator<TCell>` | final class | Iterator | Walks every line of the outline along each given axis (default `HexAxis.standard`); `current` is one line as `(HexCoord, TCell?)` pairs. On a non-convex outline each unbroken run is its own line |
| `RingIterator<TCell>` | final class | Iterator | Walks the cells at a given distance around a center (distance 1 = neighbors), as `(HexCoord, TCell?)` pairs; skips coordinates outside the outline |
| `IBoardBuilder<TCell extends IClonable<TCell>>` | interface | Builder | `withShape(outline)`, `place(coord, cell)`, `build() → HexBoard<TCell>` |
| `FixedBoardBuilder<TCell>` | final class | Builder | Builds a board fixed in a text layout (renamed from `LayoutBoardBuilder`, D-41): one line per row `r`, whitespace-separated tokens per column `q`; `-` outside, `.` empty, any other token converted by an injected `TCell Function(String)`. File reading lives in adapters (`FileBoardBuilder`, D-30) |

### 4.5 `engine`

| Class | Kind | Pattern | Responsibility |
|---|---|---|---|
| `IGameState<TCell, TState>` | interface | Prototype; implements `IClonable<TState>` | What every state has: `board`, `score` (settable). `TState` is the concrete state type, so `clone()` returns it (D-37) |
| `IGameRules<TCell, TMove, TState extends IGameState<TCell, TState>>` | interface | Strategy | `validate(state, move) → Validation`, `takeTurn(state, move) → TurnResult<TState>`, `evaluate(state) → Outcome` |
| `TurnTemplate<TCell, TMove, TState>` | abstract class | Template Method | `takeTurn`: validate → clone the state → apply → resolve → score → evaluate. `validate`, `apply`, `evaluate` are abstract; `resolve` is a hook that does nothing by default; `score` is a hook (0 by default) that each variant delegates to its `IScoringPolicy`, which lives in `shared` and so can't be imported here. Not overridable by convention only (D-35) |
| `TurnResult<TState>`, `Validation`, `Outcome` | values | — | The new state, its events, the points earned and the outcome; accepted or rejected with a reason; playing, won or lost |
| `IClock`, `MatchTimer` | interface (port), final class | — | `now()`; `MatchTimer` implements `ITimed` with `start`, `pause`, `resume` |
| `GameEngine<TCell, TMove, TState>` | final class | Observer subject, State context, Command client | One per match. Holds the rules, the current state, the match state, the optional `CommandHistory`, the optional `MatchTimer` and the listeners. `start`, `play`, `pause`, `resume`, `undoable` (null when the game has no history), `state` (a clone). Implements `IDomainEventPublisher` |

**`engine/states`** (State, D-32, D-40): `IMatchState<TMove>` only decides transitions: `start`, `beginTurn` (the next state, or null to refuse the move), `endTurn(outcome)`, `pause`, `resume`, `afterUndo` (GameOver → Playing), `allowsUndo`, `refusalReason`. `MenuState` (set up, not started) → `PlayingState` ⇄ `PausedState`; `PlayingState.beginTurn` → `ResolvingState`, whose `endTurn` lands on `PlayingState`, `VictoryState` or `GameOverState`. `GameEngine` does the work (runs the rules, the history, the clock, publishes), stores whatever state the current one returns, receives its first state from whoever assembles the match, and never names a concrete state.

**`engine/commands`** (Command + Memento, D-05): `ICommand` (`execute() → bool`, `undo()`); `MoveCommand` wraps one move and keeps a `StateMemento<TState>` (a clone of the state before it); `CommandHistory` (invoker, implements `IUndoable`; optional `maxDepth`, 1 for Merge).

**`engine/events`** (Observer, D-34): `IDomainEvent`; `IDomainEventListener` (observer, `onEvent`); `IDomainEventPublisher` (subject: `subscribe`, `unsubscribe`). The rules return their events inside `TurnResult`, and the engine publishes them with its own: `MatchStarted`, `MoveRejected`, `StateRestored`, `MatchPaused`, `MatchResumed`, `MatchWon`, `MatchLost`.

**`engine/decorators`** (Decorator, D-33): `GameRulesDecorator` (abstract, forwards every call to the wrapped `IGameRules`); `TimedRulesDecorator` (rejects moves and loses the match once a time limit passes, reading `ITimed`); `BonusMultiplierDecorator` (multiplies a turn's points when a condition on its result holds).

### 4.6 `shared`

| Class | Kind | Pattern | Responsibility |
|---|---|---|---|
| `GameId` | extension type | Value Object | Typed game ID |
| `Piece<TCell>` | final class | Prototype; implements `IRotatable` | A footprint `IHexShapeComponent` plus a fill `TCell`; `cellsAt(anchor)`. Not a node of the shape composite (D-28) |
| `IPieceSource<TPiece>` | interface | Strategy | `next(IRandomSource random) → TPiece` |
| `WeightedPieceSource<TPiece>`, `FixedPieceSource<TPiece>` | final classes | Strategy | Weighted random pick; a fixed list in order |
| `IRandomSource`, `SeededRandom` | interface (port), final class | — | `nextInt(max)`. `SeededRandom` (mulberry32, cited) implements `IRandomSeeded` and `IClonable`, and lives in the game state, so undo and redo replay the same pieces (D-11) |
| `IScoringPolicy<TState>` | interface | Strategy | `pointsFor(before, after, events)` |
| `IProgressModel`, `HighScoreProgress`, `LevelStarsProgress` | interface, final classes | Strategy | `record(saved, result) → Progress`: best score; best stars per level |
| `Progress`, `GameResult` | values | — | What is kept per game; the result of one play |
| `IGameVariantFactory<TCell, TMove, TPiece, TState>` | interface | Abstract Factory | `gameId`, `createPieceSource`, `createScoringPolicy`, `createRules`, `createInitialState(seed)`, `createHistory` (nullable), `createProgressModel`. Config or level data goes to the factory's constructor (D-31) |

### 4.7 Variants

Fit and Sort are designed later (OPEN-03, OPEN-05). Values marked TENTATIVE are constructor parameters waiting for the team (OPEN-12).

| | Lines | Merge |
|---|---|---|
| `TCell` | `Color` | `MergeTile` (implements `IMergeable`) |
| `TMove` | `PlacePiece`: tray slot + anchor | `SlideMove`: one of the six directions |
| `TPiece` | `Piece<Color>` | `MergeTile` |
| `TState` | `LinesState`: board, tray, score, generator | `MergeState`: board, score, generator |
| Config | `LinesConfig`: radius 4, tray of 3, piece catalog (TENTATIVE) | `MergeConfig`: radius 2, target 2048, spawn weights for 2 and 4 (TENTATIVE) |
| Rules | `LinesRules` extends `TurnTemplate`; `resolve` clears every full line found with `AxisLineIterator`; lost when no tray piece fits | `MergeRules<TTile extends IMergeable<TTile>>` extends `TurnTemplate`; `apply` slides and merges, `resolve` spawns a tile; won on the target, lost when no slide changes the board |
| Pieces | `WeightedPieceSource` | `WeightedPieceSource` (2 or 4) |
| Score | `LinesScoring` (cells placed + points per line, TENTATIVE values), wrapped by `BonusMultiplierDecorator` for combos | `MergeScoring` (sum of merged values) |
| History | None | `CommandHistory(maxDepth: 1)` |
| Progress | `HighScoreProgress` | `HighScoreProgress` |
| Factory | `LinesFactory` | `MergeFactory` |
| Events | `PiecePlaced`, `LinesCleared`, `TrayRefilled` | `TilesMerged`, `TileSpawned` |

### 4.8 Assignment names → baseline names

| Assignment | Baseline |
|---|---|
| `TCell`, `TMove`, `TState` | The same, plus `TPiece` |
| `IGameRules` | `IGameRules`, implemented through `TurnTemplate` |
| `TimedRulesDecorator`, `BonusMultiplierDecorator` | The same, over `GameRulesDecorator` |
| `MenuState`, `PlayingState`, `ResolvingState`, `PausedState`, `GameOverState`, `VictoryState` | The same, behind `IMatchState` |
| `IUndoable`, `ITimed`, `IRandomSeeded` | The same, in `capabilities/`, plus `IRotatable` |
| `HexaLinesFactory`, `HexaFitFactory` | `LinesFactory`, `FitFactory`, behind `IGameVariantFactory` |
| `GameServiceFacade` | `BackendFacade` |
| `StartGameUseCase`, `SaveProgressUseCase` | `StartGame`, `SaveResult` |

### 4.9 Type parameters and their bounds (GEN-06)

Each type parameter was checked for a reason it should not be bounded (D-38). The README's Generic Engine section takes its justifications from this table.

| Parameter | Where | Bound | Why |
|---|---|---|---|
| `TCell` | `HexBoard`, `AxisLineIterator`, `RingIterator`, `IBoardBuilder` and its builders, `Piece`, and through them the rules, the engine, the decorators and the factory | `extends IClonable<TCell>` | The board clones its cells for undo, previews and iterators. Immutable cells (`Color`, `MergeTile`) return themselves |
| `TMove` | engine, rules, states, commands, decorators, factory | `extends Object` | Nothing is called on a move: the rules interpret it (Strategy). A nullable move type would let `null` be played |
| `TPiece` | `IPieceSource`, `WeightedPieceSource`, `FixedPieceSource`, factory | `extends Object` | No generic code calls anything on a piece. A `null` piece would be ambiguous with an exhausted source |
| `TState` | engine, rules, `TurnTemplate`, decorators, `MoveCommand`, factory | `extends IGameState<TCell, TState>` | The engine clones states and reads their board and score |
| `TState` | `IGameState<TCell, TState>` itself | none | It names the type `clone()` returns; the users' bounds already enforce the rest |
| `TState` | `StateMemento` | `extends IClonable<TState>` | It calls only `clone()` |
| `TState` | `IScoringPolicy`, `TurnResult` | none | Neither calls anything on the state; concrete policies name their state, and `TurnResult` comes only from bounded rules |
| `TTile` | `MergeRules`, `MergeState`, `MergeConfig`, `MergeScoring`, `TilesMerged`, `TileSpawned` | `extends IMergeable<TTile>` | The rules call `canMergeWith` and `mergeWith`; the other types hold tiles those rules handle |
| `T` | `IClonable`, `IMergeable`, `IRotatable`, `IHexIterator` | none | These interfaces are the bounds; bounding them again is circular. `IMergeable<T>` extends `IClonable<T>`, since Dart has no intersection bounds and a tile must be both |

## 5. Outer layers (outline)

| Layer | Contents |
|---|---|
| Application | `IUseCase<TInput, TOutput>`. `StartGame<TCell, TMove, TState, TLevel>`, the factory's client: loads the level through `ILevelRepository<TLevel>`, creates a `MatchTimer` and a `GameEngine`, subscribes the permanent listeners, returns a `GameSession`. `SaveResult`: gets the `IProgressModel` from the factory and saves through `IProgressRepository`. `SyncLeaderboard`. Ports: `ILevelRepository<TLevel>`, `IProgressRepository`. `GameSession`: a facade that hides `TCell`, `TMove`, `TState` from the screens. `Logged<TInput, TOutput>` (AOP). Only use cases and what they declare live here |
| Interface adapters | `GameController` per screen (also a listener); level repositories (`JsonSource` + `ShapeReader`); state mappers per `gameId`; `SystemClock`; `AudioService`, `AnalyticsListener`, `ResultRecorder`; `BackendFacade` |
| Frameworks | Flutter widgets, `AssetJsonSource`, `HttpJsonSource`, local database |
| Main | Composition root: the only place that names concrete classes. One factory per game; one `StartGame` per game, with its type arguments written out |

## 6. Decisions

| ID | Decision | Why |
|---|---|---|
| D-01 | One generic engine; each variant is an instantiation (`C`, `M`, `S`, `L`) | §2: what is graded is a single engine, not four games |
| D-02 | The turn is a Template Method (`TurnTemplate`) behind the `GameRules` interface | §3.3 Template Method. The interface lets decorators wrap the whole turn (§3.3 Decorator) and keeps the engine depending on an abstraction |
| D-03 | *(Superseded by D-19.)* Composition over inheritance. Inheritance only in `TurnTemplate` (assignment) and `BasicShape` (shared shape behavior) | Team rule |
| D-04 | `GameEngine` is one stateful object per match: Observer subject, State context, Command client | §3.1 defines it as the orchestrator of the whole cycle, including notify |
| D-05 | Undo = Command + Memento. Each move is wrapped in a command that keeps the previous state; `CommandHistory` implements `Undoable`; Lines and Sort have no history, so `engine.undo` is null | §3.3 Command; one command class serves every variant; §3.2 ISP (Lines doesn't implement `IUndoable`) |
| D-06 | States and pieces are immutable; Prototype is "copy with the change"; preview runs the turn on a copy | §3.3 Prototype; undo needs no deep copies |
| D-07 | One factory per variant, created once in `main`; level data passed as `L`; `StartGame` is the factory's client | Clean Architecture (no helper classes in the application layer); GoF: one ConcreteFactory instance |
| D-08 | Stars (`StarPolicy`) are separate from per-move points (`ScoringPolicy`) | Liskov: score decorators make no sense on stars |
| D-09 | Pausing stops time: `MatchTimer`; rules read `Timed` | Fit's stars must not count paused time |
| D-10 | *(Superseded by D-40.)* Statuses depend on `MatchControl`, which the engine implements privately; the move command is private to the engine (proposed, OPEN-11) | DIP; the only public way to play goes through the current status |
| D-11 | Own seeded generator behind `RandomSource`; its state is stored in the game state | §3.6 seeded randomness in tests; undo and replay restore the same pieces |
| D-12 | Menu and Resolving are presentation concerns, not match statuses | The domain must not know about screens or animations |
| D-13 | Progress merge keeps the best result per level, and the backend applies the same rule | Sync conflicts resolve without asking the player |
| D-14 | `HexCoord` is not abstracted; the flexible boundary is between engine and geometry | The assignment fixes the hexagonal board |
| D-15 | The application layer holds only use cases and their ports, inputs and outputs | Clean Architecture (`MatchAssembly` rejected) |
| D-16 | Interfaces take the assignment's `I` prefix (`IGameRules`, `IShape`, `IUndoable`, …), and type parameters take its names: `TCell`, `TMove`, `TState`, plus `TLevel` for level data and `TPiece` for pieces. Replaces the Dart-style names of section 4.1 and most of section 4.6's map; closes OPEN-04 | §3.1 and §3.2 use these names, so the code reads like the assignment at the defense. Team decision, 2026-11-02 ("I prefix on interfaces") |
| D-17 | A piece's footprint is a `CompositeShape` of `CellShape`s, and a level figure (such as a Fit outline) is a `CompositeShape` of regions. The leaves are `CellShape` and `HexagonShape`. Removes `FigureShape` | §3.3 Composite: "piezas como composiciones de celdas y figuras de nivel como composiciones de regiones" (pieces as compositions of cells, level figures as compositions of regions). Team decision, 2026-11-02 ("Composite of cells; drop FigureShape") |
| D-18 | `Direction` is not public: `HexCoord.neighbors` returns the six adjacent coordinates, and `HexBoard` walks the board through `neighbors`, `axisLines` and `ring`. Removes `Direction` and `HexBoard.line` | §3.3 Iterator: walk the board by axes, rings or neighbors "sin exponer su representación interna" (without exposing its internal representation). Team decision, 2026-11-02 ("I do not think you have to use directions") |
| D-19 | Every shape implements `IShape` directly. Inheritance remains only in `TurnTemplate`, which each variant's rules extend. Removes `BasicShape`; supersedes D-03 | Team rule: composition over inheritance. §3.3 asks for an abstract class only for Template Method, and the class diagram (§4) still shows an inheritance relation through `TurnTemplate`. Team decision, 2026-11-02 (delete `BasicShape`) |
| D-20 | The domain is the pure Dart package `packages/domain` (Dart SDK 3.11 or later), with the folders `geometry`, `engine` and `shared` | §3.4: entities are independent of any framework or external library (ARC-02). Team decision, 2026-11-02 (`packages/domain`) |
| D-21 | Diagrams are written in Mermaid: `.mmd` sources in `/docs`, exported as images for the README. Accepted limits: generics are written in the class name instead of UML template boxes, bounds aren't drawn (the README's Generic Engine section explains them, GEN-06), and each class gets one stereotype. Closes OPEN-08 | §4 asks for draw.io, PlantUML, Lucidchart or an equivalent tool, with an editable source; Mermaid isn't named. Team decision, 2026-11-02 ("Mermaid for all three"), taken after reviewing these limits |
| D-22 | Decisions are recorded only as rows of this section, which is append-only: a replaced row gets a "Superseded by" marker and is never otherwise edited. No ADR files. Replaces rule 4 of section 1 | The assignment doesn't ask for ADRs, and one table keeps every decision in one place. Team decision, 2026-11-02 ("Decisions table only") |
| D-23 | The domain folders sit directly under `lib/` (`lib/geometry`, `lib/engine`, `lib/shared`), and `test/` mirrors them. Removes Dart's `lib/src/` level | Removes a folder level the assignment doesn't need. Tradeoff: Dart treats every file outside `lib/src/` as the package's public API, so the outer layers can import any domain file without a lint warning. Team decision, 2026-11-02 ("Package shell, flat folders") |
| D-24 | Every type parameter is `T` plus its role, not only the engine's: `IUseCase<TInput, TOutput>` and `Logged<TInput, TOutput>`. Replaces `IUseCase<I, O>` and `Logged<I, O>` | §3.1 names its type parameters this way (`TCell`, `TMove`, `TState`, `TPiece`), and a single `I` would read like the interface prefix of D-16. Team decision, 2026-11-02 ("T + role everywhere") |
| D-25 | Four variants: Hexa Merge is back in scope. Lines and Merge are implemented first. Replaces the scope's "Merge is dropped"; closes OPEN-01 | §1, §2, §5.1, §8 require four. Team decision, 2026-11-04 ("As a team we decided to do all 4 to have a more robust defence") |
| D-26 | Boards, stacks and game states are mutable; whatever must be copied implements `IClonable<T>` (Prototype). Supersedes D-06; removes `withCell`, `without` and the states' `copyWith` | §3.3 Prototype: "clonado de piezas y de estados de tablero para rotaciones, previsualización y deshacer". Team decision, 2026-11-04 ("Mutable + IClonable") |
| D-27 | Folder layout `contracts`, `capabilities`, `geometry`, `board`, `engine`, `shared`, `variants/<name>` (section 4.1). Bounds go in `contracts` (`IClonable`, `IMergeable`); ISP capabilities in `capabilities` (`IUndoable`, `ITimed`, `IRandomSeeded`, `IRotatable`). Replaces D-20's folder list; D-23's flat `lib/` stays; closes OPEN-10 | §3.1 bounded generics, §3.2 ISP. Team decision, 2026-11-04 ("Layered folders") |
| D-28 | Composite: `IHexShapeComponent`, leaf `HexCell`, `CompositeShape`; `ShapeOutlines` builds hexagons, parallelograms and triangles. A `Piece` has a footprint and is not a node. Replaces `IShape`, `CellShape`, `HexagonShape` (D-17's names) | §3.3 Composite. Team request, 2026-11-04 (point 5: leaves are cells, shapes "other than hexagons") |
| D-29 | Iterator: `IHexIterator<T>` objects (`AxisLineIterator`, `RingIterator`) created by `HexBoard` over a copy of its cells; the axes are a parameter (`HexAxis`, default `HexAxis.standard`). Supersedes D-18; removes `HexBoard.neighbors`, `axisLines`, `ring` | §3.3 Iterator. Team request, 2026-11-04 (point 10) |
| D-30 | *(Superseded in part by D-41.)* Builder: `IBoardBuilder<TCell>` with `ShapeBoardBuilder` and `LayoutBoardBuilder` in the domain; `FileBoardBuilder` reads files in adapters. Replaces `HexBoardBuilder`; Fit's and Sort's level builders wait for those variants | §3.3 Builder; hard rule 1 (no `dart:io` in the domain). Team request, 2026-11-04 (point 2) |
| D-31 | Abstract Factory `IGameVariantFactory<TCell, TMove, TPiece, TState>`; config or level data goes to the factory's constructor. Replaces `IVariantFactory<TCell, TMove, TState, TLevel>` and D-07's "level data passed as L" | §3.3 Abstract Factory. Team request, 2026-11-04 (point 1) |
| D-32 | State: `IMatchState<TMove>` with all six of the assignment's states in the domain; `MenuState` means set up but not started, `ResolvingState` rejects moves while the rules run. Supersedes D-12; closes OPEN-09; replaces `IMatchStatus`, `PlayingStatus`, `PausedStatus`, `FinishedStatus` | §3.3 State names the six. Member, 2026-11-04 ("the states must exist. Use whichever option makes sense and is denfendable") |
| D-33 | Decorator: abstract `GameRulesDecorator`; `TimedRulesDecorator` and `BonusMultiplierDecorator` wrap `IGameRules`. Amends D-19: inheritance in `TurnTemplate` and `GameRulesDecorator` only. Replaces `TimedRules`, `ComboMultiplier`, `StreakBonus` | §3.3 Decorator names both. Team decision, 2026-11-04 ("Allow it") |
| D-34 | Observer: `IDomainEvent`, `IDomainEventListener` (observer), `IDomainEventPublisher` (subject, implemented by `GameEngine`). Rules stay pure and return their events in `TurnResult`; the engine publishes. Replaces `IGameEvent`, `IGameEventListener`; renames `Step` to `TurnResult` | §3.3 Observer. Team request, 2026-11-04 (point 13: evaluate engine or rules) |
| D-35 | `TurnTemplate.takeTurn` carries no `@nonVirtual`: that annotation comes from `package:meta`. The fixed order is documented instead | D-20 and ARC-02: no packages in the domain. Review finding, 2026-11-03 |
| D-36 | No Flyweight for `HexCoord`. A board has 19 to 61 cells and a coordinate is two integers, so sharing instances saves a few kilobytes while adding a cache and a factory everyone must use instead of the constructor | Team request, 2026-11-04 (point 4: "analyze if it's necessary and if the contribution is substantial") |
| D-37 | *(Superseded in part by D-38.)* Bounds: `TCell extends Object`; `IGameState<TCell, TState>` implements `IClonable<TState>`, and the engine requires `TState extends IGameState<TCell, TState>` because `StateMemento` clones states; `MergeRules<TTile extends IMergeable<TTile>>`. Closes OPEN-06 | GEN-06: a bound only where the code needs the capability. Team request, 2026-11-04 (point 14) |
| D-38 | Bounds re-checked by asking why a parameter should not be bounded (section 4.9): `TCell extends IClonable<TCell>`, `TMove extends Object`, `TPiece extends Object`, and `IMergeable<T>` extends `IClonable<T>`. Supersedes D-37's `TCell extends Object`; removes the runtime `is IClonable` checks and casts in `HexBoard.clone` and `Piece.clone` | GEN-06, S14. Found by the extensibility review, 2026-11-04; member, 2026-11-04 ("The usage of bounded is crucial for exactly this type of cases, check other classes and asses why there shouldn't be one rather than why there should") |
| D-39 | *(Superseded in part by D-40.)* The engine switches the match state before publishing a turn's events. `IMatchControl.playMove` and `redoMove` take a `landOn(outcome)` callback from the state and return the state they landed on, replacing `Outcome playMove(move)` and `Outcome? redoMove()`. Redo runs inside `ResolvingState` like play. While the engine publishes, any action a listener requests is refused without a new `MoveRejected`, so a rejection can't start an endless chain | Review of commit b0595f9, 2026-11-04: a redo let a listener start a nested move, and a throwing listener left a won match in playing. Team decision, 2026-11-04 ("Callback (as written)") |
| D-40 | State: the states only decide transitions (`beginTurn`, `endTurn`, `pause`, `resume`, `start`, `allowsUndo`, `refusalReason`); `GameEngine` does the work, stores the state each transition returns, is given its first state, and names no concrete state. Removes `IMatchControl` and the engine's private control class; supersedes D-10 and the `IMatchControl` part of D-39 (state before events and refused nested calls stay) | §3.3 State: the context delegates and the states decide. Member, 2026-11-04: "a state never calls the inside of it's parent object, quite the opposite" and "The engine cannot be the one inserting it's own's states"; approved ("Yes on 1") |
| D-41 | Builders: removes `ShapeBoardBuilder` and the factories' `createBoardBuilder`, since Lines and Merge build an empty outline that a plain `HexBoard` covers; renames `LayoutBoardBuilder` to `FixedBoardBuilder`. The level builders §3.3 describes come with Fit and Sort. Until then `IBoardBuilder` has one implementation (S19 asks for two). Supersedes D-30 in part | §3.3 Builder places it on Fit and Sort levels. Member, 2026-11-04: "I do not see the usage of ShapeBoardBuilde as you have given 0 examples"; approved ("yes on 3"; name "FixedBoardBuilder or FileBoardBuilder", `FileBoardBuilder` being the adapters' file reader) |

## 7. Open items

| ID | Question |
|---|---|
| OPEN-01 | **Closed by D-25.** Variant count. The assignment text requires four variants, Merge included (§1, §2, §5.1, and §8: "con las cuatro variantes"). The team works with three. Get the reduction confirmed by the teacher in writing |
| OPEN-02 | `ApplyMoveUseCase` and `UndoMoveUseCase`. §3.4 names them, and §3.5's AOP example intercepts `ApplyMoveUseCase.execute()`. Today moves and undo go through `GameSession` → `GameEngine`. Decide how `GameSession` relates to these use cases |
| OPEN-03 | Sort hasn't been reviewed: `ColorStack`, cascade transfer, 10-chip goals, at least 10 levels, defeat when the board is full, its progress model |
| OPEN-04 | **Closed by D-16.** Interface names: the assignment's `I` prefix or Dart style. Team decision |
| OPEN-05 | Fit's pieces. §3.1 lists "fixed list per level" as a piece source, but the baseline passes the level's pieces straight to `FitLevelBuilder`. Decide whether Fit gets its pieces through an `IPieceSource`, as the assignment suggests Review finding, 2026-11-04: `FixedPieceSource` keeps its position outside the game state, so undo wouldn't rewind it; Fit's design must keep the position in the state or rebuild the source from it |
| OPEN-06 | **Closed by D-37.** Bounded generics. The proposed bounds, from the first domain code, are `TCell extends Object` (a cell is never null; an empty cell is a missing entry in the board) and `TState extends IGameState<TCell>`. §3.1 asks for bounds where the engine needs capabilities of the content, and its example (`IMergeable`) left with Merge. Decide whether these bounds are enough, and write their justification (GEN-06) |
| OPEN-07 | Level file format: one generic schema with a section per `gameId`, shared with the backend (§5.2) |
| OPEN-08 | **Closed by D-21.** Diagram tool. §4 asks for draw.io, PlantUML, Lucidchart or equivalent, with editable sources in `/docs`. Mermaid isn't listed |
| OPEN-09 | **Closed by D-32.** State names. §3.3 lists Menu, Playing, Resolving, Paused, GameOver and Victory. The baseline keeps Playing, Paused and Finished in the domain and puts Menu and Resolving in presentation (D-12). Confirm this is acceptable, or add a presentation-level State for the screen |
| OPEN-10 | **Closed by D-27.** `IRandomSeeded` (§3.2) isn't placed yet. Lines and Sort are seeded; decide whether it's a capability, like `IUndoable`, that exposes the seed |
| OPEN-11 | Confirm D-10's simplification (the `TurnReceiver` interface removed; the move command private to the engine), proposed on 2026-11-02 |
| OPEN-12 | Values the assignment leaves to the team (§5.1.6): Lines' points per cell and per line, its combo multiplier, its piece catalog and weights; Merge's spawn weights for 2 and 4. The code takes them as constructor parameters with TENTATIVE defaults |
