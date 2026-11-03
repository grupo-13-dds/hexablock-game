# HexaBlock Suite — Design Baseline

> **Status:** draft v0, 2026-11-02, for the team to review. Once the three of you agree on it, freeze it and change it only as described in section 1.
>
> **Last change:** 2026-11-03, statuses of AI-01, DOC-01, DOC-02, TST-08 and REP-01 to Partial (no new decisions). Before that: 2026-11-02, decisions D-16 to D-24.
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
| Variants | Hexa Lines, Hexa Fit, Hexa Sort. Hexa Merge is dropped: see OPEN-01 |
| App | Flutter / Dart. The domain is a pure Dart package with no framework or library dependencies |
| Backend | NestJS, in a separate repository |
| Team | 3 members |
| Due date | Monday 2026-12-14 |

## 3. Requirements checklist

Status values: **Designed** (described in sections 4–5), **Partial**, **Open** (see section 7), **Not started**.

### 3.1 Generic engine and extensibility (§3.1)

| ID | Requirement | Where | Status |
|---|---|---|---|
| GEN-01 | `HexBoard<TCell>`: axial coordinates, configurable shape, neighbors, axis walks, rotation; one class reused by every variant | `HexBoard<TCell>`, `IShape`, `HexCoord` | Designed |
| GEN-02 | `IGameRules<TCell, TMove, TState>`: valid moves, apply, resolve, end condition; one implementation per variant | `IGameRules<TCell, TMove, TState>`, `TurnTemplate` | Designed |
| GEN-03 | `GameEngine<TCell, TMove, TState>`: orchestrates initialize → receive move → validate → apply → resolve → evaluate → notify; independent of the variant and of the UI framework | `GameEngine<TCell, TMove, TState>` | Designed |
| GEN-04 | `IPieceSource<TPiece>`: seeded random generator, fixed list per level | `IPieceSource<TPiece>`, `WeightedPieceSource<TPiece>` | Partial (OPEN-05) |
| GEN-05 | `IScoringPolicy<TState>` and `IProgressModel`, interchangeable | `IScoringPolicy<TState>`, `IStarPolicy<TState>`, `IProgressModel` | Designed |
| GEN-06 | Bounded generics where the engine needs capabilities of the content; the README justifies each bound | `TCell extends Object`, `TState extends IGameState<TCell>` | Open (OPEN-06) |
| GEN-07 | `docs/EXTENSIBILITY.md`: which files to create and which not to touch for a 5th variant, with real class names | — | Not started |
| GEN-08 | At the defense, a small rule change (board size, scoring policy, piece shape) stays in new classes or configuration | `LinesConfig`, scoring decorators, `PieceCatalog`, `IShape` | Designed |

### 3.2 SOLID (§3.2)

| ID | Requirement | Candidate examples | Status |
|---|---|---|---|
| SOL-01 | The README documents each principle with a concrete example from the code: class or module, and why | SRP: geometry vs. rules vs. rendering vs. repositories. OCP: a new variant is a new factory. LSP: any `IGameRules` works in `GameEngine`, with no variant conditionals. ISP: `IUndoable`, `ITimed`, `IRandomSeeded`; Lines has no `IUndoable`. DIP: use cases depend on ports | Not started |

### 3.3 Design patterns (§3.3)

Strategy and Abstract Factory are mandatory. The assignment also says where it expects each of the others. Every pattern needs a justification, a representative code snippet and a README entry (PAT-15).

