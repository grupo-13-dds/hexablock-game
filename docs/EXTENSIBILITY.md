# Extending HexaBlock Suite

This guide says how to add a fifth variant, which files it creates, which files it must never touch, and where a small rule change goes. Every class named here exists in [`packages/domain`](../packages/domain/lib), unless it is marked **planned**.

![The generic engine at the center, the variants around it and the extension points highlighted](diagrams/extensibility-diagram.png)

Editable source: [diagrams/extensibility-diagram.mmd](diagrams/extensibility-diagram.mmd). Solid boxes are the three built variants; dashed boxes are variants that are not built, and the composition root, which the temporary CLI screens play today.

## What a variant is

A variant is an instantiation of the generic engine plus one factory. It fills in the type parameters of the engine (`TCell`, `TMove`, `TPiece`, `TState`), supplies its rules, scoring, pieces and progress model, and exposes them all through one [`IGameVariantFactory`](../packages/domain/lib/shared/i_game_variant_factory.dart). The engine, the board and the generic use cases do not change. Hexa Lines ([`LinesFactory`](../packages/domain/lib/variants/lines/lines_factory.dart)), Hexa Merge ([`MergeFactory`](../packages/domain/lib/variants/merge/merge_factory.dart)) and Hexa Fit ([`FitFactory`](../packages/domain/lib/variants/fit/fit_factory.dart)) are the three examples that exist. Lines and Merge are endless games; Fit is the level-based example: it builds its board from a level's figure with `FixedBoardBuilder`, deals the level's pieces with `FixedPieceSource`, saves stars with `LevelStarsProgress` and wraps its scoring policy in `TimedScoring`.

## Adding a fifth variant

The example is Hexa Fill, "paint cells with constraints". The names below are placeholders written as `<name>`: the team chooses the real ones before any file is created.

