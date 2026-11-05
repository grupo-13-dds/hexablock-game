# play_cli

A temporary terminal tool to play the HexaBlock games with an ASCII board. It
is an outer-layer helper, not part of the product, and will be removed once the
Flutter app exists. All game logic stays in `packages/domain`; this tool only
reads input, calls the engine and draws.

## Run

```
cd tools/play_cli
dart pub get
dart run bin/play_cli.dart [--seed N]
```

Without `--seed` the games are seeded from the current time.

## Controls

Main menu: `1` Lines, `2` Merge, `3` Sort, `4` Fit, `q` quit. Sort and Fit are
not implemented in the domain yet; choosing them prints a notice.

- **Lines**: `<slot> <q> <r>` puts the tray piece `slot` with its anchor `@` on
  the cell `(q, r)`; `q` returns to the menu. Each board row shows its `r` and
  the range of `q` it holds.
- **Merge**: `w` north-west, `e` north-east, `a` west, `d` east, `z`
  south-west, `x` south-east; `u` undoes the last move; `q` returns to the menu.

Empty cells are `.`; Lines cells show the first letter of their color.

## Checks

```
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```
