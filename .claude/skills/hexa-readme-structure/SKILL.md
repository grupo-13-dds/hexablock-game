---
name: hexa-readme-structure
description: Owns the structure of HexaBlock Suite's README.md (assignment §6.1) and the sections no other hexa-* skill owns, namely the title and badges, Description, Demo / Screenshots, Getting Started, Running Tests, Contributing (Conventional Commits, branches, pull requests) and License. It routes the other sections to their owner skills. Use it whenever the README is created, reorganized or checked against §6.1, when setup or test commands change, when the commit, branch or pull-request policy is written or questioned, when badges or the license are added, or when someone asks "what does the README still need?", even if they only mention one section.
---

# hexa-readme-structure

The README is graded section by section against §6.1, in English, in both repositories. This skill keeps the skeleton and writes the practical sections. Every other section has one owner skill, and this skill hands it over instead of writing it.

## The skeleton

Keep these headings, in this order, with §6.1's names, so a grader can tick them off. The rows numbered with a letter are the team's additions, placed so they don't break §6.1's order:

| # | Heading | Owner | What §6.1 asks |
|---|---|---|---|
| 1 | `# HexaBlock Suite` plus badges | this skill | Project name; badges for the CI build status, the kinds of tests and the license |
| 1a | `## Contents` | this skill | Team addition, not in §6.1: links to every section below |
| 2 | `## Description` | this skill | What it is, what it's for, which technologies it uses |
| 3 | `## Demo / Screenshots` | this skill | Screenshots or a GIF of the variants running (game repository only) |
| 4 | `## Architecture` | `hexa-design-docs` | Clean Architecture explained, with the layer diagram embedded |
| 5 | `## Generic Engine` | `hexa-generic-engine-docs` | The engine's generic types, parameters and bounds, how each variant instantiates them, and a link to `docs/EXTENSIBILITY.md` |
| 6 | `## Design Patterns` | `hexa-design-docs` | Each pattern with a short description and a link to its code |
| 7 | `## SOLID Principles` | `hexa-design-docs` | Each principle with a code example |
| 8 | `## AOP` | `hexa-design-docs` | The aspects and the SOLID-based strategy behind them |
| 9 | `## Getting Started` | this skill | Prerequisites, step-by-step install, the command to run locally |
| 10 | `## Running Tests` | this skill | The commands that run the tests |
| 10a | `## Documentation` | this skill | Team addition, not in §6.1: a table of the documents in `docs/` and the root files, each with what it holds |
| 11 | `## AI Usage Documentation` | `hexa-ai-usage-log` | The required summary of AI use, linking `AI_USAGE.md` |
| 12 | `## Contributing` | this skill | Conventional Commits, the branch workflow, the pull-request process |
| 12a | `## Team` | this skill | Team addition, not in §6.1: course, NRC and year, and each member with their GitHub account |
| 13 | `## License` | this skill | The license type |

The three diagrams of §4 must appear in the README as images. The layer and class diagrams go in Architecture, and the extensibility diagram in Generic Engine. `hexa-diagrams` produces them; each section's owner embeds them.

## Writing this skill's sections

- **Badges.** Use shields.io or the CI's own badge URL: the build status of the GitHub Actions workflow, one badge per kind of test the suite has (unit, integration, widget), and the license. A badge must reflect something real; don't add one for tests or a license that doesn't exist yet.
- **Description.** Three or four sentences: one app with hex-puzzle variants on one generic engine, the variants the team implements, Flutter and Dart with a pure-Dart domain, and the separate NestJS backend repository (linked). Then three subsections, kept true to the code and the specs:
  - **Features:** a table of what a player can do, one column per game, each row citing its rule IDs; then whether it works offline.
  - **Levels: bundled, downloaded and offline:** where the levels come from (the bundled file, the backend's copy, FIT-17 and FIT-18), when a download is played, and what happens without a network.
  - **Tech stack and project structure:** one paragraph with the frameworks and the packages each layer uses, the backend's stack and the tooling; then a tree of the tracked top-level folders, each with what it holds.
- **Demo / Screenshots.** One image or GIF per variant, stored in the repository. Leave the heading with a short note until the screenshots are taken on the phone, after the visual polish; never use mock-ups as if they were the app.
- **Getting Started.** The exact SDK versions (Dart 3.11 or later, from `packages/domain/pubspec.yaml`, plus Flutter's version once the app exists), the clone and install steps, and the command that starts the app. Run every command before writing it down.
- **Running Tests.** One command per package (`dart test` inside each `packages/*`, `flutter test` for the app), or a single script if the team adds one. Run them before writing them down.
- **Contributing.** This is the team's written policy, so make it explicit. Where a generic commit or pull-request skill (such as `work-unit-commits` or `chained-pr`) asks for more, such as a linked issue, a `type:*` label or a `CONTRIBUTING.md`, this section wins:
  - Conventional Commits in English (§6.2), for example `feat(engine): add generic HexBoard with axial coordinates` or `test(engine): add unit tests for GameEngine with fake cell type`. List the allowed scopes. §6.2's examples use `engine`, `readme` and `hexa-<variant>`; the team confirms the list.
  - The branch workflow: `main`, reached only through pull requests (the repository has no branch protection, REP-01), how branches are named, and when they merge.
  - The pull-request process: who reviews, which checks must pass (tests in CI, TST-08), and how a PR is merged.
  - The recommended commitlint pre-commit hook, if the team installs it.
- **License.** The type and a link to the `LICENSE` file.

Branch names, commit scopes and the license are the team's choices. Ask, offering two or three options with one recommended, and write only what they chose. A teammate owns the GitHub setup, so align the Contributing section with what they configured.

## Checking the README

1. Compare the headings with the table above: missing, extra or out of order.
2. For this skill's sections, check each item §6.1 asks for, and run the commands in Getting Started and Running Tests.
3. For the other sections, report gaps to their owner skill instead of filling them.

The backend repository's README uses the same structure without Demo / Screenshots; this skill serves the game repository. For prose style only, `cognitive-doc-design` applies when it's installed. It never changes this structure.