1. **Write the rules down first.** Add `docs/specs/<game>.md` with numbered rule IDs and a new three-letter prefix, following [lines.md](specs/lines.md), [merge.md](specs/merge.md) and [fit.md](specs/fit.md). Every rule test cites its ID as `// Rule: XXX-01.`
2. **Create the folder** `packages/domain/lib/variants/<name>/`. The import checker needs no change: any `variants/<name>` folder may import the core folders and itself, and never another variant ([`check_imports.dart`](../.claude/skills/hexa-clean-architecture-check/scripts/check_imports.dart)).
3. **Define the cell type, `TCell`.** A class implementing [`IClonable<TCell>`](../packages/domain/lib/contracts/i_clonable.dart), because the board clones its cells. For Hexa Fill it holds the paint of a cell. If your cell must merge, implement [`IMergeable<T>`](../packages/domain/lib/contracts/i_mergeable.dart) as Merge does.
4. **Define the move type, `TMove`.** A plain class, as [`PlacePiece`](../packages/domain/lib/variants/lines/place_piece.dart) or [`SlideMove`](../packages/domain/lib/variants/merge/slide_move.dart): what the player does, for example paint a cell with a color.
5. **Define the state, `TState`.** A class implementing [`IGameState<TCell, TState>`](../packages/domain/lib/engine/i_game_state.dart): a board, a score and a `clone()` that copies everything mutable (see [`MergeState`](../packages/domain/lib/variants/merge/merge_state.dart)). It holds its [`IPieceSource`](../packages/domain/lib/shared/i_piece_source.dart) and the match's [`IRandomSource`](../packages/domain/lib/contracts/i_random_source.dart), deals its own opening with them in a constructor (see `MergeState.initial`) and clones both in `clone()`, so a snapshot keeps which pieces come next and undo rewinds them. A game with no randomness receives `NoRandom`.
6. **Define the events**, if the variant has any: classes implementing [`IDomainEvent`](../packages/domain/lib/engine/events/i_domain_event.dart), such as [`LinesCleared`](../packages/domain/lib/variants/lines/lines_cleared.dart).
7. **Write the rules.** A class extending [`TurnTemplate<TCell, TMove, TState>`](../packages/domain/lib/engine/turn_template.dart), which is an [`IGameRules`](../packages/domain/lib/engine/i_game_rules.dart). Pass the scoring policy to the template's constructor (`super(scoring)`), implement `validate`, `apply` and `evaluate`, and override `resolve` (what the move caused on the board) and `replenish` (dealing what comes next from the state's piece source and generator) if needed. Do not override `takeTurn`: the order of a turn is the contract, and the template scores every accepted turn itself. Constraints such as "paint cells with constraints" go in `validate`, which must have no side effects: it draws nothing from the generator and changes nothing, so a caller can ask whether a move is legal without playing it. Rules that draw keep the generator they receive from `createRules(scoring, moves, time, random)`, as [`LinesRules`](../packages/domain/lib/variants/lines/lines_rules.dart) does.
8. **Choose the scoring.** Write a class implementing [`IScoringPolicy<TState>`](../packages/domain/lib/shared/i_scoring_policy.dart), or reuse one. `TurnTemplate` calls it once for each accepted turn and adds its points to the score.
9. **Choose the pieces.** Reuse [`WeightedPieceSource`](../packages/domain/lib/shared/weighted_piece_source.dart) or [`FixedPieceSource`](../packages/domain/lib/shared/fixed_piece_source.dart) behind your own [`IPieceSource<TPiece>`](../packages/domain/lib/shared/i_piece_source.dart), as [`MergeTileSource`](../packages/domain/lib/variants/merge/merge_tile_source.dart) does.
10. **Choose the progress model.** Reuse [`HighScoreProgress`](../packages/domain/lib/shared/high_score_progress.dart) or [`LevelStarsProgress`](../packages/domain/lib/shared/level_stars_progress.dart), or implement [`IProgressModel`](../packages/domain/lib/shared/i_progress_model.dart).
11. **Choose the board.** Reuse [`RadialBoardBuilder`](../packages/domain/lib/board/radial_board_builder.dart) (the rings around the grid's origin out to a radius: a hexagon on the hexagonal grid) or [`FixedBoardBuilder`](../packages/domain/lib/board/fixed_board_builder.dart) (a text layout), or implement [`IBoardBuilder<TCell>`](../packages/domain/lib/board/i_board_builder.dart) for another outline. Both take the grid as their first argument: pass `const HexGeometry()` ([`hex_geometry.dart`](../packages/domain/lib/geometry/hex_geometry.dart)), as the three factories do. Rules that walk lines or slide take the grid's axes or directions from the same geometry, as `LinesRules` and `MergeRules` do.
12. **Write the factory.** A class implementing [`IGameVariantFactory<TCell, TMove, TPiece, TState>`](../packages/domain/lib/shared/i_game_variant_factory.dart) that returns the objects above, with any scoring decorators already applied (as `LinesFactory.createScoringPolicy` does with `BonusMultiplierScoring`, and `FitFactory.createScoringPolicy` with `TimedScoring`). `createHistory()` always returns an `ICommandHistory`: `CommandHistory()` (or `CommandHistory.limited(n)`) if the variant has undo, or `const NoHistory()`, the Null Object, if it has none. A part of the variant that needs the move count or the playing time receives them as parameters: `createScoringPolicy(moves, time)` and `createRules(scoring, moves, time, random)`. A variant that doesn't need them ignores them, so the factory keeps no state, as [`FitFactory`](../packages/domain/lib/variants/fit/fit_factory.dart) shows. A capability a factory may wire: [`ITimed`](../packages/domain/lib/capabilities/i_timed.dart) (the playing time, implemented by `MatchTimer`) and [`IMoveCounted`](../packages/domain/lib/capabilities/i_move_counted.dart) (the moves made, implemented by the engine's `MoveCounter`).
13. **Write the tests.** One test file where a game is played and its result compared, like [`lines_factory_test.dart`](../packages/domain/test/variants/lines/lines_factory_test.dart), plus rule and scoring tests. Test names follow `should_[expected]_when_[condition]`.
14. **Levels, if the variant has them (partly built).** [`FitLevel`](../packages/domain/lib/variants/fit/fit_level.dart) holds a level's data (figure, pieces, move and time limits), and today levels are built in code. Only the level file reader is planned: the file format is an open question (Q-4 in [requirements.md](requirements.md)), so there is no reader yet.
15. **Screens and presenters (planned).** They live in the adapters layer and the Flutter app, which do not exist yet.
16. **Register the factory in `main` (planned).** The composition root creates the factory and hands it to the generic use cases. The generic `StartGameUseCase` assembles each match from it (the move counter and the timer (from an `IClock`); then `createScoringPolicy(counter, timer)`, `createRules(scoring, counter, timer)`, `createInitialState(random)` with the match's generator (`SeededRandom(seed)`, or `NoRandom` for a game without randomness) and `createHistory()`; then `GameEngine(...)` with those parts and an [`IListenerErrorSink`](../packages/domain/lib/engine/events/i_listener_error_sink.dart), which takes any error a listener throws); the engine never sees the factory. It is the only place that names the new factory. It does not exist yet.

Steps 1 to 13 are possible today. Steps 14 to 16 depend on layers that are not built.

## What you don't touch

| File or folder | Why it stays closed |
|---|---|
| [`engine/game_engine.dart`](../packages/domain/lib/engine/game_engine.dart) | It runs any `IGameRules`; it has no conditional on the variant |
| [`engine/turn_template.dart`](../packages/domain/lib/engine/turn_template.dart), [`engine/decorators/`](../packages/domain/lib/engine/decorators), `engine/commands/`, `engine/states/` (see the next section: adding Fit edited them) | The turn order, the decorators, the history and the match lifecycle are shared by every variant |
| [`board/board.dart`](../packages/domain/lib/board/board.dart) and the other files of `board/` | One board for every variant; a new outline is a new `IShape` or a new `IBoardBuilder`, not an edit |
| `geometry/`, `contracts/`, `capabilities/` | Shared vocabulary. A variant on another grid shape adds its own classes to `geometry/` next to the hexagonal ones; it edits none |
| `shared/` interfaces and the existing implementations | A new variant adds its own classes next to them |
| `variants/lines/`, `variants/merge/`, `variants/fit/` | Another variant is never imported by a variant, and the import checker enforces it |
| The generic use cases (planned) and the shared screens (planned) | They work through the interfaces above |

If adding a variant ever requires editing one of these files, that is a design problem. Report it to the team instead of editing the file.

## What adding Fit changed in the engine

This section is a historical record, kept on purpose. The list above says the engine's files stay closed. Adding Hexa Fit did not keep that promise: these files of the generic engine were edited, and two were added.

- **Edited:** `IMatchState` and all six states (`MenuState`, `PlayingState`, `ResolvingState`, `PausedState`, `VictoryState`, `GameOverState`), `GameEngine` and `CommandHistory`, plus a small addition to `FixedPieceSource` in `shared/` (`take()`, for a game with no random source; replaced on 2026-11-09 by `next(random)`, which a fixed list ignores, and `isExhausted`).
- **Added:** [`IMoveCounted`](../packages/domain/lib/capabilities/i_move_counted.dart) and `TimedRulesDecorator` (replaced on 2026-11-09 by [`TimedScoring`](../packages/domain/lib/engine/decorators/timed_scoring.dart), a decorator of the scoring policy).

Why each was needed:

- **The move count must survive undo.** Fit rates a level by its moves (FIT-10), and undo must not lower the count. Only the history tells a new move from a redo, so `CommandHistory` counted the moves and implemented `IMoveCounted`, which `FitScoring` reads. (Since 2026-11-09 the engine's `MoveCounter` counts instead: only an accepted move raises it, and undo and redo never touch it.)
- **The time must stop at the end.** The stars depend on the time a level was beaten in, so `ResolvingState` stops the timer when a match is won or lost, and `GameOverState.undo` resumed it. (Since 2026-11-09 Victory and GameOver are final: they refuse every action, and the timer never resumes after a match ends.) For that the states needed the timer on `play`, `undo` and `redo`, not only on `start`, `pause` and `resume`.
- **Time-based stars need the timer.** `TimedScoring` reads the playing time through `ITimed` and lowers the winning turn's stars. Since 2026-11-09 the factory receives the time and the move count as parameters of `createScoringPolicy(moves, time)`, so `FitFactory` keeps no state and is no longer tied to one play.

**Design issue, resolved on 2026-11-09.** `IMatchState` used to receive each shared service (the transition, the history, the timer) as a separate parameter of each method, so a new shared service changed the signature of every method and every state, as the timer did here. Now a state has one method, `handle(ctx, action)`, and receives the whole match as one [`IMatchContext`](../packages/domain/lib/engine/i_match_context.dart). A new shared service adds a member to `IMatchContext` and to `GameEngine`, which implements it; the states' signatures do not change. A new variant needs no new shared service: everything it varies comes through its factory.

## Small rule changes

| Change | Where it goes | Why the engine does not change |
|---|---|---|
| A new board size | The radius the factory passes to its builder: `_radius` in [`LinesFactory`](../packages/domain/lib/variants/lines/lines_factory.dart) or [`MergeFactory`](../packages/domain/lib/variants/merge/merge_factory.dart), given to `RadialBoardBuilder(const HexGeometry(), radius: ...)`. For a level-based variant it is level data: Fit's `FitLevel.layout`, read by `FixedBoardBuilder` | The board is built by an `IBoardBuilder`; the engine only receives the finished `Board` |
| A different scoring policy | A new class implementing `IScoringPolicy`, returned by the factory's `createScoringPolicy(moves, time)`; or new values for the existing one, for example `LinesScoring(pointsPerCell: ..., pointsPerLine: ...)`; or a decorator over the policy such as `BonusMultiplierScoring` for a bonus or `TimedScoring` for a time penalty | `TurnTemplate` calls the policy through the interface |
| A new piece shape | For Lines, one more entry in the catalog of [`LinesPieceSource`](../packages/domain/lib/variants/lines/lines_piece_source.dart) (a `Piece` built from `ShapeCell`s), or a new `IPieceSource`. For a level-based variant it is the level's piece list (`FitLevel.pieces`, dealt by `FixedPieceSource`); a level file is planned | The engine asks an `IPieceSource` for the next piece and never looks at its shape |
| Another grid shape (squares, for example) | Four new classes in `geometry/`: a coordinate implementing [`ICoord`](../packages/domain/lib/geometry/i_coord.dart), its axes ([`IAxis`](../packages/domain/lib/geometry/i_axis.dart)), its directions ([`IDirection`](../packages/domain/lib/geometry/i_direction.dart)) and an [`IGridGeometry`](../packages/domain/lib/geometry/i_grid_geometry.dart). The variant's factory passes that geometry to its board builder and its axes or directions to its rules. Both builders work with any geometry: `RadialBoardBuilder` walks its rings, `FixedBoardBuilder` reads its text positions. The factories receive the geometry in their constructor, so playing an existing game on the new grid is `const MergeFactory(squareGeometry)`. No second grid is built in `lib/`; the tests run `Board`, its iterators and the three games' rules on a test square grid ([`fake_square_grid.dart`](../packages/domain/test/geometry/fake_square_grid.dart)) | `Board`, `IShape`, the iterators, `Piece` and the engine hold `ICoord` and never read its numbers |
| A different spawn chance in Merge | The weights in [`MergeTileSource`](../packages/domain/lib/variants/merge/merge_tile_source.dart) | Same as above |
| A bonus on some turns | Wrap the policy in `BonusMultiplierScoring` inside the factory's `createScoringPolicy(moves, time)`, as `LinesFactory` does for the streak | A decorator is an `IScoringPolicy`, so the rules cannot tell the difference |

A new piece shape in Lines edits one file of the variant, never the engine. Changing a rule's behavior (what a legal move is, when the match ends) edits that variant's rules class, after updating its spec.

## Extension points

| Interface | What a variant supplies |
|---|---|
| [`IGameVariantFactory`](../packages/domain/lib/shared/i_game_variant_factory.dart) | The one class that creates everything below |
| [`IGameRules`](../packages/domain/lib/engine/i_game_rules.dart), through [`TurnTemplate`](../packages/domain/lib/engine/turn_template.dart) | Validation, the steps of a turn and the end condition |
| [`IGameState`](../packages/domain/lib/engine/i_game_state.dart) | The match state: board, score and `clone()` |
| [`IPieceSource`](../packages/domain/lib/shared/i_piece_source.dart) | How the next piece is chosen |
| [`IScoringPolicy`](../packages/domain/lib/shared/i_scoring_policy.dart) | How many points a turn earns |
| [`IProgressModel`](../packages/domain/lib/shared/i_progress_model.dart) | How a finished play changes the saved progress |
| [`IBoardBuilder`](../packages/domain/lib/board/i_board_builder.dart) | How the board is assembled |
| [`IGridGeometry`](../packages/domain/lib/geometry/i_grid_geometry.dart), with [`ICoord`](../packages/domain/lib/geometry/i_coord.dart), [`IAxis`](../packages/domain/lib/geometry/i_axis.dart) and [`IDirection`](../packages/domain/lib/geometry/i_direction.dart) | The grid the variant is played on. Every variant today reuses `HexGeometry`; a variant on another grid shape supplies its own (optional) |
| [`IClonable`](../packages/domain/lib/contracts/i_clonable.dart), [`IMergeable`](../packages/domain/lib/contracts/i_mergeable.dart) | The bounds a cell type must satisfy; see the README's Generic Engine section |
| [`IDomainEvent`](../packages/domain/lib/engine/events/i_domain_event.dart) | The events the variant publishes (optional) |
| [`ITimed`](../packages/domain/lib/capabilities/i_timed.dart), [`IMoveCounted`](../packages/domain/lib/capabilities/i_move_counted.dart) | Capabilities a factory may wire into a scoring policy or the rules, through `createScoringPolicy(moves, time)` and `createRules(scoring, moves, time, random)` (optional) |
| [`ICommandHistory`](../packages/domain/lib/engine/commands/i_command_history.dart) | The undo history: `CommandHistory()` or `CommandHistory.limited(n)`, or the Null Object `NoHistory` for a variant without undo |

## Acceptance check: a fifth variant changes no engine file

A fifth variant adds files; it edits none of the engine's. After adding one, check:

- [ ] `docs/specs/<game>.md` is new, with its own rule prefix.
- [ ] Every new domain file is under `packages/domain/lib/variants/<name>/`: the cell, the move, the state, the events, the rules, the scoring, any piece source of its own and the factory.
- [ ] Every new test is under `packages/domain/test/variants/<name>/`.
- [ ] The composition root that starts its matches names the new factory: today a screen in `tools/play_cli` (temporary, see [TEMPORARY.md](TEMPORARY.md)); later `main`.
- [ ] `packages/domain/lib/engine/**` is untouched, and so are `board/`, `geometry/`, `contracts/`, `capabilities/`, `shared/` and the other variants. From the commit before the variant, `git diff --stat <before>..HEAD -- packages/domain/lib/engine packages/domain/lib/board packages/domain/lib/geometry packages/domain/lib/contracts packages/domain/lib/capabilities packages/domain/lib/shared` prints nothing. The other variants are checked the same way, with `git diff --stat <before>..HEAD -- packages/domain/lib/variants`, which must list only the new variant's folder.

What a variant consists of today, taking [Hexa Merge](../packages/domain/lib/variants/merge) as the example: ten files in `variants/merge/` (`merge_tile.dart` the cell and piece, `slide_move.dart` the move, `merge_state.dart`, `tiles_merged.dart` and `tile_spawned.dart` the events, `merge_rules.dart`, `merge_scoring.dart`, `merge_tile_source.dart`, `tile_predicate.dart` and `merge_factory.dart`), six test files in `test/variants/merge/`, and [`docs/specs/merge.md`](specs/merge.md). Lines has ten files and Fit eight, in the same shape.

Evidence from the refactors of 2026-11-09 to 2026-11-11: `git diff --stat 700d1ae..HEAD -- packages/domain/lib/variants` shows 21 files changed in the three variants (the three factories, rules and states, `FitScoring`, `MergeScoring`, `LinesPieceSource`, the moves, the events, and the new `tile_predicate.dart`). Every one of those edits followed a change of the shared contracts (the factory's new signatures, the generator moving out of the states into the engine, the points moving into `TurnTemplate`, and on 2026-11-11 the board and the moves holding `ICoord` and `IDirection`, and the tray recording its used slots); no variant was added. The check above was not yet run against a real fifth variant: none has been built.

## Status of this guide

The steps were checked against the code in `packages/domain` on 2026-11-11, but not yet by building a throwaway variant. The steps that mention the use cases, the screens and `main` describe a planned design, and will be rechecked when those layers exist.
