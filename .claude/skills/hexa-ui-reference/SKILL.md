---
name: hexa-ui-reference
description: Points to HexaBlock Suite's approved UI design (a claude.ai Design artifact with every screen, the app icon, the cold-start splash and a motion spec) and turns it into rules for the Flutter app, covering which design board maps to which screen or widget, the colors, type, spacing and motion values to reuse, and what the design shows that the team has not decided yet. Use it whenever a screen, overlay or widget under app/lib is built, restyled or reviewed, when someone asks "how should this screen look?", "what's the transition here?", "which font or color?" or "does this match the design?", when the app icon or splash is made, or before a UI pull request, even if the design isn't mentioned.
---

# hexa-ui-reference

The team's UI reference is a Design artifact on claude.ai: <https://claude.ai/artifact/DyBRoaFEn93w4R8re6S1Jo>. Its boards are live HTML mock-ups with their motion running. This skill says how to read it and what to take from it.

## Why this skill exists

The design was iterated screen by screen until the member approved it. Without a pointer, each agent restyles screens from its own taste, and the app drifts from what the team agreed. The design also carries decisions that are easy to lose, for example no flicker, no loading bar on the splash and no start delay on transitions.

## Reading the design

- Each board is the file `project/<Board>.dc.html`. Its markup has its sizes and colors, and its `<style>` block has its animations.
- The owner, César Reyes, reads it from Claude Code with the artifacts connector: `read_artifact`, or `list_files` and then `read_file`.
- An invited member needs Claude Code signed in to the claude.ai account that was invited, with the same connector. Call `read_shared_artifact` with the slug `6905bdc5-d4d6-4265-8d20-1cba83bcdd20` alone to get the title, then again with `files` and `artifact_title`. Each call asks you to approve the read.
- The artifact is private. If you cannot open it, ask César Reyes to share it, and don't guess the design from this file alone.
- Read the board for the screen you are touching. Also read `Motion.dc.html` (the motion spec) when the change moves anything.
- The mock-ups are 390 × 844 px phones, so 1 px in the design is 1 logical pixel (dp) in Flutter.

## Board to code map

