# HexaBlock Suite: requirements checklist

One row per requirement of the assignment ("Proyecto Semestral HexaBlock Suite", v1.0, 2026-10-23); "§" refers to its sections. The code, the class diagram and the README describe the design; this file only tracks what is done.

Status values: **Done**, **Designed** (agreed, not yet coded), **Partial**, **Open** (see the open questions below), **Not started**. Update a row in the same commit as the change that moves it.

## Generic engine and extensibility (§3.1)

| ID | Requirement | Status |
|---|---|---|
| GEN-01 | `HexBoard<TCell>`: axial coordinates, configurable shape, neighbors, axis walks, rotation; one class reused by every variant | Done (domain code and tests; the class is `Board<TCell>`, which holds `ICoord` and is given an `IGridGeometry`, hexagonal for every variant) |
| GEN-02 | `IGameRules<TCell, TMove, TState>`: valid moves, apply, resolve, end condition; one implementation per variant | Done (domain code and tests) |
| GEN-03 | `GameEngine<TCell, TMove, TState>`: orchestrates initialize → receive move → validate → apply → resolve → evaluate → notify; independent of the variant and of the UI framework | Done (domain code and tests; since 2026-11-23 the work is split: `GameEngine` owns the board (validate, apply, resolve and evaluate run through its rules, and it commits each turn), and a session (`GameSession`, or `UndoableGameSession` with undo) receives the moves and notifies. Both are given ready-made parts by whoever assembles the match, never the factory; the outer layers see the session as `IGameSession`) |
| GEN-04 | `IPieceSource<TPiece>`: seeded random generator, fixed list per level | Done (domain code and tests) |
| GEN-05 | `IScoringPolicy<TState>` and `IProgressModel`, interchangeable | Done (domain code and tests) |
| GEN-06 | Bounded generics where the engine needs capabilities of the content; the README justifies each bound | Done (bounds justified in the README's Generic Engine section, including the factory's `TSession extends IGameSession<TCell, TMove, TState>`, added on 2026-11-23) |
| GEN-07 | `docs/EXTENSIBILITY.md`: which files to create and which not to touch for a 5th variant, with real class names | Partial (`docs/EXTENSIBILITY.md` aligned with the domain code on 2026-11-13, and its factory and assembly steps again on 2026-11-23 for the two sessions, with a table of what a variant cannot add without editing the engine, with an acceptance checklist that a fifth variant changes no engine file; steps for use cases, screens and `main` are planned; not yet tried on a throwaway variant) |
| GEN-08 | At the defense, a small rule change (board size, scoring policy, piece shape) stays in new classes or configuration | Designed (board size is a builder parameter; scoring and piece sources are swappable Strategies) |

## SOLID (§3.2)