| ID | Pattern | Assignment's placement | Where | Status |
|---|---|---|---|---|
| PAT-01 | Abstract Factory | One factory per variant: rules, piece source, scoring, board shape | `IVariantFactory<TCell, TMove, TState, TLevel>`; `LinesFactory`, `FitFactory`, `SortFactory` | Designed |
| PAT-02 | Builder | Fit and Sort levels from JSON/YAML | `FitLevelBuilder`, `SortLevelBuilder`, `IBoardBuilder<TCell>`; the director is the level reader (adapters) | Designed |
| PAT-03 | Singleton, or single-scope DI | AudioManager, SessionManager | `main` creates one instance of each service and injects it | Designed (outline) |
| PAT-04 | Prototype | Clone pieces and board states for rotation, preview, undo | Copy-with operations on immutable objects: `Piece.rotated`, `IShape.rotated` / `translated`, `HexBoard.withCell`, each state's `copyWith`, `GameEngine.preview`; `PieceCatalog` as prototype manager | Designed |
| PAT-05 | Composite | Pieces as compositions of cells; level figures as compositions of regions | `IShape` (component); `CellShape`, `HexagonShape` (leaves); `CompositeShape`. A piece is a composite of cells; a level figure, a composite of regions (D-17) | Designed |
| PAT-06 | Decorator | Add behavior to rules at runtime (`TimedRulesDecorator`, `BonusMultiplierDecorator`) | `TimedRules` wraps `IGameRules`; `ComboMultiplier`, `StreakBonus` wrap `IScoringPolicy` | Designed |
| PAT-07 | Adapter | Wrap external database, analytics and network libraries | `HttpJsonSource`, the local-storage `IProgressRepository`, the audio library behind `IGameEventListener` | Designed (outline) |
| PAT-08 | Facade | Simplified interface to audio, persistence or network | `GameSession` (over the engine, for the screens); `BackendFacade` (HTTP client, token, retries) | Designed (outline) |
| PAT-09 | Strategy | Rules, scoring and piece source swappable at runtime | `IGameRules`, `IScoringPolicy`, `IStarPolicy`, `IPieceSource`, `IProgressModel` | Designed |
| PAT-10 | Observer | Notify UI, scoring, audio, analytics on events (LineCleared, StackMerged, GameOver) | Subject `GameEngine`; `IGameEventListener`; `IGameEvent` | Designed |
| PAT-11 | Command | Each move as a Command, for history, undo and redo | `ICommand`, the engine's private move command, `CommandHistory` | Designed |
| PAT-12 | State | Match lifecycle: Menu, Playing, Resolving, Paused, GameOver, Victory | `IMatchStatus<TMove>`: Playing, Paused, Finished (won or lost); Menu and Resolving live in presentation (D-12) | Designed (OPEN-09) |
| PAT-13 | Template Method | Turn skeleton (validate, apply, resolve, evaluate) in an abstract class | `TurnTemplate.takeTurn` | Designed |
| PAT-14 | Iterator | Walk the board by axes, rings, neighbors without exposing its representation | `HexBoard.neighbors`, `axisLines`, `ring` (D-18) | Designed |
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
| TST-01 | Unit tests per entity and use case; rule tests per variant (lines on 3 axes, exact coverage, cascade) | Not started |
| TST-02 | The generic engine tested with a test-double cell type | Not started |
| TST-03 | Mocks or stubs for repositories, network and the seeded generator | Not started |
| TST-04 | AAA structure; names `should_[expected]_when_[condition]`; test behavior, not implementation | Not started |
| TST-05 | Integration: use cases with in-memory repositories; save and restore progress end to end, per variant | Not started |
| TST-06 | Widget tests: rendering, interaction, navigation (home, game select, level select, match, victory, defeat) | Not started |
| TST-07 | Contract tests with Pact (recommended) | Not started |
| TST-08 | Tests run in CI on every pull request | Partial (CI runs on every pull request; no tests yet) |

### 3.7 Diagrams (§4)

| ID | Requirement | Status |
|---|---|---|
| DIA-01 | Class diagram: main classes, generics in UML template notation and how each variant instantiates them, every relationship kind, the layer of each class, the patterns | Not started |
| DIA-02 | Layer diagram (same deliverable as ARC-06) | Not started |
| DIA-03 | Extensibility diagram: engine at the center, variants as extensions, extension points highlighted; accompanies `EXTENSIBILITY.md` | Not started |
| DIA-04 | Each diagram as a high-resolution image in the README plus an editable source (`.drawio`, `.puml`, …) in `/docs` | Not started (Mermaid, D-21) |

### 3.8 App features (§5.1)

| ID | Requirement | Status |
|---|---|---|
| APP-01 | Home screen: suite name, settings, game selector | Not started |
| APP-02 | Level selection for Fit and Sort, with a progress indicator and locked levels | Not started |
| APP-03 | One working generic engine shared by all variants | Designed |
| APP-04 | Lines (and, per the text, Merge) fully playable in endless mode, with high score | Not started (OPEN-01 for Merge) |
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
| AI-02 | Cite non-trivial algorithms or explanations that came from AI or third parties (for example the mulberry32 generator) | Not started |
| DEL-01 | A working Android (or iOS) build published as a GitHub release | Not started |

