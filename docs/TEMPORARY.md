# Temporary code

Code that exists only until the Flutter app replaces it. Every item lives in `tools/play_cli`, the temporary terminal tool used to play the games against the domain, and is marked in the code with `// TEMPORARY(cli): see docs/TEMPORARY.md`.

**Removal condition for every item: remove when the Flutter UI covers this.**

`packages/domain` holds no CLI-only code; the `toString()` overrides the CLI prints are also used by the domain's own rejection reasons and by test messages, so they stay. The domain must never import from `tools/`: the import checker of the `hexa-clean-architecture-check` skill reports such an import as ARC-02.

| Item | File | What it does | What replaces it |
|---|---|---|---|
| `rowsOf`, `coordAt`, `renderGrid`, `renderBoard`, `renderFootprint` | `tools/play_cli/lib/ascii_board.dart` | Draws the hexagonal board in ASCII and maps a row and position to a coordinate | The app's board widgets |
| `TurnLog`, `describeEvent` | `tools/play_cli/lib/event_text.dart` | Listens to the engine and turns domain events into text lines | The app's presenters, listening to the same events |
| `sampleFitLevels` | `tools/play_cli/lib/fit_levels.dart` | Two demo Fit levels with made-up limits (not the game's levels, APP-05) | The real levels, loaded by the adapters |
| `playLines`, `playMerge`, `playFit`, with their move parsers and `_draw` | `tools/play_cli/lib/*_screen.dart` | The three game screens: read input, make requests to the engine, print the board | The app's screens |
| `startMatch`, the match assembly every screen calls: the move counter, the timer (from the clock), then the factory's scoring policy, rules, start state (dealt with the screen's generator) and history, the listener error sink, then `GameEngine` | `tools/play_cli/lib/start_match.dart` | A stand-in for the composition root; the engine never sees the factory | **Moves to the application layer's generic `StartGameUseCase`**, which assembles every variant's match once; `main` only chooses the factory. The screen test `should_lose_two_stars_to_moves_when_level_one_takes_six_moves` guards that the scoring and the engine share one move counter; it moves with the assembly, as a test of the use case |
| `_coordPattern`, `_explain`, `_readable` | `tools/play_cli/lib/fit_screen.dart`, `lines_screen.dart` | Parse `HexCoord(q, r)` back out of a rejection reason's text to show the cell on the board. **A hidden coupling:** it breaks silently if `HexCoord.toString()` changes | Nothing. **Presenters must never parse reason text.** If the UI needs the offending cell, structured data will be added to `MoveRejected` at that point, not before |
| The phase labels of the Merge screen's `Match:` line | `tools/play_cli/lib/merge_screen.dart` | Maps each `MatchPhase` to the text the screen prints ("game over"). The domain holds no display text: its refusal reasons are technical (`gameOver: play not allowed`) | The presentation layer maps `MatchPhase` to translated text (localization) |
| `PrintingListenerErrorSink` | `tools/play_cli/lib/printing_listener_error_sink.dart` | Prints an error a listener threw, through `IListenerErrorSink`, so the session goes on | **A logging `IListenerErrorSink` adapter in the app** (not just deleted) |
| `StopwatchClock` | `tools/play_cli/lib/stopwatch_clock.dart` | Gives `MatchTimer` real time through `IClock` | **A real `IClock` adapter in the app's infrastructure layer** (not just deleted) |
| `main` | `tools/play_cli/bin/play_cli.dart` | The menu, and the seed from `--seed` or the current time | The app's entry point |
| Tests | `tools/play_cli/test/` | Renderer and scripted-session tests | Widget and presenter tests |
