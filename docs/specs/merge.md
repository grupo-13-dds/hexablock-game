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