## 4. Domain design

### 4.1 Packages and their dependencies

`geometry` ← `engine` ← `shared` ← `lines`, `fit`, `sort`

- The domain is the pure Dart package `packages/domain`. `geometry`, `engine` and `shared` are folders in it (D-20).
- `geometry` imports nothing. `engine` imports `geometry`. `shared` imports `geometry` and `engine`. Each variant imports those three and never another variant.
- Nothing in the domain imports Flutter, `dart:io`, HTTP or JSON.
- Interfaces take the assignment's `I` prefix, and type parameters its names: `TCell`, `TMove`, `TState`, plus `TLevel` for level data and `TPiece` for pieces (D-16). Every other type parameter is also `T` plus its role (D-24). Section 4.6 lists the names that still differ from the assignment's.

### 4.2 `geometry`

| Class | Kind | Pattern | Responsibility |
|---|---|---|---|
| `HexCoord` | final class (value) | Value Object | One axial address: `q`, `r`, `s = −q − r`; `+`, `neighbors` (the six adjacent coordinates), `distanceTo`, `rotate60`; value equality so it can be a `Map` key |
| `IShape` | interface | Composite (component), Prototype | A set of coordinates: `cells`, `contains`, `translated`, `rotated` |
| `HexagonShape`, `CellShape` | final classes | Composite (leaves) | A hexagon of radius r; a single cell |
| `CompositeShape` | final class | Composite | A shape made of shapes; transforms each part through `IShape`. A piece is a composite of `CellShape`s; a level figure (such as a Fit outline), a composite of regions (D-17) |
| `HexBoard<TCell>` | final class | Iterator (aggregate), Prototype | One `IShape` plus a `Map<HexCoord, TCell>`. `get`, `isEmpty`; `withCell` and `without` return a new board. Creates the walks: `neighbors`, `axisLines`, `ring` |
| `IBoardBuilder<TCell>`, `HexBoardBuilder<TCell>` | interface, final class | Builder | `withShape`, `place`, `build`; rejects cells outside the shape |

### 4.3 `engine`

| Class | Kind | Pattern | Responsibility |
|---|---|---|---|
| `IGameState<TCell>` | interface | — | What every state has: its board |
| `IGameRules<TCell, TMove, TState extends IGameState<TCell>>` | interface | Strategy | `takeTurn(state, move) → Step<TState>`, `evaluate(state) → Outcome`. What the engine and the rule decorators depend on |
| `TurnTemplate<TCell, TMove, TState>` | abstract class | Template Method | `takeTurn` (`@nonVirtual`): validate → apply → resolve → evaluate. `validate`, `apply` and `evaluate` are abstract; `resolve` is a hook that does nothing by default |
| `Step<TState>`, `Validation`, `Outcome` | values | — | New state + events; accepted, or rejected with a reason; playing, won or lost |
| `IGameEvent`, `IGameEventListener` | interfaces | Observer | An event carries its own data (push model); `on(event)` |
| `MoveRejected`, `StateRestored`, `MatchPaused`, `MatchResumed`, `Victory`, `GameOver` | final classes | Observer messages | The events the engine itself emits |
| `GameEngine<TCell, TMove, TState>` | final class | Observer subject, State context, Command client | One per match. Holds the rules, state, status, history, timer and listeners. `play`, `pause`, `resume`, `preview`, `undo` (nullable), `snapshot`, `subscribe`, `unsubscribe` |
| `IMatchStatus<TMove>` | interface | State | `name`; `play`, `pause`, `resume`, `undo`, `redo`, each returning the next status |
| `PlayingStatus`, `PausedStatus`, `FinishedStatus` | final classes | State | `FinishedStatus` holds the outcome (won or lost) |
| `IMatchControl<TMove>` | interface | DIP for the statuses | What a status may ask of the match: `playMove`, `outcome`, `undoMove`, `redoMove`, `stopClock`, `startClock`, `announce`. Implemented by a private adapter inside the engine (D-10) |
| `ICommand` | interface | Command | `execute() → bool` (false if the move was rejected), `undo()` |
| The engine's private move command | final class | ConcreteCommand + Memento | Wraps one move and keeps the state from before it; `undo` restores that state |
| `CommandHistory` | final class | Invoker; implements `IUndoable` | Done and undone stacks; `run`, `undo`, `redo`; optional maximum depth |
| `IUndoable` | interface | ISP capability, Extension Object | `canUndo`, `canRedo`, `undo`, `redo`. Only games with a history have one |
| `ITimed` | interface | ISP capability | Elapsed playing time |
| `MatchTimer` | final class | — | Implements `ITimed`; `pause`, `resume`; built on `IClock` |
| `IClock` | interface | Port | `now()`; injected so time can be controlled in tests |
| `MatchSnapshot<TState>` | final class (value) | Memento | State + status + elapsed time, to save a match in progress |

