---
name: hexa-test-conventions
description: HexaBlock Suite's test conventions from the assignment's §3.6, covering should_[expected]_when_[condition] names, Arrange-Act-Assert, testing behavior rather than implementation, the generic engine tested with a fake cell type, stubs for repositories, network and the seeded random source, in-memory repositories for integration tests, widget tests and contract tests. Use it whenever HexaBlock tests are written, reviewed, named or planned, for example a new _test.dart file, a question like "how do I test the engine without a variant?" or "is this test name right?", a failing or flaky test, a coverage question about a variant's rules, or a check of TST-01…08 before delivery, even if nobody says "conventions".
---

# hexa-test-conventions

The team writes the tests. This skill sets how they're written and how Claude reviews them. §7.3 also asks that AI-assisted code be covered by tests the team writes, so the tests double as the team's proof that it understands the code.

## Why these rules

§3.6 grades the suite as an industry-grade one: named, structured, isolated and automated. The engine test with a fake cell type is the strongest evidence that there is one engine and not three games (TST-02, §2). Tests that check behavior survive refactors, and the defense will bring refactors.

## The rules

| ID | Rule |
|---|---|
| TST-04 | Each test is named `should_[expected]_when_[condition]`, in snake_case, for example `should_clear_three_lines_when_piece_completes_all_axes` (§3.6's own example) |
| TST-04 | Each test follows Arrange, Act, Assert, marked with `// Arrange`, `// Act` and `// Assert` comments, with one action under Act |
| TST-04 | Tests check behavior through the public API: returned states, emitted events, thrown errors. They don't read private fields or depend on call order unless the order is the behavior |
| TST-02 | The generic engine is tested with a fake cell type defined in `test/`, and that test imports no variant |
| TST-01 | Every entity and use case has unit tests; every variant's rules have their own: lines on all three axes (Lines), exact coverage of the figure (Fit), the transfer cascade (Sort) |
| TST-03 | External dependencies are replaced by stubs or fakes: repositories, network, and the random source with a fixed seed or a scripted sequence |
| TST-05 | Integration tests run use cases against in-memory repositories, and save then restore progress end to end for each variant |
| TST-06 | Widget tests cover rendering, interaction and navigation: home, game select, level select, match, victory, defeat |
| TST-07 | Contract tests between app and backend, with Pact or an equivalent (recommended, not required) |
| TST-08 | The suite runs headless (`dart test`, `flutter test`), so CI can run it on every pull request |

## How to write them

- **Layout.** `test/` mirrors `lib/`: `lib/geometry/hex_board.dart` is tested in `test/geometry/hex_board_test.dart`. Group a file's tests by the type under test:

  ```dart
  group('HexBoard', () {
    test('should_return_six_neighbors_when_cell_is_inside_the_board', () {
      // Arrange
      final board = StandardBoardBuilder<FakeCell>(radius: 2).build();

      // Act
      final neighbors = board.neighbors(HexCoord.origin);

      // Assert
      expect(neighbors, hasLength(6));
    });
  });
  ```

  The names in this example (`FakeCell`, the constructor arguments) show the form only; the team chooses its own.
- **Determinism.** No real clock, no real randomness, no files or network in domain and application tests. Inject the time and random-source ports and pass stubs. A test that fails sometimes is a defect in the test.
- **Fakes over mocking libraries.** The domain package has no dependencies. Hand-written fakes that implement the ports keep it that way and show the interfaces at work. Adding a mocking package as a `dev_dependency` is a team decision; ask first.
- **Fake cell and fake game.** Define them in the test folder of the package under test, small and neutral (no colors or pieces from a real variant), so a test can't pass by accident through variant logic.
- **Test doubles say so.** Every class a test defines to stand in for a real one (a cell, rules, a random source, a listener, a transition) starts its name with `Fake`, private ones with `_Fake`: `FakeCell`, `FakeRecordingListener`, `_FakeEveryValue`. A reader then never mistakes one for production code. The rest of the name is the team's choice.
- **One reason to fail.** If a test needs several unrelated assertions, it's several tests.
- **Rule IDs.** Each game's rules live in `docs/specs/<game>.md` (`lines.md`, `merge.md`, …), one numbered rule per row: `LIN-01`, `MRG-03`, and a three-letter prefix per game. A test that protects a game rule names it on the first line of its body, as `// Rule: LIN-05.` or `// Rule: MRG-03, MRG-05.`. A rule change edits the spec first (`AGENTS.md`, hard rule 5). A test of something that isn't a game rule (a variant's ID, how a value compares or copies) cites none.

## Reviewing tests

1. Run the suite: `dart test` in each Dart package, `flutter test` in the app. Report the pass and fail counts.
2. List test names that break the naming rule:

   ```bash
   grep -rhoE "test\('[^']+'" packages/*/test | grep -vE "test\('should_[a-z0-9_]+_when_[a-z0-9_]+'"
   ```

3. Read the changed tests against the table above and report each problem with its ID, file and line. Point out missing cases for the rule under test (TST-01), such as one axis of the three, but let the team write them.

Code conventions are `hexa-code-conventions`' job, and layer boundaries `hexa-clean-architecture-check`'s.
