# Hexa Lines: rules

The rules of Hexa Lines (assignment §1.1), with the values the team approved on 2026-11-05. Each rule has an ID. A change to a rule edits this file first (`AGENTS.md`, hard rule 5), and every test that protects a rule names its ID in a comment.

| ID | Rule | Code |
|---|---|---|
| LIN-01 | The board is a hexagon of radius 4: 61 cells. | `LinesFactory` |
| LIN-02 | The tray offers 3 pieces. A played slot stays empty until all three are used; then the whole tray is refilled. | `LinesRules.replenish`, `PieceTray` |
| LIN-03 | Pieces come from a catalog of ten shapes, all equally likely: one cell; straight lines of 2, 3, 4 and 5 cells; the 3-cell triangle and bent line; and the 4-cell rhombus, arch and zigzag. The piece then comes in one of the grid's turns (six on the hex grid, 60° apart), also equally likely, so a line can lie along any of the three axes. Both the shape and the turn are drawn from the match's generator, so the same seed deals the same pieces (LIN-11). Each piece fills its cells with its shape's color: red for one cell, orange for 2 cells, yellow for the line of 3, green for the triangle and the bent line, blue for the 4-cell pieces, purple for the line of 5. | `LinesPieceSource` |
| LIN-04 | A piece can be placed anywhere all its cells are on the board and empty; there is no gravity. A move outside the board, onto a filled cell, or with a used or missing tray slot is rejected and changes nothing. | `LinesRules.validate` |
| LIN-05 | After a placement, every full line on any of the three axes is cleared. Lines that cross clear their shared cell once. | `LinesRules.resolve` |
| LIN-06 | Each cell placed scores 1 point. | `LinesScoring` |
| LIN-07 | Clearing `n` lines in one turn scores `10 × n × n` (combo): 10 for one line, 40 for two, 90 for three. | `LinesScoring` |
| LIN-08 | From the second turn in a row that clears at least one line, the turn's points are doubled (streak). A turn that clears nothing resets the streak. | `LinesScoring.streakApplies`, `BonusMultiplierScoring`, `LinesState.streak`, shown as `LinesViewModel.streak` |
| LIN-09 | The game ends when no piece in the tray fits anywhere on the board. After that, every move is refused. | `LinesRules.evaluate` |
| LIN-10 | There is no undo (assignment §1.5). | `LinesFactory.createSession` (returns a `GameSession`, which has no history and does not implement `IUndoable`) |
| LIN-11 | The same seed deals the same pieces, so a game can be replayed. | `SeededRandom`, made from the seed by `LinesFactory.createInitialState` and held by `LinesState` with its `LinesPieceSource`, which draws from it; `LinesRules.replenish` deals the trays |
| LIN-12 | The high score is the best score of any finished game; a game with a higher score replaces it. | `Progress.record` (keeps the best result, under no level), `HighScoreProgress.beats` (a higher score) |
| LIN-13 | An unfinished game is kept on the device when the player leaves it or the app closes, with no network needed. Opening Lines again continues it, paused, with the same board, score, move count, time and pieces still to come. A missing, empty or unreadable saved game, or one that cannot be rebuilt into a game, is forgotten and a new game starts. A failed save never stops the game: the move still counts and shows, the failure is logged, and the device keeps the last game it could save. The kept game never changes the high score (LIN-12) until it ends. | `SavedMatchConverter` (captures and restores a match: its states, generator, phase, moves and time) |
| LIN-14 | Starting a new game (new game or retry) replaces the kept game. A lost game stays kept on its game-over screen, through leaving and closing the app, until the player starts a new game. | `SavedMatchConverter` (a lost match reopens on `GameOverState`) |