### 4.4 `shared`

| Class | Kind | Pattern | Responsibility |
|---|---|---|---|
| `GameId`, `LevelId`, `PieceId` | extension types | Value Object | Typed IDs |
| `Color` | enum | — | Cell colors for Lines and Sort |
| `Piece<TCell>` | final class | Prototype | A footprint `IShape` plus a fill `TCell`; `rotated(n)`; `at(anchor)` |
| `PiecePlacer<TCell>` | final class | Rule component reused by composition | `canPlace(board, piece, anchor)`, `place(...)` |
| `IPieceSource<TPiece>` | interface | Strategy | `next(random)` |
| `WeightedPieceSource<TPiece>`, `Weighted<TPiece>` | final classes | Strategy | Weighted random pick (roulette wheel) |
| `PieceCatalog` | final class | Prototype manager | The pieces a game can deal, with their weights |
| `IRandomSource` | interface | Port | `nextInt(max)`, `snapshot()` |
| `SeededRandom` | final class | — | Own generator (mulberry32, cited). Its state is stored in the game state, so undo and replay are deterministic |
| `IScoringPolicy<TState>` | interface | Strategy | Points earned by one move: `pointsFor(step)` |
| `ComboMultiplier`, `StreakBonus` | final classes | Decorator | Wrap an `IScoringPolicy` |
| `IStarPolicy<TState>`, `StarThresholds` | interface, value | Strategy | Stars for a finished play; a level's limits for 1, 2 and 3 stars |
| `IProgressModel` | interface | Strategy | `record(saved, result)`; `merge(a, b)` keeps the best per level |
| `Progress`, `LevelRecord`, `GameResult` | values | — | What is kept per level; the result of one play |
| `TimedRules<TCell, TMove, TState>` | final class | Decorator | Wraps any `IGameRules` to add a time limit |
| `IVariantFactory<TCell, TMove, TState, TLevel>` | interface | Abstract Factory | `gameId`; `createRules(ITimed time)`; `createInitialState(TLevel level, int seed)`; `createHistory() → CommandHistory?`; `createProgressModel()` |
| `LevelError` | exception | — | An invalid level definition |

### 4.5 Variants

The Sort column hasn't been reviewed yet (OPEN-03).

| | Lines | Fit | Sort |
|---|---|---|---|
| `TCell` | `Color` | `PieceId` | `ColorStack` |
| `TMove` | `PlacePiece` | `FitMove`: place, remove, rotate | `PlaceStack` |
| `TState` | `LinesState`: board, tray, score, streak, generator state | `FitState`: board, pieces, placements, moves, star thresholds | `SortState` |
| `TLevel` (level data) | `LinesConfig`: radius, tray size | `FitLevel`: outline, pieces, star thresholds | Sort's level type |
| Rules | `LinesRules` extends `TurnTemplate`; `resolve` clears full lines | `FitRules` extends `TurnTemplate`; no `resolve` | `SortRules`; `resolve` runs the cascade |
| Pieces | `WeightedPieceSource` | The level's fixed list (OPEN-05) | `RandomStackSource` |
| Score | `LinesScoring` + `ComboMultiplier` + `StreakBonus` | `FitStarPolicy` (reads `ITimed`) | `SortScoring` |
| History | None | Unlimited | None |
| Progress | `HighScoreProgress` | `LevelStarsProgress` | Levels |
| Factory | `LinesFactory` | `FitFactory` | `SortFactory` |
| Events | `PiecePlaced`, `LinesCleared`, `TrayRefilled` | Piece placed, removed, rotated | `StackMerged`, … |

