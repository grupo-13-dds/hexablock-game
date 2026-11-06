# play_cli

A temporary terminal tool to play the HexaBlock games with an ASCII board. It
is an outer-layer helper, not part of the product, and will be removed once the
Flutter app exists. Because it is temporary, CI does not run it (a team
decision of 2026-11-05); run its checks by hand after changing it. All game logic stays in `packages/domain`; this tool only
reads input, calls the engine and draws.

## Run

```
cd tools/play_cli
dart pub get
dart run bin/play_cli.dart [--seed N]
```

Without `--seed` the games are seeded from the current time.

## Controls

Main menu: `1` Lines, `2` Merge, `3` Sort, `4` Fit, `q` quit. Sort is not
implemented in the domain yet; choosing it prints a notice.

- **Lines**: `<slot> <row> <pos>` puts the tray piece `slot` with its anchor `@`
  on that cell; `q` returns to the menu. Everything counts from 1: tray slots,
  rows from the top, and positions from the left of each row. Each board row
  shows its number and how many positions it has, for example `row 5 (1..9)`.
  A rejected move names the cell of the piece that doesn't fit.
- **Merge**: `w` north-west, `e` north-east, `a` west, `d` east, `z`
  south-west, `x` south-east; `u` undoes the last move; `q` returns to the menu.
- **Fit**: first choose one of the two sample levels (test data, not the
  game's levels). `<slot> <row> <pos>` places a tray piece with its anchor `@`
  on that cell; `l <slot>` and `r <slot>` turn the piece 60° left or right
  before placing it (turning is not a move); `u` undoes, `y` redoes, `p`
  pauses or resumes, `q` returns to the menu. The screen shows the moves, the
  playing time and, once solved, the stars. Pieces are drawn as letters.

Empty cells are `.`; Lines cells show the first letter of their color.

The tool's clock, `StopwatchClock`, is temporary too and goes with it.

## Checks

```
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```
