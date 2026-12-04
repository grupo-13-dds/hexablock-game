# Hexa Merge: rules

The rules of Hexa Merge (assignment §1.4): the game 2048 on a hexagonal board with six slide directions, as the team confirmed on 2026-11-05. Each rule has an ID. A change to a rule edits this file first (`AGENTS.md`, hard rule 5), and every test that protects a rule names its ID in a comment.

| ID | Rule | Code |
|---|---|---|
| MRG-01 | The board is a hexagon of radius 2: 19 cells. | `MergeFactory` |
| MRG-02 | A tile shows a power of two, 2 or more. Two equal tiles merge into one tile of double value; different tiles never merge. | `MergeTile` |
| MRG-03 | The player slides in one of the six directions, and every tile moves as far as it can. A slide that changes nothing is rejected and changes nothing. A move can only name one of the six directions of the board's grid, so no other direction can be played. | `SlideMove`, `HexDirection`, `MergeRules.validate`, `MergeRules.apply` |
| MRG-04 | Two equal tiles that collide merge. Each tile merges at most once per move, and the pair nearest the edge the tiles move toward merges first. | `MergeRules` |
| MRG-05 | After each accepted move, one new tile appears on a random empty cell: a 2 with probability 9/10, a 4 with probability 1/10. A rejected move spawns nothing. | `MergeRules.replenish`, `MergeTileSource` |
| MRG-06 | A game starts with two tiles. | `MergeRules.startingTiles` |
| MRG-07 | A move scores the sum of the tiles its merges produce. | `MergeScoring` |
| MRG-08 | The game is won when a 2048 tile appears. | `MergeRules` (its `target`, 2048 by default), `MergeRules.evaluate` |
| MRG-09 | The game is lost when no slide would change the board. A full board where two neighbors can still merge is still in play. | `MergeRules.evaluate` |
| MRG-10 | One move can be undone while the match is running. A won or lost game is final: it can't be undone. Redoing it spawns the same tile on the same cell. | `MergeFactory.createSession` (an `UndoableGameSession` with `CommandHistory.limited(1)`), `VictoryState`, `GameOverState` |
| MRG-11 | The same seed gives the same game, spawns included, so a game can be replayed. | `SeededRandom`, made from the seed by `MergeFactory.createInitialState` and held by `MergeState` with its `MergeTileSource`; `MergeRules.replenish` draws the tile, then the cell, from it |
| MRG-12 | The high score is the best score of any finished game; a game with a higher score replaces it. | `Progress.record` (keeps the best result, under no level), `HighScoreProgress.beats` (a higher score) |
| MRG-13 | An unfinished game is kept on the device when the player leaves it or the app closes, with no network needed. Opening Merge again continues it, paused, with the same board, score, move count, time, the same spawns still to come and its undo and redo (MRG-10). A missing, empty or unreadable saved game, or one that cannot be rebuilt into a game, is forgotten and a new game starts. A failed save never stops the game: the move still counts and shows, the failure is logged, and the device keeps the last game it could save. The kept game never changes the high score (MRG-12) until it ends. | `SavedMatchConverter` (captures and restores a match: its timeline of states with their generator, the moves between them, the phase, moves and time), `UndoableGameSession.history` |
| MRG-14 | Starting a new game (new game or retry) replaces the kept game. A won game still shows its victory screen while the app is open, but it is no longer kept: opening Merge again starts a new game. A lost game stays kept on its game-over screen, through leaving and closing the app, until the player starts a new game. | `SavedMatchConverter` (a lost match reopens on `GameOverState`), `MatchPhase.isKept` (false only for a won match), which `KeepMatchAfterActionUseCase` follows to keep or forget the match |