### 4.6 Assignment names → baseline names

Since D-16 the baseline uses the assignment's interface names and type parameters. This table lists only the names that differ, or that the baseline extends.

| Assignment | Baseline |
|---|---|
| `TCell`, `TMove`, `TState` | The same, plus `TLevel` for level data and `TPiece` for pieces |
| `Piece` | `Piece<TCell>` |
| `IGameRules` | `IGameRules`, implemented through `TurnTemplate` |
| `IScoringPolicy<TState>` | `IScoringPolicy<TState>`, plus `IStarPolicy<TState>` for stars |
| `IUndoable`, `ITimed`, `IRandomSeeded` | `IUndoable`, `ITimed`; `IRandomSeeded` is OPEN-10 |
| `HexaLinesFactory`, `HexaFitFactory` | `LinesFactory`, `FitFactory` |
| `TimedRulesDecorator`, `BonusMultiplierDecorator` | `TimedRules`; `ComboMultiplier`, `StreakBonus` |
| `PlayingState`, `PausedState`, `GameOverState`, `VictoryState` | `PlayingStatus`, `PausedStatus`, `FinishedStatus` (lost or won) |
| `GameServiceFacade` | `BackendFacade` |
| `StartGameUseCase`, `SaveProgressUseCase` | `StartGame`, `SaveResult` |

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
| D-10 | Statuses depend on `MatchControl`, which the engine implements privately; the move command is private to the engine (proposed, OPEN-11) | DIP; the only public way to play goes through the current status |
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

## 7. Open items

| ID | Question |
|---|---|
| OPEN-01 | Variant count. The assignment text requires four variants, Merge included (§1, §2, §5.1, and §8: "con las cuatro variantes"). The team works with three. Get the reduction confirmed by the teacher in writing |
| OPEN-02 | `ApplyMoveUseCase` and `UndoMoveUseCase`. §3.4 names them, and §3.5's AOP example intercepts `ApplyMoveUseCase.execute()`. Today moves and undo go through `GameSession` → `GameEngine`. Decide how `GameSession` relates to these use cases |
| OPEN-03 | Sort hasn't been reviewed: `ColorStack`, cascade transfer, 10-chip goals, at least 10 levels, defeat when the board is full, its progress model |
| OPEN-04 | **Closed by D-16.** Interface names: the assignment's `I` prefix or Dart style. Team decision |
| OPEN-05 | Fit's pieces. §3.1 lists "fixed list per level" as a piece source, but the baseline passes the level's pieces straight to `FitLevelBuilder`. Decide whether Fit gets its pieces through an `IPieceSource`, as the assignment suggests |
| OPEN-06 | Bounded generics. The proposed bounds, from the first domain code, are `TCell extends Object` (a cell is never null; an empty cell is a missing entry in the board) and `TState extends IGameState<TCell>`. §3.1 asks for bounds where the engine needs capabilities of the content, and its example (`IMergeable`) left with Merge. Decide whether these bounds are enough, and write their justification (GEN-06) |
| OPEN-07 | Level file format: one generic schema with a section per `gameId`, shared with the backend (§5.2) |
| OPEN-08 | **Closed by D-21.** Diagram tool. §4 asks for draw.io, PlantUML, Lucidchart or equivalent, with editable sources in `/docs`. Mermaid isn't listed |
| OPEN-09 | State names. §3.3 lists Menu, Playing, Resolving, Paused, GameOver and Victory. The baseline keeps Playing, Paused and Finished in the domain and puts Menu and Resolving in presentation (D-12). Confirm this is acceptable, or add a presentation-level State for the screen |
| OPEN-10 | `IRandomSeeded` (§3.2) isn't placed yet. Lines and Sort are seeded; decide whether it's a capability, like `IUndoable`, that exposes the seed |
| OPEN-11 | Confirm D-10's simplification (the `TurnReceiver` interface removed; the move command private to the engine), proposed on 2026-11-02 |