| Design board | Flutter today |
|---|---|
| `Main` (visual system) | `app/lib/theme/game_theme.dart`, `neon_cell_style.dart`, `effects_cell_style.dart`, `neon_panel.dart`, `pill_button.dart` (with `i_pill_icon.dart`), `hex_icon_button.dart`, `neon_floor.dart`, `decorative_loop.dart` (any decorative loop: it follows the effects setting and reduced motion), `skeleton.dart` (server data loading: pulsing blocks, then a 300 ms fade), `neon_hex.dart` (one hexagon in the cell style), `player_avatar.dart`, `page_scaffold.dart` (the frame of a screen that is not a match) |
| `Arranque` (cold-start splash) | `cold_start_splash.dart`, started by `main.dart`'s `runApp` while `_setUpApp` runs; the Android launch background is the theme's night |
| `Icono` (app icon) | `app_icon.dart` (with `GameTheme.iconGround`); the Android `mipmap-*/ic_launcher.png` and `app/windows/runner/resources/app_icon.ico` are rendered from it |
| `Menu` | `home_screen.dart`, `featured_game_card.dart`, `game_picker.dart`, `game_tile.dart`, `home_nav_bar.dart` |
| `Lines`, `Merge`, `Fit` | `lines_screen.dart`, `merge_screen.dart`, `fit_screen.dart`, `match_scaffold.dart`, `match_title_bar.dart`, `match_header.dart`, `elapsed_time.dart`, `board_painter.dart`, `draggable_piece.dart`; the idle hand is `gesture_help.dart` (with `i_gesture_help.dart`, `no_gesture_help.dart`, `gesture_help_switch.dart`), `drag_gesture.dart`, `swipe_gesture.dart` (with `i_hand_gesture.dart`, `hand_spots.dart`) and `pointing_hand.dart`; the board's frame and the tray's slots are `GameTheme.framed` and `GameTheme.inSlot` |
| `Sort` | none yet: a locked "Próximamente" card and screen |
| `Cuenta` | `account_screen.dart` (on `page_scaffold.dart`), `account_button.dart` |
| `Ajustes` | `settings_screen.dart` (on `page_scaffold.dart`), `neon_switch.dart` |
| `Pausa`, `Victoria`, `Derrota` | `pause_overlay.dart`, `victory_overlay.dart`, `defeat_overlay.dart`, `match_end_overlay.dart`, `match_card.dart` (the veil and the opening motion), `match_stat.dart`, `score_count.dart`, `score_to_best.dart`, `victory_emblem.dart`, `confetti.dart`, `star_rating.dart` |
| `Niveles` | `level_grid_screen.dart` (on `match_scaffold.dart`, with the game screens' entrance), `star_rating.dart` (`StarRating.small`), `neon_hex.dart` |
| `Ranking` | `leaderboard_screen.dart` (on `page_scaffold.dart`; its tabs are a `game_picker.dart`), `leaderboard_button.dart`, `player_avatar.dart` |

## What to take as is

- **Colors.** The design uses the Neon Arcade palette already in `GameTheme.neonArcade`. Take colors from the theme, not from the HTML. A color the design uses that the theme lacks, such as the skeleton block `#3A2D68`, gets a named field in the theme, after asking the team for the name (AGENTS.md, "Ask before").
- **Glow.** Neon is soft and steady, about `0 0 12px` at 30–35 % opacity. Nothing flickers.
- **Type.** Fredoka for titles, scores and game names (`GameTheme.displayFont`). Scores use tabular figures. Spanish labels have no "·" separators.
- **Touch targets.** At least 48 dp. Game buttons are pill shaped with a 3D press.
- **Loading.** Data that arrives from the server (ranking, sign-in, synced records) shows skeleton blocks shaped like the content, not a spinner. The blocks pulse slowly (1.8 s) and the content replaces them with a 300 ms fade.
- **Gesture help.** After 6 s without input, a skin-colored pointing hand shows the gesture once (drag in Lines and Fit, swipe in Merge, about 3.2 s), then waits again; any touch hides it. Under reduced motion it stands still. Ajustes has a switch to turn it off (`AppSettings.gestureHelp`, on by default).

## Motion

Take durations and curves from `Motion.dc.html`; opening a game is built in `game_entrance.dart`. The rules that recur across it:

- Transitions start at once, with no wait before they move. Use a fast-start curve, such as `Curves.easeOutCubic` or the design's `cubic-bezier(.1, .9, .25, 1)`, around 350–400 ms.
- Opening a game: the screen fades in from a scale of 1.04 (400 ms), the board grows from 0.9 with a slight overshoot (+80 ms), and the tray or button below rises 18 dp (+160 ms).
- Changing the selected game or a ranking tab slides the content in the direction of the change; the selector's highlight slides with it.
- Cold-start splash, only when the app process starts, never on `AppLifecycleState.resumed`: the three logo hexes drop one after another (90 ms apart), the name fades in, and background hexes float slowly. While the app loads, the logo breathes (scale 1 → 1.045). When the app is ready, the logo grows and everything fades out while the home screen fades in. There is no loading bar and no "Suite".
- Respect reduced motion: with `MediaQuery.disableAnimations`, skip the decorative loops.

## Not decided yet

The design shows some things that are not agreed rules. Ask the team before building them as shown:

- **Language.** The design's text is Spanish; the app is in English today. Translating the app is its own task.
- **Packages.** `flutter_launcher_icons`, `flutter_native_splash` and a Nunito body font appear in the design's notes. Each one is a new dependency or asset, so ask first (AGENTS.md, "Ask before").
- **Game rules.** The design never adds a rule. If a mock-up seems to show a rule that the specs in `docs/` don't have, the specs win; for example, Hexa Sort stays "Próximamente" until it has a spec.
- **The HUD.** It shows only data the games have (score, record, streak, undo and redo, time, moves, stars). Don't add coins or other counters from the mock-ups' references.

## Related skills

- `hexa-code-conventions` for the Dart code of the widgets.
- `hexa-test-conventions` for the widget tests of the screens (TST-06).
- `hexa-ai-usage-log` to log the AI work on the UI.