| ID | Requirement | Status |
|---|---|---|
| SOL-01 | The README documents each principle with a concrete example from the code: class or module, and why | Partial (five principles documented with domain examples and their trade-offs, including the concrete sessions' public `IMatchContext` members under ISP, and §3.2's example holding by type since 2026-11-23 (Lines' `GameSession` does not implement `IUndoable`; only `UndoableGameSession` does), plus the two sessions' repeated match code as a recorded duplication, with a table of every accepted trade-off at the end of the SOLID section; DIP also shown in the use cases, which take `IUndoable`, `IPausable`, the factory interface and the `IProgressRepository` port) |

## Design patterns (§3.3)

| ID | Requirement | Status |
|---|---|---|
| PAT-01 | Abstract Factory: One factory per variant: rules, piece source, scoring, board shape | Done (domain code and tests; since 2026-11-23 the family also includes the session, `TSession` from `createSession`, which replaced `createHistory`; the start code builds the board and the piece source and hands them to `createInitialState(board, pieces, random)`, so every product has a caller) |
| PAT-02 | Builder: Fit and Sort levels from JSON/YAML | Partial (`IBoardBuilder` with `RadialBoardBuilder` and `FixedBoardBuilder`, both checking each placed cell at once and giving every board its own copies; Fit's levels are read from JSON by `FitLevelJsonMapper` into `FitLevel`s, whose figure `FixedBoardBuilder` builds; Sort's pending) |
| PAT-03 | Singleton, or single-scope DI: AudioManager, SessionManager | Designed (outline) |
| PAT-04 | Prototype: Clone pieces and board states for rotation, preview, undo | Done (domain code and tests) |
| PAT-05 | Composite: Pieces as compositions of cells; level figures as compositions of regions | Done (domain code and tests) |
| PAT-06 | Decorator: Add behavior to rules at runtime (`TimedRulesDecorator`, `BonusMultiplierDecorator`) | Done, on the scoring policy instead of the rules, as the teacher allowed on 2026-11-09 (`ScoringPolicyDecorator` base; `BonusMultiplierScoring`, used by Lines for its streak; `TimedScoring`, used by Fit to take the stars lost to time, never refusing a move) |
| PAT-07 | Adapter: Wrap external database, analytics and network libraries | Partial (`JsonFileProgressRepository` wraps the file system behind `IProgressRepository`, and `StopwatchClock` wraps Dart's `Stopwatch` behind `IClock`; analytics and network pending) |
| PAT-08 | Facade: Simplified interface to audio, persistence or network | Designed (outline) |
| PAT-09 | Strategy: Rules, scoring and piece source swappable at runtime | Done (domain code and tests) |
| PAT-10 | Observer: Notify UI, scoring, audio, analytics on events (LineCleared, StackMerged, GameOver) | Done (domain code and tests; the subject is each session, `GameSession` and `UndoableGameSession`, since 2026-11-23) <!-- doc-owed: match-end-channel --> |
| PAT-11 | Command: Each move as a Command, for history, undo and redo | Done (domain code and tests; the session's `playTurn` is the invoker, the engine the receiver, and only `UndoableGameSession` keeps a history) |
| PAT-12 | State: Match lifecycle: Menu, Playing, Resolving, Paused, GameOver, Victory | Done (classic GoF State: each session is the context, since 2026-11-23, with one method per request, and each state has one method per request, changing the match through `IMatchContext.transitionTo` and `reject`; the requests are closed, so no state checks a request's type; undo and redo are resolved in Resolving like a move; the outcome the rules give (`IOutcome`) names the phase that follows, so Resolving has no switch; Victory and GameOver are final; a parametrised test covers the state × request table) |
| PAT-13 | Template Method: Turn skeleton (validate, apply, resolve, evaluate) in an abstract class | Done (domain code and tests; the turn is validate, apply, resolve, score, replenish, evaluate) |
| PAT-14 | Iterator: Walk the board by axes, rings, neighbors without exposing its representation | Done (a hand-written `IBoardIterator` with `hasNext` and `next`, no language iteration protocol; domain code and tests) |
| PAT-15 | README entry per pattern: justification + snippet: — | Partial (the patterns in the code are documented with snippets, the alternatives rejected and the trade-off accepted; the Null Object entry shows `NoRandom`, since `NoHistory` was deleted on 2026-11-23; the Adapter entry shows `JsonFileProgressRepository`, and lists analytics and network adapters as pending; Singleton, Facade and the Fit/Sort level Builder are listed as pending) |

## Clean Architecture (§3.4)

| ID | Requirement | Status |
|---|---|---|
| ARC-01 | Four layers; dependencies point inward only | Done (four packages, domain ← application ← adapters ← `app`, each pubspec depending only inward; `check_imports.dart` passes over the three Dart packages; the app is not in the checker yet) <!-- doc-owed: checker-covers-app --> |
| ARC-02 | Entities have no external dependencies and can be tested without UI or database | Done (`packages/domain` depends on no package and imports no I/O, JSON or UI, checked by `check_imports.dart`; its tests run with `dart test` alone) |
| ARC-03 | Use cases (StartGame, ApplyMove, UndoMove, SaveProgress, SyncLeaderboard) are generic, none duplicated per variant, and depend only on ports defined in the application layer | Partial (`StartGameUseCase`, `StartLevelUseCase`, `ApplyMoveUseCase`, `UndoMoveUseCase`, `RedoMoveUseCase`, `PauseGameUseCase`, `ResumeGameUseCase`, `SaveProgressUseCase`, `LoadProgressUseCase` and `ListLevelsUseCase` implement `IUseCase<TInput, TOutput>` in `packages/application`, one generic class each for every variant (undo and redo take `IUndoable`, pause and resume take `IPausable`, the progress and level use cases take the `IProgressRepository` and `ILevelCatalog` ports, and a level's factory comes from the game's `ILevelFactorySource`), with tests that play a whole Lines, Merge and Fit game through them; SyncLeaderboard not started) <!-- doc-owed: match-store --> |
| ARC-04 | Interface adapters: presenters, view models and controllers per screen; repository implementations; mappers, including per-variant state serialization | Partial (`packages/adapters`, pure Dart: `JsonFileProgressRepository` and `InMemoryProgressRepository` implement `IProgressRepository`, `ProgressJsonMapper` maps `Progress` to JSON, `StopwatchClock` implements `IClock`; `MatchPresenter` runs any game's match through the use cases and shows it on an `IMatchView`, with one `IViewModelMapper` per game (`LinesViewModelMapper`, `MergeViewModelMapper` and `FitViewModelMapper` to their view models) and the board's shape from an `IBoardLayout` (`HexBoardLayout`); `LevelGridPresenter` shows a level game's levels; `JsonLevelCatalog` with `FitLevelJsonMapper` reads Fit's levels; `ConsoleLogger` implements `ILogger`; per-variant state serialization pending, for resuming a match after the app closes) |
| ARC-05 | The frameworks layer can be replaced without touching the inner layers | Partial (the inner packages import no Flutter and `check_imports.dart` passes, but the screens turn gestures into domain moves themselves (`PlacePiece`, `FitPlacement`, `SlideMove`), so a new UI would rewrite that translation until it moves into the adapters) <!-- doc-owed: screens-adapter-types --> |
| ARC-06 | Clean Architecture diagram: 4 concentric layers, dependency arrows, legend, ports and adapters; image in the README and editable source in `/docs` | Partial (`docs/diagrams/layers-diagram.mmd`/`.png` embedded in the README; redrawn on 2026-11-24 from the code of all four layers: the app, the adapters (presenters, layouts, stores, clock, logger), the application's use cases, ports and aspect, and the domain; only Hexa Sort's screen, the HTTP gateways and SyncLeaderboard are drawn dashed as planned; the source was updated on 2026-11-24 for the Merge, Fit and level screens and the PNG still waits for a re-render) <!-- doc-owed: diagram-render --> |

## AOP (§3.5)

| ID | Requirement | Status |
|---|---|---|
| AOP-01 | At least one aspect implemented with decorators or proxies over use cases, without an AOP library, documented in the README. Best placed on the generic use case so it covers every variant | Partial (`LoggedUseCase<TInput, TOutput>` in `packages/application/lib/aspects/`, a decorator over `IUseCase` that logs through the `ILogger` port; tested over `ApplyMoveUseCase`; documented in the README; `app/lib/main.dart` wraps every use case it builds with it, for Lines, Merge and Fit, writing through `ConsoleLogger`; the start that `StartLevelUseCase` creates inside itself is not wrapped yet) <!-- doc-owed: start-injected --> |

## Tests (§3.6)

| ID | Requirement | Status |
|---|---|---|
| TST-01 | Unit tests per entity and use case; rule tests per variant (lines on 3 axes, exact coverage, cascade) | Partial (unit tests for most core types and for the Lines, Merge and Fit rules (Fit's exact coverage included), each rule test citing its ID from `docs/specs/`; `GameResult` is tested in `test/shared/progress_models_test.dart`; Sort pending) |
| TST-02 | The generic engine tested with a test-double cell type | Done (a whole match plays to victory with `FakeCell` and the fake game, importing no variant; variant rule tests exist for Lines, Merge and Fit) |
| TST-03 | Mocks or stubs for repositories, network and the seeded generator | Partial (a stub random source; `FakeProgressRepository` and `FakeLevelCatalog` stub the ports in the application tests, and `InMemoryProgressRepository` backs the adapters' integration tests; network not built yet) |
| TST-04 | AAA structure; names `should_[expected]_when_[condition]`; test behavior, not implementation | Partial (core tests follow AAA and the naming rule) |
| TST-05 | Integration: use cases with in-memory repositories; save and restore progress end to end, per variant | Partial (an in-memory `FakeProgressRepository` behind the progress use cases, and `InMemoryProgressRepository` in `packages/adapters` for integration tests; a Fit level played through the use cases and its stars saved; a whole Lines game and a whole Merge game played through the use cases, saved into `InMemoryProgressRepository` and their high score loaded back (`packages/adapters/test/integration/save_and_restore_progress_test.dart`); a Fit level read from the agreed JSON, started by its id, won in its minimum moves, its three stars saved and loaded back; Sort, and restoring a saved match pending) |
| TST-06 | Widget tests: rendering, interaction, navigation (home, game select, level select, match, victory, defeat) | Partial (`app/test/screens/`: the Lines match renders its board and tray, a piece dragged onto the board uses its slot, pause shows the match paused, a lost match opens the defeat screen; the home screen lists the games, opens a playable one and not a coming-soon one, and keeps settings disabled; the victory and defeat screens show the score, start a new match and return to the menu; the Merge match shows its board and two tiles, plays a slide on a swipe, ignores a too-short swipe, pauses, and takes the slide back and replays it with undo and redo; the level grid locks all but the first level, opens an unlocked level and not a locked one, and opens the next level from a win; the Fit screen shows the figure and the tray, turns a piece, places a turned piece dropped by drag and refuses it unturned, takes a placement back, shows the moves and a ticking time, and offers the next level with the stars when won) |
| TST-07 | Contract tests with Pact (recommended) | Not started |
| TST-08 | Tests run in CI on every pull request | Done (CI runs format, analyze and the tests of every package under `packages/`, and in a separate job format, `flutter analyze` and `flutter test` for `app/`, on every pull request) |

## Diagrams (§4)

| ID | Requirement | Status |
|---|---|---|
| DIA-01 | Class diagram: main classes, generics in UML template notation and how each variant instantiates them, every relationship kind, the layer of each class, the patterns | Partial (`docs/diagrams/class-diagram.mmd`/`.png`, in Mermaid since 2026-11-11, generics rendered as `Board<TCell>`, about 165 domain types in one namespace per folder, with some realization edges left out so it stays legible and the patterns as stereotypes; six smaller diagrams split it by area (engine and sessions, variants, states, rules, moves, board), and one per implemented variant (lines, merge, fit); the application, adapters and app classes are not drawn yet) |
| DIA-02 | Layer diagram (same deliverable as ARC-06) | Partial (see ARC-06) |
| DIA-03 | Extensibility diagram: engine at the center, variants as extensions, extension points highlighted; accompanies `EXTENSIBILITY.md` | Done (`docs/diagrams/extensibility-diagram.mmd`/`.png`, embedded in the README and `EXTENSIBILITY.md`; Fit drawn as built; Sort and Hexa Fill drawn dashed as planned; since 2026-11-24 the composition root is drawn as built, and the presentation's extension points, `IViewModelMapper` per variant and `IBoardLayout` per grid, beside the engine's) |
| DIA-04 | Each diagram as a high-resolution image in the README plus an editable source (`.drawio`, `.puml`, …) in `/docs` | Done (all twelve diagrams have a Mermaid source and a PNG at twice its natural size in `docs/diagrams/` (the full class diagram at its natural size, because the renderer's headless Chrome draws nothing past about 16,000 px), rendered by `tools/render-diagrams` with the pinned Mermaid CLI since 2026-11-11, with dated titles; all are embedded in the README, the full class diagram collapsed; the class diagram covers only the domain) |

## App features (§5.1)

| ID | Requirement | Status |
|---|---|---|
| APP-01 | Home screen: suite name, settings, game selector | Partial (`HomeScreen` shows the suite's name, a settings icon and a carousel of game cards that snaps card by card, one `GameEntry` per game, built in `main`, then the coming-soon games greyed out; Lines, Merge and Fit open from it; the settings icon stays disabled until sound and language exist, APP-10 and APP-11) |
| APP-02 | Level selection for Fit and Sort, with a progress indicator and locked levels | Partial (Fit: `LevelGridScreen` shows every level with its number, its best stars and a lock, through `LevelGridPresenter` and `ListLevelsUseCase` (FIT-16 by `LevelUnlockRule`); tapping an unlocked level starts it with `StartLevelUseCase`; the grid is read again when the player comes back; Sort pending) |
| APP-03 | One working generic engine shared by all variants | Done (domain code and tests) |
| APP-04 | Lines (and, per the text, Merge) fully playable in endless mode, with high score | Partial (Lines and Merge rules complete and tested in the domain; both are playable in `app/`, their high scores saved on the device. Lines: pieces dragged from the tray, score, pause, game over. Merge: `MergeScreen` plays the slide nearest to a swipe (`MergeViewModel.nearestTo`, from each direction's screen vector in `DirectionView`), shows the tiles' numbers, the score and pause, and opens the victory or defeat screen; Merge's undo and redo buttons, see APP-08) |
| APP-05 | Fit with at least 15 levels and Sort with at least 10, hand-designed, loaded from configuration files, with progressive difficulty | Partial (Fit: 15 draft levels in `app/assets/levels/fit.json`, in the agreed format, read by `JsonLevelCatalog` with `FitLevelJsonMapper`, from 5 cells and 2 pieces to 25 cells and 7 pieces with tightening limits (FIT-15); a test solves every one of them with the domain's rotations. They are generated drafts for the team to replace or tune by hand (item 3.4); Sort not started) |
| APP-06 | A scoring system per variant, defined and documented by the team | Partial (Lines and Merge defined and documented in the README; Fit's stars built in `FitScoring` and `TimedScoring` (FIT-12 to FIT-14) and documented in the README; Sort pending) |
| APP-07 | Victory screen (score, next level or new game); defeat screen (retry) | Done for Lines, Merge and Fit (`VictoryScreen` shows the result and one action: a new game with the score for Merge, the next level with the stars for Fit, or back to the grid after the last level; `DefeatScreen` shows the score, retry and menu; `openMatchEnd` picks one by the match's phase for every match screen; Sort pending with Sort) |
| APP-08 | Undo and redo in Fit (and, per the text, one-move undo in Merge) | Done (Merge: one-move undo and its redo, tested, and on screen: `MergeScreen`'s undo and redo buttons run `UndoMoveUseCase` and `RedoMoveUseCase` through `MatchPresenter.apply`, which keeps the session's own type, so only an `IUndoable` session can be given them; Lines: no undo, by type, since its `GameSession` does not implement `IUndoable`, tested; Fit: unlimited undo and redo, tested, with a move count that undo and redo leave alone, and on screen through `FitScreen`'s undo and redo buttons; Sort's undo, if any, waits for its spec, Q-2) |
| APP-09 | Local persistence of progress per variant: completed levels, stars, scores | Partial (`Progress` keeps the best `GameResult` of each stage, score and time: the high score of Lines and Merge, the stars and time of each Fit level; the `IProgressRepository` port and `SaveProgressUseCase`/`LoadProgressUseCase` save and read it per game; `JsonFileProgressRepository` keeps it in one JSON file per game on the device, and `app/lib/main.dart` wires it in for Lines, Merge and Fit: Lines' and Merge's high scores and each Fit level's stars survive a restart) |
| APP-10 | Sound effects and background music, with a mute option | Not started |
| APP-11 | At least two languages: Spanish and English | Not started |

## Backend (§5.2)

| ID | Requirement | Status |
|---|---|---|
| API-01 | User registration and login with JWT | Not started |
| API-02 | Progress sync with `gameId` as a mandatory dimension: one progress entry per user and per variant | Not started |
| API-03 | Global leaderboard per `gameId`, and per level in the level-based variants | Not started |
| API-04 | Get and update level definitions for Fit and Sort; one generic schema with a section per `gameId` | Not started |
| API-05 | API documentation with Swagger / OpenAPI | Not started |
| API-06 | Proper HTTP error handling and consistent responses | Not started |

## Repository, documentation, AI use, deliverables (§2, §6–§9)

| ID | Requirement | Status |
|---|---|---|
| REP-01 | GitHub, protected branches, pull requests, a clean semantic commit history | Partial (pull requests and Conventional Commits history; branch protection needs a public repository or a paid GitHub plan) |
| REP-02 | Every member has significant commits (§9) | — |
| DOC-01 | README in English with the sections listed in §6.1 | Partial (all 13 sections; Architecture, Generic Engine, Design Patterns, SOLID and AOP written from the code; plus Contents, Documentation and Team added by the team; test badges added as static labels linking each kind's tests; Demo screenshots, to be taken after the visual polish, and the team's Contributing decisions (the scope list and the checks required before merging) still TODO) |
| DOC-02 | Conventional Commits in English; a commitlint pre-commit hook is recommended | Partial (commitlint runs in CI on pull requests; no local hook yet) |
| AI-01 | `AI_USAGE.md` at the root: tools and roles; a log per task (task, tool, prompt, result, team changes, lessons); critical evaluation | Partial (log started 2026-11-03; team reflection pending) |
| AI-02 | Cite non-trivial algorithms or explanations that came from AI or third parties (for example the mulberry32 generator) | Partial (mulberry32 cited in `SeededRandom`; the pointy-top hexagon formulas (Red Blob Games) in `HexBoardLayout`; the PNPOLY point-in-polygon test in `CellView`) |
| REP-03 | The backend repository's own deliverables: its README, its `AI_USAGE.md`, CI and its endpoint integration tests (§2, §3.6) | Partial (README skeleton and `AI_USAGE.md` proposed in hexablock-backend PR #1; CI and tests not started) |
| DEL-01 | A working Android (or iOS) build published as a GitHub release | Not started |

## Doc updates owed by pending code changes

Some documents describe a gap that a planned code change will close. Each spot is marked in its file with an HTML comment, `<!-- doc-owed: <key> -->` (`%% doc-owed: <key>` in a Mermaid source), so `grep -rn "doc-owed: <key>" README.md docs .claude` lists every place a change must update. The commit that makes the change updates every marked spot, removes those markers and deletes its row here (`AGENTS.md`, Conventions).

| Key | Pending change | Docs to update when it lands |
|---|---|---|
| `match-store` | The use cases own the match: the start use case keeps the session in a match store port and returns a match id; the other use cases take the id; the presenter keeps only the id | README: "How a move travels", the Dependency Inversion paragraph on the use cases, the Application row of the layers table. EXTENSIBILITY: steps 15 and 16. This file: ARC-03. `layers-diagram.mmd`: the ports node |
| `match-end-channel` | The session tells a typed end-of-match listener the `GameResult`, and saving at the end moves into the application layer (an engine interface change, to approve) | README: the Observer paragraph on `MatchPresenter`, the OCP row of the trade-offs table. EXTENSIBILITY: the open-outcomes paragraph. This file: PAT-10 |
| `screens-adapter-types` | The screens speak only adapter types: per-game input mappers in the adapters build the moves, view models carry only presentation values, and no screen names a domain type or a concrete session | README: the "Another UI framework" bullet, the Interface Segregation trade-off text and its table row. EXTENSIBILITY: step 15 and the acceptance check on `app/`. This file: ARC-05 (to Done). `layers-diagram.mmd`: the presenters node. `hexa-clean-architecture-check`: the ARC-01 review question for `app/` |
| `start-injected` | `StartLevelUseCase` receives the start it runs through its constructor, built and wrapped by `main` | README: the AOP intro. EXTENSIBILITY: step 14. This file: AOP-01 |
| `checker-covers-app` | `check_imports.dart` reads `app/` (screens and widgets import adapters, never the domain) and CI runs it | README: the import checker bullet. This file: ARC-01. `hexa-clean-architecture-check`: the ARC-01 row and its review question |
| `diagram-render` | Not code: re-render the layers and extensibility PNGs from their updated sources (`bash tools/render-diagrams layers-diagram extensibility-diagram`) | README: the layer diagram's caption. This file: ARC-06 |

## Open questions

| ID | Question |
|---|---|
| Q-1 | Resolved: moves and undo reach the session through the generic `ApplyMoveUseCase`, `UndoMoveUseCase` and `RedoMoveUseCase`, each wrapped by `LoggedUseCase` in `main`, and `MatchPresenter` runs every action through them. The question was: §3.4 names `ApplyMoveUseCase` and `UndoMoveUseCase`, and §3.5's AOP example intercepts `ApplyMoveUseCase.execute()`; decide how moves and undo reach the engine through use cases. |
| Q-2 | Sort's design: `ColorStack` cells, the cascade transfer, the 10-chip goal, at least 10 levels, defeat when the board is full, its progress model. |
| Q-3 | Resolved 2026-11-05: `FixedPieceSource` is clonable and deals copies, so a game keeps it in its state and undo rewinds it with the board. Fit's state must hold its source. |
| Q-4 | Resolved for Fit on 2026-11-24: the team agreed Fit's level format, described in `HANDOFF.md` (section 3, "Fit's level format"). Every level is the backend's envelope; Fit's `content` holds the figure and the pieces as explicit axial `[q, r]` cells, each piece numbered by its position, and the star limits in whole seconds; the app bundles the same envelopes the server returns and hides unpublished levels. Sort's `content` waits for Q-2. The question was: the level file format, one generic schema with a section per `gameId`, shared with the backend (§5.2). |
| Q-5 | Resolved 2026-11-05: the team approved Lines' and Merge's values and Merge's 2048 behaviour; they are documented in the README under Scoring and rules. Fit's rules are set (docs/specs/fit.md), but its 15 levels and their limits are still to be designed; Sort's values are still to be set. |
| Q-6 | Resolved: `undo` changes the match state before publishing `StateRestored`, like play and redo (since 52b472e; pinned by a test on 2026-11-05). |
| Q-7 | Shape extensibility, parked on 2026-11-05. **Question (2) was decided on 2026-11-11, close to design (B) but with a coordinate interface and no new type parameter**: `ICoord`, `IAxis`, `IDirection` and `IGridGeometry` in `geometry/`, with `HexCoord`, `HexAxis`, `HexDirection` and `HexGeometry` as the hexagonal implementations, and each factory choosing the geometry; the README's Generic Engine section describes it. No second grid is built. On 2026-11-11 test-only fakes of a square grid (`FakeSquareCoord`, `FakeSquareAxis`, `FakeSquareDirection`, `FakeSquareGeometry`) ran the board and the Lines, Merge and Fit rules on square boards with no change to the domain code; the parts still tied to hexagons are `LinesPieceSource`'s piece catalog, `RadialBoardBuilder` and each factory's choice of `HexGeometry`, which a square variant would supply itself. The text below is the question as it was parked, with the names of that date. Two questions. (1) Outlines other than the hexagon, made of hex cells: already possible with `FixedBoardBuilder`, and Fit's level figures need only this. (2) Another grid (square, triangular): a grid is its neighbor directions and its line axes, and a square grid can reuse integer (q, r) pairs, but `HexCoord` also carries hex rules (`directions`, `neighbors`, `distanceTo`, `rotated` by 60°, `s`), and `StandardBoardBuilder`, the `IHexShape` family, Merge's six directions (MRG-03), Lines' three axes and triangle piece (LIN-03, LIN-05) and the CLI renderer assume hexagons. Two designs: (A) a generic coordinate type plus an axis interface (the `HexAxis` enum can implement it), type-safe but a new type parameter through the engine and variants; (B) a grid Strategy injected with directions, axes, rotation and distance, smaller but a square coordinate could reach a hex board unnoticed. The assignment asks only for hexagonal games. |
