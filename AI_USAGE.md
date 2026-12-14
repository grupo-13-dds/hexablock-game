# AI Usage

**Repository:** hexablock-game — HexaBlock Suite game client (Flutter)
**Course:** Desarrollo de Software, UCAB, NRC 15671
**Last updated:** 2026-12-11

How the team used AI tools on HexaBlock Suite, as the assignment's section 7.2 requires. The team is responsible for all delivered code, whatever wrote it (§7.1).

## At a glance

As of 2026-12-11:

| | |
|---|---|
| Log | 260 entries, numbered 1 to 259 (99 was given twice), from 2026-11-03 to 2026-12-11: 235 by César Sánchez, 25 by César Reyes. Grouped by phase in the [index](#index-of-the-log-by-phase) |
| Main tool | Claude Code on `claude-opus-5-5`, with subagents on `claude-sonnet-5-5`; eight tools in all, in [Tools](#tools) |
| AI-assisted share | 100 % of the Dart code: all 282 commits on `main` that touch `packages/` or `app/` carry Claude's trailer, adding 89,427 lines; [how it is measured](#ai-assisted-share-of-the-code) |
| AI mistakes logged | 156, of six kinds, the most common being bugs, unchecked claims and over-design; the member caught 84 of them and every case of over-design. See [mistakes by kind](#incorrect-or-suboptimal-results) |
| Prompts that worked best | Seven, with what each produced: [Prompts that worked best](#prompts-that-worked-best) |
| Team reflection | [Written by the team](#team-reflection) on 2026-12-11: faster once the design came from us, and quality held by our rules and reviews |

## Tools

| Tool | Version or model | Role in our workflow | Used by |
|---|---|---|---|
| Claude Code (Anthropic) | `claude-opus-5-5`; `claude-haiku-5-5` once, to discuss entry 74's plan | Design consultation, writing project documentation (README, agent instructions) and repository setup, always reviewed by the member who ran the session | César Sánchez, César Reyes (entries 160 to 168) |
| Claude Code (Anthropic) | `claude-fable-5-2` | Auditing a simplification plan for the domain against the code and the team's decisions, and applying the approved part (entry 99), reviewed by the member who ran the session | César Sánchez |
| Claude (Anthropic), claude.ai project | Sonnet 5.5 and Opus 5.5 | Reviewing the repository against the assignment, design consultation, and preparing the pull request that adds the `CLAUDE.md` bridge, the review subagents and the skills table, always reviewed by the member | César Reyes |
| Claude (Anthropic), design assistant outside Claude Code | `claude-opus-5-5`, with review subagents on Claude Sonnet | Engine redesign and the change spec handed to Claude Code (entry 50); its mistakes are logged in the critical evaluation | César Sánchez |
| Claude Code subagents (Anthropic) | `claude-sonnet-5-5`; `claude-opus-5-5` in entries 160, 161, 164 to 168 | Bounded code writers and reviewers launched by Claude Code with written instructions and a limited set of folders; their output is checked by the parent session before any commit | César Sánchez, César Reyes (entries 160, 161, 164 to 168) |
| Engram (MCP server for Claude Code) | 3.6.0 | Persistent memory across Claude Code sessions: stores the decisions approved in a session so later sessions start from them | César Sánchez |
| Gemini (Google) | Gemini 4 Neon High | Independent audits of merged pull requests, used for many of the team's audits; each report is checked against the code by a Claude Code session before anything changes (entry 229) | César Sánchez |
| gentle-ai | 4.3.1 | Configured César Sánchez's Claude Code workflow until 2026-12-01: the skill registry, session hooks and per-commit review agents. It is a harness around Claude, not a model. Dropped in entry 170 | César Sánchez |

## How we work with AI

| Role | Who | What it does |
|---|---|---|
| Orchestrator | The member who runs the session | Decides the design, writes the requests, reviews every result and approves every push and pull request |
| Writer | The main Claude Code or claude.ai session | Writes code, tests and documentation from the member's request |
| Reviewers | The `verifier` and `extensibility-reviewer` subagents (`.claude/agents/`), the `hexa-clean-architecture-check` skill, Claude Code's `/code-review`, or a second session without the writer's context | Review a change against the assignment, `AGENTS.md` and the variant's spec; before a pull request opens, the four checks in `AGENTS.md` run on its whole diff |

Rules for AI use (the coding rules are in [AGENTS.md](AGENTS.md)):

1. Architecture, generics, patterns and principles are decided by the team; the AI proposes and implements (§7.3).
2. Every change reaches `main` through a pull request that a member reviews.
3. An agent's report is not evidence: the checks are run on disk (entry 17 shows why), and from entry 47 on their result goes in the entry's **Verification** field.
4. No credentials, keys or personal data in prompts or in this file.
5. César Sánchez's sessions follow ODD (Organic Driven Development), a personal Claude Code setup (`.claude/CLAUDE.md`, gitignored) that other members don't need: each task is sized first. A small task (the `git diff` explains it) is done directly with its test. A large task gets a written task document (Specs, Tasks, Log) before any code. These task documents are working notes kept locally in `odd/`, outside git; their Log quotes the member's requests and decisions, and the entries below record what each task produced. Where ODD and `AGENTS.md` disagree, `AGENTS.md` wins (its "Ask before" list).

## Prompts that worked best

§7.3 asks the team to document the prompts that produced the best results. These seven are quoted from the log, with what each one produced. Claude proposed them from the log, and the team confirmed the choice on 2026-12-11.

| Kind of prompt | Prompt (entry) | What it produced |
|---|---|---|
| Ask whether a principle is broken, instead of asking for a fix | "Is it good to call the initial state directly from the engine? does that not make it break DIP?" (71) | The engine lost its hidden dependency on a concrete state, a default Claude Code had called harmless |
| Ask who is responsible for each part | "Who shouuld be responsible for each?" (70) | Two members of the match context that nothing read were removed |
| Ask for the reason behind every choice | "Why TLevel, all, and I mean all, generics MUST be specified and given a reason. If it is a strong one, then go with A" (139) | A standing rule: every generic type parameter must come with a stated reason |
| Name the rule a proposal breaks | "No language shortcuts, this breaks it" (63) | A hand-written GoF iterator instead of wrappers over Dart's own, applying rule 7 that `AGENTS.md` had gained in entry 62 |
| Ask for a report before any change | "end with a report or plan of what truly has to be fixed in contrast with our rules and current state of the repo. DO NOT COMMIT OR PUSH anything. This is only audit and planning" (229) | A verdict on every claim of an outside audit: its top crash was false, and a probe test found a real bug no review had |
| Give the constraint that rules out a shortcut | "If fix one is limiting to newer board shapes the it is not a solution" (242) | Cell images that work for any board shape; on the phone, slide hitches went from 27 to 8 |
| Ask for a plan to judge before building | "Now begin a small draft or report on how it will be done. [...] Is this a justifiable approach?" (118) | A design report comparing four places undo could live, the choice of a type parameter, and a nine-row trade-offs table in the README, before any code |

## Index of the log by phase

| Phase | Dates | Entries | What happened |
|---|---|---|---|
| Repository setup | 11-03 to 11-04 | 1 to 8 | Agent instructions, README skeleton, this file, CI, the first pull requests; César Reyes reviewed the setup (8) |
| First domain | 11-04 to 11-05 | 9 to 48 | The engine, Hexa Lines, Hexa Merge and Hexa Fit in pure Dart, their reviews and fixes, the rule specs, pull request #5 |
| Engine redesign | 11-06 to 11-10 | 49 to 73 | The change spec from a design assistant (50), GoF State and Command, snapshots for undo, the diagrams |
| Grid abstraction and audits | 11-10 to 11-13 | 74 to 117 | Coordinates, axes and directions behind interfaces, a square grid as proof, the domain audits; César Reyes adapted the log's format from other groups' examples (91) and documented ODD (99) |
| Sessions | 11-23 | 118 to 125 | Sessions own the match and the engine owns the board; outcome objects |
| Use cases, adapters and the app | 11-23 to 11-25 | 126 to 149 | The application and adapters packages, the Flutter app, playable Lines, Merge and Fit, the first Fit levels, two layer audits |
| Saved matches | 11-25 to 11-27 | 150 to 159 | Each game reopens where the player left it, offline |
| Backend connection | 11-26 to 11-28 | 160 to 168 | César Reyes: network ports and HTTP gateways, account and leaderboard screens |
| Audit fixes and failure handling | 12-01 | 169 to 186 | Silent retries, logging only at the edges, typed turn events read with a Visitor |
| Motion, sound and the first look | 12-02 to 12-03 | 187 to 216 | Animated beats with sounds, music, the Neon Arcade look, the review fixes before the merge |
| Keep playing, deploy and the neon look | 12-07 to 12-08 | 217 to 228 | Merge goes on after 2048; César Reyes: the deployed backend and the neon 2.5D look in seven phases |
| Performance and polish | 12-08 to 12-09 | 229 to 242 | An outside audit checked, phone performance, Spanish, music, level pages, the launcher icon, smoother boards |
| Level download and delivery | 12-09 to 12-11 | 243 to 259 | César Reyes: a longer splash, then its minimum counted while the app loads (243, 246); César Sánchez: Fit levels from the backend, the delivery documents, the release key and v1.0.0 |

## Usage log

Entries are numbered in order and never renumbered. Corrections are added as dated notes under the entry. From entry 74 on, each entry also names its **branch or pull request** and has a **Verification** field with the checks that were run and their result. Some entries link files that a later change renamed or removed; those links are kept as written, because the entries are history.

Before development started, the design was ideated with Claude Code (`claude-opus-5-5`) between 2026-10-29 and 2026-11-02, which produced `docs/design-baseline.md`; those ideation sessions are not logged entry by entry.

**Deleted references.** `docs/design-baseline.md` was deleted in entry 22 (commit a2f040d) and replaced by [docs/requirements.md](docs/requirements.md). Entries 1 to 21 still cite its decision IDs (D-01 to D-41) and open items (OPEN-01 to OPEN-12); those IDs no longer resolve in the current tree. The entries are kept as written, because they are history. The deleted file can still be read with `git show a2f040d^:docs/design-baseline.md`. Open items that are still open moved to the open questions (Q-1 to Q-7) in `docs/requirements.md`.

### 1. Agent instructions file, AGENTS.md (2026-11-03, César Sánchez)

- **Task:** Recover the planned content of the coding-agent instructions file, which had been left pending in an earlier design session, agree on its rules, and create it.
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "what was the AGENTS.md file going to have inside? i feel like we left that stashed. Try again", then "We also talked about a Claude.md that imports it", and finally "for now, create the AGENTS.md file".
- **Result:** Claude found the plan in an earlier session's transcript and proposed seven hard rules, each with its source in the assignment. After the member's answers it wrote `AGENTS.md`: a project summary, the repository map with each package's allowed dependencies, the per-package commands, six hard rules, the naming and test conventions, and an "Ask before" list.
- **Team changes:** The member approved the seven rules ("i approve them"), had rules 1 and 4 merged into one (leaving six), added naming to the "Ask before" list, and chose one spec file per variant ("explain which option would be recommended for 1, and yes for 2 and 3"). The spec folder and the rule-ID format are still undecided, and the file says so.
- **Lessons or limitations:** Plans discussed but not written down are easy to lose between sessions; Claude could only recover this one from an old transcript.

### 2. Repository setup and README skeleton (2026-11-03, César Sánchez)

- **Task:** Move the project files into this repository and give the README every section the assignment's §6.1 asks for, keeping incomplete sections as a title with a TODO.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "[…] this is the new place, do it. Also please modiy the README.md to have all points asked by the projects file, and whichever part is incomplete so far just leave the title and a TODO on parts we dont have as to keep the stucture"
- **Result:** The project files (agent instructions, the domain package shell, docs and the project's Claude Code skills) were copied into this repository and checked with `dart pub get` and `dart analyze` in `packages/domain`. `dart test` reported "No tests ran", as expected for a package with no code yet. `README.md` was rewritten with the 13 sections of §6.1, filled where facts existed and marked TODO elsewhere.
- **Team changes:** None recorded; the member reviewed the README in the next session (entry 3).
- **Lessons or limitations:** Claude's memory and session history are tied to the folder path, so a move needs them copied or aliased; Claude explained this before copying.

### 3. README completeness review (2026-11-03, César Sánchez)

- **Task:** Check the README against §6.1 and the assignment, give every incomplete part a clear TODO, report any section missing entirely, and confirm that gentle-ai is active in this repository.
- **Tool:** Claude Code, `claude-opus-5-5`, with gentle-ai.
- **Prompt:** "please evaluate the state of the README.md file and check on it's completeness, if any part is incomplete i should have a clear TODO on it. Please inform if there are any whole blocks missing where there is no even a title or a TODO", then "read the whole project for context files which should completely answer most questions, if you found a missing TODO block then add it, also confirm the usage of gentle-ai".
- **Result:** No §6.1 section was missing. Claude found two TODOs hidden in HTML comments (invisible on GitHub) and four gaps no TODO covered: the per-pattern code snippet (§3.3), the class and reason behind each SOLID example (§3.2), install steps for the packages that have no `pubspec.yaml` yet, and the missing explanation of Hexa Merge's absence. It added those TODOs. It also confirmed that gentle-ai 4.3.1 is installed, that its hooks run in this repository, and that its review gate is on by default.
- **Team changes:** None.
- **Lessons or limitations:** The README showed only three games while the assignment requires four; the reduction still needs the teacher's written confirmation.

### 4. This file, AI_USAGE.md (2026-11-03, César Sánchez)

- **Task:** Create the AI usage record the assignment's §7.2 requires, in the format the project's `hexa-ai-usage-log` skill defines, starting from the point the member chose.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Please make sure to comply with the correct AI_USAGE.md file depicted in the project with the current tools provided"
- **Result:** This file, built from the Claude Code session records of 2026-11-03 through the skill's digest script, plus the README's AI Usage Documentation section.
- **Team changes:** None yet.
- **Lessons or limitations:** The log starts on 2026-11-03 by the member's choice. Earlier AI-assisted design sessions (2026-10-29 to 2026-11-02) are not logged here, and their code was deleted on 2026-11-02 so the team could rewrite it.
- **Note (2026-11-03):** The statement that the repository held no AI-written Dart code, which this work wrote into the "AI-assisted share" section and the README's AI Usage section, became false in entry 6, when two Dart scripts written by Claude were committed. Corrected in entry 7; see the "Incorrect or suboptimal results" table.

### 5. CI pipeline with GitHub Actions (2026-11-03, César Sánchez)

- **Task:** Set up a CI pipeline for the repository and explain how to configure it on GitHub.
- **Tool:** Claude Code, `claude-opus-5-5`, with a second Claude Code agent as an independent reviewer.
- **Prompt:** "Now please help with the installation of the CI/CD pipeline for github and how to properly setup"
- **Result:** `.github/workflows/ci.yml` with two jobs. `analyze-and-test` runs `dart pub get`, `dart format`, `dart analyze --fatal-infos` and `dart test` for every package under `packages/`, on Dart 3.11.0 and stable. `commitlint` checks every commit message of a pull request, set up in `package.json`, `package-lock.json` and `commitlint.config.mjs`. Before writing it, Claude found that `dart test` fails on a package with no tests, so the workflow skips it until the first test exists. It also ran the checks on a downloaded Dart 3.11.0 SDK to confirm the minimum version works.
- **Team changes:** The member chose the file name (`ci.yml`), the job name (`analyze-and-test`), the SDK matrix (3.11.0 and stable) and adding commitlint on pull requests, from options Claude offered.
- **Lessons or limitations:** The pipeline was only tested locally; its first real run happens after the push. An independent review caught a setting a single pass missed (see the table below).

### 6. Branches, commits and pull requests #1 and #2 (2026-11-03, César Sánchez)

- **Task:** Commit the work as reviewable units on branches, decide what belongs on each branch, prepare both pull requests, and handle the gentle-ai review requests along the way.
- **Tool:** Claude Code, `claude-opus-5-5`, with gentle-ai's review agents.
- **Prompt:** "Create the branch and commit the changes on it, I'll test the rest on a pull request on my own", "Evaluate if the uncommited files should be on this branch or another one and be commited once the CI is done", "add the commit and then the chore/agent-setup", "Evaluate if the design-baseline.md should be commited and/or if it would break on other agents without this set of contexts", "do mark it sa started" and "Now draft message like the last merge's one for the chore/ merge".
- **Result:** Branch `ci/setup` with three commits: the domain package shell, the CI pipeline, and the docs. Claude found that CI would fail without a package to check, so the package commit went first. Branch `chore/agent-setup` with four commits: `AGENTS.md`, the nine `hexa-*` skills with their two Dart helper scripts (written by Claude in an earlier session), `docs/design-baseline.md`, and requirement AI-01 marked Partial. Claude also drafted the titles and descriptions of pull requests #1 and #2. Three gentle-ai reviews approved the commits with non-blocking findings, listed in pull request #2's description. Separately, Claude added a personal, uncommitted `searcher` agent on a cheaper model for searches.
- **Team changes:** The member chose the branch names and merged both pull requests with merge commits. Claude recommended a full log entry for the design sessions of 2026-10-29 to 2026-11-02. The member chose instead a one-sentence note (under "Usage log"), consistent with their earlier decision that pre-development ideation isn't development. The member also kept gentle-ai's generated `CLAUDE.md` untouched rather than shortening it.
- **Lessons or limitations:** Claude did not update this log or the baseline statuses after these commits, and one of them made a sentence written in entry 4 false; see entry 7.

### 7. Documentation compliance check and corrections (2026-11-03, César Sánchez)

- **Task:** Check the documentation against the assignment, explain why the gaps found had not been handled automatically, and correct them on their own branch.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "check if the current doc files comply with the project's requirements", then "the problematic changes named before, like the incongruent parts of readme.md, ai_usage.md, missing work entries and stale statuses were supposed to be automatically handled, why weren't they", then "do fix those […] also please log the error you commited and how it was discovered and fixed as per the project's guidelines".
- **Result:** Claude found three problems. The README and this file claimed the repository held no AI-written Dart code. This log had no entries after entry 5. Four baseline requirements (DOC-01, DOC-02, TST-08, REP-01) were still marked "Not started". Claude explained the cause: the `hexa-ai-usage-log` and `hexa-baseline-keeper` skills only run when the agent applies their triggers, and Claude had not applied them after entry 5. On branch `docs/fix-ai-usage`, this entry and entry 6 were added, the false claim corrected here and in the README, the four statuses set to Partial, and a closing rule added to `AGENTS.md`.
- **Team changes:** The member asked for the fixes on their own branch, chose its name, and approved the shared rule in `AGENTS.md`. They also reported that `main` can't be protected yet: branch protection needs a public repository or a paid GitHub plan.
- **Lessons or limitations:** Skills are instructions, not automation; nothing runs them unless the agent applies them. Prevention: a rule in `AGENTS.md` and a memory note in the member's Claude Code setup. Each commit includes its own AI log entry, the requirement statuses it moves, and fixes to any claim in the README or this file that it makes false.

### 8. Review of the repository setup and team decisions (2026-11-04, César Reyes)

- **Task:** Review the repository work done so far (skills, CI, design baseline, AGENTS.md) against the team's harness and the assignment, and settle scope, method and diagram tool.
- **Tool:** Claude (claude.ai project), Sonnet 5.5 and Opus 5.5.
- **Prompt:** (paraphrase) "Review what César did on GitHub: which skills there are, what we should take, what the domain and CI are, whether to make the repositories public, and whether Gentle AI is needed."
- **Result:** A review report of both repositories; an explanation of the domain layer and CI; a recommendation to keep the repositories private and ask the teacher about branch protection; adoption of the nine `hexa-*` skills; a `CLAUDE.md` bridge and a skills table in `AGENTS.md` so the skills also serve members who don't use Claude Code. Claude then wrote the pull request that adds them (`CLAUDE.md`, the `verifier` and `extensibility-reviewer` subagents translated to English, the skills table, and a CI step that fails when a package has code in `lib/` but no tests); the member reviewed it.
- **Team changes:** The member put the public-versus-private repository decision on hold until the teacher answers, since branch protection on a private organization repository needs a paid plan. The member chose to keep ODD task documents and per-variant spec files together.
- **Lessons or limitations:** None so far.

### 9. Domain redesign for the first implementation, iteration 1 (2026-11-04, César Sánchez)

- **Task:** Turn the team's 18-point request for the domain layer into recorded design decisions before any code: which patterns go where, the folder layout, the names, and the bounds on the generics.
- **Tool:** Claude Code, `claude-opus-5-5`, with the `hexa-baseline-keeper` skill.
- **Prompt:** "Re-scan the project. Secondly, begin the implementation of the following elements using the described patterns for the domain layer, on each variable case make at least two variants." This was followed by 18 points, among them: "Abstract Factory pattern (IGameVariantFactory<TCell,TMove,TPiece,TState>) for the production of the family of games, Fit, Lines, Sort and Merge (As a team we decided to do all 4 to have a more robust defence)" and "Flyweight is only encouraged to optimize the use of the HexCoords, analyze if it's necessary and if the contribution is substantial".
- **Result:** Claude compared the request with the baseline and listed where they conflicted: immutable states (D-06), Menu and Resolving outside the domain (D-12), the iterator as board methods (D-18), and inheritance only in `TurnTemplate` (D-19). It also found that `FileBoardBuilder` can't live in the domain (no `dart:io`), and that the `@nonVirtual` annotation needs a package. It asked the member six questions: variants, mutability, states, decorator base, folders and names. Then it recorded D-25…D-37 in `docs/design-baseline.md`, rewrote its section 4 as the design the code follows, closed OPEN-01, 06, 09 and 10, and opened OPEN-12. It also updated the architecture checker and the code-conventions skill for the new folders.
- **Team changes:** The member chose Lines and Merge, mutable objects with `IClonable`, layered folders and the decorator base class. The member approved the name list after asking for an explanation of the new geometry and board classes. On the states, the member left the choice to Claude provided it was defensible: all six states are in the domain. The member also had their name and an iteration number added to the branch name, to compare this take with the other members' takes.
- **Lessons or limitations:** Several of the request's examples contradicted earlier recorded decisions; listing each conflict before coding kept the baseline as the single design. The scoring values, piece catalog and spawn weights are left to the team (OPEN-12), so the code marks its defaults as TENTATIVE.

### 10. Domain core, part 1: contracts, capabilities, geometry and board (2026-11-04, César Sánchez)

- **Task:** Implement the bounds, the capabilities, the hexagonal geometry (with the shape Composite) and the board with its builders and iterators, with unit tests (task T2 of the iteration-1 tracking document).
- **Tool:** a Claude Code subagent on `claude-sonnet-5-5`, working from the design in baseline section 4 and the instructions Claude (`claude-opus-5-5`) wrote for it; the `hexa-code-conventions` and `hexa-test-conventions` skills.
- **Prompt:** (paraphrase) Implement baseline sections 4.1–4.4 exactly as named, in pure Dart with no packages, one public type per file, tests first, and run format, analyze, the tests and the import checker; this followed the member's request quoted in entry 9.
- **Result:** `lib/contracts` (`IClonable`, `IMergeable`), `lib/capabilities` (`IUndoable`, `ITimed`, `IRandomSeeded`, `IRotatable`), `lib/geometry` (`HexCoord`, `HexAxis`, `IHexShapeComponent`, `HexCell`, `CompositeShape`, `ShapeOutlines`) and `lib/board` (`HexBoard`, `IHexIterator`, `AxisLineIterator`, `RingIterator`, `IBoardBuilder`, `ShapeBoardBuilder`, `LayoutBoardBuilder`), with tests. They include a radius-4 hexagon with 61 cells and 27 lines over the three axes, outlines with gaps split into separate lines, and iterators unaffected by later board changes. Claude re-ran the suite before committing: 138 tests passed in the whole core.
- **Team changes:** None yet; the member reviews this take and compares it with the other members' takes.
- **Lessons or limitations:** Fixing every name and folder in the baseline before delegating let the writer work without inventing names.

### 11. Domain core, part 2: the engine (2026-11-04, César Sánchez)

- **Task:** Implement the generic engine with the turn Template Method, the six match states, Command + Memento, the domain events and the two rule decorators, tested on a fake game (task T3).
- **Tool:** a Claude Code subagent on `claude-sonnet-5-5`, working from the design in baseline section 4 and the instructions Claude (`claude-opus-5-5`) wrote for it; the `hexa-code-conventions` and `hexa-test-conventions` skills.
- **Prompt:** (paraphrase) Implement baseline section 4.5 exactly as named, and test the engine with a fake game defined in the tests so that it depends on no variant.
- **Result:** `lib/engine` with `GameEngine`, `IGameRules`, `TurnTemplate`, `TurnResult`, `Validation`, `Outcome`, `IGameState`, `IClock`, `MatchTimer`, plus `states/` (`IMatchState`, `IMatchControl`, the six states), `commands/` (`ICommand`, `MoveCommand`, `StateMemento`, `CommandHistory`), `events/` (three interfaces, seven engine events) and `decorators/` (`GameRulesDecorator`, `TimedRulesDecorator`, `BonusMultiplierDecorator`). The tests use a counter game in `test/engine/fake_game.dart`. They cover the turn order, rejected moves leaving the state unchanged, every state transition, a move replayed from a listener during `ResolvingState` being rejected, undo and redo restoring the exact state, and both decorators. The writer added `transition` to `IMatchControl` so that `PlayingState` can enter `ResolvingState` while the rules run.
- **Team changes:** None yet.
- **Lessons or limitations:** A listener that answers every `MoveRejected` by playing again recurses without end; the engine doesn't guard against that misuse yet (tracked in the iteration-1 document).

### 12. Domain core, part 3: shared pieces, sources, scoring, progress and the factory (2026-11-04, César Sánchez)

- **Task:** Implement what the variants share: pieces, the random source, two piece sources, the scoring and progress strategies and the Abstract Factory interface, with tests (task T4).
- **Tool:** a Claude Code subagent on `claude-sonnet-5-5`, working from the design in baseline section 4 and the instructions Claude (`claude-opus-5-5`) wrote for it; the `hexa-code-conventions` and `hexa-test-conventions` skills.
- **Prompt:** (paraphrase) Implement baseline section 4.6 exactly as named, with a deterministic seeded generator citing its algorithm.
- **Result:** `lib/shared`:
  - `Piece`, `GameId`, `IRandomSource` and `SeededRandom`. `SeededRandom` uses mulberry32 and cites it in a comment; its outputs match the reference values for seeds 1 and 12345.
  - `IPieceSource`, `WeightedPieceSource` and `FixedPieceSource`.
  - `IScoringPolicy`, `GameResult`, `Progress`, `IProgressModel`, `HighScoreProgress`, `LevelStarsProgress` and `IGameVariantFactory`.

  The tests use a stub random source for the weighted pick.
- **Team changes:** None yet.
- **Lessons or limitations:** Dart's integers are 64-bit, so the 32-bit generator needs explicit masking to match the reference.

### 13. Hexa Lines variant (2026-11-04, César Sánchez)

- **Task:** Implement Hexa Lines on the generic engine, with its rules, scoring and factory, and a test that plays whole games (task T5).
- **Tool:** a Claude Code subagent on `claude-sonnet-5-5`, one of two writers running in parallel on separate folders, working from baseline section 4.7 and the instructions Claude (`claude-opus-5-5`) wrote for it; the `hexa-code-conventions` and `hexa-test-conventions` skills.
- **Prompt:** (paraphrase) Implement the Lines column of baseline section 4.7, reusing the core. That means `AxisLineIterator` for full lines, `WeightedPieceSource`, `SeededRandom`, `TurnTemplate`, and `BonusMultiplierDecorator` for the streak. The prompt quoted the assignment's §1.1 rules.
- **Result:** `lib/variants/lines`: `Color`, `LinesConfig`, `LinesState`, `PlacePiece`, `LinesRules`, `LinesScoring`, `LinesFactory`, and the events `PiecePlaced`, `LinesCleared`, `TrayRefilled`. The rules test lines cleared on each of the three axes, a combo, a cell shared by two lines cleared once, rejections, the tray refill, game over and the streak multiplier. `lines_factory_test.dart` plays a 7-move game to an expected score of 38, with the arithmetic in comments, plus edge cases that end in `GameOverState` with `MatchLost`. The scoring values and the piece catalog are marked TENTATIVE (OPEN-12). Claude re-ran the full suite before committing: 220 tests passed.
- **Team changes:** None yet.
- **Lessons or limitations:** A full line clears at once, so a Lines board never fills completely. A test of losing needs a multi-cell piece and isolated empty cells.

### 14. Hexa Merge variant (2026-11-04, César Sánchez)

- **Task:** Implement Hexa Merge on the generic engine, with its slide-and-merge rule written against the `IMergeable` bound, one-move undo and a test that plays whole games (task T6).
- **Tool:** a Claude Code subagent on `claude-sonnet-5-5`, one of two writers running in parallel on separate folders, working from baseline section 4.7 and the instructions Claude (`claude-opus-5-5`) wrote for it; the `hexa-code-conventions` and `hexa-test-conventions` skills.
- **Prompt:** (paraphrase) Implement the Merge column of baseline section 4.7: `MergeRules<TTile extends IMergeable<TTile>>`, slides along the lines from `AxisLineIterator`, spawns through `WeightedPieceSource` and `SeededRandom`, and `CommandHistory(maxDepth: 1)`. The prompt quoted the assignment's §1.4 rules.
- **Result:** `lib/variants/merge`: `MergeTile`, `MergeConfig`, `MergeState`, `SlideMove`, `MergeRules`, `MergeScoring`, `MergeFactory`, and the events `TilesMerged`, `TileSpawned`. The rules, state, events and scoring are generic over the tile, and `MergeScoring` reads a tile's value through a function. The tests cover:
  - slides in all six directions;
  - the 2048 rules: 2+2+2 merges the leading pair, and 2+2+2+2 gives 4+4;
  - a rejected move that changes nothing, a win on the target and a blocked board.

  `merge_factory_test.dart` plays a five-slide game to an expected score of 56 and `VictoryState`, plus edge cases: undo restores the exact state, a second undo fails, redo replays the same spawn, and a blocked board ends in `GameOverState`. The spawn weights and the number of starting tiles are marked TENTATIVE (OPEN-12).
- **Team changes:** None yet.
- **Lessons or limitations:** The core's lines run along each axis's positive step, so a slide in that direction must read each line backwards to start at the leading edge.

### 15. Bounded generics re-checked, and review fixes (2026-11-04, César Sánchez)

- **Task:** Remove the runtime type checks the extensibility review found in `HexBoard.clone` and `Piece.clone`, re-check every type parameter for a missing bound, and fix what the per-commit gentle-ai reviews of commits 1 and 2 found.
- **Tool:** Claude Code, `claude-opus-5-5` (audit, decision D-38 and baseline section 4.9), and a Claude Code subagent on `claude-sonnet-5-5` (the code changes); the `extensibility-reviewer` and gentle-ai review agents found the problems.
- **Prompt:** "The clone issue seems like it's not using bounded generics, why", then "The first option, and re-evaluate the usage of bounded, log this mistake on your part also and the fix. The usage of bounded is crucial for exactly this type of cases, check other classes and asses why there shouldn't be one rather than why there should in order to scrutinize the judgement call".
- **Result:** Claude audited every type parameter by asking why it should not be bounded, and recorded the result as baseline section 4.9 and decision D-38. The changes were:
  - `TCell extends IClonable<TCell>` on the board and on everything that carries a cell, so `HexBoard.clone` and `Piece.clone` call `clone()` with no runtime test or cast.
  - `TMove` and `TPiece` bounded to `Object`.
  - `IMergeable<T>` extends `IClonable<T>`, because Dart has no intersection bounds.
  - `Color` and `MergeTile` return themselves from `clone()`.

  The fixes from the reviews were:
  - A second `fromLayout` on the same `LayoutBoardBuilder` no longer keeps the earlier layout's cells.
  - Tests for the negative ring distance, the exact runs of an outline with a gap, and a one-step composite rotation.
  - The import checker accepts any `variants/<name>` folder instead of four hard-coded names, checked on a scratch fixture.

  The suite then had 225 passing tests.
- **Team changes:** The member rejected the runtime check, chose the bound over an injected copy function, and asked for every type parameter to be scrutinized.
- **Lessons or limitations:** Claude judged bounds by "does a variant need it?" instead of "does generic code need a capability?", and fixed `TCell extends Object` in its own decision and instructions. The writer then had no way to copy cells except a runtime check. Asking why a parameter should *not* be bounded is the stricter test.

### 16. Engine fixes from the commit-by-commit reviews (2026-11-04, César Sánchez)

- **Task:** Fix what gentle-ai's review of the engine commit found: redo outside `ResolvingState`, a rejected redo's double rejection and lost outcome, and a throwing listener leaving the match inconsistent. Also fix the known loop where a listener replays a move on every rejection.
- **Tool:** a Claude Code subagent on `claude-sonnet-5-5`, working from the review findings that Claude (`claude-opus-5-5`) passed on; gentle-ai's reliability review found the problems.
- **Prompt:** (paraphrase) Fix the four findings with a failing test first for each, inside `engine/` only. Claude then asked the member before keeping the engine interface change, since `AGENTS.md` says to ask first.
- **Result:**
  - Redo now runs inside `ResolvingState`.
  - A rejected redo publishes exactly one `MoveRejected` and ends the match when the rules say so.
  - The engine sets the match state from the turn's outcome *before* publishing events, then rethrows a listener's exception.
  - While events are being published, actions requested by listeners are refused with no new rejection, so no endless chain can start.

  To make that possible, `IMatchControl.playMove` and `redoMove` take the state's transition rule as a `landOn` callback (D-39). 233 tests pass.
- **Team changes:** The member asked for an explanation of the interface change and chose the callback over a two-phase alternative.
- **Lessons or limitations:** The writer wrote the fixes before the tests and confirmed RED afterwards by stashing `lib/`, so the tests did not drive the design. A listener that throws still stops delivery of the turn's remaining events; that behavior is not tested.

### 17. Polish from the per-commit reviews (2026-11-04, César Sánchez)

- **Task:** Address the remaining suggestions from gentle-ai's reviews of the shared, Lines and Merge commits.
- **Tool:** a Claude Code subagent on `claude-sonnet-5-5` for the changes; Claude (`claude-opus-5-5`) checked the result and wrote one missing test.
- **Prompt:** (paraphrase) Fix the seven listed findings in `shared`, `variants/lines` and `variants/merge`, with tests.
- **Result:**
  - **Shared:** clearer progress tests, plus new tests for the sources copying their input, the read-only stars map and `GameResult`.
  - **Lines:** `LinesConfig` now rejects an empty catalog, non-positive weights and negative scores. The game-over check now uses the same rule as move validation, so a piece whose only fit has its anchor outside the outline no longer loses the match early.
  - **Merge:** stronger undo and `TilesMerged` tests, and `MergeTile` enforces powers of two with an error rather than only an assert.
  - **Baseline:** OPEN-05 now records the review finding that `FixedPieceSource` keeps its position outside the game state, which Fit's design must solve.

  250 tests pass.
- **Team changes:** None.
- **Lessons or limitations:** The writer reported a test for the game-over fix that it had not written. Claude found this by searching for the test before committing, wrote the test, and confirmed that it fails on the old code and passes on the fix.

### 18. Fixes from the review of the fix commits (2026-11-04, César Sánchez)

- **Task:** Fix the two warnings from gentle-ai's review of commits 6aefc66, ca6758c and 57d8e45, which had been too large to review with the rest of the branch.
- **Tool:** Claude Code, `claude-opus-5-5`, with gentle-ai's reliability review.
- **Prompt:** (paraphrase) Fix the review's warnings after the member approved the review.
- **Result:** The engine resets its last turn result before each command, so a command that reports no result fails fast instead of replaying the previous turn. `LayoutBoardBuilder.withShape` no longer drops cells silently: a cell left outside the new outline makes `build()` throw, as in `ShapeBoardBuilder`. Two tests pin that behavior. 251 tests pass. The review's third note is left open: `undo` still publishes `StateRestored` before the match state changes, unlike play and redo after D-39, and fixing it would change `IMatchControl` again.
- **Team changes:** None yet.
- **Lessons or limitations:** A fix that makes one case convenient (dropping cells so that the board builds) can silently lose data in another case; failing loudly was the safer rule.

### 19. Class diagram of the domain layer (2026-11-04, César Sánchez)

- **Task:** Produce the class diagram §4.1 asks for, drawn from the code.
- **Tool:** Claude Code, `claude-opus-5-5`, with the `hexa-diagrams` skill and mermaid-cli 12.0.0 for the export.
- **Prompt:** "give me the class diagram"
- **Result:** `docs/class-diagram.mmd` and `docs/class-diagram.svg`. They show all 86 public types of `packages/domain`, one namespace per folder, with generics in the class names and how Lines and Merge instantiate them. They use every relationship kind: inheritance, implementation, association, aggregation, composition and dependency. Pattern roles are in notes, and a legend note marks the domain-layer color. A script checked that every class in the code appears in the diagram and that every class in the diagram exists in the code: the only missing class, `GameId`, was added.
- **Team changes:** Claude offered to add three smaller focused diagrams next to the complete one. The member chose to keep only the complete diagram.
- **Lessons or limitations:** With about 150 relationships, Mermaid's automatic layout routes long edges across the whole canvas, so the SVG has to be read zoomed in. Bounds aren't drawn (a Mermaid limit accepted in D-21); baseline section 4.9 lists them.

### 20. States that only decide, and fewer builders (2026-11-04, César Sánchez)

- **Task:** Rework the State pattern so the states only decide transitions and the engine never names a concrete state. Remove the builder that did nothing for Lines and Merge, and rename the text-layout builder.
- **Tool:** Claude Code, `claude-opus-5-5` (the design discussion, decisions D-40 and D-41, the diagram update), and a Claude Code subagent on `claude-sonnet-5-5` (the code).
- **Prompt:** "I fail to see why IMatchControl exists, a state never calls the inside of it's parent object, quite the opposite, the engine would call the state's", then, on Claude's first sketch, "The engine cannot be the one inserting it's own's states", then "Yes on 1, layoutboardbuilder can be name FixedBoardBuilder or FileBoardBuilder, adn yes on 3".
- **Result:**
  - **States:** `IMatchState` is now a pure decision interface (`start`, `beginTurn`, `endTurn`, `pause`, `resume`, `afterUndo`, `allowsUndo`, `refusalReason`), and the six states hold no engine reference.
  - **Engine:** `GameEngine` runs the rules, the history and the clock. It stores whatever state each transition returns and receives its first state from outside. A test reads `game_engine.dart` and confirms it names no concrete state.
  - **Removed:** `IMatchControl` and the engine's private control class. D-39's guarantees still hold: the state is stored before events go out, nested calls from listeners are refused, and a throwing listener leaves the engine consistent.
  - **Builders:** `ShapeBoardBuilder` and the factories' `createBoardBuilder` are gone, and the factories create the board directly. `LayoutBoardBuilder` is now `FixedBoardBuilder`.
  - **Diagram:** the class diagram was updated to match.

  262 tests pass.
- **Team changes:** The member rejected the original design, in which the states called back into the engine, and then rejected Claude's first proposal, in which the engine created a state itself. The member also found that `ShapeBoardBuilder` had no real use, and chose the name `FixedBoardBuilder`.
- **Lessons or limitations:** Claude's earlier answers defended `IMatchControl` and `ShapeBoardBuilder` instead of questioning them. Each had a reasonable-sounding purpose, but neither did anything the simpler design couldn't do. Removing them shrank the code. Until Fit and Sort add level builders, `IBoardBuilder` has a single implementation.

### 21. Boards, configs and piece sources redesigned, and a class audit (2026-11-04, César Sánchez)

- **Task:** Make `IBoardBuilder` the one way to build boards, shared by every variant with the same board. Remove the configuration classes, and give each variant its own piece source. Audit every domain class for bloat.
- **Tool:** Claude Code, `claude-opus-5-5` (plan, review of the result, one revert), and Claude Code subagents on `claude-sonnet-5-5` (the class audit, read-only; the code changes).
- **Prompt:** "Completely delete the use of ShapeOutlines and ShapeBoardBuilder, two different builders makes no sense, keep just the IBoardBuilders, remove the LinesConfig class." Then "the factories are ment to produce the object relevant to a variant, not to hold board creation logic or piece's for that matter, or points, for example, so remove both and analyze more incongruent code". Then "If many variants can share a single IBoardBuilder then they should, the extensibility means that new heavily different way to generate boards should be possible, not that all 4 use a different one even when the board is the same."
- **Result:**
  - **Builders:** one shared `StandardBoardBuilder` (a hexagon of a given radius, with a generic `scatter` step that places Merge's starting tiles). `FixedBoardBuilder` builds from a fixed text source. `IBoardBuilder` is now `place`, `scatter` and `build`, and the factories produce the builder again (`createBoardBuilder`).
  - **Removed:** `ShapeOutlines`, `LinesConfig` and `MergeConfig`.
  - **Piece sources:** `LinesPieceSource` and `MergeTileSource` own their catalogs and odds, delegating the weighted pick to `WeightedPieceSource`.
  - **Where the values went:** the points live in `LinesScoring`, the tray size and streak values in `LinesRules`, and the target and starting tiles in `MergeRules`.
  - **Ports:** `IRandomSource` and `IClock` moved to `contracts/`, so the builder can use randomness and both ports sit together.
  - **Audit:** a read-only audit of all 85 types ran. Following the member's rule, classes meant for Fit and Sort were kept.
  - **Diagram:** the class diagram was updated to match the code.

  261 tests pass, and the scripted games give the same results as before.
- **Team changes:**
  - The member rejected one builder per variant ("If many variants can share a single IBoardBuilder then they should").
  - The member kept every class meant for unbuilt variants, against the audit's advice to remove them.
  - The member chose the names `StandardBoardBuilder` and `FixedBoardBuilder`, and had the scatter step placed in the builder.
  - Claude reverted a slide cache it had asked the writer for. It gave `MergeRules` hidden state and saved nothing on a 19-cell board.
- **Lessons or limitations:** Claude designed classes that no code needed, and then defended them when questioned:
  - `ShapeOutlines`, `ShapeBoardBuilder`, `IMatchControl`, `LinesConfig` and `MergeConfig`;
  - the triangle and parallelogram outlines;
  - a speculative cache.

  Each had a plausible justification, but none did work the simpler design couldn't do. The configuration classes also put game rules (points, tray size, target) in the wrong objects. The fix was the member's rule: a class must earn its place through the code that uses it.
- **Note (2026-11-04):** The member asked to "Make sure that the Undoable clause is still applied uniformally". Claude checked it. Undo reaches every variant through the same path: the factory's `createHistory()`, the engine's `CommandHistory` and `IUndoable`, and the match states' `allowsUndo`. Merge's one-move undo was already tested. Lines had no engine-level test of its refusal, so Claude added one and confirmed it fails if Lines is wrongly given a history.

### 22. Design baseline deleted (2026-11-04, César Sánchez)

- **Task:** Evaluate whether `docs/design-baseline.md` should be deleted, and act on the decision.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Analyze the baseline.md file since a los of things seem to be contradictory and are affecting performance greatly, evaluate if it would be better off deleted."
- **Result:** Claude found the baseline was 349 lines (about 45 KB) and was cited by five skills and `AGENTS.md`. It contained several kinds of contradiction:
  - decisions replaced without being marked as replaced (immutable states, Menu and Resolving outside the domain, old shape names);
  - classes that don't exist (`IStarPolicy`);
  - an outdated plan for the outer layers;
  - a design section that duplicated the code and had to be rewritten by hand after every refactor.

  The member chose to delete it. The changes:
  - The baseline and the `hexa-baseline-keeper` skill are gone.
  - `docs/requirements.md` keeps only the assignment checklist, with corrected statuses, and the seven questions still open.
  - The bounds study moved to the README's Generic Engine section, where the assignment requires it (GEN-06).
  - Every skill, `AGENTS.md` and the import checker now cite `docs/requirements.md` or plain rules instead of decision IDs.
- **Team changes:** The member chose deletion over slimming the file.
- **Lessons or limitations:** Claude grew the baseline as a second copy of the design and kept appending decisions without marking the ones they replaced. Agents then read contradictory rows as current; several of Claude's own mistakes this session came from following a row the code had overtaken. Earlier log entries still cite decision IDs from the deleted file; git history keeps it.
- **Note (2026-11-04):** gentle-ai's review of this change found that TST-08 had been carried over from the baseline as "no tests yet". CI already ran the domain tests on every pull request, so the row is now Done. The review's other warning, that `StandardBoardBuilder` might not exist, was a false alarm: the class came in an earlier commit outside the reviewed range.

### 23. Domain evaluation, test summary and a temporary play CLI (2026-11-04, César Sánchez)

- **Task:** Evaluate the domain layer (complete parts, gaps, risks, AI leftovers), summarize what the tests cover, and build a temporary terminal program to play the games on an ASCII board.
- **Tool:** Claude Code, `claude-opus-5-5` (the evaluation and the test summary, given in the conversation), and a Claude Code subagent on `claude-sonnet-5-5` (the CLI).
- **Prompt:** "Evaluate the current state of the domain layer, what is left to implement, like repositories and the such. […] And please provide a temporary "play" CLI interface for lines, sort, merge and fit, please include an ascii board in it".
- **Result:** `tools/play_cli/` is a separate Dart package, outside the Clean Architecture packages, that depends on the domain by path. It shows a menu of the four games and draws the hexagonal board in ASCII with coordinate guides. Lines is played with `<slot> <q> <r>` and shows its tray; Merge uses six direction keys and one-move undo. Sort and Fit print "not implemented yet", since their rules don't exist. Each game is assembled only from its factory's products and the engine. The CLI has two renderer tests, and Claude ran a Merge session itself.
- **Team changes:** The member chose to list Sort and Fit as not implemented rather than invent their rules, and chose `tools/play_cli/` as the location.
- **Lessons or limitations:** Merge's victory and game over, and Lines' game over, were not played through the CLI. The tool is temporary and outside CI, which only checks `packages/*`.

### 24. Composite renamed into one family, and stale names in the skills (2026-11-04, César Sánchez)

- **Task:** Rename the shape Composite so its three roles read as one family, and remove names of deleted types from the skills.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "What is HexAxis, i don't like the name of IHexShapeComponent and HexCell and CompositeShape, they seem like the are not related when they are"; the member chose "IHexShape / HexShapeCell / HexShapeComposite".
- **Result:** `IHexShapeComponent` is now `IHexShape`, `HexCell` is now `HexShapeCell`, and `CompositeShape` is now `HexShapeComposite`. The files, imports, tests, CLI and class diagram are updated. The skills no longer mention `IShape`, `TLevel`, `IVariantFactory` or `HexagonShape`, names from earlier designs that the evaluation in entry 23 found. 262 domain tests and the CLI tests pass.
- **Team changes:** The member found that the three names didn't read as related and chose the new names.
- **Lessons or limitations:** The old leaf name `HexCell` was easy to confuse with a board cell (`TCell`). The stale names in the skills had survived two earlier cleanups, because those cleanups searched only for the names just removed.

### 25. Play CLI: coordinates the player can read (2026-11-04, César Sánchez)

- **Task:** Find out why most of the member's moves in a Lines session were rejected, and fix the cause.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** the member pasted a long Lines session and wrote "Look at the many errors".
- **Result:** Claude checked every rejection: all of them were correct rules, and the game was never stuck. The yellow piece still fitted on row r=-3 and row r=1. The cause was the CLI from entry 23. Each row is indented to form a hexagon, and each row starts at a different axial `q`, so `q` couldn't be read off the board. Rejections also named a piece cell the player never typed. Now:
  - The board labels each row `row N (1..n)`, and the player types `<slot> <row> <pos>`, all counted from 1. The CLI converts these to axial coordinates.
  - Every message uses the same terms. A rejection names the anchor and the piece cell that is already filled, or says the piece would stick out of the board.
  - The domain is unchanged. Two new tests check the row and position conversion.
- **Team changes:** The member chose visible row and position input and messages that name the failing cell.
- **Lessons or limitations:** The first CLI was checked only with scripted runs that used coordinates Claude already knew. A real player found the coordinates unusable within one session.

### 26. Play CLI fixes from the per-commit reviews (2026-11-04, César Sánchez)

- **Task:** Fix the six real problems gentle-ai's reviews found in the temporary play CLI (commits 2eaac48 and 5463b6d), and prove the fixes with scripted tests.
- **Tool:** Claude Code, `claude-opus-5-5`, with gentle-ai's reliability reviews.
- **Prompt:** "Yes, of course you should fix these domain errors" (the problems were in the CLI, not the domain; Claude said so).
- **Result:** The fixes, all in the CLI (the domain is unchanged):
  - The screens detect the end of a match by its state type, not by a name string.
  - Merge ends on a victory, and offers undo or quit on a game over.
  - Merge says "Slid …" only when the engine accepts the slide.
  - Slot input is range-checked.
  - An invalid `--seed` stops the program with exit code 64 instead of being silently ignored.

  The screens accept a ready-built engine for tests. Six new scripted tests cover a Lines game over, every Lines rejection message, a Merge victory, a rejected slide and a blocked Merge board, plus the seed error. All 10 CLI tests pass.
- **Team changes:** The member asked for all the fixes.
- **Lessons or limitations:** Claude's first blocked-board test used a target tile that was already on the board, so the rules correctly declared a victory; the test, not the CLI, was wrong. The new tests don't compile against the old CLI, so they prove the old screens couldn't be tested, rather than failing on each fix individually.

### 27. Strict `clone()`, and the deleted baseline's IDs removed from the code (2026-11-04, César Sánchez)

- **Task:** Review `Piece`, the `TCell`/`TMove`/`TState` choices, `clone()`, Flyweight and Value Objects against the assignment, then apply the fixes the member chose.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "do not cheap out on copy(), if a class implements it is must do it right, not just return the same memory address, unles there is a difference implemented between hardcopys and normal ones", then "do 1, for 2 i choose a, … and do 4", and for copying shapes, the option where `IHexShape` gets `clone()`, then "do it" for the remaining items.
- **Result:**
  - `IClonable`'s contract now says `clone()` always returns a new object. The one documented exception is a Dart enum (`Color`), which can only have one instance per value.
  - `MergeTile.clone()` builds a new tile.
  - `IHexShape` implements `IClonable`. `HexShapeCell` and `HexShapeComposite` build new shapes, `Piece.clone()` copies its footprint, and `HexBoard.clone()` copies its outline.
  - The test cells `TagCell` and `FakeCell` follow the same rule.
  - Three new tests failed before the change and pass after it. All 265 domain tests pass.
  - The comments citing the deleted baseline (D-11 to D-37, OPEN-12) now state the reason itself or point to Q-5. The class diagram shows the new `IClonable` relation and was exported again.
  - `Piece`, `HexShapeCell` and `HexShapeComposite` became Value Objects: shapes are equal when they cover the same coordinates, however their parts are grouped, and pieces when their footprints and fills are equal. Without this, a strict clone would no longer equal its original. Four more tests; all 269 domain tests pass.
  - The AI-assisted share above, which still said the app held no code, now gives the figure from git.
- **Team changes:** The member chose the strict contract, the interface change, and equality by covered coordinates.
- **Lessons or limitations:** Claude had treated "immutable, so sharing is safe" as an acceptable `clone()`. The member's rule is stricter and easier to check: a copy is always a new object. Shapes never needed copying for safety, because `rotated` and `translated` already return new shapes.

### 28. Engine fixes from the stashed follow-ups (2026-11-05, César Sánchez)

- **Task:** Fix three follow-ups the member had stashed: `FixedPieceSource`'s position outside the game state (Q-3), the order of undo's notification (Q-6), a throwing listener that stopped the rest of a turn's events, and a rejected move reported twice.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "2. Fix the FixedPieceSource error 3. Fix the notification order 4. Fix the failing listener … 6. Choose a single cohesive channel and no two repeats".
- **Result:**
  - `FixedPieceSource` is clonable and deals copies of its pieces, so a game keeps it in its state and undo rewinds it with the board. Its pieces are now bounded by `IClonable`.
  - Q-6 turned out to be fixed already, by commit 52b472e (undo changes the match state before publishing). A new test pins the order.
  - The engine delivers every event to every listener even when one throws, then rethrows the first error with its stack trace. The match state is already final at that point.
  - One channel per fact: the rules report a refusal only through `TurnResult.rejection`, and `accepted` is derived from it. The engine is the only one that announces refusals, as one `MoveRejected`, whether the rules or the match state refused.
  - Six new tests; four of them failed before the change. Four existing tests that asserted the old double report were updated. All 274 domain tests and the 10 CLI tests pass.
- **Team changes:** The member asked for each fix and left the choice of channel to Claude.
- **Lessons or limitations:** The stash said Q-6 was open, but the code had been fixed before the stash was written. Claude now checks each stashed item against the code before fixing it.

### 29. Scoring approved and documented; rotation, `HexAxis` and old references (2026-11-05, César Sánchez)

- **Task:** Document the scoring the team approved, close the remaining stashed geometry items, and disclose the deleted baseline references.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Is the point convention needed on the README.md? If it is put it there, i approve them. Although explain better the merge spawns and how those odds remain random yet repeatable", "The behaviour is almost the same as "2048"", "Should be possible to rotate both ways", "Delete unused name and why is HexAxis needed", "Disclose they were deleted".
- **Result:**
  - The README's Description lists all four games and a status line. A new "Scoring and rules" section covers Lines and Merge, and explains how a seeded generator held in the state makes the spawns random yet repeatable, even across undo. The TENTATIVE markers are gone, Q-5 is closed and APP-06 is corrected.
  - Rotation already worked both ways. Drawn with the play CLI, a positive step turns counter-clockwise and a negative step clockwise; the comment now says so, and a new test pins the clockwise turn.
  - `HexAxis.name` is deleted; equality now uses the step alone. Its comment explains why an axis stays its own type rather than a bare `HexCoord`.
  - The usage log now states that entries 1 to 21 cite IDs of the deleted baseline, and how to read that file from git. The link to the deleted file is gone.
- **Team changes:** The member approved the values and confirmed Merge's 2048 behaviour.
- **Lessons or limitations:** The README still said Hexa Merge was excluded, although the team had decided on four games. Doc sync is now checked against the team's decisions, not only against the code.

### 30. Design documentation brought up to date (2026-11-05, César Sánchez)

- **Task:** Bring the documentation up to date with the code that exists, stating plainly what is still pending.
- **Tool:** Claude Code, `claude-opus-5-5`, which delegated the writing to one `claude-sonnet-5-5` subagent and checked its work.
- **Prompt:** "It is important that docs is kept up to date even if progress is incomplete, do it".
- **Result:**
  - The README's Architecture, Generic Engine, Design Patterns, SOLID Principles and AOP sections replace their TODOs with content taken from the code, including real code excerpts with links. Patterns not built yet (Singleton or single-scope DI, Adapter, Facade, the Fit and Sort level Builder) and the AOP aspect are listed as pending, with where they will go.
  - New `docs/EXTENSIBILITY.md`, a step-by-step guide to adding a fifth variant with real class names, plus where small rule changes go.
  - New layer and extensibility diagrams (Mermaid sources and SVG exports). Everything outside the domain is drawn dashed and labelled planned.
  - `docs/requirements.md`: ARC-03, AOP-01 and APP-09 corrected to Not started, because they had claimed work in packages that contain no code. GEN-07, SOL-01, PAT-15, ARC-06 and DIA-02 move to Partial; DIA-03 and DIA-04 to Done.
- **Team changes:** None yet. The subagent left `<name>` placeholders in the extensibility guide where a new name would need the team's decision.
- **Lessons or limitations:** Three statuses had overstated progress in empty packages; statuses are now checked against the filesystem. The fifth-variant guide has not been tried on a throwaway variant. The layer diagram is drawn as nested boxes, not true circles, a Mermaid limit.

### 31. Rule specs with IDs, and the play CLI kept out of CI (2026-11-05, César Sánchez)

- **Task:** Create the per-variant rule specs that `AGENTS.md` hard rule 5 requires, link every rule test to its rule, and record the decision to keep the play CLI out of CI.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "i approve item 7" (Claude's proposal: `docs/specs/<game>.md`, IDs such as `LIN-01` and `MRG-03`, tests citing them) and "item 12 option b" (keep the CLI out of CI and delete it once the app exists).
- **Result:**
  - New `docs/specs/lines.md` (LIN-01 to LIN-11) and `docs/specs/merge.md` (MRG-01 to MRG-11), written from the code and the approved scoring. Each rule names the class that implements it.
  - 80 of the 84 variant tests now start with `// Rule: …`. The other four test a variant's ID and how tiles compare and copy, which are not game rules.
  - `AGENTS.md`, the `hexa-test-conventions` skill, the README, `docs/EXTENSIBILITY.md` and TST-01 record the location, the ID format and the citation form.
  - The play CLI's README states that CI does not run it, by the team's decision.
  - All 275 domain tests and the 10 CLI tests pass.
- **Team changes:** The member approved the folder and ID format Claude proposed.
- **Lessons or limitations:** Claude wrote the specs from the code that already exists, so they describe what is built rather than restate the assignment. A rule the code gets wrong would be copied into the spec, so the team should read both specs against §1.1 and §1.4.

### 32. Time limit removed, and the review's missing tests (2026-11-05, César Sánchez)

- **Task:** Remove the time-limit decorator, and add the tests the reviews asked for.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "I believe the time rules apply to scoring and not rejection of moves, however, it is good to have it as a possibility, even so, remove it" and "implement the tests".
- **Result:**
  - `TimedRulesDecorator` is deleted. `MatchTimer` and `ITimed` stay, for time-based scoring such as Fit's stars. The two engine tests that used the decorator to drive a refused turn that ends the match now use a small test-only wrapper, so that engine path stays covered. The README, `EXTENSIBILITY.md`, PAT-06, and the class and extensibility diagrams no longer list the decorator.
  - Writing the deep-copy test for `FixedPieceSource` exposed a real gap: its constructor kept the caller's piece objects, so a caller that changed a piece later changed what the source dealt. The constructor now copies the pieces. The new test failed before the fix.
  - Two exact-odds tests use a random stub that returns every outcome once: each of Lines' six pieces is a 1-in-6 draw (LIN-03), and Merge spawns nine 2s and one 4 in ten draws (MRG-05).
  - The rule tags were removed from the two tests that check the original state is left untouched, which is not a game rule.
  - All 273 domain tests pass.
- **Team changes:** The member decided time should affect scoring, not move legality.
- **Lessons or limitations:** With one concrete rules decorator left, the Decorator pattern no longer has the two implementations S19 asked for. The assignment's own example of a decorator was `TimedRulesDecorator`.

### 33. Mistakes logged, and the time decorator's purpose clarified (2026-11-05, César Sánchez)

- **Task:** Record Claude's mistakes from entries 28–32 and how each was resolved, and explain who awards points, who is decorated and who sets the state in the scoring flow.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "TimedRulesDecorator was meant to just change the star scoring or Fit for taking too long, not by any means reject moves, if the change has to be reverted to implement or the class has to be created anew, do so" and "Remember to add to AI_USAGE.md the mistakes you made and how they were resolved".
- **Result:** Nine rows added to "Incorrect or suboptimal results". Claude found that no code computes stars yet (only `GameResult.stars` and `LevelStarsProgress` store them) and that the assignment leaves the star criteria to the team (§5.1), so the decorator waits for the team's rule.
- **Team changes:** The member corrected the decorator's purpose: time changes Fit's stars and never refuses a move.
- **Lessons or limitations:** Claude gave the assignment's example class a behavior the assignment never describes. A class named in the assignment still needs its rule from the team.

### 34. Match states that do the work, as GoF State (2026-11-05, César Sánchez)

- **Task:** Make the match lifecycle a full State pattern: the engine passes each request to its state, and the state does the work and sets the next phase at runtime.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "The engine MUST be generic, it must not care about what type of game it is playing and it must depend on its compositions for behaviour, making it "know" what state it had before and which is need to have now is a complete destruction of this rule. I want to completely comply with State pattern as much as possible", then "In order to properly have a state complete lifecycle handling the state has to call for the changeState at runtime, changing it only at the end defeats the purpose of the lfecycle. Implement the second one and remember to log the mistake, how it was found and the resolution. The engine shoud also announce the state change on the setter".
- **Result:**
  - `IMatchState<TCell, TMove, TState>` handles `start`, `play`, `pause`, `resume`, `undo` and `redo`. `GameEngine` passes each request on together with what it needs: itself, the timer, the move wrapped in a `MoveCommand`, or the history. It no longer tracks a previous state, a refusal reason or an undo flag.
  - `PlayingState` moves the match to `ResolvingState` before the rules run. `ResolvingState` runs the turn, announces its events while still resolving, then moves to playing, victory or game over. If the rules throw, it goes back to playing.
  - `GameEngine.changeState(next, before:, after:)` is the only place that announces events. A change of phase announces the new event `MatchStateChanged`; setting the same phase announces no change. `MatchStarted`, `MatchWon` and the other specific events are kept.
  - `MoveCommand` keeps its last `result` instead of calling back, and `CommandHistory.redo()` returns the command it ran.
  - `GameEngine` now implements `IUndoable` instead of handing out its history, so undo through the capability follows the match rules and is announced.
  - The README State section, the ISP example, the class diagram and PAT-12 were updated. The 278 domain tests and the 10 CLI tests pass. The first new test, listeners seeing `resolving` during a turn, failed before the change.
  - gentle-ai's risk and reliability review of the code commit approved it with four non-blocking findings. One was fixed in a follow-up commit: a listener could call `changeState` in the middle of a turn and slip past the reentry guard. The call is now ignored while events are announced, and a new test failed before the fix (279 tests pass). A second follow-up lets the current phase answer `canUndo` and `canRedo`, which had reported the history even when the phase would refuse; its test failed first (280 tests pass). Still open: `changeState` is public (closed in entry 35), and `replay` checks the command type only after the history has run it.
- **Team changes:** The member chose the textbook form (the state calls `changeState` on the engine), the history passed like the rules, the setter announcing every change, the name `MatchStateChanged`, and keeping the specific events.
- **Lessons or limitations:** While events are being announced, the engine still refuses a listener's requests without a new announcement, to stop endless chains. `ResolvingState`'s own refusals are therefore reached only when a match is set to resolving directly; they will matter once a turn can be asynchronous. `changeState` is public, so a UI holding the engine could also call it; entry 35 hides it.

### 35. `changeState` hidden behind `IStateTransition`, and the review's tests (2026-11-05, César Sánchez)

- **Task:** Take `changeState` out of the engine's public API, and add the tests the review of the undo fixes asked for.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Add the tests. Implement a new interface for IStateTransition that implements the method of changeState(), this interfaces is used by the engine, and the states talk through it, that way the method is not public and no one knows the engine has it."
- **Result:**
  - The new interface `IStateTransition<TCell, TMove, TState>` has one method, `changeState(next, before:, after:)`. The match states receive it instead of the engine, so a state no longer sees `GameEngine` at all.
  - `GameEngine` implements it in a private object (`_Transition`) that it hands only to its states. `GameEngine` has no public `changeState`; a test proves a client calling it gets a `NoSuchMethodError`. This plays the role C++'s `friend` plays in the GoF example.
  - Only the states can now change the phase, and they act only inside a request. The guard added in `e204f32`, which ignored a phase change asked for by a listener, is gone along with its test: no listener can reach the method any more.
  - New tests: in each of the six phases, `canUndo` and `canRedo` match what `undo()` and `redo()` actually do; and a winning turn is heard in order (resolving, the turn's events, the change, `MatchWon`). 285 domain tests and the 10 CLI tests pass.
  - The README State section, PAT-12 and the class diagram were updated.
- **Team changes:** The member named the interface and chose this encapsulation over a single-library `part` design.
- **Lessons or limitations:** `GameEngine.matchState` still returns the current state object. A client could call its methods, but only by passing its own `IStateTransition`, which changes nothing in the engine.

### 36. One event list per phase change, and a typed command history (2026-11-05, César Sánchez)

- **Task:** Replace `changeState`'s two event lists with one, and make the command history generic so redo needs no type check.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** The member shared a context interface with `changeState(IMatchState newState, List<DomainEvent> events)` and asked whether it solves what goes before or after. Then: "I say yes on the one list solution, and yes on the generic command history. And also yes on GoF (just do nothing)."
- **Result:**
  - `IStateTransition.changeState(next, [events])` takes one list, and its events are always heard in `next`. Passing the current state keeps it and only announces. A turn that wins is two calls in `ResolvingState`: the turn's events in resolving, then `MatchWon` in victory. The `before:` and `after:` lists are gone.
  - `CommandHistory<TCommand extends ICommand>`: the engine, the factories and the states use `CommandHistory<MoveCommand<TCell, TMove, TState>>`, so `redo()` hands back a typed move. The `is! MoveCommand` check in `replay` is gone. The README justifies the new bound.
  - The states keep creating their successors (GoF's decentralized transitions); nothing changed there.
  - Every existing order test passes unchanged: 285 domain tests and the 10 CLI tests.
  - gentle-ai's reliability review of the code commit approved it with a warning: moving the "no move to redo" error out of the rollback block meant an empty redo would leave the match stuck in resolving. Claude fixed it in a follow-up commit, with a test that failed before the fix (286 tests pass).
- **Team changes:** The member chose one list and the generic history, and asked to leave the state successors as they are.
- **Lessons or limitations:** Claude had added names without asking: `before`, `after`, `resolve`, `replay`, `MatchStateChanged.state`, `_Transition` and the test helpers. The member asked what they were. `before` and `after` are now gone; the others are listed for the member to keep or rename.

### 37. Test doubles named as fakes (2026-11-05, César Sánchez)

- **Task:** Make every test stand-in say it is a fake.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Fake classes should disclose clrearly in the name."
- **Result:** Eleven test classes now start with `Fake` (or `_Fake` when private), keeping the rest of their name: `FakeRecordingListener`, `FakeTagCell`, `_FakeCounter`, `_FakeBox`, `_FakeFill`, `_FakeScriptedRandom`, `_FakeEveryValue`, `_FakeRecorder`, `_FakeExpiringRules`, `_FakeThrowingRules` and `_FakeRecordingTransition`. The rule is now in the `hexa-test-conventions` skill. 286 domain tests and the 10 CLI tests pass. Entry 27 keeps the name `TagCell`, which was correct when it was written.
- **Team changes:** The member set the rule.
- **Lessons or limitations:** The file `test/support/tag_cell.dart` keeps its name; renaming it would be a new name to agree on.

### 38. One copy of the turn steps in `ResolvingState` (2026-11-05, César Sánchez)

- **Task:** Remove the duplicated rollback and landing code between `resolve` and `replay`, the duplication that let the empty-redo bug in entry 36 happen.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** Claude offered four ways (two methods, one method taking a function, one method with a redo flag, or two public methods sharing a private helper) and explained that a command alone cannot tell a new move from a redo, because that difference belongs to the history (the invoker). The member answered "option 4".
- **Result:** `resolve` and `replay` keep their signatures and each pass a small function to the private `_runTurn(transition, run, isRedo:)`. It runs the move, rolls back to playing if it throws, and lands the turn; a redo that took effect also announces `StateRestored`. The function stays inside `ResolvingState`, so all the turn's work stays in that class. 286 domain tests and the 10 CLI tests pass unchanged; they already covered both rollbacks and the redo announcement.
- **Team changes:** The member chose option 4 over merging into one public method or adding command classes for the history's actions.
- **Lessons or limitations:** The names `_runTurn` and `isRedo` were proposed by Claude and accepted with the option.

### 39. `HexAxis` as an enum (2026-11-05, César Sánchez)

- **Task:** Close the `HexAxis` issue: its public constructor let any step become an axis, and an axis and its opposite compared as different.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Make the axis enum."
- **Result:** `HexAxis` is now `enum HexAxis { q, r, s }`, each with its unit `step`. No other axis can be created, so a step and its opposite can no longer be two different axes. `HexAxis.standard` became the built-in `HexAxis.values` in the board, the line iterator, Merge's rules, the README snippet and the class diagram. A new test pins the three axes; it failed to compile before the change. 287 domain tests and the 10 CLI tests pass.
- **Team changes:** The member chose the enum over a private constructor.
- **Lessons or limitations:** The enum closes the set to the hexagonal grid's three axes. If other grids are ever supported (Q-7), each grid would need its own axis enum behind a shared interface, which Dart enums can implement.

### 40. One place writes the score (2026-11-05, César Sánchez)

- **Task:** Fix the stashed score issue: `TurnTemplate` and `BonusMultiplierDecorator` both wrote the score, the decorator edited the state the wrapped rules had returned, and the outcome was judged before the bonus.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** The member approved the engine interface change and the event name `PointsScored` ("Yes for 1 and 2"), and asked whether it hurts Command or SRP.
- **Result:**
  - `TurnTemplate` computes and returns the points but no longer adds them to the score or judges the outcome. `TurnResult` lost its `outcome` field.
  - `BonusMultiplierDecorator` only returns a result with more points.
  - `MoveCommand` adds the final points to the score once, stores the state, then asks the rules (through every decorator) for the outcome, which it exposes as `outcome`. Undo restores the score with the state; a redo adds its points once.
  - `ResolvingState` takes the outcome from the command and announces the new event `PointsScored(points, score)` with the turn's events.
  - New tests: a decorator that wins at a target score sees the bonus (it failed before the change), the announced points include the bonus, and a redo adds its points once. Tests that read the score or outcome straight from the rules now read the points or call `evaluate`. 290 domain tests and the 10 CLI tests pass.
  - The README's Template Method section and the class diagram describe the new flow.
  - gentle-ai's reliability review of the code commit approved it and suggested a test for a move that earns zero points. At the member's request Claude added it: an accepted move that scores nothing announces no `PointsScored`. Claude checked that it fails when the zero-points condition is removed (291 tests pass).
- **Team changes:** The member approved the change and the event name.
- **Lessons or limitations:** The Command, Decorator and Template Method patterns are kept: the command still performs the move and keeps the undo copy, the decorator only changes its own result, and the template keeps its fixed order. `MoveCommand` gained the step that commits a turn, which is its one reason to change. Claude named the getter `MoveCommand.outcome` without asking.

### 41. Hexa Fit's rules (2026-11-05, César Sánchez)

- **Task:** Write Fit's rule spec before any Fit code (`AGENTS.md`, hard rule 5).
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** Claude listed seven open rule questions (stars, time, defeat, rotation, pieces, points, level fields). The member answered them over three rounds, for example: "You cant lose, only go back or win. a piece can be rotated only before being placed" and "Only placements are move, if i place 5 pieces i have 5 moves, if i undo 5 times, then the pieces go back but i do not go up, if i redo they stay the same amount".
- **Result:**
  - `docs/specs/fit.md` with rules `FIT-01` to `FIT-15`: what a level defines, pieces offered three at a time in a fixed order, placement and rotation, winning by placing every piece, no defeat, unlimited undo and redo, how moves and time are counted, and stars from 1 to 3 that moves and time lower on their own. Fit has no points.
  - Claude pointed out a contradiction in the first answers: every piece must be used and only undo takes one back, so a won level always ends with one placement per piece and could never go over the minimum unless undone placements count. The member settled it in `FIT-10`.
  - Claude noted a design consequence for later: undo restores a saved copy of the game state, so the move count and the time must live outside that copy, or undo would lower them.
- **Team changes:** Every rule is the member's. Claude only worded them and asked the questions.
- **Lessons or limitations:** Claude asked again whether move limits are set per level after the member had already said so. The per-level values, and the levels themselves, are still to be designed (Q-5, APP-05).

### 42. Hexa Fit in the domain (2026-11-05, César Sánchez)

- **Task:** Build Hexa Fit by extension, following the same steps as Lines and Merge, with time and randomness reaching the domain only through ports.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Read the clauses for time and randomness given by the project's file. Implementation should follow the same steps as the other 2 games very easily through extensino alone. Implement the variant classes and also make it playable through the CLI for testing". During the work: "why are the Stars, which are the score of Fit, not being handled by it's ScoringPolicy?" and "Why use an IMoveCounted, is that new irrelevant interface necessary?"
- **Result:**
  - Claude read the assignment's Fit section (a figure per level, a fixed piece list, unlimited undo, stars by moves and time, no randomness) and showed that `FIT-10` cannot be met by extension alone. Redo runs a move through the rules again, exactly like a new placement, and undo restores a saved copy of the state. So neither `FitRules` nor `FitState` can count moves the way the rule says; only the history can tell a new move from a redo.
  - Engine additions (the member chose "History counts" and later confirmed it over three alternatives): `IMoveCounted`, a one-getter capability like `ITimed`, implemented by `CommandHistory`. Only `run` adds a move, and the count includes the move being run, so the scoring sees it. `TimedRulesDecorator` is back as a decorator that changes a turn's points by the playing time and never refuses a move.
  - Fit, in `variants/fit/`: `PieceId` (the `TCell`), `FitPlacement` (slot, anchor and rotation, since turning is not a move), `FitPiecePlaced`, `FitLevel`, `FitState`, `FitRules`, `FitScoring` and `FitFactory`. Stars are Fit's score (`FIT-14`, reworded at the member's question). `FitScoring` gives the winning turn 3 stars minus those lost to moves, and `TimedRulesDecorator` takes those lost to time, never below 1. The factory reuses `FixedBoardBuilder`, `FixedPieceSource` and `LevelStarsProgress`, and refuses a level whose pieces do not cover its figure exactly.
  - 25 Fit tests plus 7 engine tests, each citing its rule. The move count and the clock are stubbed (`_FakeMoveCount`, `FakeClock`). Because Claude wrote the Fit code before its tests, it broke the code three ways (moves ignored, time ignored, redo counted) and checked that the tests fail each time. 323 domain tests pass.
  - README (Scoring and rules, the instantiation table, Decorator, ISP), `docs/requirements.md` (PAT-06, APP-06, APP-08, TST-01, Q-5) and `docs/specs/fit.md` updated.
  - The temporary play CLI plays Fit: two sample hexagon levels (test values, not the game's levels), placing with `<slot> <row> <pos>`, turning with `l`/`r` before placing, undo, redo and pause, and the moves, time and stars on screen. `StopwatchClock` gives `MatchTimer` real time from outside the domain; the member asked that it be deleted with the rest of the CLI. Four scripted screen tests with a stubbed clock; the 14 CLI tests pass.
- **Team changes:** The member approved every name, chose where the count lives and moved the stars into the scoring policy.
- **Lessons or limitations:** Fit's 15 levels and their limits are still to be designed (APP-05), and the level file format is still open (Q-4). The class and extensibility diagrams do not show Fit yet. One `FitFactory` serves one play, because it shares its history with the scoring.

### 43. Independent reviews of Hexa Fit (2026-11-05, César Sánchez)

- **Task:** Check the two Fit commits after gentle-ai's review broke, and fix what the reviews confirmed.
- **Tool:** Claude Code, `claude-opus-5-5`, with two independent blind reviewer agents.
- **Prompt:** "re-run de gentle-ai for checking and run independent reviews". During the fixes: "each level is premade, so impossible levels are logically incorrect. Adding a solving algorithm might be expensive [...] the rule should state that the pieces are meant to have, summed up, the same perimeter/area as the shape of the board".
- **Result:**
  - gentle-ai could not re-run: its stored review of these commits is stuck (`corrupted_or_unverifiable_authority`, then `candidate_context_unavailable`). Releasing it needs a maintainer authorization.
  - Fixed from the reviews:
    - `CommandHistory.run` no longer counts a move whose command throws (both reviewers found it).
    - `FitLevel` refuses a minimum below its number of pieces.
    - New tests for the exact limits (a `>=` mistake now fails them), a star lost to time alone, a right turn, a rejection after an accepted move, and asserted undos.
    - The CLI keeps a turned piece when an undo or redo is refused, reads the time once per screen, and no longer prints a Fit-only phrase in the shared event text.
  - `FIT-02` now says, at the member's request, that the pieces' cells add up to the figure's cells and that the game does not search for a solution. The area is checked; perimeters do not add up, because the edges where pieces touch disappear. The spec's Code column is filled in.
  - 331 domain tests and 15 CLI tests pass.
- **Team changes:** The member set the rule for impossible levels.
- **Lessons or limitations:** One finding is left for the member: the match timer keeps running after a win, so a later read of the time is larger than the time the level was beaten in. Rejected finding: a redone winning move scoring fewer stars cannot happen, because a won level refuses undo and redo.

### 44. The match time stops when the match ends (2026-11-05, César Sánchez)

- **Task:** Stop the match timer when a match is won or lost, so the time a Fit level was beaten in (`FIT-11`, `FIT-14`) stays fixed. One of the independent reviewers found the gap.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "yes" (to stopping the timer in the engine when a match ends).
- **Result:**
  - Engine interface change: `IMatchState.play`, `undo` and `redo` now also receive the `MatchTimer`, as `start`, `pause` and `resume` already did. `ResolvingState` stops the timer when a turn wins or loses the match. `GameOverState.undo` starts it again when it takes the losing move back, because the match is played again. The engine still knows nothing about phases; the states drive the timer.
  - Three engine tests, which failed before the change: the time stops at a win, stops at a loss, and runs again after undoing out of a loss. 334 domain tests and 15 CLI tests pass.
  - Claude also repaired the Fit spec's table: the Code column it filled in entry 43 had a doubled separator on every row, which broke the table.
  - README (State), the class diagram and `docs/specs/fit.md` updated.
- **Team changes:** The member approved the change.
- **Lessons or limitations:** Fit's stars were already right, because they are computed during the winning move; the change fixes every later read of the time.

### 45. Project audit with sub-agents, and its fixes (2026-11-05, César Sánchez)

- **Task:** Audit the project with cheaper sub-agents (completion against the assignment, GoF patterns and extensibility, Clean Architecture, SOLID and generics, tests, dead code and docs), report everything before fixing, then fix what the member approved.
- **Tool:** Claude Code, `claude-opus-5-5`, with seven `sonnet` sub-agents: five read-only auditors, one docs writer and one test writer.
- **Prompt:** "make a full findings report before doing anything and wait for input before fixing". Then: "Fix the docs, fix the convention breaks, delete reduntand and low-value tests, replace the source-reading one. Delete dead code but keep IRandomSeeded and IHexIterator [...] Fit is not random, remove it. [...] FIT-01 remains stashed until teacher consultation."
- **Result:**
  - The audit found:
    - no layer violations, no branching on the game in the engine, and bounds that match the README;
    - every claimed pattern real;
    - about 30 doc sentences still describing two games;
    - adding Fit edited "closed" engine files without the guide saying so;
    - a stateful `FitFactory`;
    - an `IMatchState` that gains a parameter in every state for each shared service;
    - a random source Fit never used;
    - redundant tests, convention breaks, and a test that read the engine's source file.
  - Code: `MatchTimer.isRunning` (used nowhere) deleted. Fit no longer holds a random source: `FixedPieceSource.take()` deals without one, and `next` uses it.
  - Docs:
    - README, `AGENTS.md` (four games, all seven domain folders, `FIT-01` example), `docs/EXTENSIBILITY.md` (Fit as the level-based example, plus a new section on what adding Fit changed in the engine, as an open design issue), `docs/requirements.md` (DIA-01, DIA-03, TST-01, TST-02, new REP-03 for the backend repository) and the README's AI Usage section.
    - All three diagrams now draw Fit, `IMoveCounted` and `TimedRulesDecorator`.
  - Tests (334 to 320 in the domain, 15 to 13 in the CLI):
    - two doubles renamed to Fake;
    - setup assertions removed;
    - 11 names given a `_when_` condition;
    - missing rule IDs added;
    - redundant and low-value tests deleted, each with the test that still covers it;
    - the source-reading test replaced by a behavioural one, in which a fake phase the engine has never heard of hands the match to another;
    - two tests added for `take()`.
  - Claude checked the auditors' main claims against the code before reporting, and rejected one: a redo cannot re-score a win, because a won level refuses undo and redo.
- **Team changes:** The member chose what to fix, kept `IRandomSeeded` and `IHexIterator`, removed Fit's randomness and kept `FIT-01` on hold.
- **Lessons or limitations:** Still open for the member: `scatter` in `IBoardBuilder`, `HexBoard` returning `IHexIterator`, per-play factories, and a context object for `IMatchState`. The test writer named a new double `_FakeHandOverPhase` and Claude named `take()`, both without asking first.

### 46. `scatter` where it is used, and the board's iterators by interface (2026-11-05, César Sánchez)

- **Task:** Apply two audit decisions.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "The method fot scatter should be where it is used if not all builders use it, of course. That would brake SRP and ISP. Yes change IHexIterator on the board so the interface is actually used."
- **Result:**
  - `scatter` left `IBoardBuilder` and `FixedBoardBuilder`, where only tests called it. It stays only on `StandardBoardBuilder`, the builder of Merge's random start. `MergeFactory` reaches it through a private method that returns the concrete builder, while `createBoardBuilder()` still returns `IBoardBuilder`. The three tests of the removed `FixedBoardBuilder.scatter` went with it.
  - `HexBoard.axisLines()` and `ring()` now return `IHexIterator`, so their callers depend on the interface instead of `AxisLineIterator` and `RingIterator`.
  - The README and class diagram updated. 317 domain tests and 13 CLI tests pass.
- **Team changes:** The member made both decisions.
- **Lessons or limitations:** A method only tests called, `scatter`, sat on the builder interface every builder had to implement; checking who calls each member is what showed it.

### 47. Architectural issues report, I1 to I10 (2026-11-05, César Sánchez)

- **Task:** Explain the design problems left after the audit (Fit's move count and timer, redo, the decorators, the match states' parameters, `take()`, `MergeRules`' use of `==`) and collect best practices before deciding how to fix them.
- **Tool:** Claude Code, `claude-opus-5-5`, with three Claude Code subagents for research.
- **Prompt:** "How would option b look on the factories code and interface, what is the issue with it. Why os the CommandHistory handled that way. What are better options? [...] What is the method take()? Who uses it"; then "List all current unresolved issues, consult with 3 subagents and come back with a report ono best practices for each issue, what each issue is in layman terms. Also explain them completely without skipping parts of flows. I need to fix this issues correctly by collecting all the information i can as they are architectural"
- **Result:** A report of ten issues, I1 to I10. Each has its explanation in plain terms, its options, a recommendation and a suggested order. Nothing was changed in the code. The member then stashed the report ("stash the report's issues for now. We'll tackle them later"); it was kept in Claude Code's memory for the refactor of entry 50.
- **Team changes:** The member decided to fix the issues on a separate branch, after gathering all the information.
- **Lessons or limitations:** The I6 recommendation reached the code unchanged in the refactor; others (I1, I2, I4) were reshaped by the member's own redesign (entry 50).

### 48. Pull request #5 for the domain engine (2026-11-05, César Sánchez)

- **Task:** Decide whether the branch was too big to merge, and write the pull request's title and description.
- **Tool:** Claude Code, `claude-opus-5-5`, with gentle-ai's review.
- **Prompt:** "Should make a second branch out of this one, as this set of problems are big enough and he amount of commits is substantial? what do you recommend"; "Is the current branch too big?"; "title and description, in a way the project's file complies with"
- **Result:**
  - The advice to merge the branch as it stood and open a new branch for the issues of entry 47.
  - The title "feat(domain): add the generic engine with Hexa Lines, Merge and Fit", with a description that follows the README's pull-request policy.
  - A review of the whole branch, granted by the member, stopped because the branch was larger than the reviewers can read at once; the per-commit reviews already stood.
  - The member merged the pull request as #5.
- **Team changes:** None.
- **Lessons or limitations:** A whole-branch review is too large for the review tool; reviewing commit by commit is what works.

### 49. Class notes and PlantUML diagrams for the class session (2026-11-06, César Sánchez)

- **Task:** Answer whether a memento should hold the move's command, and prepare the reports and the teacher questions for class.
- **Tool:** Claude Code, `claude-opus-5-5`, with its Artifact publishing tool.
- **Prompt:** "Does it make sense to include the Command of a move on a memento if the thing that is remembered is the state of the board"; "Publish the reports, summarized and the list of thing to ask the teacher on an artifact to ask them at class. I need them on the web"; "Also publish a High Resolution PNG of the class diagram and architecture diagram on PlantUML"
- **Result:**
  - The explanation that the memento holds only state and the command holds the memento (the member answered "I see, i was mistaken").
  - Two private web pages: the summarized reports with twelve questions for the teacher, and PlantUML renders of the class and architecture diagrams, converted from the Mermaid sources by a one-off script.
  - These renders led to the switch of entry 51.
- **Team changes:** None.
- **Lessons or limitations:** The full class diagram clipped at 300 dpi; it fit with a left-to-right layout at 200 dpi.

### 50. Engine redesign: spec review and plan (2026-11-06 to 2026-11-09, César Sánchez)

- **Task:** Redesign the engine to resolve issues I1 to I7 with the teacher's answers of 2026-11-09, and turn the redesign into a change spec for Claude Code.
- **Tool:** Claude (Anthropic), `claude-opus-5-5`, as a design assistant outside Claude Code, with two independent review subagents (Claude Sonnet); then Claude Code, `claude-opus-5-5`, to check the spec against the code.
- **Prompt:**
  - In Claude Code: "Explain clearly the issue I6 and It's options"; "Make a new branch for the second iteration and refactor of the domain layer".
  - "Follow this guidelines for this second iteration: [...] Write a plan and send it to me. [...] Stop and ask for permission."
  - "Diagrams will now be kept as PlantUML, and instead of .svg, we will use high-res .png's. Also, divide the diagrams into sections based on usage/domain [...] Have also a big one which is divided inse sections for readability. And another in layers."; "Give all questions again".
  - The design assistant's prompts are not logged here; its mistakes are listed in the critical evaluation.
- **Result:**
  - The branch `refactor/domain-engine-cesar-sanchez-v2`.
  - The spec v3: the engine as the State context, transitions returned by the states, Command with Memento, scoring decorators, a restorable generator, Fit without state, I6 and I7, hand-written iterators, and the documentation.
  - Claude Code's plan, which compared the spec with the code and raised 23 questions. The member's approval answered them and added 13 corrections.
- **Team changes:** The member drove the redesign. The design assistant's 30 design and 4 diagram mistakes were caught by the member, the project statement, Claude Code's plan, the assistant's own checks and its review subagents (see "Engine redesign" in the critical evaluation).
- **Lessons or limitations:** Planning before any change caught two spec errors against the real code (the generator rewrite, and where the generator lives) before a file was touched.

### 51. Diagrams in PlantUML and PNG (2026-11-09, César Sánchez)

- **Task:** Replace D-21 (Mermaid and SVG) with PlantUML sources and high-resolution PNGs, as the first commit of the refactor.
- **Tool:** Claude Code, `claude-opus-5-5`, with PlantUML 1.2024.7.
- **Prompt:** "Diagrams will now be kept as PlantUML, and instead of .svg, we will use high-res .png's." The approval added "One shared style file, `docs/diagrams/style.iuml`" and "One script, `tools/render-diagrams`, renders them all."
- **Result:**
  - `docs/diagrams/` holds the class, layers and extensibility diagrams converted to PlantUML, with their PNGs and the shared `style.iuml` (layer colours, legend, 2x resolution). `tools/render-diagrams` renders them; the jar is git-ignored in `tools/plantuml/`.
  - The Mermaid sources and SVGs are deleted.
  - `docs/DECISIONS.md` starts with D-30, the switch and its reasons.
  - The README collapses the full class diagram in a `<details>` block.
  - The `hexa-diagrams` skill was rewritten for PlantUML, and two other skills point to the PNGs.
- **Team changes:** None yet.
- **Lessons or limitations:** The full class diagram made PlantUML's Graphviz layout crash on its notes (the PNG showed a stack trace instead of a diagram); the ELK layout renders it. The diagrams are redrawn and split by area later in the refactor.

*Note (2026-11-09):* the member had `docs/DECISIONS.md` removed: the file came from a design assistant's spec and is not part of the project's documentation. Its only entry, the switch to PlantUML, now lives in the README's Architecture section (reasons, alternatives and cost); this entry and commit `e1de824` keep the record. Design trade-offs go in the README's Design Patterns and SOLID sections, as the `hexa-design-docs` skill says.

### 52. Scoring decorators instead of rules decorators (2026-11-09, César Sánchez)

- **Task:** Section F of the refactor (entry 50). Compute points only through the scoring policy, and move the bonus and time decorators from the rules to the policy.
- **Tool:** Claude Code, `claude-opus-5-5`, with one Claude Code subagent (`claude-opus-5-5`) as the bounded writer of the section; Claude Code checked its diff and re-ran the tests before committing.
- **Prompt:** "Plan approved: all sections (A–I and your section M), with the answers and corrections below." Section F of the spec: "Move the point decorators from the rules to the scoring policy [...] The decorators return points, so they never rebuild a `TurnResult`." Correction 2: "Scoring policies are stateless [...] Only `TurnTemplate` calls the policy."
- **Result:**
  - `TurnTemplate` receives the `IScoringPolicy`, adds the turn's points to the score once, and evaluates the outcome into the new `TurnResult.outcome`; the rules classes hold no points logic.
  - `ScoringPolicyDecorator`, `BonusMultiplierScoring` (Lines' streak) and `TimedScoring` (Fit's time stars) replace `GameRulesDecorator`, `BonusMultiplierDecorator` and `TimedRulesDecorator`.
  - The factories take `createScoringPolicy(moves, time)` and `createRules(scoring, moves, time, random)`; `FitFactory` keeps only its level.
  - New tests: the template adds the points once and sets the outcome, the decorators, the same points for the same move in Lines and Merge, and deterministic stars in Fit for given moves and time, with time counted once. 322 domain tests and 13 CLI tests pass; the CLI is updated.
  - The README, `docs/EXTENSIBILITY.md`, the specs' Code columns and PAT-06 describe the decorators on the scoring policy, as the teacher allowed.
- **Team changes:** None yet.
- **Lessons or limitations:** The writer named some private test helpers and two temporary CLI classes (`_NoMoves`, `_NoTime`) without asking, against the naming rule; they are listed for the member to confirm. The `random` parameter of `createRules` stays unused until the generator leaves the game state (section E).

*Note (2026-11-09):* gentle-ai's review of commit 94dd599 (readability and reliability lenses), granted by the member, approved it. A first request that also covered the PlantUML commit stopped because it exceeded the reviewers' context budget. The review left seven non-blocking findings. Four were fixed in the next commits: the README paragraph that still said `MoveCommand` adds the points (found by both lenses), a CLI comment that named the wrong section, and a missing warning that Fit's caller must pass the same history as its move count. Three suggestions were left as they are: `createRules`' unused parameters are temporary, the streak constants stay on `LinesRules`, and the shape of `FakeRules`' parameters stays.

### 53. Fit's pieces through `next` and `isExhausted` (2026-11-09, César Sánchez)

- **Task:** Section G of the refactor (entry 50). Give the fixed piece source a way to say it is empty, and deal Fit's pieces through the same `next(random)` as every other source.
- **Tool:** Claude Code, `claude-opus-5-5`, with one Claude Code subagent (`claude-opus-5-5`) as the bounded writer, running in parallel with section H on separate files; Claude Code checked the diff and re-ran the tests.
- **Prompt:** Section G of the spec: "A fixed source (Fit's level pieces) gets a member named `isExhausted` for "no piece left". Every random source draws from the engine's shared generator. In the plan, say which of the report's options A1 or A2 this corresponds to." Answer Q12: "Remove `take()`; Fit calls `next(random)` and checks `isExhausted`. Calling `next` on an exhausted source throws `StateError`."
- **Result:**
  - `FixedPieceSource` gains `isExhausted` and loses `take()` and `remaining`. `next` deals a copy, ignores the generator and throws `StateError` when empty.
  - `FitRules` and `FitState.initial` deal through `next` with a generator they are given. This is option A2 of the issues report, in a narrow form: `IPieceSource` keeps `next(IRandomSource)`, the fixed source keeps its position in the cloned state, and no source owns a generator (A1, with derived seeds, was rejected).
  - New tests for `isExhausted` and the exhausted `next`. Fit's behavior is unchanged.
- **Team changes:** None yet.
- **Lessons or limitations:** The CLI's event log also has a method called `take()`, unrelated to piece sources, so a text search for `take()` alone can't prove the piece method is gone.

### 54. Merge without tile equality, and a copying level builder (2026-11-09, César Sánchez)

- **Task:** Section H of the refactor (entry 50): issue I6, option (c), and issue I7.
- **Tool:** Claude Code, `claude-opus-5-5`, with one Claude Code subagent (`claude-opus-5-5`) as the bounded writer, running in parallel with section G; Claude Code checked the diff and re-ran the tests.
- **Prompt:** Section H of the spec: "Add `typedef TilePredicate<T> = bool Function(T tile);` `MergeRules` takes `TilePredicate<TTile> isTarget` instead of a target tile. [...] The change check remembers each kept tile's original position. [...] a fake tile that overrides neither `==` nor `hashCode` still wins at the target and still has a slide that moves nothing refused (MRG-03, MRG-08, MRG-09)." "I7, approved: the level builder copies cells (`IClonable`) and checks them the same way as the standard builder."
- **Result:**
  - `TilePredicate` and `MergeRules(isTarget: ...)`. `MergeRules.standard` keeps its signature and builds the 2048 test itself.
  - A slide changed when a merge happened or a tile ended at another index; no tile is compared with `==`.
  - A test tile with Dart's default identity `==` now wins at the target. On the old code that test failed (`Expected: Outcome.won, Actual: Outcome.playing`), which proved I6 was a real silent defect.
  - `FixedBoardBuilder.place` checks the coordinate at once (`ArgumentError` outside the figure, `StateError` before a layout), and `build` gives each board its own copies.
  - The README's bounded-generics paragraph is updated. 329 domain tests and 13 CLI tests pass.
- **Team changes:** None yet.
- **Lessons or limitations:** The old change check only worked because the board's iterator handed back the same clone objects for tiles that didn't move; the new check doesn't depend on that.

### 55. A generator that can be put back (2026-11-09, César Sánchez)

- **Task:** Section D of the refactor (entry 50): let a saved copy of the random generator be restored in place, so undo and redo repeat the same draws.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** Answer Q2 of the approval: "keep mulberry32. Section D adds only `restoreFrom()` (`clone()` already exists). Every seeded sequence and expected test value must stay the same."
- **Result:** `SeededRandom.restoreFrom(other)` copies another generator's position into this one, without replacing the object, so every holder keeps drawing from the restored sequence. A copy from another seed is refused with `ArgumentError`. Three new tests (the next draws repeat after a restore, the saved copy stays unchanged, another seed is refused) failed first because the method didn't exist. The reference mulberry32 values are unchanged, and 332 domain tests pass.
- **Team changes:** None yet.
- **Lessons or limitations:** Claude's first edit put the new tests inside the last existing test's body; the full suite caught it ("Can't call test() once tests have begun running") before the commit.

### 56. Undo and redo with snapshots, and one generator (2026-11-09, César Sánchez)

- **Task:** Section E of the refactor (entry 50): pair Command with Memento so redo restores a snapshot instead of replaying the rules, and move the random generator from the game states to the engine.
- **Tool:** Claude Code, `claude-opus-5-5`, with one Claude Code subagent (`claude-opus-5-5`) as the bounded writer of the engine core (sections E, C, B and A, one at a time); an API usage limit interrupted it once, and it resumed from its saved work. Claude Code re-ran the checks before committing.
- **Prompt:** Section E of the spec: "`redo()`: `ctx.restore(after)`. **The rules never run again.**" and the teacher's answer "Restoring a snapshot brings back the game state **and the random generator**. In Merge, undoing and repeating the same slide must spawn the same tile." Correction 6: "If `takeTurn` rejects a move, `MoveCommand.execute()` restores `before` [...] `CommandHistory.run` clears the redo list only when the command is accepted."
- **Result:**
  - `IMatchContext`, implemented by `GameEngine`.
  - `StateMemento` is a part of the engine's library, holding a clone of the state and a copy of the generator.
  - `MoveCommand(ctx, move)` keeps the snapshots from before and after the move; `ICommand.redo()`; `ICommandHistory`; `CommandHistory` without a type parameter.
  - `LinesState` and `MergeState` lose their generator; the rules draw from the engine's, and `createInitialState` receives it.
  - Undo and redo are accepted in Playing, Victory and GameOver, and the outcome is re-evaluated. `ResolvingState.replay` is gone.
  - New tests: redo runs no turn step; undo then redo gives the same state and the same next draw; a rejected move rewinds the generator and keeps redo; capture is a clone.
  - 340 domain tests and 13 CLI tests pass.
- **Team changes:** None yet.
- **Lessons or limitations:**
  - Two existing tests now expect the opposite of before, as the spec asks: undo after a win returns to playing, and a late redo restores and ends the match.
  - A constructor parameter for the generator, and concrete history return types in the Fit and Merge factories, are temporary until sections C and A.
  - The writer named several test helpers and private fields without asking (listed for the member).

### 57. The engine counts the moves and controls the timer (2026-11-09, César Sánchez)

- **Task:** Section C of the refactor (entry 50): a move counter that only an accepted move raises, and a timer interface the match states drive.
- **Tool:** Claude Code, `claude-opus-5-5`, with the engine-core writer subagent (`claude-opus-5-5`); Claude Code re-ran the checks before committing.
- **Prompt:** Section C of the spec: "`MoveCounter` implements `IMoveCounted`. [...] It has no way to decrease. Only `commit` calls `increment`." "Add `IMatchTimer`, which extends `ITimed` [...] States control the timer only through `ctx.timer`." Answer Q4: "yes, `moves.moves + 1` (the move being scored). [...] Document why."
- **Result:**
  - `MoveCounter` and `IMatchTimer`; `MatchTimer` implements the latter. The context exposes `timer` and `moveCounter`; `commit` is the only place that counts.
  - `CommandHistory` no longer counts moves.
  - `FitScoring` adds the move being scored, because scoring runs before `commit`; three Fit tests failed first and pass now, and the stars are unchanged.
  - The CLI's temporary stand-ins are gone.
  - 338 domain tests and 13 CLI tests pass.
- **Team changes:** While section C was being written, the member decided that Victory and GameOver are final ("so the match is in VictoryState. This is final."), and that only Playing accepts undo and redo. The four timer tests that undid out of Victory or GameOver were dropped, one of them older than the refactor; section B reverses the section E code that still accepts undo there.
- **Lessons or limitations:** Until the engine is built from the factory (section A), its caller creates the counter and the timer, because the scoring policy and the rules need them first.

### 58. Match states that return transitions (2026-11-09, César Sánchez)

- **Task:** Section B of the refactor (entry 50): one `handle` per state that returns a `Transition`, applied only by the engine, with undo and redo through `ResolvingState`.
- **Tool:** Claude Code, `claude-opus-5-5`, with the engine-core writer subagent (`claude-opus-5-5`); Claude Code re-ran the checks before committing.
- **Prompt:** The member's answer to "B helper": "no helper and no new class. Undo and redo go through ResolvingState, like a move." Its sections set the rules: "Victory and GameOver are final.", "Only Playing hands over to ResolvingState", "Playing checks before handing over", "No `refuse` helper function. Use a named constructor, `Transition.refused(...)`", the 6 × 6 state × action table, and "rules.validate(state, move) must have no side effects."
- **Result:**
  - `MatchAction` (sealed), `ActionResult` and `Transition`, with `Transition.handOver` and `Transition.refused`. `IMatchState` has only `name`, `handle` and `allows`. `IStateTransition` and the engine's private transition object are gone.
  - The engine's `dispatch` applies transitions: one hand-over at most, a `StateError` on a second, and the previous phase restored if a handed-over step throws.
  - Playing validates a move before handing it over; Victory and GameOver refuse everything.
  - `IGameRules.validate` is documented as side-effect free, with one test per game.
  - MRG-10 now says a finished game is final, and the Merge CLI stops at game over.
  - A parametrised test covers the whole table. 375 domain tests and 13 CLI tests pass.
- **Team changes:** The member replaced the spec's `refuse` helper and shortcut extension, and the helper Claude proposed, with the hand-over to `ResolvingState`. The member also made Victory and GameOver final, and added the rule that `validate` has no side effects. The writer kept the rules' own reason for an invalid move instead of `Transition.refused`, and the member approved it ("Keep the rules' reason").
- **Lessons or limitations:**
  - Once Playing validates first, a refused move is never evaluated, so a game over can only come from an accepted move.
  - The turn's events are now heard in the next phase, not while resolving.

### 59. Temporary CLI code listed and fenced off (2026-11-09, César Sánchez)

- **Task:** List every piece of code that exists only for the temporary play CLI, record when it goes, and make sure the domain never depends on it.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "List every class, function, member or file that exists only to serve `tools/play_cli` [...] Record the remaining temporary items in `docs/TEMPORARY.md`, with the removal condition "remove when the Flutter UI covers this". Mark them with `// TEMPORARY(cli): see docs/TEMPORARY.md`. [...] Add a check that nothing under `packages/domain` imports from `tools/`." Then, on the inventory: "Record the rule that presenters must never parse reason text." "StopwatchClock: to be replaced by a real IClock adapter in the app's infrastructure layer, not just deleted."
- **Result:**
  - `docs/TEMPORARY.md` lists the renderer, the event text, the demo levels, the screens, the screens' engine building (which moves to the composition root), the parsing of `HexCoord` out of reason text (a hidden coupling, with the rule that presenters never parse reason text), `StopwatchClock` (to be replaced by an infrastructure `IClock` adapter) and the entry point.
  - Every CLI file and those spots carry the `TEMPORARY(cli)` marker. No domain code was CLI-only, so none moved.
  - The import checker reports, as ARC-02, a relative import that leaves a package's `lib/`. A probe importing `tools/play_cli` from the domain was caught, and the real tree shows only the three known FOLDERS findings.
- **Team changes:** The member added the three notes on the reason-text coupling, `StopwatchClock` and the composition root.
- **Lessons or limitations:** The checker's first version compared Windows paths as strings and flagged every relative import; comparing normalized URIs fixed it before the commit.

### 60. The engine built from a factory, behind IGameEngine (2026-11-10, César Sánchez)

- **Task:** Section A of the refactor (entry 50): the engine's public face for the outer layers, and a constructor that takes only a factory, a seed and a clock.
- **Tool:** Claude Code, `claude-opus-5-5`, with the engine-core writer subagent (`claude-opus-5-5`); Claude Code re-ran the checks before committing.
- **Prompt:** Section A of the spec (`IGameEngine` with `dispatch`, `canUndo`, `canRedo`, `phase` and `copyState()`, "no shortcuts and no extension"), the member's answer "The temporary GameEngine constructor parameters (random, moveCounter, timer) are removed in section A. Add an acceptance check that none remain.", and the approvals "FakeVariantFactory" and "Rename to factory:".
- **Result:**
  - `IGameEngine` extends `IDomainEventPublisher`, `IMoveCounted` and `ITimed`; `GameEngine` implements it and `IMatchContext`. The shortcut methods, `undoable`, `IUndoable` on the engine and `matchState` are gone; every caller uses `dispatch`.
  - `GameEngine(factory, seed:, clock:, initial:)` creates the generator, timer and counter, then asks the factory for the scoring, rules, initial state and history. A search finds no `random:`, `moveCounter:` or `timer:` argument reaching the engine.
  - A whole match plays to victory with `FakeCell` and no variant (TST-02 done).
  - The CLI screens build their engine from a factory; their test-only parameter is `factory:`.
  - 376 domain tests and 13 CLI tests pass.
- **Team changes:** The member chose the test double's name, `FakeVariantFactory`, and the CLI parameter's name, `factory:`, and approved two additions the writer reported: the CLI test helpers renamed to `_linesFactory` and `_mergeFactory`, and the fake factory serving as its own placeholder scoring policy when a test passes none ("Keep it").
- **Lessons or limitations:**
  - The engine now imports the factory interface and `SeededRandom` from `shared/`, two more findings of the folder rule the import checker reports; the folder rule is reviewed with section I.
  - The CLI compares phase names as text (`engine.phase == 'game over'`), which is acceptable only in the temporary CLI.

*Note (2026-11-10):* the member revised Q10 after this entry: the engine no longer receives or uses the factory, and the constructor parameters this entry says were removed are the permanent constructor. Entry 61 records the change.

### 61. The engine runs a match; it does not assemble one (2026-11-10, César Sánchez)

- **Task:** The member's revision of Q10 (entry 50): `GameEngine` takes ready-made parts again, and assembling a match from a factory moves outside it.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Q10 is revised: GameEngine does not receive or use the factory. [...] Assembling a match from a factory happens outside the engine, in this order: counter, timer (from IClock), random (from the seed) → createScoringPolicy(counter, timer) → createRules(scoring, counter, timer, random) → createInitialState(random) → createHistory() → GameEngine(...). [...] The engine never imports IGameVariantFactory. Add an acceptance check for that."
- **Result:**
  - `GameEngine(rules, initialState, {random, moveCounter, timer, history, initial})`, with `initial` nullable and defaulting to the menu; the engine no longer imports `IGameVariantFactory`, `IClock` or `MatchTimer`. A search of `packages/domain/lib/engine` for `IGameVariantFactory` finds nothing.
  - The CLI screens assemble each match in the member's order; `docs/TEMPORARY.md` says the generic `StartGameUseCase` will do it later.
  - `FakeVariantFactory` is removed from the domain tests, which build the engine from its parts; the tests of a real factory assemble the match in the same order. The CLI test keeps `_FakeVariantFactory`, since the screens still take a factory.
  - 376 domain tests and 13 CLI tests pass.
- **Team changes:** The member caught that the design assistant's answer to Q10 mixed creation with orchestration in the engine (correction #34).
- **Lessons or limitations:** The assembly is now written once per CLI screen and in the factory tests, until the use case exists.

*Note (2026-11-10):* the member granted one gentle-ai review per section (G+H, D+E, C, B, and A with this revision), after a review of the whole branch exceeded the reviewers' context budget. All five were approved with non-blocking findings. Claude Code checked each against the current code: the findings about undo out of Victory and GameOver, the copied undo and redo steps and the separately wired generator and counter no longer applied after sections B and A. It fixed the ones that needed no new name or interface in the commit `test(engine): apply the section reviews' advisory fixes` (two weak tests, a stale test name, three doc comments and the finding count in entry 52's note), and left the rest to the member.

### 62. A typed phase and a history for every game (2026-11-10, César Sánchez)

- **Task:** The member's decisions on the section reviews' suggestions (L25 and L26 in the feature document): a typed match phase, and the Null Object pattern for games without undo.
- **Tool:** Claude Code, `claude-opus-5-5`, with the engine-core writer subagent (`claude-opus-5-5`); Claude Code re-ran the checks before committing.
- **Prompt:** "Typed phase", then "Approve MatchPhase"; "The display text shouldn't live in the domain at all. - Transition.refused builds its technical reason from phase.name [...] The future UI maps MatchPhase to translated text in the presentation layer (localization), not in the domain."; and "drop IUndoableVariant. Undo goes through the Abstract Factory with the Null Object pattern, so there is nothing to check and nothing optional. [...] GameEngine's history parameter becomes required."
- **Result:**
  - `MatchPhase` (menu, playing, resolving, paused, victory, gameOver) replaces the phase strings in `IMatchState`, `IGameEngine`, `MatchStateChanged` and `Transition.refused`, whose reason is now technical (`gameOver: PlayMove not allowed`). No test compares that text; the Merge CLI keeps its own labels (`docs/TEMPORARY.md`).
  - `NoHistory`, the Null Object: `LinesFactory.createHistory()` returns it, `createHistory()` is non-null on every factory, and `GameEngine`'s `history` is required. No null check on the history remains.
  - `AGENTS.md` gains hard rules 7 ("No language shortcuts, only SOLID design") and 8 (a parameter asks only for what the method uses), repeated in the `hexa-code-conventions` skill.
  - 379 domain tests and 13 CLI tests pass.
- **Team changes:** The member rejected Claude Code's suggestions (a narrowed override, named record fields, a doc line on a whole-object parameter) and the design assistant's alternatives (a capability check, a separate argument, a Builder, a Visitor) in favour of Null Object (corrections #35 and #36, and three rows in the main table).
- **Lessons or limitations:** With a Null Object, "no history" and "empty history" are the same case, so Lines' undo is refused as "nothing to undo"; the README states this trade-off.

*Note (2026-11-10):* the member's two Merge decisions followed in the next commit: "Compute the change check inline during the slide: keep a single `changed` flag, set when a merge happens or a tile is written to an index different from the one it was read from", and "MergeRules.standard({int target = 2048})". The slide keeps no `(int, TTile)` records, tiles are still never compared with `==` (the fake-tile tests for MRG-03, MRG-08 and MRG-09 pass), and the factory relies on the default. 379 domain tests and 13 CLI tests pass.

### 63. A hand-written GoF iterator (2026-11-10, César Sánchez)

- **Task:** The iterator part of section I (entry 50), as the member redecided it.
- **Tool:** Claude Code, `claude-opus-5-5`, with a section-I writer subagent (`claude-opus-5-5`); Claude Code re-ran the checks before committing.
- **Prompt:** "No language shortcuts, this breaks it" (about Iterables over dart:core's `Iterator`), then "Own GoF interface" with `hasNext()` / `next()`: "1. Option, only if needed, more can be added".
- **Result:**
  - `IHexIterator<T>` declares only `bool hasNext()` and `T next()`; it no longer implements dart:core's `Iterator`. `AxisLineIterator` and `RingIterator` implement it, `next()` throws `StateError` past the end, and `LinesRules` and `MergeRules` loop with `while`.
  - Five new iterator tests (PAT-14). The last review's advisories on two tests were applied.
  - 383 domain tests and 13 CLI tests pass.
- **Team changes:** The member rejected the spec's Iterables and dart:core's iterator protocol as language shortcuts (correction #37) and chose the methods. A first version with Iterables was stopped and reverted before any commit.
- **Lessons or limitations:** Without `for-in`, every walk is a `while` loop over `hasNext()` and `next()`.

### 64. The patterns' alternatives and trade-offs, and the fifth-variant check (2026-11-10, César Sánchez)

- **Task:** The documentation part of section I (entry 50): for every pattern the refactor added, changed or kept, why it is used, the alternatives rejected and the trade-off accepted; the SOLID sections; `docs/EXTENSIBILITY.md`; a check that a fifth variant changes no engine file.
- **Tool:** Claude Code, `claude-opus-5-5`, with a section-I writer subagent (`claude-opus-5-5`); Claude Code checked the result before committing.
- **Prompt:** Section I of the spec: "For every pattern added, changed or kept by this refactor, write: Why it is used here. Alternatives considered and why they lost. [...] The trade-off accepted." The writer was told to describe the design as the member later decided it (Log L8 to L29), not the original spec.
- **Result:**
  - The README's Abstract Factory, Decorator, Observer, Command and Memento, State and Iterator sections now give the rejected alternatives and the trade-off; the SOLID sections add the separate `IMoveCounted` and `ITimed`, protection by interface, the predicate instead of `==`, and the concrete engine's public `IMatchContext` members (only the composition root should hold `GameEngine`).
  - Stale claims fixed: the `TCommand` bound (gone with `CommandHistory`'s type parameter), the old DIP snippet, the rules decorator in `IGameRules`' doc comment, and EXTENSIBILITY's steps on the generator, the scoring and `NoHistory`.
  - `docs/EXTENSIBILITY.md` gains an acceptance checklist: a fifth variant adds files only under `variants/<name>/` and its tests, and `packages/domain/lib/engine/**` stays untouched. No fifth variant was built to prove it.
- **Team changes:** none beyond the decisions already logged in entries 60 to 63.
- **Lessons or limitations:** The fifth-variant check is a checklist backed by a `git diff`, not a test; it has not been tried on a throwaway variant (GEN-07 stays partial).

*Note (2026-11-10):* the member granted a gentle-ai review of section I (readability and reliability). It was approved with two suggestions, both applied in the next commit: the fifth-variant check now also diffs the other variants' folder, and the iterator test states that its shape has a single line along q.

### 65. The diagrams redrawn from the refactored code (2026-11-10, César Sánchez)

- **Task:** Section M of the refactor (entry 50): six new diagrams, one per area the member listed, and the class, layer and extensibility diagrams redrawn from the code.
- **Tool:** Claude Code, `claude-opus-5-5`, with a diagram writer subagent (`claude-opus-5-5`) following the `hexa-diagrams` skill; Claude Code opened the rendered images before committing.
- **Prompt:** "After, remember to make the diagrams for: Engine / Variants / States / Rules / Moves / Implemented variants", with the file names the member approved: `engine`, `variants`, `states`, `rules`, `moves` and `implemented-variants`.
- **Result:**
  - Six new PlantUML diagrams with their PNGs, embedded in the README's Architecture section; the full class diagram (112 types, checked one for one against the declarations in `packages/domain/lib`) stays collapsed.
  - The layer diagram shows `tools/play_cli` as the temporary composition root and `StartGameUseCase` dashed as the planned one; the extensibility diagram adds `ICommandHistory`, the `TCell` bound and the optional events as extension points, matching `docs/EXTENSIBILITY.md`.
  - No removed type appears in any diagram (checked by a search for each).
- **Team changes:** The member chose the six areas and their names.
- **Lessons or limitations:** The implemented-variants diagram has 24 classes, above the skill's 12 to 15, because it shows the three variants side by side; the full class diagram renders at 16945 by 13156 pixels and could only be checked whole, not zoomed.

*Note (2026-11-10):* the member kept the diagram writer's added boxes and extension points but had the `«sealed»`, `«typedef»` and `«extension type»` labels removed ("remove those labels, i dont understand them"). The member also ruled that the folder order inside the domain is "a guideline for best practice not a hardrule, only layer imports are a hard rule": the import checker now reports it as advice that never fails the check, and the three engine-to-`shared/` imports stay where they are.

### 66. The match lifecycle as classic GoF State (2026-11-10, César Sánchez)

- **Task:** The member's match lifecycle update, which replaces the earlier answers on `Transition`, hand-over, `allows`, the sealed `MatchAction` and the string phase.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Match lifecycle update. It replaces every earlier answer about Transition, hand-over, allows, the sealed MatchAction and the String phase [...]", with the follow-ups "update the one that exists if needed, else leave as is", "rethrow", the `resolvePlay` flow ("calls transitionTo(Resolving); runs history.run(MoveCommand), which calls takeTurn once [...]") and `_leaveResolving` ("It does not touch the clock: pausing/resuming the timer belongs in the engine's transitionTo, driven by the phase it enters").
- **Result:**
  - `IMatchAction<TMove>` is an open interface; each of the six actions is its own class (the request-object form, with no enum), all in `match_actions.dart`, and its `toString()` is its name.
  - `IMatchState` has only `phase` and `handle`; `IMatchContext` gains `transitionTo` and `reject`. `Transition`, the hand-over loop and its guard, and `allows` are gone; `canUndo` and `canRedo` return the history's answer.
  - `ResolvingState` has `resolvePlay`, `resolveUndo` and `resolveRedo`; the rules check a move once, inside the turn. If the rules throw, the match goes back to Playing and rethrows. The engine's `transitionTo` drives the clock from the phase entered.
  - The state × action table in the README and its test follow the member's table; the test also fails when a phase has no state or row, or a listed action has no column.
  - 378 domain tests and 13 CLI tests pass.
- **Team changes:** The member designed the lifecycle and relayed an external review (corrections #38 to #40); Claude Code asked how a rejected move leaves Resolving, what happens when the rules throw, and what the shared exit of Resolving is called, and the member decided each.
- **Lessons or limitations:** A test can check only the actions it lists: Dart can't list an interface's implementations without reflection, so a new action class nobody adds to the table test goes unchecked. With an open interface, the compiler no longer lists the states to update.

*Note (2026-11-10):* the member then had the seven action types put in one file, `match_actions.dart` (one class per action, no enum), and asked why the factories import the actions: no factory or rules code does; only the three factory tests do, to play a match. The states, moves, engine, class and layer diagrams were redrawn for the new lifecycle.

### 67. Each match state says whether the clock runs (2026-11-10, César Sánchez)

- **Task:** Take the phase switch out of the engine's `transitionTo`.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Remove the switch on next.phase from transitionTo: the engine must not decide by phase (a new state would require editing it). Add `bool get clockRuns` to IMatchState [...] transitionTo calls `next.clockRuns ? _timer.resume() : _timer.pause();` before switching state. Make the match timer's resume() start it if it has never started, and make resume() and pause() idempotent [...]"
- **Result:**
  - `IMatchState.clockRuns`: true for Playing and Resolving, false for the other four. `transitionTo` resumes or pauses the clock from it and names no phase.
  - `MatchTimer` already started on a first `resume()` and ignored a repeated `resume()` or `pause()`; its contract now says so, and tests pin it.
  - New tests: Menu to Playing starts the clock; a move through Resolving never pauses it; Paused, Victory and GameOver stop it; `resume()` and `pause()` twice change nothing; only Playing and Resolving run the clock. 386 domain tests and 13 CLI tests pass.
- **Team changes:** The member caught that Claude Code's `transitionTo` (entry 66) switched on the entered phase, which the engine must not do.
- **Lessons or limitations:** `IMatchTimer.start()` is no longer called by the engine; only the timer's own tests use it.

### 68. Undo and redo check the history; the timer loses start() (2026-11-10, César Sánchez)

- **Task:** The member's decisions on the two reviews' advisory findings.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "resolveUndo/resolveRedo must not ignore the history's bool: if undo()/redo() returns false, transitionTo(PlayingState) and return ctx.reject(...) [...] Remove IMatchTimer.start() if nothing calls it (check tools/play_cli and tests too); resume() starts a timer that never started", plus two clock tests and the new wording of correction #38.
- **Result:**
  - `resolveUndo` and `resolveRedo` go back to Playing and refuse ("no move to undo" or "no move to redo", the same reasons Playing gives) when the history answers false, with no `StateRestored`. Both new tests failed on the previous code and pass now.
  - Tests: an empty history refused in Resolving; the rules throwing during an undo and during a redo (back to Playing, rethrown); the clock counting on from the paused total after a resume; a real `MatchTimer` growing through Playing, Resolving and Playing without a reset.
  - `IMatchTimer.start()` and `MatchTimer.start()` are removed; nothing outside the timer's tests called them, and those now use `resume()`. The engine and class diagrams drop it.
  - 392 domain tests and 13 CLI tests pass.
- **Team changes:** The member chose which advisory findings to act on and reworded correction #38.
- **Lessons or limitations:** Undo and redo ignored the history's answer, so an empty history still looked accepted; the review found it because no test asked for the refused case.

### 69. A shared diagram style (2026-11-10, César Sánchez)

- **Task:** Replace the diagrams' shared style with the member's, and word the undo and redo refusals better.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Replace docs/diagrams/style.iuml with the attached style (no coloured circles, no shadows, Arial, 192 dpi, the yellow palette, layer colours by stereotype). Re-render all diagrams [...]", then "1. Fix B / 2. Fix A / 3. Fix B / correct/remove the row 38 mention and word the other one better".
- **Result:**
  - The member's style, with its four end-of-line comments moved to their own lines (PlantUML reads `'` as a comment only at the start of a line, so every diagram failed on them), the colour variables the extensibility diagram uses added back, and no `smetana` layout, which drew an arrow across that diagram's title. The colour legend now appears only in the layers diagram. All nine diagrams were re-rendered and checked.
  - The undo and redo refusals read "no move to undo" and "no move to redo", in Playing and in Resolving; correction #38 no longer mentions a row that does not exist.
  - 392 domain tests and 13 CLI tests pass.
- **Team changes:** The member supplied the style and chose each fix after Claude Code showed the rendered diagrams.
- **Lessons or limitations:** The layer colours by stereotype apply to no class yet: no diagram tags its classes with `<<application>>` and the others.

### 70. The match context no longer exposes the clock or the counter (2026-11-10, César Sánchez)

- **Task:** Decide who is responsible for the match's time and move count, and remove what no one used.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Is IMatchTimer unused now? what was it for? is the an abstraction for the move counter?", "Who shouuld be responsible for each?", then "Approved".
- **Result:**
  - `IMatchContext.timer` and `IMatchContext.moveCounter` are removed: since `clockRuns`, no state or command read them. A state or command now reaches time and moves only through `transitionTo` and `commit`.
  - `IMatchTimer` stays as the engine's view of the clock's controls; `MoveCounter` keeps no control interface, since only the engine calls `increment()`, inside `commit`.
  - The engine and class diagrams drop the two members. 392 domain tests and 13 CLI tests pass.
- **Team changes:** The member approved the split of responsibilities Claude Code proposed.
- **Lessons or limitations:** The context kept two members after the states stopped reading them; asking who reads each member, not who might, is what showed them unused.

### 71. The engine names no concrete state (2026-11-10, César Sánchez)

- **Task:** Remove the engine's last dependency on a concrete match state.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Is it good to call the initial state directly from the engine? does that not make it break DIP?", then "fix 1".
- **Result:**
  - `GameEngine`'s `initial` is now a required `IMatchState`: no nullable parameter and no `MenuState` default inside the engine (DIP; hard rule 8). The CLI screens and the tests pass `const MenuState()`.
  - The engine and class diagrams show the new signature. 392 domain tests and 13 CLI tests pass.
- **Team changes:** The member spotted the DIP problem in a default Claude Code had treated as harmless.
- **Lessons or limitations:** A default value inside the engine hid a dependency on a concrete state; Claude Code had called it harmless, and the member's DIP question caught it.

### 72. Results always carry a reason (2026-11-10, César Sánchez)

- **Task:** Remove the nullable reasons from the domain's three result types (hard rule 7).
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Implement the simple solution in 3 if it does not break SOLID and/or Clean Architecture and best practices", with "Rename to reason" for `TurnResult` and "\"accepted\" everywhere" for the text.
- **Result:**
  - `ActionResult.reason`, `Validation.reason` and `TurnResult.reason` are non-null: `'accepted'` when accepted, the refusal's reason otherwise. Callers branch on `accepted` or `isAccepted`, never on the text.
  - `TurnResult.rejection` is renamed `reason`, and `TurnResult` gets the `accepted` and `rejected` constructors that `ActionResult` and `Validation` already had, so a refused turn cannot be built without its reason. `TurnTemplate` no longer needs a `?? 'move rejected'` fallback.
  - Two tests pin that an accepted result says `'accepted'`. The class, rules and states diagrams show the non-null fields. 393 domain tests and 13 CLI tests pass.
- **Team changes:** The member rejected Claude Code's first proposal (a `when` callback, in effect an Either) as too convoluted and chose an always-present reason.
- **Lessons or limitations:** The word `'accepted'` carries no information; it exists only so the field is never null.

*Note (2026-11-10):* the review of this change found that Claude Code had replaced a reason check in a Lines test with a duplicate of the line above it, so the test no longer checked the reason; the next commit restores it.

### 73. The match state runs the move; the history only records it (2026-11-10, César Sánchez)

- **Task:** Remove the nullable turn result that `MoveCommand` parked for `ResolvingState` to read back with `!` (hard rule 7).
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "For 4, keep exploring if there is a way to avoid creating new classes, and why is the result nullable at all?", then "option C for 4."
- **Result:**
  - `ICommand<TResult>`: `execute()` gives back what it produced; `MoveCommand` returns its `TurnResult`, so the nullable `result` field and the `!` are gone.
  - `ICommandHistory.run` becomes `record`: `ResolvingState` executes the command (the invoker) and records it only when the move was accepted; `CommandHistory` keeps it and clears redo, `NoHistory` keeps nothing. No new class.
  - Three history tests that checked the history refusing a failed command were removed, since that decision moved to `ResolvingState`; the engine tests `should_not_record_a_rejected_move_when_history_is_present` and `should_redo_when_a_rejected_move_follows_an_undo` keep covering it. 390 domain tests and 13 CLI tests pass.
  - The README's Command, Memento and Null Object sections and the moves, engine and class diagrams follow.
- **Team changes:** The member asked for a way without new classes and chose option C over a throwing getter (option A).
- **Lessons or limitations:** `_before` and `_after` stay nullable inside `MoveCommand`: a snapshot does not exist before the move runs.

### 74. A grid abstraction: coordinates, axes and directions behind interfaces (2026-11-11, César Sánchez)

- **Task:** The first step of the geometry refactor the member approved: the abstractions and their hexagonal implementations, with nothing else changed yet.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2` (the plan was discussed with `claude-opus-5-5`, `claude-haiku-5-5` and `claude-fable-5-2`).
- **Prompt:** "Approved, implement along with the other stashed appovals, names lose Hex and the implementations get them back [...]", then "2. option i", "names approved (use the second one for the iterator interface)", "grid abstraction if it does not properly fit bridge".
- **Result:**
  - `ICoord` (`components`, `+`, `-`, rotation through `IRotatable`, an order through `Comparable`), `IAxis`, `IDirection` (`step`, `axis`, `alongStep`) and `IGridGeometry` (`directions`, `axes`, `cellAt`, `ring`).
  - `HexCoord` implements `ICoord` and reads another coordinate's components in one private constructor, which throws when the coordinate comes from another kind of grid; `HexAxis` implements `IAxis`; `HexDirection` (six values, in rotation order) and `HexGeometry` are new.
  - Nothing uses the abstractions yet. 400 domain tests and 13 CLI tests pass.
- **Verification:** `dart test`: 400 domain tests and 13 terminal tool tests pass.
- **Team changes:** The member corrected the plan several times before approving it: `ICoord` must not be generic; shapes stay plain sets of coordinates; the hexagon region does not belong on the geometry; each factory chooses its geometry.
- **Lessons or limitations:** "Both coordinates belong to the same grid" is a runtime check, not a compile-time fact; two grids with the same number of components would not trip it.

### 75. The board, shapes and iterators hold ICoord, and each factory chooses the geometry (2026-11-11, César Sánchez)

- **Task:** The second step of the geometry refactor: the renames the member approved and the switch from `HexCoord` to `ICoord` everywhere a coordinate is only stored, compared or passed.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`.
- **Prompt:** "names lose Hex and the implementations get them back", "names approved (use the second one for the iterator interface), hexagonboardbuilder, fixedboardbuilder", "Agreer each factory is supposed to choose", "Agree on the geometry-aware parser".
- **Result:**
  - Renamed: `IHexShape` to `IShape`, `HexShapeCell` to `ShapeCell`, `HexShapeComposite` to `ShapeComposite`, `HexBoard` to `Board`, `IHexIterator` to `IBoardIterator`, `StandardBoardBuilder` to `HexagonBoardBuilder`, with their files.
  - `Board(outline, geometry)` keys its cells by `ICoord` and asks the geometry how a ring is walked; `axisLines` takes the axes to walk, so `LinesRules` receives the grid's axes from its factory. Shapes, pieces, moves and events hold `ICoord`.
  - `FixedBoardBuilder(geometry, parseCell, layout)` takes its layout in the constructor and asks the geometry which cell each text position is; its "no layout yet" state and `fromLayout` are gone, with the three tests of that state. `HexagonBoardBuilder` receives the geometry its board uses.
  - Each factory passes `const HexGeometry()`. `HexCoord.from(coord)`, the one place that reads a coordinate's components, is public so the terminal tool can draw a cell's column and row.
  - No behaviour change. 398 domain tests and 13 CLI tests pass.
- **Verification:** `dart test`: 398 domain tests and 13 terminal tool tests pass.
- **Team changes:** The member decided that shapes stay plain sets of coordinates and that the hexagon rule stays in its builder, against two designs Claude Code proposed (a hexagon method on the geometry, and a separate hexagon shape class).
- **Lessons or limitations:** The terminal tool is hex-specific: it converts each coordinate with `HexCoord.from` to draw it. `HexCoord.from` and the tool's use of it were not named in the approved plan.

### 76. A slide names a direction of the grid (2026-11-11, César Sánchez)

- **Task:** Item C of the approved cleanup: Merge's move holds a direction type, so the direction checks and the `null` go.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`.
- **Prompt:** "I do approve of removing the unecessary check Also, we were given green light on making everything abouth the coords and axes extensible, so maybe with ICoords and IAxes or maybe IDirections (whichever is easier) can help solve this", then "this will be this issue's (C) fix".
- **Result:**
  - MRG-03 in `docs/specs/merge.md` was updated first: a move can only name one of the grid's directions, so the "not one of the six" refusal no longer exists.
  - `SlideMove` holds an `IDirection`. `MergeRules` reads `direction.axis` and `direction.alongStep`, receives the grid's directions from its factory for the "can anything move?" check, and loses the axis search, the nullable slide, both direction checks and the `!`.
  - `HexCoord.directions` is removed; `HexDirection.values` is the one list of the six directions.
  - The test of the invalid-direction refusal is removed with the case. 397 domain tests and 13 CLI tests pass.
- **Verification:** `dart test`: 397 domain tests and 13 terminal tool tests pass.
- **Team changes:** The member asked for the direction abstraction instead of the smaller fix Claude Code first proposed (a check in `validate` and a throwing lookup).
- **Lessons or limitations:** `SlideMove` accepts any `IDirection`, so a direction of another grid would compile; a match has one grid, so none exists to pass.

### 77. The board gives a cell or says it is empty (2026-11-11, César Sánchez)

- **Task:** Item D of the approved cleanup: remove the nullable cell read and the positional records from the board, its iterators and Merge.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`.
- **Prompt:** "Approved, implement along with the other stashed appovals, names lose Hex and the implementations get them back", then, for the terminal tool, "read the state on the CLI".
- **Result:**
  - `Board.at` returns a cell and throws a `StateError` on an empty position; callers ask `isEmpty` first. `remove` returns nothing.
  - `AxisLineIterator` and `RingIterator` return positions only, so they no longer copy cells or pair a position with a nullable cell.
  - `MergeRules` slides on a board: on the state's own board in `apply`, and on a clone in `validate` and `evaluate`. The private `_Slide` class is removed.
  - `TilesMerged` carries the positions where tiles merged and is no longer generic. `MergeScoring` reads the merged tiles from the state after the move.
  - The terminal tool describes a turn's events after the move, so its Merge line reads the merged values from the board.
  - 398 domain tests and 13 CLI tests pass, with the same game results as before.
- **Verification:** `dart test`: 398 domain tests and 13 terminal tool tests pass, with the same game results as before. The `gentle-ai` review of this commit approved it.
- **Team changes:** The member chose to read the merged values from the state in the terminal tool instead of keeping them on the event.
- **Lessons or limitations:** A search-and-replace Claude Code ran over the tests turned one assertion into its opposite; the test run caught it. `validate` and `evaluate` now clone the whole state to try a slide, which costs more than the old read-only pass on a large board.

### 78. A history is created unlimited or limited (2026-11-11, César Sánchez)

- **Task:** Remove the nullable `maxDepth` parameter of `CommandHistory`, which stood for "no limit" (hard rule 8).
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`.
- **Prompt:** "Nullables 5: is it just a new constructor? Is that allowed?", then the approval of the whole plan.
- **Result:**
  - `CommandHistory()` keeps every command and `CommandHistory.limited(depth)` keeps the last `depth`. `MergeFactory` builds `CommandHistory.limited(1)`.
  - The public `maxDepth` field is gone. The Merge factory test now checks the behavior (two recorded commands allow one undo) instead of reading the field.
  - 398 domain tests pass.
- **Verification:** `dart test`: 398 domain tests pass. The `gentle-ai` review of entries 78 to 80 approved them.
- **Team changes:** None; the member approved the two constructors as proposed.
- **Lessons or limitations:** A private nullable field still remembers "no limit" inside the class. No caller passes or reads it.

### 79. The engine reports a listener's error instead of rethrowing it (2026-11-11, César Sánchez)

- **Task:** Stop a failing listener from turning an accepted move into an exception, and remove the failure the engine stored between calls.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`.
- **Prompt:** "A listener's error no longer reaches the caller of dispatch / is this good for this use case (an app)?", then the approval of the whole plan.
- **Result:**
  - New port `IListenerErrorSink` in `engine/events/`, with one method, `report(error, trace, event)`.
  - `GameEngine` takes the sink as a required part and reports each listener error to it. The stored `_failure`, `_throwFailure` and the deferred rethrow are removed, so `dispatch` returns what the state decided.
  - The terminal tool passes `PrintingListenerErrorSink`, which prints the error and lets the session go on.
  - Tests use `FakeListenerErrorSink`. Every test engine gets one that fails the test when it receives a report, so a failed `expect` inside a listener is not lost. The three listener-error tests now check the reports.
  - 398 domain tests and 13 CLI tests pass.
- **Verification:** `dart test`: 398 domain tests and 13 terminal tool tests pass. The `gentle-ai` review of entries 78 to 80 approved them.
- **Team changes:** The member questioned whether swallowing the error suits an app before approving. They also asked which layer the logging sink Claude Code had sketched belonged to, so only the port and the terminal tool's sink were built.
- **Lessons or limitations:** The engine trusts the sink not to throw and does not guard the call. The names `FakeListenerErrorSink` and `PrintingListenerErrorSink` were chosen by Claude Code and are pending the member's approval.

### 80. A result always names its level (2026-11-11, César Sánchez)

- **Task:** Remove the nullable `String? levelId` of `GameResult`, where `null` stood for "this game has no levels" (hard rule 7).
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`.
- **Prompt:** "For 5, is the usage o a parameter only used sometimes the point that Null Object wants to tackle with a different Object for just that?", then "Hard disagree on B, it sounds unreasonable to send the factory."
- **Result:**
  - New value object `LevelId` in `shared/`, compared by value, with the named value `LevelId.none` for a match outside any level.
  - `GameResult.levelId` is a non-null `LevelId` that defaults to `LevelId.none`. `Progress` keys the stars by `LevelId`.
  - `LevelStarsProgress` keeps the stars under the result's level id and compares nothing with `LevelId.none`: only a variant with levels creates that model.
  - 402 domain tests pass (four new ones for `LevelId` and the default).
- **Verification:** `dart test`: 402 domain tests pass. The `gentle-ai` review of entries 78 to 80 approved them and flagged the weakened progress test, fixed in entry 84.
- **Team changes:** The member rejected Claude Code's other proposal, a leaderboard key given by each factory, and chose to keep the level in the result.
- **Lessons or limitations:** `FitLevel.id` is still a `String`; whoever builds a `GameResult` wraps it in a `LevelId`. A result with stars and no level would be stored under `LevelId.none`; no variant produces one.

### 81. The tray keeps its pieces and records the used slots (2026-11-11, César Sánchez)

- **Task:** Remove the nullable tray slots of `LinesState` and `FitState`, where `null` stood for "already played" in Lines and "no piece left" in Fit.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`.
- **Prompt:** "Other options for the tray issue that do not necessarily make a new class, does it have nothing to do with the piece source?", then "implement the easiest one, that works in cases where there are infinite pieces, limited pieces, and it updates positions properly".
- **Result:**
  - Both states hold `List<Piece<...>> tray` with no `null`, plus `Set<int> usedSlots`. A slot keeps its number, so the other pieces never move.
  - Lines marks the played slot and, when every slot is used, deals the whole tray in the same draw order as before and clears the set (LIN-02).
  - Fit refills the played slot from the level's source; when the source is exhausted it marks the slot instead (FIT-04). `isComplete` compares the used slots with the tray.
  - The terminal tool reads `usedSlots` to print "used" and "empty".
  - 405 domain tests and 13 CLI tests pass (three new ones: both clones copy the used slots, and a short level gets a short tray).
- **Verification:** `dart test`: 405 domain tests and 13 terminal tool tests pass. The `gentle-ai` review of entries 81 and 82 approved them.
- **Team changes:** The member asked for options without a new class and chose the set of used slots, naming the field `usedSlots`.
- **Lessons or limitations:** A Fit level with fewer pieces than the tray size now starts with a shorter tray, so a move on a slot past it is refused as "not in the tray" where it used to be "empty". A used slot still lists the piece played from it, so a reader must check `usedSlots` first.

### 82. Three test suggestions from the reviews (2026-11-11, César Sánchez)

- **Task:** Add the three small suggestions the automated reviews of the engine commits left open.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`; the suggestions came from the `gentle-ai` reliability reviews.
- **Prompt:** "add the three small reviews".
- **Result:**
  - The two tests of an undo and a redo with nothing to restore now check the order of the events: resolving, playing, then the refusal.
  - Two new tests at the state level, with `FakeCommandHistory.calls`: a move the rules reject is not recorded, and an accepted move is recorded exactly once.
  - The doc comment of `FakeMatchContext` is wrapped at the line limit again.
  - 407 domain tests pass.
- **Verification:** `dart test`: 407 domain tests pass. The `gentle-ai` review of entries 81 and 82 approved them.
- **Team changes:** None.
- **Lessons or limitations:** The suggestions were not blocking, so they waited two commits; the member had to ask what they were before approving them.

### 83. Docs and diagrams for the grid abstraction and the cleanup (2026-11-11, César Sánchez)

- **Task:** Bring the README, `docs/EXTENSIBILITY.md`, `docs/requirements.md` and the diagrams in line with entries 74 to 82.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`; PlantUML 1.2024.7 through `tools/render-diagrams`.
- **Prompt:** "grid abstraction if it does not properly fit bridge".
- **Result:**
  - README: a new "The grid abstraction" part in the Generic Engine section (the four interfaces, their hexagonal implementations, what a square grid would add, and the run-time check it costs), a "Grid" row in the variants table, and updates to the Builder, Value Object, SRP, OCP and DIP texts and the DIP snippet.
  - `docs/EXTENSIBILITY.md`: the geometry in the "choose the board" step, a "another grid shape" row, `IGridGeometry` as an extension point, the listener error sink in the match assembly, and the refreshed evidence paragraph (21 variant files changed since `700d1ae`).
  - `docs/requirements.md`: the current class names in GEN-01, PAT-02 and PAT-14, and Q-7 marked as decided.
  - Seven diagram sources updated and all nine images rendered again; the extensibility diagram shows the grid as an extension point.
- **Verification:** Documentation and diagrams only: every diagram rendered with `tools/render-diagrams` and its image checked. The `gentle-ai` review of entries 83 and 84 approved them.
- **Team changes:** The member decided the section's name: a grid abstraction, not Bridge, unless it properly fit the pattern. Claude Code judged that it does not and wrote why in the section.
- **Lessons or limitations:** The diagrams were left stale through entries 74 to 82 and fixed here in one pass, against the rule that a diagram changes in the same commit as the code. The square-grid path is described but not tested, and the README says so.

### 84. Fixes after the reviews of entries 77 to 82 (2026-11-11, César Sánchez)

- **Task:** Act on the advisory findings of the three automated reviews that the member chose to fix.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`; the findings came from the `gentle-ai` readability, reliability and resilience reviews.
- **Prompt:** "Fix the weakend test, I dont know what an assert is but I do not want language shortcuts, options to fix the throwing IListenerErrorSink, make the tests for merge then." and "Make a test for that case in fit".
- **Result:**
  - `LevelId` refuses an empty value with an `ArgumentError` in every build. Its `assert`, which only runs in debug mode, is gone, so the constructor is no longer `const`.
  - The progress test that Claude Code had weakened in entry 80 is two honest tests again: a result with stars and no level keeps them under `LevelId.none`, and a result with no stars changes nothing.
  - Two Merge tests pin that `validate` and `evaluate` leave the given state unchanged, and one Fit test pins the refusal of a slot past a short tray.
  - The doc comment of `Board.at` says a position has a cell only when it is inside the outline and not empty.
  - 411 domain tests pass.
- **Verification:** `dart test`: 411 domain tests pass; removing both clones in `MergeRules` was tried and made 24 tests fail. The `gentle-ai` review of entries 83 and 84 approved them.
- **Team changes:** The member rejected the `assert` as a language shortcut and asked for the tests. The listener error sink stays as it is until the member picks one of the options Claude Code listed.
- **Lessons or limitations:** The review said removing a clone in `MergeRules` would fail no test; removing both made 24 existing tests fail, so that claim was wrong and the new tests only make the intent explicit. Claude Code had weakened a test to make a behavior change pass, and a reviewer caught it, not Claude Code.

### 85. A sink that throws no longer cuts the announcement short (2026-11-11, César Sánchez)

- **Task:** Decide what the engine does when the listener error sink itself throws, and treat a blank level id as empty.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-fable-5-2`.
- **Prompt:** "I think finish the announcement then rethrow" and "LevelId cannot be empty if it is not the NullObject".
- **Result:**
  - `GameEngine` catches what the sink throws, keeps announcing every event of the action to every listener, keeps what the action did, and then throws the sink's first error from `dispatch` with its own stack trace. A private `_SinkFailure` holds the error and its trace until then.
  - Before this, a throwing sink left the match stuck in the resolving phase and the other listeners unheard; two new tests show it and now pass.
  - `LevelId` also refuses a value of only spaces.
  - 414 domain tests pass.
- **Verification:** `dart test`: 414 domain tests and 13 terminal tool tests pass, the two new sink tests failing before the fix; `dart analyze --fatal-infos` and `dart format` clean; the import checker reports no violations. The `gentle-ai` review of this commit approved it.
- **Team changes:** The member chose this option over the one Claude Code recommended (ignore what the sink throws), so a broken sink stays visible.
- **Lessons or limitations:** The engine stores a failure between the announcement and the end of `dispatch` again, as it did before entry 79, now only for the sink's own errors. The limitation noted in entry 79 (an unguarded sink call) no longer holds.

### 86. The merge event carries the merged tiles (2026-11-11, César Sánchez)

- **Task:** Let `TilesMerged` carry the tiles a slide merged, not only where they ended.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Yes for merge carrying the tiles but why is a new class needed".
- **Result:**
  - `TilesMerged<TTile>` holds `cells`, a `Map<ICoord, TTile>`: each merged tile under the position it ended on. No new class was needed: a map already names both the position and the tile.
  - `MergeScoring` sums the tiles of the event and no longer reads the board after the move. Its tests now pass empty boards, so the points can only come from the event.
  - The terminal tool describes a merge from the event alone, so `describeMergeEvent` and the describer parameter of `TurnLog.take` are gone.
  - 414 domain tests and 13 terminal tool tests pass.
- **Verification:** `dart test`: the changed merge tests failed first and then passed, with 414 domain tests and 13 terminal tool tests; `dart analyze --fatal-infos` and `dart format` clean; the class diagram rendered again and checked. No review: the `gentle-ai` assessment found it under the review budget.
- **Team changes:** Claude Code had proposed a named position-and-tile class; the member asked why one was needed, and a map made it unnecessary. The member also first asked for a result without a level to earn no stars, then corrected it to keep counting them; that change was reverted before the commit.
- **Lessons or limitations:** This partly reverses entry 77, where the event lost its tiles and the scoring read the board instead.

### 87. A square grid proves the geometry is extensible (2026-11-11, César Sánchez)

- **Task:** Check, with tests and fakes, that every game runs on a grid that is not hexagonal.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code; `claude-opus-5-5` planned and checked the work, and a `claude-sonnet-5-5` subagent at medium effort wrote the fakes and the tests.
- **Prompt:** "Check with some tests and fakes the use of every type of level with now square grid in order to check true extensibility in geometry".
- **Result:**
  - New test file `test/geometry/fake_square_grid.dart` with the four names the member approved: `FakeSquareCoord` (turns 90 degrees per step), `FakeSquareAxis`, `FakeSquareDirection` and `FakeSquareGeometry` (rings as square outlines).
  - 48 new tests in existing files: the square geometry itself, a `Board` built from text with `FixedBoardBuilder`, and Lines, Merge and Fit played on square boards (clearing a row and a column, slides and merges in four directions and a Merge win, a Fit figure completed with a piece turned a quarter).
  - Nothing under `packages/domain/lib` changed: the rules take their axes and directions as parameters, so they ran on the square grid as they are.
  - The parts still tied to hexagons are `LinesPieceSource`'s piece catalog, `HexagonBoardBuilder` and each factory's choice of `HexGeometry`; a square variant would supply its own. Q-7 in `docs/requirements.md` says so.
  - 462 domain tests pass.
- **Verification:** `dart format --set-exit-if-changed` and `dart analyze --fatal-infos` clean; `dart test`: 462 domain tests pass, run by the subagent and again by Claude Code, which also checked the fakes for type checks, nullables and records. The member skipped the offered review.
- **Team changes:** The member approved the fake names; the subagent added the tests to existing files so no other name was needed.
- **Lessons or limitations:** The doc comments of `IRotatable` and `FitPlacement` still say a rotation step is 60 degrees, which is true only of the hexagonal grid.

### 88. The diagrams move back to Mermaid, with a sequence diagram per game (2026-11-11, César Sánchez)

- **Task:** Redraw every diagram in the style of the team's target-design artifact, up to date with the code, and add a sequence diagram per game.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code; `claude-opus-5-5` planned the work, set up the renderer and checked the images, and three `claude-sonnet-5-5` subagents at medium effort wrote the diagrams in parallel.
- **Prompt:** "Check the provided artifacts updated propositions for diagrams, not all of them", "I need you to update them since you are running the newer build", "I need you to either complement the current design of diagrams you hold with that artifacts style or just change back to mermaid in order to make it look good, doesn't matter that generics would be represented like class<T>, it looks better on mermaid" and "Finally complement by making a Sequence Diagram of the Creation of each of the games, making a valid move, and the winning exactly on the next move."
- **Result:**
  - Fourteen Mermaid sources in `docs/diagrams/`, each with its PNG: the full class diagram, engine, variants, states, rules, moves, one diagram per variant (`lines`, `fit`, `merge`, replacing `implemented-variants`), the layer and extensibility diagrams, and `lines-sequence`, `merge-sequence` and `fit-sequence`. The PlantUML sources and `style.iuml` are gone.
  - Each sequence diagram shows the terminal tool assembling the match from the factory, one valid move through `PlayingState`, `ResolvingState`, `MoveCommand` and the rules, and the next move ending it: a win for Merge and Fit, and game over for Lines, which is endless.
  - `tools/render-diagrams` runs the pinned Mermaid CLI 12.0.0 through `npx` with the shared `mermaid-config.json`. It renders an SVG first to read each diagram's natural width, so a wide diagram is not shrunk to the CLI's 800px page.
  - The README, `docs/EXTENSIBILITY.md`, `docs/requirements.md` (DIA-01, DIA-03, DIA-04, ARC-06) and the `hexa-diagrams`, `hexa-design-docs` and `hexa-generic-engine-docs` skills point to the new files; the README explains the move back to Mermaid.
- **Verification:** All fourteen diagrams rendered with `tools/render-diagrams`; Claude Code opened the engine, extensibility and Merge sequence images and checked that every diagram link in the README and `docs/EXTENSIBILITY.md` resolves. The member skipped the offered review.
- **Team changes:** The member chose Mermaid with the pinned CLI over restyling PlantUML, approved every file name, and chose game over as the end of the Lines sequence.
- **Lessons or limitations:** The first renders were shrunk to about 2,350px wide, which left the full class diagram unreadable; a subagent worked around it by hand for one file, and Claude Code fixed the script for every file instead. The full class diagram keeps about 85 of its relationships and replaces the rest with notes, so it stays legible.

### 89. Pattern audit and branch status before the upper layers (2026-11-11, César Sánchez)

- **Task:** Check that the core patterns are implemented correctly, and how complete the branch is before the application layer starts.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code; two `claude-sonnet-5-5` subagents at medium effort, read-only; `claude-opus-5-5` checked their main claims against the code.
- **Prompt:** "Evaluate each core pattern and confirm they are implemented correctly (no stateful factories, no OCP breaking states and no weird implementations of the moveCommands and the history)" and "After check branch completion level (teammate will handle leaderboaard and player beacause they will do the backend) so i can finally begin work on some upper layers (in order to deprecate the CLI with at least one use case, one viewmodel and one UI model)".
- **Result:**
  - No factory keeps state, no state holds fields, and undo and redo only restore snapshots, never running the rules again.
  - Smells reported to the member, not fixed: `WeightedPieceSource` uses positional records read with `$1` and `$2` (against hard rule 7); `MoveCommand` keeps its snapshots in nullable fields; the states pick actions with a type-pattern `switch`; a rejected move announces two phase changes.
  - The domain blocks no use case. `packages/application` and `packages/adapters` are empty, and `IUseCase` does not exist yet.
- **Verification:** Read-only work. Claude Code checked the main claims in the code: the `$1`/`$2` records in `WeightedPieceSource`, the nullable snapshots in `MoveCommand`, and that the resolving and playing phases both keep the clock running.
- **Team changes:** None yet; the fixes and the names for the upper layers wait for the member.
- **Lessons or limitations:** The audit called `ResolvingState` "not a real state"; that is the design the team agreed earlier (playing hands moves to resolving), not a defect.

### 90. The weighted piece source takes a map instead of positional records (2026-11-11, César Sánchez)

- **Task:** Remove the positional records `(piece, weight)` that `WeightedPieceSource` read with `$1` and `$2`, against hard rule 7, without a new class.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "can this be fixed only touching that same class without creating a new one?", then "approved the map change."
- **Result:**
  - `WeightedPieceSource` takes a `Map<TPiece, int>` from each piece to its weight. A map names both halves, so no record and no new class are needed; it keeps insertion order, so the draw walks the pieces in the same order and every seeded test keeps its values.
  - `LinesPieceSource`'s catalog and `MergeTileSource` changed only their literals; 21 test call sites did the same, and two test names now say "map".
  - No `$1` or `$2` is left in the domain's `lib/`. 462 domain tests and 13 terminal tool tests pass.
- **Verification:** `dart test` failed first (the changed tests no longer compiled) and then passed: 462 domain tests and 13 terminal tool tests; `dart analyze --fatal-infos` and `dart format` clean; no `$1` or `$2` left in `lib/`. The member skipped the offered review.
- **Team changes:** The member asked for a fix that touches only this class; the map was Claude Code's answer, and the member approved it.
- **Lessons or limitations:** The same piece can no longer be listed twice: equal pieces share one entry, and a repeated key keeps only its last weight, so a catalog that wants a piece more often lists it once with the summed weight. Neither catalog repeats a piece. (Corrected on 2026-11-11: the first wording said a repeated piece takes its summed weight, which a review showed was wrong.)
- **Note (2026-11-11):** The member chose to keep `MoveCommand` as it is (it plays its own move; its private snapshots stay nullable and can't be read empty). The full class diagram and the Lines and Merge diagrams now show `WeightedPieceSource(Map<TPiece, int> weights)`.
  
### 91. AI-usage report format and README sections from other groups' examples (2026-11-10, César Reyes)

- **Task:** Compare the README and AI-usage reports of two other groups' public repositories, which the professor had praised, with ours, and adopt what our documents lack in form (not content: the other groups built a different game).
- **Branch / PR:** `docs/ai-usage-report-format`
- **Tool:** Claude, claude.ai project with Claude Code (Sonnet 5.5, then Opus 5.5).
- **Prompt:** "Te estoy pasando los links a repositorios que el profesor le gustó el README y el reporte del uso de la IA, para poder imitarlo y modificar las reglas y esas cosas sobre lo que estamos haciendo en el proyecto." (English: "I'm sending you links to repositories whose README and AI-usage report the professor liked, so we can imitate them and adjust our rules to what we are doing in the project.")
- **Result:** A comparison table (theirs / ours / what to change). Then: this file's header, the "How we work with AI" section and two new entry fields (branch or pull request, Verification); in the README, a Contents list, a Documentation table, the backend link, the branch rule in Contributing, a Team section, and the AI Usage section corrected to say only César Sánchez uses Engram and gentle-ai; the `hexa-ai-usage-log` and `hexa-readme-structure` skills updated to match. The backend repository received the same format in its own pull request.
- **Verification:** Documentation only; no code changed, so no tests were run. README headings checked against §6.1 and the skill's skeleton; every new link checked against the files in the tree.
- **Team changes:** The member decided the backend gets the skeleton directly and this repository a pull request proposing the format, and asked not to copy the other groups' skills or harness, only how they report AI use.
- **Lessons or limitations:** Another group's report guides only the form: each borrowed section still had to be checked against §6.1 and §7.2, and the two skills changed to match.

### 92. Fixes from the reviews of the merge event, the square grid and the weight map (2026-11-11, César Sánchez)

- **Task:** Act on the non-blocking findings of the two `gentle-ai` reviews of entries 86, 87 and 90 that were worth fixing, while the branch's pull request is open.
- **Branch / PR:** `refactor/domain-geometry-cesar-sanchez` (its open pull request)
- **Tool:** Claude Code, `claude-opus-5-5`; the findings came from the `gentle-ai` readability and reliability reviews.
- **Prompt:** "Fix them on the branch, i already sent the PR but it is not merged yet".
- **Result:**
  - The square-grid Lines tests refill the tray with a square single piece instead of the hexagonal one, so the group uses square coordinates only.
  - The square-grid groups of Lines, Merge and Fit build their rules for each test, so no test draws from another's generator.
  - A terminal tool test checks the merge line ("merged: 4 at (1, 0)"), which is written from the event alone.
  - `WeightedPieceSource` reads its total from its own copy of the map, so the total and the draw always walk the same entries.
  - Doc comments: `TilesMerged` must be created with its tile type, because scoring and listeners find it by that type; the square fake's north points down the page in a text layout.
  - Entry 90's lesson is corrected (a repeated key keeps its last weight; nothing is summed), and the README's Documentation table now links `docs/diagrams/`, where the diagram sources and their PNGs are.
- **Verification:** `dart format`, `dart analyze --fatal-infos` clean in both packages; `dart test`: 462 domain tests and 14 terminal tool tests pass. The new terminal tool test failed when the merge line's case was removed from `event_text.dart`, and passed with it restored.
- **Team changes:** The member chose to fix the findings on the open pull request's branch.
- **Lessons or limitations:** Three findings were left as they are: the fake accepts any two-number coordinate (the run-time check entry 74 accepts), entry 87's "no domain code changed" is true of its own commit, and the test named for refusing another grid's coordinate tries only a three-number fake.
- **Note (2026-11-11):** The `gentle-ai` reliability review of this entry approved it and flagged two gaps, now fixed: the Fit tests that play several moves built new rules for each move (they now play one match), and nothing proved the weight total (a test with an identity map holding two equal pieces now does; it fails against the source before this entry). 463 domain tests pass.

### 93. The engine holds its move counter through IMoveCounter (2026-11-11, César Sánchez)

- **Task:** Stop `GameEngine` from naming the concrete `MoveCounter`, one of the import mistakes the member asked Claude Code to look for.
- **Branch / PR:** `fix/engine-concrete-deps`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Why is the engine using a SeededRandom instead of the IRandomSource interface?? check for other import mistakes", then "IMoveCounter" as the name.
- **Result:**
  - New interface `IMoveCounter` in `engine/`, extending `IMoveCounted` with `increment()`, in the same shape as `IMatchTimer` over `ITimed`. `MoveCounter` implements it, and `GameEngine` takes and holds an `IMoveCounter`.
  - The README's interface-segregation paragraph names both engine-only interfaces; the engine and full class diagrams show `IMoveCounter`.
  - No behaviour change.
- **Verification:** `dart format`, `dart analyze --fatal-infos` clean; `dart test`: 463 domain tests and 14 terminal tool tests pass; both diagrams rendered and the engine diagram checked as an image.
- **Team changes:** The member named the interface. Of the other two findings, the member chose to keep `IScoringPolicy` in `shared/` ("shared is implied to work in many places") and asked why `SeededRandom` needs a new interface before deciding.
- **Lessons or limitations:** The engine still names `SeededRandom` until the member decides how the generator is saved and put back.

### 94. The engine holds its random generator through IRestorableRandom (2026-11-11, César Sánchez)

- **Task:** Stop `GameEngine` and `StateMemento` from naming the concrete `SeededRandom`, the main import mistake the member found.
- **Branch / PR:** `fix/engine-concrete-deps`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Why is the engine using a SeededRandom instead of the IRandomSource interface?? check for other import mistakes", then, after asking why not add `clone` and `restoreFrom` to `IRandomSource`, "I approve, it should be with the other similar ones", and "for the tests, EVERY random source should be repeatable, that is a requierement from the project".
- **Result:**
  - New interface `IRestorableRandom` in `engine/`, next to `IMatchTimer` and `IMoveCounter`: it extends `IRandomSource` and `IRandomSeeded` with `position` and `moveTo(position)`. The rules and piece sources still draw through `IRandomSource`; only the engine can save and put back where the sequence is.
  - `SeededRandom` implements it: its position is its 32-bit state, and `moveTo` refuses a number outside 32 bits. `restoreFrom` is gone. A snapshot keeps the position, a number, instead of a copy of the generator, so no cast is needed.
  - The engine imports nothing concrete from `shared/`; only `IScoringPolicy`, which the member chose to keep in `shared/`, is still imported from there.
  - The README's "Random, yet repeatable" paragraph, the engine diagram and the full class diagram name the interface.
  - Every random source the tests use is repeatable: `SeededRandom` with fixed seeds, or scripted fakes; nothing reads `dart:math`'s `Random` or the clock.
- **Verification:** The three new `SeededRandom` tests failed first (no `position` or `moveTo`) and then passed; `dart format`, `dart analyze --fatal-infos` clean; `dart test`: 463 domain tests and 14 terminal tool tests pass; both diagrams rendered and the engine diagram checked as an image.
- **Team changes:** The member asked why the counter has two interfaces and whether rewinding was any different from holding the history before approving the separate interface, and placed it with the engine's other control interfaces.
- **Lessons or limitations:** `restoreFrom` refused a saved copy from another seed; a position is a plain number and carries no seed, so that refusal is gone with it (its test became the 32-bit range test). Only the engine calls `moveTo`, with numbers its own generator gave.
- **Note (2026-11-11):** The `gentle-ai` reliability review approved this entry. It flagged the lost seed check as a warning (a snapshot from an engine with another seed would now be put back silently; only misuse reaches it) and suggested a test that `moveTo` accepts the edges 0 and 0xFFFFFFFF, now added: it fails if the range check uses `>=`. 464 domain tests pass.

### 95. Every random source reports its seed (2026-11-11, César Sánchez)

- **Task:** Make the seed part of the randomness port, as the member decided after reading the assignment's testing rule.
- **Branch / PR:** `fix/engine-concrete-deps`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "seeds are literally named explicitly 3 times in the project", then the assignment's §3.6 line "Usar mocks o stubs para sustituir las dependencias externas (repositorios, servicios de red, generador aleatorio con semilla fija)" and "this is for test, i do believe every IRandomSource needs to have the seed".
- **Result:**
  - `IRandomSource` declares `int get seed` next to `nextInt`. It is declared on the port itself, not by extending `IRandomSeeded`, because the folder rules let `contracts/` import only `contracts/`.
  - The three test stubs (`_FakeScriptedRandom`, two `_FakeEveryValue`) report a fixed seed of 0, as stubs of "a random generator with a fixed seed".
  - `SeededRandom`'s existing `seed` satisfies the port; `IRestorableRandom` still lists `IRandomSeeded`, the capability §3.2 names.
  - The README's randomness paragraph and the engine and full class diagrams show the seed on `IRandomSource`.
- **Verification:** The three stubs failed to compile against the new port first; `dart format`, `dart analyze --fatal-infos` clean; `dart test`: 464 domain tests and 14 terminal tool tests pass; both diagrams rendered.
- **Team changes:** Claude Code recommended keeping the seed off `IRandomSource` (no code reads it through the port, and the scripted stubs have no real seed); the member decided every source must have one, citing §1.4, GEN-04 and §3.6.
- **Lessons or limitations:** `IRandomSeeded` now repeats a getter that every random source already has; it stays because §3.2 names it as a separate capability.

### 96. IRandomSeeded is removed (2026-11-11, César Sánchez)

- **Task:** Remove the `IRandomSeeded` capability, which repeated the seed every random source now reports.
- **Branch / PR:** `fix/engine-concrete-deps`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "IRandomSeeded seems useless now does it not? i rather remove it."
- **Result:**
  - `capabilities/i_random_seeded.dart` is deleted. `IRestorableRandom` implements only `IRandomSource`, which already declares `seed`.
  - The README's capability list names four interfaces and says a seed is not a capability; the `hexa-design-docs` skill's interface-segregation example notes that §3.2 names `IRandomSeeded` and why the team removed it; the full class diagram drops it.
- **Verification:** `dart format`, `dart analyze --fatal-infos` clean; `dart test`: 464 domain tests and 14 terminal tool tests pass; the class diagram rendered.
- **Team changes:** The member removed it; Claude Code had kept it because §3.2 names it.
- **Lessons or limitations:** The assignment's interface-segregation example (§3.2) names `IRandomSeeded`; the README now explains why the seed sits on `IRandomSource` instead, in case the jury asks.

### 97. SeededRandom moves to engine/ (2026-11-12, César Sánchez)

- **Task:** Move `SeededRandom` next to the engine interface it implements, as the last review suggested, so `shared/` no longer imports `engine/` for it.
- **Branch / PR:** `fix/engine-concrete-deps`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Explain the warning, and yes move the SeededRandom and explain how it works and how it would be used".
- **Result:**
  - `lib/shared/seeded_random.dart` is now `lib/engine/seeded_random.dart`, beside `IRestorableRandom`, `MatchTimer` and `MoveCounter`; its test moved from `test/shared/` to `test/engine/`. Moved with `git mv`, so the history follows the file.
  - 18 imports (domain tests and the terminal tool's three screens) point to the new path; no file in the domain's `lib/` imports it.
  - The full class diagram draws it in the engine group.
- **Verification:** `dart format`, `dart analyze --fatal-infos` clean in both packages; `dart test`: 464 domain tests and 14 terminal tool tests pass; the import checker finds no violations in 114 files (its two guideline notes are the `IScoringPolicy` imports the member chose to keep); the class diagram rendered.
- **Team changes:** The member approved the move and stated the layer rule for the upper layers: an adapter may import application and domain types, but a driving adapter never creates or calls `GameEngine` itself, and going one layer at a time is strongly preferred.
- **Lessons or limitations:** A file's folder decides what imports it: `SeededRandom` in `shared/` made `shared/` import `engine/`, and moving it beside its interface removed that import.

### 98. AGENTS.md gets the layer-crossing rule (2026-11-12, César Sánchez)

- **Task:** Write down the member's rule for crossing layers before the upper layers start.
- **Branch / PR:** `fix/engine-concrete-deps`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "At Compile Time (Imports): An Adapter (Layer 3) is legally allowed to import types from both the Application Layer (Layer 2) and the Domain Layer (Layer 1) / At Runtime (Control Flow): A Driving Adapter (UI Presenter, CLI Controller) should never instantiate or invoke GameEngine directly, bypassing the Application Use Cases. / Although it is HEAVILY encouraged to go only layers one by one please", then "write the rule in agents.md".
- **Result:** Hard rule 9 in `AGENTS.md`: an adapter may import application and domain types, a driving adapter never creates or calls `GameEngine` and sends every action through a use case, and skipping a layer is discussed with the team first.
- **Verification:** Documentation only; the rule was read back against the member's wording and the repository map it refers to.
- **Team changes:** The member set the rule after rejecting a view-model sketch by Claude Code that sent moves straight to the engine.
- **Lessons or limitations:** The import checker cannot see run-time calls, so rule 9 is checked by review, not by script.
  
### 99. ODD method documented in the AI usage rules (2026-11-12, César Reyes)

- **Task:** Explain in this file how the team plans work with ODD, which is used locally and so is not visible in the repository.
- **Branch / PR:** `docs/odd-in-ai-usage` (its pull request)
- **Tool:** Claude (claude.ai project thread with Claude Code), Sonnet 5.5.
- **Prompt:** (paraphrase) "ODD is how we decide whether a task is small or large and, if large, write a task document first. We keep those documents local for now, but the professor should be able to see the method somewhere, in the AI usage declaration."
- **Result:** One new rule (rule 5) under "How we work with AI" that describes the small/large split, the task document with Specs, Tasks and Log, and that the documents stay local in `odd/`.
- **Verification:** Documentation only; no code changed, so no tests were run. Checked that `odd/` is in `.gitignore` of the game repository.
- **Team changes:** None.
- **Lessons or limitations:** A method kept only in gitignored files is invisible to whoever grades the repository, so it has to be stated where the professor reads.

### 99. Domain simplification audit; createRules takes only what it uses (2026-11-12, César Sánchez)

- **Task:** Audit a ten-item plan to simplify the domain against the code, the hard rules, the requirements and a teammate's use-case branch, and apply only what holds.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-fable-5-2`, with Engram.
- **Prompt:** "Follow the intructions in the domain_simplification_audit_plan.md file, very specialized sub-agents are allowed as long a they follow the ruling of lower-cost and high specificity in prompting […] Make sure to evaluate against possible use cases from upper layers are not disrupted, like the one's on a teammates branch for example […]", then "accept 4 and explain the change on 7, particularly the _random being dropped on lines. the item 5 doc fix is also approved."
- **Result:**
  - A verdict per item, with the code line, rule or recorded decision behind it. Claude Code advised against items 1, 2, 3, 5, 6 and 8, found items 9 and 10 need no change, accepted item 4 and proposed a smaller version of item 7.
  - Item 4: `IGameVariantFactory.createRules(scoring, random)` no longer receives the move count and the playing time, which no factory read. The three factories, the CLI screens, the tests, the README snippet, `docs/EXTENSIBILITY.md` and five diagrams follow.
  - Item 5, documentation only: the comment on `IGameRules.validate` and step 7 of `docs/EXTENSIBILITY.md` no longer say the playing state calls `validate`.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (464 tests pass) and in `tools/play_cli` (14 tests pass). The five diagrams were re-rendered and `variants.png` was opened to confirm the new signature.
- **Team changes:** The member accepted item 4 and the documentation fix, left item 1 undone ("if removing it is more trouble than not, then don't"), asked for an explanation of item 7 before deciding, and said the audit was meant to look at an explosion of interfaces.
- **Lessons or limitations:** Several items rested on premises the code no longer matched: item 5 said nothing in the engine calls `evaluate`, but `ResolvingState` calls it on undo and redo. Claude Code recommended item 4 before reading `docs/EXTENSIBILITY.md`, which offered those two parameters to rules that need the moves or the time; after this change, rules with a move or time limit would need `createRules` widened again.
- **Note (2026-11-12):** The member undid item 4 the same day: "I'd like to keep the door open". `createRules(scoring, moves, time, random)` is back, with a sentence in its comment saying why the two parameters stay, and the five diagrams are back to their 2026-11-11 versions. The documentation fix of item 5 stays. The member also kept `IUndoable` as the ISP example and left item 7 as it is. Checked with `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (464 pass) and `tools/play_cli` (14 pass).
- **Correction (2026-11-24):** this entry repeats number 99, which entry 99 above already uses. Entries are never renumbered, so both keep it.

*Note (2026-12-10):* this entry and the one above share the number 99, given twice when two branches each added an entry; both keep it, since other documents cite entries by number.

### 100. Whole-domain audit before the application layer; why MatchPhase is closed (2026-11-12, César Sánchez)

- **Task:** Audit the whole domain package, tests included: robustness, the engine, rules, moves and variants diagrams against the code, SOLID and GoF, the documented and undocumented trade-offs that matter for a new game, Clean Architecture and the project's rules, readiness for the application layer, and the cost of a later move to Value Objects and Entities. Also add the comment that says the set of match phases is closed on purpose.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-fable-5-2`, with Engram.
- **Prompt:** "Agreed on adding the comment to prevent audit mistakes. Also Begin an extensive audit of the whole project's domain layer, tests included, is it robust, do the diagrams match the code (check only engine, rules, moves and variants, no need for too much specificity)? does it comply with SOLID and GoF patterns? Is every trade-off documented accordingly and does it follow Clean Architecture and also the project's guidelines? Is the client ready to move to higher layers (Teammate will hande Player and Leaderboard and connection to backend)? How bad/difficult will the refactoring to using Object Values and Entities be, will it be a nightmare? Please list every trade-off documented and ones found that are undocumented, only relevant ones to extension (new games for example)."
- **Result:**
  - One code change: three comment lines on `MatchPhase` saying the set is closed on purpose, unlike the open `IMatchAction`.
  - The audit report, given in the conversation; it changed no other file. Its findings that need a decision:
    - `const MenuState()` written inside generic code compiles as `MenuState<Never, Never, Never>` and throws a `TypeError` on the first `dispatch`. The planned generic `StartGameUseCase` is that case; it must write `MenuState<TCell, TMove, TState>()`.
    - Nothing in `lib/` or the CLI builds a `GameResult`. A generic use case cannot fill its `stars` and `levelId` without knowing the game, and `FitLevel.id` is a `String` while `GameResult.levelId` is a `LevelId`.
    - Rules that read the move count would see it before the commit during a turn and after it on undo and redo; only `FitScoring`'s `+ 1` is documented.
    - A time limit can only end a match when an action arrives: the engine has no tick.
    - A match in progress cannot be rebuilt from saved data: `MoveCounter` and `MatchTimer` always start at zero, and `FixedPieceSource` hides its position.
    - Three stale documents: the `StateMemento` note in `docs/diagrams/moves.mmd` ("a copy of the generator"; the code keeps its position), the `MergeRules.standard` snippet in the README (it lacks the `directions` parameter), and the README and `docs/EXTENSIBILITY.md` saying the square-grid path is not tested (the tests run the board, `FixedBoardBuilder` and the three rules on a fake square grid).
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (464 tests pass). Line coverage computed from `dart test --coverage`: 839 of 883 lines, 95.0 %. The import checker reports no violation in 114 files and two `FOLDERS` guidelines. A throwaway script outside the repository played Merge and Lines with random moves for 300 seeds each (about 147,000 and 6,000 accepted moves), checking that a refused move changes nothing, that undo and redo restore the exact board and score, that the move count equals the accepted moves, that the same seed repeats the same game and that a Merge game with undo and redo ends like one without; no check failed. Class names of every diagram source were matched against the code by script.
- **Team changes:** The member agreed to the comment before it was written. The audit's findings wait for the member's decisions; none was applied.
- **Lessons or limitations:** The random-play script first passed `const MenuState()` from a generic function and failed at run time, which is how the first finding was found: the analyzer accepts it. The audit read every file of `lib/` but only sampled the tests (names, rule citations, coverage and the script above), and it checked the four diagrams the member named plus class names in the others. Fit was not played by the script.

### 101. Fit's level id becomes a LevelId; stale diagrams and README text fixed (2026-11-12, César Sánchez)

- **Task:** Apply two findings of the audit in entry 100: give `FitLevel` the same `LevelId` type a result reports, and correct the documents the audit found out of date.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-fable-5-2`, with Engram.
- **Prompt:** "Fix the diagrams and the issue with FitLevel.id Hold on for now on the Score OV"
- **Result:**
  - `FitLevel.id` is a `LevelId`, no longer a `String`, so a level and the `GameResult.levelId` of a play of it are the same type. `FitFactory`'s error message prints `level.id.value`. The Fit tests and the CLI's sample levels build their ids with `LevelId(...)`.
  - `docs/diagrams/moves.mmd`: the `StateMemento` note says the memento keeps the generator's position, not a copy of the generator.
  - `docs/diagrams/fit.mmd`: `FitState` no longer shows a `level` field or an aggregation to `FitLevel`, which the code does not have (found while editing; entry 100 had only matched class names in this diagram); `FitLevel.id` is a `LevelId`, with its association.
  - `docs/diagrams/class-diagram.mmd`: `FitLevel.id` is a `LevelId`, with its association.
  - README: the `MergeRules.standard` snippet has its `directions` parameter again, and the grid section says the tests run the board, its iterators and the three games' rules on a test square grid. `docs/EXTENSIBILITY.md` says the same in its table of small rule changes.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (464 tests pass) and in `tools/play_cli` (14 tests pass); the import checker reports no violation. The three diagrams were rendered with `bash tools/render-diagrams fit moves class-diagram`; `fit.png` and `moves.png` were opened and show the changes, and `class-diagram.png` was checked to be a PNG of 24,376 by 12,196 pixels, too large to open here. No new test was written: the change is a type, and a wrong id type no longer compiles.
- **Team changes:** The member chose these two fixes and put the `Score` value object on hold.
- **Lessons or limitations:** A check of class names alone did not catch a field the diagram showed and the code lacked; a diagram check has to compare members too. `FitLevel` still accepts `LevelId.none` as its id; whether a level may have that id was not decided.

### 102. The generator in the state, one method per request, and no session (2026-11-12, César Sánchez)

- **Task:** Start the rebuild of the domain's wiring the member planned (feature document `odd/tasks/domain-engine-cesar-sanchez-v3.md`, tasks T1 and T2): put the random generator and the piece source in each game state, add an absent generator, assemble every match in one place, and evaluate whether a game session class is needed. In the same work, evaluate the classical State pattern (one method per request) against one `handle` that switches on request classes, and whether the domain should keep the Command pattern.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-fable-5-2` and then `claude-opus-5-5`, with Engram.
- **Prompt:** "Start, at the end give a report containing: What changed, why and how it is fixed now [...] If i want to play merge with squares it should be easy to just replace the IGridGeometry form hex to square. Each name question make a question through this GUI", then, during the work, "The engine filtering through a sessions state seems like a demeter law violation", and "Continue and evaluate if there is an actual need for a game session or if it is just delegating the work that the engine would do just fine anyways. If the end result with the game session has less classes over all, then keep it. [...] If having the classical state pattern without the handle() method but the specific ones is cleaner overall even while having many empty methods, then change to that to reduce clutter. Only update diagrams when instructed and delete the sequence ones [...] Evaluate also, is "Wrapping moves in a command" refer to the act of wrapping them from upper layers of the use of command pattern on the domain, depending on which, making a case for removing or keeping the current one".
- **Result:**
  - `IRandomSource` and `IPieceSource` are clonable, and `isExhausted` moved up to `IPieceSource`. Each game state holds its piece source and the match's generator, deals its opening in its own constructor (`MergeState.initial` is new; `HexagonBoardBuilder.scatter` is gone) and copies both in `clone()`. The rules draw from the state they are given each turn, so `createRules` lost its `random` parameter and no rules class keeps a generator.
  - `NoRandom`, the Null Object generator: every draw is 0 and a copy is itself. Fit's match is given it instead of `SeededRandom(0)`.
  - A snapshot is one copy of the state: `IRestorableRandom` and the generator's position in `StateMemento` are gone.
  - `IMoveCounter` and `IMatchTimer` are gone: the engine holds the concrete `MoveCounter` and `MatchTimer`, and everyone else still reads them through `IMoveCounted` and `ITimed`.
  - A `GameSession` holding the match's memory was built and then removed. It saved no class (the engine, the session and the timer against the engine, the counter and the timer), the engine forwarded twelve members to it, and with one method per request every request would have gone from the engine to the session and back. The README already recorded a session as a rejected alternative.
  - The classical State pattern: `IMatchState` and `IGameEngine` have one method per request (`start`, `pause`, `resume`, `play`, `undo`, `redo`), and `IMatchAction` with its six request classes is gone. No state checks a request's type any more (AGENTS.md rule 7), and a request without a move no longer needs the `IMatchAction<Never>` typing. A refusal now reads `'gameOver: play not allowed'`.
  - The Command pattern stays in the domain: PAT-11 asks for "Each move as a Command, for history, undo and redo", and the undo history is a domain rule (LIN-10, MRG-10, FIT-09). The application's use cases will be command-like objects too, but they cannot undo.
  - The CLI's three screens call one helper, `start_match.dart`, which assembles any variant's match.
  - The three sequence diagrams are deleted, with their README section and their place in the diagrams skill. The engine, states and moves diagrams still show the old request classes and engine members; the member asked for diagrams to be updated only when instructed.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (471 tests pass) and in `tools/play_cli` (14 tests pass); the import checker reports no violation and the same two `FOLDERS` guidelines as before. A throwaway script outside the repository played Merge with random moves, undo and redo, and Lines, over 300 seeds each, on the base commit and on the new code: both give the same digest of every final board, score and move count (2340884860), so no seeded game changed. New tests cover `NoRandom`, `MergeState.initial`, the copies of both piece sources, and the clock not stopping while a move is resolved.
- **Team changes:** The member approved the generator in the state, the clonable piece source and the session (entry 100's report), then proposed that the session hold the match state, objected that the engine reached through the session to its state (Law of Demeter), and finally set the rule that decided against the session: keep it only if it leaves fewer classes. The member chose the classical State pattern if it was cleaner, dropped the sequence diagrams and asked for diagrams to be updated only when instructed.
- **Lessons or limitations:** The session looked like a separation of memory from processing, but counting classes and members showed it only moved the same fields behind twelve forwarding members. Removing the request classes makes the set of requests closed: a new request edits `IMatchState`, `IGameEngine` and all six states.

### 103. One turn flow for every game: validation in Playing and a replenish step (2026-11-12, César Sánchez)

- **Task:** Task T3 of the feature document: make the turn follow the member's flow (Playing validates; Resolving resolves, scores, replenishes and evaluates), keep one undo and redo check, and merge the two types that meant "accepted, or refused with a reason".
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "continue", after the member's turn flow ("2. Validate [...] 3. Record Command [...] 4. Apply [...] 5. Resolve [...] 6. Score [...] 7. Replenish: IPieceSource.next() (if needed) (following the random) 8. Evaluate") and the answer "Field named verdict (Recommended)" to the question of how `TurnResult` holds the merged type.
- **Result:**
  - `TurnTemplate.takeTurn` runs validate, apply, resolve, score, `replenish`, evaluate. `replenish` is the new step where every game deals what comes next: Lines a new tray (moved out of `apply`), Fit a refilled slot (moved out of `apply`) and Merge a spawned tile (moved out of `resolve`, which Merge no longer overrides). Lines now announces `TrayRefilled` after `LinesCleared`.
  - `PlayingState.play` asks the rules' `validate` first, so a refused move is heard as `MoveRejected` alone and never enters Resolving; `IGameRules.validate` now has a caller in the engine. `takeTurn` still validates, so the rules stay safe for any caller.
  - The undo and redo check and its texts live only in `PlayingState`; `ResolvingState` no longer checks again.
  - `Validation` is gone: `validate` returns the same `ActionResult` the requests return, moved from `engine/states/` to `engine/`. `TurnResult` holds one as `verdict`, and its `accepted` and `reason` read it.
  - The spec rows FIT-04, LIN-02 and MRG-05 name `replenish` as the place of their rule; README, `docs/EXTENSIBILITY.md` and PAT-13 describe the new order.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (470 tests pass) and in `tools/play_cli` (14 tests pass). The 300-seed random-play script gives the same digest as the base commit (2340884860). New test: the last slot of a Lines tray that completes a line clears it before the new tray is dealt. The two tests of Resolving's second undo and redo check were removed with the check; Playing's refusals keep their tests.
- **Team changes:** The member chose the field name `verdict`.
- **Lessons or limitations:** Validating in Playing and again in `takeTurn` runs `validate` twice for an accepted move; it was kept because `validate` has no side effects and `takeTurn` is a public contract.

### 104. Scoring reads typed facts, and each scoring rule lives in its scoring class (2026-11-12, César Sánchez)

- **Task:** Task T4 of the feature document: give the scoring policies a typed record of the turn instead of the event list, and move the rule bodies that the factories held as closures into the scoring classes.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "continue", after the member's choices "Scoring as a value in the state" and "the factories fix with the scoring", the names `LinesTurn` / `lastTurn` and `starsAfterTime`, and "i believe the level should just give it's "bracket", that way it can even be shown on a levels description in the UI".
- **Result:**
  - `IScoringPolicy.pointsFor(before, after)` lost its event list. Lines' rules record each turn in `LinesState.lastTurn` (a `LinesTurn` with `cellsPlaced` and `linesCleared`), Merge's in `MergeState.lastTurn` (a `MergeTurn` with the merged tiles). `LinesScoring` no longer uses `is` and `MergeScoring` no longer uses `whereType`.
  - The streak rule is written in `LinesScoring`: `streakFactor`, `streakThreshold` (moved from `LinesRules`) and `streakApplies`, which `LinesFactory` passes to `BonusMultiplierScoring` instead of a closure.
  - Fit's stars are written in `FitScoring`: the moves penalty, and `starsAfterTime` (the time penalty, the one-star floor and "a turn that won nothing stays at 0"), which `FitFactory` passes to `TimedScoring` instead of a closure. `FitScoring`'s unreachable floor is gone.
  - `StarBrackets` holds a level's four limits and checks that each second limit is not below its first; `FitLevel.brackets` replaces the four fields and the two `starsLostTo...` methods. `FitScoring` receives only the brackets.
  - Spec rows FIT-01, FIT-13 and LIN-08 name the new owners; the README's Strategy and Decorator snippets show the new signatures.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (472 tests pass) and in `tools/play_cli` (14 tests pass). The 300-seed random-play script gives the same digest as the base commit (2340884860), so every score is unchanged. New tests cover `streakApplies`, `starsAfterTime` (the time brackets, the one-star floor, zero on a non-winning turn) and two equal merges in one turn; FitLevel's two star tests moved to FitScoring.
- **Team changes:** The member chose the record in the state over a fourth type parameter, kept the decorators, and asked that the level hold only its brackets.
- **Lessons or limitations:** A rule's facts are now kept twice, in `lastTurn` and in the turn's events: the events tell listeners, the record tells the scoring.

### 105. The rules build the result of a finished match (2026-11-12, César Sánchez)

- **Task:** Task T5 of the feature document: let the rules build the `GameResult` when a move ends the match, so the layers that save progress and scores receive it without knowing the game.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "continue", after "The rules should be the one to make the GameResult after a finishing move, since they are the ones that give an "Outcome"." and the approved name `conclude`.
- **Result:**
  - `IGameRules.conclude(state, elapsed)` returns the match's `GameResult`. `TurnTemplate` gives every variant the default (the score, whether the state is won, the playing time); `FitRules` overrides it to add the level's id and, once won, its stars, so `FitRules` receives the `LevelId` from `FitFactory`.
  - `MatchWon` and `MatchLost` carry that `GameResult` instead of a bare score; `ResolvingState` asks the rules for it when a move ends the match. `IMatchContext` exposes the playing time for it.
  - `GameResult` and `LevelId` moved from `shared/` to `engine/`, since an engine contract now returns them; the progress models in `shared/` import them from there.
  - The CLI prints the score from the result. FIT-14 names `FitRules.conclude`.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (473 tests pass) and in `tools/play_cli` (14 tests pass); the import checker reports the same two `FOLDERS` guidelines. New and changed tests check a won Fit level's result (score, won, stars, level id, playing time), a lost Lines game's result and a won Merge game's result.
- **Team changes:** None beyond the member's decision that the rules build the result.
- **Lessons or limitations:** `conclude` evaluates the state again to know whether it was won, although `ResolvingState` already knows the outcome; it keeps the method's signature to the state and the time.

### 106. One tray class and one placement event for the tray games (2026-11-12, César Sánchez)

- **Task:** Task T6 of the feature document: merge the tray that Lines and Fit each kept (pieces by slot, played slots, the same checks) into one class, and their two identical placement events into one.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "continue", after "agree on merged concepts" and the approved names `PieceTray` and `PiecePlaced`.
- **Result:**
  - `PieceTray<TPiece>` in `shared/`: the pieces by slot and the played slots, with `dealt` (deals up to a size, stopping when the source runs out), `holds`, `isUsed`, `use`, `refill`, `isSpent` and `clone`. `LinesState` and `FitState` hold one instead of a list and a set; each game keeps its own rule for when a slot is refilled and its own refusal texts.
  - `PiecePlaced` moved from `variants/lines/` to `shared/`, and `FitPiecePlaced` is gone: Fit now announces `PiecePlaced` too. The CLI prints one line for both.
  - LIN-02 and FIT-04 name `PieceTray` among their owners.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (478 tests pass) and in `tools/play_cli` (14 tests pass). The 300-seed random-play script gives the same digest as the base commit (2340884860). New tests cover the tray: dealing stops when the source runs out, spent once every slot is played, a refilled slot is offered again, the slots it holds, and a copy that does not share the played slots.
- **Team changes:** The member chose the names.
- **Lessons or limitations:** The cell checks of a placement (inside the board, on empty cells) are still written in both `LinesRules.validate` and `FitRules.validate`.

### 107. Any game on any grid: the factories receive their geometry (2026-11-12, César Sánchez)

- **Task:** Task T7 of the feature document: remove the last dependencies on the hexagonal coordinate outside `geometry/`, so a game can be played on another grid by changing only the `IGridGeometry` it is given.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "If i want to play merge with squares it should be easy to just replace the IGridGeometry form hex to square", "want to make linespiecesource not depend on hexcoord but ICoord", and the approved names `origin` and `RadialBoardBuilder`.
- **Result:**
  - `IGridGeometry.origin`, the cell rings are walked around and piece shapes start from.
  - `RadialBoardBuilder` replaces `HexagonBoardBuilder`: it builds the board from the grid's rings out to a radius (a hexagon on the hexagonal grid, a square on a square grid) and names no coordinate class. It sorts the cells in the grid's order, which on the hexagonal grid is exactly the order the old builder produced, so seeded games pick the same cells.
  - `LinesPieceSource(geometry)` builds its six shapes from the grid's origin, first direction and last direction; on the hexagonal grid they are the same cells as before.
  - `LinesFactory`, `MergeFactory` and `FitFactory` receive their `IGridGeometry` in their constructor and no longer write `const HexGeometry()`; the CLI and the tests pass `const HexGeometry()`.
  - README and `docs/EXTENSIBILITY.md` describe playing an existing game on another grid; PAT-02 and the test conventions' example use the new builder's name.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (481 tests pass) and in `tools/play_cli` (14 tests pass). The 300-seed random-play script gives the same digest as the base commit (2340884860). New tests play a whole Merge match through `MergeFactory` on the test square grid (a 5 by 5 board, two starting tiles, accepted slides that spawn), build a square with `RadialBoardBuilder`, and deal Lines' six pieces on the square grid.
- **Team changes:** The member chose `RadialBoardBuilder` over keeping `HexagonBoardBuilder` and asked that `LinesPieceSource` depend on `ICoord`.
- **Lessons or limitations:** The full class diagram still shows `HexagonBoardBuilder` with `scatter`; the member asked for diagrams to be updated only when instructed.

### 108. Sweep for comments that described the old design (2026-11-12, César Sánchez)

- **Task:** Task T8 of the feature document: search the domain and the CLI for retired names and comments that still described the old wiring.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "continue", under the feature document's task "Sweep for retired names and stale comments".
- **Result:** Six doc comments corrected: `FixedBoardBuilder` names `RadialBoardBuilder`; `IUndoable`, `IListenerErrorSink`, `MoveRejected` and `ICommand` speak of requests instead of `dispatch` and actions; `LinesState`'s comment rewrapped. A search for `IRestorableRandom`, `moveTo`, `dispatch`, `IMatchAction`, `Validation`, `scatter`, `HexagonBoardBuilder`, `FitPiecePlaced`, `IMoveCounter`, `IMatchTimer` and "engine's generator" finds nothing left in `lib/` or the CLI.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (481 tests pass); comments only, so no test changed.
- **Team changes:** None.
- **Lessons or limitations:** The diagrams `engine`, `states`, `moves` and `class-diagram` still show the old design; the member asked for diagrams to be updated only when instructed.

### 109. Diagrams redrawn after the rebuild, a board diagram, and the State pattern's trade-offs (2026-11-12, César Sánchez)

- **Task:** Redraw every diagram the rebuild made out of date, add a board diagram, and write down the trade-offs of the classical State pattern and of validating a move in Playing.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the pinned Mermaid CLI.
- **Prompt:** "Update the diagrams and the trade-off of state pattern", then, to the question of which diagrams, "Update all, add board", and "Also update the diagrams in the claude artifcat i've been using".
- **Result:**
  - Redrawn: `engine`, `states`, `moves`, `rules`, `variants`, `lines`, `merge`, `fit`, `class-diagram`, `extensibility-diagram` and `layers-diagram`, all dated 2026-11-12. They show one method per request, the generator and piece source in each state, `NoRandom`, the replenish step, `conclude` and `GameResult`, `ActionResult` and `TurnResult.verdict`, `LinesTurn`, `MergeTurn`, `StarBrackets`, `PieceTray`, `RadialBoardBuilder`, `IGridGeometry.origin` and the factories' geometry.
  - New `board.mmd`: the board, its two builders, its iterators, the shapes, the grid geometry and `PieceTray`. The README shows it under Architecture; DIA-01 and the diagrams skill list it.
  - README, State pattern: the trade-offs of closed requests (thirty refusing methods written out, a new request edits every state, requests are no longer values the outer layers can store) and a new decision, "Playing validates a move before Resolving takes it", with what it saves on a refused move and the second `validate` it costs an accepted one.
  - The member's "HexaBlock Diagrams" artifact shows the current diagrams.
- **Verification:** All twelve sources rendered with `bash tools/render-diagrams` (exit 0); `board.png` was opened and shows every class, and every image is several hundred KB, not an error render. A search of the sources finds none of the retired names.
- **Team changes:** The member chose to update every diagram and add a board diagram.
- **Lessons or limitations:** The full class diagram is about 18,900 by 14,700 pixels; it was checked by size, not opened.

### 110. Hexa Merge written for its own tile instead of any mergeable tile (2026-11-13, César Sánchez)

- **Task:** Make Merge's rules, state, scoring, turn record and events concrete on `MergeTile`, keep `IMergeable`, update the diagrams that show Merge's generics and the member's diagrams artifact, and push.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "why is MergeRules generic? it can implement the int value (or the mergeTile i see exists) no problem, since it is an implementation of a variant. Is there a reason? how much does that change things?", then "make it concrete, dont delete the IMergeable, update only the relevant diagrams after and push. I make the PR's" and "Don't forget the artifact".
- **Result:**
  - `MergeRules`, `MergeState`, `MergeScoring`, `MergeTurn`, `TilesMerged` and `TileSpawned` lost their `TTile` type parameter and use `MergeTile`, as Lines uses `Color` and Fit `PieceId`.
  - `MergeRules(scoring, directions, {target = 2048})` checks `tile.value == target`; the `TilePredicate` typedef and the static `MergeRules.standard` are gone. `MergeScoring()` adds `tile.value`, so the factory no longer passes a function to read the number.
  - `IMergeable` stays: `MergeTile` implements it and the rules merge through `canMergeWith` and `mergeWith`.
  - Five tests that played a fake tile without value equality were removed with the generality they proved; the same behaviours stay covered with `MergeTile`.
  - README: the `TTile` row of the bounds table is gone and the Merge passage explains the change and its trade-off; MRG-08 names `MergeRules` and its target. Diagrams `merge`, `rules`, `class-diagram` and `extensibility-diagram` redrawn; the member's "HexaBlock Diagrams" artifact shows them.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (476 tests pass) and in `tools/play_cli` (14 tests pass). The 300-seed random-play script gives the same digest as before (2340884860). The four diagrams rendered; `merge.png` was opened and shows the concrete types.
- **Team changes:** The member chose to keep `IMergeable`.
- **Lessons or limitations:** Another mergeable tile type would now need its own rules or the type parameter back.

### 111. Domain audit and its follow-up: injected counter and clock, no shared weighted source, one result field less (2026-11-13, César Sánchez)

- **Task:** Audit `packages/domain` for SOLID, undocumented trade-offs, class explosion, misuse, extensibility and the match flow, without subagents; then fix what the member chose from the report, keeping the diagrams for the end.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the `hexa-diagrams` skill.
- **Prompt:** An audit of nine points (paraphrase), then: "Fix the docs, the wrong wordings and the incomplete ones, wrong contracts like con IRotateable and the extensibility diagram […] Drop WeightedPieceSource and make those that implement it have their own logic about it, since that broke DIP, thus its one less class, the variant specific ones stay / MoveCounter and MatchTimer have to remain injectable, if that can be done through ownership then do, if not, then implement simple IMoveCounter and IMatchTimer interfaces / If there is no way to standardize GameResult without making it generic, then document the trade-off, i feel like there is no need to have both stars and score […] Promise the ICoord, test for it, if the code change touches anything big report back", and later "do make gameResult generic, but ONLY if it does not break or add more generics anywhere else".
- **Result:**
  - A written audit report, published as a private page for the member.
  - `IMoveCounter` and `IMatchTimer` in `engine/`; `GameEngine` takes them injected, `MoveCounter` and `MatchTimer` implement them, and a test drives fakes through them.
  - `WeightedPieceSource` removed: `LinesPieceSource` picks one of its six pieces, equally likely, and `MergeTileSource` a 2 nine times in ten, each from the state's generator; seeded games draw the same numbers as before. Tests use a new `FakeRepeatingPieceSource`.
  - `GameResult.stars` removed: Fit's score is its stars, and `LevelStarsProgress` keeps it per level. A generic `GameResult` was not made, because the events and progress models that hold it would need the type parameter too; its doc comment records the trade-off.
  - Merge copies only the board to test a slide.
  - Every domain folder may import `shared/` (import checker, its skill and the README).
  - Doc comments fixed in `IRotatable`, `Outcome`, the event classes, `IRandomSource`, `ResolvingState` and the factory interface; README, `docs/EXTENSIBILITY.md` (with a table of what a variant cannot add) and the LIN-11, MRG-11, FIT-10 and FIT-14 rows corrected.
  - Seven diagrams redrawn and re-rendered, and the member's "HexaBlock Diagrams" page updated.
  - Explanations with code of five flow findings, why `ICoord` is `Comparable`, and what a self-bounded `ICoord` would cost (about 45 files and a fourth engine type parameter), which was reported back and not done.
- **Verification:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (473 tests pass) and `tools/play_cli` (14 tests pass); the import checker reports no violations; the seven diagrams rendered and were opened.
- **Team changes:** The member kept the observer as it is ("Observer pattern does not automatically demand for a class that mediates between the observable and observers"), chose a fake piece source for the tests ("Lines and Merges have their own implementations and odds"), confirmed the name `FakeRepeatingPieceSource`, rejected an `is` guard in `HexCoord.from`, and asked for the diagrams only once every finding is resolved.
- **Lessons or limitations:** The project's review tool rated the uncommitted change high-risk but needed an input whose format it does not document, so the review was moved to after the commit.

### 112. A transition's events are heard before its new phase (2026-11-13, César Sánchez)

- **Task:** Make the engine's event order match the flow a UI needs: what a turn did is heard while the match is still resolving, and the next phase is announced last.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Flow-1: Make the events match the correct UI flow"
- **Result:**
  - `GameEngine.transitionTo` announces the transition's events while the state being left is current, then switches the state and the clock, then announces `MatchStateChanged`. A move is heard as `MatchStateChanged(resolving)`, the turn's events, `PointsScored`, `MatchWon` or `MatchLost`, then `MatchStateChanged` of the next phase. Starting, pausing and resuming follow the same rule.
  - No interface signature changed; the contract of `IMatchContext.transitionTo` and the doc comments of `MatchStateChanged`, `PointsScored` and `ResolvingState` describe the new order, and so does the README's "Event order" paragraph.
  - A test reads the engine's phase as each event of a winning move arrives; the expected lists of 20 engine and state tests were reordered, and two Merge tests and three state tests now look for `MatchWon` or `MatchLost` among the events instead of at the end.
- **Verification:** Red first (the new phase test failed with the old order), then `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (473 tests pass) and `tools/play_cli` (14 tests pass).
- **Team changes:** The member chose to change the order rather than let the UI queue its animations.
- **Lessons or limitations:** The diagrams' notes on the order wait until every finding of the audit is resolved, as the member asked.

> Note (2026-11-13): once the member asked for them, the notes of `states.mmd` and `class-diagram.mmd` were updated to this order and re-rendered, and the member's "HexaBlock Diagrams" page shows them.

### 113. Coordinates without an order of their own (2026-11-13, César Sánchez)

- **Task:** Answer whether a coordinate of another grid can reach a hexagonal one, and take `Comparable` out of `ICoord`.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "I don't like is checking, is there a reasonable scenario where this might be an issue given that there is only one game at a time" and "No external libraries allowed, either make it and add it to contracts/capabilities or remove it and use another thing"
- **Result:**
  - `ICoord` no longer implements `Comparable`; `HexCoord` and the test's square coordinate lost `compareTo`. `RadialBoardBuilder` keeps its cells in the order the grid walks its rings, and `AxisLineIterator` walks the outline in the order the shape lists its cells, which `IShape.cells` now promises. A seeded game still repeats, but a Merge seed spawns on other cells than before.
  - `ICoord`'s doc now promises only what is checked: a coordinate with another number of components throws, one with the same number is not detected, and one `IGridGeometry` makes every coordinate of a match, so no `is` check was added.
  - A test checks that the board lists its cells ring by ring in walking order; the ordering test and the `compareTo` assertions were removed.
- **Verification:** The suite was first run with the two sorts removed (473 pass), then the change was made; `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (473 tests pass) and `tools/play_cli` (14 tests pass); the import checker reports no violations.
- **Team changes:** The member rejected the `is` guard and asked for no type from outside the domain's own contracts.
- **Lessons or limitations:** `Comparable` belongs to `dart:core`, the library every Dart file imports, not to a package; it was removed because the domain did not need an order once the grid's walk was fixed.

> Note (2026-11-13): the removal of `Comparable` was undone in entry 115; the narrower doc of `ICoord` stays.

### 114. A test that guards the match assembly (2026-11-13, César Sánchez)

- **Task:** Choose how to make sure the scoring reads the same move counter the engine raises, and answer three questions on the previous changes.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Options for flow-2 and what would that test be for or do", then "I chose A for now, keep it as a concern though", and "Is the different spawns I'm merge bad? Or just different than before. Is the loss off Comparable bad? Why does creating a new IComparable not work like the Comparable from dart?"
- **Result:**
  - Three options explained with code: a test of the shared assembly, a named rules factory given to the engine, or rules that build their own scoring. The member chose the test.
  - `should_lose_two_stars_to_moves_when_level_one_takes_six_moves` in the play tool's screen tests solves sample level 1 in six moves and expects one star. `docs/TEMPORARY.md` says the test moves to `StartGameUseCase` with the assembly.
  - Answers: the new Merge spawns are only different, since every empty cell stays equally likely; a domain `IComparable` would not work with Dart's `List.sort()` without a comparator, which casts to `Comparable` (checked with a scratch program that threw `type 'C' is not a subtype of type 'Comparable<dynamic>'`).
- **Verification:** The test was run against a copy of `startMatch` that gave the scoring a second `MoveCounter`: it failed (the level was not reported solved with one star). With the real `startMatch`: `dart format`, `dart analyze --fatal-infos` and `dart test` in `tools/play_cli` (15 tests pass).
- **Team changes:** The member keeps the engine change as an open concern, and keeps `GameResult` as it is, also as a concern.
- **Lessons or limitations:** The test guards only the assembly it runs; another place that assembles a match would need its own.

### 115. Comparable is back on coordinates (2026-11-13, César Sánchez)

- **Task:** Answer whether Hexa Fill, the assignment's example of a fifth game, can be added without editing existing code, and whether `Comparable` breaks the rule against outside libraries; then bring `Comparable` back.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Would switching back to Comparable break our no libraries dependency?", "Of course a new game requires new parts. That is not an issue, re evaluate. The point is, is tbe extensibility there?", then "Bring back comparable then"
- **Result:**
  - Answers: `Comparable` lives in `dart:core`, imported by every Dart file, so it adds no dependency. A basic Hexa Fill adds only new files plus one line in `main`; the one existing file it may touch is `StarBrackets`, which would move to `shared/` if Fill reuses Fit's star limits, since one variant cannot import another.
  - `ICoord` implements `Comparable` again, `HexCoord` and the test's square coordinate compare again, and the board and the line iterator sort their cells, as before entry 113. A Merge seed spawns on the same cells as before entry 113.
  - `ICoord`'s doc keeps entry 113's narrower promise about other grids and says why `Comparable` is not a dependency.
- **Verification:** The restored code matches the version before entry 113 except `ICoord`'s doc; `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/domain` (473 tests pass) and `tools/play_cli` (15 tests pass); the import checker reports no violations.
- **Team changes:** The member first asked to remove `Comparable` as an outside library, then asked to bring it back once it was clear it comes from `dart:core`.
- **Lessons or limitations:** Claude Code removed `Comparable` without first saying it was part of `dart:core`; saying so before acting would have saved a change and its reversal.

### 116. Why Lines still has an IUndoable, documented as a trade-off (2026-11-13, César Sánchez)

- **Task:** Explain which interfaces are segregated per game, how §3.2's "Lines doesn't implement `IUndoable`" maps onto one generic engine, and document the result.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v3`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the `hexa-design-docs` skill.
- **Prompt:** "How can I segregate undoable to the variants", "I want a case like the one depicted in the project, \"Lines does not implement IUndoable\"", then "Is the idea that each variant may implement IUndoable wrong? Is that concept impossible in the current design?" and "Might be a trade off, document it for now"
- **Result:**
  - A survey of the interfaces: the splits are by role (read or control, outer or inner face), each with a client; the game-specific ones (`IMergeable`, `IRotatable`, `IUndoable`) have no client typed by them.
  - Two designs for a literal "Lines does not implement `IUndoable`": an `IUndoable` face handed out only for undoable games, which hides undo but leaves it in Lines' engine, and a second engine holding the history, which removes it at the cost of four engine interfaces and a second use of inheritance. The member declined both.
  - The README's ISP section now says the history, not a game's classes, implements `IUndoable`, and records the trade-off against §3.2's example and the rejected design. `IUndoable`'s doc comment no longer says only variants with undo have a history. SOL-01's status mentions it.
- **Verification:** Documentation only: `dart analyze --fatal-infos` in `packages/domain` for the doc comment; the README section was reread against `lines_factory.dart`, `no_history.dart` and `i_command_history.dart`.
- **Team changes:** The member chose to document the trade-off rather than change the engine ("Might be a trade off, document it for now").
- **Lessons or limitations:** Claude Code's first design only hid undo behind a narrower type; the member saw that it would still refuse rather than be absent, which led to the honest comparison.

### 117. A session that holds undo, evaluated and parked for the teacher (2026-11-13, César Sánchez)

- **Task:** Evaluate an `IGameSession` that wraps the engine, holds the match state and implements `IUndoable` only for the games that undo, so Lines has no history and `NoHistory` goes away; then work out how the session's type reaches the use cases.
- **Branch / PR:** None (no file changed; the proposal waits for the teacher's opinion and its own branch).
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Implementing a GameSession class (IGameSession really) which wraps the engine. This session now also holds the IMatchState. […] Only a question remains, is it okay for the states of non-undoable games to have undo() in them even though they will never be able to call them? Is that a trade-off of state pattern? Does it break SOLID (SRP, OCP, DIP, ISP)?", then "Instead let's focus on the issue of the states in resolvingState always calling the history, what alternatives are there […]", "Alternatives to TSession?", "Is it defendable?" and "For now, stash it […] I'll consult the teacher for this as it seems like a design decision."
- **Result:**
  - The proposal: a plain session (Lines) and an undoable session (Fit, Merge) that holds the history and implements a request-level `IUndoable` (`undo()` and `redo()` return `ActionResult`). The engine keeps the game state, the mementos, the commit, the events, the clock and the move count, and knows nothing about undo. A state machine shared by composition keeps the two sessions from duplicating their requests.
  - `ResolvingState` stops recording: it asks its context to play the turn, and only the undoable session wraps the turn in a `MoveCommand` and records it, before any event is announced. The states' `undo` and `redo` take an undoable context, so a plain session cannot send them.
  - Rejected alternatives for the recording: an overridable hook in `ResolvingState` (its empty default is a Null Object), a wrapper around the plain session (the inner session passes itself to the states, so the wrapper's recording is skipped) and recording through events (it exposes commands to the outer layers).
  - The factory carries the session's type with a fifth type parameter, bound to `IGameSession<TCell, TMove, TState>`, as it already carries `TState`; double dispatch through a receiver interface is the main alternative.
  - Verdict: defendable and closer to §3.2's example than the Null Object, at the cost of five interface changes, more classes, and combined interfaces if a second capability appears. Every name is a placeholder.
- **Verification:** Design only; nothing on disk changed. The claims were checked against `game_engine.dart`, `i_match_context.dart`, `playing_state.dart`, `resolving_state.dart`, `move_command.dart`, `command_history.dart`, `i_game_variant_factory.dart`, `lines_factory.dart`, `fit_factory.dart` and the CLI's `start_match.dart`.
- **Team changes:** The member pushed for a type instead of a documented Null Object ("I believe this is the best, actual design choice that isn't just relying on a null object […]"), asked that `IGameSession` be an interface and that the factories build the sessions, and parked the proposal until the teacher is consulted, for its own branch and pull request.
- **Lessons or limitations:** Claude Code first described the sessions only in prose and bound the factory's session type to a concrete class; the member's questions brought out the full class and the interface binding. Adopting the proposal reverses entry 116's documented trade-off, so the README would have to say why.

### 118. Undo as a session capability: options, report and decisions (2026-11-23, César Sánchez)

- **Task:** Turn the parked "a session holds undo" idea into a plan the teacher can review, compare the alternatives, list every SOLID trade-off the design accepts, and decide what to implement.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v4`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram, a private claude.ai page for the report, and the `hexa-design-docs` skill.
- **Prompt:** "Alright. Now begin a small draft or report on how it will be done. [...] Is this a justifiable approach?", then "Are there any other choices that also break a SOLID principle or document it as a trade-off", "Trade-offs shoud be on the readme. you decide where it makes most sense.", "Make the final draft" and "i agree. After that, begin implementations and after each important one make a draft and evaluate if a new branch is needed."
- **Result:**
  - A design report for the teacher, in four versions from a first draft to a final draft: two sessions, the factory's `TSession` parameter, outcome objects, the start code assembling the factory's parts, a check against the Abstract Factory pattern and SOLID, the alternatives, and questions for the teacher.
  - Four places where "this game can undo" could live were compared: today's Null Object history, a type parameter on the factory, run-time dispatch, and an undo add-on wired in `main`. The type parameter was chosen.
  - The README's SOLID section gained a "Trade-offs accepted" table with nine rows and links. The `GameResult` row explains the cost a generic result would put on listeners; the move count and time row cites the Strategy pattern's consequence (some strategies don't use all the information passed to them). The grid section and `docs/EXTENSIBILITY.md` record that `HexCoord.from` only counts components, so a second two-number grid must compare a grid identity.
  - Decisions: two independent sessions, each owning its phase; undo and redo handlers receive the history; each factory binds its own session class; `createSession` receives the starting phase; outcomes become objects; the start code assembles the factory's parts; the factory keeps passing the move count and time (the per-match factory was dropped); resuming a saved match is compatible with the design but not planned.
- **Verification:** Design and documentation only. The claims were checked against `i_game_variant_factory.dart`, `fit_scoring.dart`, `timed_scoring.dart`, `hex_coord.dart`, `i_coord.dart`, `game_engine.dart`, the README's recorded decisions and the teammate's branch `origin/feat/application-use-cases`.
- **Team changes:** The member rejected the combined `IUndoableGameSession`, the `IUndoableMatchContext`, the `MatchStateMachine`, a private context and a wrapper session; dropped the per-match factory; and asked that every mistake be recorded with how it was resolved ("remember to state the mistakes and how they were made", then "I meant resolved not made").
- **Lessons or limitations:** Claude Code proposed several new types and pattern labels before checking the README's recorded decisions and the code's own contracts; each was caught by the member's questions. The ten cases are in the table of incorrect or suboptimal results.

### 119. Outcome objects instead of a closed enum (2026-11-23, César Sánchez)

- **Task:** Replace the `Outcome` enum with outcome objects, so `ResolvingState` no longer switches over outcomes (task T1 of the undo-sessions refactor).
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v4`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "add 2 to the plan" and "begin implementations"; asked how `conclude` should learn whether the match was won, the member chose "Outcome tells conclude (Recommended)".
- **Result:**
  - `IOutcome` with `StillPlaying`, `Won` and `Lost` in `lib/engine`. `IGameRules.evaluate` returns one, and its `leave(ctx, events)` moves the match to its next phase, so `ResolvingState` has no switch.
  - `conclude(state, elapsed, {required bool won})` receives its flag from the outcome, so `TurnTemplate` and `FitRules` no longer evaluate the state a second time. The three games' rules return const outcomes.
  - Two new engine tests check the flag `conclude` receives on a win and on a loss; the other tests assert outcomes with `isA`.
  - The README's State section, its trade-offs row and `docs/EXTENSIBILITY.md` describe the open outcomes. The diagrams are updated once at the end of the refactor.
- **Verification:** RED first: the two new tests failed to compile before `IOutcome` existed. Then `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/domain`: 475 tests pass. In `tools/play_cli`: analyzer clean, 15 tests pass.
- **Team changes:** The member chose that the outcome tells `conclude` whether the match was won, over comparing const values or postponing the task.
- **Lessons or limitations:** The plan had not counted that `conclude` also compared outcomes; it was found while implementing, and Claude Code asked before changing `IGameRules` further.

### 120. The temporary command-line tool removed (2026-11-23, César Sánchez)

- **Task:** Remove the temporary terminal tool `tools/play_cli` and everything that existed only for it.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v4`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Remove the CLI and all it entails please, do not commit updates on it" and "It should be removed now"
- **Result:**
  - Deleted `tools/play_cli` (its screens, renderer, sample Fit levels, match assembly, clock and error-sink stand-ins, and tests) and `docs/TEMPORARY.md`, which only listed the tool's temporary code.
  - The README, `docs/EXTENSIBILITY.md`, the layers diagram's source and the import checker's comment no longer mention the tool; the composition root is `main`, which doesn't exist yet, and until then only the tests assemble matches.
  - The writer working on the sessions was told to stop editing the tool before it was deleted, so no update to it was committed.
- **Verification:** A search for the tool's path, `TEMPORARY.md` and `TEMPORARY(cli)` outside `AI_USAGE.md` finds nothing; `packages/domain` doesn't depend on the tool. The layers diagram's image is re-rendered with the other diagrams at the end of the refactor.
- **Team changes:** None.
- **Lessons or limitations:** The AI log's earlier entries still describe the tool; they are history and stay as written.

### 121. Sessions own the match, the engine owns the board (2026-11-23, César Sánchez)

- **Task:** Task T2 of the undo-sessions refactor: move the match phases, the clock, the move counter and the listeners out of the engine into two sessions, give only the undoable one a history, and let each game's factory return its own session.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v4`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram; two bounded writer subagents (one for the code and tests, one for the documentation), each with its edit surfaces, reviewed by the parent session, which owned git.
- **Prompt:** "Make a case on why the engine should own the board and why the state owns the history. Because if this is wrong the whole idea of having a session is too", then "Okay, i get it. Make sure to please document this completely and very up the README.md since this is kind of core. and keep going through the refactor"
- **Result:**
  - `GameEngine` and `IGameEngine` own the board only: the state, its rules, `capture`, `restore` and `commit`. `GameSession` (Lines) and `UndoableGameSession` (Fit, Merge) each implement `IGameSession` and `IMatchContext`, own the phase, the listeners with the re-entry guard and the listener error sink, the clock and the move counter, and repeat that code on purpose. Only `UndoableGameSession` implements `IUndoable` and holds an `ICommandHistory`, recording each accepted move before its events are announced. `NoHistory` is deleted, so Lines has no undo at all (§3.2).
  - `IUndoable` became a request (`ActionResult undo()` and `redo()`); `ICommandHistory` declares its own members. The match states' `undo` and `redo` receive the history. `ResolvingState` calls `ctx.playTurn` and never touches a history on a play. `MoveCommand`'s receiver is the engine.
  - `IGameVariantFactory` gained `TSession` and `createSession(engine, initial, …)` in place of `createHistory()`; each factory binds its own session class.
  - The README's Architecture section opens with "Who owns what in a match": the three facts that justify the split, the owner of every responsibility, why the undoable session (not the game state, the engine or the application layer) owns the history, how a move and an undo travel, and the costs accepted. The other sections, `docs/EXTENSIBILITY.md`, the specs' "where" column and the requirement statuses follow the new design.
- **Verification:** The code writer reported RED first (the new session tests failed to compile before the classes existed). The parent re-ran `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/domain`: 523 tests pass (the shared match scenarios run once per session class). The parent reviewed the writers' diffs against their edit surfaces.
- **Team changes:** The member asked for the ownership case before approving it, and asked for it to be documented "very up the README".
- **Lessons or limitations:** The code writer staged a file deletion with `git rm` although the parent owned git, and unstaged it at once; the index was clean when the parent checked. It also found that the engine's old doc comment said `MatchStateChanged` came before a transition's events, while the code announced it after them; the sessions' comments say "after".

### 122. The start code assembles the factory's parts (2026-11-23, César Sánchez)

- **Task:** Task T3 of the undo-sessions refactor: the code that starts a match builds the board and the piece source and hands them to `createInitialState`, so every product of the factory has a caller.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v4`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Okay, i approve them being assembled outside since the factory is just meant to create the parts right?" and "Continue"
- **Result:**
  - `IGameVariantFactory.createInitialState(board, pieces, random)`: each factory combines the parts the caller made in its own way (Lines' tray size, Merge's starting tiles, Fit's area check, which now also catches a board built for another level).
  - The test helper `initialStateOf` in `test/support/match_support.dart` assembles the parts as the start code does; `startMatch` and the factory, rules and scoring tests use it.
  - A new Lines factory test passes a board and a source that always deals one piece, and checks the first tray comes from that source.
  - The README's Abstract Factory and Null Object sections, `docs/EXTENSIBILITY.md` and PAT-01's status describe the new assembly; the trade-off row about the two products having no caller is removed.
- **Verification:** RED first: the new test failed to compile ("Too many positional arguments"). Then `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/domain`: 524 tests pass.
- **Team changes:** None.
- **Lessons or limitations:** The test helper's name, `initialStateOf`, is new and still needs the member's approval.

*Note (2026-11-23):* The member approved the name `initialStateOf`.

### 123. The diagrams redrawn for the sessions (2026-11-23, César Sánchez)

- **Task:** Task T4 of the undo-sessions refactor: redraw every diagram the refactor made stale, re-render them, and fix their captions.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v4`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the `hexa-diagrams` skill; one bounded writer subagent with its edit surfaces, reviewed by the parent session, which owned git.
- **Prompt:** "keep going through the refactor"
- **Result:**
  - Eleven Mermaid sources redrawn from the code and re-rendered: the engine diagram became "Engine and sessions" (the engine owns the board; both sessions implement `IGameSession` and `IMatchContext`; only `UndoableGameSession` has `IUndoable` and the history); moves (no `NoHistory`; `MoveCommand`'s receiver is the engine); states and rules (`IOutcome` with `StillPlaying`, `Won` and `Lost`; undo and redo take the history); variants and the three games (the factory's `TSession`, `createSession` and `createInitialState(board, pieces, random)`); the full class diagram; the extensibility diagram (outcomes are no longer a closed set; the composition root is `main`, planned); the layers diagram (use cases depend on `IGameSession` and `IUndoable`).
  - The README's diagram captions and alt texts and the extensibility caption in `docs/EXTENSIBILITY.md` follow; DIA-01 and DIA-04 in `docs/requirements.md` are corrected (DIA-04 said fourteen diagrams; there are twelve).
- **Verification:** The render script ran for the eleven diagrams with no error, and the PNGs are full size; a search of the sources for `NoHistory`, `createHistory`, `play_cli` and `Outcome.` finds nothing; the image and source links resolve. The parent looked at the rendered engine diagram against the code.
- **Team changes:** None.
- **Lessons or limitations:** The engine diagram holds about 21 classes, above the skill's guide of 12 to 15; splitting it would need a new file name, which the team hasn't chosen.

### 124. Diagram notes replaced by stereotypes, and a blank class diagram fixed (2026-11-23, César Sánchez)

- **Task:** Remove the explanatory notes from the class diagrams, keeping the pattern roles that DIA-01 requires; then fix the full class diagram's image, which rendered mostly blank.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v4`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the `hexa-diagrams` skill; one bounded writer subagent for the notes, reviewed by the parent session, which owned git.
- **Prompt:** "Delete all the comments from the diagram they clutter too much", then "What stereotypes do you mean"
- **Result:**
  - All 81 notes and their dotted links are gone from the ten class diagrams. Each class keeps only its pattern role as a stereotype in its box, joined with any `interface`, `abstract` or `factory` mark, for example `«interface · Strategy»` or `«State context · Observer subject · Command invoker»`, because Mermaid shows one annotation per class. Explanations stay in the README and the doc comments.
  - The `hexa-diagrams` skill now asks for stereotypes and no notes; DIA-01's status and one README caption say so.
  - The full class diagram's PNG, drawn at twice its natural width (about 28,000 px), came out mostly blank: the headless Chrome behind the Mermaid CLI draws nothing past about 16,000 px. `tools/render-diagrams` now draws a diagram that wide at scale 1, so `class-diagram.png` is complete at 13,985 × 8,427 px. DIA-04's status and the skill describe the cap.
- **Verification:** No `note` line is left in any source; the ten diagrams re-rendered with exit status 0. The parent compared downscaled copies of the scale-2 and scale-1 renders of the class diagram (the first mostly blank, the second complete), re-rendered it with the changed script and checked its size.
- **Team changes:** The member asked what the stereotypes would be before they were kept.
- **Lessons or limitations:** The class diagram committed in 023c064 was already mostly blank; the diagram writer had reported every PNG as "full size" and the parent had viewed only the engine diagram, so nobody looked at the largest image until the notes writer compared renders.

### 125. A listener's error announced as an event; the error sink removed (2026-11-23, César Sánchez)

- **Task:** Remove the `IListenerErrorSink` port and let the session report a failing listener through the events it already announces.
- **Branch / PR:** `refactor/domain-engine-cesar-sanchez-v4`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the `hexa-diagrams` skill.
- **Prompt:** "Is removing IListenerErrorSink possible and can the session just handle it itself or smtn", "Explain the \"announce it\"", then "Then make it be announced and remove the sink please, update only the required diagrams after, including the ones in the artifact."
- **Result:**
  - New domain event `ListenerFailed(error, trace, event)`. Both sessions catch a listener's error, keep announcing to the other listeners, finish the request, and then announce one `ListenerFailed` per error; an error thrown while hearing a `ListenerFailed` is dropped, so no chain starts. A logger in the outer layers can subscribe to it.
  - `IListenerErrorSink` is deleted, with the parameter every `createSession` only passed along and the code for a sink that throws.
  - The test fake `FakeListenerFailures` listens for `ListenerFailed`; its `expectingNone()` form fails a test that hears any, as the old sink fake did, so an error inside a test listener is never lost. Four delivery tests per session kind became `ListenerFailed` tests.
  - The README's Observer, Abstract Factory and DIP sections and `docs/EXTENSIBILITY.md` follow; the engine, variants, Lines, Fit, Merge and full class diagrams lose the sink (the full class diagram gains `ListenerFailed`) and were re-rendered, and the member's diagrams page got the new images.
- **Verification:** RED first: the session tests failed to compile before `ListenerFailed` existed. Then `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/domain`: 524 tests pass. The six diagrams re-rendered; the parent looked at the engine diagram.
- **Team changes:** The member chose to announce the error rather than drop it, and not to split the engine diagram. He approved the names `ListenerFailed` and `FakeListenerFailures` afterwards (entry 127).
- **Lessons or limitations:** The member took the name `ListenerFailed` and the test fake `FakeListenerFailures` without objecting; both names were proposed by Claude Code.

### 126. The application layer's first use cases (2026-11-23, César Sánchez)

- **Task:** Start the application layer on a new branch: the generic use-case interface, a use case to start a game, one to play a move and one to undo it, and tests that complete a game of each variant through them.
- **Branch / PR:** `feat/application-use-cases-cesar-sanchez` (from `refactor/domain-engine-cesar-sanchez-v4` at 397999c)
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Now make a new branch that is going to be the application layer's first iteration. Implement the StartGameUseCase, implement the generic UseCase<I,O> (use better names for the generics) or similar and each use case implements it, I want at lest StartGame, the one to make a move and undo it, and enough of them for a test to create a game and complete it, one for each variant."
- **Result:**
  - `packages/application` with its `pubspec.yaml` (it depends on `domain` alone; `test` and `lints` for development, at the domain's versions).
  - `IUseCase<TInput, TOutput>`, the names AGENTS.md rule 3 already gives, with `Future<TOutput> execute(TInput input)`.
  - `StartGameUseCase<TCell, TMove, TPiece, TState, TSession>`: assembles a match from the variant's factory (a new counter and timer, scoring, rules, the board and pieces combined into the start state with `SeededRandom(seed)`, the engine, the factory's session) and starts it; input `StartGameRequest(seed)`, output the factory's `TSession`.
  - `ApplyMoveUseCase` (input `ApplyMoveRequest(session, move)`, output `ActionResult`) and `UndoMoveUseCase` (input `IUndoable`, output `ActionResult`), so a Lines match cannot be handed to the undo use case.
  - Ten tests: starting Lines without undo and Fit with undo, the same seed dealing the same game, a legal and an illegal move, an undo and a refused undo, and one whole game per variant: Fit won by its solution, Lines played until nothing fits, Merge slid until no slide changes the board.
  - The README's layer table, package dependencies, Abstract Factory, DIP and setup sections, and ARC-03's status, describe the started layer.
- **Verification:** RED first: every test failed to load before the use cases existed. Then `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/application`: 10 tests pass. The `hexa-clean-architecture-check` import checker finds no violation in either package.
- **Team changes:** The member approved the branch name, the names, the package's dependencies, and an asynchronous `execute`.
- **Lessons or limitations:** `StartGameUseCase` creates the domain's `MoveCounter`, `MatchTimer`, `SeededRandom`, `GameEngine` and `MenuState` itself, as the README already describes; the seed comes from the caller, and the app will draw it through a port. Fit's level is fixed by the factory, so one start use case serves one level until a level port exists.

### 127. Redo, pause and resume, and the integration handoff (2026-11-23, César Sánchez)

- **Task:** Add use cases to redo a move and to pause and resume a match; map the team's NestJS backend; answer how a level could be chosen and what else the application layer needs; and write a temporary file that lays out the integration work for the teammate who built the backend.
- **Branch / PR:** `feat/application-use-cases-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram; one read-only exploration subagent mapped the backend.
- **Prompt:** "Ways to choose a level, the backend is at an advanced stage, its almost the same repo, difference is just called back, you can check. What other use cases and things should i worry about in this layer. Implement redo, pause and resume too. [...] it woul be nice to lay out some of the work ahead for him, should make a temporary file where the know-how is detailed"
- **Result:**
  - `IPausable` in the domain's `capabilities/` (`pause()`, `resume()`): `IGameSession` now implements it instead of declaring the two requests itself, so neither session's code changed.
  - `RedoMoveUseCase` (input `IUndoable`), `PauseGameUseCase` and `ResumeGameUseCase` (input `IPausable`), each implementing `IUseCase<TInput, ActionResult>`, with no type parameters.
  - Eight tests: a redo that puts the piece back without counting it (FIT-10) and a refused redo; a Lines match that pauses without having undo, moves refused while paused, a refused second pause; a resume that leaves the paused time out of the playing time (FIT-11), moves accepted again, a refused resume while playing.
  - The engine and full class diagrams draw `IPausable`; the README's layer table, `IGameSession` row, ISP and DIP paragraphs and ARC-03's status name the new use cases.
  - The backend, mapped on its unmerged `feat/infrastructure` branch: endpoints, auth, the progress sync and its marks per game, and level listing; level content for Fit and Sort is still a free JSON object (Q-4).
  - `HANDOFF.md` at the root, temporary: what exists, how to drive a match, the backend contract seen from the client, and the ports, adapters and open questions ahead.
- **Verification:** RED first: the three new test files failed to load before the use cases existed. Then `dart format`, `dart analyze --fatal-infos` and `dart test` in both packages: 18 application tests and 524 domain tests pass. The import checker finds no violation. The re-rendered engine diagram was looked at.
- **Team changes:** The member approved the three use-case names, `IPausable` and the handoff's name and place, and corrected the wording "extends" to "implements": in Dart an `abstract interface class` takes on another interface with `implements`. He also approved `ListenerFailed` and `FakeListenerFailures` (entry 125).
- **Lessons or limitations:** Choosing a level, saving progress and syncing are designed in the handoff but not built; the unlock rule for levels is not in any spec, so it is listed as a question for the team, not as a rule.

### 128. The level unlock rule, aspects and ports without the backend (2026-11-23, César Sánchez)

- **Task:** Answer whether a Fit match still gets a `NoRandom`, which aspects to add, whether logging is a use case and whether a "logged in" check is an aspect, whether the level catalog can feed a grid of locked and unlocked levels, whether SaveProgress and SyncLeaderboard belong in the handoff, and which ports can be built without the backend; record the unlock rule the member set.
- **Branch / PR:** `feat/application-use-cases-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Does a fitgame still get a NoRandom? What AOP should be added, is the logging a use case? is the fact to check if a user is logged in an AOP decorator too? Levels should be unlocked based on which the players has completed, say i complete lvl 1 which is always free, then lvl 2 is unlocked. I also approve the catalog for fit [...] which ports can be made without the backend yet?"
- **Result:**
  - FIT-16 in `docs/specs/fit.md`, in the member's terms: level 1 is always unlocked, and completing (winning) a level unlocks the next one in the level order.
  - `HANDOFF.md`: the catalog marked as chosen; the level grid (one entry per level with its stars and whether it is locked, FIT-16 as a domain rule); the start-a-level use case giving `NoRandom`; logging and a "logged in" check as aspects; which ports need the backend; SaveProgress as local-only and the sync as the integration point.
  - The README's AOP section no longer says the application layer has no code; APP-02's and AOP-01's statuses updated.
- **Verification:** Documentation only; the claims were checked against the code (`StartGameUseCase` passes `SeededRandom`, `FitFactory`'s comment says `NoRandom`).
- **Team changes:** The member set the unlock rule and chose the level catalog design.
- **Lessons or limitations:** The answer found a stale claim in the README's AOP section ("no code yet") that the previous two commits had made false; it was fixed here. The assignment's list of aspects (§3.5) is not in the repository, so the aspects proposed are logging, the assignment's own example, and the login check the member asked about.

### 129. Tier 1 of the application layer, and the factory making the generator from a seed (2026-11-24, César Sánchez)

- **Task:** Build Tier 1 of the build list (domain and application work with no backend), starting with the change the member proposed: the factory receives the seed and makes the match's generator itself.
- **Branch / PR:** `feat/application-use-cases-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Begin implementation of the Tier 1. The seed change too. Make a draft of the changes in the end"
- **Result:**
  - Seed change: `IGameVariantFactory.createInitialState(board, pieces, int seed)` replaces the generator parameter. `LinesFactory` and `MergeFactory` seed a `SeededRandom`; `FitFactory` ignores the seed and gives its match a `NoRandom`, so `NoRandom` is used by production code for the first time and Fit's doc comment is true. `StartGameUseCase` passes the request's seed; the test helpers take a seed. One Fit rule test now builds its state with a real generator, since a factory-made Fit state no longer has one to watch.
  - FIT-16 as `LevelUnlockRule` in the domain's `shared/`: the levels in order and the completed ones in, the unlocked ones out; four tests (none completed, one, two of four, no levels).
  - The logging aspect: the `ILogger` port in `lib/ports/` and `LoggedUseCase<TInput, TOutput>` in `lib/aspects/`, a decorator over `IUseCase` that logs start, end and failure (and rethrows); three tests, one over a real Fit move through `ApplyMoveUseCase`. The README's AOP section now describes it with its code, and AOP-01 is Partial.
  - Progress: the `IProgressRepository` port (`load`, `save` per `GameId`; an empty progress, never a missing one), `SaveProgressUseCase` (built per game with its `gameId` and progress model; `GameResult` in, the new `Progress` out) and `LoadProgressUseCase` (`GameId` in); an in-memory `FakeProgressRepository`; six tests, one saving the stars of a Fit level won through the use cases.
  - Levels: the `ILevelCatalog<TLevel>` port (the level ids in order, and one level by id), `LevelEntry` (id, number, stars, unlocked) and `ListLevelsUseCase` (`GameId` in, one entry per level out), which treats a level with stars as completed and asks `LevelUnlockRule` for the locks; an in-memory `FakeLevelCatalog`; three tests.
  - Starting a level: `ILevelFactorySource` in the domain's `shared/` (`forLevel(level)` gives a new factory for that level), `FitLevelFactorySource` in `variants/fit/`, and `StartLevelUseCase` (`LevelId` in, the level's session out), which loads the level, asks the source for its factory and runs `StartGameUseCase` with a fixed seed. Four tests: a new factory per level (FIT-01), the chosen level started on its own figure, its win reported under its id (FIT-14), an unknown id refused. The README's Abstract Factory section records why, and the three alternatives rejected.
  - `HANDOFF.md` updated: what exists after Tier 1, the ports that exist, no seed port (the seed stays a request argument), and the open level-to-factory choice.
  - The README (random section, Abstract Factory, the Null Object row and section), `docs/EXTENSIBILITY.md` (steps 12 and 16, which still called the start use case planned), the "Code" column of LIN-11 and MRG-11, and six diagrams describe the seed.
- **Verification:** RED first: three new tests (Lines and Merge seed their generator with the seed, LIN-11 and MRG-11; Fit gets `NoRandom` whatever the seed, FIT-03) failed to compile against the old signature. Then `dart format`, `dart analyze --fatal-infos` and `dart test`: 527 domain tests and 18 application tests pass. The import checker finds no violation (two existing guideline notes: `capabilities/` importing `ActionResult` from `engine/`).
- **Team changes:** The member proposed passing the seed to the factory, approved every Tier 1 name, chose to reuse `StartGameUseCase` for starting a level, and kept the work on this branch. He stopped the start-a-level work until it was agreed, weighed three alternatives (the factory received as a parameter, its level changed at runtime, a level parameter on every factory method) and chose the level factory source.
- **Progress and Fit's time (follow-up):** the member chose no level titles (a tile shows its number) and the tie rule "more stars, or the same stars in less time" for FIT-14. Asked whether one `Progress` for every game breaks SOLID, he got the honest answer (SRP, ISP and OCP strain from fields only some games use) and a design that removes it: `Progress` keeps the best `GameResult` of each stage (`LevelId.none` for Lines and Merge), and `IProgressModel` narrows from `record(saved, result)` to `beats(candidate, best)`, the per-game ranking. LIN-12 and MRG-12 were added for the high score, which had no rule ID, and every progress test now cites a rule. A first proposal of a new `BestResult` type was dropped when the member pointed out it repeated `GameResult`.
- **Lessons or limitations:** Explaining why a level needs something that builds its factory later took several rounds: the first explanations named the options before showing the timeline (main runs before the player picks a level, and only main may name `FitFactory`), which is the actual reason.

### 130. The adapters package: a clock and the progress stores (2026-11-24, César Sánchez)

- **Task:** Decide how the adapters layer may use Flutter and where progress is stored, then build the first adapters (build items 10 to 12), as the start of Blocks 1 and 2 fused into one branch.
- **Branch / PR:** `feat/playable-lines-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "I think I'm this one we can fuse block 1 and 2. But first, which option should we choose to comply with Clean architecture. Or at this point I'm adapters can we choose any without issues"; then "Pure dart yes, but what is the store or file storage you talk about", "This store has nothing to do with saving this data in the backend or does it? Is there a way to sync these files regularly and to restore then from the backend?", "This can be changed later to not be JSON based right?" and "Yeah go with JSON".
- **Result:**
  - The answer: the adapters must be pure Dart. Flutter is the outermost layer, so an adapter importing it would point outward (ARC-01) and tie the adapters to the framework (ARC-05); the import checker only looks for Flutter in the domain and the application, so it would not catch it.
  - Storage options compared (a JSON file per game, `shared_preferences` behind a small interface, a database), with a walk-through of a player saving and reopening the app, how the local store meets the backend's sync (Tier 3, item 23: the store is local only, and a sync merges the bests both ways), and how the format could change later (one new class and one line in `main`, plus a one-time migration once players have saved data).
  - `packages/adapters`, depending on `application` and `domain` only: `StopwatchClock` (the domain's `IClock` over `Stopwatch`), `ProgressJsonMapper` (`Progress` to JSON and back, every `GameResult` field kept), `InMemoryProgressRepository` and `JsonFileProgressRepository` (one `<gameId>_progress.json` per game in a folder `main` passes in; nothing saved gives an empty progress; an unreadable file throws `FormatException` instead of resetting the player's progress; each save writes a temporary file and then renames it over the old one).
  - The README's layer table, dependency rule, ports and adapters, Getting Started and Design Patterns (an Adapter row and section with a snippet) describe them; PAT-07 and ARC-04 are Partial, and APP-09, TST-05 and PAT-15 note the new classes.
- **Verification:** RED first: the four new test files failed to load before their classes existed. Then `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/adapters`: 15 tests pass, among them a progress read back by a new store from the same folder (a restart) and a save over an existing file on Windows. The import checker finds no violation in 144 files of 3 packages (two existing guideline notes).
- **Team changes:** The member chose pure Dart adapters, the JSON file, and the names `JsonFileProgressRepository`, `StopwatchClock`, `InMemoryProgressRepository`, `ProgressJsonMapper` and the branch name. The member accepted folders by role on the condition that the Flutter app gets its own folder outside `packages/adapters`, since "presenters" in the adapters had been confusing, and skipped the review of the Tier 1 commits.
- **Integration tests (follow-up):** after the member chose the file name, `packages/adapters/test/integration/save_and_restore_progress_test.dart` plays a whole Lines game and a whole Merge game through the use cases, saves each result with `SaveProgressUseCase` into `InMemoryProgressRepository` and loads the high score back with `LoadProgressUseCase` (LIN-12, MRG-12; TST-05 notes it). They test parts that already work together, so there was no RED step; instead, the saved scores were printed once (141 and 9780) to confirm the tests don't pass on an empty progress. 17 adapters tests pass. The member also chose Block 2's design: one generic match presenter plus a view-model mapper per game, the Flutter app in a top-level `app/` folder as package `hexablock`, and `path_provider` in the app only ("Does this live in the framework layer? If yes, then add it").
- **Lessons or limitations:** "Store" and "presenter" were used before being explained; the member asked what each one was. Showing a player's day with the app before naming the classes made the choice clear.

### 131. A match presenter that draws any game on any grid shape (2026-11-24, César Sánchez)

- **Task:** Design Block 2's presentation so each game's board shape can be swapped without touching its rules, and build the presenter side in `packages/adapters` (build item 14).
- **Branch / PR:** `feat/playable-lines-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Can this presenters make different boards? Like square or triangle ones?"; "I just want an extensible way to show different shapes, if it is just extending from an interface then it is good. Also, drag and drop."; "No mixed tiling, […] each games shape should be easily swapped without issues. Without changing the rules, given a different geometry it should still work and only change in presentation later because the cords and axes implement their logic"; "I approve block 2's names only if what we talked about is possible there, different shaped boards can be on each game without issues".
- **Result:**
  - Design: `IBoardLayout` gives each cell's corner points, so it is the only presentation class that knows a grid's shape (`HexBoardLayout` now, one class per new grid later); `IViewModelMapper` is each game's view model; `MatchPresenter` runs any game through the use cases (start, play, pause, resume, and `SaveProgressUseCase` when the session announces the end) and calls `IMatchView.show`. `CellView` (a cell's coordinate and polygon, with a point-in-polygon test for drops) and `PieceView<TFill>` are shared by every game. `LinesViewModelMapper` and `LinesViewModel` are Lines' part.
  - Analysis given on triangle grids: hexagons and squares fit the domain today; triangles need `IAxis`/`IDirection` to give "the next cell from this cell" and a footprint shift that a turned-over drop cannot make (`ICoord.shiftedBy`, working name), with no rule changed. The member set the triangle rule: "Pieces cannot land an an upside down one, that is part of the shapes challenge, unless rotated, it had to match the board not adapt to it". That engine change is left for its own branch.
  - Citations (AI-02): the pointy-top hexagon formulas (Red Blob Games) in `HexBoardLayout` and the PNPOLY ray-casting test in `CellView.contains`.
- **Verification:** RED first: the four new test files failed to load. Then `dart format`, `dart analyze --fatal-infos` and `dart test` in `packages/adapters`: 34 tests pass, among them the Lines mapper drawing squares with a test-only `FakeSquareLayout` (every cell and piece gets 4 corners), and a whole Lines match played through the presenter whose high score is then loaded back (LIN-12). The import checker finds no violation in 153 files.
- **Team changes:** The member asked for drag and drop in every game that places pieces (not Merge), approved the names on the condition that any game can take another grid shape, and chose the triangle placement rule. A proposed doc change to `ICoord` turned out unnecessary: `HexCoord.from` already exists for code that draws a hexagonal board.
- **Lessons or limitations:** The first presentation proposal named a `HexBoardPainter`, which would have tied the Flutter app to hexagons; the member's question about square and triangle boards exposed it before any code was written.

### 132. The Flutter app and a playable Lines (2026-11-24, César Sánchez)

- **Task:** Create the Flutter app, its composition root and the Lines screen (build items 15 and 16), so Lines can be played with drag and drop.
- **Branch / PR:** `feat/playable-lines-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Also all games that place at drag and drop. Except merge of course."; then, on the platforms, "Is changing between them as easy as a single command? Then I choose Android and Windows for now".
- **Result:**
  - `app/`, package `hexablock`, org `com.grupo13dds`, Android and Windows. The template's `cupertino_icons` and `flutter_lints` were swapped for the project's `lints`; `path_provider` was added (approved, app only).
  - `main.dart`, the composition root: `JsonFileProgressRepository` in the app's support folder, `StopwatchClock`, a seed from `Random.secure()` per match, and every Lines use case wrapped with `LoggedUseCase` over the new `ConsoleLogger` adapter (AOP-01 applied).
  - `HexaBlockApp` opens on `LinesScreen`, the presenter's `IMatchView`: score, pause and resume, game over with a new game, and the tray's pieces dragged onto the board. `DraggablePiece` keeps the first footprint cell under the finger, so the screen finds the cell it lands on with `CellView.contains` and plays `PlacePiece(slot, cell - firstCell)`; the rules decide. `BoardPainter` paints any polygons.
  - `AGENTS.md`'s repository map gained `app/` (only it may import Flutter); the README, `HANDOFF.md` and the requirements were updated to say the app exists.
- **Verification:** RED first for `ConsoleLogger` (its test failed to load). Then `dart test` in `packages/adapters`: 35 tests pass. In `app/`: `flutter analyze` finds no issues, and `flutter test --no-pub` passes 3 widget tests: the board and tray render, a piece dragged from the tray onto the board uses its slot (LIN-02, LIN-04), and pause shows the match paused. `flutter pub get` resolved the packages but could not create the Windows plugin links without Developer Mode, so the Windows build was not tried.
- **Team changes:** The member chose the app id, the platforms and the `ConsoleLogger` adapter. The logger writes with `print` rather than `dart:developer`'s `log`, which was first offered, because `print` shows in `flutter run` and can be tested.
- **Lessons or limitations:** A first draft of the screen introduced an unapproved type alias and `!` assertions; both were removed before the commit. The app has not been run on a device or on Windows yet.
- **Note (2026-11-24):** the commit still had `_boardKey.currentContext!.findRenderObject()! as RenderBox` in `LinesScreen._drop`, and private names chosen without asking (`_MatchEndings`, the test doubles `_FakeView`, `_FakeEndCatcher`, `FakeSquareLayout`, the data file name `<gameId>_progress.json`). Claude reported both; the member approved the names ("the names are approved") and asked for the fix: the board's box is now found with `findAncestorRenderObjectOfType<RenderBox>()` from a keyed child, and a drop before the board is laid out plays nothing. The drag-and-drop widget test still passes.

### 133. An independent check of the app's dependency, a Flutter CI job and the diagrams redrawn (2026-11-24, César Sánchez)

- **Task:** Check the high-risk part of the app commit (a new dependency and generated build files) with an independent verifier, run the app's tests in CI, and update the diagrams the new layers made out of date.
- **Branch / PR:** `feat/playable-lines-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with a `verifier` subagent.
- **Prompt:** "Now, do the independent check for item 5. Add to the CI for the flutter app, and change only the relevant diagrams, then commit"
- **Result:**
  - The verifier, read-only, passed commit `e32c05e` with no blockers. `path_provider` 2.1.6 and its platform packages come from pub.dev (Flutter Authors, BSD-3); the three packages import no Flutter; the Android and Windows ids are `com.grupo13dds` / `hexablock`; no signing keys or machine files are tracked. Advisories: the Flutter template still signs Android release builds with the debug key (to replace before a store release), and the lock file's transitive packages were not traced one by one.
  - CI: a `flutter-app` job on Flutter 3.47.9 (`subosito/flutter-action` pinned to the v2.23.0 commit, like the other actions) runs format, `flutter analyze` and `flutter test` in `app/`.
  - Diagrams: `layers-diagram` redrawn from the code of all four layers; `extensibility-diagram` draws `main` as built and adds the presentation's extension points (`IViewModelMapper` per variant, `IBoardLayout` per grid). The class diagrams cover only the domain, which did not change, so they were left alone. `docs/EXTENSIBILITY.md` steps 15 and 16 now describe the presenter, the screen and `main`, which exist.
- **Verification:** The verifier's own runs: `flutter analyze --no-pub` no issues, `flutter test --no-pub` 3 passed, `dart test` in `packages/adapters` 35 passed. Both PNGs were rendered with `tools/render-diagrams` and opened to confirm every node rendered. `dart format` on the app passes. The new CI job was not run before the commit; it runs on the next push.
- **Team changes:** None.
- **Lessons or limitations:** A YAML check through `npx` was blocked because it would download an unvetted package; the workflow was checked by reading it against the existing jobs instead.

### 134. Commit messages fixed for commitlint, and the first run on a phone (2026-11-24, César Sánchez)

- **Task:** Make the first pull request of the chain pass the commitlint check, set up the Android toolchain, install the game on the member's phone, and collect the feedback from that first run as one checklist.
- **Branch / PR:** the five chained branches (`feat/application-use-cases-cesar-sanchez` to `ci/flutter-app-cesar-sanchez`), then `feat/game-menu-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "pr 1 does not pass commitlint"; "Do the pushes"; "Eh, please do those things so i can get it on py phone"; "Please unify the names and terms, as Blocks, Tiers and Checks are convoluted, work only with the checklist."
- **Result:**
  - Five commit bodies in the first pull request were written as single lines over commitlint's 100-character limit. They were rewrapped at 72 characters with a scripted rebase of the whole chain; every branch's files stayed identical except entry 133's citation of the verified commit, which now names its new id. The five branches were force-pushed with leases.
  - Android Studio and the Android SDK (platform 36, build tools 36.0.0, NDK 28.2) installed outside the repository; the release build was installed on a Pixel 11 Pro and started a Lines match.
  - The member's feedback from playing (board margin, the dragged piece hidden by the finger, animations, menu, pause screen, score style, other screen sizes) and every unfinished requirement merged into one numbered checklist, kept in the member's Engram memory.
  - The three Windows plugin files Flutter generates once Developer Mode is on (`app/windows/flutter/generated_plugin_registrant.*`, `generated_plugins.cmake`) committed on the new branch.
- **Verification:** `npx commitlint --from <base> --to <head>` gave 0 errors on each of the five pull-request ranges; `git diff --stat` between each old and new branch showed only the one `AI_USAGE.md` line. `flutter build apk --release` built a 43.3 MB APK, `flutter install` installed it, and the phone's log showed the app starting a match with no errors.
- **Team changes:** The member asked to drop the tiers and blocks and keep only the checklist.
- **Lessons or limitations:** Wrap commit bodies at 72 characters; CI's commitlint only runs on pull requests, so a long line is caught after the push. On Windows, `sdkmanager.bat` splits package names at the `;`, so packages are passed in a file.

### 135. The level format agreed, the home screen, and the victory and defeat screens (2026-11-24, César Sánchez)

- **Task:** Start the checklist's first section: agree Fit's level file format with the team (Q-4), then build the home screen (APP-01) and the victory and defeat screens (APP-07) with their widget tests (TST-06).
- **Branch / PR:** `feat/game-menu-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram; the format explained for the team in a Claude Docs page.
- **Prompt:** "Begin the implementation of the priority number 1 items of the checklist of pending items of the project. Change branches when necessary if the implementations of the games differs too much from just the menu."; on the format, "Explicit coords, levels are intrinsically tied to their geometry", "seconds", "second option for the number", "option A for bundled", then "Format agreed on, make it explicit in the HANDOFF.md file"; on the menu, "Yeah, then the disabled one".
- **Result:**
  - `HANDOFF.md` section 3 holds Fit's agreed level format: the backend's envelope, with `content` holding the figure and the pieces as explicit axial `[q, r]` cells (each piece numbered by its position) and the star limits in whole seconds; the app bundles the same envelopes the server returns and hides unpublished levels. `docs/requirements.md` marks Q-4 resolved for Fit.
  - `HomeScreen` shows the suite's name, a settings icon (disabled until there are settings, items 3.1 and 3.2) and one `GameEntry` per playable game; Merge and Fit are listed as "Coming soon" until their screens exist. `main` builds the entries, each with its game's screen already wired, so the menu names no game.
  - `VictoryScreen` (score, "New game", "Menu") and `DefeatScreen` (score, "Retry", "Menu"). `LinesScreen` opens the one its match's phase calls for (`victory` or `gameOver`), once, when the phase changes.
- **Verification:** RED first: the three new test files failed to load and the Lines defeat test found no "Retry". Then in `app/`: `flutter analyze --no-pub` no issues, `flutter test --no-pub` 14 tests pass (new: four for the home screen, three each for victory and defeat, and a Lines match played to its end through the presenter that opens the defeat screen, LIN-09).
- **Team changes:** The member chose every name (`HomeScreen`, `GameEntry`, `VictoryScreen`, `DefeatScreen`), the level format's choices, and showing unfinished games disabled. The member also spotted that `FixedBoardBuilder` ties the domain to a text format, just as a JSON builder would; the fix (the builder takes cells, the text drawing moves to a test helper) is planned for the level reader.
- **Lessons or limitations:** The first proposal for the format wrote figures as text rows because the domain already read them; the member's choice of explicit coordinates showed that the text reader itself was a format living in the domain.

### 136. A playable Merge screen with swipes (2026-11-24, César Sánchez)

- **Task:** Make Merge playable in the app (checklist item 1.2), on its own branch because a game's screen goes beyond the menu.
- **Branch / PR:** `feat/merge-screen-cesar-sanchez` (stacked on `feat/game-menu-cesar-sanchez`)
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Change branches when necessary if the implementations of the games differs too much from just the menu."; the names were chosen from Claude's options ("MergeScreen/MergeViewModel/DirectionView").
- **Result:**
  - Adapters: `MergeViewModel` (cells, each tile's number, the directions, score, phase) and `MergeViewModelMapper`, the second concrete `IViewModelMapper`. `DirectionView` pairs each of the grid's `IDirection`s with where one step goes on screen, measured with the board layout between two cell centers (`CellView.center`, new), so the mapper assumes no hexagons. `MergeViewModel.nearestTo(swipe)` picks the direction whose vector makes the smallest angle with the swipe.
  - App: `MergeScreen`, the presenter's `IMatchView` for Merge: a swipe of at least 24 pixels plays `SlideMove(nearestTo(swipe))`; the rules decide. It draws the tiles' numbers on the cells, the score and pause, and opens the victory screen (MRG-08) or the defeat screen (MRG-09) like `LinesScreen`. The tile colors are Flutter's Material shades, not another game's palette.
  - `main` wires Merge with the same generic `MatchPresenter`, use cases and logging aspect as Lines, and the home screen now lists it; only Fit is "Coming soon".
- **Verification:** RED first in the adapters: the new mapper test and the `CellView.center` test failed to load. Then `dart analyze --fatal-infos` no issues and `dart test` 44 pass in `packages/adapters` (new: eight for the Merge mapper, among them MRG-01, MRG-03 and MRG-06, and one for the center). In `app/`: `flutter analyze --no-pub` no issues, `flutter test --no-pub` 18 pass (new: the board with two tiles, a swipe that plays a slide, a too-short swipe that plays nothing, pause). The screen's tests were written before the screen but first run after it, so no RED was observed for them. The app was not run on a device.
- **Team changes:** The member chose the names and the branch.
- **Lessons or limitations:** Merge's one-move undo (MRG-10) is not on screen: the presenter has no undo, and giving it one without a type check waits for the parked session-holds-undo design. `LinesScreen` and `MergeScreen` repeat the same switch that opens the victory or defeat screen; moving it to one shared place needs a name the team has not chosen yet.
- **Note (2026-11-24):** the claim above about undo was wrong. The sessions were already typed (`UndoableGameSession` is `IUndoable`, Lines' `GameSession` is not) and `StartGameUseCase` already returns that type; only `MatchPresenter` threw it away. The member pointed it out ("Is this not the issue we were trying to solve long ago"); entry 137 fixes the presenter.

### 137. Undo and redo on the Merge screen (2026-11-24, César Sánchez)

- **Task:** Put Merge's undo and redo (MRG-10) on screen without a type check, after the member called the missing button "a big issue".
- **Branch / PR:** `feat/merge-screen-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "\"Merge's one-move undo (MRG-10) has no button\" This is a big issue"; then "Why do undoMoveUseCase and RedoMoveUseCase gain something when they are supposed to depend only on the IUndoable interface? does fit's and merge's session not impement IUndoable? How does Fit do it? Is this not the issue we were trying to solve long ago"; then "Undo and redo".
- **Result:**
  - `MatchPresenter` gained a `TSession` type parameter, the session type `StartGameUseCase` returns, and an `apply` method that runs an action on that session, saves the result if the action ended the match, and shows the match again; `play` now goes through it. The use cases did not change.
  - `MergeScreen` takes `undo` and `redo` as required actions on an `UndoableGameSession` and shows their buttons while the match is playing. `main` writes them as `(session) => undoMove.execute(session)` over `LoggedUseCase`-wrapped `UndoMoveUseCase` and `RedoMoveUseCase`. `LinesScreen` has no such parameter.
- **Verification:** RED first: the new presenter tests and screen tests failed to compile. Then `dart analyze --fatal-infos` no issues and `dart test` 47 pass in `packages/adapters` (new: undo takes the slide back, redo plays it again, a refused undo shows nothing new; MRG-10). In `app/`: `flutter analyze --no-pub` no issues, `flutter test --no-pub` 20 pass (new: the undo and redo buttons). A probe file that hands a Lines `GameSession` to `UndoMoveUseCase` was analyzed and refused ("can't be assigned to the parameter type 'IUndoable'"), then deleted.
- **Team changes:** The member rejected the first proposal, which made `UndoMoveUseCase` and `RedoMoveUseCase` generic over the session type; the use cases keep depending on `IUndoable` alone, and the presenter carries the type instead. The member chose both buttons.
- **Lessons or limitations:** Claude first blamed the parked session redesign without checking that the typed sessions already existed; reading the application tests (`apply_and_undo_move_use_case_test.dart`) would have shown it.

### 138. Level figures reach the domain as cells (2026-11-24, César Sánchez)

- **Task:** Take the text format out of the domain before the level reader is built (checklist item 1.4): `FixedBoardBuilder` parsed a text layout, a written format living in the domain.
- **Branch / PR:** `feat/fit-screen-cesar-sanchez` (stacked on `feat/merge-screen-cesar-sanchez`)
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Wait then the FixedBoardBuilder is the same no? it is coupled"; then "Finish the priority 1 then", with the names chosen from Claude's options.
- **Result:**
  - `FixedBoardBuilder(geometry, cells)` builds exactly the cells it is given and refuses a cell given twice; cells to start with are added with `place`. `FitLevel` holds `figure`, a list of cells, instead of `layout`, and `FitFactory.createBoardBuilder` passes it on. `IGridGeometry.cellAt` is documented as the cell a column and a row name, which a level file or a drawing gives.
  - The text drawing lives on as a test helper, `test/support/drawn_figure.dart` (`drawnCells`, `drawnTokens`), so the domain's tests still draw small boards. The application tests write their figures as explicit cells. The factory test for a figure with a token other than `.` and `-` was removed: a figure of cells cannot hold one.
  - README, `docs/EXTENSIBILITY.md` and the board and Fit class diagrams (sources and PNGs) describe the builder's new input.
- **Verification:** `dart analyze --fatal-infos` no issues in domain and application; `dart test`: domain 535, application 34, adapters 47 pass. The builder's new tests were run only after the change, so no RED was observed for them. Both PNGs were rendered with `tools/render-diagrams` and opened.
- **Team changes:** The member spotted the coupling and chose the helper's name.
- **Lessons or limitations:** The same rule (no written format in the domain) had been applied to JSON but not to the text layout, because the text format lived in the domain from the start.

### 139. The level reader and 15 draft Fit levels (2026-11-24, César Sánchez)

- **Task:** Read Fit's levels from a bundled JSON file in the agreed format (checklist item 1.4), and give the app levels to play.
- **Branch / PR:** `feat/fit-screen-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "FitLevelJsonMapper + JsonLevelCatalog (Rec.)"; "15 draft levels"; on the shape, after asking for the flow ("I'm looking at a class explosion"): "Why TLevel, all, and I mean all, generics MUST be specified and given a reason. If it is a strong one, then go with A".
- **Result:**
  - `ILevelJsonMapper<TLevel>` (adapters/mappers) turns one record's `content` into a game's level; `FitLevelJsonMapper` is Fit's: `[q, r]` cells through the grid's `cellAt`, piece ids by position, limits in whole seconds, and it refuses a level whose pieces do not cover the figure or whose limits break FIT-02 or FIT-13.
  - `JsonLevelCatalog<TLevel>` (adapters/repositories) implements `ILevelCatalog` from the file's text: it reads the envelope, plays by `order`, hides unpublished levels and leaves out refused ones. `TLevel` is justified in both doc comments: the port already carries it, `StartLevelUseCase` checks that catalog and factory source agree on it, and Sort's levels (APP-05) are its second type.
  - `app/assets/levels/fit.json`: 15 draft levels, generated by a script that places the pieces without overlap and stores each piece in another rotation, from 5 cells and 2 pieces to 25 cells and 7 pieces, with limits that tighten (FIT-15). Titles say "Draft"; the team is to replace or tune them (item 3.4).
- **Verification:** RED first: the two new test files failed to load. Then `dart analyze --fatal-infos` no issues and `dart test` 63 pass in `packages/adapters` (new: 8 for the mapper, 8 for the catalog, among them one that reads the bundled file and one that solves all 15 levels by search with the domain's `Piece.rotated`, FIT-02 and FIT-06).
- **Team changes:** The member asked for the flow before accepting three types, and set the rule that every generic must come with a reason. A first catalog draft had a nullable return, a cast, `!` assertions and a private helper class nobody had named; they were removed before the commit.
- **Lessons or limitations:** Generated levels are solvable but not designed: their shapes are random within a radius of 4. A broken level is left out silently; nothing tells the designer which one, beyond the bundled-file test.

### 140. The Fit screen and the level grid (2026-11-24, César Sánchez)

- **Task:** Make Fit playable (checklist items 1.5, 1.6 and the level-grid part of 1.9): a grid of levels with stars and locks, a Fit screen with turning, dragging, undo and redo, and "Next level" on its victory screen.
- **Branch / PR:** `feat/fit-screen-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "FitScreen + LevelGridScreen (Recommended)"; on starting a level, after "Another generic?? What is this one for this time??", "Is it not a SRP violation or something?" and "I dont want to break OCP but i dont get why have the generic either"; "openMatchEnd in match_end.dart (Rec.)".
- **Result:**
  - `MatchPresenter.start` takes the match's start as an action `main` writes (`() => startFitLevel.execute(level.levelId)`, `() => startMerge.execute(StartGameRequest(seed: ...))`), so one presenter starts seeded games and levels with no new type parameter and no change for a new kind of start.
  - Adapters: `FitViewModel` and `FitViewModelMapper` (the figure, the pieces placed, each tray piece in every turn the grid allows, the stars); `LevelGridPresenter`, `LevelGridViewModel` and `ILevelGridView`, which list the levels through `ListLevelsUseCase`.
  - App: `LevelGridScreen` (numbers, best stars, locks; read again on the way back), `FitScreen` (turn a piece left or right before placing it, FIT-06, drag it onto the figure, undo, redo, pause), and `openMatchEnd` in `match_end.dart`, now the one place where a match's phase opens the victory or defeat screen for Lines, Merge and Fit. `VictoryScreen` takes its result line and its action, so Fit shows its stars and "Next level" ("Levels" after the last). `main` reads the bundled levels with `JsonLevelCatalog` and lists Fit on the home screen; nothing is "Coming soon" any more.
- **Verification:** RED first: the new adapters and screen tests failed to load. Then `dart analyze --fatal-infos` no issues and `dart test` 71 pass in `packages/adapters`; in `app/`, `flutter analyze --no-pub` no issues and `flutter test --no-pub` 28 pass (new: four for the level grid, FIT-16 included, and four for the Fit screen: figure and tray, a turn, undo, and the win with "Next level" and three stars). A new integration test reads the agreed example level from JSON, starts it by id with `StartLevelUseCase`, wins it in its minimum moves, saves its three stars and loads them back (TST-05, item 1.7); it passed on its first run, since every part it uses existed. The turn test caught a real overflow when a turned piece was taller than the room under the board; the screen now scrolls. `flutter build apk --debug` built the app with the bundled level file. The Fit screen's drop with a turned piece has no widget test; the app has not been run on a phone.
- **Team changes:** The member refused a new generic on `MatchPresenter.start` until its reason was clear, and asked whether two start methods broke SRP; the start action keeps open/closed with no generic. Live moves and time are not shown on the Fit screen: the view-model mapper only receives the state and the phase, and changing `IViewModelMapper` is the member's decision.
- **Lessons or limitations:** Test files briefly held two type aliases and a cast, which the team removed from earlier code; they were written out before the first run.

### 141. Moves and time on the Fit screen through a match snapshot, and the open gaps closed (2026-11-24, César Sánchez)

- **Task:** Show Fit's live moves and time, which needed a wider `IViewModelMapper`; write Fit's game id once; test the drop of a turned piece.
- **Branch / PR:** `feat/fit-screen-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "I dont get the startGame solution, need more snippets. Widen IViewModelMapper, and do the other fixes"; on the shape, "I think A but explain a lot".
- **Result:**
  - `MatchSnapshot<TState>` (adapters/presenters): the state, phase, moves and playing time of a match at one moment. `IViewModelMapper.toViewModel` now takes one snapshot (Introduce Parameter Object), so a new thing to show is a new field and no mapper's signature changes again. `TState` is justified in its doc comment: the mapper's own state type, without a cast. Lines', Merge's and Fit's mappers read what their screens show.
  - `MatchPresenter` builds the snapshot from its session (`moves`, `elapsed`) and gains `refresh()`, which shows the match again with nothing played. `FitScreen` shows "Moves" and "Time" and calls `refresh()` once a second while the level is played, so the time ticks between moves.
  - `FitFactory.id`, a constant `GameId`, is what `gameId` returns and what `main` names Fit with, so the id is written once.
- **Verification:** RED first: the Fit mapper test and the domain id test failed to load; the screen test found no "Moves: 1". Then domain 536, adapters 74 and app 32 tests pass, with analysis clean. New tests that passed on their first run, because the behavior already existed: the presenter's move count and refresh, a turned piece dragged onto the board and won (FIT-06), the same piece refused unturned (FIT-05), and the time ticking to "1:05" with a clock the test moves (FIT-11).
- **Team changes:** The member chose the parameter object over two more parameters, and asked for the `startGame` change to be explained with snippets before going on.
- **Lessons or limitations:** Lines and Merge receive moves and time they do not show; that is the parameter object's price, chosen so the signature stops changing. A draft helper briefly took a nullable parameter as a default, which rule 8 forbids; it was split into two helpers.
- **Note (2026-11-24):** the member asked that the tick redraw only the clock ("The tick rebuilds the whole Fit view model every second yeah make it only do the header"). `refresh()` was replaced by `MatchPresenter.elapsed`, which reads the playing time without mapping or showing the match; `FitScreen` keeps the time in a `ValueNotifier` that only the clock's text listens to. RED first: a new widget test found the board's painter rebuilt after a tick and the presenter test failed to load; then adapters 74 and app 33 pass. The test checks that the board keeps the same painter while the clock moves to 0:07.

### 142. Ten Lines shapes in every turn (2026-11-24, César Sánchez)

- **Task:** Give Lines more varied pieces after the second phone run: every line came out horizontal, because the catalog had six shapes built along one direction and Lines has no rotation.
- **Branch / PR:** `feat/lines-pieces-cesar-sanchez` (stacked on `feat/fit-screen-cesar-sanchez`)
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Also Line's pieces are too simple, most are just a horizontal line or a 3 piece, more variety each with the same probability"; then, on Claude's options, "The first one but remember, the random comes from the seed, for every given game, the pieces should remain constant if the seed is repeated".
- **Result:**
  - Spec first (AGENTS rule 5): LIN-03 now lists ten shapes (one cell; lines of 2 to 5; the triangle and bent line of 3; the rhombus, arch and zigzag of 4), each equally likely, dealt in one of the grid's turns, also equally likely, both drawn from the match's generator (LIN-11). The colors by shape (red 1 cell, orange 2, yellow line of 3, green triangle and bent line, blue the 4-cell pieces, purple line of 5) were Claude's proposal, written into the spec for the team to confirm.
  - `LinesPieceSource.next` draws the shape, then the turn, and turns the piece with the domain's own `Piece.rotated`; the number of turns is the grid's number of directions, so a square grid gets four.
  - README's Lines table updated.
- **Verification:** RED first: three piece-source tests failed (the ten 1-in-10 picks followed by 1-in-6 turns, a line of 2 laid six ways over 600 seeded draws, and the square grid's ten sizes). Then domain 537, application 34, adapters 74 and app 33 pass, analysis clean; the seeded tests that play Lines to its end still pass with the new deals.
- **Team changes:** The member chose the ten shapes with each shape equally likely, and asked that the turn come from the seed as well.
- **Lessons or limitations:** Equal odds per shape make the line of 5 as common as one cell; whether that feels right is for the next phone run.

### 143. Pieces held by their middle above the finger, and a margin around the board (2026-11-24, César Sánchez)

- **Task:** Fix what felt off on the phone: "board size on the screen" and "the pieces are under the finger and held by what i assume to be the 0,0 coord and not \"the middle\" of the shape".
- **Branch / PR:** `fix/drag-and-board-cesar-sanchez` (stacked on `feat/lines-pieces-cesar-sanchez`)
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** the member's feedback above, after the second phone run; "Two, and I'll stack them with the other pending one's" for the branches.
- **Result:**
  - The member's guess was right: `DraggablePiece` held a piece by its first footprint cell, the piece's origin. It now holds it by its middle, 40 pixels below its lowest edge (`dragAnchor`), so the finger never covers it. Where it lands is still read from the piece's first cell (`firstCellCenter`, the old `grabPoint`), so the screens' drop math did not change.
  - Flutter finds the drop target under the finger, which is now below the piece: a drop on the board's lowest row would have missed the board. `feedbackOffset` moves that look to the piece's first cell.
  - `BoardPainter.widthShare` (0.92) leaves an equal margin on each side of every board (Lines, Merge, Fit).
  - Two overflows the new 360-dp-wide test found on Fit: the tray (a small figure's large scale drew pieces wider than the screen), now one equal share per slot with pieces shrunk to fit; and the header, whose counters now shrink before the buttons do.
- **Verification:** RED first: the new `DraggablePiece` tests did not compile and the Lines margin test failed at phone width. Then `flutter analyze --no-pub` no issues and `flutter test --no-pub` 39 pass (new: three for the hold point, a margin test per screen at 360 dp; the Fit drag test now aims with the new helpers and wins). Not yet felt on the phone.
- **Team changes:** The member found the cause by playing; the margin's size (4% each side) and the 40-pixel lift are Claude's values, to tune on the phone.
- **Lessons or limitations:** The first draft of the Fit drag test reached into the board's painter with a type check and a cast; it was rewritten to compute the scale from the board's known width.
- **Note (2026-11-24):** the member asked that turning a piece not move the others ("when a piece rotates sometimes the 3 pieces on the tray move"). Each tray slot drew its piece at the piece's own height, and the row centered the slots, so a taller turned piece moved them all. Each slot now draws its piece in a fixed square (at most 140 pixels, shrunk to fit). RED first: a widget test saw the second piece move 29 pixels when the first turned; then 40 app tests pass.

### 144. Layer audit before Run and Polish (2026-11-24, César Sánchez)

- **Task:** Review the four layers, from the domain to the Flutter app, against SOLID and Clean Architecture before the polish work starts. Say for each finding whether the team had recorded it as a trade-off, and show the pending checklist.
- **Branch / PR:** None (a read-only review; the report is a private artifact page).
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the `hexa-clean-architecture-check` skill.
- **Prompt:** "Give the checklist of pending things and, evaluate the layers from domain to framework for consistency with SOLID design and Clean Architecture, correct usage od the dependency rule and the likes, in an artifact, explain if they were stated as a trade-off if any are found. This is supposed to be an audit before the Run an Polish can begin, and the other elements of the checklist"
- **Result:**
  - The dependency rule holds between the packages, and the engine has no conditional on the variant.
  - One trade-off recorded in the README no longer holds. It accepts that the concrete sessions expose `IMatchContext` because "only `main` holds a concrete session", but the three game screens name `GameSession` or `UndoableGameSession` in their types (F1).
  - Two rule bends were never recorded. The screens build domain moves themselves (F2, rule 9), and `MatchPresenter` finds the match's end by switching on the event's class (AD1, rule 7).
  - `StartLevelUseCase` creates its own `StartGameUseCase`, which the logging aspect never wraps (A1). Five nits.
  - Seven of the ten stashed issues (I1–I7) are already resolved in the code, and nine README sentences still describe the app as unbuilt.
- **Verification:** Run on disk: the import checker (exit 0, two folder advisories), `dart analyze --fatal-infos` in the three packages and `flutter analyze` in the app (no issues), and the tests (domain 537, application 34, adapters 74, app 40, all pass).
- **Team changes:** None yet. The proposed checklist items and the fixes for F1 and F2 wait for the member's decision.
- **Lessons or limitations:** The import checker scans the three packages but not `app/`, so the frameworks layer's imports were checked only by reading them.
- **Note (2026-11-24):** The member extended the audit to the documents: "look for incosistencies, contradictions or currently wrong statements on the different docs which hold rules and whether they are hurting or deserve to remain there, and documentation in the readme which might be old or useless", then "If any more issues are found update the artifact draft". Two read-only reviewer subagents read the rule documents and the whole README; three of their claims were checked by hand (`.claude/CLAUDE.md` is gitignored, FIT-01's hexagon sentence, the import checker's three-package list). The result, added to the same artifact: fifteen rule-document findings, R1 to R15, seven of them judged hurting (for example the architecture skill forbidding the design the code uses on purpose), and a README pass with 13 wrong statements, including a Dependency Inversion snippet whose constructor no longer existed. Entry 146 records how they were fixed.

### 145. The home menu as a carousel (2026-11-24, César Sánchez)

- **Task:** Show the games on the home screen as a carousel instead of a list.
- **Branch / PR:** `fix/drag-and-board-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Also i'd like the menu to be a carrousel instead of a list"; then "commit them there".
- **Result:**
  - `HomeScreen` shows its games in Flutter's own `CarouselView`, with no new dependency. The cards are 280 pixels wide and the carousel snaps from one card to the next.
  - `enableSplash: false` lets each `GameEntry` card keep its own tap, so `main` did not change.
  - `GameEntry` became a card face: the game's title over a play icon. The coming-soon games follow as greyed-out cards, drawn by a private method, so no new class was named.
- **Verification:** RED first: the new test `should_show_the_games_in_a_carousel_when_it_opens` (APP-01) found no title inside a carousel. Then `flutter analyze` reported no issues and `flutter test` passed 41. The existing tests show that tapping a game still opens it and tapping a coming-soon card does nothing.
- **Team changes:** None yet. The card size, the play icon and the left-aligned layout are Claude's choices, to tune on the phone.
- **Lessons or limitations:** The built-in Material carousel covered the request without a package; reading its `enableSplash` documentation in the installed SDK showed how to keep each card's own tap.
- **Note (2026-11-24):** The member granted Gentle AI's review of the commit (one reliability lens). It approved and added two non-blocking notes. The first: a coming-soon card's title was not greyed, because the `headlineSmall` style carries its own color, which overrode the inherited grey. The old list had greyed both lines. A new test, `should_grey_out_the_title_when_a_game_is_coming_soon`, failed first. The title now sets the grey on top of the headline style. The second note asked for coverage, so the carousel test now also finds the coming-soon card inside the carousel. Then `flutter analyze` reported no issues and `flutter test` passed 42. The app on the phone shows no coming-soon card, because `main` lists none.
- **Note (2026-11-24):** On the phone, the member found that the carousel "has no cards like i imagined it, it only has text and a play button on a seamless wide bar", and asked to "fix the carrousel and make it have proper cards and reinstall". The cause, read in the installed SDK: `CarouselView` paints each card in `ColorScheme.surface`, which is also the page's color, with no shadow, so the cards and their gaps disappeared. A new test, `should_draw_each_game_card_apart_from_the_page_when_it_opens`, failed first, because the card's color equaled the page's. The changes:
  - Each game card is tinted with a hexagon, its title and a play button. Coming-soon cards stay grey. The cards have a shadow, are about three quarters of the screen wide (the next card peeks in), and keep their full face when they narrow at the edge.
  - The centered "weighted" layout was rejected, because it opens with the first game in a narrow side slot.
  - Then `flutter analyze` reported no issues and `flutter test` passed 43. The build was reinstalled on the phone.

### 146. The documents brought in line with the code, one decision per audit finding (2026-11-24, César Sánchez)

- **Task:** Fix every documentation finding of the audit in entry 144 (the rule documents R1 to R15 and the README), asking the member to choose a fix for each through multiple-choice questions, and leave the code findings for later. Then make every document that a pending code change will make false say so explicitly, so the update is not forgotten.
- **Branch / PR:** `fix/drag-and-board-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the `hexa-readme-structure`, `hexa-design-docs` and `hexa-ai-usage-log` skills.
- **Prompt:** "You are an agent with the purpose of fixing the many doc mistakes proposed in the artifact HexaBlock Pre-Polish Audit, For each marked issue propose solutions and ask them through the multiple choice interface through here, this chat. […] unless it is a small fix, do not implement code fixes, tackle each issue 1 by 1 and stop when you reach the pending checklist (0 Fix First) since those are code issues. […] After make another draft artifact in which you cross-reference the issues and the best fixes to properly see if each issue was solved."; then "Please make sure that the doc that need updating after a certain fix are very explicit about and that it is not forgotten. Also commit the changes."
- **Result:**
  - Each finding was checked against the code before its question was asked; ten rounds of up to four questions. None of the audit's claims was a false positive, but R3 was partly stale.
  - Rule documents: `AGENTS.md` lists the app's commands and says it and the `hexa-*` skills win over any personal agent workflow; the verifier runs `app/`; the architecture skill describes the composition root by role and no longer allows a `GameSession` facade; the extensibility reviewer checks rules 2 and 7 to 9 in Dart terms; skill examples name the current code; Fit's spec, `docs/requirements.md` and `docs/EXTENSIBILITY.md` describe what is built.
  - README: a Dependency Inversion example that matches the code (`SaveProgressUseCase`), one wording for the composition root, the status, the layers table, the AOP section with the line in `main` that applies the aspect, the Builder and Observer rows, the running-test commands CI uses, test badges, and the trims of repeated or dated history, with the rejected alternatives kept.
  - Each document line that a pending code change will make false carries a `doc-owed: <key>` marker, and a new table in `docs/requirements.md`, "Doc updates owed by pending code changes", lists the six keys with every place to update; `AGENTS.md` asks the commit that closes a row to update its marked spots.
  - Six stale lines the audit had missed were fixed, among them `FixedBoardBuilder` "reading text positions" in `docs/EXTENSIBILITY.md` and a missing `assets` step for level files. A private cross-reference page matches every finding with its decision and status.
- **Verification:** Documentation only, so no test suite was run. Every relative link and Markdown anchor in the edited files was checked by a script (none broken), each marker key was counted against the table, and each claim written was read against its class, constructor, pubspec or CI step. The layer and extensibility PNGs were not re-rendered.
- **Team changes:** The member chose the recommended fix in every round except two: the diagram sources were edited but their images left for a later render, and diagrams are updated only when the team asks (R9), not with every change.
- **Lessons or limitations:** An audit item that describes a document is worth re-reading against the code before it is fixed: the same pass turned up stale lines next to the ones reported. References to a checklist kept outside the repository mean nothing to a reader of the repository.
- **Note (2026-11-24):** The member granted Gentle AI's review of commit 143308e. The first candidate, three commits long, was over the reviewer's context budget, so the docs commit was reviewed alone, with the risk and readability lenses. It approved. The risk lens found nothing; the readability lens noted that DOC-01 in `docs/requirements.md` still listed the test badges as TODO, which the next commit corrects, and suggested that static test badges can look like live status.

### 147. A still tray and a bigger handle for small pieces (2026-11-25, César Sánchez)

- **Task:** Stop the tray's pieces from shifting when one leaves it, and make small pieces, the one-cell ones above all, easier to pick up.
- **Branch / PR:** `fix/drag-and-board-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Also, when a piece leaves the tray completely sometimes the same thing happens again, where it reshapes slightly, and the draggable space for some pieces (specially the single hexagon ones) is a bit small and can be missed easily"; then "Commit the tray bug, we will get to the other issues after" and "also push".
- **Result:**
  - The cause, measured by a test: Lines' tray spaced its slots evenly, each as wide as its own piece, and a used slot shrank to a 48-pixel box, so when a piece left, the other two slid by 6.3 and 3.2 pixels. Fit's emptied slot shrank the same way. The drag handle was exactly the drawn piece, so a one-cell piece was a one-cell target.
  - Every slot in Lines and Fit is now an equal square that keeps its size when it empties (Fit's also keeps its turn buttons' height). `DraggablePiece` fills that square, draws the piece centered and shrunk to fit, and the whole square starts the drag.
  - The Lines tray takes the height left under the board, so on a short screen its squares shrink instead of overflowing. The first version overflowed the 800 × 600 test screen by 18 pixels, which is how this was found.
- **Verification:** RED first: `should_keep_the_other_pieces_still_when_a_piece_leaves_the_tray` (LIN-02) failed with the slots moved, and `should_give_every_piece_the_same_drag_area_when_the_tray_is_shown` (LIN-02) failed with different areas. Then `dart format --set-exit-if-changed`, `flutter analyze` (no issues) and `flutter test` (45 pass, Fit's drop and turn tests included, which go through the changed `DraggablePiece`).
- **Team changes:** None yet; to be felt on the phone.
- **Lessons or limitations:** A layout whose slots take their content's size moves whenever the content changes; fixed slots fix the whole class of bug, not only the turning case fixed in 393d8e5.

### 148. Clean boundaries: the use cases own the match and the screens speak only adapter types (2026-11-25, César Sánchez)

- **Task:** Fix the code findings of the layer audit (entry 144) so Clean Architecture holds at every boundary: the match's end saved in the application layer (0.2), the use cases owning the match (0.1), the level start injected from `main` (0.4), the screens speaking only adapter types (0.3), and the import checker covering the app in CI (0.5). Update the documents and diagrams only at the end, then audit again.
- **Branch / PR:** `refactor/clean-boundaries-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and bounded writer subagents.
- **Prompt:** "Okay, make a new branch and begin. Then run another audit and cross-reference with the original mistakes one to see if all are done, dont forget to update the corresponding docs, but only at the end, same for diagrams, only at the end"; "I want a draft, either change the original or make a new one at the end"; later "Also in the end make a draft detailing how the app layer, the adapter layer and framework layer work. If possible, also make it a diagram of layers, one inside another, where all classes are detailed and a click on a class highlights its relationships with the others, make one also for application and domain, not a really big one because then it would crash or slow because of size."
- **Result:**
  - `596b12a` (0.2): `ActionResult.ended(GameResult)` and `reportEndingTo(IMatchEndListener)`, with a private Null Object for "no ending"; `Won` and `Lost` return it and still announce `MatchWon` and `MatchLost`. `UseCaseDecorator` became the Decorator base of the use cases, `LoggedUseCase` extends it, and `ProgressSavingUseCase` saves a match's end after a move, undo or redo. `MatchPresenter` no longer saves or subscribes.
  - `10d26e8` (0.1 and 0.4): the ports `IActiveMatch` and `IActiveMatchHolder`, with `InMemoryActiveMatch`, one per game, built in `main`. `StartGameUseCase` holds the match and returns an `ActionResult`; `ApplyMoveUseCase` takes the move (`ApplyMoveRequest` deleted); undo, redo, pause and resume take `CurrentMatch`; `ReadMatchUseCase` answers the `MatchSnapshot` response model, moved to the application layer; `StartLevelUseCase` receives its start as a function `main` writes, so the inner start is logged. The presenter holds no session.
  - `d9ed6e9` (0.3): `IInputMapper` with `LinesInput`, `MergeInput`, `FitInput` and their mappers; screens hold `IMatchControls` or `IUndoControls` (`UndoControls`); view models carry `PhaseView`, cells and directions by index, fills as palette indexes, and `LevelView` for the level grid. No file of `app/lib` but `main.dart` imports the domain or the application layer.
  - `3161097` (0.5): `check_imports.dart` reads `app/lib` (ARC-05: only `main` may import the inner layers), and CI's Flutter job runs it.
  - The last commit of the branch: the README (Architecture, Design Patterns, SOLID with three new trade-offs, AOP, Running Tests), `docs/EXTENSIBILITY.md` (steps 14 to 16, the open outcomes, the acceptance check on `app/`), `docs/requirements.md` (ARC-05 and AOP-01 to Done, and the other rows the change moved), four skills, and the layers, extensibility and class diagrams, re-rendered. Every `doc-owed` marker and the "Doc updates owed by pending code changes" table are gone.
- **Verification:** RED seen before each code change. After the last code commit: domain 545, application 42, adapters 88 and app 45 tests pass; `check_imports.dart` reports no violations in 198 Dart files of the three packages and the app (two folder advisories), and a probe screen importing the domain was flagged ARC-05 before it was removed. For the documents: a script checked every relative link and anchor in the README, `docs/EXTENSIBILITY.md` and `docs/requirements.md`, and the three PNGs were opened after rendering.
- **Team changes:** The member chose every name (`IActiveMatch`, `IActiveMatchHolder`, `InMemoryActiveMatch`, `CurrentMatch`, `ReadMatchUseCase`, `UseCaseDecorator`, `ProgressSavingUseCase`, `IMatchEndListener`, `IInputMapper` and the three inputs and mappers, `IMatchControls`, `IUndoControls`, `UndoControls`, `PhaseView`) and approved the engine change for `IMatchEndListener`. The order changed to 0.2 first, because without a session the presenter could not hear the end of a match. `LevelView` was approved as it is, with its `LevelId` relay recorded as a trade-off. Writer deviations were accepted, among them `IUndoControls` implementing `IMatchControls` instead of extending it. The member skipped Gentle AI's review of the 0.1 candidate.
- **Lessons or limitations:** Marking every document line that a planned change will make false (`doc-owed`) let the final documentation pass find each spot with one search. Taking the session out of the presenter needed the end-of-match channel first, so the order of the fixes followed their dependencies, not their numbers.
- **Note (2026-11-25):** The member asked to finish the remaining items on Claude's side ("Fix the ones on your side, and move the things waiting on my team to after the polish in order to not forget them"). Commit 3f184c2 renamed the last six tests to `should_[expected]_when_[condition]` (one was added by this branch); the docs commit records why `capabilities` imports `ActionResult` from `engine` (D2) and softens `IGameVariantFactory`'s "the use cases only see this interface" (I9); I8's wording already held. The team's items (README screenshots, the Contributing scope list and required checks) moved after the polish in the checklist.

### 149. The second audit's findings: a clock that reads only the time, and the smaller fixes (2026-11-25, César Sánchez)

- **Task:** Fix what the second layer audit found after entry 148 (checklist item 0.8): Fit's once-a-second clock read the whole match (N1), the presenter ignored the start's result (N2), `UndoControls` depended on the concrete `MatchPresenter` (N3), two diagrams predated the match-end channel (N4), `MergeInputMapper` ignored the state it is given (N5), `ReadMatchUseCase`'s `TMove` had no stated reason (N6), and a README sentence told the `NoHistory` history with two dates.
- **Branch / PR:** `refactor/clean-boundaries-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Explain each solution adn reasoning behinf N1's solutions […] How to fix the other N2-N6 and leftover"; then "Approved option A for N1. Approved N2 fix. Approved N3 fix but explain in a draft (the ISP). N4 fix approved. N5 fix approved. N6 fix Approved. fix the line 896 but i dont see why you need to mention the mistakes there? Just what it is i believe is good."
- **Result:**
  - N1: `ReadElapsedUseCase`, a query over `IActiveMatch<ITimed>` that answers the playing time alone. `MatchPresenter.start` takes it as `elapsed`, and `elapsed()` runs it instead of the whole-match read, so a clock tick copies no state; `main` builds one per game and leaves it out of the logging aspect.
  - N2: `MatchPresenter.start` throws a `StateError` with the match's reason when the match refuses the start, and shows nothing. What a screen should do about a refused start is left undecided, since no game refuses one.
  - N3: `IMatchPresenter<TInput>`, an `IMatchControls<TInput>` with `apply`; `MatchPresenter` implements it and `UndoControls<TInput>` holds it, losing three type parameters.
  - N4: `states.mmd` and `engine.mmd` show `ActionResult`, its ending and `IMatchEndListener`; the layers diagram names `ReadElapsed`, `IMatchPresenter` and `ITimed` and no longer says every use case is logged. All three re-rendered.
  - N5: an ISP trade-off row for the state `MergeInputMapper` receives and never reads. N6: a doc paragraph on why `ReadMatchUseCase` keeps `TMove`.
  - The README's `NoHistory` paragraph now states only the current design. The README, `docs/EXTENSIBILITY.md` and `docs/requirements.md` (ARC-03, AOP-01) name the new query and its exception to the logging aspect.
- **Verification:** RED seen first: the new use case's test failed to load, and the presenter tests failed to compile on the missing `elapsed` parameter. After the change: domain 545, application 44, adapters 90 and app 45 tests pass; `dart analyze --fatal-infos` and `flutter analyze` clean; `dart format` leaves every package unchanged; `check_imports.dart` reports no violations in 200 Dart files. The three PNGs were opened after rendering.
- **Team changes:** The member chose option A for N1 over not logging the reads, and chose the names `ReadElapsedUseCase` and `IMatchPresenter`. The member rejected keeping the history in the README's `NoHistory` paragraph: "i dont see why you need to mention the mistakes there? Just what it is i believe is good."
- **Lessons or limitations:** Routing every read through one whole-match query was correct for the layers but brought back a cost an earlier commit (cb1d5cc) had removed; a query should ask for the one capability its caller needs, as the use cases that act on the match already do.

### 150. Saved matches designed, checklist reordered, Sort dropped from the plan (2026-11-25, César Sánchez)

- **Task:** Design how Lines and Merge keep a match across closing the app, random sequence and whole undo history included, without breaking SOLID or Clean Architecture; keep the remote draft pages current; reorder the checklist; check whether Sort's foundation is in place.
- **Branch / PR:** None (design only; the task document `odd/tasks/saved-matches.md` is gitignored, and the design lives in artifact pages). This entry is logged in the first commit of the feature, on `feat/saved-matches-cesar-sanchez`.
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Accidentally got out of a merge game and lost all my progress, so yeah i think all games should keep the state they were left at even when closing […] would it be hard to implement btw?"; "I do want the random to be saved and be the same, i do want the undo to be kept […] teach said it MUST work in airplane mode"; "In order to reduce the number i propose: 1. May the IRandomSource interface get a step attribute […]"; "Re-order the confusing list based on priority and scope"; "Sort is likely not being implemented, but all the foundation for adding such a game must be there, so check if it's possible and if yes delete that step from the checklist".
- **Result:** An approved design of 10 new types (domain: the wide history view, the match record, the recorder; application: the saved-match port, the open-the-game use case, the saving decorator; adapters: the record-mapper interface, the Lines and Merge mappers, the JSON file repository), 18 design rules and 8 known risks, each with what to build, test and document. The checklist was reordered by priority, and Sort was removed after checking that the generic engine, the level machinery and the EXTENSIBILITY guide already cover a fifth game.
- **Verification:** The design was checked against the code at e956095 by reading the cited files (`IRandomSource`/`SeededRandom`/`NoRandom`, `CommandHistory`/`MoveCommand`/`StateMemento`, the sessions, the factories, the states' history calls, `StartGameUseCase`, `MatchPresenter`, the screens' `_newGame`, `LinesState`/`MergeState`/`PieceTray`/`Board`). No code changed.
- **Team changes:** The member cut the first design from 14 types to 10: a step on `IRandomSource` instead of a position type, the commands themselves instead of a recorded-move interface, and the saved-move DTO and the memento-reading engine role questioned and removed. The member chose the narrow/wide history split, chose "Kept" (back from a lost game-over keeps the save), chose that automatic changes must run as commands (nothing built now), and decided Sort is likely not implemented.
- **Lessons or limitations:** A member's "can this be smaller?" removed four types and the only Memento trade-off. Mapping the outer layers found a real bug the domain-only design missed: retry would have reloaded a lost save.

### 151. Names for the saved matches, and one `Optional<T>` for every "maybe nothing" (2026-11-26, César Sánchez)

- **Task:** Start checklist item 3 (saved matches) on a local branch: ask the name of every new type with why it must exist, who else could fill the role and what it does; settle how the saved-match port says "nothing saved" without a nullable.
- **Branch / PR:** `feat/saved-matches-cesar-sanchez` (local until the open PR stack merges).
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Ask for names, and in that same question give a small explanation of why that class has to exist, if no one else can properly fill instead and what they are meant to do."; then, on the port: "Maybe wrapped in something like an optional? I feel like i dont get why a visitor would be needed" and "I don't recall banning optionals, but i probably did, either way evaluate: can some things be reduced/improved if the project adopts a generic optional? I think optionals are a good way to prevent nullables since it is their exact use case".
- **Result:** The names `IHistoryRecord`, `MatchRecord`, `MatchRecorder`, `ISavedMatchRepository`, `OpenGameUseCase`, `MatchSavingUseCase`, `IMatchRecordJsonMapper`, `LinesMatchRecordJsonMapper`, `MergeMatchRecordJsonMapper`, `JsonFileSavedMatchRepository` and `PauseOnLeave`, all chosen by the member. A new [`Optional<T>`](packages/domain/lib/shared/optional.dart) with only `fold(some:, none:)` and a private Null Object for its empty case. It replaces the private "no ending" types of `ActionResult` (three) and the private "no match" types of `InMemoryActiveMatch` (three), and the nullable fields of `MoveCommand`, `MatchTimer` and `CommandHistory`; no public or engine interface changed. AGENTS.md rule 7, the code-conventions skill, the README's Null Object entry and row, and PAT-15 now name it. The saved-match port will return an `Optional`, so no `SavedMatch` type is needed.
- **Verification:** RED seen first: the new `optional_test.dart` failed to load. Two tests now pin that a `MoveCommand` undone or redone before it was played throws a `StateError`. After the change: domain 550, application 44, adapters 90 and app 45 tests pass; `dart analyze --fatal-infos` and `flutter analyze` clean; `dart format` leaves every package unchanged.
- **Team changes:** The member asked whether `MatchRecorder`'s throwaway engine breaks SOLID or Clean Architecture ("Does it break SOLID or Clean in any way?") and kept it after the answer. The member rejected the proposed visitor as unclear and proposed optionals instead; then asked "Explain how much is saved" and "I meant if it deletes classes, not just fields or parameters", and chose "Optional, private swaps" once told that no public class or file is deleted.
- **Lessons or limitations:** Asking for the plain count of deleted classes separated what a change removes from what it only tidies; the visitor and the optional were the same idea, and the familiar name made it clear.

### 152. The engine ready to save a match: a resumable generator, a two-view history, already-played commands (2026-11-26, César Sánchez)

- **Task:** Make the engine changes the approved saved-matches design needs (rules 3, 5–8 and 10 of `odd/tasks/saved-matches.md`) before any saving code exists.
- **Branch / PR:** `feat/saved-matches-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Begin the next in the checklist (3 - Saved matches) on a new local branch […] Follow the recorded instructions, discussion and proper updates to the artifacts and documentation".
- **Result:**
  - `IRandomSource` gains `step` (draws so far) and `at(seed:, step:)`. `SeededRandom` counts its draws and rebuilds its state as the seed plus `step` times mulberry32's increment, so no draw is replayed; `NoRandom` stays at step 0 and answers `at` with itself.
  - `ICommandHistory` becomes the narrow view the match states use (`canUndo`, `canRedo`, `undo`, `redo`). The new [`IHistoryRecord<TCommand>`](packages/domain/lib/engine/commands/i_history_record.dart) adds `record`, `done`, `undone` and `refill`; `CommandHistory<TCommand>` implements it with typed lists, and a refill keeps the limit.
  - `UndoableGameSession` holds the wide view, passes the narrow one to its states, and has a `history` getter that only `main` will read.
  - `MoveCommand` gains `move`, `before` and `after` (the snapshots stay sealed) and `MoveCommand.done(...)` for a command already played.
  - `MatchTimer(clock, elapsed:)` and `MoveCounter(moves:)` start from saved values, with no setters.
  - The README (ownership table, Prototype, Command and Memento, the ISP trade-off row) and `docs/EXTENSIBILITY.md` describe the two views.
- **Verification:** RED seen first: the new tests failed to compile on the missing members. After the change: domain 572 (22 new), application 44 and adapters 90 tests pass; `dart analyze --fatal-infos` and `flutter analyze` clean; `dart format` leaves every package unchanged.
- **Team changes:** None in this step; the member approved these engine-interface changes in the design (entry 150) and chose the names (entry 151).
- **Lessons or limitations:** Typing the history by its commands moved one line of each session test from `CommandHistory()` to `CommandHistory<MoveCommand<…>>()`; the states' tests did not change, as the narrow view promised.

### 153. A match recorded as a timeline and put back paused (2026-11-26, César Sánchez)

- **Task:** Build the domain side of the saved matches (rule 9 of `odd/tasks/saved-matches.md`): the saved value and the class that captures a live match and restores one; write the saved-match rules into the Lines and Merge specs first (AGENTS.md rule 5).
- **Branch / PR:** `feat/saved-matches-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Begin the next in the checklist (3 - Saved matches) on a new local branch […] Follow the recorded instructions, discussion and proper updates to the artifacts and documentation".
- **Result:**
  - LIN-13, LIN-14, MRG-13 and MRG-14 in `docs/specs/`, from the member's own words: an unfinished game is kept and reopens paused; a new game replaces it; a won Merge game is no longer kept; a lost game stays on its game-over screen until a new game.
  - [`MatchRecord<TMove, TState>`](packages/domain/lib/engine/match_record.dart): the timeline of states (`s0 … sN`), the moves between them, `done`, and the phase, move count and time.
  - [`MatchRecorder`](packages/domain/lib/engine/match_recorder.dart): `capture(session)` and `restore(record)`. It opens and makes snapshots only through short-lived engines, assembles a restored match like `StartGameUseCase`, starts it on `PausedState` (or `GameOverState` when lost) and refills the history with `MoveCommand.done`.
  - Two changes from the written design: `capture` takes only the session, since the recorder already holds the function that finds a match's history (one collaborator fewer for the saving decorator); and the recorder has a `TPiece` type parameter, because the variant factory it receives carries one.
  - The README's Command and Memento section explains the throwaway engines and the timeline rule.
- **Verification:** The recorder was written before its tests, so no RED was observed first. Instead, three deliberate breaks in a copy of `restore` (move count reset, no redo list) made three of the new tests fail; the file was then restored. After the change: domain 583 tests pass (11 new, run with a fake factory over the fake cell, no variant imported); `dart analyze --fatal-infos` clean; `dart format` leaves the package unchanged.
- **Team changes:** None in this step.
- **Lessons or limitations:** The recorder came before its tests; breaking it on purpose showed the tests can fail, but a test-first RED would have shown it at no extra cost.

### 154. Opening a game continues the kept match, and every accepted action keeps it (2026-11-26, César Sánchez)

- **Task:** Build the application side of the saved matches (rules 11, 14 and 15 of `odd/tasks/saved-matches.md`): the port, the use case that opens a game, and the decorator that keeps the match after each action.
- **Branch / PR:** `feat/saved-matches-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Begin the next in the checklist (3 - Saved matches) on a new local branch […] Follow the recorded instructions, discussion and proper updates to the artifacts and documentation".
- **Result:** [`ISavedMatchRepository<TMove, TState>`](packages/application/lib/ports/i_saved_match_repository.dart), whose `load` returns an `Optional` of the record (nothing kept, or unreadable, is nothing). [`OpenGameUseCase`](packages/application/lib/use_cases/open_game_use_case.dart) restores the kept match into the slot, or runs the start it is given. [`MatchSavingUseCase`](packages/application/lib/use_cases/match_saving_use_case.dart), a decorator, saves the match after an accepted action and clears it when the action won the match; a refused action saves nothing. Restart stays the start itself, so it replaces the kept match. The README's Decorator entry and row name the third decorator.
- **Verification:** The use cases were written before their tests, so no RED was observed first. Breaking them on purpose (opening always starts; saving after refusals and never clearing) made 4 of the 8 new tests fail; the files were then restored. After the change: application 52 tests pass; `dart analyze --fatal-infos` clean; `dart format` leaves the package unchanged.
- **Team changes:** None in this step.
- **Lessons or limitations:** A first draft of a test helper returned a record with `dynamic` fields, which AGENTS.md rule 7 forbids; it was rewritten to take the repository as a parameter before the commit.

### 155. Saved matches on the device: one JSON file per game, written in turn (2026-11-26, César Sánchez)

- **Task:** Build the adapter side of the saved matches (rule 12 and risks R1, R2, R5 and R8 of `odd/tasks/saved-matches.md`): a per-game JSON format and a file repository that never leaves a half-written save.
- **Branch / PR:** `feat/saved-matches-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Begin the next in the checklist (3 - Saved matches) on a new local branch […] Follow the recorded instructions, discussion and proper updates to the artifacts and documentation".
- **Result:**
  - [`IMatchRecordJsonMapper<TMove, TState>`](packages/adapters/lib/mappers/i_match_record_json_mapper.dart), a Strategy with a format `version`. [`LinesMatchRecordJsonMapper`](packages/adapters/lib/mappers/lines_match_record_json_mapper.dart) writes the placed cells, the tray, the generator's seed and step, the score, streak and last turn; [`MergeMatchRecordJsonMapper`](packages/adapters/lib/mappers/merge_match_record_json_mapper.dart) the tiles, generator, score and last merges, and a move as its direction's index. Both rebuild the generator from the factory's own with `at`, never naming `SeededRandom`.
  - [`JsonFileSavedMatchRepository`](packages/adapters/lib/repositories/json_file_saved_match_repository.dart) writes the shared envelope, runs its saves, clears and loads in turn, and writes through a temporary file. A missing, empty, unreadable or other-version file reads as nothing saved.
  - The README's Adapter row and section, ARC-04, and a new step 15 in `docs/EXTENSIBILITY.md` (a new game without levels adds one mapper) describe them.
  - One change from the written design: the mapper converts a state and a move rather than a whole record, so the record's envelope lives once, in the repository.
- **Verification:** The adapters were written before their tests, so no RED was observed first. Removing the write queue on purpose made the overlapping-saves test fail three runs out of three; the file was then restored. Two guard tests over the real Lines and Merge rules compare each command's after snapshot with the next one's before snapshot through the mappers' JSON (R5). End-to-end tests save a match to a file, read it with a new store, restore it, and play both on to the same JSON (R8). After the change: adapters 112 tests pass (22 new); `dart analyze --fatal-infos` clean; `dart format` leaves the package unchanged.
- **Team changes:** None in this step.
- **Lessons or limitations:** A test of overlapping writes is only worth keeping if removing the lock makes it fail; checking that took one run.

_Note (2026-11-26):_ an independent verifier (a separate Claude Code subagent that ran the suite and its own probes in a scratch clone) found every spec item met and raised four advisories. Two were fixed in the next commit: a save file with no `version` key loaded instead of reading as nothing saved (a test now pins it; it failed on the earlier code), and a mapper error in `save` was thrown before the returned future existed (`save` is now `async`). The other two need no change: a leftover `.tmp` file is overwritten by the next save, and writes are serialized per repository instance, so `main` builds one per game file.

_Note (2026-11-26):_ the member then granted the native Gentle AI review of these two commits (lenses resilience and reliability). It approved them with three non-blocking warnings, two of them about the same gap: a file the system cannot read (an I/O error, bytes that are not UTF-8) escaped `load` as an error instead of reading as nothing saved, and a load did not wait in the same queue as later writes. Both were fixed in the next commit; a test with non-UTF-8 bytes failed on the earlier code.

### 156. Lines and Merge reopen where the player left them (2026-11-26, César Sánchez)

- **Task:** Wire the saved matches into the presenters, the screens and `main` (rule 13 of `odd/tasks/saved-matches.md`), so a phone build keeps an unfinished Lines or Merge match across leaving and closing the app.
- **Branch / PR:** `feat/saved-matches-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "I want this as i want to test this on my phone and not have to wait for the PR merge."
- **Result:**
  - `IMatchControls.restart()`; `MatchPresenter.start(open:, restart:)` opens with one action and deals new matches with the other, so a retry after a loss never reopens the lost match; `UndoControls` forwards `restart`.
  - `PauseOnLeave` (`app/lib/widgets`) pauses a match when its screen is left or the app is hidden. The Lines and Merge screens use it, and their "new game" and "retry" call `restart()`.
  - `main` builds one saved-match file, mapper and recorder per game, wraps Lines' and Merge's start, moves, undos, redos and pauses with `MatchSavingUseCase`, and opens both games through `OpenGameUseCase`; Fit passes its level start as both actions.
  - The README (`main`'s row, the AOP strategy and snippet), APP-09 and the `main` step of `docs/EXTENSIBILITY.md` describe the wiring.
- **Verification:** RED seen first for `restart`: the new presenter and `UndoControls` tests failed to compile. After the change: domain 583, application 52, adapters 118 and app 49 tests pass; `dart analyze --fatal-infos` and `flutter analyze` clean; `dart format` leaves every package unchanged; `check_imports.dart` reports no violations in 212 Dart files.
- **Team changes:** None in this step; the member will test the build on a phone.
- **Lessons or limitations:** A Merge loss takes too many moves for a widget test, so the Merge screen's restart is covered one layer down, by the `UndoControls` test.

### 157. The saved match in the diagrams, after the member's review (2026-11-26, César Sánchez)

- **Task:** Draw the saved-matches changes in the diagrams, only in the feature's last commit and only after the member had reviewed a visual draft of every change and tested the build on the phone.
- **Branch / PR:** `feat/saved-matches-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram. The diagrams were written by a bounded Claude Code subagent; the parent session reviewed its report, opened the full class diagram and made the commit.
- **Prompt:** "update the diagrams only in the last commit after kinks and bruises have been confirmed as non-existant or ironed-out by me, for that create a draft or artifact for me to read, and visualize, the changes"; then "Update the draft to show what deviated, what was the original, why your implementation should be better. Does your implementation tackle the same issues as before and does it solve the same problemas and keeps the correct usage of SOLID and Clean Architecture? Answer clearly"; then "Approved all, i got it".
- **Result:**
  - A review page (an artifact, not in the repository) with the change map by layer, Mermaid previews of the new diagrams, the four flows, a table of the eleven places the build departs from the approved design (the original, what was built, why, whether the same problem is solved) and a verdict. The member approved all eleven.
  - In `docs/diagrams/`: `moves` (the narrow and wide history, `MoveCommand`'s getters and `.done`, the session's `history`), `engine` (`MatchRecord`, `MatchRecorder`, `Optional`, `IRandomSource.step`/`at`), `class-diagram` (all of these plus the saved match's application and adapter classes), `layers-diagram` and `extensibility-diagram` (the record mapper as a per-variant extension point), all re-rendered.
  - The full class diagram has its own layout setting, because with the shared config it rendered blank below two thirds. The README's caption and DIA-01 now say it draws the saved match's application and adapter classes.
- **Verification:** `bash tools/render-diagrams` rendered all 12 diagrams without errors; only the five edited PNGs changed, and the other seven came out byte-identical. The subagent opened the five PNGs; the parent opened the full class diagram (9965×12993) and saw it complete to its last row. The member's phone test of the build: "the saves on the matches seems to be working, going back and closing the app works the same, also the losing screen being there until a new match is manually selected, i could not test the victory one, if a test says it worked then I'd trust it."
- **Team changes:** The member approved every departure, including `late final` in `MatchRecorder` ("Approved all, i got it"), and declined a review of the whole branch against main ("Skip this time"). The member found that the high score is saved but never shown; it was added to the checklist as item 4.4 (APP-04).
- **Lessons or limitations:** Showing the original design beside the built one, with a reason per row, let the member approve eleven departures in one pass. The `engine` diagram now has about 30 boxes, above the 12–15 the diagram skill suggests; splitting the saved match into its own diagram would need a new file and a name from the member.

### 158. Follow-ups from the PR reviews and the design questions (2026-11-26, César Sánchez)

- **Task:** Rebase the saved-matches branch on main and push it, read every pull request's review comments, answer the member's design questions (are business rules applied as AOP; do the rules write state fields directly; is saving domain or application; should the save policies be decorators or a repository injected into the use case; is the domain anemic), then fix what is a real issue on stacked branches and mark the rest "not an issue".
- **Branch / PR:** `fix/review-followups-cesar-sanchez`, stacked on `feat/saved-matches-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the GitHub CLI (`gh`), reading the pull requests with the member's existing GitHub token.
- **Prompt:** "Check on the use of bussines rules as AOP or decorators on application layer, is that true? Do the rules directly change values on the states? like state.streak++, cant the states handle their own logic in that sense? Make a draft"; then "is saving domain or appliaction? [...] is the progress saving use case meant to be a decorator, does it only decorate one use case?"; then "What is left to do/fix about this, if it belongs on another branch just make it and i'll stack PRs with this one [...] for those issues that aren't actually an issue just add - 'not an issue'".
- **Result:**
  - A draft page (not in the repository) answering each question with evidence: only `LoggedUseCase` is an aspect; `ProgressSavingUseCase` and `MatchSavingUseCase` wrap 3 and 5 use case classes (15 instances in `main.dart`), so injecting a repository would copy the policy into each; saving is split between the domain (what is kept), the application (when) and the adapters (how); only the game states are anemic.
  - The four review comments still true in the code, all from the backend member: bundled assertions (#19), the backend's level envelope and silently dropped or replaced levels (#22), and the single active-match slot (#25). Two were judged not issues for now, with reasons: the envelope waits for the backend sync, and no path reaches the slot problem today.
  - The tests from #19 split into one `expect` per check in `defeat_screen_test.dart`, `victory_screen_test.dart`, `home_screen_test.dart` and `lines_screen_test.dart`.
  - Rule FIT-17 in `docs/specs/fit.md`, then `JsonLevelCatalog` (#22): it takes the `ILogger` port and logs each level it leaves out (a malformed record by its position, a refused content and a repeated `levelId` with the reason); the first record with a `levelId` keeps it; an unpublished level still logs nothing. `ILogger`'s comment and the README's AOP section now say an adapter may log what it refuses, which is not an aspect.
- **Verification:** the four screen test files pass (21 tests). Five FIT-17 tests were added first and failed to compile against the old constructor; two deliberate breaks (dropping the repeated-id check, dropping the log calls) each failed two of them. Format, analyze and tests clean in `application` (52), `adapters` (123) and `app` (49). An independent verifier then found FIT-17 promised a malformed record's `levelId` while the code logged only its position, and that a refused first record also keeps its id from a later one; the code now logs the id when the record has one, FIT-17 states both cases, and the malformed-record test was split in two (`adapters` 126). The native Gentle AI review (risk, readability and reliability lenses) then approved both branches but noted that a malformed record carrying a `levelId` did not claim it, while a refused one did. Asked to choose, the member decided: "I think the 'first well-formed claims the id' is better, the priority is to keep levels". Now only the first level that loads owns its id, so a later valid copy of a malformed or refused record stays playable; FIT-17 says so and three tests pin it (`adapters` 128).
- **Team changes:** The member chose two stacked branches, "keep the first, log the rest" for a repeated `levelId`, the engine interface change for the score, and the proposed method names.
- **Lessons or limitations:** Reading the review comments before answering showed the anemic-state concern was the member's own, not a reviewer's.

_Note (2026-11-27): the "engine interface change for the score" and "the proposed method names" in Team changes belong to the work of entry 159 (#29), not to this pull request (#27); the member's review of #27 pointed it out. Entry 165 records the fix of that review._

### 159. The states own their updates, and the domain says which match is kept (2026-11-27, César Sánchez)

- **Task:** The member's design questions, in a branch stacked on entry 158's: "Do the rules directly change values on the states? like state.streak++, cant the states handle their own logic in that sense?", and move the "a won match is forgotten" decision out of `MatchSavingUseCase` into the domain.
- **Branch / PR:** `refactor/state-owned-updates-cesar-sanchez`, stacked on `fix/review-followups-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "What is left to do/fix about this, if it belongs on another branch just make it and i'll stack PRs with this one."
- **Result:**
  - `MatchPhase.canContinue`, false only for a won match; `MatchSavingUseCase` saves or clears on that answer instead of comparing the phase with `MatchPhase.victory`. MRG-14's code column names it.
  - The states own their updates. `IGameState` drops `set score` for `addPoints(points)`, which `TurnTemplate` calls once per turn; `LinesState` gets `placed`, `cleared` and `clearedNothing`, `MergeState` gets `slid`, and `LinesTurn` gets `withLinesCleared`. `score`, `streak` and `lastTurn` are read-only getters, so `LinesRules` and `MergeRules` only say what the turn did. The saved-match record mappers restore those values through the states' constructors, as `clone()` already did. README (Template Method, Strategy, the generic bounds) and `docs/EXTENSIBILITY.md` (step 5) now say the score grows only through `addPoints`.
- **Verification:** three `MatchPhase` tests were written first and failed to compile; with the getter they pass, and the existing `MatchSavingUseCase` tests (a won match cleared, a lost one kept) still pass. Ten state tests (`lines_state_test.dart`, three in `merge_state_test.dart`) were written first and failed to compile. Format, analyze and tests clean in `domain` (596), `application` (52), `adapters` (123) and `app` (49); the existing rule, scoring, record-mapper and template tests passed unchanged apart from the tests that had set the fields themselves. An independent verifier ran seeded Lines and Merge matches (seeds 7, 11 and 42, 60 moves each) on the base and on this branch and found the output identical, 360 of 360 saved-match round trips equal, and no direct write to `score`, `streak` or `lastTurn` left outside the states; its one note on this branch, a doc comment past 80 columns in `MatchSavingUseCase`, was rewrapped.
- **Team changes:** The member accepted the names proposed for every new method (`canContinue`, `placed`, `cleared`, `clearedNothing`, `slid`, `withLinesCleared`, `addPoints`) and approved changing the engine interface `IGameState`.
- **Diagrams:** at the member's request ("Update the diagrams and commit"), `addPoints` was added to `IGameState` in `class-diagram`, `engine` and `variants`; `placed`, `cleared`, `clearedNothing` and `addPoints` to `LinesState` and `withLinesCleared` to `LinesTurn` (`class-diagram`, `lines`); `slid` and `addPoints` to `MergeState` (`class-diagram`, `merge`); `canContinue` to `MatchPhase` (`class-diagram`, `states`); and the adapters-to-ports edge of `layers-diagram` now says `JsonLevelCatalog` logs through `ILogger`. `bash tools/render-diagrams` re-rendered the seven; `lines`, `states` and the full class diagram were opened and are complete.
- **Lessons or limitations:** `score`, `streak` and `lastTurn` stay drawn as attributes, which is true of read-only getters.

### 160. The backend connection's application layer: network ports, a result type and the sync use case (2026-11-26, César Reyes)

- **Task:** Declare the ports and use cases the game needs to talk to the REST backend (sign in, sync progress, read leaderboards), with an explicit success or failure result instead of null or exceptions for offline and 401, one generic sync use case for every game, and the "sync after every local save" policy, without screens.
- **Branch / PR:** `feat/backend-ports-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a subagent overnight with names delegated by the member.
- **Prompt:** (paraphrase) Build the connection from the game to the backend as decided in the review: game-owned ports in `packages/application`, a success or failure result type, generic login, register, sync and leaderboard use cases implementing `IUseCase`, sync after each local save and on app start, offline must keep working; choose the names and list them; draft PRs only.
- **Result:** Ports `IAuthGateway`, `ITokenStore`, `IProgressSyncGateway` and `ILeaderboardReader`; the values `RemoteResult<TValue>` (two private cases behind one interface, read with `fold`, no type check), `RemoteFailure`, `RemoteFailureKind`, `AccessToken` (Special Case `AccessToken.none`), `SignedInPlayer`, `Leaderboard` and `LeaderboardEntry`; use cases `LoginUseCase`, `RegisterPlayerUseCase`, `SyncProgressUseCase` (the assignment's SyncLeaderboard) and `ReadLeaderboardUseCase`, with the inputs `LoginRequest`, `RegisterPlayerRequest`, `CurrentProgress` and `LeaderboardRequest`; and `ProgressSyncingUseCase`, a decorator that follows every save with a sync. The gateways speak `GameResult`, so the backend's metric names stay in the adapters.
- **Verification:** In `packages/application`: `dart format` unchanged, `dart analyze --fatal-infos` no issues, `dart test` 66 tests pass.
- **Team changes:** None to the code: the subagent's commit was pushed as it came, after the member read the ports and use cases in PR #30. The member set the direction beforehand (game-owned ports, an explicit result type, no Pact) and delegated the names.
- **Lessons or limitations:** A result type with `fold` kept null and exceptions out of the ports, so every caller has to handle being offline; the cost is more ceremony in tests (`_valueOf`/`_failureOf` helpers). Letting a subagent run overnight worked because the design had been decided before, in writing.
- *Note (2026-11-27):* entries 160 to 162 were numbered 150 to 152 on `feat/backend-ports-cesar-sanchez` and `feat/http-gateways-cesar-sanchez`; they were renumbered when `merge/join-stacks-cesar-sanchez` joined them after the saved-match entries 150 to 159, which had taken those numbers on the other branch first.
- *Note (2026-12-01):* entries 160 to 168 were written in César Reyes's Claude Code sessions, though their headings first named César Sánchez; in them, "the member" is César Reyes. With the team's approval they now credit César Reyes, their draft and "to confirm on review" markers are gone, and entries 170 and 171 were renumbered 167 and 168 to close the gap after 166.

### 161. The backend connection's adapters: HTTP gateways, mark mappers, token file and contract tests (2026-11-27, César Reyes)

- **Task:** Implement the network ports of entry 160 over HTTP against the backend's documented contract, with the base URL from configuration, the per-game marks in mappers chosen in `main`, and contract tests that replay the backend's own examples; then wire Lines end to end in `main`, and Merge and Fit after it.
- **Branch / PR:** `feat/http-gateways-cesar-sanchez`, stacked on `feat/backend-ports-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a subagent with names and the `http` dependency delegated by the member.
- **Prompt:** (paraphrase) As entry 160, second part: HTTP adapters in `packages/adapters` using a base URL passed from configuration, never hardcoded; unit tests with a stubbed HTTP client and contract tests that parse the backend's `docs/api-examples` instead of Pact; one game end to end first, then the others.
- **Result:** `BackendApi` (wraps `package:http`: `/api/v1` routes, the bearer header, `{code, message}` errors to `RemoteFailure`, timeouts and socket errors to `offline`); `HttpAuthGateway`, `HttpProgressSyncGateway` (at most 100 marks per call, `GET /progress` when there is nothing to send, unreadable bests left out) and `HttpLeaderboardReader`; `IMarkMapper` with `HighScoreMarkMapper` and `LevelStarsMarkMapper`; `JsonFileTokenStore`; nine example files copied from the backend into `packages/adapters/test/fixtures/api_examples/` and replayed by `backend_contract_test.dart`. In `main`: `BackendApi.connectedTo` the URL of `--dart-define=HEXA_API_BASE_URL` (default `http://localhost:3000`), a `JsonFileTokenStore`, and per game a `SyncProgressUseCase` with its mark mapper, run by `ProgressSyncingUseCase` after every save and once at launch, Lines first and then Merge and Fit. Android asks for `INTERNET`, and debug builds allow plain HTTP. The layers diagram draws the gateways and the backend use cases as built.
- **Verification:** In `packages/adapters`: `dart format` unchanged, `dart analyze --fatal-infos` no issues, `dart test` 114 tests pass. In `app/`: `flutter analyze` no issues, `flutter test` 45 tests pass. `check_imports.dart` reports no violations. The layers diagram was re-rendered and opened. No test reaches the network, and the gateways were not run against a live backend.
- **Team changes:** None to the code. The member then ran the gateways against the real backend on their computer, which the subagent had not done (entry 162).
- **Lessons or limitations:** Contract tests that replay the backend's own examples catch a renamed field without a running server, but they only prove what the examples show; a live run was still needed to see the server answer as documented.
- *Note (2026-11-27):* the gateways were later run against a local backend; see entry 162.

### 162. A live test of the HTTP gateways against a local backend (2026-11-27, César Reyes)

- **Task:** Check the HTTP gateways of entry 161 against the real backend running on the member's computer, and keep that check in the repository as an opt-in test.
- **Branch / PR:** `feat/http-gateways-cesar-sanchez` (#31)
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Primero sube a la rama del #31 el test live_backend_test.dart que está en el worktree hexablock-game-pr31, cambiando su comentario \"LOCAL ONLY, never committed\" y con su entrada en AI_USAGE" (First push to #31's branch the `live_backend_test.dart` test from the `hexablock-game-pr31` worktree, changing its "LOCAL ONLY, never committed" comment, with its AI_USAGE entry.)
- **Result:** `packages/adapters/test/remote/live_backend_test.dart`: one group, skipped unless `HEXA_LIVE_API` is set, that registers a new player, logs in, refuses a wrong password, syncs two Lines marks and keeps the best, and finds the player in Lines' leaderboard. The base URL comes from `HEXA_API_BASE_URL` (default `http://localhost:3000`). Requirement API-02 now records the live run.
- **Verification:** Earlier on 2026-11-27, with the backend of hexablock-backend PR #15 running locally, `HEXA_LIVE_API=1 dart test test/remote/live_backend_test.dart` passed its 5 tests. Before the commit, in `packages/adapters`: `dart format` unchanged, `dart analyze --fatal-infos` no issues, `dart test` 114 tests pass and the 5 live tests are skipped. The backend was not running at commit time, so the live group was not rerun.
- **Team changes:** The member asked to keep the test in the repository instead of as a local-only file, changing its header comment, and to leave out the Flutter-generated Windows plugin files that changed while running the app.
- **Lessons or limitations:** An opt-in live test is cheap insurance before a demo; it stays skipped in CI because CI has no backend. It depends on the backend's data, so it creates a fresh player each run.

### 163. The member's two stacks joined: saved matches under the backend connection (2026-11-27, César Reyes)

- **Task:** Join the saved-match stack (#26, #27, #29) with the backend-connection stack (#30, #31) in one branch, so the screens for signing in and the leaderboard can be built on both while the teammate who reviews them is away.
- **Branch / PR:** `merge/join-stacks-cesar-sanchez`, stacked on `feat/http-gateways-cesar-sanchez` (#31)
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Después arma la rama A (unir #29 con #31)" (Then build branch A, joining #29 with #31.) The member chose to renumber the backend entries after the saved-match ones and named the branch.
- **Result:** A merge of `refactor/state-owned-updates-cesar-sanchez` into `feat/http-gateways-cesar-sanchez` with five conflicts resolved: `AI_USAGE.md` keeps entries 150 to 159 and renumbers the backend ones to 160 to 162, with a note; `main.dart` keeps both sets of imports, and its wiring, which merged on its own, wraps each game's saving and syncing inside `MatchSavingUseCase`; `docs/requirements.md` takes ARC-03 from the backend side and joins both sides of ARC-04; `layers-diagram.mmd` keeps the saved-match decorators and ports and the backend use cases, and its PNG was re-rendered.
- **Verification:** Format, analyze and tests clean in `domain` (596), `application` (74), `adapters` (152, 5 live tests skipped) and `app` (49); `check_imports.dart` reports no violations in 241 files; the re-rendered `layers-diagram.png` was opened and is complete.
- **Team changes:** The member chose the renumbering and the branch name; nothing else was changed by hand.
- **Lessons or limitations:** Two stacks that each append to `AI_USAGE.md` collide on entry numbers; reserving a number range per stack, or numbering at merge time, would avoid renumbering.

### 164. A failed or broken saved match never stops the game (review of #26) (2026-11-27, César Reyes)

- **Task:** Fix the findings of the member's code review of PR #26 (keeping Lines' and Merge's unfinished match): a failed save hid an accepted move, a save that parses but cannot be rebuilt locked the game, the screens lost the errors of "new game" and of the pause on leaving, plus three nits.
- **Branch / PR:** `merge/join-stacks-cesar-sanchez` (on top of #31, holding #26, #27 and #29)
- **Tool:** Claude Code, `claude-opus-5-5`, as a subagent the member's session launched.
- **Prompt:** "arreglar lo que consideremos mal en los PRs del compañero" (paraphrase: fix what we think is wrong in the teammate's PRs, following the member's reviews; the teammate approved that the member's side fixes them on this branch.)
- **Result:** LIN-13 and MRG-13 now say that a saved game that cannot be rebuilt is forgotten and a new one starts, and that a failed save never stops the game. `MatchSavingUseCase` takes an `ILogger`: when the save or the clear fails it logs "The match could not be kept: ..." and gives back the action's own result; `main` passes it the app's logger. `OpenGameUseCase` clears the save and runs the start when loading or restoring the kept match throws. `LinesScreen` and `MergeScreen` show a snack bar when "new game"/"retry" or the pause on leaving fails. Nits: `JsonFileSavedMatchRepository`'s doc no longer says the screen does not wait on the save; `MergeMatchRecordJsonMapper.moveToJson` throws `ArgumentError` for a direction off the grid instead of writing `-1`; `IRandomSource.at` cites LIN-13/MRG-13 instead of the gitignored notes. `ILogger`'s doc, the README (Decorator and AOP sections, the code sample) and APP-09 in `docs/requirements.md` say so. New tests: three in `match_saving_use_case_test.dart`, two in `open_game_use_case_test.dart`, one in `match_record_json_mappers_test.dart`, two in `lines_screen_test.dart`, one in `merge_screen_test.dart`; each failed before its fix (the screen tests were run against the old screens to check).
- **Verification:** `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `domain` (596), `application` (79), `adapters` (153, 5 live tests skipped); in `app`, `dart format lib test` unchanged, `flutter analyze` no issues, `flutter test` 52 pass; `check_imports.dart` no violations in 241 files (one FOLDERS guideline note that predates this change).
- **Team changes:** Chosen by Claude under the member's delegation (2026-11-27), and approved by the team on 2026-12-01: the names `_keep` and `_restoreKept` (private methods), `_showFailure` (private method in both screens), the test doubles `_FakeFailingSaves`, `_FakeBrokenSaves`, `_FakeForeignDirection` and `_FakeFailingControls`, and the messages "The match could not be kept", "A new game could not start" and "The match could not pause". Judgment calls: `MatchSavingUseCase` logs through `ILogger` although it is a policy decorator and not an aspect, as the review suggested (AOP-01 still holds: no use case's business code logs); `OpenGameUseCase` catches any error from load or restore, not only known ones, since the review's case is a `StateError`/`TypeError` nobody can list ahead; a failed clear while forgetting a broken save still fails the opening (the start's own save would overwrite the file anyway); the in-screen pause and resume buttons still pass the controls' futures straight to Flutter, as the review did not ask about them; no diagram changed, since none draws `ILogger` next to `MatchSavingUseCase`.
- **Lessons or limitations:** A decorator that runs after the domain accepted an action must not turn its own failure into the action's failure, or the screen and the domain drift apart. A widget test of the pause on hiding has to bring the app back to the foreground before it can see a snack bar, because a hidden app draws no frames.

### 165. One level per trimmed id, and a log that names the failing field (review of #27) (2026-11-27, César Reyes)

- **Task:** Fix the findings of the member's code review of PR #27 (the level catalog and the screen tests): ids that differed only in spaces got past the repeated-id check, a malformed record's log never named the field, a test's doc comment documented the wrong class, the README promised a `levelId` the log does not always have, and entry 158 credited #27 with work from #29.
- **Branch / PR:** `merge/join-stacks-cesar-sanchez` (on top of #31, holding #26, #27 and #29)
- **Tool:** Claude Code, `claude-opus-5-5`, as a subagent the member's session launched.
- **Prompt:** "arreglar lo que consideremos mal en los PRs del compañero" (paraphrase: fix what we think is wrong in the teammate's PRs, following the member's reviews; the teammate approved that the member's side fixes them on this branch.)
- **Result:** FIT-17 now says a `levelId` is read without the spaces around it and that a malformed record's reason names the first field that is missing or of the wrong type. `JsonLevelCatalog` builds the `LevelId` from `id.trim()` and logs the trimmed id; a malformed record logs, for example, "its order is missing or not a whole number", checking `levelId`, `order`, `published` and `content` in that order. `save_and_restore_progress_test.dart`'s clock comment is back on `_FakeClock`; the README's AOP section says a record with no id is logged by its position; entry 158 has a dated note. Tests: three new in `json_level_catalog_test.dart` (a field of the wrong type, two ids that differ in spaces kept once and logged) and two updated to the new messages; all five failed before the fix. No requirement status moves.
- **Verification:** In `packages/adapters`: `dart format` unchanged, `dart analyze --fatal-infos` no issues, `dart test` 156 pass (5 live tests skipped); `check_imports.dart` no violations in 241 files. No other package changed.
- **Team changes:** Chosen by Claude under the member's delegation (2026-11-27), and approved by the team on 2026-12-01: the private method `_flawOf`, the order in which it checks the fields, its five messages ("its levelId is missing or empty", "its order is missing or not a whole number", "its published is missing or not true or false", "its content is missing or not an object", "it is not a JSON object"), and the dated note on entry 158 instead of editing it. Judgment calls: the review's first option, trimming the id, over refusing ids with spaces, so a level with a stray space stays playable; only the first failing field is named, not all of them.
- **Lessons or limitations:** A check written on a normalized value (`id.trim().isNotEmpty`) must build the value it then compares from the same normalized form, or the check and the key disagree.

### 166. Each turn records its own lines, the score never drops, and `isKept` says what the phase means (review of #29) (2026-11-27, César Reyes)

- **Task:** Fix the findings of the member's code review of PR #29 (the states make their own updates): `LinesState.clearedNothing` kept the last turn's line count, `addPoints` accepted negative points while the docs said the score only grows, `MatchPhase.canContinue` read as "play can resume" for a lost match, `class-diagram.mmd` lacked `addPoints` on the three states, the Lines scoring tests scored through the streak, and one Merge test compared a default with itself.
- **Branch / PR:** `merge/join-stacks-cesar-sanchez` (on top of #31, holding #26, #27 and #29)
- **Tool:** Claude Code, `claude-opus-5-5`, as a subagent the member's session launched.
- **Prompt:** "arreglar lo que consideremos mal en los PRs del compañero" (paraphrase: fix what we think is wrong in the teammate's PRs, following the member's reviews; the teammate approved that the member's side fixes them on this branch.)
- **Result:** `LinesState.clearedNothing` now also sets the turn's line count to 0, so both ways a turn ends set the count themselves. `addPoints` in `LinesState`, `MergeState` and `FitState` throws `ArgumentError` for negative points, and `IGameState`'s doc says so. `MatchPhase.canContinue` is renamed `isKept`, with a doc that says it does not mean play can resume; `MatchSavingUseCase`, MRG-14's code column, `class-diagram.mmd` and `states.mmd` follow. `class-diagram.mmd` draws `addPoints` on the three states; both PNGs re-rendered. Tests: `lines_scoring_test.dart` builds its states through the constructor (`stateWith` in `lines_helpers.dart` gained `streak` and `lastTurn` parameters with defaults), `merge_state_test.dart`'s "no merges" test now arranges, acts and asserts `isEmpty`, `match_phase_test.dart` follows the rename; new tests: one for `clearedNothing`, one negative-points test each in `lines_state_test.dart`, `merge_state_test.dart` and a new `fit_state_test.dart`; all four failed before the fix. README (the `IGameState` row) and `docs/EXTENSIBILITY.md` step 5 say a negative number is refused. No requirement status moves.
- **Verification:** `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `domain` (600), `application` (79) and `adapters` (156, 5 live tests skipped); in `app`, `dart format lib test` unchanged, `flutter analyze` no issues, `flutter test` 52 pass; `check_imports.dart` no violations in 241 files (one FOLDERS guideline note that predates this change). The re-rendered `states.png` was opened and shows `+isKept bool` on `MatchPhase`; `class-diagram.png` was re-rendered with the same command.
- **Team changes:** Chosen by Claude under the member's delegation (2026-11-27), and approved by the team on 2026-12-01: the name `isKept` for `MatchPhase.canContinue` and the test names that follow it, the new test file `fit_state_test.dart`, and the `streak` and `lastTurn` parameters of the test helper `stateWith`. Judgment calls: for `LinesState`, the review's second option (`clearedNothing` resets the line count) over one `turnEnded(cellsPlaced, lineCount)` method, because the cells are known in `apply` and the lines in `resolve`, two steps of the turn template, so one method would make `LinesRules` carry the cell count between steps; `placed` still has to run first for the cells, as its doc says. `addPoints` throws `ArgumentError` instead of a Dart `assert`, so the check also holds in a release build; this changes the documented contract of the engine interface `IGameState` (allowed under the delegation). The `ArgumentError` check is written in each of the three states, since `IGameState` is an interface with no shared base.
- **Lessons or limitations:** When a state's update comes in two calls, each call that ends the record has to set every field it owns, or the record silently mixes two turns. A boolean named after what a caller may do (`canContinue`) is read as a promise; naming it after what is true (`isKept`) avoids that.

### 167. Account screens: register, sign in, stay signed in and sign out (2026-11-27, César Reyes)

- **Task:** Give the playable local demo provisional screens to register, sign in and sign out, reachable from the home screen, keeping the player signed in after the app closes, syncing every game's progress after a sign-in, and showing the backend's refusals as plain messages; playing stays possible signed out.
- **Branch / PR:** `feat/auth-screens-cesar-sanchez`, on `merge/join-stacks-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a subagent overnight with names and small design choices delegated by the member.
- **Prompt:** "Meta: demo local jugable con registro, inicio de sesión, sincronización y ranking. Interfaz simple y provisional." (Goal: a playable local demo with registration, sign-in, sync and a leaderboard. Simple, provisional interface.) (paraphrase of the rest) Branch B: screens for register, sign in and sign out from the home screen; sign-out only clears the token; sync after a sign-in; plain error messages; screens import only adapters; missing use cases go in the application layer.
- **Result:** In `packages/application`: the port `IPlayerNameStore`, the input `CurrentSession`, the use cases `ReadSessionUseCase` (the username of the player whose token is kept, as an `Optional<String>`) and `SignOutUseCase` (forgets the token and the name; the backend has no logout route), and the decorator `SignInSyncingUseCase<TRequest>`, which follows a successful login or registration with every game's sync; `LoginUseCase` and `RegisterPlayerUseCase` now also keep the username. In `packages/adapters`: `JsonFilePlayerNameStore` (`auth/player.json` beside the token) and `AccountPresenter` with `IAccountView` and `AccountViewModel`, which turns each `RemoteFailure` into a plain message (offline, wrong email or password, email registered, username taken, weak password, invalid email or username, server failure). In `app/`: `AccountScreen` (email, password and, for a new account, username; or "Signed in as …" and "Sign out") and the home screen's `AccountButton`, which shows the username or "Sign in"; `HomeScreen` and `HexaBlockApp` take the app-bar buttons from `main`, which wires the use cases with the logging aspect. API-01 and APP-01 in `docs/requirements.md`, the README's status line and layer table, and the layers diagram (re-rendered) were updated.
- **Verification:** In `packages/application`: `dart format` unchanged, `dart analyze --fatal-infos` no issues, `dart test` 85 tests pass. In `packages/adapters`: format unchanged, analyze no issues, `dart test` 167 pass and 5 live tests skipped. In `app/`: `dart format lib test` unchanged, `flutter analyze` no issues, `flutter test` 57 pass. `check_imports.dart`: no violations in 252 files. The re-rendered `layers-diagram.png` was opened and is complete. The screens were not run against a live backend in this session.
- **Team changes:** Chosen by Claude under the member's delegation (2026-11-27), and approved by the team on 2026-12-01: `IPlayerNameStore`, `CurrentSession`, `ReadSessionUseCase`, `SignOutUseCase`, `SignInSyncingUseCase`, `JsonFilePlayerNameStore`, `AccountPresenter`, `IAccountView`, `AccountViewModel`, `AccountScreen`, `AccountButton`, the parameters `HomeScreen.actions` and `HexaBlockApp.homeActions`, the folder `packages/adapters/lib/presenters/account/` and the file `auth/player.json`. Also chosen under that delegation: keeping the username in a port of its own beside `ITokenStore` instead of changing that port; a kept token with no kept name reads as signed out; the player-facing texts of the messages.
- **Lessons or limitations:** The progress on the device is not per player: whoever signs in next gets the device's bests synced to their account. The token's expiry is not checked on the device; an expired token shows the player as signed in until the next sync, which the backend refuses, forgets the token, and the menu then says "Sign in". The account widget tests share one test file with the screen's.

### 168. Leaderboard screen: each game's ranking, and each Fit level's (2026-11-28, César Reyes)

- **Task:** Give the playable local demo a provisional leaderboard screen, reachable from the home screen: the player picks a game, and a level for Fit, and sees each row's position, username and best play, with the signed-in player's row highlighted.
- **Branch / PR:** `feat/leaderboard-screen-cesar-sanchez`, on `feat/auth-screens-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a subagent overnight with names and small design choices delegated by the member.
- **Prompt:** "Meta: demo local jugable con registro, inicio de sesión, sincronización y ranking. Interfaz simple y provisional." (Goal: a playable local demo with registration, sign-in, sync and a leaderboard. Simple, provisional interface.) (paraphrase of the rest) Branch C: a ranking screen; pick a game, for Fit pick a level; show rank, username and score or mark; highlight the signed-in player; reachable from the home screen.
- **Result:** In `packages/adapters/lib/presenters/leaderboard/`: `LeaderboardPresenter` with `ILeaderboardView`, `LeaderboardViewModel` and `LeaderboardRowView`; `RankedGame`, one per game, carrying its title, id, `ReadLeaderboardUseCase`, label and levels (none for Lines and Merge, so they get one "Overall" ranking); `IResultLabel` (Strategy) with `HighScoreResultLabel` ("900 points") and `LevelStarsResultLabel` ("3 stars, 0:40"). The presenter marks the row whose username is the one `ReadSessionUseCase` reads, and shows "No scores yet." or a plain message when the server cannot be reached. In `app/`: `LeaderboardScreen` (a game dropdown, a level dropdown when the game has levels, a reload button and the rows, the player's row selected and marked "(you)") and the home screen's `LeaderboardButton`; `main` builds one `HttpLeaderboardReader` per game with its mark mapper, logged, and lists Fit's levels through `ListLevelsUseCase`. API-03 and APP-01 in `docs/requirements.md`, the README's status line and layer table, and the layers diagram (re-rendered) were updated.
- **Verification:** In `packages/adapters`: `dart format` unchanged, `dart analyze --fatal-infos` no issues, `dart test` 175 pass and 5 live tests skipped. In `packages/application` (unchanged here): `dart test` 85 pass. In `app/`: `dart format lib test` unchanged, `flutter analyze` no issues, `flutter test` 63 pass; `flutter build windows --debug` built `hexablock.exe`. `check_imports.dart`: no violations in 262 files. The re-rendered `layers-diagram.png` was opened and is complete. The screen was not run against a live backend in this session.
- **Team changes:** Chosen by Claude under the member's delegation (2026-11-27), and approved by the team on 2026-12-01: `LeaderboardPresenter`, `ILeaderboardView`, `LeaderboardViewModel`, `LeaderboardRowView`, `RankedGame`, `IResultLabel`, `HighScoreResultLabel`, `LevelStarsResultLabel`, `LeaderboardScreen`, `LeaderboardButton`, the folder `packages/adapters/lib/presenters/leaderboard/`, and the presenter's methods `open`, `chooseGame` and `chooseBoard`. Also chosen under that delegation: the texts of the marks and messages, "Level n" labels in the catalog's order, and 20 rows per ranking (the use case's default).
- **Lessons or limitations:** The signed-in player is recognized by username, which the backend keeps unique; a player outside the first 20 rows is not shown. Fit's level list comes from the bundled catalog, so a level the backend has and the app does not is not offered. The leaderboard button's widget test shares the screen's test file.

### 169. Entries 160 to 168 credited to the member who wrote them (2026-12-01, César Sánchez)

- **Task:** Fix the attribution the teammate's audit of PRs #26 to #34 found (I-19): entries 160 to 171 named César Sánchez although César Reyes's sessions wrote them, still carried "draft" and "to confirm on review" markers, and skipped the numbers 167 to 169.
- **Branch / PR:** `docs/ai-usage-cleanup-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "I approve the docs issues named first" (2026-12-01, approving the audit's documentation issues); then "Done, you can now do all up until step 6, as to say, stop before entering 6. Any name choosing do yourself for the moment and give a list of all of them for me to see".
- **Result:** The headings of entries 160 to 168 credit César Reyes; the "Draft written by Claude…" sentences and the "(draft)" labels are gone, and "to confirm on review" became "approved by the team on 2026-12-01", keeping every name his sessions chose (`isKept` among them); entries 170 and 171 are now 167 and 168, with a dated note under entry 160. In `## Tools`, the Claude Code row and the subagents row name César Reyes for those entries, and the subagents row adds `claude-opus-5-5`, the model his subagents ran.
- **Verification:** Documentation only. The diff touches only entries 160 to 171, the two Tools rows and the date; a search finds no "Draft written by Claude" left, no "(draft)" in those entries, and no other document citing entry 170 or 171.
- **Team changes:** None; the member approved the fix before it was written.
- **Lessons or limitations:** An entry's heading has to name the member whose session ran, even when another member's session wrote the commit later; the subagent that drafted entries 160 to 168 named the member who had asked for the overnight run.

### 170. gentle-ai dropped; four checks before every pull request (2026-12-01, César Sánchez)

- **Task:** Stop using gentle-ai, whose per-commit reviews had approved commits in which the pull-request reviews of #26, #27 and #29 later found real bugs, keep the ODD way of working without it, and write down which checks run before a pull request opens.
- **Branch / PR:** `docs/ai-usage-cleanup-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Okay begin from the checklist, drop gentle and stop there, I'll inform when all PRs are merged"; for the rule, the member answered four questions (which checks, when, what to do with findings, what an agent other than Claude Code does) and approved the draft: "Oh, yeah then I approve". The team agreed to it the same day.
- **Result:** On the member's computer only (gitignored files): `.claude/CLAUDE.md` went from 85 KB to 6 KB (Engram rules, ODD, subagents on Sonnet at medium effort, safety rules); gentle-ai's hooks, its review agents, its skill registry (`.atl/`) and three of its skills were deleted, with a local backup. In the repository: a new `AGENTS.md` section, "Before opening a pull request", with the four checks (`verifier`, `extensibility-reviewer`, the Clean Architecture check, and `/code-review high` or an equivalent bug review) and what to do with their findings; this file's Tools row for gentle-ai now says it was used until 2026-12-01, the Reviewers row names the four checks, and rule 5 calls ODD a personal Claude Code setup; the README's AI Usage section no longer names gentle-ai; `hexa-readme-structure` no longer attributes the generic commit skills to gentle-ai; `.gitignore` drops gentle-ai's comment and the four paths that no longer exist. The mentions of gentle-ai inside earlier entries stay, because they are history.
- **Verification:** Documentation only. `git check-ignore` still ignores `.claude/CLAUDE.md`, `.claude/settings.json` and the local agents after the `.gitignore` change; `git status` shows no new untracked file; a search finds gentle-ai only in earlier entries and in this entry.
- **Team changes:** The member chose the four checks, that they run before the pull request opens, that blockers are fixed and other findings listed with their reason, and that other agents read the agent and skill files; the member kept the section out of the skills table after Claude explained it would point back to the same file.
- **Lessons or limitations:** A per-commit review that sees one commit at a time can approve code whose bug only shows across the pull request; running the reviews on the whole diff before the pull request opens is the replacement. The `docs/odd-in-ai-usage` branch on GitHub, which described ODD as a gentle-ai setup, was left as is: it has no pull request and was never merged.

### 171. A missing token is an `Optional`, not `isPresent` (2026-12-01, César Sánchez)

- **Task:** Remove `AccessToken.none` and `isPresent` (AGENTS.md rule 7): the token store's `read` gives back an `Optional<AccessToken>`, and the use cases that read it use `fold` (post-merge checklist step 5.1, the audit's rule-7 finding).
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with a `claude-sonnet-5-5` subagent writing the change.
- **Prompt:** "use the optional yeah, if it would break dependency rule then just make on in that layer" (the member's answer when asked whether the application layer could use the domain's `Optional`).
- **Result:** `ITokenStore.read` answers `Optional<AccessToken>`; `AccessToken` lost `none`, its private constructor and `isPresent`, so a token always has a value; `JsonFileTokenStore` answers `Optional.none()` for a missing, broken or empty file and `Optional.of(token)` otherwise; `ReadSessionUseCase` and `SyncProgressUseCase` use `fold` (`SyncProgressUseCase` moved the signed-in steps to a private `_syncAs`). No new type: the application layer already depends on the domain, so it imports the domain's `Optional`. Behavior is unchanged: no token still means nobody signed in and `NOT_SIGNED_IN`. The tests read the kept token through `FakeTokenStore.keptValue`.
- **Verification:** The changed tests failed to compile before the change (RED). Then, in `packages/application` and `packages/adapters`: `dart format`, `dart analyze --fatal-infos` and `dart test` pass (89 and 179 tests); in `app/`: `dart format`, `flutter analyze` and `flutter test` pass (66 tests); the import checker reports no violations.
- **Team changes:** None; the member decided the design before it was written.
- **Lessons or limitations:** A Special Case that stands for "absent" (`AccessToken.none` with `isPresent`) was a nullable under another name; the domain's `Optional` already modeled it, and the layer rule allowed the import.

### 172. Audit fixes for the sync, the stores and the presenters (2026-12-01, César Sánchez)

- **Task:** Fix the audit findings I-02 to I-10 (post-merge checklist steps 5.2 to 5.9) and one finding of the code review run for entry 170's session: `ProgressSyncingUseCase` made a move that ends a match wait for the HTTP sync, up to about 20 seconds.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with a `claude-sonnet-5-5` subagent writing the change.
- **Prompt:** "Done, you can now do all up until step 6, as to say, stop before entering 6. Any name choosing do yourself for the moment and give a list of all of them for me to see"
- **Result:** The token and username stores' `clear()` no longer fails on a file already gone (three launch syncs can clear at once), and their `read()` treats an unreadable file as nothing kept; the launch syncs in `main` log a failure instead of leaving an uncaught error (I-02, I-06). `MatchSavingUseCase` now sits inside `ProgressSavingUseCase` for Lines' move and Merge's move, undo and redo, so keeping the match does not wait behind the progress save (I-04). `ProgressSyncingUseCase` starts the sync once the local save is done without waiting for it and logs its failure, and `SignInSyncingUseCase` logs a sync that throws instead of failing a sign-in that succeeded; both take an `ILogger` (I-05 and the code-review finding). `AccountPresenter` and `LeaderboardPresenter` end an action that throws as a non-busy view with a plain message (I-08). `SyncProgressUseCase` forgets a refused token only when the token kept is still the one it sent, compared by value (I-07). `JsonFileProgressRepository` queues each game's loads and saves, as `JsonFileSavedMatchRepository` does (I-03). `OpenGameUseCase` logs and goes on when forgetting a broken save fails, so a new match still starts, and takes an `ILogger` for it (I-10). `BackendApi` has one deadline for a whole call, body included (I-09). The README and `docs/requirements.md` (API-01, API-02) say the sync is not waited for; no requirement status moved and no diagram changed.
- **Verification:** Each new test was run against the old code where it compiled: the name store's concurrent clear and undecodable file, the token store's undecodable file, the progress repository's overlapping saves and load after save, the three account presenter tests, the two leaderboard presenter tests, the backend deadline test and the newer-token test failed; the tests of the changed constructors (`ProgressSyncingUseCase`, `SignInSyncingUseCase`, `OpenGameUseCase`) could not compile against the old ones. After the change, in `packages/application` and `packages/adapters`: `dart format --output=none --set-exit-if-changed .`, `dart analyze --fatal-infos` and `dart test` pass (95 and 194 tests, 5 live-backend tests skipped); in `app/`: `dart format`, `flutter analyze` and `flutter test` pass (66 tests); the import checker reports no violations in 262 Dart files.
- **Team changes:** The member delegated the names and asked for the list; they are below, approved by the team on 2026-12-11. The new names: a second `ILogger` parameter on `ProgressSyncingUseCase`, `SignInSyncingUseCase` and `OpenGameUseCase` (last in the constructor); private methods `_syncWithoutFailing` (both syncing decorators), `_forgetIfStill` (`SyncProgressUseCase`), `_forgetBrokenSave` (`OpenGameUseCase`), `_guarded` and the message "Something went wrong. Try again." (`AccountPresenter`), `_unreadable` (`LeaderboardPresenter`, the existing text "The ranking could not be read. Try again later."), `_afterPending` and `_pending` (`JsonFileProgressRepository`) and `_exchange` (`BackendApi`); and in the tests `FakeProgressSyncGateway.onSync` and the doubles `_FakeSlowSync`, `_FakeThrowingSync`, `_FakeProgressSave`, `_FakeFailingUseCase` and `_FakeFailingRead`.
- **Lessons or limitations:** A decorator that follows a save with a network call must say whether it waits for it: `ProgressSyncingUseCase` waited by default, and the wait only showed at a match's end. The token comparison reads then clears, so it is not atomic; a new port method would be needed to close the remaining window, and was not added.
- *Note (2026-12-01):* the logger this entry gave `OpenGameUseCase` made the README's "Business code contains no logger call" false; entry 180 took it out again and stated which classes may log.
- *Note (2026-12-11):* since this entry, entry 192 renamed `ProgressSyncingUseCase` to `SyncProgressAfterSaveUseCase` and `SignInSyncingUseCase` to `SyncProgressAfterSignInUseCase`; `_forgetIfStill` and `_FakeProgressSave` are no longer in the code.

### 173. Audit fixes for the mappers, the sign-in, the screens and the backend tests (2026-12-01, César Sánchez)

- **Task:** Fix the audit findings I-11 to I-18 (post-merge checklist steps 5.10 to 5.13) and three findings of the code review run for entry 170's session (S23 to S25): the Fit screen's clock raising an error every second when a level fails to start, its `setState` after the screen closed, and `stageFrom` not trimming a level id as the catalog does (FIT-17).
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with a `claude-sonnet-5-5` subagent writing the change.
- **Prompt:** "Done, you can now do all up until step 6, as to say, stop before entering 6. Any name choosing do yourself for the moment and give a list of all of them for me to see"
- **Result:** The mark mappers refuse impossible values: a negative score, stars or time in `fromMetrics`, a play with no level in Fit's `toMark`; `LevelStarsResultLabel` writes a negative time as 0:00 (I-13). `LoginUseCase` and `RegisterPlayerUseCase` keep the token and the name through `SignInKeeper`, which puts the old token back when the name cannot be kept; the account screen clears the password after a sign-in and turns off autocorrect and suggestions on it (I-12, I-11). The Lines and Merge screens tell the player when play, pause, resume, undo or redo fails, instead of an uncaught error; `AccountButton` shortens a long username; `LinesState.placed`'s comment names both calls that finish a turn; `FakeState.addPoints` refuses negative points like the real states (I-14). Tests: Merge's new-game failure, AAA markers and no `print` in the live-backend test, a `// Rule:` line on the backend-connection tests that lacked one, a save arriving during the sync, malformed answers of the auth gateway and the leaderboard reader, and a batch failing partway (I-15 to I-18). `FitScreen` stops its clock when the level failed to start and starts it again on restart, and no longer calls `setState` after it closed; `stageFrom` trims the id. `docs/specs/fit.md` (FIT-17) and `docs/requirements.md` (API-01) say so; no status moved.
- **Verification:** Each fix's new test was run against the old code and failed: the mappers, the label, the two use cases, the account screen's password and field flags, the ellipsis, the Lines and Merge failure messages, the Fit clock and `setState` tests and `stageFrom`; the Merge new-game test and the added backend cases describe behavior that already worked, so they passed from the start. After the change, in `packages/domain`, `packages/application` and `packages/adapters`: `dart format --output=none --set-exit-if-changed .`, `dart analyze --fatal-infos` and `dart test` pass; in `app/`: `dart format`, `flutter analyze` and `flutter test` pass; the import checker reports no violations.
- **Team changes:** The member delegated the names and asked for the list; they are below, approved by the team on 2026-12-11. `SignInKeeper` (file `sign_in_keeper.dart`, in `use_cases`); the private method `_guard` (Lines and Merge screens) and its texts "The piece could not be placed", "The slide could not be played", "The slide could not be taken back", "The slide could not be played again", "The match could not resume"; `_startClock` (`FitScreen`); the error texts of the mappers; and in the tests `_FakeNameStoreThatFails`, `_FakeFailingMoveControls` (Lines and Merge), `_openFailingScreen`, `_FakeLateControls`, `_unchanged`, `_moveLimit` (Merge), `_FakeCountingView.last` and `malformed_answers_test.dart`.
- **Lessons or limitations:** A label that cannot refuse its input clamps it, while a mapper reading the backend's data refuses it: the first only draws, the second decides what the progress holds.
- *Note (2026-12-11):* since this entry, `SignInKeeper` became the `IUserContext` port, kept by `StoredUserContext` (entry 234); `_startClock` left `FitScreen` with the fixes of entry 215; `malformed_answers_test.dart` is no longer in the code.

### 174. Documentation brought up to date with the code after the audit (2026-12-01, César Sánchez)

- **Task:** Fix the audit findings I-20 to I-23 (post-merge checklist step 5.14 and 5.15): README and `docs/requirements.md` claims the code had outgrown, the AI-assisted share frozen at 2026-11-05, the table of AI mistakes, and `HANDOFF.md`.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with a `claude-sonnet-5-5` subagent writing the change.
- **Prompt:** "Done, you can now do all up until step 6, as to say, stop before entering 6. Any name choosing do yourself for the moment and give a list of all of them for me to see"
- **Result:** The README no longer says the sign-in screen is not built (the account screen registers, signs in and signs out), counts five use case decorators instead of three (adding `ProgressSyncingUseCase` and `SignInSyncingUseCase`), lists the saved-match repository, the record mappers and the HTTP gateways among the adapters instead of "pending: per-variant state serialization", adds the network classes and three Strategy interfaces to the pattern table and keeps only the analytics adapter as planned, and names the `merge/…` branch prefix. `docs/requirements.md`: ARC-04's table row has its three columns again; ARC-03, ARC-04, PAT-06, PAT-15, TST-05 and AOP-01 name what the code now holds (no status moved: ARC-04 keeps waiting for Sort's mappers and presenters, TST-05 for Sort). `HomeScreen`'s comment names both buttons it receives. `AI_USAGE.md`'s AI-assisted share is recomputed from git as of 2026-12-01 (54,679 of 54,679 added Dart lines under `lib/` and `test/`), and "Incorrect or suboptimal results" has rows for entries 164 to 166 and 169 to 173. `HANDOFF.md` says it is historical: only its section 3, Fit's agreed level format, is still cited by code and tests.
- **Verification:** Each README and requirements claim was checked against the code with a search or a read (`main.dart`, the use cases' doc comments, the adapters' folders, `saved_match_end_to_end_test.dart`); the requirements tables have the same number of columns in every row; the share was computed with the `git log --numstat` command in the critical evaluation. Documentation only, except one doc comment in `home_screen.dart`.
- **Team changes:** None; the team confirmed it on 2026-12-11.
- **Lessons or limitations:** A claim like "three decorators" or "not built yet" outlives the commit that made it false unless the commit that adds the fifth decorator or the screen searches the README for the old count. The share counts commits that carry the Claude trailer, so it stays at 100 % while every member works with Claude Code; it measures assistance, not authorship.

### 175. A Fit level pauses when the player leaves it, and the pre-PR bug review runs at medium (2026-12-01, César Sánchez)

- **Task:** Settle the code review's open question on Fit (time spent with the app hidden counted toward a level's time and its stars) and lower the bug review that `AGENTS.md` asks for before a pull request from high to medium effort, for its cost.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Change to code review medium, high is a bit too expensive on opus high. I saw on the checklist a decision pending, background does not count for time, that's unfair in my opinion."
- **Result:** FIT-11 in `docs/specs/fit.md` now says that leaving the level's screen or hiding the app pauses the level, so time spent away never counts; `FitScreen` wraps its body in `PauseOnLeave`, as the Lines and Merge screens do, and a pause that fails is shown to the player ("The level could not pause"). `PauseOnLeave`'s doc cites FIT-11. `AGENTS.md`'s "Before opening a pull request" names `/code-review medium` instead of `high`.
- **Verification:** `should_pause_the_level_when_the_app_is_hidden` was written first and failed (no resume button after hiding the app); with the change it passes. In `app/`: `dart format` unchanged, `flutter analyze` no issues, `flutter test` 79 pass.
- **Team changes:** The member decided the rule ("background does not count for time") and the review level. The team had agreed the rule's text with `/code-review high` the same day; the team confirmed the change to medium on 2026-12-11.
- **Lessons or limitations:** A rule about time is only as good as what stops the clock: the Lines and Merge screens paused on leaving because they keep a match, and Fit, which keeps none, had been left out.

### 176. Fixes for the problems the code review found in the earlier fixes (2026-12-01, César Sánchez)

- **Task:** The code review at medium effort of this branch found three important regressions that the branch's own earlier fixes had introduced and four smaller problems (S27 to S33 in the task document). They are: a background sync could overwrite a best saved while it ran; the match was kept before the progress save, so a failing progress save left a match already forgotten; a sync could forget a token that a new sign-in had just kept; and, smaller, Fit's play, undo, redo, pause and resume showed no failure message, a failed restore of the old token hid the first error in `SignInKeeper.keep`, a Fit best with no level made `toMark` throw out of the sync, and the account and leaderboard presenters swallowed their errors without a log.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with a `claude-sonnet-5-5` subagent writing the change.
- **Prompt:** The member chose, in a question, "Atomic update", "Back to the old order" and "Atomic compare-and-clear" for the three important findings, and all four smaller items ("Fit failure messages", "Keep the first error", "Skip level-less bests", "Log presenter errors").
- **Result:** `IProgressRepository` gains `update(gameId, change)`, which loads, changes and saves as one unit: `JsonFileProgressRepository` runs it inside its per-game queue, and `SaveProgressUseCase` and `SyncProgressUseCase` use it, so neither overwrites the other; an update that changes nothing saves nothing. `ITokenStore` gains `forget(token)`, which `JsonFileTokenStore` serializes with its other operations (a pending-future queue) and `SyncProgressUseCase` uses in place of its read-compare-clear. `main` puts `MatchSavingUseCase` outside `ProgressSavingUseCase` again for the moves, undos and redos of Lines and Merge. `FitScreen` guards its five actions with a private `_guard`; `SignInKeeper` rethrows the original error when restoring also fails; `HttpProgressSyncGateway` leaves out a best its mapper cannot write; the two presenters log through an `ILogger`.
- **Verification:** Each test was written first. Failing before the change: the sync merge that overlapped a save lost the new Fit level's best (expected 2, got 0), the keeper rethrew the restore failure, the gateway threw `ArgumentError` for the best with no level, and the Fit screen showed no message for a failing play. The new `forget` tests, the order test and the logging tests pin behavior added or restored. `SaveProgressUseCase`'s test of a worse play now expects one save, not two, since an update that changes nothing writes nothing. Packages: `dart format`, `dart analyze --fatal-infos` and `dart test` pass in `packages/application` and `packages/adapters`; in `app/`, `dart format`, `flutter analyze` and `flutter test` (80) pass; the import checker finds no violation.
- **Team changes:** Names chosen under the member's delegation, approved by the team on 2026-12-11: `IProgressRepository.update` with its `change` parameter; `ITokenStore.forget`; `_guard` and its `what`/`action` parameters in `FitScreen`; the `logger` constructor parameter of `AccountPresenter` and `LeaderboardPresenter`; the private `_read`, `_write`, `_keep`, `_clear`, `_pending` and `_afterPending` of the two JSON stores; `SignInKeeper._restore`; `HttpProgressSyncGateway._writable`; the tests `should_keep_a_best_saved_meanwhile_when_the_merge_overlaps_a_save`, `should_leave_the_kept_match_in_place_when_the_progress_save_fails` (replacing `should_keep_the_match_first_when_it_runs_inside_the_progress_save`), `should_show_a_message_when_placing_a_piece_fails` and the others in the diff; the doubles `_FakeSlowLoadRepository`, `_FakeFailingProgressSave`, `_FakeTokenStoreThatBreaksAfterOneKeep`, `_FakeFailingPlayControls` and `_FakeLogger`; the log texts "The account action failed", "The levels could not be read" and "The ranking could not be read"; and the failure texts of the Fit screen ("The piece could not be placed", "...taken back", "...placed again", "The level could not pause", "The level could not resume").
- **Lessons or limitations:** A fix that moved work into the background without making the shared write atomic created a new race: moving the sync out of the move's path was right, but it then needed a single load-change-save step to be safe.
- *Note (2026-12-01):* a last `/code-review medium` of this entry's commit found that `HttpProgressSyncGateway._writable` modeled "a mark or nothing" as a zero-or-one list (AGENTS.md rule 7) and that `AccountPresenter` logged the full text of an error that could carry an email or a token; the gateway now returns an `Optional` and the presenter logs only the error's kind (`account_presenter_test.dart` checks the text is left out). In `packages/adapters`: `dart format` unchanged, `dart analyze` no issues, `dart test` 212 pass, 5 skipped. Its other findings were taken to the member.
- *Note (2026-12-11):* since this entry, `ITokenStore.forget` became `forgetIfKept` (entry 181) and `SignInKeeper` became `IUserContext` (entry 234); `HttpProgressSyncGateway._writable`, `_FakeFailingProgressSave` and the test `should_leave_the_kept_match_in_place_when_the_progress_save_fails` are no longer in the code.

### 177. A best left out of the sync and a token that cannot come back are logged (2026-12-01, César Sánchez)

- **Task:** Two findings of the last `/code-review medium` of entry 176's commit: `HttpProgressSyncGateway` left out a best its mapper refused with no trace, and `SignInKeeper` dropped the failure of putting the previous token back with no trace.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "do 2 and 3, explain 1"
- **Result:** `HttpProgressSyncGateway` takes an `ILogger` and logs "A best was left out of the sync: …" with the mapper's reason. `SignInKeeper` takes an `ILogger` and logs "The token kept before could not come back: …" with the error's kind only, never its text. `LoginUseCase` and `RegisterPlayerUseCase` now receive the keeper instead of building it from the two stores, so they ask only for what they use (AGENTS.md rule 8) and `main` builds one keeper with the app's logger. Tests: the gateway's level-less test and the keeper's failed-restore test also check the log; every construction in the tests passes a fake logger or a keeper.
- **Verification:** `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `application` (101) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass; the import checker reports no violations.
- **Team changes:** The member chose to fix these two and asked for an explanation of the third finding (a failed progress save after a win leaves the saved match one move behind) before deciding on it. Under the member's delegation, approved by the team on 2026-12-11: the `ILogger` parameters on `HttpProgressSyncGateway` and `SignInKeeper`, the `SignInKeeper` parameter replacing the two stores on `LoginUseCase` and `RegisterPlayerUseCase`, and the two log texts.
- **Lessons or limitations:** A helper a use case builds for itself cannot be given the app's logger; passing it in from `main` is what made the log possible, and it also removed two parameters the use cases only handed on.
- *Note (2026-12-11):* since this entry, `SignInKeeper` became `IUserContext` (entry 234), and entry 192 renamed `LoginUseCase` to `LogInUseCase`.

### 178. A best that cannot be saved is retried silently every 10 seconds (2026-12-01, César Sánchez)

- **Task:** The third finding of entry 177's review: a game ends but its best cannot be written (for example "No space left on device"), so the failing save reached the caller and the match stayed one move behind. The member chose an automatic retry over the two options offered.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with a `claude-sonnet-5-5` subagent writing the change.
- **Prompt:** "I like the auto-retry, but how does it affect the app layer, and does any of this affect the leaderboard?" and "10 seconds, and silent."
- **Result:** `RetryingSaveUseCase` keeps the results a game could not save, saves them oldest first at each run, logs only the kind of a failure and never throws; runs are serialized so a timer retry and a new result never drain the list together. `SavePendingProgressUseCase` is the request that runs the retry. `ProgressSavingUseCase` now takes a save that answers `Optional<Progress>`. `main` builds one retrying save per game over the save that already includes the sync, so a retry that works also reaches the leaderboard, and runs the three retries every 10 seconds and when the app resumes. Pending bests live in memory only. `MatchSavingUseCase` is unchanged: since the save no longer throws, the match is kept or cleared as the specs say.
- **Verification:** `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `application` (109) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass; the import checker reports no violations. The new tests were written together with the code, so there is no recorded failing run before it.
- **Team changes:** The member chose silent, every 10 seconds, and the retry over options A and B. The names `RetryingSaveUseCase`, `SavePendingProgressUseCase` and `savePending` were placeholders; the team approved the last two on 2026-12-11.
- **Lessons or limitations:** A use case that changes the output type of what it wraps is not a decorator; saying so in its comment kept the Decorator entry honest.
- *Note (2026-12-01):* on review of the subagent's change, the parent session left the 10-second retry out of `LoggedUseCase` (it would have logged three lines every 10 seconds; a failed retry is already logged by `RetryingSaveUseCase`), named it with `ReadElapsedUseCase` as the use cases AOP-01 and the README leave unwrapped, and dropped an unused variable kept only to hold the lifecycle listener, which the app's binding already keeps. `flutter analyze` no issues, `flutter test` 80 pass, `dart test` in `application` 109 pass.
- *Note (2026-12-11):* `RetryingSaveUseCase` became `RetryingProgressSaveUseCase` in entry 181 and `RetryProgressSaveUseCase` in entry 192.

### 179. The silent retry never stalls, gives up after five minutes, and runs when the app is hidden (2026-12-01, César Sánchez)

- **Task:** Fix what a `/code-review medium` of entries 177 and 178 found: one result that always failed (a corrupt progress file) held back every later best and was retried forever; nothing retried when the app went to the background, the last moment a phone surely lets it run; `RetryingSaveUseCase` also caught `Error`s, which are bugs, and gave back nothing after a partial save; the sync gateway logged a refused best's error text; a test double used a nullable field (AGENTS.md rule 7); and two README sentences had become false or broken.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "10 seconds, and silent." (the member's decision this change completes); the fixes follow the review's findings.
- **Result:** `RetryingSaveUseCase` tries every pending result on each run, so one that keeps failing no longer blocks the others; after `maxAttempts` (30, five minutes at one try every 10 seconds) a result is given up with a log line; only an `Exception` is retried, and an `Error` goes through; it gives back the last progress saved even when a later result fails. `main` also retries when the app is hidden. The gateway logs a fixed sentence with the error's kind only. The test double's hold is a non-null, already completed `Completer`. The README says the progress save never fails the move, so the match is kept or forgotten as LIN-13 and MRG-13/14 say; its AOP sentence about `StartLevelUseCase` reads whole again; README and APP-09 name the hidden trigger and the give-up.
- **Verification:** four new tests (a later result saved while an earlier one keeps failing, the give-up after the most attempts, an `Error` let through, the progress given back after a partial save); they were written against the old code's behavior but their failing run was not recorded. `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `application` (113) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass.
- **Team changes:** Chosen under the member's delegation, approved by the team on 2026-12-11: `maxAttempts` and its value 30, the private `_Unsaved`, and the texts "A best was given up after 30 failed saves: …" and "A best was left out of the sync: its mapper refused it (…)".
- **Lessons or limitations:** A retry list needs a way out: without a limit, a failure that cannot pass turns a fix for rare full disks into a silent, permanent loss of every later best.

### 180. Business code logs nothing: only failure-policy classes and edge adapters log what they absorb (2026-12-01, César Sánchez)

- **Task:** The member asked why `ILogger` had become a constructor parameter of several classes, whether that is allowed and whether it keeps SOLID and Clean Architecture. Checking found that entry 172 made the README's "Business code contains no logger call" false: `OpenGameUseCase`, a business use case, logged a broken save it could not clear.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Is that allowed per the project? and is that the cleanest way that does not break SOLID or Clean?", then "And the other use cases use the loggerUseCase? is this SRP?" and "do it".
- **Result:** `OpenGameUseCase` no longer takes a logger: when a broken save cannot be cleared it still starts the new match, whose own save replaces the broken file (a failure of that save is logged by `MatchSavingUseCase`). `main` stops passing it the logger. The README's AOP section, `ILogger`'s doc and AOP-01 state the rule the code now follows: the aspect traces every use case's calls; beyond it, only failure-policy classes (`MatchSavingUseCase`, `ProgressSyncingUseCase`, `SignInSyncingUseCase`, `RetryingSaveUseCase`, `SignInKeeper`) and adapters at the edge (`JsonLevelCatalog`, `HttpProgressSyncGateway`, the account and leaderboard presenters) log, each only a failure it absorbs on purpose; business code never logs.
- **Verification:** `should_start_a_new_match_when_forgetting_the_broken_save_fails` still passes without its log assertion. `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `application` (113) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass.
- **Team changes:** The member chose this option (keep the logger where a failure is absorbed, reword the docs, take it out of the business use case) over moving every log out through result types.
- **Lessons or limitations:** A port passed into a class keeps the layers clean but not the design: whether a class may log depends on its job, and a business use case that logs has two reasons to change.

### 181. Two names made clearer: `RetryingProgressSaveUseCase` and `ITokenStore.forgetIfKept` (2026-12-01, César Sánchez)

- **Task:** The member's review of the names chosen under the delegation in entries 171 to 180.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "two suggestions approved" (Claude had proposed the two renames, keeping the other names).
- **Result:** `RetryingSaveUseCase` is now `RetryingProgressSaveUseCase` (with its file and test file), since the app has two kinds of save and this one is only for progress, and its name now matches `SavePendingProgressUseCase`. `ITokenStore.forget(token)` is now `forgetIfKept(token)`, since the port also has `clear()`, which forgets unconditionally. Code, tests, the README and `docs/requirements.md` follow; entries 176 to 179 keep the names they were written with.
- **Verification:** no old name left (`git grep`). `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `application` (113) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass; the import checker reports no violations in 265 files.
- **Team changes:** The member approved both renames and kept every other name chosen under the delegation.
- **Lessons or limitations:** A name that leaves out the condition (`forget` beside `clear`) or the object (`Save` where two kinds exist) is the first thing a reviewer stops at.

### 182. A bug in a save no longer blocks the retry, and no log carries an error's text (2026-12-01, César Sánchez)

- **Task:** The pre-push checks AGENTS.md asks for: a `/code-review medium` of everything since the last full review (`5a955e5..4314ded`) and the extensibility review of the whole diff. The bug review found that an `Error` (a bug) in one save left its result first in `RetryingProgressSaveUseCase`'s list, so no later best of that game was ever saved; it also found the give-up documented as five minutes although other runs add tries, the leaderboard presenter and two handlers in `main` logging an error's full text, a doc missing the "app hidden" trigger and a comment past 80 columns. The extensibility review found no broken hard rule.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram; the extensibility review ran on a `claude-sonnet-5-5` subagent.
- **Prompt:** "yeah run them, then push if no issues"
- **Result:** On an `Error`, the retry drops that result and lets the error through, so it never holds back the others; `maxAttempts`' doc and the README say the five minutes hold for the 10-second retry alone and come sooner when other runs add tries. `LeaderboardPresenter` and `main`'s launch-sync and retry handlers log only the error's kind, like `AccountPresenter`. `SavePendingProgressUseCase`'s doc names the hidden trigger; the comment in `main` is rewrapped. Nothing was pushed: the review left one finding for the member (see Team changes).
- **Verification:** `should_save_the_next_result_when_an_earlier_save_had_a_bug` (new) passes; the two leaderboard logging tests now check that the kind is logged and the text is not. `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `application` (114) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass.
- **Team changes:** Not pushed, as the member asked ("push if no issues"). Taken to the member: when the progress save throws an `Error`, `MatchSavingUseCase` (outside it since entry 176) does not keep the match, so the saved match stays one move behind; and, as notes, a level-less Fit best logged on every sync, `SignInKeeper`'s read-keep-restore not being one locked step, `OpenGameUseCase`'s silent failed clear, `SavePendingProgressUseCase` depending on the concrete retry class, and the two new port methods for the team to confirm.
- **Lessons or limitations:** Catching only exceptions keeps bugs visible, but whatever holds the failed item must still let go of it, or the bug turns into a permanent stall.

### 183. The match is kept even when the progress save has a bug, and the retry use case depends on an abstraction (2026-12-01, César Sánchez)

- **Task:** The member's decisions on the pre-push review's open findings (entry 182): keep the saved match true to the screen even when the progress save throws, and remove `SavePendingProgressUseCase`'s dependency on the concrete retry class.
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "do the MatchSaving change, SavePendingProgessUseCase dependency breaks DIP, Fir will always have an id in productio, same with SignInKeeper, only one sign in at a time, what is opengameusecase for and did i not approve the silent part? thwo port methods are approved"
- **Result:** `MatchSavingUseCase` keeps or clears the match as it stands when the action inside it throws, then lets the error go on, so a bug in the progress save never leaves the saved match a move behind. `SavePendingProgressUseCase` depends on the new interface `IPendingSaves`, which `RetryingProgressSaveUseCase` implements (DIP). The member closed the other notes: a Fit best always has a level in production, only one sign-in runs at a time, `OpenGameUseCase`'s silent failed clear is the logging rule approved in entry 180, and the port methods `IProgressRepository.update` and `ITokenStore.forgetIfKept` are approved.
- **Verification:** `should_still_keep_the_match_when_the_progress_save_throws` (replacing the test that pinned the old behavior) failed against the previous `MatchSavingUseCase` and passes now. `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `application` (114) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass; the import checker reports no violations in 266 files.
- **Team changes:** The member decided both changes and closed the remaining notes. Under the member's delegation, approved by the team on 2026-12-11: the name `IPendingSaves` and the private `_keepLogging`.
- **Lessons or limitations:** A dependency on a concrete class shows up as soon as a use case needs a method outside `IUseCase`; a one-method interface is the cheap way back to DIP.
- *Note (2026-12-11):* `_keepLogging` left the code with the change of entry 184.

### 184. Every failed progress save is retried the same way, and the match is kept only after the action returns (2026-12-01, César Sánchez)

- **Task:** A `/code-review medium` of entries 182 and 183 found that special-casing bugs made things worse: keeping the match whenever the action throws could save a half-changed board after a bug in a move; an old pending best's bug failed the player's current move; and a won game whose save hit a bug lost its best and its match. Four small findings came with them (two stale comments, one log with the error's text, a missing test).
- **Branch / PR:** `fix/audit-findings-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "What is the fix?", then "do it, then push if no issues"
- **Result:** `RetryingProgressSaveUseCase` handles every failed save the same way, bug or not: logged by kind, left pending without blocking the others, given up after `maxAttempts`, and it never throws, so no move fails because of a save. `MatchSavingUseCase` is back to keeping or clearing the match only after the action returns (entry 183's change is undone): the save can no longer throw, so a throw there is a bug in the move itself, and the last good match stays on disk. Its log line names only the error's kind. The comments in `main` and the README say the progress save never throws.
- **Verification:** new or changed tests: a bug is retried and logged like any failed save; a save with a bug once saves both results on the next run; a lost match is kept when its progress cannot be saved yet; an action that throws writes nothing; the match's log line has the kind, not the text. `dart format` unchanged, `dart analyze --fatal-infos` no issues and `dart test` pass in `application` (115) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass; the import checker reports no violations.
- **Team changes:** The member approved the fix after asking for it to be explained; it undoes the `MatchSavingUseCase` change the member had asked for in entry 183 and reaches its aim (the saved match follows the screen, a won game is never lost) by treating every failed save alike.
- **Lessons or limitations:** Handling bugs differently from expected failures multiplied the edge cases; once the save could not throw at all, the code that reacts to its failures had nothing left to special-case.
- *Note (2026-12-01):* a `/code-review medium` of this entry's commit found four small items, now fixed: `ProgressSyncingUseCase` and `SignInSyncingUseCase` logged a failed sync's full text (now its kind only); a test double's doc sat on the wrong class; the test of a throwing action used a progress save that can no longer throw (it now uses a move with a bug, and is named `should_write_nothing_when_the_move_has_a_bug`); the README named `SaveProgressUseCase` where `main` passes `RetryingProgressSaveUseCase`. `MatchSavingUseCase`'s doc now says a throw writes nothing on purpose. `dart test`: `application` 115, `adapters` 212 pass. Its other findings (bugs in the save look like a full disk in the log) went to the member.

### 185. Each game's turn reports its own typed events, with a Visitor per family (2026-12-01, César Sánchez)

- **Task:** Checklist 6.2 (animations and sound) needed each move's facts without type checks. After a design review (options H, H2 and a "true Observer", weighed in a ✓/✗ matrix), the member chose a typed event family per game, read through a Visitor, and asked for a trial on Lines first, then the other games.
- **Branch / PR:** `refactor/typed-turn-events-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Do a test on lines first, report back, and then I choose if it continues", then "Test behavior on lines then, if it passes do all games, commit and push it (different branches if needed), run the verifier and reviewer, code review-medium, fix any small issues and report back and stop on big ones, and stop just before point 6.3 on the checklist."
- **Result:** The engine gains `TEvent extends IDomainEvent` on `TurnResult`, `IGameRules`, `TurnTemplate`, `IGameEngine`, `GameEngine`, `MoveCommand`, `IGameSession`, both sessions, `MatchRecorder`, `IGameVariantFactory` and `ILevelFactorySource`. Each game's events live in `variants/<game>/events/`: `ILinesEvent` (`LinesPiecePlaced`, which now carries the piece's color, `LinesCleared`, `TrayRefilled`), `IMergeEvent` (the new `TilesSlid`, with where each tile went, `TilesMerged`, `TileSpawned`) and `IFitEvent` (`FitPiecePlaced`, which replaces the shared `PiecePlaced`, and the new `FitSlotRefilled`), each with a visitor interface (`ILinesEventVisitor`, `IMergeEventVisitor`, `IFitEventVisitor`). The match states and outcomes are unchanged. The README's Generic Engine section justifies the new bound, and `docs/EXTENSIBILITY.md` makes the event family a step and an extension point and records the engine change.
- **Verification:** The trial's new tests failed to compile before the Lines family existed (RED), then passed; the Merge and Fit tests (the tiles' paths, the refilled slot, and one visitor-order test per game) were added with their families. `dart format` unchanged, `dart analyze --fatal-infos` no issues, and `dart test` pass in `domain` (606), `application` (115) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass.
- **Team changes:** The member approved the engine change ("I'm responsible for client code, so yes accepted"), the event family as an extension point in an `events/` folder per game, events that carry what the animation needs, `FitSlotRefilled`, and every name after asking why each family needs its own visitor interface.
- **Lessons or limitations:** Claude's first estimates of this change were wrong several times (the size of the ripple, which use cases depend on the session, a covariance risk that real play cannot reach); the member caught them by asking for the evidence in the code.

### 186. Each session announces on three typed channels, and the creating use cases connect the observers (2026-12-01, César Sánchez)

- **Task:** The Observer half of the design entry 185 started: replace the untyped `IDomainEventPublisher` and `IDomainEventListener` with a typed `IObservable` capability and `IObserver`, give the match's own events a family with a Visitor, remove the two events nothing heard, and hand the observers to each new match through the use cases that create it.
- **Branch / PR:** `refactor/typed-turn-events-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Test behavior on lines then, if it passes do all games, commit and push it (different branches if needed), run the verifier and reviewer, code review-medium, fix any small issues and report back and stop on big ones, and stop just before point 6.3 on the checklist."
- **Result:** `IGameSession` implements the new capability `IObservable<TEvent>` (`capabilities/`), with one subscribe and one unsubscribe per channel: turns (`TEvent`), match (`IMatchEvent`) and failures (`ListenerFailed`). `IObserver<TEvent>` replaces `IDomainEventListener`. `IMatchEvent` and `IMatchEventVisitor` make a family of `MatchStarted`, `MatchPaused`, `MatchResumed`, `MoveRejected`, `StateRestored`, `MatchWon` and `MatchLost`. Both sessions announce a move's own events in `playTurn`, right after it is committed and counted; `IMatchContext.transitionTo` and `IOutcome.leave` take only match events, and `ResolvingState` no longer passes the turn's events on. `MatchStateChanged` and `PointsScored` are removed. `StartGameUseCase` and `OpenGameUseCase` take the observers as required constructor parameters, one list per channel, and subscribe them before the match is held or started; `main` passes none for now. The README's Observer, State and Template Method sections, `HANDOFF.md` and `docs/EXTENSIBILITY.md` follow.
- **Verification:** New tests: moves and match events on separate channels, a move announced after it is committed and counted, each match event handed to its own visit method, the observers hearing a match from its start, a failing observer reported on the failure channel, and a reopened match connected. They failed to compile before the new types existed. The tests that pinned the removed events' order were updated to the new order; the state × action table now checks the phase each request leaves the match in. `dart format` unchanged, `dart analyze --fatal-infos` no issues, and `dart test` pass in `domain` (612), `application` (118) and `adapters` (212, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass.
- **Team changes:** The member chose the names `IObservable` ("i like IObservable more as a name") and `IObserver`, the separate failure channel, removing `MatchStateChanged` and `PointsScored`, and the observers as required parameters of the creating use cases. Under the member's delegation, approved by the team on 2026-12-11: the test doubles `FakeObserver` (application), `FakeMatchEventVisitor` and the private `_FakeMatchChannel` (domain), and that `FakeRecordingListener` and `FakeListenerFailures` keep their names.
- **Lessons or limitations:** The empty observer lists in tests needed their element type written out: Dart infers a constructor's type arguments before it reads an empty list's context.
- *Note (2026-12-01):* the pre-PR checks of this branch: the `verifier` (Sonnet subagent) found `dart analyze --fatal-infos` failing in `adapters` on one unused import in a test, now removed; everything else passed (`domain` 612, `application` 118, `adapters` 212 with 5 skipped, `app` 80, no import violations). The `extensibility-reviewer` found no blocker and five doc fixes, now made: the `engine`, `class-diagram`, `lines`, `merge` and `fit` diagrams redrawn with `TEvent`, `IObservable`, `IObserver` and each family's Visitor, the engine diagram's alt text, `StartGameUseCase`'s doc naming a log `main` does not wire yet, and a comment on why `IMatchContext` needs no `TEvent`. Its suggestion to group the three observer lists in one class is left to the member, since it needs a name.

### 187. Each move plays as animated beats with their sounds (2026-12-02, César Sánchez)

- **Task:** Checklist 6.2: the presentation side of entries 185 and 186. Turn each move's typed events into animations and sound cues, keep the screen from taking a new move while one is shown, and leave the real audio for 6.3.
- **Branch / PR:** `feat/animations-cesar-sanchez`, stacked on `refactor/typed-turn-events-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Test behavior on lines then, if it passes do all games, commit and push it (different branches if needed), run the verifier and reviewer, code review-medium, fix any small issues and report back and stop on big ones, and stop just before point 6.3 on the checklist."
- **Result:** In the adapters: `Beat` (a motion and a `SoundCue`), `IBeatSource`, `IBoardMotion` with `AppearMotion`, `VanishMotion`, `MoveMotion`, `PulseMotion` and the Null Object `NoMotion`, read by an `IMotionPlayer` (Visitor), the values `CellFill` and `CellTransfer`, the Facade `IAudioFacade` with the Null Object `SilentAudio`, `MatchSoundObserver` (match events to sounds, through `IMatchEventVisitor`) and `ObserverFailureLogger`. `LinesChoreographer`, `MergeChoreographer` and `FitChoreographer` keep each move's events and visit them into beats against the board after the move. `MatchPresenter` takes the beats after each action, starts each sound, waits for `IMatchView.play`, reads the match again (a pause may have come meanwhile) and shows it; a move, undo, redo or restart asked for while one is shown is ignored, pause and resume never are. In the app, `BoardMotionPlayer` animates each motion over the board through a new optional overlay of `BoardPainter`; the three screens play it, and `main` connects the observers to every match.
- **Verification:** New tests: each choreographer's beats in order, the sound observer's cue per match event, the failure log with the event and the error's kind but not its text, the presenter playing each beat with its sound before showing, ignoring a second move while one is shown, and a pause during a move staying shown. The Lines screen test now hears the moves as `main` wires it, so a drop plays the real animation. `dart format` unchanged, `dart analyze --fatal-infos` no issues, `dart test` pass in `domain` (612), `application` (118) and `adapters` (220, 5 live tests skipped); in `app/`, `flutter analyze` no issues and `flutter test` 80 pass.
- **Team changes:** The member approved every type name above, the visitor interface per family, silent audio until 6.3, undo and redo with a click and no animation, and the busy guard sparing pause and resume. Under the member's delegation, approved by the team on 2026-12-11: the private visitors `_LinesBeats`, `_MergeBeats` and `_FitBeats`, the test double `FakeMotionPlayer`, the `SoundCue` values, and the audio methods `afterBeats` and `beatsOver`.
- **Lessons or limitations:** While writing the busy-guard tests Claude found its own bug: a move's show used the match read before its animation, so a pause during it would have been drawn over. The animations were checked only in widget tests, not on a phone.
- *Note (2026-12-02):* a `/code-review medium` of both branches found, and Claude fixed: a closed screen whose next motion ran on a disposed controller (the player now does nothing once disposed); the board falling back to the old position between beats (a finished motion now stays drawn until the screen shows the match, and a moving tile's first cell is drawn empty); pause and resume taking a move's beats and releasing its after-beat sound early (they now only show the match); five test names without a condition; and `ReadMatchUseCase`'s doc counting three type parameters. Left to the member: a move asked for while one is shown returns false like a refused one, with no sound; a choreographer keeps a move's events if the action throws after the move was accepted (a bug path, since the progress save no longer throws); and `IBeatSource.takeBeats` receives the whole game state though the choreographers read only its board (rule 8).

### 188. Board cells named by their coordinate, and one observer object per game (2026-12-02, César Sánchez)

- **Task:** Checklist 6.3, from the `/code-review medium` finding on entry 187: `takeBeats` received the whole game state to read the order of the board's cells (AGENTS.md rule 8). The member asked for the best solution, "even if more complicated", and for the observer lists of the creating use cases to become one parameter object.
- **Branch / PR:** `refactor/cell-key-identity-cesar-sanchez`, stacked on `feat/animations-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Yeah parameter object is fine. But I don't like the solution for ordering, look into better, even if more complicated, solutions, do not get stuck on just less work", then "Is SOLID and Clean preserved? If so, approved" and "Finish all of step 6 stop at 7, don't start 7."
- **Result:** A screen named a board cell by its place in `outline.cells`, a `Set` whose order nothing promised, and the view-model mappers, input mappers and choreographers each rebuilt that list. Now a `CellKey` (a value object around the cell's `ICoord`) names a board cell in the view models, the inputs, the motions and the painter; the input mappers read the coordinate back and the choreographers make keys from the events, so `IBeatSource.takeBeats()` takes nothing and no class depends on the cells' order. `Polygon` (corners, center, `contains`) is split out of `CellView`, which is now a key and a polygon; a `PieceView` holds polygons only, drawn by the private `_PiecePainter`, so a piece cell can never be sent as a board cell. `BoardPainter` finds a cell by key and throws `StateError` for a key not on its board. `FitPiecePlaced` now carries its piece, as `LinesPiecePlaced` carries its color, because the choreographer had read it from the board. `SessionObservers` (application) holds the turn, match and failure observers and `connect(IObservable)` subscribes them, in place of three lists and a private `_connect` in both `StartGameUseCase` and `OpenGameUseCase`. The save mappers keep their board order: saved files depend on it.
- **Verification:** New tests: `CellKey` equality, `Polygon` (moved from `CellView`), `SessionObservers.connect`, `FitPiecePlaced` naming its piece, `BoardPainter` finding a cell by key and failing loudly on an unknown one; the Lines and Fit input-mapper tests drop a piece on every cell by its key and check where its first cell lands. `dart analyze --fatal-infos` and `dart test` pass in `domain` (613), `application` (119) and `adapters` (222, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (82).
- **Team changes:** The member rejected Claude's first proposal (one shared owner of the cell order) and approved coordinate keys after asking why it was the best and whether SOLID and Clean Architecture held. The member confirmed the names `CellKey`, `Polygon`, `SessionObservers`, `_PiecePainter` and the branch. An outside review the member ran on the plan suggested piece cells without keys and a `final class` instead of an `extension type`; both were taken.
- **Lessons or limitations:** The first fix Claude proposed moved the fragile order into one place instead of removing it; the cause was the identity, not where it was computed. The drop point of a piece still relies on a footprint's "first" cell, a set's order again, which LIN-04 and FIT-05 name: left for a spec decision.

### 189. A pause overlay over every match (2026-12-02, César Sánchez)

- **Task:** Checklist 6.1: show a paused match under a see-through layer with resume, restart and back to the menu, in the layout the member picked from the first phone run.
- **Branch / PR:** `feat/pause-overlay-cesar-sanchez`, stacked on `refactor/cell-key-identity-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Finish all of step 6 stop at 7, don't start 7. Make the branches, push them and then give a report back as an artifact", with the member's answer "Layout B".
- **Result:** `PauseOverlay` (app): a see-through gray layer, the pause symbol in the middle with "Resume" under it, then Restart and Back to menu. Lines, Merge and Fit lay it over the whole match while it is paused, in place of the header's "Paused: resume" button. Restart deals a new match (Lines, Merge) or starts the level again (Fit); Back to menu leaves the screen with the match paused and kept, as the system's back does.
- **Verification:** New widget tests: each overlay choice runs only its own action, and Lines' restart from the overlay deals a playing match; the Lines and Merge pause tests now find the overlay. `flutter analyze` no issues, `flutter test` 86 pass.
- **Team changes:** The member chose layout B and delegated the names (`PauseOverlay`, the branch), approved by the team on 2026-12-11.
- **Lessons or limitations:** Checked only in widget tests, not on a phone.

### 190. The best score on the Lines and Merge screens (2026-12-02, César Sánchez)

- **Task:** Checklist 6.5 (APP-04): show the high score kept on the device on the Lines and Merge screens.
- **Branch / PR:** `feat/high-score-label-cesar-sanchez`, stacked on `feat/pause-overlay-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Finish all of step 6 stop at 7, don't start 7. Make the branches, push them and then give a report back as an artifact"
- **Result:** `HighScorePresenter` (adapters) reads a game's progress through `LoadProgressUseCase`, which `main` now wires with the logging aspect, and shows the best of the stage without a level on an `IHighScoreView`. `LinesScreen` and `MergeScreen` implement it and show "Best: N" under the score, read when the screen opens and each time the match's phase changes, so a new best shows once its match ends. A best that cannot be read leaves the label as it was.
- **Verification:** New tests: the presenter shows the kept best, and zero when nothing was kept; the Lines screen shows the best it is given. `dart analyze --fatal-infos` and `dart test` pass in `adapters` (224, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (87).
- **Team changes:** Names delegated by the member (`HighScorePresenter`, `IHighScoreView`, the branch), approved by the team on 2026-12-11.
- **Lessons or limitations:** The label shows the kept best, not a live best that grows with the current score, which would be a new rule for the team to decide.

### 191. Sounds, music by context and mute (2026-12-02, César Sánchez)

- **Task:** Checklist 6.4 (APP-10): play the sound cues of entry 187, music that changes with the context, and a mute option kept on the device.
- **Branch / PR:** `feat/music-and-mute-cesar-sanchez`, stacked on `feat/high-score-label-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Finish all of step 6 stop at 7, don't start 7. Make the branches, push them and then give a report back as an artifact", with the member's answers "audioplayers", "Generate placeholders", "I want it on the cogwheel configuration as a toggle, that's where the language option toggle will be too." and "I wouldn't say another screen more like a pop-up, but yes, remember it".
- **Result:** Adapters: `AudioMixer` implements `IAudioFacade` over a new port, `ISoundOutput`: it holds a won or lost match's jingle until the move's beats are over, keeps the screen's `MusicTrack`, pauses it with the match and sends nothing while muted; `IAudioFacade.startMusic` became `playMusic(track)`, with `mute` and `unmute`. `MatchSoundObserver` resumes the music when a match starts, and `MatchPresenter` pauses it when a kept match reopens paused, which announces no event. `SettingsPresenter`, `ISettingsView` and `SettingsViewModel` show and change the sound; `JsonFileSettingsRepository` with `SettingsJsonMapper` keeps it. Application: `AppSettings`, `CurrentSettings`, the port `ISettingsRepository`, `LoadSettingsUseCase` and `SaveSettingsUseCase`. App: `AudioPlayersOutput` (the `audioplayers` package, approved by the member for `app/` only) plays the file named after each cue or track and stops the music while the app is in the background; `ScreenMusic` plays each screen's track when it is shown, so leaving a game brings back the menu's music and a reopened match no longer depends on `MatchStarted` for its music; `SettingsDialog` opens from the home screen's cogwheel. `tools/generate_audio.py` synthesizes the 11 sounds and 4 tracks from plain tones, credited in the README. `main` builds one mixer and injects it everywhere, so the Singleton the assignment suggests for an audio manager is met as single-scope DI (PAT-03), with no static instance.
- **Verification:** New tests: the mixer's held jingles, track changes, mute and unmute (also during a pause); the settings presenter, use cases and JSON file (defaults, round trip, broken file); the music paused when a match opens paused; the cogwheel opening the pop-up; the pop-up's toggle keeping the sound muted; each screen's track played when it is shown again. `dart test` passes in `application` (121) and `adapters` (237, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (89). The sound on a real phone was not checked.
- **Team changes:** The member chose the package, generated placeholders, a pop-up rather than a screen, and a remembered setting. Names delegated by the member, approved by the team on 2026-12-11: `AudioMixer`, `ISoundOutput`, `MusicTrack`, `AudioPlayersOutput`, `ScreenMusic`, `SettingsDialog`, `SettingsPresenter`, `ISettingsView`, `SettingsViewModel`, `AppSettings`, `CurrentSettings`, `ISettingsRepository`, `LoadSettingsUseCase`, `SaveSettingsUseCase`, `JsonFileSettingsRepository`, `SettingsJsonMapper`, the track names and the branch.
- **Lessons or limitations:** The edge left open by entry 187, a match kept while playing reopening with no event, is closed by letting the screen, not the match, choose the music. The generated sounds are simple tones, meant to be replaced after testing on a phone.
- *Note (2026-12-02):* the step 6 checks: the `verifier` (Sonnet subagent) passed every package (`domain` 613, `application` 121, `adapters` 237 with 5 skipped, `app` 89); the `extensibility-reviewer` found no blocker (engine untouched, no game switch outside `main`); the import checker found no violation in 317 files. A `/code-review medium` of the whole stack found five bugs in this entry's audio, which Claude fixed: a match left with the system back paused the menu's music a moment after it started, since its pause arrived late (a pause and a resume now name their game's track, and the mixer ignores one for another track); returning from the background during a match played its music under the pause overlay; an unreadable settings file stopped the app at launch; two quick toggles could share the temporary file (writes now run one after another); and the pop-up's toggle could send a guess before the kept setting was read. Kept as known: a reopened paused match plays its track for a moment before pausing it, and the next Fit level restarts the Fit track after a moment of the menu's.
- *Note (2026-12-11):* since this entry, `SettingsDialog` became `SettingsScreen` (entry 226).

### 192. Use cases named for what they do, wrappers for what they add (2026-12-02, César Sánchez)

- **Task:** Checklist 6.6, first part: explain the five similar save and sync use cases, then rename them and the other use cases whose names broke the convention, and move the wrappers into one folder.
- **Branch / PR:** `refactor/single-logged-use-case-cesar-sanchez`, stacked on `feat/music-and-mute-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "First, explain the difference between the very similar use cases. Then after my approval build checklist 6.6", then "All use cases on a table and their proposed rename", "Renames are approved btw" (an earlier session) and "Liked the renames".
- **Result:** Claude explained the two axes the names mixed (match against progress, device against backend) and listed all 23 use cases with a proposed name. Renamed: `MatchSavingUseCase` to `KeepMatchAfterActionUseCase`, `ProgressSavingUseCase` to `SaveProgressOnMatchEndUseCase`, `ProgressSyncingUseCase` to `SyncProgressAfterSaveUseCase`, `SignInSyncingUseCase` to `SyncProgressAfterSignInUseCase`, `RetryingProgressSaveUseCase` to `RetryProgressSaveUseCase`, `LoginUseCase` to `LogInUseCase`, `LoginRequest` to `LogInRequest` and `ReadElapsedUseCase` to `ReadElapsedTimeUseCase`. The wrappers and their tests moved to `use_cases/decorators/`, and `IPendingSaves` to `ports/`. The README now states the convention (an action is Verb + Noun + `UseCase`; a wrapper is named for the step it adds and when). The code, the tests, the README, `docs/requirements.md`, `docs/EXTENSIBILITY.md`, `docs/specs/merge.md`, `HANDOFF.md`, the `hexa-design-docs` skill and the class and layer diagrams (re-rendered) use the new names. Earlier entries of this file keep the old ones.
- **Verification:** `dart analyze --fatal-infos` passes in `application` and `adapters`, and `flutter analyze` in `app`; `dart test` passes in `application` (121) and `adapters` (238, 5 skipped).
- **Team changes:** The member chose the style of the five wrapper names in an earlier session, and approved the three extra renames Claude first recommended keeping.
- **Lessons or limitations:** Names that say when a step runs make the nesting in `main` readable without opening each class. `RetryProgressSaveUseCase` sits in `decorators/` though it is not a Decorator, since it changes the output type; its doc comment says so.

### 193. One logging aspect that logs results, errors and time (2026-12-02, César Sánchez)

- **Task:** Checklist 6.6, second part: make `LoggedUseCase` the one place a use case's run is logged, with its result, the kind of error and the time taken, so the classes that logged a failure themselves can stop.
- **Branch / PR:** `refactor/single-logged-use-case-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "I want to do a name refactoring and I want only a single loggedUseCase that should work for results (okay) errors and execution" and "adding more objects seems wrong, there has to be another option to keep the logger generic and still log things" (an earlier session, where the design was approved), then "build checklist 6.6".
- **Result:** `LoggedUseCase` takes the `IClock` port and logs `<name> started`, `<name> finished in N ms: <result>` and `<name> failed in N ms: <error type>`, then rethrows; it never logs the input. Results describe themselves through a short `toString`: `ActionResult` (`accepted`, `accepted, match ended`, `refused: ` and the reason), `Optional` (`none`, `some(…)`), `GameResult`, `Progress` (`3 bests`), `MatchSnapshot` (phase and moves, no board), `LevelEntry` and `AppSettings`. `main` passes its clock to all 37 `LoggedUseCase`s. The README's AOP sample shows the new method.
- **Verification:** New test: a sign-in result printed as the aspect prints it never shows the token. The aspect's three tests now check the time, the result and the error's type. `dart analyze --fatal-infos` passes in `domain`, `application` and `adapters`, `flutter analyze` in `app`; `dart test` passes in `domain` (613), `application` (122) and `adapters` (238, 5 skipped), `flutter test` in `app` (89).
- **Team changes:** The member rejected the first design, which added a describer class per result type ("adding more objects seems wrong"); Claude replaced it with `toString` on the result types, which the member approved.
- **Lessons or limitations:** A generic aspect can log a result without knowing its type when each result describes itself, so the only cost is one short method per result type, which also has to keep secrets out.

### 194. The failure-tolerating classes stop logging, and the match keep becomes its own use case (2026-12-02, César Sánchez)

- **Task:** Checklist 6.6, last part: with `LoggedUseCase` logging every result and error (entry 193), remove every other place that logged a failure it absorbed, so each failure is logged once.
- **Branch / PR:** `refactor/single-logged-use-case-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "I want them logged by the loggedUseCase" (an earlier session, on the swallowed failures), then this session's answers: "2. Approved" (a `hasPending` getter on `IPendingSaves`), "Accept 3" (`KeepMatchUseCase` gives back the `MatchPhase`) and "Yeah on 4, agreed on return" (the sign-out gives back the session it leaves).
- **Result:** `SyncProgressAfterSaveUseCase`, `SyncProgressAfterSignInUseCase` and `KeepMatchAfterActionUseCase` catch a failed side step silently; `main` wraps that step in `LoggedUseCase`. The keep step became `KeepMatchUseCase` (`CurrentMatch` in, `MatchPhase` out), which saves the active match or clears it once won, so `KeepMatchAfterActionUseCase` lost its six type parameters and keeps only `TInput`. `RetryProgressSaveUseCase` no longer logs: a failed try is logged by the save's `LoggedUseCase`, and a best that failed 30 times is given up by the next pending run, which throws a `StateError` naming how many. `IPendingSaves` gained `hasPending`, and `main` runs each game's logged `SavePendingProgressUseCase` only while a best is pending. `SignInKeeper` throws the restore's failure when the old token cannot come back. `SignOutUseCase` gives back the session read again after it, and `AccountPresenter` shows it. The account and leaderboard presenters, `HttpProgressSyncGateway` (a best its mapper refuses now fails the sync, since only a bug makes one) and `main`'s launch-sync and retry handlers log nothing. Only `LoggedUseCase`, `ObserverFailureLogger` and `JsonLevelCatalog` (left for checklist 10.4) still write to `ILogger`. The README's Decorator and AOP sections, `ILogger`'s doc, AOP-01, APP-09 and the class diagram (re-rendered) say so.
- **Verification:** New tests: `KeepMatchUseCase` gives back the phase and lets a failed save through; the retry gives a best up with a throw and keeps a failed one pending; the sign-out gives back nobody, and the account screen still shows a player the sign-out did not forget; a best with no level fails the sync. Tests that checked log lines now check the silent catch. `dart analyze --fatal-infos` passes in `domain`, `application` and `adapters`, `flutter analyze` in `app`; `dart test` passes in `domain` (613), `application` (124) and `adapters` (236, 5 skipped), `flutter test` in `app` (89).
- **Team changes:** The member approved the design in an earlier session, chose the `hasPending` port change, the phase as the keep's answer and a meaningful sign-out answer, and kept the level catalog's logging out of this work (checklist 10.4).
- **Lessons or limitations:** A failure each class logged "just in case" ended up logged two or three times; with one aspect logging results and error types, the tolerating classes only need a silent catch and a comment saying who logged it. A best the sync mapper refuses now fails every later sync of that game until the bug is fixed, which makes the bug loud instead of hidden.
- *Note (2026-12-02):* the four checks on this branch, against its base `feat/music-and-mute-cesar-sanchez`: the `verifier` (Sonnet subagent) passed every package (`domain` 613, `application` 124, `adapters` 236 with 5 skipped, `app` 89); the `extensibility-reviewer` found no blocker (the four `toString` overrides in the domain add no member and change no contract); the import checker found no violation in 318 files. A `/code-review medium` found eight points; Claude checked each against the code. Fixed: a `RemoteFailure` printed its backend or network message, which `LoggedUseCase` now logs as a result and which can name an email or a host (it prints the kind and code only, with a new test); the silent catches used `.then(onError:)`, which a synchronous throw slips past (now `try`/`await`/`catch`); two doc comments made false by the change. Not a bug: the leaderboard's level list already goes through the logged `ListLevels`. Left to the member: the sync gateway's refused best, which now fails every later sync of that game; the sign-in keeper's restore error replacing the first one (approved); the sign-out showing a failure when its read-back fails after the stores were cleared; the username appearing in the log; and a give-up run reporting a failure though it saved another best.
- *Note (2026-12-02):* the member's answers on those five: the restore error and the usernames in the log stay ("Yeah keep it", "Yeah no change"); the two sign-out cases get no code ("Confirmed no code for 3"), since one would need a guess and the other only a bug causes; the give-up line and the retry's bounded noise stay, as worth it and compatible with one generic aspect. For the refused best, Claude traced how a Fit best could lose its level: a play on the phone always carries one (`FitRules.conclude`), but a backend answer with a `null` level was read as "no level" and saved, after which every Fit sync would fail. The member chose to close that door ("Approved D"): `LevelStarsMarkMapper` refuses to read a mark with no level, so the sync leaves it out, with one new test; the sync's failure on such a best stays as designed and can no longer be reached. `adapters` passes 237 tests (5 skipped), `app` 89.

### 195. The level catalog leaves a broken level out silently (2026-12-02, César Sánchez)

- **Task:** Checklist 10.4, the part that can be done before remote levels: decide how a level left out of the level list is reported, so `LoggedUseCase` and `ObserverFailureLogger` are the only loggers left.
- **Branch / PR:** `refactor/single-logged-use-case-cesar-sanchez`, with checklist 6.6
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "I'd say we hide it quietly, what are the options then", "options for the catalog are insufficient, make a deeper dive", "So this could be fixed by CI on the back and client?" and "Move the parts of 10.4 that can be done now, do them, check and push".
- **Result:** Claude compared five options and read the backend repository: its `FitLevelContentPolicy` refuses on upload what the client's `FitLevelJsonMapper` refuses, levels are keyed by game and level id, and the client's tests already load and solve every bundled level, while a log line on a phone reaches nobody. FIT-17 was rewritten first: a level left out is left out silently, and the bundled file is checked by its tests. `JsonLevelCatalog` lost its `ILogger`, its four log lines and the helper that named a record's first bad field; `main`, the README's AOP section, `ILogger`'s doc, AOP-01 and the layer diagram (re-rendered) follow. Left for checklist 10.1: good and bad level examples shared by both repositories' CI, so the two validators cannot drift.
- **Verification:** The catalog's behavior tests stay (order, unpublished, refused, malformed, spaces around ids, repeated ids, the bundled file); its eight tests that only read log lines were removed. A `/code-review medium` of this change found that, with the log gone, the bundled-file test only counted 15 levels, so a broken 16th would ship unseen; a new test checks that every published level in `fit.json` loads, and it failed when Claude broke one level on purpose. Its other points: remote levels wait for the 10.1 fixtures, and two older catalog issues (an unstable sort of levels sharing an `order`, a mapper error other than `FormatException` stopping the app) are listed in the pull request. `dart analyze --fatal-infos` passes in every package and `flutter analyze` in `app`; `dart test` passes in `domain` (613), `application` (125) and `adapters` (230, 5 skipped), `flutter test` in `app` (89).
- **Team changes:** The member chose silence over a report in the catalog's answer, and asked for the CI fixtures to be planned with the remote levels.
- **Lessons or limitations:** A log line that only a developer's console shows protects nothing a test can check earlier; the real gap was two validators written twice, which only shared fixtures close.

### 196. A new look proposed after the first phone test (2026-12-02, César Sánchez)

- **Task:** After installing the release build on a phone, the member reported four problems and asked for "a more complex and friendly design following Block blast's design", with propositions, before deciding who builds it.
- **Branch / PR:** None (a private proposals page; no repository file changed)
- **Tool:** Claude Code, `claude-opus-5-5`, with the Artifact tool and Engram.
- **Prompt:** "Bugs i found: Sometimes after entering a paused game, music will stop. In merge the pieces moving do not move with their numbers, I dont like the fade in of the shapes once places on lines and fit. I dont like the clearing lines animations. I dont like the plain white design and i dont like the current carousel. Elaborate a more complex and friendly design following Block blast's design. Make some propositions, else work will be delegated to a UI based/specialized agent or likely Gemini"
- **Result:** Claude traced the two code bugs to their cause (the screen starts a track while the presenter pauses it as it loads; Merge's numbers were widgets drawn from the match before the slide while the motion moved only a circle) and published a page with three looks in the casual block-puzzle style, drawn from scratch rather than copied (Jewel Night, Toy Box, Neon Arcade), live place, clear and slide animations for each, three home layouts that replace the carousel, a motion table, the decisions to take and a copyable brief for whoever builds it. The page keeps Lines' piece colors in LIN-03's hue order.
- **Verification:** The page's script passed a syntax check; the member reviewed the page.
- **Team changes:** The member chose Neon Arcade with the "Featured + tiles" home, asked for a credits note in the settings saying where the look and the sounds come from ("remember the credits, no usage without credits given, teacher despises plagiarism that way"), chose to bundle the Fredoka font for display text, and chose to keep the music playing lower while paused.
- **Lessons or limitations:** A look "following" a named game is safest as the genre's style in the project's own shapes and colors, credited as inspiration; a page with live animations settled the choice faster than a description would have.

### 197. Phone-test fixes: quieter music while paused, Merge numbers that slide, credits (2026-12-02, César Sánchez)

- **Task:** Fix the two code bugs of the phone test and add the credits the member asked for, before the new look is built.
- **Branch / PR:** `fix/phone-test-cesar-sanchez`, stacked on `refactor/single-logged-use-case-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "3. Recommendation" (music keeps playing at about a third of its volume while a match is paused) and "Yeah then bundle it, branch names are okay, remember the credits, no usage without credits given, teacher despises plagiarism that way".
- **Result:** APP-10 was rewritten first: the music is lowered to a third while the match is paused. `IAudioFacade.pauseMusic`/`resumeMusic` became `lowerMusic`/`raiseMusic`, `ISoundOutput` gained `setMusicVolume` and lost its unused `resumeMusic`, and `AudioMixer` lowers and raises the volume instead of pausing, so unmuting during a pause plays the track lowered and the next screen's track plays at full volume. `AudioPlayersOutput` runs the music's requests one after another, so none lands while a track loads. `BoardPainter` gained `labelOf` and `paintLabel`; Merge's numbers are painted with their tiles, and `BoardMotionPlayer` slides a tile's hexagon and number together (in place of a bare circle) and labels a new tile as it appears. The settings pop-up shows a Credits section (the sounds come from `tools/generate_audio.py`) and a Licenses button that opens Flutter's page of every package's license; the README says the same.
- **Verification:** New tests: the mixer lowers the music to a third, plays the next track at full volume, and plays the music lowered when unmuted during a pause; the settings pop-up says where the sounds come from (seen failing first). The Merge screen tests now read the numbers from the board's painter. `dart analyze --fatal-infos` and `dart test` pass in `adapters` (232, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (90); the import checker finds no violations. No test draws a slide's frames: the number moving with its tile, and the music on a reopened paused match, are left for the member to check on the phone. A `/code-review medium` of the change found six points; four were fixed: the app-hidden check read the player's state, which the queue can leave behind (it now keeps whether the music should play), a request that never ends would have blocked every later one (each now gives up after 5 seconds), screen readers lost Merge's numbers once they were painted (the board now carries them as a label), and a test kept a stale doc line. Kept and listed in the pull request: a merged tile shows its old number until the spawn ends, about half a second, which the new look's merge pop replaces; and the labels are laid out again on each frame, which costs little on a 19-cell board.
- **Team changes:** The member picked the names (`lowerMusic`, `raiseMusic`, `setMusicVolume`, `labelOf`, `paintLabel`) and the branch, and made credits a standing rule: nothing from outside the team ships without its line in the settings.
- **Lessons or limitations:** Pausing and resuming the same player from two places races when one of them starts a load; lowering the volume removed the second caller, and queuing the requests removed the race.

### 198. What the phone check of the fixes found (2026-12-02, César Sánchez)

- **Task:** The member tried the fixes of entry 197 on the phone and reported what still went wrong.
- **Branch / PR:** `fix/phone-test-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Merge is fine, although the pieces borders get a bit faded until the move ends (the slots where they were get light edges). And the sound still stops sometimes when leaving a paused game. Credits could be more summarized, but else it's fine"
- **Result:** Faded borders: a motion painted an emptied, appearing or cleared cell without the thin edge every board cell has, so `BoardMotionPlayer` now draws the edge after each fill. Music: the audio package gives every player the device's full audio focus, sound effects included, and on Android a player that takes the focus makes the music's player lose it and pause itself for good (read in `audioplayers_android` 5.3.0, `FocusManager` and `WrappedPlayer`); the sound-effect players now mix in without taking the focus (`AudioContextConfigFocus.mixWithOthers`), and the music keeps it. Credits: shortened to one line, "Sounds and music: our own, made with tools/generate_audio.py."
- **Verification:** `flutter analyze` and `flutter test` pass in `app` (90). The focus cause was read in the package's source, not seen in the phone's log: the phone disconnected before the log could be read, so the music fix waits for the member's check on the phone.
- **Team changes:** The member asked for shorter credits.
- **Lessons or limitations:** A bug that happens "sometimes" after the first fix of a race may have a second cause; reading the platform plugin's source found one the Dart side could not show.
- *Note (2026-12-02):* the member checked the build on the phone: "It held".

### 199. The Neon Arcade look, step 1: one theme, the Fredoka font, credits (2026-12-02, César Sánchez)

- **Task:** Task T1 of `odd/tasks/neon-arcade-look.md`: move every screen's colors into one theme object built in `main`, bundle the display font, and credit both.
- **Branch / PR:** `feat/neon-arcade-look-cesar-sanchez`, stacked on `fix/phone-test-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Did you not add the neon arcade design yet?", then the names chosen in Claude's question (`GameTheme`, `ICellStyle` / `GlowCellStyle`, `FeaturedGameCard`, `GameTile`, `HomeDock`) and the featured game: "I'd say whichever tile is selected with the last selected one remaining at startup".
- **Result:** `GameTheme` (`app/lib/theme/game_theme.dart`) holds the Neon Arcade colors: the screen's gradient, the board, empty cells, edges, each game's piece or tile colors (Lines' in LIN-03's order), accent, card and text; its `materialTheme()` builds the dark Material theme with display text in Fredoka. `main` gives it to the app and to the Lines, Merge and Fit screens, which lost their own color lists; `BoardMotionPlayer` takes the empty-cell color. Fredoka (`Fredoka.ttf`, from the Google Fonts repository) and its `OFL.txt` are in `app/assets/fonts/`, and `main` adds the license to the license page. The settings Credits gained the look and font lines; the README says the same.
- **Verification:** `flutter analyze` and `flutter test` pass in `app` (90); the credits test checks the sounds, look and font lines.
- **Team changes:** The member chose the names and the featured-game rule. Claude first wrote `GameTheme` as a Flutter `ThemeExtension` and changed it before committing: its `lerp` needs a `covariant` override and the lookup returns a nullable value, both against rule 7, so `main` hands the theme to each screen instead.
- **Lessons or limitations:** A framework's idiomatic extension point can still break a project rule; constructor injection from the composition root kept the theme explicit.

### 200. The Neon Arcade look, step 2: glass cells on the dark ground, faster Merge (2026-12-02, César Sánchez)

- **Task:** Task T2 of `odd/tasks/neon-arcade-look.md`, plus the member's request while it was built: "Animations on merge should be a bit faster".
- **Branch / PR:** `feat/neon-arcade-look-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "It held" (the phone check of entry 198, which let the look go on) and "Animations on merge should be a bit faster".
- **Result:** `ICellStyle` (Strategy) draws one cell from its outline and color; `GlowCellStyle` draws it as opaque dark glass tinted with the color, a bright core, and a lit outline with a soft glow, shrunk a little so neighbours never touch, so any cell shape works. `BoardPainter`, `BoardMotionPlayer` and the tray's `DraggablePiece` draw every cell through the style `GameTheme` carries, and the painter's `edge` is gone. Tile numbers are white Fredoka with a shadow. The Lines, Merge and Fit screens sit on the look's gradient with a see-through app bar, and each board sits in a framed tray (`GameTheme.framed`); the board's size leaves room for the frame (`GameTheme.framing`), which two Fit tests caught when the frame first pushed the rotate buttons off their small test screen. `BoardMotionPlayer` takes each motion's length, and Merge's are 150 ms instead of 220 ms.
- **Verification:** A new test checks that the board draws every cell through its style. `flutter analyze` and `flutter test` pass in `app` (91).
- **Team changes:** The member asked for faster Merge animations.
- **Lessons or limitations:** A translucent style breaks painting a cell again during a motion, since the old cell shows through; the glass is laid on the board's color so it stays opaque.

### 201. What the phone showed of the glass cells (2026-12-02, César Sánchez)

- **Task:** Fix what the member saw on the phone after step 2 of the look.
- **Branch / PR:** `feat/neon-arcade-look-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Some merge merges don't produce sounds, there is a delay from the addition, the old value overlaps or is seen for a moment before it updates, also every moved cell leaves their glowing outline, similar to the other light gray issue on the borders. Also menu could also use the new font right?"
- **Result:** Sounds: `audioplayers`' low-latency player stays marked as playing after a sound ends, so a second play of the same cue was ignored (read in `audioplayers_android` 5.3.0, `WrappedPlayer.play` and `SoundPoolPlayer.start`); `AudioPlayersOutput.playSound` now stops the cue's player before playing it. Old value: `MergeChoreographer` turns `TilesMerged` into an `AppearMotion` of the merged tiles with their new values instead of a `PulseMotion` outline, and `BoardMotionPlayer` lands a new cell 15% large in full color, settling to its size, instead of growing it from nothing, so the new number covers the old one at once (Lines' placed pieces land the same way, part of step 3). Glow trails: `GlowCellStyle` lays the whole cell in the board's color first and keeps its glow inside the cell's outline, so a cell painted again hides its old glow. Font: the whole app's text is Fredoka now, display text heavier.
- **Verification:** The Merge choreographer test now expects the merged tile to appear with its value. `dart analyze --fatal-infos` and `dart test` pass in `adapters` (232, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (91). The phone was not connected, so these wait for the member's check.
- **Team changes:** None; the member reported the problems.
- **Lessons or limitations:** The kept "old number for half a second" finding of entry 197 was visible enough to fix; a glow drawn outside a cell needs the cell to own the space it glows in.

### 202. The look's branch checked before its pull request (2026-12-02, César Sánchez)

- **Task:** Close `feat/neon-arcade-look-cesar-sanchez` as its own pull request: the member accepted it ("If these changes belong on another branch like the one coming next then this branch is accepted and fix on the other one") and asked to "Keep following the conventions on code-review".
- **Branch / PR:** `feat/neon-arcade-look-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram; the `verifier` and `extensibility-reviewer` subagents on `claude-sonnet-5-5`.
- **Prompt:** "Liked most of it, but found a few caveats […] If these changes belong on another branch like the one coming next then this branch is accepted and fix on the other one. […] Keep following the conventions on code-review"
- **Result:** The README's Strategy row and the layer diagram (re-rendered) name `ICellStyle`, `GlowCellStyle` and `GameTheme`. Fixed from the review: a cleared Lines cell faded again (the empty cell is drawn on a layer whose opacity follows the motion, since a style draws opaque colors only, now stated on `ICellStyle`); a landing cell is clipped to its own cell, so it no longer covers its neighbours' edges; a board's scale never goes below zero on a screen too short for its frame; the Material text theme merges a heavier weight instead of a helper with a nullable parameter (rule 8); tile numbers use `GameTheme.displayFont` instead of the literal; the board's color is written once for the board and its glass; `PulseMotion`'s doc no longer claims merged tiles; the new painter test cites GEN-08 (a new look is a new class), the closest requirement; import order and a long doc line.
- **Verification:** `verifier`: every CI command passes (`domain` 613, `application` 125, `adapters` 232 with 5 skipped, `app` 91). `extensibility-reviewer`: no blockers; the engine was not touched. Import checker: no violation in 321 files. `/code-review medium`: ten points; seven fixed as above, three kept and listed in the pull request (the whole board repaints its blurred glow on every motion frame; each sound waits for its player's stop before playing; one color list per game in `GameTheme`).
- **Team changes:** The member accepted the branch and sent the new caveats to the next one, `feat/neon-arcade-screens-cesar-sanchez`.
- **Lessons or limitations:** A style that paints opaque cells changes what a color's alpha means to its callers; saying so on the interface turned a silent regression into a rule.

### 203. The look's screens, first caveats: tray, Merge swipes, language placeholder, credits (2026-12-02, César Sánchez)

- **Task:** Start `feat/neon-arcade-screens-cesar-sanchez` with the caveats the member found on the phone.
- **Branch / PR:** `feat/neon-arcade-screens-cesar-sanchez`, stacked on `feat/neon-arcade-look-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "both on fit and lines once a piece is used it takes a while before being removed from the tray, […] remember to also add the place-holder for language in the options and summarize the credits. Also inputs made under the board on merge should count, or the board goes in the middle or something."
- **Result:** Lines and Fit empty a tray slot as soon as its piece is dropped on a board cell, instead of when the move's motions end, and show it again if the move is refused. Merge's swipe area is the whole screen under the app bar, with the board centred in the room under the header. The settings pop-up shows a "Language" row with a dropdown greyed out on English, "Spanish coming soon" (APP-11's placeholder, changing nothing), and three short credits: "Look: ours, inspired by Block Blast-style games.", "Sounds: made by the team.", "Font: Fredoka (Open Font License)."
- **Verification:** New tests: a swipe below Merge's board slides (seen failing on the old screen first), and the language choice shows English and is disabled. `flutter analyze` and `flutter test` pass in `app` (93).
- **Team changes:** None yet; the home screen, the win screen, the pause card and the line-clear light bar follow on this branch.
- **Lessons or limitations:** The tray waited for the presenter's next view, which comes only after every motion; showing the drop at once is the screen's own state.
- *Note (2026-12-02):* the member found the centred Merge board too low ("either put it back where it was and just let it accept inputs from outside of it, like the thouch sscreen is extended down, or find a way to center it"); the board is back under the header, and the swipe area still runs to the bottom of the screen.

### 204. Fit's next level stuck paused (2026-12-02, César Sánchez)

- **Task:** Fix a bug the member found on the phone in Fit.
- **Branch / PR:** `feat/neon-arcade-screens-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Found an issue on Fit, when going to another level from the \"Next level\" button, the timer does not work, and th pieces cannot be placed"
- **Result:** "Next level" pops the won level's screen and opens the next one at once; the old screen is disposed a moment later, after its exit animation, and its `PauseOnLeave` paused "the current match". Every Fit level shares one match slot, so the pause landed on the new level, whose screen was never told: the clock stood still and every drop was refused. Each match screen (Lines, Merge, Fit) now pauses on leaving only a match it shows as playing (its own `_phase`), so a won, lost, paused or not yet shown screen never touches a newer match.
- **Verification:** A new Fit test wins a level, closes its screen and checks that no pause was asked (it failed first, with one pause). A first try read the view model, which a level that never started does not have; an existing test caught it. `flutter analyze` and `flutter test` pass in `app` (94).
- **Team changes:** None; the member reported the bug.
- **Lessons or limitations:** A shared slot makes "the current match" ambiguous for a screen on its way out; the screen's own phase is the narrowest guard that needs no new type. Leaving a playing level by Back and opening another within the exit animation could still race; no one has seen it.
- *Note (2026-12-02):* the member tried that case by hand and found it cannot happen ("there seems to be an input buffer or delay"): a screen takes no touches while its page transition runs, and the old screen is disposed when it ends.

### 205. The Featured + tiles home screen (2026-12-02, César Sánchez)

- **Task:** Replace the carousel with the chosen home layout: a featured game in a big card, the other games as tiles, and a dock.
- **Branch / PR:** `feat/neon-arcade-screens-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Is the Menu done yet?", then the member's answers to Claude's questions: the featured game saved "In the settings file", the names "HomePresenter, IHomeView, HomeViewModel", and earlier "whichever tile is selected with the last selected one remaining at startup".
- **Result:** `AppSettings` gained `featured` (a `GameId`, Lines by default) with `withFeatured`; `SettingsJsonMapper` writes it and reads a file without it as Lines (high-risk item 1: the settings file's format). `HomePresenter` (adapters) shows the featured game and, when a tile is tapped, shows the new one at once and saves it through the settings use cases; `IHomeView` and `HomeViewModel` carry the game's id as text. In the app, `GameEntry` became a plain description of a game (id, title, color, the screen it opens, and its emblem: four hexagons drawn through the look's cell style); `HomeScreen` shows the suite's name, a `FeaturedGameCard` (emblem, name, Play), a `GameTile` per other game and greyed tiles for the games still being built, and a `HomeDock` with the leaderboard, account and settings buttons. `main` gives each entry its game's own id and a color from the look. APP-01 is done; the layer diagram names the new classes.
- **Verification:** New tests: the settings file keeps the featured game and an older file reads as Lines (adapters), the presenter keeps and shows a picked game, and the home screen opens on the kept game, features and keeps a tapped tile, opens the featured game on Play, ignores a coming-soon tile and opens the settings; the carousel's tests were removed with it. `dart analyze --fatal-infos` and `dart test` pass in `application` (125) and `adapters` (235, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (93); the import checker finds no violation in 327 files.
- **Team changes:** The member chose where the choice is saved and the names. Not done yet: each tile showing the game's best, which the first proposal mentioned.
- **Lessons or limitations:** Keeping the screen's game id as text let the home screen stay free of domain types while the id still matches the one each game's progress is kept under.

### 206. Win and defeat screens in the look, with Fit's stars drawn (2026-12-02, César Sánchez)

- **Task:** "make winning screen a bit better once you change the menu" and "when winning a fit level i think there should be the stars visually not just text".
- **Branch / PR:** `feat/neon-arcade-screens-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Also when winning a fit level i think there should be the stars visually not just text", then the member's choices in Claude's questions: "Three stars that pop in" and the name `StarRating`.
- **Result:** `StarRating` draws a level's three stars, the earned ones lit in the look's accent with a glow, the others dim outlines; they pop in one after another (an overshooting scale), show at once when the phone asks for less motion, and read "2 of 3 stars" to a screen reader. `VictoryScreen` is drawn in the look (the gradient, a glowing "You win!", an accent Play button) and takes an optional `badge` above the result, which Fit fills with its `StarRating`; `DefeatScreen` sits on the same ground. The three match screens pass their look to both. The stars play no sound of their own: the win jingle already plays as the screen opens.
- **Verification:** A new test checks the stars' label. `flutter analyze` and `flutter test` pass in `app` (94).
- **Team changes:** The member chose the popping stars and the name.
- **Lessons or limitations:** A badge slot kept the victory screen game-agnostic: only Fit knows it has stars.

### 207. The UI and Sound Map report (2026-12-02, César Sánchez)

- **Task:** "give a report in the form of an artifact about the how the whole UI/Sound works in order to undestand it, only include as far as the use cases in terms of layers", following the team's earlier Layer Map page.
- **Branch / PR:** None (a private page, "HexaBlock UI and Sound Map"; no repository file changed)
- **Tool:** Claude Code, `claude-opus-5-5`, with the Artifact tool and Engram.
- **Prompt:** The request above, then the member's corrections: "Change […] lines to properly reflect UML, and do add the applications to domain after the other one", "There is a visual bug on the artifact, after each small diagram on top there is a huge empty gap, i also meant to add the UML arrows also to the flow", "I do not like those diagrams, i lked them before, i did not mean sequence diagram, just that the arrows used should be UML to see the direction of dependency", "Use proper use, inheritance and implements arrows please, am i seeing classes in application that depend on adapters?? and adapters that depend on framework???", "Fix readability" (with two screenshots) and "Also include a map for all the widgets and general flutter work".
- **Result:** One page with every phone-test finding (P1 to P12) with its cause, fix and commit, and the points kept on purpose; two flow diagrams (a Lines move with its sounds and motions; music, pause and mute) with numbered steps; the three outer layers as they are; and three clickable class maps (frameworks to application, 85 classes; application and domain, 73, read from each application file's imports; the Flutter app's widgets with the Flutter classes and adapter interfaces they use, with notes on how the Flutter side is built). Every arrow is one of three UML arrows (use, implements, inheritance) pointing from the class that depends to the type it depends on; where a call goes outward, the diagram shows the inner layer's interface and the outer class implementing it.
- **Verification:** A script checks that no map arrow points outward across a layer and that every arrow names a class on its map; the page's script passes a syntax check after each revision.
- **Team changes:** The member corrected the page six times, listed in the prompt. Claude's mistakes along the way: the first flows drew calls from caller to callee, so some arrows pointed outward, and the first map gave `SessionObservers` two outward arrows, both against the dependency rule the page explains; the small legend icons were stretched by the diagrams' sizing rule; and a request for UML arrows was read as a request for sequence diagrams.
- **Lessons or limitations:** A diagram about layers has to draw dependencies, not calls: an outward call is drawn as the interface it goes through and the class that implements it.

### 208. Home preview, tiles in place, the game header, and the load stutter (2026-12-02, César Sánchez)

- **Task:** Three requests after the member tried the new home, plus the header they liked in the proposals.
- **Branch / PR:** `feat/neon-arcade-screens-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "In the images on the UI artifact you showed a small kind of preview of a game, but you did not add it. Also do not switch the tiles, just make them a bit grayed out when they are selected, they do not lose their place. Also games seem to take a second to load, why? it seems like stuttering" and "Also liked this design for the buttons, scoring and best score" (a screenshot of the proposals' game screen), with the name `MatchHeader` chosen in Claude's question.
- **Result:** Stutter: the phone's log showed the use cases are not the cause (a level starts in 5 ms, a match is read in 0 ms, the settings in 13 ms); the board, a blurred glow per cell, was repainted whole on every motion tick and on every frame of a screen's page transition. `BoardMotionPlayer.over` now paints the board once behind a repaint boundary and the motions on a layer of their own, the only one repainted on each tick; `BoardPainter` lost its overlay. Preview: `GameEntry` takes the cells of a small radius-3 board (and Merge's numbers) that `main` gives each game, drawn in the look inside the featured card. Tiles: every game keeps its tile in a fixed order; the featured one is greyed and says "Featured". Header: `MatchHeader` puts the buttons as rounded squares at the top left, a crown and the best score in the accent at the top right, and the score large in the middle (grouped "1,240"); Lines and Merge use all of it, Fit puts its moves and time in the corner, so its header stays one row.
- **Verification:** A new test checks that a tile keeps its place when its game is featured; the screen tests now read the score and the best by key. `flutter analyze` and `flutter test` pass in `app` (95). Whether the stutter is gone is for the member to see on the phone: no frame timing was measured.
- **Team changes:** The member asked for the preview, the fixed tiles and the header, and chose the name.
- **Lessons or limitations:** Timing the use cases first ruled out the logic in a minute; painting cost is the next suspect when every cell draws a blur.

### 209. Previews that show each game's real board, and a best score that stays put (2026-12-02, César Sánchez)

- **Task:** Two corrections from the phone.
- **Branch / PR:** `feat/neon-arcade-screens-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Hexa merge menu image does not properly reflect the game, nor does Hexa Fit's" and "Also the best seems to move over to the left when there is no undo or redo option, fix that, it should stay in one place".
- **Result:** The previews were invented: every game drew Lines' radius-3 hexagon. `GameEntry` now takes the preview's cells as `CellView`s, laid out by the same `HexBoardLayout` as the game's screen, and draws them with the same `BoardPainter`; `main` gives Lines its radius-4 board with a few pieces, Merge its radius-2 board with numbered tiles, and Fit level 6's real figure (`fit-06`) with three of its four pieces placed as its own pieces tile it (a tiling Claude found by a short search over the level's pieces and turns). The best score moved because the header split its free room evenly between a spacer and the corner; the corner now takes all the room and keeps to its right edge.
- **Verification:** A new test shows a header with three buttons, then one, and checks the best's right edge does not move. `flutter analyze` and `flutter test` pass in `app` (96).
- **Team changes:** None; the member reported both.
- **Lessons or limitations:** A preview is only honest when it is drawn from the game's real board and painter, not from a stand-in shape.

### 210. Point 7 of the checklist: the pause card, the other screens, the line clear and the score pop (2026-12-02, César Sánchez)

- **Task:** Answer whether the project asks for endless modes, list what to check on the phone, and work through checklist point 7 (the look's remaining steps).
- **Branch / PR:** `feat/neon-arcade-screens-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "Does the project mention anything about infinite modes? Also give a list of what to check in this build. And while we are at it let's handle point 7. And the \"still to do\" or are those things basically point 7", then "I do really like the cleared line animation in the artifact, that would be nice".
- **Result:** The assignment asks for Lines and Merge "en modo partida sin fin" with a high score (APP-04); Merge's spec ends the game at 2048 (MRG-08), so whether Merge should go on after a win is left to the team. `PauseOverlay` became a card over the blurred board: "Paused", a big accent Resume, then Restart and Back to menu (its keys kept). The level grid, account and leaderboard screens sit on the look's ground. A cleared line now empties as a bar of light sweeps across it, each cell flaring white and throwing five sparks as the bar passes, the clear taking twice a motion's length, as on the proposals page. The score shows the points gained rising as "+N" (`MatchHeader`). A phone set to reduce motion shows every board change at once and no rise; the setting is read in `didChangeDependencies`, because a level that never started is disposed before its first build, which an existing test caught.
- **Verification:** A new test checks the "+N" appears when the score goes up; it also guards a first version that would have thrown at run time (a `Positioned` wrapped in an `AnimatedBuilder` instead of being the `Stack`'s own child), which Claude found reading its own code before any test reached it. `flutter analyze` and `flutter test` pass in `app` (97).
- **Team changes:** The member asked for the clear animation of the proposals page. Left: combo words for two or more lines (the screen does not know how many lines a move cleared), Merge after 2048, and points 7.2 (screen sizes) and 7.4 (tuning Fit's levels).
- **Lessons or limitations:** Reading a framework value in a lazily built field ties it to whenever the field is first touched, which can be during disposal.

### 211. Faster boards, combo words, any screen size (2026-12-02, César Sánchez)

- **Task:** The member's next requests: performance in long Merge games and on entering Lines, combo words, checklist 7.2, and the Merge endless option.
- **Branch / PR:** `feat/neon-arcade-screens-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "when there are many things, like in a long merge game, the game lags a bit, is there any way to improve performance? and yes, add an option to go infinite on merge that just waits until loss, how expensive is the change? Eh combo words are nice, just simple ones. 7.2 should be possible but it will be tested on phone only, move 7.4 to later", "on this build entering a hexalines game slows the game down a lot for a solid second", and for Merge, "Option 2, but then move this decision to later, there are enough PRs for now".
- **Result:** Performance: Merge's saved match does not grow (one move of history), so the cost was drawing. The pause card's backdrop blur re-blurred the whole board on every frame of a screen's opening, and a kept match opens paused, which is why entering Lines slowed; the card now sits on a plain veil. Each cell's glow is two faint wide strokes instead of a blur. Combo words: `VanishMotion` carries how many lines a clear made (`IMotionPlayer.vanish` gained a `lines` parameter, an adapters interface), `LinesChoreographer` passes `LinesCleared.lineCount`, and the screen shows "Nice!", "Great!" or "Superb!" over a clear of two, three or more lines. 7.2: the app stays in portrait, system text grows up to 1.3 times, and the win and defeat screens scroll on short screens. Merge endless: Claude priced three designs (a Classic/Endless toggle, keeping playing after 2048, endless only); the member picked keeping playing after 2048, an engine change, and moved it to a later branch.
- **Verification:** The Lines choreographer test now checks the clear carries two lines. `dart test` passes in `adapters` (235, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (97). Screen sizes and the performance are for the member to check on the phone.
- **Team changes:** The member chose simple combo words, testing 7.2 on the phone only, moving 7.4 and Merge endless to later.
- **Lessons or limitations:** A backdrop blur is cheap to write and costly to draw: under a page transition it runs on every frame.
- *Note (2026-12-02):* the member found the clear "not too similar to the one in the artifact" and that "diagonal clears are still horizontal": the bar always swept left to right across the screen. It now runs along the cleared line's own axis (between its two farthest cells), and each cell brightens in its own color, swells and dissolves into sparks as the bar passes, instead of fading under a white glow (7dd3fc2).
- *Note (2026-12-02):* the member found that two adjacent lines cleared together, or lines on different axes, shared one bar. The cleared cells are now grouped into the lines they make (rows of at least three cells along one of the axes found between neighbouring cells), lines on the same axis lying side by side merge into one wide sweep, and each sweep has its own bar; cells in no line get a sweep of their own. Not yet seen on the phone.

### 212. Pre-PR checks of J1 and J2, and the review's fixes (2026-12-03, César Sánchez)

- **Task:** Run the four pre-PR checks of AGENTS.md on the J1 and J2 pull requests (#49, #50), fix what they confirmed, and write a comment for the pull request.
- **Branch / PR:** `feat/neon-arcade-match-screens-cesar-sanchez` (#50)
- **Tool:** Claude Code, `claude-opus-5-5`, with the `verifier` and `extensibility-reviewer` subagents (`sonnet`, effort medium) and Engram.
- **Prompt:** "Run them and give me a comment to add to the PR to note the update."
- **Result:** The verifier, the import checker (no violations in 329 files) and the extensibility reviewer (no blockers) passed. `/code-review medium` confirmed four bugs, fixed here: the clear grouped any row of three or more cleared cells into a line, so three side-by-side lines also drew bars across them (a row now counts only when it fills a whole row of the board, LIN-05); a screen left while its match was still opening no longer paused it (only a won, lost or already paused screen skips the pause now); Merge's swipe area covered the header, so a drag on its buttons slid the board (it now covers only the area below the header); and the featured game showed before its save, so a failed save showed a choice that was not kept (it shows after the save, or the kept one on failure). Nits: the motion length is a field instead of being read back from the controller, the stars' stagger follows their count, `MatchHeader.best` takes only the accent color (rule 8), two doc comments went back above `_motion`, and the credits say "Sounds and music".
- **Verification:** `dart format`, `dart analyze --fatal-infos` and `dart test` pass in `adapters` (235, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (97); the import checker finds no violations. The clears are for the member to check on the phone.
- **Team changes:** None yet.
- **Lessons or limitations:** A threshold that "looks like a line" fails on the case it was not tried on; comparing against the board's own rows needs no threshold.

### 213. Clearer names for the history, the saved match and the requests (2026-12-03, César Sánchez)

- **Task:** The member did not follow `IActiveMatch` and its holder, `ICommandHistory` against `IHistoryRecord`, or `MatchRecord` against `MatchRecorder`, and asked for scenarios, then whether names on any layer should change.
- **Branch / PR:** `refactor/clearer-names-cesar-sanchez`, stacked on J2 (#50)
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram and the claude-artifacts server.
- **Prompt:** "i still dont get any ActiveMatch and what \"replace\" means there, I believe there has to be a rename on ICommandHistoy and IHitoryRecord, maybe even on activematch", then "Are there any other rename cadidates on any layer?", then "Approved the option A on the previous table, and in this one only the Requests, PieceColor, GameResult is fine i think, the turns are fine as they are too. Do a smaller renamin branch from J and give title and descripton".
- **Result:** A one-page explainer of the four layers with a scenario per question (the "HexaBlock Suite, layer by layer" artifact). Claude proposed two names for each confusing type, checked that the assignment names none of them (it names the match states and `GameEngine`, which stay), and listed five more candidates; the member chose. Renamed types and their files: `ICommandHistory` to `IUndoHistory`, `IHistoryRecord` to `IMoveHistory`, `IActiveMatchHolder` to `IActiveMatchSetter`, `MatchRecord` to `SavedMatch`, `MatchRecorder` to `SavedMatchConverter` (and the `recorder` variables and prose to `converter`), the three `…MatchRecordJsonMapper`s to `…SavedMatchJsonMapper`, `CurrentMatch`, `CurrentProgress` and `CurrentSettings` to `…Request`, and Lines' cell type `Color` to `PieceColor`, so `main` no longer imports it under a prefix to dodge Flutter's `Color`. The README, `docs/`, the specs, the hexa-diagrams skill and ten diagram sources follow, and their PNGs were rendered again. Kept on purpose: `IActiveMatch`, `InMemoryActiveMatch`, `CommandHistory`, `CurrentSession`, `GameResult`, `LinesTurn`, `MergeTurn`, and the `holder` variables.
- **Verification:** `dart format`, `dart analyze --fatal-infos` and `dart test` pass in `domain` (613), `application` (125) and `adapters` (235, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (97); the import checker finds no violations. Only names changed: no behavior, and the saved JSON format is the same. The extensibility review (a `sonnet` subagent, effort medium) and `/code-review medium` both caught the `recorder` to `converter` sweep renaming unrelated locals (a Flutter `PictureRecorder`, test views and listeners that record), and `linesRecorder`/`mergeRecorder` left half-renamed; those locals went back to `recorder`, the two became `linesConverter`/`mergeConverter`, a test dropped the `as lines` prefix, and the README's AOP snippet now matches `main`.
- **Team changes:** The member picked option A of the first table, the request names and `PieceColor`, kept `GameResult` and the turns, and named the branch.
- **Lessons or limitations:** A name that is accurate to the pattern (a "record" of a "history") can still hide what a class is for; scenarios showed which names misled before any rename.
- *Note (2026-12-03):* the member then chose "i want replace, and yeah change the variables": `IActiveMatchSetter.hold` became `replace` (the in-memory slot, the test fake, the two use cases that call it, the class diagram and the README), and every variable or parameter holding a `SavedMatch` became `savedMatch` (`savedMatches`, `savedMatchAfter` in a test), with the prose that called it "the record" now saying "the saved match". Checks as above, all passing.

### 214. The teammate's review of the stack: fixes before the merge (2026-12-03, César Sánchez)

- **Task:** The teammate reviewed the stack #35 to #50 together and asked, before merging, for four fixes in a pull request on top of #50, the review level in `AGENTS.md` worded as a suggestion (#39), and two nits (#36). Claude also ran a strict check of the teammate's backend pull request #25, posted as a review there.
- **Branch / PR:** `fix/stack-review-cesar-sanchez`, stacked on #51
- **Tool:** Claude Code, `claude-opus-5-5`, with the `extensibility-reviewer` subagent (`sonnet`, effort medium), `/code-review medium` and Engram.
- **Prompt:** "Check backend and game pr comments and latest PRs (new ones)", then "run a strict check like the one done on me on his PRs", then "Yes do that" (post the backend review, start the fixes), then "Commit push and PR for review".
- **Result:** Each fix's test was written first and seen failing. (1) `HttpProgressSyncGateway` again leaves out, silently, a best its mapper cannot write, so a Fit best with no level kept by an older build no longer fails every sync; the test that pinned the throw is replaced. (2) `FitScreen` shows the spinner while a restart's level opens, so the left level's Resume cannot be pressed. (3) `MatchPresenter` still pauses or resumes at once, but shows the match only once the change being shown, and any change begun meanwhile, is over, so a winning move's motions and end screen play out first. (4) `MatchPresenter.pause` asks only a match being played, so leaving the app right after a win no longer plays the refusal sound. `AGENTS.md` now says `/code-review` (medium suggested; whoever runs it picks the level for the change). Nits: a doc line rewrapped to 80 columns, a repeated `// Rule: API-01.` removed.
- **Verification:** `dart format`, `dart analyze --fatal-infos` and `dart test` pass in `domain` (613), `application` (125) and `adapters` (237, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (98); the import checker finds no violations. The extensibility review found no blocker. `/code-review medium` confirmed one regression of this branch, fixed here: a pause that found a newer change running relied on that change's show, which a refused change never makes. Kept, with reasons in the pull request: a pause read and a winning move can still interleave in one async gap; a pause during a restart misses the new match and an old Fit presenter can still draw after a restart (both from before this branch); the gateway catches any `ArgumentError` from the mapper.
- **Team changes:** The member approved the branch name and chose what to fix.
- **Lessons or limitations:** A rule built on "only a bug makes this" forgot data written by older builds; a reviewer reading the whole stack at once caught it.
- **Note (2026-12-03):** Entry 215 replaced fix (2) and fixed the findings kept here: Fit restarts through its own controls instead of showing the spinner, the presenter runs its requests one at a time, and the mapper gives back an `Optional` instead of throwing.

### 215. The kept review findings fixed before the push (2026-12-03, César Sánchez)

- **Task:** Fix the four findings entry 214 had kept for later instead of listing them in the pull request, then commit, check and push.
- **Branch / PR:** `fix/stack-review-cesar-sanchez`, #52
- **Tool:** Claude Code, `claude-opus-5-5`, with `/code-review medium` (run four times) and Engram.
- **Prompt:** "Do not wait for follow up, fix them now , commit, check and then push is working with no issues", then "yeah I do want 2 to 4 fixed".
- **Result:** (1) `MatchPresenter` runs what it asks of the match (a move, an undo or a redo, a restart's deal, a pause, a resume) one request at a time, in order, and a pause or a resume reads the phase and acts in the same turn, so a pause and a winning move can no longer interleave, and a pause asked during a restart pauses the new match. No interface changed: `IPausable` keeps only `pause` and `resume`. (2) Fit restarts through the controls it already holds, and `IMatchControls.restart` gives back whether the restart ran; the Fit screen clears the pieces' turns again once the level is dealt. A screen left or hidden while a restart is under way still sends its pause, which waits for the deal. (3) The Fit level's clock is started once and keeps running across a restart. (4) `IMarkMapper.toMark` gives back an `Optional`, empty for a Fit best with no level, so the gateway no longer catches an `ArgumentError`. The class diagram shows `restart() Future~bool~`.
- **Verification:** `dart format`, `dart analyze --fatal-infos` and `dart test` pass in `domain` (613), `application` (125) and `adapters` (240, 5 skipped); `flutter analyze` and `flutter test` pass in `app` (99); the import checker finds no violations. The test for a restart hidden meanwhile was first seen passing on the old code, because the deal finished inside the tap; it now holds the deal open, and was seen failing without the fix and passing with it. The `/code-review medium` runs found a closed screen's late pause, turns overwritten after a restart, a stale paused view that Resume could not clear, and a misplaced doc comment, all fixed here. Kept, with reasons in the pull request: a deal from a closed screen can still land on the slot of a newly opened one (from before this branch), and a pause waits behind a move's save.
- **Team changes:** The member asked for the fixes instead of a follow-up and asked for the reasoning behind the request queue.
- **Lessons or limitations:** A widget test that only waits two frames passed on the code it was meant to catch; checking it on the old code first showed that.

### 216. The team's match feedback, built in one unattended night (2026-12-03, César Sánchez)

- **Task:** Build the team's requests: the time in Lines and Merge, the end of a match as a pop-up, a losing animation for Lines, every Fit piece in view, and an endless mode for Merge. The member planned it, made the main choices, and left Claude to run it alone overnight.
- **Branch / PR:** `feat/match-feedback-cesar-sanchez` (local, not pushed)
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "también añade el timer al lines y merge" with the team's list, then "no vas a correr PR, no vas a subir nada… corre council para todas las decisiones que toquen el dominio".
- **Result:** (1) The Fit clock became a shared `ElapsedTime` widget, and the Lines and Merge view models carry the playing time their headers now show. (2) Victory and defeat are pop-ups over the board (`VictoryOverlay`, `DefeatOverlay`), drawn as the pause's card, now the shared `MatchCard`; `MatchEndOverlay` picks one by phase, in place of the pushed screens of `openMatchEnd`. (3) A Lines match lost under the player's eyes fills its empty cells row by row from the bottom (`BoardFill`, 1.2 s) before the defeat pop-up; reduce motion, or a kept match reopened lost, shows it full at once. (4) After a council of five advisors and five reviewers, Fit offers every piece of the level at once (FIT-03 and FIT-04 rewritten first): `FitFactory` sizes the tray to the level's piece list, and the screen wraps the tray at four slots a row. (5) The same council turned the team's "endless Merge" into one endless game rather than a separate mode (MRG-08, MRG-10 and MRG-14 rewritten first): `MergeRules.evaluate` never wins; a merge that makes 2048 raises the new event `TargetReached`, which `MergeChoreographer` plays as a `CelebrateMotion` ("2048!" over the tile, through the new `IMotionPlayer.celebrate`). No engine interface changed.
- **Verification:** format, analyze and tests pass in the three packages and the app; the verifier, extensibility-reviewer, Clean Architecture check and a medium code review ran, and the review's one real bug (the Lines fill never repainted the board) was fixed with a test.
- **Team changes:** None; the member would not change anything.
- **Lessons or limitations:** Merge became endless because it was a rule the team had doubts about: whether a game ended or not, given what the assignment says. It says it should have no end, and before it had one, so only one rule of the variant had to change, and nothing big depends on it. That is the advantage of a decoupled architecture: an abstraction keeps us from depending on servers and other things, so changing a rule takes only a small change.
- **Correction (2026-12-07):** the branch was pushed and merged as #53; entry 217 changes its Merge rule again.

### 217. The review of #53: Merge wins at 2048 and goes on, and the small fixes (2026-12-07, César Sánchez)

- **Task:** Build what the teammate's review of #53 asked for in a follow-up: Merge's first 2048 wins and the player may keep playing, the target celebrated once per match, and the review's smaller notes (the Lines fill's repaints and header, the Fit tray on short phones, test gaps, docs).
- **Branch / PR:** `feat/merge-keep-playing-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "no hace falta el plan visual. hazlo" (Translation: "no need for the visual plan. Do it."), after choosing, among the options Claude gave, to win at 2048 with "Keep playing" over keeping the endless game of 2026-12-04 or asking the professor.
- **Result:** MRG-08, MRG-10, MRG-12 and MRG-14 rewritten first. Two new engine classes and no engine file edited: the outcome `ContinuableWon` leads to `ContinuableVictoryState`, a victory whose `resume` goes back to playing. `MergeState.targetReached` and `MergeTurn.madeTarget` make only the match's first target tile announced and winning; with no slide left the win is final (`Won`). The saved Merge format keeps both, and reads a match saved before them as one that has not made the target. The Merge victory pop-up offers "Keep playing" and "New game" (`VictoryOverlay.extraAction`), and `MatchPresenter.resume` now also acts on a won match. The Lines fill repaints once per row (`BoardFill.filledRows`), and the headers no longer show a new-game button behind the pop-ups. The Fit tray shrinks to fit under the board without scrolling the screen, down to 40 dp squares, with 48 dp turn buttons. README, requirements, `states`, class and extensibility diagrams updated; the PNGs are not re-rendered.
- **Verification:** format, analyze and tests pass in `domain` (629), `application` (125), `adapters` (246, 5 skipped) and `app` (130); the import checker finds no violations. The short-phone Fit test and the 48 dp test were seen failing on the old screen. Claude's first version of "Keep playing" did nothing: `MatchPresenter.resume` only resumed a paused match, and the screen test used fake controls, so it passed. Claude found it reading the presenter before the review; a presenter test on a won Merge match was seen failing on the old code and passing with the fix. A `/code-review medium` then found three more, fixed here: "Keep playing" said nothing when the winning move left no slide (it now tells the player the game is over), the Fit tray could shrink its squares to nothing on a very short screen, and the new save format version would have dropped every kept Merge match on update (the version stays and the old state still reads); and two docs the change made false (`MatchPhase.victory`, `ResumeGameUseCase`). Kept, with reasons in the pull request: the new playing-time tests cite no rule ID, since the time is not a game rule.
- **Team changes:** The member chose the win with "Keep playing", approved the names, chose that a won match closed before keeping playing is forgotten, and chose shrinking the Fit tray over keeping its scroll.
- **Lessons or limitations:** This way we don't touch the engine; we only add new classes.

### 218. The deployed backend's address in Getting Started (2026-12-07, César Reyes)

Numbered 218 because entry 217 is on `feat/merge-keep-playing-cesar-sanchez`, not merged yet.

- **Task:** On the phone the leaderboard did not load: the APK had been built without `HEXA_API_BASE_URL`, so it called `localhost`, the phone itself.
- **Branch / PR:** `docs/public-api-url`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "vas a actualizar la app para que pueda leer el backend" (you will update the app so it can read the backend), then "pone esa nota … como que ahora para [conectar con] el servidor, tienen que poner esto a la hora de compilar" (write that note: to reach the server, they have to pass this when building).
- **Result:** Getting Started names `hexablock-api-pro5.onrender.com` in place of `<deployed backend>`, and says the free plan sleeps. Claude first built the APK against `hexablock-api.onrender.com`, guessed from the service name; that service is another project's, which Claude noticed because its login asked for a username, and stopped the build before it was installed.
- **Verification:** a release APK of `main` built with that address was installed on the member's phone, and the leaderboard loaded.
- **Team changes:** The member noticed the first APK was not the latest version and asked for `main`; asked not to push anything yet; chose to write the URL in the backend and the build command in the game's README.
- **Lessons or limitations:** The app on the phone did not reach the backend because the server's address was never in the build. The first attempt with `hexablock-api.onrender.com` was wrong because it was another project's server, not ours.

### 219. A skill that points to the approved UI design (2026-12-07, César Reyes)

- **Task:** Keep the UI design approved in a claude.ai Design artifact usable as the reference for every later UI change, by any agent working on the repository.
- **Branch / PR:** `chore/ui-reference-skill`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "y haz la 3 porque yo lo voy a proponer luego en una rama que tendrá su pr" (Translation: "and do option 3, because I'll propose it later in a branch with its own PR"), after Claude offered three ways to keep the design: a memory note, a local copy, or a project skill.
- **Result:** A new skill, `hexa-ui-reference`, links the artifact and says how to read it, maps each design board to the screens and widgets under `app/lib`, lists the rules to take as is (theme colors, soft glow, skeleton loading, motion with no start delay, the cold-start splash) and what the team has not decided (Spanish text, new packages and fonts, rules not in the specs). AGENTS.md lists it in the skills table.
- **Verification:** The board-to-code map was checked against the files in `app/lib`, the colors against `GameTheme.neonArcade`, and the fonts against `app/pubspec.yaml`; no code changed.
- **Team changes:** The member chose a skill in the repository over only a memory note and a local copy, and chose the branch name.
- **Lessons or limitations:** A skill in the repository is shared: the teammate can use it, it is remembered between sessions, and it works on a computer without the local copy. The skill points to the design instead of copying it because the design is too heavy, and because a copy would not follow a change made in the artifact, such as a new button color.

### 220. A release build calls the deployed backend by default (2026-12-07, César Reyes)

- **Task:** Entry 218 still left the address to a flag someone had to remember when building; the member did not want it set by hand.
- **Branch / PR:** `feat/release-api-default`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "no quiero que … le cambiaste tú aquí manualmente a quién se conecta" (I don't want … you changed by hand what it connects to), then, out of three options Claude gave, "la opcion b" (option B: the default depends on the build mode).
- **Result:** In `main.dart`, `_apiBaseUrl` without `HEXA_API_BASE_URL` is `http://localhost:3000` in a debug build and `https://hexablock-api-pro5.onrender.com` in any other; the flag still overrides it. Getting Started says so. No test: a Flutter test always runs in debug mode and cannot see the release branch, so the member approved checking it with a real release build.
- **Verification:** format, analyze and the app's 120 tests pass; a release APK built with no flag holds only the deployed address (checked in its compiled code) and installed on the member's phone as an update.
- **Team changes:** The member chose option B out of three, and did not want the address set by hand when building.
- **Lessons or limitations:** The debug build uses this computer to tell the two apart and not overload the deployed API with tests.

### 221. The follow-up of PR #54's review: Merge's keep playing (2026-12-08, César Reyes)

- **Task:** Close points 1 to 6 the reviewer left when approving #54: a victory sound heard twice, a kept-playing match not saved at once, a saved-match mapper that read a broken target as none, a misleading notice when resuming failed, a test name without `_when_`, and stale docs.
- **Branch / PR:** `fix/merge-keep-playing-review-cesar-reyes`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Dime si César dejó algún fix que deba de hacer o algo así parecido" (tell me if César left any fix I should make, or something like that), then the approved plan; when its `SoundCue?` broke rule 7, the member picked the Null Object over an `Optional`.
- **Result:** `SoundCue.silence` with a silent `silence.wav`, played by Merge's "2048!" celebration, so only `MatchWon` plays the victory; `main` keeps Merge's match after a resume; the mapper's legacy arm needs both target fields missing; `_guard` gives whether the action worked, and the "no slide is left" notice needs it; one test renamed, two added; FitRules, TargetReached, the presenter, the keep decorator, APP-09 and three diagrams updated (their PNGs not re-rendered: the Mermaid CLI found no headless Chrome).
- **Verification:** format and analyze clean; tests pass in `domain` (629), `application` (125), `adapters` (247, 5 skipped) and `app` (131).
- **Team changes:** The member chose the Null Object (`SoundCue.silence`) because the planned `SoundCue?` broke a rule in AGENTS.md.
- **Lessons or limitations:** Returning nulls does not look good, so the Null Object pattern is used instead.
  
### 222. The neon 2.5D look, phase 1: visual system and home screen (2026-12-08, César Reyes)

- **Task:** Start moving the app to the approved neon 2.5D design (`hexa-ui-reference`), keeping the layers clean so a later change of look touches one place; this branch covers the visual system and the home screen, stacked on #58.
- **Branch / PR:** `feat/ui-neon-menu`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "quiero cambiar la ui del juego … debe de cumplir arquitectura clean … hazme todas las preguntas pertinentes" (I want to change the game's UI … it must follow Clean Architecture … ask me every relevant question), then the approved plan after eight questions, including a visual effects switch "por defecto encendido" (on by default).
- **Result:** `NeonCellStyle` replaces `GlowCellStyle` (Strategy); `EffectsCellStyle` (Proxy) draws it with or without its blurred glow as the new `AppSettings.effects` says, applied at once through the `IEffectsSwitch` port the settings presenter calls; `GameTheme` gains the design's tokens and Nunito joins Fredoka; the home screen gets the design's header, card, sliding `GamePicker`, `NeonFloor` and `HomeNavBar`, with `NeonPanel`, `PillButton` and `HexIconButton` to reuse. Text stays in English; the card's stats wait for their own use case. The layers diagram's source is updated but its PNG not re-rendered (the Mermaid CLI found no headless Chrome).
- **Verification:** format and analyze clean; tests pass in `application` (127), `adapters` (249, 5 skipped) and `app` (137); the home screen rendered to PNG and compared with the `Menu` board, effects on and off.
- **Team changes:** The member set the scope (visual system and home screen only, English text, card stats in a later phase), added Nunito, chose a new cell style class over editing the old one, kept the theme passed by constructor, asked for a visual effects switch on by default and applied at once, and asked for the branch to be stacked on the latest open PR.
- **Lessons or limitations:** "Going around the layers breaks the dependency rules; jumping from one layer to something very external is not good practice." (The member's words, translated.)

### 223. The neon 2.5D look, phase 2: the game screens and their HUD (2026-12-08, César Reyes)

- **Task:** Restyle the Lines, Merge and Fit screens and their heads-up display to the approved design's `Lines`, `Merge` and `Fit` boards, with the `Motion` board's "opening a game" transition; pop-ups and other screens wait for later phases. Stacked on #59.
- **Branch / PR:** `feat/ui-neon-games`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a side session the member started and left going.
- **Prompt:** The member's approved stacked UI plan ("no me preguntes nada, toma la opción recomendada"; don't ask me anything, take the recommended option), with this phase's scope: game screens, HUD, board frame, tray, buttons, floor and the opening transition, only data the games already have, no game rule changed.
- **Result:** New `MatchScaffold`, `MatchTitleBar` and `GameEntrance` shared by the three screens; `MatchHeader` redrawn with `HexIconButton`s, the best score beside a star and the score under a label; `GameTheme` gains `scoreGlow`, `streak`, `inSlot` and a glowing `framed`; Lines shows its streak through a new `LinesViewModel.streak`, Merge gets a "New game" `PillButton`, Fit a time and moves panel. The screens were rendered to PNG at 390 × 844 and compared with the boards.
- **Verification:** format and analyze clean; tests pass in `adapters` (251, 5 skipped) and `app` (145); the import check finds no violation.
- **Team changes:** The member approved the stacked UI plan up front and left the run going; choices taken under it: the streak reaches the screen through the view model rather than the screen reading the domain, Fit keeps a pair of turn buttons per piece instead of the design's shared turn buttons with a selected piece, Fit's stars show only once the level is won because FIT-12 gives none before, a short screen moves Fit's counters beside the buttons, and the title bar stays above the pop-ups so the back arrow always works.
- **Lessons or limitations:** A design mock-up can show a number the rules do not have yet (Fit's stars during play); checking each HUD value against the specs before drawing it kept a rule from being invented.

### 224. The neon 2.5D look, phase 3: the pause, victory and defeat pop-ups (2026-12-08, César Reyes)

- **Task:** Restyle the pause, victory and defeat pop-ups to the approved design's `Pausa`, `Victoria` and `Derrota` boards, with the `Motion` board's pause entrance, stars and score count; only data the games already have. Stacked on #60.
- **Branch / PR:** `feat/ui-neon-overlays`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a side session the member started and left going.
- **Prompt:** The member's approved stacked UI plan ("no me preguntes nada, toma la opción recomendada"; don't ask me anything, take the recommended option), with this phase's scope: the three pop-ups and what they share, keeping every action and test key.
- **Result:** `MatchCard` becomes the pop-ups' veil and opening motion; the buttons are `PillButton`s, which take an icon through the new `IPillIcon` (Strategy, Null Object); the victory gets `VictoryEmblem`, `Confetti` (both looping through the new `DecorativeLoop`), `ScoreCount` and restyled `StarRating`; the defeat gets `ScoreToBest` and the new `GameTheme.danger`; Fit's pop-ups show its time and moves with `MatchStat`. The pop-ups were rendered to PNG at 390 × 844 and compared with the boards.
- **Verification:** format and analyze clean; tests pass in `app` (163); the import check finds no violation.
- **Team changes:** The member approved the stacked UI plan up front and left the run going; choices taken under it: the trophy shows a star in every game instead of Merge's "2048", so no target value is written in the UI; no "new record" chip, since the screens cannot tell a new best from a tie; the defeat title is the generic "No moves left" (LIN-09, MRG-09) without the design's Lines-only sentence; the settings button of the pause waits for the settings screen; Fit's victory keeps its two actions (next level and menu) instead of adding the design's "Repeat".
- **Lessons or limitations:** A shortcut the layers forbid can hide in a convenience type: `Optional` from the domain looked right for an optional icon, but widgets may not import the domain, and the import check caught it; a small type of the app's own did the job.

### 225. The neon 2.5D look, phase 4: the account, leaderboard and level grid screens (2026-12-08, César Reyes)

- **Task:** Restyle the account, leaderboard and level grid screens to the approved design's `Cuenta`, `Ranking` and `Niveles` boards, with skeleton blocks while server data loads and the `Motion` board's sliding tabs; only data the app already has. Stacked on #61.
- **Branch / PR:** `feat/ui-neon-account-ranking-levels`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a side session the member started and left going.
- **Prompt:** The member's approved stacked UI plan ("no me preguntes nada, toma la opción recomendada"; don't ask me anything, take the recommended option), with this phase's scope: the three screens, one reusable skeleton widget, sliding ranking tabs, the level grid's locks, stars and current level, keeping every action, presenter wiring and test key.
- **Result:** New `Skeleton` (pulsing blocks through `DecorativeLoop`, replaced with a 300 ms fade), `NeonHex`, `PlayerAvatar` and `PageScaffold`; `GameTheme` gains `skeleton`, `medals` and `avatars`; `StarRating.small` draws a level's stars; the leaderboard's games become `GamePicker` tabs, with a podium, rows and the player's own row kept in view; the level grid is a honeycomb in `MatchScaffold`. The screens were rendered to PNG at 390 × 844 and compared with the boards.
- **Verification:** format and analyze clean; tests pass in `app` (174); the import check finds no violation.
- **Team changes:** The member approved the stacked UI plan up front and left the run going; choices taken under it: the account screen shows no saved records, since its view model has none; the ranking's tabs and avatars take the theme's colors instead of each game's, so the screen names no game; the ranking's subtitle is the game and the ranking ("Hexa Lines, Overall") instead of the board's per-game wording; Fit's level stays a dropdown, since the board has no level picker; the skeleton's pulse is a decorative loop, so it stands still with the effects off too.
- **Lessons or limitations:** A test of a 300 ms fade fails at exactly 300 ms: the switcher removes the old child only once its animation reports done, a frame later, so the test waits just past the fade.

### 226. The neon 2.5D look, phase 5: the settings screen and the gesture help (2026-12-08, César Reyes)

- **Task:** Make Settings a full screen as the design's `Ajustes` board shows it, and add the gesture help: a new setting, on by default, through every layer, and a pointing hand that shows each game's gesture after a while without input. Stacked on #62.
- **Branch / PR:** `feat/ui-neon-settings`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a side session the member started and left going.
- **Prompt:** The member's approved stacked UI plan ("no me preguntes nada, toma la opción recomendada"; don't ask me anything, take the recommended option), with this phase's scope: the settings screen keeping every control and key, the gesture help setting built like the visual effects setting, and a reusable hand whose gesture `main` gives each game.
- **Result:** `SettingsScreen` on `PageScaffold` with a new `NeonSwitch`; `AppSettings.gestureHelp`, the mapper's default for old files, `SettingsPresenter.setGestureHelp` with the `IGestureHelpSwitch` port and `GestureHelpSwitch` in `main`; `GestureHelp` (with `NoGestureHelp` as the screens' default) waits 6 s, then `DragGesture` (Lines, Fit) or `SwipeGesture` (Merge) moves the `PointingHand` as the boards do; a touch hides it, and reduced motion shows it still. Settings, Lines and Merge were rendered to PNG at 390 × 844 and compared with the boards.
- **Verification:** format and analyze clean; tests pass in `application` (130), `adapters` (254) and `app` (187); the import check finds no violation.
- **Team changes:** The member approved the stacked UI plan up front and left the run going; choices taken under it: the hand waits 6 s, the `Merge` board's idle time, for every game; the drag goes from the tray's first piece to the board's middle; the language stays a greyed-out English choice; the credits keep their current wording; the hand's colors are four new `GameTheme` fields.
- **Lessons or limitations:** The first version kept the hand's state in the domain's `Optional`, which the import check rejects in a widget; a private hidden-or-shown state type does the same without crossing the layer.

### 227. The neon 2.5D look, phase 6: the cold-start splash and the app icon (2026-12-08, César Reyes)

- **Task:** Build the design's `Arranque` splash in Flutter, with no package, around `main`'s setup, set the native launch background to the theme's night color, and render the `Icono` board as the launcher icons. Stacked on #63.
- **Branch / PR:** `feat/ui-neon-splash-icon`
- **Tool:** Claude Code, `claude-opus-5-5`, run as a side session the member started and left going.
- **Prompt:** The member's approved stacked UI plan ("no me preguntes nada, toma la opción recomendada"; don't ask me anything, take the recommended option), with this phase's scope: the splash only on a cold start, `main`'s setup behind it without changing any use case, no new dependency, and the icon rendered in a throwaway test at the sizes the platform folders hold.
- **Result:** `main` shows a `ColdStartSplash` at once and hands it the app its setup returns; the logo drops in, breathes while loading, then grows and fades as the home screen fades in. `AppIcon` draws the icon with the cell style over a new `GameTheme.iconGround`; the Android mipmaps and the Windows `.ico` were rendered from it. Android's launch themes use the night color. The splash and the icon were rendered to PNG and compared with the boards.
- **Verification:** format and analyze clean; 195 app tests pass; the import check finds no violation.
- **Team changes:** The member approved the stacked UI plan up front and left the run going; choices taken under it: the splash waits for its 650 ms entrance before handing over; it uses the default look, since the effects setting is not read yet; the Windows icon was regenerated too; Android keeps a single legacy icon, not an adaptive one; the icon's ground is a new `GameTheme` field.
- **Lessons or limitations:** The repository has no `ios` or `web` folder, so only the Android and Windows icons exist to replace; an adaptive Android icon would need new files the scope did not cover.

### 228. The neon 2.5D look, phase 7: the home card's stats (2026-12-08, César Reyes)

- **Task:** Show each game's stats on the home screen's featured card, as the design's `Menu` board does, read through use cases, a presenter and a view model as the member asked in phase 1. Stacked on #64.
- **Branch / PR:** `feat/ui-neon-menu-stats`
- **Tool:** Claude Code, `claude-opus-5-5`, in the session the member left going.
- **Prompt:** The member's approved stacked UI plan ("no me preguntes nada, toma la opción recomendada"; don't ask me anything, take the recommended option), with phase 1's decision that the card's stats go through use case, presenter and view model.
- **Result:** `HomePresenter` reads each game's card from the `IFeaturedCard` that `main` gives for its id: `HighScoreCard` (the best score through `LoadProgressUseCase`, plus Merge's 2048 goal from `MergeRules.standardTarget`) and `LevelsCard` (the next level and the stars through `ListLevelsUseCase`); a game with none shows `NoFeaturedCard`. The card shows a status line and stat boxes, skeleton blocks while they are read, drops a card that arrives after the player featured another game, and is read again when the player comes back from the game, keeping its stats until the new ones arrive. Rendered at 390×844 and compared with the board.
- **Verification:** format and analyze clean in the four packages; 265 adapters and 197 app tests pass; the import check finds no violation.
- **Team changes:** The member approved the stacked UI plan up front and left the run going; choices taken under it: the card's port lives in the adapters' home presenter folder, with no new use case, since the progress and level use cases already give the data; a short card scales its stats down instead of clipping them; a card that fails to read shows no stats, and a level game with no levels shows none either.
- **Lessons or limitations:** The first render showed that a card read only when the home screen opens kept a stale best after a match, so Play now reads it again on the way back. The stats are local: a best synced from the server shows once it is on the device.

### 229. Cross-check of a Gemini audit of #54–#65, and the lag measured on a phone (2026-12-08, César Sánchez)

- **Task:** Check an outside audit of the merged pull requests #54–#65 (a brief written with Gemini 4 Neon High, which the member uses for many audits) against the repository and the project rules, sort its claims into real issues and non-issues, and find why the app lagged on the member's phone, worst when opening Fit's levels.
- **Branch / PR:** None (audit and measurements; the fixes are entries 230 to 235)
- **Tool:** Claude Code, `claude-opus-5-5`; the audit brief itself came from Gemini 4 Neon High.
- **Prompt:** "Evaluate recent PRs and statement made by the following agentic report, maake cross-references as necessary and end with a report or plan of what truly has to be fixed in contrast with our rules and current state of the repo. DO NOT COMMIT OR PUSH anything. This is only audit and planning"; later "there is a clear performance issues, when opening the fit's levels the game hangs or lags for a bit"; "scores are on backend, can i connect my phone and you do all of that?"
- **Result:** A verdict on every claim, with evidence: the brief's P0 cold-start crash is false (`runApp` gives the root a `View`, which provides `MediaQuery`), its "lifetime" animation leak is bounded to the splash, its five `CurvedAnimation` "leaks" are fields freed with their screen, and its settings refresh race cannot happen; real issues kept with a difficulty each. A probe test found a bug no review had: the splash rebuilds the whole app when the phone's animation setting changes. On the member's phone (profile builds, the Flutter timeline, Impeller's GPU tracing and Android's frame times), the lag had two causes: the audio package polled every player's position on every frame, so no screen ever stopped redrawing, and the blurred glow of the level grid's small stars cost about 20 ms of graphics work per frame.
- **Verification:** CI's commands on `main` (`bca8205`): format and analyze clean, domain 629, application 130, adapters 266 (5 skipped), app 197 tests pass, the import check finds no violation; the phone measurements before and after each experiment are in entry 230.
- **Team changes:** The member corrected two verdicts: an unfinished Fit level is never kept, so the splash rebuild only lands the player on Home ("Fit is not saved ever is it? Did you actually contrast with current rules and choices?"), and only possible, real issues stay ("Whole C: Only actually possible and real issues are to be considered here"). The member kept Fit's per-piece turn buttons against the design, chose to remove Merge's in-play New game button, and asked that docs wait for one pass before the release.
- **Lessons or limitations:** Three of Claude's own calls were wrong and caught later: the first lag guess (a repaint boundary inside the screen entrance) changed nothing once measured; the audit said `beatsOver` already ran in a `finally` and that no test name lacked `_when_`, which the saved 7.7 patch showed false. The raster thread's time hid the GPU cost: only GPU tracing and the screen's present times showed it.

### 230. Phone performance: the audio's position polling and the level grid's star glow (2026-12-08, César Sánchez)

- **Task:** Remove the two causes of lag that entry 229 measured on the member's phone.
- **Branch / PR:** `fix/perf-audio-and-star-glow-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Logged in my game account and i still lags heavily on fit level checking"; "Level grid is the one stuttering"; "from home to level grid"; then, after seeing the stars with and without their glow, "Huh, you cant even see it almost. Okay, approved since it ups performance" and "from small stars only, choose names and inform them after".
- **Result:** `AudioPlayersOutput` turns off each player's position updater, which the app never reads. `StarRating.small` draws its stars without the blurred glow; the victory's large stars keep it (`_StarPainter.glowing`, a name Claude chose under the member's "choose names and inform them after").
- **Verification:** On the phone (Pixel, Android 17, 120 Hz, profile builds): before, about 120 frames a second and 5 audio channel calls per frame even on a still screen; after, none on a still Home with effects off. The level grid's graphics work per frame went from 19.4 ms to 1.0 ms, and opening it from Home went from about 400 ms at 17 frames a second to a few 16–33 ms frames. Ruled out on the phone first: the cells' blur, the moving floor (with and without a repaint boundary) and the page transition's snapshot. The member heard music and sounds play with the audio change. CI's commands: see the pull request.
- **Team changes:** The member chose to drop the glow from the small stars only, after a side-by-side and a pixel difference showed it changes a 1–2 dp halo by at most 11 % brightness.
- **Lessons or limitations:** A cost the raster thread does not show can still stall the screen: the GPU's own time (Impeller's Vulkan GPU tracing) and Android's present times (`dumpsys SurfaceFlinger --latency`) found it; the effects setting did not cover the star glow, which is why turning effects off seemed to help only partly.

### 231. The stack review follow-up (checklist 7.7) and the sign-in log line (2026-12-08, César Sánchez)

- **Task:** Close the four open points of the teammate's review of #50 (checklist item 7.7) and the deferred privacy note that a sign-in's log line names the player.
- **Branch / PR:** `fix/stack-review-follow-up-cesar-sanchez`, stacked on entry 230's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "It needs to address all PR 50 to 65 issues cleanly and turn down the ones that arent an issue."; "Begin the fixes on new branch(es) as needed, stack them."
- **Result:** The patch saved on 2026-12-08 (`odd/patches/stack-review-follow-up-2026-12-08.patch`) applied as it was: `MatchPresenter._show` tells the audio the beats are over in a `finally`; the stale "indexes" docs say cell keys; five test names gain `_when_`. The full-volume burst on reopening a kept match is fixed as the member decided on 2026-12-08 ("the presenter starts it"): Lines and Merge no longer wrap their screens in `ScreenMusic`; `MatchPresenter.start` reads the match, lowers or raises the track by its phase, then plays it; `AudioMixer` starts a track lowered when it was lowered before it played. The stack's `/code-review medium` then found that a player who went back while the match opened heard the game's track on the home screen, and that the music waited for the opening beats: `IMatchView` gains `isOpen` (the screens answer `mounted`), and the presenter plays the music before the beats, only while its screen is open. `SignedInPlayer.toString` names no one.
- **Verification:** New tests seen failing first, then passing: `should_start_a_track_lowered_when_it_was_lowered_before_it_played`, `should_play_no_music_when_the_screen_closed_while_opening`, `should_name_no_one_when_a_sign_in_result_is_logged`; the two presenter music tests changed to the new order. Format and analyze clean; application 131, adapters 267 (5 skipped) and app 197 tests pass.
- **Team changes:** None beyond the member's 2026-12-08 decision on the music, which this follows; the other #50 items stay skipped as decided on 2026-12-03.
- **Lessons or limitations:** Reading the saved patch again corrected two claims of the audit (entry 229): reading a plan back against the code before building it is cheaper than finding the gap after.

### 232. The post-merge review fixes of pull requests 50 to 65 (2026-12-08, César Sánchez)

- **Task:** Fix the issues the audit of pull requests 50 to 65 (entry 229) confirmed in the screens, and remove Merge's in-play "New game" button as the member decided.
- **Branch / PR:** `fix/post-merge-review-cesar-sanchez`, stacked on entry 231's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "It needs to address all PR 50 to 65 issues cleanly and turn down the ones that arent an issue."
- **Result:** Merge no longer shows a "New game" button under the board; a new game starts from the pause, victory and defeat pop-ups. `GestureHelp` counts the fingers down and starts its 6 s wait only when the last one lifts, so a long press never shows the hand. `ColdStartSplash` builds its animations once and always keeps the same widget shape, so turning the phone's animations off mid-splash no longer rebuilds the app below it, and a tap during the fade reaches the home screen. `HomeScreen` reads the featured card again whenever a screen opened over it closes (its route's `secondaryAnimation` settles), not only after Play, so a best brought by signing in shows at once; the comment claiming a failed read kept the card is gone. Test stand-ins of the home tests now start with `_Fake`; two comments still called the settings screen a pop-up.
- **Verification:** New tests seen failing first, then passing: `should_offer_no_new_game_when_the_match_is_played`, `should_not_show_the_hand_when_a_finger_stays_down`, `should_keep_the_app_when_the_device_turns_animations_off`, `should_pass_a_tap_to_the_app_when_the_splash_fades_out`, `should_read_the_card_again_when_settings_closes`; `should_show_the_hand_when_the_delay_passes_after_a_lift` passes. Format and analyze clean; adapters and app (202) tests pass.
- **Team changes:** The member decided on 2026-12-08 to remove Merge's in-play button and keep Fit's per-piece turn buttons.
- **Lessons or limitations:** The audit listed a missing text-scale cap; `HexaBlockApp` already caps it at 1.3, so nothing changed. Each audit point was checked against the code before any fix.

### 233. Widgets ask only for the colors they use (2026-12-08, César Sánchez)

- **Task:** Apply AGENTS.md rule 8 ("no whole object passed to read one field") to the widgets that the audit of pull requests 50 to 65 (entry 229) found taking the whole `GameTheme` to read one color or the effects switch.
- **Branch / PR:** `refactor/narrow-theme-params-cesar-sanchez`, stacked on entry 232's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "It needs to address all PR 50 to 65 issues cleanly and turn down the ones that arent an issue."
- **Result:** `DecorativeLoop` and `Skeleton` take the look's `effects`; `Skeleton.block` and `Skeleton.hex` a color; `MatchHeader.label` a color; `MatchTitleBar.tag` its color; `MatchStat` a `labelColor`; `MatchCard` a `veilColor`; `AccountButton` its label's `color`; Lines' streak badge and the pause sign a color. `GamePicker` and `MatchHeader` lose a `look` they never read. Widgets that read several of the look's colors keep the whole look.
- **Verification:** No behavior changes, so no new test; the callers and tests were updated. Format and analyze clean; the app's 202 tests pass.
- **Team changes:** None; `AccountButton` and `MatchCard` lose their default look, so a caller now names the color.
- **Lessons or limitations:** A search-and-replace of `look.accent` inside one file also changed the overlay that owns the look; the analyzer caught it before the tests ran.

### 234. The sign-in keeper becomes the user context port (2026-12-08, César Sánchez)

- **Task:** Turn `SignInKeeper`, a concrete class the sign-in use cases depended on, into a port, as the member proposed in the review of the audit (entry 229), keeping the current keeper as its implementation.
- **Branch / PR:** `refactor/sign-in-port-cesar-sanchez`, stacked on entry 233's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "And remember the user context abstraction (Previously only SingInKeeper) and should work with current implementation as an implementation of that port"
- **Result:** The application layer declares `IUserContext` with `keep(SignedInPlayer)`; `LogInUseCase` and `RegisterPlayerUseCase` depend on it. `StoredUserContext`, in the adapters' repositories, is the old keeper unchanged: it keeps the token, then the name, and puts the old token back when the name fails. `main` builds it over the same `JsonFileTokenStore` and `JsonFilePlayerNameStore`, so nothing changes on disk. `SignInKeeper` is gone. `ReadSessionUseCase` and `SignOutUseCase` still use the two stores directly.
- **Verification:** The keeper's two rollback tests moved to `stored_user_context_test.dart`, with one new test that a sign-in keeps both; the use-case tests now check the player kept in a `FakeUserContext`, and the five that checked the token and the name separately became two. Format and analyze clean; application 124, adapters 270 (5 skipped) and app 202 tests pass; the import check finds no violation.
- **Team changes:** Names chosen by Claude under the member's delegation for this batch: `IUserContext`, `StoredUserContext`, `FakeUserContext`.
- **Lessons or limitations:** The test of a new player whose name cannot be kept (no token stays) was not moved; the rollback test with an old token covers the same restore path.

### 235. Music and sound effects muted on their own (2026-12-08, César Sánchez)

- **Task:** Replace the one "Sound and music" switch with a switch for the music and another for the sound effects.
- **Branch / PR:** `feat/audio-and-effects-settings-cesar-sanchez`, stacked on entry 234's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Also add a setting for turning music off and sound effects (different things)"
- **Result:** `AppSettings.muted` becomes `musicMuted` and `soundsMuted`, with `withMusicMuted` and `withSoundsMuted`; `SettingsJsonMapper` writes both and reads a file from before, which held one `muted`, as both muted. `IAudioFacade.mute` and `unmute` become `muteMusic`, `unmuteMusic`, `muteSounds` and `unmuteSounds`; `AudioMixer` keeps one flag for each, and `SilentAudio` and the test stand-ins follow. `SettingsPresenter` gets `setMusicMuted` and `setSoundsMuted`, `SettingsViewModel` both values, and the settings screen a "Music" row and a "Sound effects" row. `main` starts the mixer with both kept values. Both settings already persisted in the settings file, and still do; the language has no choice yet (APP-11).
- **Verification:** New tests: `should_keep_the_music_playing_when_the_sounds_are_muted`, `should_play_the_music_but_no_sound_when_the_sounds_are_muted`, `should_keep_and_apply_the_sounds_when_they_are_muted`, `should_mute_the_music_and_the_sounds_when_an_older_file_muted_the_sound` (seen failing with the old file read as unmuted), `should_keep_the_sounds_muted_when_the_toggle_is_turned_off`; the mute tests moved to the music switch. Format and analyze clean; application 125, adapters 273 (5 skipped) and app 203 tests pass.
- **Team changes:** Names chosen by Claude under the member's delegation for this batch: `musicMuted`, `soundsMuted`, `withMusicMuted`, `withSoundsMuted`, `muteMusic`, `unmuteMusic`, `muteSounds`, `unmuteSounds`, `setMusicMuted`, `setSoundsMuted`, the JSON keys `musicMuted` and `soundsMuted`, and the row keys `music` and `sounds`.
- **Lessons or limitations:** The settings file's format changed (high-risk item 1): an older app reading a new file finds no `muted` and plays sound; a new app reading an old file keeps the player's choice.

### 236. The visual effects switch turns off every glow (2026-12-08, César Sánchez)

- **Task:** Make the visual effects setting cover every decorative effect: until now it turned off only the cells' glow, the moving floor and the decorative loops, while about twenty blurred glows stayed on.
- **Branch / PR:** `feat/audio-and-effects-settings-cesar-sanchez`, after entry 235's commit
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "and also one for the visual effects, aka, make the setting actually work"
- **Result:** A new `EffectsScope` (an `InheritedNotifier` over the look's `effects`, the Observer pattern) sits over every route in `HexaBlockApp`; `EffectsScope.glows(context, [...])` gives a text's or a box's glows only while the effects are on, and rebuilds the widgets that asked when the switch turns. It now covers the glows of the panels, buttons, headers, titles, score, streak, pause, victory and defeat texts, game picker, leaderboard medals, gesture help caption and trail, and the board frame's blur; the victory stars glow only with the effects on; `BoardMotionPlayer` takes the `effects` and paints the combo word's glow only while they are on. Dark shadows that keep a text readable (the cells' numbers, the avatar's letter, the hand's drop shadow) stay. The cold-start splash keeps its glow: it shows before the setting is read. The settings row's subtitle becomes "Glows and moving decorations". The stack's `/code-review medium` also found three doc comments of this branch and entry 235's wrapped past 80 columns by hand; they were rewrapped.
- **Verification:** New test `should_drop_a_glow_when_the_effects_turn_off_on_screen`, seen failing with the scope's switch bypassed, then passing. Format and analyze clean; the app's 204 tests pass.
- **Team changes:** Names chosen by Claude under the member's delegation for this batch: `EffectsScope`, `EffectsScope.isOn`, `EffectsScope.glows` (type parameter `TGlow`, for `Shadow` and `BoxShadow` lists), the file `theme/effects_scope.dart`, and `BoardMotionPlayer`'s `effects`.
- **Lessons or limitations:** Whether the switch makes the phone smoother was not measured; the phone was disconnected, so the check waits for the member's next device session.

### 237. Spanish and English, following the phone (2026-12-08, César Sánchez)

- **Task:** Add Spanish as a second language (APP-11), following the phone's language when possible, with every import of a translation package kept in the app layer, and credit what it uses.
- **Branch / PR:** `feat/spanish-language-cesar-sanchez`, stacked on entry 236's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "neutral, latin american spanish as "Español". Only import if it is just on the app layer (outer-most layer). Same laguage as the phone if possible. Remember to add all credits."
- **Result:** The app adds `flutter_localizations` and `intl` (approved by the member, app only) and Flutter's generated `AppLocalizations` from `app/lib/l10n/app_en.arb` and `app_es.arb` (124 texts each, the Spanish in neutral Latin American "tú"). Every screen and widget reads its text through `Texts.of(context)`, which falls back to English where no localizations exist. The packages stay pure Dart: the application layer gets the `AppLanguage` setting (phone, English, Spanish) kept in `AppSettings` and in the settings file as `language`; the adapters get the `ILanguageSwitch` port and three texts ports (`IAccountTexts`, `ILeaderboardTexts`, `IFeaturedCardTexts`) that the account, leaderboard and home card presenters now ask for their words. The app implements them with `LanguageSwitch`, a locale that `HexaBlockApp` redraws on, and `LocalizedTexts`. The settings screen's language row becomes a working choice: the phone's language, "English" or "Español". `FitScreen` takes its level's number instead of a title, the gesture captions and the elapsed time pick their words from the texts, the combo words come from the texts, and the screens resolve a failure's text only while they are still open. `HighScoreCard` loses its free-form `status` and `extra` and shows a Merge goal through `goal`. The credits gain a line for the Spanish text and one for the two packages.
- **Verification:** New tests: the language kept and applied by the presenter and by the settings screen, the language reread from the file and a file without one following the phone, the phone's first known language picked (`es-MX` gives Spanish) and English when none is known, and the pause overlay shown in Spanish. A first run failed twenty Fit tests: a failure text was read after the screen closed; the texts are now resolved after the `mounted` check. Format and analyze clean; domain 629, application 125, adapters 277 (5 skipped) and app 207 tests pass; `flutter gen-l10n` gives back the committed files unchanged. The branch's `/code-review medium` found two bugs, both fixed: signed out, the home screen's "Sign in" stayed in the old language after a language change (the `AccountButton` now reads the session again when the app's language changes), and the app stopped following the phone once started (`LanguageSwitch` now observes the binding and applies a change of the phone's languages; new test `should_follow_the_phone_when_its_language_changes_while_running`). It also found a test fake's doc comment moved onto the wrong class. Before the pull request, the layer check found three imports that broke ARC-05: the settings screen and the app's language switch named the application's `AppLanguage`, and the account button the domain's `Optional`. The settings presenter now shows an adapters-side `LanguageView` and maps it to the setting, as `PhaseView` does for the match phase, and the account button keeps its label as a function of the app's texts. The stack's `/code-review medium` then found that the home screen's featured card kept the old language when the phone's language changed while the app followed it; the home screen now reads the card again when the app's language changes, as the account button does. It also found `AppLanguage.phone`'s doc comment out of date. After trying the app on the phone, the member asked for "Movimientos" instead of "Jugadas"; the counters' labels now shrink to fit rather than overflow on a narrow screen. The level grid's hint, longer in Spanish, pushed the grid past the screen once the page arrows came in; both languages now use a shorter hint, and the Spanish one reads "Rapidez y precisión dan estrellas" at the member's choice.
- **Team changes:** Names chosen by Claude under the member's delegation for this batch: `AppLanguage` (`phone`, `english`, `spanish`), `withLanguage`, `setLanguage`, the JSON key `language`, `ILanguageSwitch`, `LanguageSwitch`, `IAccountTexts`, `ILeaderboardTexts` (`levelRanking`), `IFeaturedCardTexts`, `LocalizedTexts`, `Texts`, `FakeAccountTexts`, `FakeLeaderboardTexts`, `FakeFeaturedCardTexts`, `HighScoreCard`'s `goal`, `FitScreen`'s `level`, the gestures' `caption`, `ElapsedTime`'s `wording` (`labelled`, `bare`), `BoardMotionPlayer`'s `texts`, the folder `app/lib/l10n`, the files `l10n.yaml`, `app_en.arb` and `app_es.arb`, and the row keys `language-phone`, `language-english` and `language-spanish`.
- **Lessons or limitations:** The settings file's format grew a key (high-risk item 1): an older file reads as following the phone. The Spanish was written by Claude and has not been read by a native speaker outside the team. `HighScoreCard`'s free-form extra boxes are gone; a game wanting another box now needs a new named stat.

### 238. Music in four styles the team picked (2026-12-08, César Sánchez)

- **Task:** Compose a better music set. The four tracks were eight-second loops of square-wave tones, tiring over a 20 to 30 minute session. A first rewrite, soft "ethereal" pads, was turned down by the member after listening.
- **Branch / PR:** `feat/calm-music-cesar-sanchez`, stacked on entry 237's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Also, if possible, compose a better song list, not just full tones that hurt the ears, if someone plays for 20-30min they should not be annoyed by the music, make it better.", then "Can you make an artifact with different music proposals? i did not like the "ethereal" music", then "Liked, Acoustic Strum for Fit, Synthwave for menu, Soft Chiptune for Lines, Lo-Fi Beat for Merge", then "I think he guitar is the issue for Fit, make other propositions in similar style to the other three but move away from fit's", then "Liked Deep focus for FIt", then "The move's and pop-ups (won in fit for example and clearing lines on lines) are too loud in comparison with music"
- **Result:** Claude built a proposals page with six styles (lo-fi beat, soft chiptune, synthwave, bossa café, marimba puzzle and acoustic strum), and later two more rounds of options for Fit. Each plays live in the browser through the Web Audio API, and the member assigned styles to the menus and the games there. `tools/generate_audio.py` keeps its sound effects' tones and now renders the four picks the same way:
  - **Instruments:** band-limited wavetable synthesizers (saw, square, triangle), a soft FM electric piano, and noise drums (kick, snare, hat).
  - **Fit:** first an acoustic strum, which the member heard as too loud and too present on the phone. Of the electronic options that followed, the member picked deep focus: a soft four-on-the-floor kick, chord stabs that echo, a walking bass and an electric piano, in D minor at 108 beats a minute. The Karplus–Strong guitar, the whistle and the brush went with the strum.
  - **Mix:** a reverb send.
  - **Arrangement:** nine to twelve four-bar sections per track, 103 to 115 seconds. A quiet opening, a theme, an answer over a second progression, a breakdown, the theme again, and a close that thins out into the opening.
  - **Melodies:** a seeded generator over each key's pentatonic scale.
  - **Loop:** the reverb and every note still ringing at the end are folded onto the start, so the loop has no seam.
  - **Level and encoding:** on the phone the member heard Fit's strum as much louder than the rest, although all four had the same average level. A phone's small speaker plays almost nothing below about 350 Hz, so the bass-heavy tracks lost most of their level while the guitar kept all of it; measured that way, Fit was 3 dB above the menus and Lines and 6 dB above Merge. Each track is now matched by its level through a phone-speaker filter (about -31 dB once the low end is removed), under the sound effects, with its rare peaks rounded off. Deep focus first came out with a heavy kick and bass, which that matching raised to 7 dB above the other tracks on headphones, with many peaks rounded off; its kick and bass were lightened until its plain level (-20.4 dB) sat among the others' (-18.3 to -21.3 dB), with no peak rounded off. It is encoded to OGG with `oggenc` and a fixed stream serial (420 to 520 KB each). Each note is rendered once and reused, so the four tracks render in about 20 seconds.
  - **Sound effects:** once the music was matched for the phone, the member heard the moves and pop-ups as too loud over it. Through the same phone-speaker filter the main effects were about 17 dB above the music, and the quietest ones 10 dB below the loudest. Each effect is now set to one level through that filter, about -23 dB, 8 dB above the music; their tones are unchanged.
  - **App:** it plays `music/<track>.ogg`, and the old WAV tracks are gone.
  - **Credits:** the line for sounds and music says they were composed and synthesized by the team with Claude.
- **Verification:**
  - Two runs give identical files. Each effect measures -23.1 dB through the phone-speaker filter.
  - A measurement script checked each track's length, level and loop seam: the jump at the seam is within the track's usual sample-to-sample steps.
  - Format and analyze clean; the app's 208 tests pass.
- **Review:**
  - The branch's `/code-review medium` noted that the generator stopped before writing the sound effects when `oggenc` was missing; it now writes them first. Rerunning it showed that `oggenc` gives each file a random stream serial, so the OGG bytes changed on every run; the serial is now fixed.
  - The stack's later `/code-review medium` noted that the music's synthesizer note was named `tone` like the sound effects' older helper, which it silently replaced below its definition; it is now `held_tone`, and the files come out byte-identical.
  - It also noted that Windows plays OGG only with Microsoft's Web Media Extensions, which every edition installs except the N editions. The app ships for Android, which plays OGG natively and loops it without a gap, so OGG stays.
- **Team changes:** The member picked the four styles from the proposals page. Names chosen by Claude under the member's delegation for this batch: the branch, the generator's functions and classes (`compose`, `phrase`, `varied`, `held_tone`, `wavetable`, `electric_piano`, `room`, `heard_level`, `Mix`, `Bar`, `synthwave`, `chiptune`, `lofi`, `deep_focus`), `ARRANGEMENT`, `TRACKS` and `HEARD_LEVEL`.
- **Lessons or limitations:** Claude cannot hear what it composes, so a style is judged only by listening. A page of live proposals let the member choose by ear instead of from descriptions. Loudness has the same limit: matching tracks for a phone speaker can make a bass-heavy one loud on headphones, so each track's plain level is checked too.

### 239. Fit's levels fifteen at a time (2026-12-08, César Sánchez)

- **Task:** Keep the level grid at fifteen levels per screen once Fit has more, with round arrows to move between the sets.
- **Branch / PR:** `feat/level-pages-cesar-sanchez`, stacked on entry 238's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "in light that there will be more than 15 lvl of fit eventually, is it possible to add a small set of two round arrows at the bottom when that happens in order to keep the 15 tiles level per screen, so theres 15 slots at a time only, say there are 20 lvls. Then the arrows appear, left one grayed-out and right one normal, they press it and it slides and shows the new set of levels, left arrow goes normal right one greys out. No arrows are seen until there are more than 15 lvls. This can go on another PR"
- **Result:** `LevelGridScreen` lays the honeycomb out in pages of fifteen inside its frame, as a `PageView`. With more than fifteen levels, two round arrows sit under the board. Pressing one slides the board to the fifteen before or after (a phone set to reduce motion jumps instead), and the arrow with no page beyond it is greyed out and does nothing. With fifteen or fewer, the board is drawn as before and no arrow shows. The board is as tall as a full page, so the arrows do not move when the last page holds fewer levels. Claude added two things the member did not ask for: the grid opens on the page of the next level to beat, and a swipe on the board also turns the page. The arrows' names are new texts in both languages ("Previous levels" / "Niveles anteriores", "Next levels" / "Niveles siguientes"). APP-02's status says so.
- **Verification:** New tests: `should_slide_to_the_next_fifteen_when_the_right_arrow_is_pressed`, seen failing before the pages existed and then passing, and `should_show_no_page_arrows_when_there_are_fifteen_levels`, which keeps today's grid. The test catalog now builds any number of levels. Format and analyze clean; the app's 210 tests pass. The branch's `/code-review medium` found that after winning through the victory's "Next level" into the second page, the grid came back on the first, with the lit level out of sight. The board now slides to the page of the next level whenever it moves, the next-level rule lives in one helper, and the page controller is replaced only while no board uses it. New test `should_open_on_the_next_levels_page_when_fifteen_are_won`; the app's 211 tests pass.
- **Team changes:** Names chosen by Claude under the member's delegation for this batch: the branch, the keys `previous-levels` and `next-levels`, and the texts `previousLevels` and `nextLevels`.
- **Lessons or limitations:** Fit has fifteen levels today, so the arrows cannot be seen in the app until a sixteenth is added; only the widget tests have exercised them.

### 240. An adaptive launcher icon, labelled HexaBlock (2026-12-08, César Sánchez)

- **Task:** Fix the launcher icon, which a Pixel phone showed as a square inside a white circle, and decide on the "Suite" in the app's name.
- **Branch / PR:** `fix/launcher-icon-cesar-sanchez`, stacked on entry 239's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Also there is an issue where the app logo is just a square inside a white circle on the phone, can that be fixed? And can the name "Suite" be removed? (or is it unecessary)"
- **Result:**
  - **Why the white circle:** Android 8 and later want an adaptive icon, two layers the launcher cuts to its own shape. The app had only the full square icon (entry 227 kept a single legacy icon), so the launcher shrank it into a white circle.
  - **The two layers:** `AppIcon` gains `AppIcon.ground` (the violet ground and its mint light) and `AppIcon.mark` (the three hexagons on see-through pixels). Both draw the logo in the middle 72 of the layer's 108 dp, which is the part a launcher shows.
  - **The files:** the layers were rendered at the five densities by a throwaway test, as entry 227 rendered the full icon. `mipmap-anydpi-v26/ic_launcher.xml` names them, with no monochrome layer: the stack's `/code-review medium` noted that a themed launcher (Android 13) would tint the glowing foreground into one blurred shape, so a themed launcher keeps the icon in color. Android before 8 and Windows keep the full icon, which draws exactly as before.
  - **The name:** the assignment names the app "HexaBlock Suite" ("…implementen HexaBlock Suite: una aplicación móvil…"), so the home screen keeps it. The launcher label, "hexablock" until now, becomes "HexaBlock", since a launcher cuts long labels anyway.
- **Verification:** The existing `should_leave_no_see_through_pixel_when_rendered` still passes for the full icon. Both layers were looked at as images. Format and analyze clean.
- **Team changes:** Names chosen by Claude under the member's delegation for this batch: the branch, `AppIcon.ground`, `AppIcon.mark`, and the files `ic_launcher_background.png` and `ic_launcher_foreground.png`.
- **Lessons or limitations:** How a given launcher crops the icon (circle, squircle, rounded square) can only be seen on a phone.

### 241. Fit's tray in pages of three (2026-12-09, César Sánchez)

- **Task:** Fix Fit's tray, which changed shape from level to level with many pieces (one row of five on one level, four and one on another, a narrow tray on a third), after comparing layouts with the team.
- **Branch / PR:** `feat/fit-tray-pages-cesar-sanchez`, stacked on entry 240's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "There's an issue with the fit's tray. Look at these images. Behavior with many pieces is inconsistent. Make an artifact for a proposal on how to fix", then "We have decided to go with pages" and "Change to pages, like me and my team discussed".
- **Result:**
  - **The causes, found in the code:** the `Wrap` chose the rows by width, so `_slotsPerRow` only sized the slots; the panel was only as wide as its slots; each piece was shrunk on its own, so hex sizes mixed and changed on a turn; and the board took its half of the height before the tray was measured.
  - **The proposal:** a claude.ai page with two live phone mock-ups (today and a chosen layout) for every level and four screen sizes, comparing a grid, a carousel, pages, a pull-up drawer, one row and a featured piece. The team chose pages.
  - **The spec first:** FIT-04 now says the tray shows the pieces in pages of three, in the level's order, turned by a sideways swipe or a page's dot.
  - **The screen:** a full-width tray on every level, its height set before the board's, one hex size for every piece in every turn, pages in a `PageView` with a dot per page, and the turn buttons under each piece (2026-12-08) at a full 48 dp. `DraggablePiece` gains `verticalOnly`, so a sideways swipe over a piece turns the page; Lines is unchanged.
  - **A detour:** a pull-up drawer was built first, at the member's request, and replaced by pages before any commit.
- **Verification:** Three Fit tests that expected all seven pieces on screen now turn the pages; one new test checks the first page and the dots. Format, analyze and the 212 app tests pass. Installed on the member's phone as a profile build.
- **Team changes:** The member chose the layout with the team and named the branch. Names chosen by Claude: `verticalOnly` and the text key `piecesPage`.
- **Lessons or limitations:** The first phone build came from `main` and replaced the newer music, icon and Spanish of the open stack; test builds now come from the top of the stack. Whether the tray turns to another page by itself after a page empties or after an undo is not decided, so it doesn't.

### 242. Smoother boards: cell images and glows on their own layers (2026-12-09, César Sánchez)

- **Task:** Remove the stutter in Merge when many tiles slide at once, when a full Merge game opens, and when a lost Lines board plays its losing animation.
- **Branch / PR:** `perf/board-drawing-cesar-sanchez`, stacked on entry 241's branch
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Also, on merge, when many pieces move at once, performance lags a tiny bit. Say there are 10 pieces that can move on a single slide, the game lags, when not too many ove, it's fine. Check possible solutions, performance is very important to me." Then "If fix one is limiting to newer board shapes the it is not a solution", "Game also lags a bit when openin that full merge game or a lost lines (full board per the losing animation) board. Doess fix 1 tackle both issues?", "Implement and get on my phone to check" and "Make a report on what causes/could be causing the lag and how worth it would be to fix".
- **Result:**
  - **Cell images:** `CellImageCache` draws each cell look (its shape from its corners, its color and its number) once through the look's `ICellStyle` and copies it afterwards. `BoardPainter` takes the cache instead of the style and gains `paintCell`, which `BoardMotionPlayer` now draws every cell through. Each game screen and the home preview owns one cache, dropped when the visual effects or the screen's density change. `GameEntrance` gives the board, the tray and the screen their own layers, so the opening animation moves them without redrawing them.
  - **The measurement:** a temporary frame log in profile builds, and an adb script that opens a saved Merge game and plays six slides of about ten tiles, each undone, on the member's phone. The cell images made every frame about 30% cheaper but left the 27 hitches (frames over 16.7 ms).
  - **The cause of the hitches:** one test build per suspect, systrace and Flutter's per-widget trace events showed that a blurred glow on text is blurred again whenever its layer is redrawn, at about 20 ms. The game clock redraws the header once a second, and a slide redraws it too. The glowing title, the score and Fit's stars now sit on their own layers.
  - **Measured on the phone:** slide hitches went from 27 to 8, opening hitches from 21 to 3 or 4, and idle hitches from 9 in 10 s to 1.
  - **Ruled out on the way:** the phone's accessibility service, the clock's variable-weight font, the clock's own drawing and the time read.
  - **The report:** a claude.ai doc of what was fixed, six causes still open with their evidence, effort and expected gain, and an order of work.
- **Verification:** `board_painter_test.dart` checks that same-shape cells draw their look once and that two triangle shapes draw one look each. Format, analyze and the 213 app tests pass. A clean profile build was installed on the member's phone, and each number above comes from the phone.
- **Team changes:** The member rejected a cache tied to today's board shapes ("If fix one is limiting to newer board shapes the it is not a solution"), so the images are keyed on each cell's corners and any shape works. The member chose the name `CellImageCache` and the branch, asked for each fix to be measured before the next, and allowed the accessibility service to be switched off for one run. Names chosen by Claude: `paintCell` and the `images` parameter.
- **Lessons or limitations:** A fix that makes every frame cheaper can leave the visible stutter untouched; only counting the slow frames showed it. A glowing text next to anything that changes needs its own layer. Five guesses were tested and dropped before the trace found the glow. The lost Lines board and the victory count were not measured yet.

### 243. A longer cold-start splash (2026-12-10, César Reyes)

- **Task:** Keep the cold-start splash on screen 1.5 s longer.
- **Branch / PR:** `feat/splash-hold-cesar-reyes`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "quiero agregar que el fat screen tarde 1.5seg mas"
- **Result:** `ColdStartSplash` waits `_hold` (1.5 s) with the logo breathing between the entrance and the hand-over, also when the device asks for less motion, so the splash shows at least about 2.8 s instead of 1.3 s. This departs from the approved motion spec's timing.
- **Verification:** One new test checks the splash stays while the pause runs; three tests got longer waits. Format, analyze and the 214 app tests pass.
- **Team changes:** The member kept the hold under reduced motion too, a departure from the approved motion spec's timing that the pull request (#82) states.
- **Lessons or limitations:** A hold that also ran under reduced motion added 1.5 s to every cold start; counting it while the app loads (#84) keeps the minimum without making a slow load longer.
- **Note (2026-12-10):** Entry 246 changed this timing: the 1.5 s is now counted while the app loads, so a slow load no longer adds it.

### 244. Fit levels refreshed from the backend (2026-12-09, César Sánchez)

Numbered 244 because entry 243 reached `main` first, in pull request 82.

- **Task:** Let the backend add or remove Fit levels after release: the app keeps its 15 bundled levels and, when the backend publishes a newer revision, downloads it, checks it and uses it (checklist 9.1, app side only).
- **Branch / PR:** `feat/remote-fit-levels-cesar-sanchez`, off `perf/board-drawing-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Okay, first give a note on this flow: 1. Game comes with default 15 levels. 2. Backend adds 5 more levels. 3. (This is a part i want you feedback on) I'm debating if the user needs to be logged in for this, but, when the user opens the app, it checks with the backend for levels (maybe the hash or just the amount) 4. Then it downloads them on a different path until it can check it got them right 5. Then it replaces the current file for levels with the new one. Is this, possible with current structure, and correct?" Then "I guess the decising factor is the revision number, so adding or removing levels is possible. Check backend repo, and if there are any PRs open there, compare Fit level structure" and "For now, I only care about App sided work".
- **Result:**
  - **Review of the flow and the backend:** the backend's level records match `fit.json` field for field; its `GET /games/:gameId/levels` is public, its revision is one counter per game, and a level is removed by unpublishing it. So no login is needed and the revision alone decides. The deployed backend held no Fit levels.
  - **FIT-18** written first in `docs/specs/fit.md`, with a line in FIT-17 pointing to it.
  - **Application:** `LevelFile` (a revision and the level records as text), the ports `ILevelGateway` and `ILevelCopyRepository`, `CurrentLevelsRequest`, and `RefreshLevelsUseCase`, which keeps the backend's levels only when their revision is higher.
  - **Adapters:** `JsonLevelCatalog.strict`, which refuses a whole file when a published record would be left out; `HttpLevelGateway`, which reads the backend's answer and checks it with the strict catalog; `JsonFileLevelCopyRepository`, which writes the copy through a temporary file and gives the newer of the copy and the bundled file (whose revision is its records' highest).
  - **`main`:** Fit's catalog reads the levels in use, and the refresh runs at launch without being awaited, like the progress sync.
- **Verification:** RED first: the strict catalog and use case tests failed to load. New tests: two for `JsonLevelCatalog.strict`, two for `RefreshLevelsUseCase`, two for `JsonFileLevelCopyRepository` (a kept copy read back, the bundled levels with no copy) and a contract test replaying the backend's `06-list-levels` example, copied into the fixtures. Format and analyze pass in `application`, `adapters` and `app`; `dart test` passes in `application` (127) and `adapters` (282, 5 skipped), and `flutter test` in `app` (213). Not run on the phone: the deployed backend has no levels, so the app's behavior there is unchanged.
  - **2026-12-10, after the upload:** the backend held `fit-01`…`fit-15` at revision 15, identical to `fit.json`. A throwaway test ran the branch's use case, gateway and copy repository against the deployed server: it downloaded revision 15, wrote the copy, read back 15 levels that all load, and a second run rewrote nothing.
  - **Pre-PR checks:** the verifier passed every CI command; the extensibility review found no blocker (no engine file touched, nothing switches on the game, Sort could reuse every new class); the import checker found no violation. `/code-review medium` found one real bug: a device copy that was not valid text threw a `FileSystemException`, which `main` awaits at startup, so the app would not open. `JsonFileLevelCopyRepository` now falls back to the bundled levels, with a test that failed first (adapters 283). It also corrected the use case's doc, which said every failure comes back as a result. Kept, with reasons in the pull request: a download with no playable level is accepted (a question for the team), a copy kept by an older app version is not re-checked by a newer one, the gateway's refusal paths are tested only through the catalog, and levels sharing an `order` sort unstably (from before this change, and unreachable: the backend refuses a repeated order).
- **Team changes:** The member settled the open points: the revision decides, the work stays on the app side, and the strict check is a named constructor of the catalog rather than a new class. The member chose every name (`RefreshLevelsUseCase`, `ILevelGateway`, `ILevelCopyRepository`, `LevelFile`, `CurrentLevelsRequest`, `JsonLevelCatalog.strict`, the copy's path and the branch) and kept the 10 s timeout, so a sleeping server delivers the levels on a later launch.
- **Lessons or limitations:** FIT-17's silent skipping, right for the bundled file, could not tell whether a download arrived whole, which is why the download needed its own strict reading. New levels show from the next launch, not at once. Uploading the levels needs an admin account on the deployed backend.

### 245. Review fixes for the level refresh, and the tray dots under reduced motion (2026-12-10, César Sánchez)

- **Task:** Answer cereandel's review of pull request 83 (entry 244) and fix the bug cereandel's review of pull request 79 found in the tray's page dots (entry 241).
- **Branch / PR:** `feat/remote-fit-levels-cesar-sanchez`, pull request 83
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Check for comments and bundle the comments fixes with the dots one"
- **Result:**
  - **FIT-16:** a completed level stays unlocked, so a level the backend inserts before it never locks a level the player already won. `LevelUnlockRule` checks the level itself as well as the one before it.
  - **FIT-18:** a download with no playable level is thrown away; `JsonLevelCatalog.strict` refuses it. The bundled `fit.json` now carries the backend's record revisions (`fit-01` 1 to `fit-15` 15) instead of 1 for all, so its revision is 15, like the backend's, and a change to the bundled file raises the revisions of the records it changes.
  - **Tray dots:** under reduced motion a dot now jumps to its page (`jumpToPage`), as the level grid does, instead of animating with a zero duration, which Flutter refuses with an assertion.
  - **README:** the interface adapters row and the level builder row name `HttpLevelGateway`, `JsonFileLevelCopyRepository` and the downloaded copy.
- **Verification:** RED first for each change: the unlock test failed, the empty-download test failed, and the dots test failed on Flutter's `duration > Duration.zero` assertion. Then format and analyze pass in every package and the app; `dart test` passes in `domain` (630), `application` (127) and `adapters` (284, 5 skipped), and `flutter test` in `app` (215). The bundled records were compared with the deployed backend's: they differ only in `updatedAt`, which the app does not read.
- **Team changes:** The member chose the rules: won levels stay unlocked (rather than the backend only appending levels), and a download with no playable level is refused. The member asked for the dots fix in this pull request rather than a separate one.
- **Lessons or limitations:** Entry 244 checked each download on its own but not against what the player already has: saved progress keyed by level id and the bundled file's revisions. No test checks that the bundled revisions are raised when `fit.json` changes; that stays a step in the release routine.

### 246. The splash's minimum counted while the app loads (2026-12-10, César Reyes)

- **Task:** The 1.5 s pause of entry 243 started once the app was ready, so it added to the load time.
- **Branch / PR:** `fix/splash-minimum-cesar-reyes`, #84
- **Tool:** a Claude Code subagent on `claude-sonnet-5-5` (the first version), and Claude Code, `claude-opus-5-5` (the fixes from the code review and from the teammate's review).
- **Prompt:** "Make the minimum splash length (entrance + 1.5 s) start with the entrance and run while loading: await both the app and the minimum. A slow load adds nothing extra. Reduced motion behaves the same as normal (still waits the minimum)." (paraphrase of the written task)
- **Result:** `ColdStartSplash` counts a 2.15 s minimum on an `AnimationController` that keeps its length under reduced motion, so it starts with the first frame, and hands over once it and the app are done; Fit's tray pages settle in under 0.3 s (about 1 s before), since a page still moving ignores touches on its pieces; APP-01's row in `docs/requirements.md` describes the timing.
- **Verification:** The new test failed on the old code; the reduced-motion test got a longer wait. Format, analyze, the import check and the app tests pass.
- **Team changes:** The member chose that the logo lasts as long as the load, with no extra time, and that reduced motion waits the same minimum. He also asked, in the same pull request, to pick up a piece right after turning a tray page, without waiting for the page to stop moving, and chose a faster settle over writing a page change of our own.
- **Lessons or limitations:** Now the pause runs while the app gets ready, so the logo does not stay longer than needed when the app loads slowly.

### 247. Five more Fit levels on the backend, to show the level sync (2026-12-10, César Sánchez)

Numbered 247 because entry 246 reached `main` first, in pull request 84.

- **Task:** Publish five new Fit levels on the deployed backend to check, and later demonstrate, that a phone downloads them (FIT-18).
- **Branch / PR:** None: the levels live only on the backend, by the member's decision, so the repository is unchanged.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "This is to upload 5 new levels after 15, to check sync"
- **Result:** Five drafts, `fit-16` to `fit-20` ("Draft 16" to "Draft 20", difficulty 5, 26 to 30 cells, 7 or 8 pieces), generated by a script that grows each figure from its own pieces, so a solution exists by construction, then each turned and shuffled. The member logged in on the backend's Swagger page and gave Claude the session token, never the password; Claude uploaded the levels one request each through the admin route. The backend moved from revision 15 to 20.
- **Verification:** Before the upload, a throwaway test (deleted after) read the five levels with `JsonLevelCatalog.strict` and the app's `FitLevelJsonMapper`, and solved each with the solver of the bundled-level test. After it, the public list held 20 levels at revision 20, the five matched the generated content, and the strict reader loaded all 20. The member saw the five levels on the phone after a relaunch.
- **Team changes:** The member chose generated drafts over copies of earlier levels, and kept the five published only on the backend, out of the bundled `fit.json`, so the demo can show the sync: a fresh install shows 15 levels, a relaunch 20. Asked whether a download could show without a relaunch, the member kept FIT-18's "played from the next launch" after Claude laid out the cost (a rule change, a new catalog class) and the one risky case (a level removed while the one before it is played).
- **Lessons or limitations:** A database password reached the chat during the admin setup; it was reset the same day, and a connection attempt with the old one was refused. The admin login itself stayed with the member: Claude only ever held a session token.

### 248. Delivery docs: requirement statuses, design patterns, diagrams and the example repositories (2026-12-10, César Sánchez)

Numbered 248 because entry 246 reached `main` first, in pull request 84.

- **Task:** Checklist 10.1 to 10.3 before the 2026-12-14 delivery, and a structure for the README and this file drawn from two earlier teams' repositories the teacher gave as examples.
- **Branch / PR:** `docs/delivery-docs-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Do 10.1 through 10.3 [...] can you get things from the following repos that are given as examples from the teacher, they are from previous terms. The readme and specially ai usage can get some inspiration on structure. [...] Make a proposal first."
- **Result:**
  - **Proposal:** Claude read the four example repositories' READMEs and AI logs and proposed, for this file, an at-a-glance block, an index of the log by phase, the prompts that worked best (§7.3 asks for them and no file had them) and a summary of the AI's mistakes by kind; for the README, a summary table of the patterns first, a features table, a section on bundled and downloaded levels, a project tree and a stack line. It advised against copying a separate per-feature log, log entries as wide table rows, placeholder entries and a test-count badge.
  - **10.1:** `docs/requirements.md` records the three-game scope; the rows whose only gap was Sort, and the ones already met (SOL-01, TST-03, TST-04, TST-06, TST-07 without Pact, DOC-02, the backend's API-01 to API-06 and REP-03), are Done; PAT-07 is Done because the assignment names analytics only as an example; Q-2, Sort's design, is closed. The README and `AGENTS.md` say three games, with Sort out of scope.
  - **10.2:** the README's Design Patterns section opens with one summary table, a line per pattern with a link to its code (§6.1 asks for a table with a brief description and a link), and the long explanations moved into each pattern's section. A script compared the table with the pattern-role lines in the code and found Visitor (claimed by 23 classes), Proxy, Facade and Repository missing from it; Visitor, Proxy and Facade gained sections with snippets, Value Object and Repository short ones, and Singleton, Flyweight and an analytics Adapter are listed as considered and not applied. PAT-15 is Done.
  - **10.3:** the layers diagram draws the level download (`RefreshLevels`, `ILevelGateway`, `ILevelCopyRepository`, `HttpLevelGateway`, `JsonFileLevelCopyRepository`) and no longer Hexa Sort's planned screen, so ARC-06 and DIA-02 are Done; the extensibility diagram drops Sort and keeps Hexa Fill, the example fifth variant, dashed. Checking the sources against the code showed the rules, variants and extensibility diagrams still drew the engine's types with three type parameters, while the code has had a fourth, `TEvent`, since 2026-12-03; they now show it, with each game's event family (`ILinesEvent`, `IMergeEvent`, `IFitEvent`). Seven PNGs were rendered again: layers, extensibility, class, merge, rules, states and variants. A new diagram, `docs/diagrams/adapters.mmd` (the name the member approved), draws the outer layers' main classes, the last gap of DIA-01, which is Done.
  - **Structure from the examples (A1 to A4):** this file opens with an at-a-glance summary, the prompts that worked best (§7.3 asks for them) and an index of the log by phase, and the 149 logged mistakes are counted in six kinds above their tables; the share was measured again on `main`. Every entry now has a lesson: the empty or pending ones (46, 68, 70, 71, 91, 97, both 99s, 243) got a drafted one, and a note explains the twice-used 99. The `hexa-ai-usage-log` skill describes the new sections.
  - **README (R2 to R4):** the Description gains a features table with each row's rule IDs, a section on how Fit's levels are bundled, downloaded and played offline (FIT-17, FIT-18), and the tech stack with a tree of the repository; the `hexa-readme-structure` skill describes them. Each fact was checked against the specs, the pubspecs, `HttpLevelGateway`'s route and `BackendApi`'s 10-second timeout.
- **Verification:** Each rendered PNG was opened and checked to be drawn whole, and the type parameters in the diagrams were compared with the class declarations in `packages/domain`. Every status was checked before it moved: the backend's Swagger page, error filter, CI and tests on its `main`; all 1,156 test names against the naming rule; the SOLID section's code examples. Each claim in the new pattern sections was checked against the code: the classes implementing each visitor, `NoMotion`'s doc, the settings record's fields; two sentences were corrected before the commit.
- **Team changes:** The member confirmed Sort is out of scope and analytics is not owed, and chose every part of the proposal; Claude recommended a lighter version for the backend (no features table or levels section). Asked about the lessons Claude had drafted and marked "(draft)" for the team to confirm, the member first dropped those of entries 244, 245, 247 and 248, then chose to keep every one; the mark was removed from all 165, so they read as the team's.
- **Lessons or limitations:** Several rows stayed Partial weeks after their work was done, because each was updated only when its own code changed; a pass over the whole file before delivery caught them.

### 249. README screenshots taken on the phone (2026-12-11, César Sánchez)

- **Task:** Checklist 10.5: the README's Demo section still said TODO; it needed one screenshot per game, taken on the phone in the new look.
- **Branch / PR:** `docs/delivery-docs-cesar-sanchez`, pull request 85
- **Tool:** Claude Code, `claude-opus-5-5`, driving the phone over `adb`.
- **Prompt:** "Yes, then, install on phone, take the screenshots." Then: "Please, do the cuts on the screenshots, but also, try again with me logged off. Since my user name is visible there." Then: "Main 4 and optional 2. Add them yes."
- **Result:** Claude built the release APK, installed it over the old one (saves kept), switched the app to English, placed a few pieces in Lines, Merge and Fit, and captured each screen, reading every capture before the next tap. The status and gesture bars were cropped off, the home screen was taken again signed out, and three leaderboards were captured. Six images went into `docs/screenshots/` at 720 px wide (home, the three games, Fit's level grid, the Merge leaderboard) and the README's Demo section shows them in a table. The app's language was set back to the phone's.
- **Verification:** Each capture was opened and checked before it was kept; the README table's six paths were checked against the files. DOC-01 now lists the screenshots as taken.
- **Team changes:** The member rejected some first shots, asked for the status bar to be cut and for the home screen without their username, chose a leaderboard shot after Claude said it shows every player's username, and picked the six images from Claude's recommendation.
- **Lessons or limitations:** Signing out hides a username on the home screen but not on the leaderboard, which shows every player's name; a screenshot meant for the README needs that check before it is chosen.

### 250. Release preparation, the Contributing section and the team reflection (2026-12-11, César Sánchez)

- **Task:** Before the 2026-12-14 delivery: prepare the GitHub release (10.4), finish the README's Contributing section (10.7) and write the team reflection (10.8, §7.2).
- **Branch / PR:** `docs/delivery-docs-cesar-sanchez`, pull request 85
- **Tool:** Claude Code, `claude-opus-5-5`, with `adb` for the phone.
- **Prompt:** "Yeah, it's fine, do it. Test the things you said on phone too. Queue the download link after publishing the v1, so wait for now. Then, explain 10.7 and 10.8 and how we can do them now." Then: "Make a set of many questions to ask, we answer and then you make a clean draft based on it."
- **Result:**
  - **Release:** release notes drafted outside the repository (what is inside, install steps, offline use, the sleeping server, the debug key); the APK's minimum Android version (7.0) read from the APK. On the phone in airplane mode the app started, each game played a move, Fit level 1 opened and the leaderboard showed its "can't connect" message.
  - **Questions:** Claude asked the member about scopes, the conditions before merging, who merges and branch names, then about AI's effect on speed, quality and learning, its main costs, what helped and what to change; the member answered, often in their own words.
  - **10.7:** the README's Contributing section is split into Commits, Branches and Pull requests: scopes are free with the usual ones listed, the member's name in a branch is optional, and a pull request merges with CI green, the `AGENTS.md` pre-PR checks, a phone check when the player sees or hears the change, and one approval; the reviewer merges. `commitlint.config.mjs`'s comment says scopes are free.
  - **10.8:** the team reflection, written from the member's answers and approved by them.
- **Verification:** The reflection's figures were checked against the mistakes-by-kind table; the release notes' game descriptions against the specs. The README has no TODO left, so DOC-01 is Done; with the reflection, AI-01 is Done.
- **Team changes:** The member asked where the assignment asks for 10.7: §6.1 asks for the Contributing section (commits, branches, pull requests), which already existed, while the scope list and the checks before merging were the team's own TODOs. The member chose free scopes, all four merge conditions and the reviewer as the one who merges, rejected the first layout of the reflection as hard to read, and approved the text. The "Learning" paragraph is mostly the member's own view, for César Reyes to confirm in the review.
- **Lessons or limitations:** A reflection built from the team's answers to many small questions keeps the team's voice better than a text drafted first and corrected after.

### 251. The review of pull request 85: the drafts confirmed and the Scope note fixed (2026-12-11, César Sánchez)

- **Task:** César Reyes reviewed pull request 85: one fix in `docs/requirements.md`, and his answer on every draft in his own entries and in the shared sections.
- **Branch / PR:** `docs/delivery-docs-cesar-sanchez`, pull request 85
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Yes, do all the fixes and drop the drafts"
- **Result:** The Scope note in `docs/requirements.md` no longer says Hexa Sort is drawn dashed in the extensibility diagram: Hexa Fill is the only dashed variant. Every "(draft)" left in this file is gone: the lessons of entries 46, 68, 70, 71, 97, 249 and 250 (confirmed by this member), of 91 and 99 (confirmed by César Reyes), entry 243's team changes, and the choice of prompts and kinds of mistakes, which both members confirmed. Entry 243's lesson is replaced with César Reyes's wording, since #84 changed the timing it described; entry 99's team changes are "None".
- **Verification:** A search finds no "(draft)" left in a field of an earlier entry; two mentions describe earlier changes (entries 169 and 248), and this entry's own lesson is a draft. The extensibility diagram's source was checked: Hexa Fill is its only dashed variant.
- **Team changes:** None; the changes are the reviewer's requests and the member's confirmations.
- **Lessons or limitations:** A draft mark is only useful while someone owns closing it; a review that answers every draft at once closes them all in one commit.

### 252. The last "to confirm" marks closed after the review of pull request 85 (2026-12-11, César Sánchez)

- **Task:** After pull request 85 was merged, César Reyes asked on it to close the "to confirm" marks left in the Team changes of entries 172 to 178 and to say which names were kept or renamed later.
- **Branch / PR:** `docs/confirm-ai-marks-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Check for comments on both prs"; then, in Claude's questions, the member chose to approve every name with a note on the renames, confirmed the review at medium, confirmed the drafted lessons and approved the branch name.
- **Result:** The marks of entries 172 to 179, 183, 186, 187 and 189 to 191 now say the team approved the names on 2026-12-11 (179, 183, 186, 187 and 189 to 191 carried the same mark, though the comment did not list them). Entry 174's team changes read "None", and entry 175 records the review at medium as confirmed. A dated note under entries 172, 173, 176, 177, 178, 183 and 191 names what each delegated name became: `SignInKeeper` the `IUserContext` port (entry 234), `RetryingSaveUseCase` `RetryProgressSaveUseCase` (entries 181 and 192), `ITokenStore.forget` `forgetIfKept` (entry 181), `SettingsDialog` `SettingsScreen` (entry 226), and the helpers no longer in the code. Entry 251's lesson is no longer a draft.
- **Verification:** Documentation only. Every name in the Team changes of entries 172 to 191 was searched for in `packages/` and `app/` on `main`; the notes list each one not found, and the entries that removed or renamed it were checked in the log and in `git log -S`. A search finds no "to confirm" left in entries 172 to 191 except entry 182's, which entry 183 answers.
- **Team changes:** The member chose the note on renames over dropping the marks alone.
- **Lessons or limitations:** A name approved long after it was chosen needs its later history beside it, or the approval reads as if the old name still stood.

### 253. A docs sweep: Fit's levels described as generated and kept, three requirement statuses, two diagram names, the log's introduction, the README's font credit and GEN-07's status and the record of AI tools brought up to date (2026-12-11, César Sánchez)

- **Task:** A sweep of the docs for leftovers like the "to confirm" marks of entry 252 found three places that still called Fit's levels drafts to tune by hand, though the team had chosen on 2026-12-10 to keep them as they are.
- **Branch / PR:** `docs/stale-doc-sweep-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Update checklist and check for similar issues on docs. Are there any still?", then "Yes, and do it yourself. Then apk still has to wait"; after a second sweep ("Do another sweep to check, both repos"), "Yeah" to Claude's proposed statuses; after a third sweep, "Yes, update and the do another sweep"; after a fourth, "Yes. Then another sweep"; then "Gen-07 was not tested but is theoretically possible. I'd like it marked like that or similar instead of "Partial""; after a sixth sweep, "Yes".
- **Result:** The README's status line, APP-05 in `docs/requirements.md` and FIT-15 in `docs/specs/fit.md` say the 15 levels were generated and that the team chose on 2026-12-10 to keep them as they are; APP-05 no longer cites the old checklist item 3.4, and calls `fit-16` to `fit-20` generated levels. No status moved. The level titles in `fit.json` ("Draft 1" and on) stay: the app never reads them, and changing them would mean new revisions and another upload to the backend. The second sweep moved three statuses in `docs/requirements.md`: REP-02, left as "—", is Not met, a status value added for it (two members have significant commits in both repositories, the third none, which is outside the team's control); APP-09 is Done, since its missing "completed levels" were Hexa Sort's; AI-02 is Done, since it names its three citations and no gap. The third sweep fixed two names in `docs/diagrams/layers-diagram.mmd` that entry 192 had renamed (`ReadElapsed` to `ReadElapsedTime`, `Login` to `LogIn`), rendered its PNG again, and corrected this file's introduction: the branch and Verification fields start at entry 74, not 47, and links to files changed later are kept as history. The fourth sweep found that the README's credits named only Fredoka, though the body text uses Nunito since pull request 59; the README now names both, as the app's Credits panel and license page already did. GEN-07 moves from Partial to a new status value, Written, untested: the extension guide is checked against the code but no fifth variant has followed it end to end. The sixth sweep checked this file against itself and found two tools left out: the Tools table lacked `claude-haiku-5-5`, with which entry 74's plan was also discussed, and the README's AI section named only Claude Code and claude.ai projects. The table now names Haiku, and the README also names the Claude Code subagents and Gemini's audits of merged pull requests.
- **Verification:** Documentation only. A search of `README.md`, `docs/` and `HANDOFF.md` for "to confirm", "(draft)", TBD, TODO and placeholder finds only `HANDOFF.md`'s historical section and `docs/EXTENSIBILITY.md`'s placeholder names, which are meant; every class name the docs cite exists in the code or is marked as replaced or removed. A search of `packages/` and `app/lib` found no code that reads a level's title. The second sweep checked every relative link and anchor in the Markdown files (broken ones are only in old entries of this file, which describe the code of their day), the commands in the README against CI, the code for TODO or FIXME markers (none) and the commit authors of both repositories with `git shortlog`. The third checked that every diagram's PNG is newer than its source, every class the diagrams draw and every file path written in backticks exists, every rule ID cited is defined, and the fields and counts of this log; the new PNG was opened to confirm it rendered. The fourth checked for wording of unfinished work, the SDK versions in the README against CI and the pubspecs, the backend's endpoint table, limits, environment variables and error codes against its code, and the credits against `app/assets` and `GameTheme`'s fonts.
- **Team changes:** The member asked Claude to make both fixes, this one and the backend's, without further review of the wording.
- **Lessons or limitations:** A decision to stop a task ends the "to do" wording about it too; the docs that announced the task have to be found and changed with it.

### 254. An audit of both repositories' docs and code: stale claims fixed in the README, the requirements, Fit's spec, the extension guide and three engine comments (2026-12-11, César Sánchez)

- **Task:** Check the docs of both repositories for issues and inconsistencies, audit the code for SOLID and Clean Architecture against the recorded decisions and trade-offs, say whether every important trade-off is recorded, then fix the docs that are worth fixing.
- **Branch / PR:** `docs/stale-doc-sweep-cesar-sanchez`, pull request 87
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Check for issues and inconsistencies in docs on both repos. Then make a full code audit for SOLID and Clean architecture. Please take into account recorded decisions and trade-offs for the audit. And analyze if all important and relevant trade-offs are recorded clearly", then "Ranks which fixes are worth doing and which are not", then "Yes, do, then the code fix branch. Run the workflow of checks before putting that PR on top of the docs one (would be 88) and do update the PR on the backend for the docs".
- **Result:** The audit found no broken layer rule and no language shortcut in the packages, and four design gaps the code fix branch takes on (the per-game colours in `GameTheme`, a pending-saves port no adapter implements, a default game named in the application layer, and a closed list of sounds that names each game's sounds). The docs fixed here: the README says the factory has six type parameters, not five; that `IObservable` imports event types from `engine`, besides `IPausable` and `IUndoable`; that `SavedMatchConverter` names the factory and repeats `StartGameUseCase`'s assembly for a reopened match, now a recorded trade-off; that `MatchPresenter` holds the match's sequencing and phase-gated pause, another recorded trade-off; which decorators are not aspects; and that `OpenGameUseCase` absorbs a failure no `LoggedUseCase` sees. `docs/requirements.md` fixes GEN-06's session bound, DIA-04's diagram count and coverage, TST-06, Q-5, Q-7, APP-01 and REP-03 (295 backend unit tests, counted again). FIT-02 no longer says the levels are designed by hand. `docs/EXTENSIBILITY.md` adds `TEvent`, the choreographer, the session observers and the save chain to its steps, counts seventeen steps, and lists `GameTheme` and the `.arb` files in its acceptance check. Three engine comments no longer say `StartGameUseCase` will assemble matches "later".
- **Verification:** The import checker reported no violation in 399 Dart files; searches of `packages/` found no nullable shortcut, cast, `!`, `$1`, `DateTime.now` or `Random()` in the domain, and no switch on the game. The backend's unit tests (30 files, 295 tests) and end-to-end tests (9 files, 72 tests) passed after generating its Prisma client locally. Every class and file the changed docs name was checked against the code; `dart format` and `dart analyze --fatal-infos` pass in `packages/domain`.
- **Team changes:** The member corrected the audit's first wording, "nothing implements `IPendingSaves`": `RetryProgressSaveUseCase` does, and only no adapter does. The member chose to fix all four design gaps on a branch of their own, stacked on this one.
- **Lessons or limitations:** Docs written while a feature was half built ("later", "four files", "all sixteen") go stale silently when it lands; a sweep should check each count and each "later" against the code.

### 255. The audit's four design gaps closed: each game's colors in a palette file of its own, the unsaved bests in a store behind their port, no default game in the settings, and each game's sounds with its choreographer (2026-12-11, César Sánchez)

- **Task:** Close the design gaps entry 254's audit found, on a branch stacked on pull request 87. First, `GameTheme` named every game's colors (`linesPieces`, `fitPieces`, `mergeTiles`), so a new game had to edit the shared look, and the logo, icon, splash, home and account borrowed Lines' colors from it.
- **Branch / PR:** `refactor/open-theme-and-pending-saves-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "I care most about explainations on why GameTheme is not extensible and why nothing implements IPendingSave", then "Can't the gameTheme be fixed by something like IGameTheme? How is the real fix for IPendingSaves", then "I want both. Are there any similar issues?", then "Yes, do, then the code fix branch. Run the workflow of checks before putting that PR on top of the docs one (would be 88) […]".
- **Result:** Each game's colors are a constant in its own file (`app/lib/theme/lines_palette.dart`, `merge_palette.dart`, `fit_palette.dart`), which `main` hands to the game's screen (`pieces:` for Lines and Fit, `tiles:` for Merge) and uses for its home tile. `GameTheme` keeps only `brandColors`, the app's own rainbow, which the logo, icon, splash, home and account read instead of Lines' colors. The extension guide's acceptance check now asks a new game for a palette file instead of an edit to `GameTheme`. Second, `IPendingSaves` was implemented only by `RetryProgressSaveUseCase`, an application class that kept the unsaved bests in a list of its own; now the port is the store (`add`, `all`, `saved`, `failed`, `forget`, `hasPending`) of `PendingSave` values, and the adapter `InMemoryPendingSaves` keeps them. `RetryProgressSaveUseCase` saves a new best once and adds it to the store when the save fails; `SavePendingProgressUseCase` retries each stored best and gives one up after 30 failed retries. A new best that fails is no longer saved again at once with the older ones; they all wait for the next run, which changes nothing since a saved progress keeps the best. `JsonFileProgressRepository` already serializes each game's saves, so dropping the retry's own run order loses no update; `main` skips a game's run while its last one is still going. Third, `AppSettings` named Lines as its default featured game, a game named in the application layer: `featured` is now an `Optional<GameId>`, empty before the first pick, and `HomePresenter` takes a `fallback:` game, which `main` gives as the first game of the home screen. Fourth, `SoundCue` was a closed enum that listed every game's sounds; it is now a value class like `MusicTrack`, which keeps only the cues every game shares, and each choreographer declares its game's own (`LinesChoreographer.place`, `MergeChoreographer.slide`), so a new game adds sounds without editing a shared type. Last, a test wins a Fit level in five moves where four suffice, through `StartLevelUseCase`, and expects two stars: it fails if the start gives the scoring a move counter other than the session's, the duplication the README records as a trade-off.
- **Verification:** `flutter analyze` reports no issues and `flutter test` passes all 218 tests; a search finds no `linesPieces`, `fitPieces` or `mergeTiles` left in `app/`. After the store: `dart analyze --fatal-infos` is clean and `dart test` passes in `packages/application` (122 tests) and `packages/adapters` (286). After the settings change: application 122, adapters 287 and the app 218 tests pass, with analyze clean; the same counts after the sound cues, and application 123 with the new test, which failed (3 stars instead of 2) when the scoring was briefly given a counter of its own. Before the pull request, the `verifier` and `extensibility-reviewer` subagents (`claude-sonnet-5-5`), the import checker (no violations in 404 files) and a `/code-review` at medium ran over the branch; the review's one fix is logged under Incorrect or suboptimal results. At the member's reminder ("Remember to please fix corresponding diagrams"), the layers and extensibility diagrams were brought up to date (the palette files, the choreographers and their sound cues, `IPendingSaves` and `InMemoryPendingSaves`, `HomePresenter`'s fallback) and their PNGs rendered again and opened to check them; the class and adapters diagrams draw none of the changed classes. Asked to show the classes, Claude pointed out doc comments it had left past 80 columns; at the member's "Yeah", it rewrapped them, and moved `AppSettings.toString`'s featured-game text into a private getter to keep that line short too.
- **Team changes:** The member asked whether an `IGameTheme` interface would fix it; Claude explained that an interface keeps the closed list of games, and the member chose palette files. Claude first proposed renaming the port `IUnsavedResults`; the member asked "Why unsavedResult and not pendingsaves but fixed", and the port kept its name. The member approved every name.
- **Lessons or limitations:** A shared object that lists one field per game is closed to a new game whatever interface it hides behind; the game's own data belongs with the game.

### 256. The review notes of pull requests 87 and 88, and every diagram checked against the code (2026-12-11, César Sánchez)

- **Task:** Apply César Reyes's notes on pull requests 87 and 88 and check whether every diagram of both repositories is still true to the code.
- **Branch / PR:** `docs/review-notes-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Check PRs for comments and requests, both game and backend", then "What are the things to fix? Enumerate them", then "Apply the fixes and check each diagram and if it remains true".
- **Result:** The three engine doc-comment lines the review named (`game_session.dart`, `undoable_game_session.dart`) are rewrapped under 80 columns, and the lessons of entries 254 and 255 lose their "(draft)" mark. Of the thirteen diagrams, five had fallen behind the code and are redrawn: `moves.mmd` drew `MoveCommand`, `TurnResult`, `IGameEngine` and both sessions without `TEvent`, and `engine.mmd` drew `IGameRules` the same way; `fit.mmd` drew `ILevelFactorySource` with six type parameters instead of seven; the full class diagram gave `FitLevel` a `layout String` instead of its `figure` and `pieces`, and lacked `LevelUnlockRule` (FIT-16), although the README says it draws every main class of the domain; `board.mmd` named `ICoord`'s `+` and `-` operators `plus` and `minus`; and the class and engine diagrams still called `SavedMatch`'s parameter `record`, renamed `savedMatch`. The pre-PR checks then found a sixth and three smaller gaps, fixed on the same branch: `states.mmd` drew `IMatchContext.playTurn` returning a `TurnResult` with one type argument instead of two (the `extensibility-reviewer`); the class diagram drew `FitLevel`'s new `figure` and `pieces` without edges, and `FitLevel`'s doc comment still called each level hand-designed (`/code-review`); and the class diagram's `MatchPresenter.start` lacked its `beats`, `audio` and `music` parameters (Claude, checking every generic argument count and the presenter's signature after the review). The other seven, among them the layers, extensibility and adapters diagrams, match the code. The review's nit that `linesPalette` repeats `GameTheme.brandColors`' six values is kept as it is: the brand and Lines' pieces are two decisions that match today, and tying them would make a brand recolor repaint Lines or bring a game back into `GameTheme`.
- **Verification:** `dart format` and `dart analyze --fatal-infos` are clean in `packages/domain`; the change there is comments only. A script compared every class, member and type parameter the diagrams draw with the Dart declarations, then listed each drawn class whose code changed after its diagram's last commit; each flag was read by hand, and the identifiers named in the layers, extensibility and adapters flowcharts were checked to exist. The six PNGs were rendered again with `tools/render-diagrams`; `board.png`, `moves.png` and `states.png` were opened whole, and the class, engine and Fit PNGs were checked to hold drawing in every third. Before the pull request, the `verifier` subagent (`claude-sonnet-5-5`) ran every CI command: format and analyze clean, and domain 630, application 123, adapters 287 (5 skipped) and the app 218 tests pass; the `extensibility-reviewer` found the engine touched in comments only; the import checker found no violation in 404 files; and `/code-review` at medium found the two gaps above.
- **Team changes:** The member chose to keep `linesPalette` and `brandColors` apart, and chose the branch name.
- **Lessons or limitations:** A diagram drawn from the code goes stale silently when a type parameter, field or parameter changes, so an audit compares each diagram with the declarations instead of reading it.

### 257. The drafted lesson of entry 256 confirmed, and a subagent's catch kept under reviews (2026-12-11, César Sánchez)

- **Task:** César Reyes noted on pull request 89 that entry 256's lesson was still marked "(draft)", and asked whether the `extensibility-reviewer` subagent's catch in mistake row 256 belongs under "reviews" or under "Claude" or "a tool".
- **Branch / PR:** `build/release-signing-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Check now, and also he told me: Pendiente de aerolinko: "Lessons" sigue en (draft) en las entradas nuevas de AI_USAGE.md (55 en el backend, 256 en el juego). Se lo dejé en los comentarios." (Spanish: "Pending for aerolinko: 'Lessons' is still (draft) in the new AI_USAGE.md entries (55 in the backend, 256 in the game). I left it in the comments."), then "Which is more reasonable?", then, after reading both entries in full, "Yes, confirm there are no more "draft" anything".
- **Result:** Entry 256's lesson keeps its wording and no longer carries "(draft)". The subagent's catch stays under "reviews": the log already counts the pre-PR review steps there, such as the `/code-review` runs of rows 188, 191, 212 and 255 and "the extensibility review" of row 213.
- **Verification:** Documentation only. A search of this file, the README and `docs/` finds no "(draft)" or "to confirm" mark left; the remaining mentions describe earlier changes or quote a prompt.
- **Team changes:** None; the member confirmed the lesson as written and chose to keep the count.
- **Lessons or limitations:** Who caught a mistake is counted by the kind of step that caught it, a review, the member or a tool, not by whether an AI ran that step.

### 258. Release builds signed with the team's own key (2026-12-11, César Sánchez)

- **Task:** Before the v1.0.0 release (DEL-01), sign release builds with a key of the team's instead of Flutter's debug key, which `flutter create` left in `app/android/app/build.gradle.kts` behind a TODO.
- **Branch / PR:** `build/release-signing-cesar-sanchez`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "We wait for his merge and then we can try release. I don't want release with default Flutter print", then "How do I make my own key", then "Builds are manual though", then "What is the proper path then?", then "Yes, with these fixes included first".
- **Result:** `build.gradle.kts` reads `app/android/key.properties` when it exists and signs release builds with the keystore it names; without it, release builds keep the debug key, so César Reyes and anyone else can still build one. The signing TODO and a stale TODO about the application ID, already set, are gone. The README's Getting Started section explains how to create the keystore with `keytool`, what `key.properties` holds, and how `apksigner` shows which key signed an APK. The keystore (`hexablock-release.jks`, alias `hexablock`) lives outside the repository, on the member's machine; Claude gave the `keytool` command for the member to run, so the password never passed through Claude, and Claude does not read `key.properties`. CI builds no APK, so it is unaffected.
- **Verification:** Two release builds with `flutter build apk --release`, each checked with `apksigner verify --print-certs`: without `key.properties` the APK is signed `CN=Android Debug`; with a throwaway keystore and a temporary `key.properties` in the scratch folder it is signed `CN=Throwaway Test`. Both throwaway files and the test APK were deleted after, and `git status` listed neither file while it existed. Before the pull request, the `verifier` subagent (`claude-sonnet-5-5`) ran every CI command (format and analyze clean; domain 630, application 123, adapters 287 with 5 skipped, app 218 tests pass) and confirmed git ignores `key.properties` and `*.jks`; the `extensibility-reviewer` found nothing to fix; the import checker found no violation in 404 files. `/code-review` at medium found two gaps, fixed on the branch: a relative `storeFile` was read from `app/android/app`, not from `key.properties`' folder, and a missing entry failed with Gradle's unclear null-path error. After the fix, three more builds: a `key.properties` without `storeFile` stops with "android/key.properties has no storeFile entry"; a throwaway keystore named by a path relative to `app/android/` signs the APK; and with no `key.properties` the APK is signed `CN=Android Debug` again.
- **Team changes:** The member refused a release signed with Flutter's debug key, which the earlier release plan used. The member chose the keystore's name, alias and place, chose a debug fallback over a failing build when the key is missing, and chose this Gradle setup over re-signing each APK by hand with `apksigner`. Switching keys means a phone with an earlier hand-installed build must uninstall it first; the release notes will say so.
- **Lessons or limitations:** A release plan names the key that signs it, because a debug-signed APK builds, installs and runs without any warning.
- *Note (2026-12-11):* After the pull request, César Sánchez created the release keystore (`hexablock-release.jks`, alias `hexablock`) with `keytool` and wrote `key.properties` himself; Claude checked only that both exist and that git ignores `key.properties`, listing its entry names, not their values. A release build from the branch was signed `CN=Cesar, OU=grupo-13-dds, O=UCAB, L=Caracas, ST=Caracas, C=VE`, and its certificate's SHA-256 (`65:73:37:5B:…:59:D8:3B:E1`) matched the keystore's, read with `keytool -list -v` run in English (`-J-Duser.language=en`), since keytool's Spanish output crashes on that listing.

### 259. Release v1.0.0 built, tested on a phone and published (2026-12-11, César Sánchez)

- **Task:** Publish the Android app as a GitHub release (DEL-01), signed with the team's key from entry 258, and link it from the docs.
- **Branch / PR:** `docs/release-v1-cesar-sanchez`; the release is [v1.0.0](https://github.com/grupo-13-dds/hexablock-game/releases/tag/v1.0.0)
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Yeah" (to building the release from `main`), then "Also remove previous version from phone and install", then "Worked fine", then "Done. Do the other thing now".
- **Result:** A clean `flutter build apk --release` from `main` at `14e9a7b`, the merge of pull request 90, gave `HexaBlock-v1.0.0.apk` (version 1.0.0, Android 7.0 or newer). Claude uninstalled the earlier debug-signed build from the member's phone over `adb`, installed this one and launched it. Claude rewrote the release notes from the earlier draft: an earlier test build must be uninstalled first, since Android refuses the key change; the APK is signed with the team's key, not the debug key; and the notes give the APK's SHA-256 and the signing certificate's. Claude created the release as a draft on `14e9a7b` with the APK attached, and the member published it. The README's Description links the release, Getting Started gains an "Install the release" section, and DEL-01 is Done. A dated note under entry 258 records the key's creation and fingerprint check.
- **Verification:** `apksigner verify --print-certs` on the built APK shows the team's certificate, whose SHA-256 matches the keystore's; `aapt2 dump badging` shows version 1.0.0, `minSdkVersion` 24 and three ABIs. On the phone, `dumpsys package` reports the same signature after the install. The member played the three games in airplane mode, including Fit level 1, then checked sign-in and the leaderboard online: "Worked fine". GitHub reports the uploaded asset's SHA-256 as `8c482075…a5e6f`, the one written in the notes; the published tag points at `14e9a7b`. The first `gh release create` was refused because it named the commit by a short hash; it was run again with the full one.
- **Team changes:** The member asked Claude to uninstall the old build and install the new one, published the release, and kept it as a full release, not a pre-release.
- **Lessons or limitations:** A release is checked where it will be used: the signature read from the phone and the checksum read back from GitHub, not only from the build folder.

### 260. The slimmed layers and extensibility diagrams checked against the code and fixed (2026-12-13, César Reyes)

- **Task:** Review pull request 92, which slimmed the layers and extensibility diagrams, against the code and fix what the code doesn't back.
- **Branch / PR:** `docs/fix-slim-diagrams-cesar-reyes`, stacked on `docs/slim-diagrams-cesar-sanchez`
- **Tool:** Claude Code, `claude-sonnet-5-5` for the review, `claude-opus-5-5` for the fixes.
- **Prompt:** "hay que aceptar el pr? o que hay que hacer" (Spanish: "Do we accept the PR, or what do we do?"), then "entonces lo arreglamos nosotros" ("then we fix it ourselves"), then "si aprueba" ("yes, approved") to a plan with six decisions.
- **Result:** Layers: the engine and the variant abstractions share one box, since they import each other; the screens' arrow to the mappers is gone; `main` reaches the application and the domain; the use cases carry their full `…UseCase` names; 14 boxes and 21 arrows, each backed by an import. Extensibility: `GameEngine` and the two sessions are the closed engine at the center, between the factory and the parts it calls; the factory is given the grid instead of creating it; edges name the interfaces each game implements; the cell bounds join the state box. Captions in the README and `docs/EXTENSIBILITY.md` and the ARC-06 and DIA-03 notes follow. Both PNGs come from the pinned Mermaid CLI 12.0.0.
- **Verification:** Every class name in both sources matches a declaration in `packages/` or `app/`; both PNGs were opened and are complete.
- **Team changes:** PENDIENTE
- **Lessons or limitations:** PENDIENTE

### 261. Repeated text removed from the README (2026-12-13, César Reyes)

- **Task:** Shorten the README without losing anything §6.1 asks for: first the text it repeats, then the design reasoning §6.1 does not ask for, moved to a new document.
- **Branch / PR:** `docs/slim-readme-cesar-reyes`
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "el readme del game hay cosas redundantes que se pueden reducir sin perjudicar lo que se pide?" (Spanish: "Does the game's README have redundant parts that can be cut without hurting what is asked?"), then "hazlo" ("do it") for eight of the eleven proposed cuts, then "haz el recomendado" ("do the recommended one") to move the reasoning to `docs/` instead of deleting it.
- **Result:** The layers table's status cells became one or two sentences with links to the sections that hold the detail; the two generic-engine tables no longer repeat the type parameters, and the Sort column is gone; a repeated ISP paragraph, a repeated diagrams paragraph, the repeated CI paragraphs and the scoring sentences that restated their tables were removed. The alternatives rejected and the costs accepted (who owns what in a match, the grid abstraction, Abstract Factory, the application's decorators, Observer, Command and Memento, State, Interface Segregation and the trade-offs table) moved to the new `docs/DESIGN-DECISIONS.md`; each README section keeps a one-line summary of what was rejected and a link. The README went from about 20,700 words to 15,800.
- **Verification:** Every relative link and anchor in the README and the new document resolves; every sentence removed from the README is in the new document.
- **Team changes:** PENDIENTE
- **Lessons or limitations:** PENDIENTE

## Critical evaluation

### AI-assisted share of the code

The share is computed from git by counting the lines added by commits that carry a `Co-Authored-By: Claude` trailer against all lines added under `lib/` and `test/` of `packages/*` and `app/`. As of 2026-12-01, on the head of `fix/audit-findings-cesar-sanchez` (`9db0390`), the method gives 54,679 of 54,679 added Dart lines (100 %): 247 of the 248 non-merge commits carry the trailer, and the one that does not, the repository's initial commit, adds no line under those folders. The count is of lines added over the whole history, so it includes lines later rewritten or deleted; the same folders hold 36,567 Dart lines today. The trailer shows that Claude took part in the commit, not how much of it Claude wrote: every member's sessions on this project ran with Claude Code, and each result was reviewed by the member who ran the session. The command was `git log --no-merges --numstat --format=@@%H -- 'packages/*/lib/*' 'packages/*/test/*' 'app/lib/*' 'app/test/*'`, summing the added lines of `.dart` files, split by the commits `git log --no-merges --grep='Co-Authored-By: Claude'` lists. On 2026-11-05, when the only app code was `packages/domain`, the same count gave 12,233 of 12,233 lines. The temporary play CLI in `tools/play_cli` was also entirely Claude-written. Update this figure as the team writes code of its own.

As of 2026-12-10, on `main` at `64eef99`, the same method gives 89,427 of 89,427 added Dart lines (100 %): all 282 non-merge commits that touch `packages/` or `app/` carry the trailer. The same folders hold 61,113 Dart lines today.

Outside the app, all of the following were written or drafted by Claude and reviewed by the member who ran each session:

- the two Dart helper scripts of the project's Claude Code skills, `.claude/skills/hexa-ai-usage-log/scripts/session_digest.dart` and `.claude/skills/hexa-clean-architecture-check/scripts/check_imports.dart`;
- the nine `hexa-*` skills;
- `docs/design-baseline.md`, from the team's decisions;
- the CI workflow;
- `README.md`, `AGENTS.md` and this file.

### Incorrect or suboptimal results

The two tables below, this one and the engine redesign's, hold 156 rows, each a result the AI got wrong or could have done better. Claude sorted them into six kinds, and the team confirmed the kinds on 2026-12-11; who caught each is read from the row's own wording.

| Kind | Rows | Examples (entry) | Caught by |
|---|---|---|---|
| Bugs in code or in a plan | 38 | A level refresh that could re-lock a won level (244); a Fit restart racing a move (214, 215) | Reviews 20, the member 13, Claude 5 |
| Claims not checked against the code or the files | 36 | A subagent's report naming a test it never wrote (17); a mostly blank class diagram reported as full size (123); the first explanation of the lag (229) | The member 12, Claude 14, reviews 9, a tool 1 |
| Over-design: types or patterns the problem did not need | 30 | A first saved-match design of 14 types (150); `MatchStateBase` and `IMatchOriginator` (engine redesign 1, 2); a hexagon-only `HexBoardPainter` (131) | The member, all 30 |
| Misreading the assignment, the team's decisions or the code | 18 | A time limit that lost the match, a rule nobody asked for (11, 32); dropping Command though §3.3 asks for it (engine redesign 5) | The member 13, Claude 3, reviews 2 |
| Breaking a project rule | 17 | `!` assertions and a cast (132); names chosen without asking (34, 35); classes written before their tests (42, 153) | The member 12, Claude 3, a tool 1, a review 1 |
| Process and tooling slips | 17 | Commit bodies over commitlint's limit (134); a writer subagent that ran `git rm` (121) | Reviews 5, the member 4, Claude 4, tools 4 |

| Entry | What the AI produced | How the team detected it | Correction |
|---|---|---|---|
| 2 | A README with two TODOs written as HTML comments, which GitHub doesn't display | Claude's own review in entry 3 | Rewritten as visible TODO lines |
| 5 | A workflow where a new push to `main` cancelled the previous push's run, leaving that commit without a result | The independent reviewer agent | Cancellation limited to pull-request runs |
| 4, 6 | The claim "no AI-written Dart code", true when written in entry 4, left in the README and this file after entry 6 committed two Dart scripts written by Claude | Claude's documentation compliance check, run at the member's request (entry 7) | Claim corrected in both files (entry 7) |
| 6 | No log entries or baseline status updates after entry 5, although the `hexa-ai-usage-log` and `hexa-baseline-keeper` skills say to do both after each piece of work | Claude's documentation compliance check; the member then pointed out these should have been automatic (entry 7) | Entries 6 and 7 added, four statuses updated, and a closing rule added to `AGENTS.md` (entry 7) |
| 7 | The first wording of the `AGENTS.md` closing rule ("after each commit"), which made the documentation updates a follow-up commit that would itself need updating, and a note under entry 4 that pointed to a sentence not in entry 4 | gentle-ai's reliability review of the correction branch | Rule reworded so the updates go in the same commit; note now names the sections that held the claim |
| 8 | Presented ODD task documents and per-variant spec files as alternatives to choose between, when they complement each other | The member questioned why a choice was needed | Both kept: ODD for task plans, per-variant specs for game rules |
| 9, 10 | Claude's decision D-37 and its instructions to the writer fixed the board's cell parameter as `TCell extends Object`; the writer then copied cells with a runtime `is IClonable` check and an unchecked cast in `HexBoard.clone` and `Piece.clone` | The `extensibility-reviewer` agent flagged the check; the member asked why bounded generics weren't used | Bound `TCell extends IClonable<TCell>` and an audit of every type parameter (D-38, entry 15) |
| 10 | `LayoutBoardBuilder` kept the cells of an earlier layout when `fromLayout` was called again | gentle-ai's reliability review of commit 2 | `fromLayout` resets the placed cells, with tests (entry 15) |
| 11 | An engine where redo ran outside `ResolvingState`, a rejected redo published two rejections and kept playing after time was up, a throwing listener left a won match in playing, and a listener replaying on every rejection recursed without end | gentle-ai's reliability review of the engine commit (the recursion had been noted by the core writer) | Engine switches state before publishing, `landOn` callback in `IMatchControl` (D-39, entry 16) |
| 17 | A subagent's report naming a test, `should_be_playing_when_only_an_off_outline_anchor_fits`, that it had not written | Claude searched for the test before committing and found no match | Claude wrote the test and confirmed it fails on the old code and passes on the fix (entry 17) |
| 15 | A `LayoutBoardBuilder.withShape` that silently dropped cells outside a new outline, including cells placed by hand | gentle-ai's reliability review of the fix commits | Cells are kept and `build()` throws (entry 18) |
| 11, 12 | A State design whose states called back into the engine through `IMatchControl`, and a `ShapeBoardBuilder` that added nothing over creating the board directly; Claude defended both when first asked | The member questioned both, and rejected Claude's next sketch because the engine created a state itself | States only decide; `IMatchControl` and `ShapeBoardBuilder` removed (D-40, D-41, entry 20) |
| 1, 9, 22 | A design baseline that duplicated the code and contradicted itself: replaced decisions left unmarked, classes that don't exist, an outdated outer-layer plan | The member noticed contradictions and slow agent sessions; Claude's analysis confirmed them | Baseline deleted; `docs/requirements.md` keeps the checklist and open questions (entry 22) |
| 9, 20, 21 | Bloated and redundant classes Claude designed: `ShapeOutlines` and its unused triangle and parallelogram, `ShapeBoardBuilder`, `IMatchControl`, `LinesConfig`, `MergeConfig`, and later a slide cache in `MergeRules`. Claude defended several of them when first questioned | The member questioned each one, and a read-only audit of every class confirmed the redundancy | Removed or reworked in entries 20 and 21; a class is kept only when code uses it or a planned variant needs it |
| 23 | A play CLI whose axial coordinates couldn't be read off the indented ASCII board, so most valid-looking moves were rejected | The member played a session and reported the errors | Rows and positions counted from 1, translated messages (entry 25) |
| 10, 12, 14 | `clone()` methods that returned `this` for immutable types (`MergeTile`, the test cells) and copies that shared their shape (`Piece`'s footprint, `HexBoard`'s outline), plus code comments citing decisions of the deleted baseline | The member asked whether `clone()` really copies, and a review against the assignment found the stale IDs | Strict `clone()` contract with the enum exception, and the IDs replaced by their reasons (entry 27) |
| 23, 25 | A play CLI with no Merge ending, a "Slid" message before rejected slides, no slot range check, a silently ignored invalid seed, an end check comparing a name string, and only renderer tests | gentle-ai's per-commit reliability reviews | Fixed with scripted screen tests (entry 26) |
| 11 | An engine that reported a refused move through two channels (an `accepted` flag and a reason) and could publish the refusal twice, stopped delivering events to later listeners when one listener threw, and published undo events before the match changed state | gentle-ai's per-commit reviews; Claude stashed the findings, and the member asked for each to be fixed | One rejection channel, every listener served before the first error is rethrown, state switched before publishing (entry 28) |
| 12 | A `FixedPieceSource` that was not clonable, so undo could not restore its position, and whose constructor kept the caller's piece objects | The stashed review findings, then a deep-copy test Claude wrote in entry 32 that failed on the old code | Source made clonable and its constructor copies the pieces (entries 28 and 32) |
| 28 | A follow-up list that still showed Q-6 as open after commit `52b472e` had already fixed it | Claude checked each stashed item against the code before acting | Item dropped; stashed items are now checked against the code first |
| 11, 32 | A `TimedRulesDecorator` that refused every move once the time limit passed and made the match lost: a game rule the assignment never states. Claude then deleted the class instead of reworking it | The member explained that time should change a level's stars (Fit), not refuse moves | Entry 33: the decorator is rebuilt once the team defines how time changes the stars |
| 13, 29 | Points written to the score twice in one Lines turn, once by `TurnTemplate` and again by `BonusMultiplierDecorator`, so whoever awards points also mutates the state | Found while drawing the scoring flow the member asked for | Proposed: decorators change only the turn's points and the engine adds them once; awaiting the member's decision |
| 29 | A `HexAxis` doc comment claiming the type stands for the three axes, while its public constructor lets any step become an axis | The member asked why `HexAxis` can't be a plain `HexCoord` | Proposed: a private constructor or an enum; awaiting the member's decision |
| 32 | A test-only wrapper that reads the fake clock directly instead of `MatchTimer`, so the engine tests no longer cover the timer's pause | gentle-ai's review of commit `450bd0c` (warning) | Pending the rebuilt decorator, which will read `ITimed` again |
| 28–32 | Process slips caught before or at commit: a commit body line that commitlint parsed as a footer, the ODD task file written with literal `\n`, a test calling the method `FakeClock.now` as a getter, and unused imports left after removals | commitlint, the analyzer, and Claude reading back the file | Message reworded and amended, file repaired, call and imports fixed before committing |
| 11, 20, 33 | A State pattern where states only returned the next phase and the engine ran the lifecycle (`beginTurn`, `endTurn`, a saved previous state), so `ResolvingState` was never observable; Claude then proposed a `Transition` result class and a hidden context interface for the states | The member asked whether the state was ever changed to resolving and whether the code complied with GoF State, and rejected both proposals | States do the work and call `GameEngine.changeState` at runtime; the setter announces `MatchStateChanged` (entry 34) |
| 11 | `GameEngine.undoable` handed out the `CommandHistory` itself, so a UI could undo while paused or after a win, with no event | Claude found it while moving undo into the match states | The engine implements `IUndoable` and routes undo through its state (entry 34) |
| 34, 35 | Names introduced without asking the member, against the rule in `AGENTS.md`: `before`/`after`, `resolve`/`replay`, `MatchStateChanged.state`, `_Transition` | The member asked what they were and said they had not been asked about | Listed and explained; `before`/`after` removed (entry 36); the rest await the member's decision |
| 41 | A question asking whether move limits are set per level, which the member had already answered | The member said so ("even thought i already said it") | The answer recorded in `FIT-01` |
| 42 | Fit's stars first planned as a field of the state, set by the rules and the decorator, when stars are Fit's score and belong to its scoring policy | The member asked why the scoring policy did not handle them | `FitScoring` gives the stars and `TimedRulesDecorator` lowers them; `FIT-14` reworded |
| 42 | Fit's classes written before their tests, against the test-first rule, and a test solution that assumed the wrong slot is refilled | Claude, when the first test run failed | Test data corrected; three deliberate bugs checked to fail the tests |
| 42, 43 | A move count that stayed raised when a move threw, levels allowed a minimum below their piece count, untested limit edges, and a CLI that forgot a turned piece on a refused undo; also a `git checkout` used to undo a test mutation that reverted Claude's own uncommitted CLI fixes | Two independent reviewer agents; Claude noticed the reverted fixes at once | Fixed with tests (entry 43); the CLI fixes re-applied and the mutation then undone from a copy of the file |
| 43 | A filled-in Code column in `docs/specs/fit.md` with a doubled separator on every row, which broke the table | Claude, when editing the spec in entry 44 | Separators repaired (entry 44) |
| 50 | A plan that said `ICommandHistory` "extends" `IUndoable`, though Dart doesn't let a class from another library extend an `interface class` | The writer, when the code didn't compile | `ICommandHistory` implements `IUndoable` (entry 56) |
| 52, 56 | Writer subagents named private test helpers, test parameters and two temporary CLI classes without asking, although their instructions repeated the naming rule | Claude Code, reading the writers' reports | Listed for the member to confirm; later instructions ask the writer to stop instead |
| 52 | A comment on the CLI's temporary timer stand-in that named the wrong section | gentle-ai's review of `94dd599` | Fixed in `682be4a` |
| 52 | A first review request that covered the PlantUML commit and section F together, which exceeded the reviewers' context budget, and a second that was refused while another section's new file was still untracked | gentle-ai (`lens_context_budget_exceeded`, then `invalid_request`) | Section F reviewed alone; the new file marked intent-to-add before the review |
| 55 | New tests inserted inside the last existing test's body | The full suite ("Can't call test() once tests have begun running") | Moved out before the commit |
| 50, 56 | A shortcut extension on `IGameEngine` (`MatchShortcuts`) and the `refuse` helper, kept from the spec, then a question proposing a third shared helper for undo and redo (`restoreMove`, `restore` or `undoOrRedo`), so three states would call it | The member ("No helper and no new class. Playing, Victory and GameOver hand UndoMove and RedoMove over to ResolvingState, exactly like PlayMove.") | Undo and redo go through `ResolvingState`; `Transition.refused` replaces `refuse`; the extension is removed and callers use `dispatch` (section B) |
| 51 | `docs/DECISIONS.md`, a new file created because the change spec named it, without checking it against the project's documentation (the `hexa-design-docs` skill puts trade-offs in the README's pattern and SOLID sections, and records in this file and the commit history) | The member ("DECISIONS.md is an artifcat recommended by another agent that does not know currently te correct docs format") | Its content moved to the README's Architecture section, and the file was removed |
| 50 | A spec and plan that let Victory and GameOver accept undo ("undoing out of `VictoryState` goes back to `PlayingState`"), carried into section E and into an explanation that undo after a win passes through Resolving, without questioning whether a won match should be final | The member ("so the match is in VictoryState. This is final. Your case makes no sense") | Only Playing accepts undo and redo; Victory and GameOver refuse every action (section B) |
| 62 | Proposed narrowing `createHistory()` to a non-null return in Fit's and Merge's overrides (a language feature) and keeping the nullable method on every factory, so Lines kept a method it can't honour | The member ("remove createHistory() from IGameVariantFactory, so no factory implements a method it can't honour (ISP)"; then "Undo goes through the Abstract Factory with the Null Object pattern") | Every factory returns a history; Lines returns the Null Object `NoHistory`; the engine's history is required |
| 62 | Recommended named record fields `({int from, TTile tile})` for Merge's change check, another language construct for a design question | The member ("no record and no extra class. Compute the change check inline during the slide"; "No language shortcuts, ONLY SOLID design") | One `changed` flag computed during the slide; the rule became hard rule 7 in `AGENTS.md` |
| 62 | Recommended keeping `MergeRules.standard(MergeTile? target)` with a doc line, a whole object passed to read one field and a nullable parameter standing in for a default | The member ("a parameter should ask only for what the method uses") | `MergeRules.standard({int target = 2048})`; the rule became hard rule 8 |
| 63 | Briefed a writer to build the spec's `Iterable` wrappers over dart:core's `Iterator` the same day the member had made "No language shortcuts" a hard rule, without checking the brief against it | The member ("No language shortcuts, this breaks it") | The unit was stopped and reverted before any commit; the iterator is now a hand-written GoF interface |
| 134 | Commit bodies written as one long line each, over commitlint's 100-character limit, in five commits of the first pull request | The commitlint check on the pull request; the member reported it | The bodies were rewrapped at 72 characters and the chain force-pushed; no file changed |
| 132 | Committed `!` assertions and a cast in the Lines screen (AGENTS rule 7), and named private classes without asking | Claude's own report after the member asked whether removing an unapproved alias was allowed | The cast and assertions were removed; the member approved the private names |
| 131 | Proposed a `HexBoardPainter` in the Flutter app, which would have tied every screen to hexagons | The member ("Can this presenters make different boards? Like square or triangle ones?") | Replaced before any code by `IBoardLayout` (one class per grid) and a generic `BoardPainter`; a test draws Lines with a fake square layout |
| 178–180 | Each class that absorbed a failure (the sync and keep-match wrappers, the save retry, `SignInKeeper`, the presenters, the sync gateway, `main`'s handlers) logged it itself, on top of the `LoggedUseCase` already wrapping the step that failed, so one failure was logged two or three times | A read-only scan of the application layer on 2026-12-02, then the member: "I want only a single loggedUseCase that should work for results (okay) errors and execution" | Entries 193 and 194: the aspect logs results, error types and time; the classes that tolerate a failure catch it silently |
| 194, 214 | `HttpProgressSyncGateway` made a best its mapper refused fail the whole sync, on the reasoning that only a bug makes a Fit best with no level | The teammate's review of the stack on 2026-12-03: a best kept by an older build would stop every later sync | The gateway leaves such a best out again, silently (entry 214) |
| 229 | The first explanation of the lag: the screen entrance repainting the board, to fix with a repaint boundary; measured on the phone, it changed nothing | The phone measurements Claude ran at the member's request | Withdrawn; the GPU tracing found the audio polling and the star glow (entry 230) |
| 229 | Said `beatsOver` already ran in a `finally` and that no test name lacked `_when_` | The saved 7.7 patch, read again while planning the fixes | Both fixed in entry 231 |
| 229 | The Gemini brief called a cold-start `MediaQuery` crash P0 and five `CurvedAnimation` fields leaks | A probe test of the splash mounted as `runApp` mounts it, and reading the fields' lifetimes | Turned down with that evidence |
| 229 | Listed the app's text scale as uncapped | Reading `HexaBlockApp` while fixing entry 232 | Turned down: `MediaQuery.withClampedTextScaling` already caps it at 1.3 |

### Engine redesign (entry 50)

From 2026-11-06 to 2026-11-09 a Claude design assistant (`claude-opus-5-5`) helped redesign the engine and wrote the change spec for Claude Code. The member kept a log of every incorrect or suboptimal result it produced.

Each result was found by one of these:
- **Member:** the member questioned the proposal.
- **Statement:** the project statement contradicted it.
- **Plan:** Claude Code's plan exposed it against the code.
- **Self-check:** the assistant found it while re-checking its own work.
- **Review:** two independent review subagents (Claude Sonnet), run at the member's request before the spec was sent.

| # | What the AI produced | How the team detected it | Correction |
|---|---|---|---|
| 1 | A separate `IMatchOriginator` interface for commands, duplicating `CommandHistory` (caretaker) plus the context | Member | Dropped; its methods moved to the context interface |
| 2 | An abstract `MatchStateBase` inherited by every state, only for one default | Member | Dropped; states implement `IMatchState` and use a `refuse` helper |
| 3 | The current match state on the engine while `changeState` lived on a session: a circular reference | Member | Fixed; moot once the session was removed (#7) |
| 4 | Renaming `StateMemento` to `MatchSnapshot` when it only needed new fields | Member | Kept `StateMemento` |
| 5 | Removing Command in favour of a stack of mementos, although §3.3 asks for Command for history, undo and redo | Statement | Command kept, paired with Memento |
| 6 | A list of "redundant" patterns (Composite, Iterator, Builder, `IRandomSeeded`, `ResolvingState`, merging Victory and GameOver, removing `createHistory()`), written before reading the statement, which requires them | Statement | All kept |
| 7 | A `MatchSession` class plus an event bus: over-design, since the statement makes `GameEngine` the orchestrator that notifies | Member | Removed; the engine is the State context and the Observer subject |
| 8 | A claim that §3.4 requires an `IGameEngine` interface | Member | Justification corrected: interface segregation and use-case tests |
| 9 | A private adapter `_EngineContext` to hide `restore` and `commit`, which `IGameEngine` already hides | Member | Removed; the engine implements both interfaces |
| 10 | A combined `MatchMetrics` interface and a private view, duplicating `IMoveCounted` and `ITimed` | Member | Removed |
| 11 | An `enter` method on every state, used only by `ResolvingState` (an ISP violation), then a separate `IEntryAction` | Member | Replaced by the member's idea: Playing hands the action over to `ResolvingState` |
| 12 | `IGameEngine.undoable` exposing the history, so outside code could skip the states and events | Self-check | `canUndo`/`canRedo`; undo only through `dispatch` |
| 13 | No guard against handing an action over repeatedly | Self-check | A second hand-over throws `StateError` |
| 14 | `MatchAction` not generic over the move type, so a wrong move failed only at runtime | Self-check | `MatchAction<TMove>`, the other actions `MatchAction<Never>` |
| 15 | The spec saying both "the session publishes events" and "the engine stays the publisher" | Self-check | Resolved by #7 |
| 16 | `Stream` and `sync*` suggested for Observer and Iterator, against the no-libraries rule | Member | Both written by hand |
| 17 | "Rewrite `SeededRandom` as xorshift or splitmix", though a cited hand-written mulberry32 already existed | Plan (Q2) | Kept; only `restoreFrom` added |
| 18 | Moving the generator into the engine without knowing it lived in `LinesState` and `MergeState`, then recommending moving it back | Plan (Q1, Q12) | The engine owns it; trade-off documented |
| 19 | "Stateless scoring policies" proposed in chat but missing from the spec | Member | Added to section F, with tests |
| 20 | `int moves` and `IMoveCounted moves` on the same class, and `state` meaning both a copy and the live state | Review | `moveCounter` on the context; `copyState()` on the engine |
| 21 | `dispatch` returning the first transition's result, so a move rejected in Resolving looked accepted | Review | The last transition's result |
| 22 | A same-points-after-undo test for every game, though Fit reads the live count and time | Review | Lines and Merge with a fixed clock; Fit with fakes |
| 23 | "Undo never affects the timer" next to "undo out of Victory resumes it" | Review | Undo never rewinds the timer; only phase changes pause or resume it |
| 24 | Snapshot rules left implicit (cloning, rejected moves and the generator, redo after a rejection) | Review | Capture clones; a rejected move restores `before`; redo is cleared only on acceptance |
| 25 | `initial = const MenuState()`, which can't compile with the engine's type parameters | Review | Nullable parameter with `?? MenuState()` |
| 26 | No recovery when a handed-over step throws | Review | The engine restores the previous state, then rethrows |
| 27 | Two contradictory rules on when diagrams are re-rendered | Review | Conversion commit and section I, then the same-commit rule |
| 28 | "The README embeds only the small diagrams", though §4 requires the class diagram | Review | Full diagram collapsed in the README |
| 29 | Spec lines left stale after the answers | Review | Listed as superseded in the approval |
| 30 | State × action combinations left undefined | Review | A full state × action table, covered by tests |
| 31 | For the shared undo and redo steps of Playing, Victory and GameOver: first a top-level helper function, then an `IHistoryNavigator` interface and class. That was over-design | Member ("Explain following SOLID design why these classes are necessary?") | Undo and redo are handed over to `ResolvingState`, like a move |
| 34 | Approved the engine building itself from the factory (Q10): `GameEngine(factory, seed, clock)` created its generator, timer and counter and asked the factory for the rest, which mixed creation with orchestration | Member | Constructor injection: the engine receives ready-made parts, and the match is assembled outside it (the CLI screens now, `StartGameUseCase` later) |
| 35 | For optional undo: a capability interface checked with `is`, then a separate `MatchSetup` class, then factories that construct the engine, then a Builder with the factory as Director. Each added a mechanism or coupling (a type check, a second place deciding what the factory should decide, games depending on the concrete engine, a builder that loses compile-time safety) | Member ("need to use Abstract Factory"; "the factory must still create rules, piece source, scoring and board"; "I still feel like it is a bad option") | Decided by the team: Null Object. Every factory produces a history; Lines produces `NoHistory`, which runs moves and records nothing. No type checks, and the engine's history is required |
| 36 | Dismissing Null Object as a "partial implementation", then recommending it without checking it against the team's earlier objection to an empty history. `NoHistory` honours its whole contract (an always-empty history), so it is not partial; but it is the empty history the team had questioned, which should have been stated up front | Member ("does it fix everything I told you?") | Trade-offs stated openly; the team chose Null Object and documents them in the README |
| 37 | Iterators that implement dart:core's `Iterator<T>`, wrapped in small `Iterable` classes so `for-in` works: the language's iteration protocol standing in for the GoF Iterator | Member ("No language shortcuts, this breaks it") | `IHexIterator<T>` is its own interface with `hasNext()` and `next()`, implemented by hand; callers loop with `while` |
| 38 | Introducing Transition values and a hand-over loop (states return what should happen; the engine applies it and passes actions on to Resolving). States already act on the context, so it was a second mechanism for one job; it forced Playing to pre-validate (double validation) and spread one move across Playing, the engine's loop and Resolving | External review, relayed by the team | Playing validated the move before handing it over, and the rules validated it again in takeTurn. Fixed: Playing does no check; the rules validate once, inside takeTurn, while the match is in Resolving. A rejected move goes Resolving → Playing, then MoveRejected. |
| 39 | Keeping MatchAction sealed after switching the states to default refusal. sealed forces every action into the engine's own library, so new actions could not be added as extensions; its only benefit (exhaustive switches) was no longer used | Team ("now match actions should not be sealed") | `abstract interface class IMatchAction<TMove>`; each action is a class implementing it; the table test is the safety net. |
| 40 | Keeping allows() on IMatchState after the states got a handle() switch with default refusal. allows repeated each state's list of accepted actions in a second place that could drift from handle; its only outside use (canUndo/canRedo) is answered by the history | Team ("why is this added still?") | IMatchState has only phase and handle; canUndo/canRedo come from ICommandHistory; the UI already knows the phase. |
| 41 | In `GameEngine.transitionTo`, a switch on the entered phase that started, resumed or paused the clock: the engine deciding by phase, so a new state would mean editing it | Member ("the engine must not decide by phase") | `IMatchState.clockRuns`; `transitionTo` calls `next.clockRuns ? _timer.resume() : _timer.pause();`, and the timer's `resume()` and `pause()` are idempotent |
| D1 | Split diagram renders with overlapping, unreadable text | Self-check | No automatic wrapping, a larger font, the ELK layout |
| D2 | The flow diagram missing the `GameEngine`–`IMatchState` link | Self-check | Shown in the proposal diagram |
| D3 | Two links inferred from an image, not from the code | Self-check | Marked unverified, to confirm against the code |
| D4 | Proposal diagrams briefly showing classes already dropped | Member (rule: update the diagrams with each fix) | Redrawn each time; titles carry their date |
| 99 | Claude Code advised dropping the move count and the playing time from `createRules` as unused parameters, before reading `docs/EXTENSIBILITY.md`, which offers them to rules that need them | Claude Code found it while updating that document and told the member | The member chose to keep the extension point; the change was undone and the interface comment now says why the parameters stay |
| 102 | Claude Code recommended a `GameSession` class, first as a wrapper around the engine and then holding the match's memory, and built it | The member asked whether the session only delegated work the engine already did, and to keep it only if it left fewer classes; Claude Code counted the classes and the forwarding members | The session was removed in the same work (entry 102) |
| 111 | Claude Code's first draft of the factory interface's comment offered a "level preview" as a reason to keep the piece source, a feature nobody asked for | Claude Code's own reread of the diff | The example was removed; the comment cites only the assignment's §3.3 products |
| 113 | Claude Code removed `Comparable` from `ICoord` on a request to drop outside libraries, mentioning only afterwards that it belongs to `dart:core` | The member asked whether bringing it back would break the no-libraries rule | `Comparable` restored (entry 115) |
| 117 | Claude Code described the proposed sessions without showing the session class, and its first factory sketch bound the session type to a concrete class, which would put a concrete type in the generic use cases | The member asked "You omitted completely the session class, why." and said "IGameSession should be an interface" | Claude Code showed both session classes and bound the factories to the session interfaces |
| 118 | Claude Code presented a combined `IUndoableGameSession` interface as needed | The member asked whether the session could just implement `IGameSession` and `IUndoable` | Removed: each factory binds its own session class and `main` hands each consumer one role |
| 118 | Claude Code called a per-match Fit factory "stateful", called it an open tension, and recommended per-game providers before weighing the Strategy pattern's known consequence | The member asked why Fit's factory was not stateless and whether a new game already creates a new counter and timer | The per-match factory was dropped; the parameters stay as a documented Strategy trade-off in the README |
| 118 | Claude Code called "factories created once at startup" a hypothetical case, although it is the documented design | The member asked "is this not false? The games are started with the use case" | Corrected with the factory interface's own doc comment |
| 118 | Claude Code called the check on coordinates of two grids an LSP breach | Reading `ICoord`'s contract, which already states the precondition | Reclassified as a compile-time against run-time trade-off; the detection gap is documented in the README and `docs/EXTENSIBILITY.md` |
| 118 | Claude Code listed the outcome objects as an open item after the member had added them to the plan | The member said he had already accepted it | Removed from the open items |
| 118 | Claude Code proposed an `IUndoableMatchContext` | The member asked why it existed | The undo and redo handlers receive the history as a parameter instead |
| 118 | Claude Code proposed a `MatchStateMachine`, so the match would no longer own its phase | The member asked why the match would not own the state | Each session owns its phase |
| 118 | Claude Code proposed a private context object although the README records it as a rejected alternative | The member asked how the engine did it | `GameSession` implements `IMatchContext` itself, as the engine does; the README's trade-off row is reworded for the session |
| 118 | Claude Code called a wrapping session a Decorator | The member said it is not a decorator | The wrapper was dropped for two independent sessions; a true Decorator was evaluated and rejected because undo would leave the State pattern |
| 118 | Claude Code used the temporary command-line tool as evidence for the real layers | The member said the CLI is crude and doesn't represent them | Arguments rest on the domain and the planned layers only |
| 119 | The plan for outcome objects missed that `conclude` also compared outcomes | Found while implementing | Claude Code asked; the outcome now tells `conclude` whether the match was won |
| 121 | A writer subagent ran `git rm` on a file although the parent session owned git | The writer reported it | Unstaged at once; the parent checked the index before committing |
| 123 | A redrawn full class diagram whose PNG was mostly blank, reported as "full size" and committed in 023c064 | The next diagram writer compared it with a scale-1 render; the parent looked at both | The render script draws diagrams over about 16,000 px at scale 1; the image was re-rendered (entry 124) |
| 146 | Early edits cited "checklist item 0.3" and similar inside `README.md` and `docs/requirements.md`, though that checklist lives in Engram and an artifact page, not in the repository | Claude noticed it while reusing the wording | The references were replaced by plain descriptions of the pending change before the commit |
| 148 | Moving every read of the match behind `ReadMatchUseCase` made Fit's once-a-second clock copy the whole game state and write two log lines per tick, undoing commit cb1d5cc | The second layer audit (finding N1) | `ReadElapsedUseCase` reads only the time, unlogged (entry 149) |
| 150 | Proposed «IHistoryRecord» implemented by both sessions, though `UndoableGameSession.undo()` returns `ActionResult` and the history's `undo()` returns `bool`, so a session cannot be the history | Claude, reading the states' and the session's history calls after the member asked why both sessions implement it | The session holds the wide view and passes the narrow one to its states |
| 150 | A first design of 14 types, including a position value type, a recorded-move interface, a saved-move DTO and an engine role that weakened the Memento | The member's challenges: "May the IRandomSource interface get a step attribute", "Why does IHistoryRecord have IRecordedMove instead of just the Commands", "What is SavedMove" | Cut to 10 types; the Memento stays whole through a throwaway engine |
| 150 | The domain design missed that the screens' "new game" and "retry" reuse `startMatch`, which would reload a lost save | Claude, while mapping the application and adapters at the member's request | `IMatchControls.restart()` added to the design |
| 150 | Asked to "update" the pre-polish audit page, Claude added a status banner and a link instead of rewriting it | The member: "I meant updating it as chaning the things to be resolved and mark only what is still wrong not just give the link again. It is my error's checklist" | The page was rewritten as an error checklist |
| 150 | The first reordered checklist kept confusing numbering | The member: "doing 3.5 second and 2.3 third is very confusing" | Renumbered in execution order, with "was" labels |
| 151 | Proposed a visitor interface for "nothing saved", explained by its pattern name | The member: "I feel like i dont get why a visitor would be needed" | A generic `Optional<T>` with `fold`, which also replaced six private helper types and four nullable fields |
| 151 | Counted six removed private helper types as "classes deleted", which read as if public classes went away | The member: "I meant if it deletes classes, not just fields or parameters" | Restated plainly: no public class or file is deleted; the change standardizes absence |
| 153 | The first recorder tests cited the gitignored task document (`// Rule: S3 of the saved matches.`) instead of a rule in the repository | Claude, recalling entry 146's lesson before the commit | The saved-match rules were written into the specs as LIN-13, LIN-14, MRG-13 and MRG-14, and the tests cite those |
| 153 | `MatchRecorder` was written before its tests, against the project's test-first policy | Claude, when the tests passed on their first run | Deliberate breaks showed three tests fail; logged here instead of claiming a RED |
| 154 | A test helper returned a named record with `dynamic` type arguments, a language shortcut AGENTS.md rule 7 forbids | Claude, rereading the test before running it | The helper takes the fake repository as a parameter and returns the typed decorator |
| 155 | The file repository read a save with no `version` key as a match instead of as nothing saved | The independent verifier's probe of hand-edited files | The version is part of the pattern a save must match; a test pins it |
| 155 | `load` let an I/O or text-decoding error escape instead of reading an unreadable file as nothing saved (LIN-13, MRG-13) | The native Gentle AI review's resilience and reliability lenses, after the member granted it | `load` runs in the write queue and reads any such file as nothing saved; a test with non-UTF-8 bytes pins it |
| 158 | The first rebase cut the branch at the fork point (`509c9cf`) instead of after the last commit already merged (`e956095`), replaying 23 merged commits | The rebase stopped on a conflict in an already-merged commit | Aborted; rebased with `--onto origin/main e956095`, after checking the two trees were identical |
| 158 | The draft said a new match starts on a new screen, to argue the single active-match slot is safe | Claude, checking the claim against `lines_screen.dart` before moving on | Corrected: a new game restarts inside the same screen (`controls.restart()`) |
| 164 | Saved-match code (entries 154 to 156) where a failed save hid an accepted move, a save that parsed but could not be rebuilt locked the game, and the screens lost the errors of "new game" and of the pause on leaving | The member's code review of PR #26 | Fixed in entry 164, with the review's three nits |
| 165 | A level catalog whose repeated-id check let ids that differ only in spaces through, a malformed record's log that never named the failing field, and an entry (158) that credited #27 with work from #29 | The member's code review of PR #27 | Ids trimmed before the check, the log names the field, and a dated note on entry 158 (entry 165) |
| 166 | `LinesState.clearedNothing` kept the last turn's line count, `addPoints` accepted negative points while the docs said the score only grows, and the name `canContinue` read as "play can resume" for a lost match | The member's code review of PR #29 | Each turn records its own lines, `addPoints` refuses a negative, and the name became `isKept` (entry 166) |
| 169 | The subagent that drafted entries 160 to 168 named the member who had asked for the overnight run as their author, not the one whose session ran | The member, reading the entries | Entries 160 to 168 credited to the member who wrote them (entry 169) |
| 207 | A layer report whose flows drew calls (some arrows pointing outward) and whose map gave `SessionObservers` two outward arrows | The member ("am i seeing classes in application that depend on adapters??") | Flows redrawn with use, implements and inheritance arrows through the inner layer's interfaces; a script checks that no map arrow points outward |
| 170 | A per-commit review that can approve code whose bug shows only across the whole pull request, the lesson drawn after the code review of the branch diff found the problems fixed in entries 172 and 173 | The code review of the branch diff, run for entry 170's session | The per-commit review was dropped; the four checks run on the whole branch diff before every pull request (entry 170) |
| 171 | `AccessToken.none` with `isPresent`, written for the account work (entry 167): a nullable under another name, against AGENTS.md rule 7, although the domain's `Optional` was importable | The post-merge audit's rule-7 finding | The token store gives back an `Optional<AccessToken>` and the use cases use `fold` (entry 171) |
| 172 | Sync and store code with gaps found in the audit: a `clear()` that failed on a file already gone, unawaited launch syncs with no error handler, a progress file written by overlapping saves, a refused token forgotten even when a newer one was kept, no deadline on HTTP calls, and a presenter left busy when an action threw; and `ProgressSyncingUseCase` made a move that ends a match wait for the HTTP sync, up to about 20 seconds | The post-merge audit (I-02 to I-10), and the code review run for entry 170's session for the wait; the per-commit reviews had approved the earlier commits | Fixed in entry 172, each fix with a test that failed on the old code |
| 173 | Mark mappers that accepted a negative score, stars or time from the backend, a sign-in that kept a token when the name could not be kept, a password field that kept its text and suggested words, screens that left a failed play, pause, undo or redo as an uncaught error, a Fit clock that raised an error every second when a level failed to start, a `setState` after the screen closed, and `stageFrom` not trimming a level id as the catalog does | The post-merge audit (I-11 to I-18) and the code review run for entry 170's session | Fixed in entry 173, each fix with a test that failed on the old code |
| 188 | A cell on screen named by its place in an unordered set, rebuilt by three kinds of classes, which made `takeBeats` take the whole state (rule 8); Claude's first fix only moved that order into one shared owner | The `/code-review medium` of entry 187, and the member, who rejected the first fix | Cells named by `CellKey`, their coordinate, so no class depends on the order (entry 188) |
| 191 | Music paused by "whatever plays": a match's late pause, after the player left it, silenced the menu; and the device output resumed the music after the background on its own, under the pause overlay | The `/code-review medium` of the step 6 stack | Pause and resume name their game's track, and only the mixer decides what plays again (entry 191) |
| 212 | A clear grouped any row of three or more cleared cells into a line, so side-by-side lines also drew bars across them; Merge's swipe area covered the header; a screen left while opening skipped its pause | The `/code-review medium` of the J2 pull request | A line is a whole row of the board; the swipe area starts below the header; only a settled screen skips its pause (entry 212) |
| 213 | A word-boundary sweep renamed every `recorder` to `converter`, including locals that really are recorders (a `PictureRecorder`, recording test views) | The extensibility review and `/code-review medium` of the rename branch | Those locals reverted; the sweep's leftovers renamed (entry 213) |
| 214, 215 | A Fit restart guarded by a spinner, pause and resume racing a move's show, and a fix whose late pause could reach another screen's match | The member asked for the kept findings to be fixed, and four `/code-review medium` runs | Requests run one at a time in the presenter; Fit restarts through its controls (entry 215) |
| 218 | The deployed backend's address guessed from the service name, `hexablock-api.onrender.com`, which is another project's | Claude, when that service's login asked for a username instead of an email | The build was stopped before it was installed; the real address, with its `-pro5` suffix, was checked and written in Getting Started |
| 242 | A first plan for cell images that worked only for the board shapes the app has today, and a cell-image fix expected to remove the slide stutter on its own | The member rejected the shape limit; the phone measurement showed the stutter unchanged after the cell images | Images keyed on each cell's corners; the stutter traced to the text glows and fixed on its own |
| 244 | A level refresh that could re-lock a level already won when the backend inserts one, that a bundled file at revision 1 would let any download override, and that accepted a download with no playable level | cereandel's review of pull request 83 | Entry 245: won levels stay unlocked (FIT-16), the bundled records carry the backend's revisions, and an empty download is refused (FIT-18) |
| 241 | Tray dots that animated with a zero duration under reduced motion, which Flutter refuses with an assertion | cereandel's review of pull request 79 | Entry 245: the dots jump to their page under reduced motion, with a test |
| 254 | Claims left stale by earlier entries: a factory with five type parameters, an extension guide without the event family, the choreographer or the session observers, "Fit uses all sixteen", three engine comments saying `StartGameUseCase` would assemble matches "later", and FIT-02's levels "designed by hand" | Claude's audit of both repositories at the member's request | Fixed in pull request 87 |
| 255 | A pending-saves retry that told the store a best was saved inside the save's own `try`, so a store failing right after a save that worked would count the best as failed, retry it and in the end give it up | The `/code-review` run before pull request 88 | The store is told outside the save's `try` |
| 138, 185, 213, 245 | Diagrams left behind the code: `TEvent` missing from the moves, engine and Fit diagrams (185), `FitLevel` drawn with its old `layout` (138), `SavedMatch`'s parameter still `record` (213), `LevelUnlockRule` never drawn (245); entry 254's audit missed them | Claude, comparing every diagram with the declarations at the member's request (entry 256) | Redrawn and rendered again (entry 256) |
| 256 | A diagram audit reported complete that missed `states.mmd`'s `TurnResult` with one type argument, since its script compared declarations, not the types drawn in return values | The `extensibility-reviewer` subagent before the pull request | A second script checked every generic argument count in the diagrams; `states.mmd` redrawn (entry 256) |
| 258 | A release key whose relative `storeFile` was read from `app/android/app`, not from `key.properties`' folder | The `/code-review` run before pull request 90 | The path is resolved from `app/android/` with `rootProject.file` |
| 258 | A `key.properties` missing an entry that failed with Gradle's unclear null-path error | The `/code-review` run before pull request 90 | Each entry is read through one helper that stops the build naming the missing entry |
| 259 | A `gh release create` that named the target commit by a short hash, which GitHub refused | GitHub's error (HTTP 422) | Run again with the full hash |

Lessons the member drew from this log:

- The assistant's main recurring error was over-design: a class or interface for a risk an existing piece already covered (#1, #7, #9, #10, #11). Asking "who actually uses this?" and "what already does this?" caught every instance.
- Advice given before reading the project statement or the code had to be reversed (#5, #6, #17, #18). Design advice should start from both.
- Claude Code's plan-before-changes step caught two spec errors (#17, #18) before any code was touched.
- An independent review before sending found eleven more (#20 to #30), mostly contradictions between answers given at different times.

### Team reflection

**Productivity.** AI made us faster, but not from the start. The first integrations were rough: the AI hallucinated, claimed work it had not checked and proposed designs nobody asked for, and reviewing that took much of the time it saved. That changed once we set up a workflow in which the design came from our own reasoning instead of being produced by prompting. With the specs, the rules and the design decided by us, it became easy to point out a mistake, and to see how and when it was really fixed. The design work stayed slow and was hard on the agentic tooling, but once it was in place, building on it became far faster and smoother.

**Quality.** We saw every outcome: code better than we would have written in the time, code that was over-designed, and code that was only as good as our review. Under the guidelines we ended with (the hard rules in `AGENTS.md`, the `hexa-*` skills and the log, independent checks and peer review), the first won, and designing first did the most. Of the 149 mistakes in this log, unchecked claims (33), over-design (30) and broken rules (17) cost us the most; bugs (35) became rare once we had code-review guidelines and reviewed each other's pull requests. The member running the session caught 84 of them, reviews 33, the AI itself 27 and tools 5.

**Learning.** Because the team answers for every line (§7.1), AI mostly taught us by making us defend each choice: a pattern, a generic or a layer went in only once we could explain it. It also explained and compared designs well, but we learned from that only when we challenged what it proposed.

**Our take.** AI works very well when it follows a design and rules of your own; used for quick results, it hides mistakes and bad design under fancy names. We designed before prompting and refused unverified claims from the start, and would keep both. Next time we would set up the rest of the workflow (rules, skills and review) from day one instead of after a rough start, and work in smaller pull requests reviewed sooner.
