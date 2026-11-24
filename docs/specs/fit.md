# Hexa Fit: rules

The rules of Hexa Fit: the player fills a level's figure with the pieces the level gives, as the team decided on 2026-11-05. Each rule has an ID. A change to a rule edits this file first (`AGENTS.md`, hard rule 5), and every test that protects a rule names its ID in a comment.

| ID | Rule | Code |
|---|---|---|
| FIT-01 | A level defines its board shape, its piece list and order, and two limits each for moves and time. The first move limit is the minimum number of moves needed to win. Going over a first limit loses one star; going over a second limit loses two. For now every board is a hexagon. | `FitLevel`, `StarBrackets`, `FitFactory.createBoardBuilder` |
| FIT-02 | Only the level's pieces are given. Every level is designed by hand to be solvable with exactly those pieces: their cells, added up, equal the cells of the figure, and its minimum moves is at least its number of pieces. A level that breaks either is refused. Whether the pieces can really tile the figure is the designer's job; the game does not search for a solution. | `FitFactory.createInitialState` |
| FIT-03 | The pieces come in the order the level defines. Which order does not matter, but it is the same every time the level is played. | `FixedPieceSource`, `FitState.initial` |
| FIT-04 | Up to three pieces are offered at a time. When a piece is placed, its slot is refilled right away with the next piece. When no pieces are left to refill with, the slot stays empty and the remaining pieces are still offered. | `FitRules.replenish`, `FitRules.traySize`, `PieceTray` |
| FIT-05 | A piece can be placed on any set of board cells it fits exactly. A placement is rejected, and changes nothing, if any of its cells is occupied or outside the board. | `FitRules.validate` |
| FIT-06 | Before it is placed, a piece can be rotated 60° left or right. It cannot be mirrored. A placed piece cannot be rotated, moved or removed; only undo takes it back. | `FitPlacement`, `FitRules` |
| FIT-07 | Every piece must be used. The level is won when every piece is placed, which fills the board completely: no holes, no overflow. | `FitState.isComplete`, `FitRules.evaluate` |
| FIT-08 | A level cannot be lost. The player can only go back (undo) or win. | `FitRules.evaluate` |
| FIT-09 | Moves can be undone and redone without limit (assignment, APP-08). | `FitFactory.createSession` (an `UndoableGameSession` with `CommandHistory()`) |
| FIT-10 | Only placements the player makes count as moves: placing 5 pieces is 5 moves. Rotations do not count. Undo never lowers the count: undoing those 5 placements still leaves 5 moves. Redo does not raise it either: redoing them leaves 5 moves. Placing a piece by hand again adds one. | `MoveCounter` (`IMoveCounter`, read as `IMoveCounted`), raised only by `UndoableGameSession.playTurn` for an accepted move; `FitScoring` adds the move being scored |
| FIT-11 | Time runs from the level's start to the win, without paused time. Undo does not change it. | `MatchTimer`, resumed and paused by `UndoableGameSession.transitionTo` as each state's `clockRuns` says (`VictoryState` stops it at the win), `TimedScoring` |
| FIT-12 | Stars are given only after the level is won: at most 3, at least 1. One star only says the level was solved. | `FitScoring` |
| FIT-13 | Moves and time each lose stars on their own: each can lose one star (over its first limit) or two (over its second limit, FIT-01). The losses add up, but a won level always keeps at least 1 star. For example, one star lost to moves and one to time gives 1 star; two lost to each still gives 1 star. | `StarBrackets`, `FitScoring.starsAfterTime`, `TimedScoring` |
| FIT-14 | Fit's score is its stars. A turn earns nothing until the winning turn, which earns the level's stars (FIT-12, FIT-13). A won level records its stars and the time it was beaten in. | `FitScoring`, `FitRules.conclude` (the result's score is the stars), `LevelStarsProgress` (keeps the score as the level's stars) |
| FIT-15 | Time limits and minimum moves differ per level. They tighten as levels get harder, and early levels leave some leeway. | level data (not built yet) |
| FIT-16 | Level 1 is always unlocked. Completing a level, which means winning it (FIT-07), unlocks the next level in the level order: completing level 1 unlocks level 2. | not built yet |
