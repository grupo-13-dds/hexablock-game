# AI Usage

How the team used AI tools on HexaBlock Suite, as the assignment's section 7.2 requires. The team is responsible for all delivered code, whatever wrote it (§7.1).

## Tools

| Tool | Version or model | Role in our workflow | Used by |
|---|---|---|---|
| Claude Code (Anthropic) | `claude-opus-5-5` | Design consultation, writing project documentation (README, agent instructions) and repository setup, always reviewed by the member who ran the session | César Sánchez |
| Engram (MCP server for Claude Code) | 3.6.0 | Persistent memory across Claude Code sessions: stores the decisions approved in a session so later sessions start from them | César Sánchez |
| gentle-ai | 4.3.1 | Configures the Claude Code workflow: the project skill registry, session hooks and the optional review agents. It is a harness around Claude, not a model | César Sánchez |

## Usage log

Entries are numbered in order and never renumbered. Corrections are added as dated notes under the entry.

Before development started, the design was ideated with Claude Code (`claude-opus-5-5`) between 2026-10-29 and 2026-11-02, which produced [docs/design-baseline.md](docs/design-baseline.md); those ideation sessions are not logged entry by entry.

### 1. Agent instructions file, AGENTS.md (2026-11-03, César Sánchez)

- **Task:** Recover the planned content of the coding-agent instructions file, which had been left pending in an earlier design session, agree on its rules, and create it.
- **Tool:** Claude Code, `claude-opus-5-5`, with Engram.
- **Prompt:** "what was the AGENTS.md file going to have inside? i feel like we left that stashed. Try again", then "We also talked about a Claude.md that imports it", and finally "for now, create the AGENTS.md file".
- **Result:** Claude found the plan in an earlier session's transcript and proposed seven hard rules, each with its source in the assignment. After the member's answers it wrote `AGENTS.md`: a project summary, the repository map with each package's allowed dependencies, the per-package commands, six hard rules, the naming and test conventions, and an "Ask before" list.
- **Team changes:** The member approved the seven rules ("i approve them"), had rules 1 and 4 merged into one (leaving six), added naming to the "Ask before" list, and chose one spec file per variant ("explain which option would be recommended for 1, and yes for 2 and 3"). The spec folder and the rule-ID format are still undecided, and the file says so.
- **Lessons or limitations:** (draft) Plans discussed but not written down are easy to lose between sessions; Claude could only recover this one from an old transcript.

### 2. Repository setup and README skeleton (2026-11-03, César Sánchez)

- **Task:** Move the project files into this repository and give the README every section the assignment's §6.1 asks for, keeping incomplete sections as a title with a TODO.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "[…] this is the new place, do it. Also please modiy the README.md to have all points asked by the projects file, and whichever part is incomplete so far just leave the title and a TODO on parts we dont have as to keep the stucture"
- **Result:** The project files (agent instructions, the domain package shell, docs and the project's Claude Code skills) were copied into this repository and checked with `dart pub get` and `dart analyze` in `packages/domain`. `dart test` reported "No tests ran", as expected for a package with no code yet. `README.md` was rewritten with the 13 sections of §6.1, filled where facts existed and marked TODO elsewhere.
- **Team changes:** None recorded; the member reviewed the README in the next session (entry 3).
- **Lessons or limitations:** (draft) Claude's memory and session history are tied to the folder path, so a move needs them copied or aliased; Claude explained this before copying.

### 3. README completeness review (2026-11-03, César Sánchez)

- **Task:** Check the README against §6.1 and the assignment, give every incomplete part a clear TODO, report any section missing entirely, and confirm that gentle-ai is active in this repository.
- **Tool:** Claude Code, `claude-opus-5-5`, with gentle-ai.
- **Prompt:** "please evaluate the state of the README.md file and check on it's completeness, if any part is incomplete i should have a clear TODO on it. Please inform if there are any whole blocks missing where there is no even a title or a TODO", then "read the whole project for context files which should completely answer most questions, if you found a missing TODO block then add it, also confirm the usage of gentle-ai".
- **Result:** No §6.1 section was missing. Claude found two TODOs hidden in HTML comments (invisible on GitHub) and four gaps no TODO covered: the per-pattern code snippet (§3.3), the class and reason behind each SOLID example (§3.2), install steps for the packages that have no `pubspec.yaml` yet, and the missing explanation of Hexa Merge's absence. It added those TODOs. It also confirmed that gentle-ai 4.3.1 is installed, that its hooks run in this repository, and that its review gate is on by default.
- **Team changes:** None.
- **Lessons or limitations:** (draft) The README showed only three games while the assignment requires four; the reduction still needs the teacher's written confirmation.

### 4. This file, AI_USAGE.md (2026-11-03, César Sánchez)

- **Task:** Create the AI usage record the assignment's §7.2 requires, in the format the project's `hexa-ai-usage-log` skill defines, starting from the point the member chose.
- **Tool:** Claude Code, `claude-opus-5-5`.
- **Prompt:** "Please make sure to comply with the correct AI_USAGE.md file depicted in the project with the current tools provided"
- **Result:** This file, built from the Claude Code session records of 2026-11-03 through the skill's digest script, plus the README's AI Usage Documentation section.
- **Team changes:** None yet.
- **Lessons or limitations:** The log starts on 2026-11-03 by the member's choice. Earlier AI-assisted design sessions (2026-10-29 to 2026-11-02) are not logged here, and their code was deleted on 2026-11-02 so the team could rewrite it.

### 5. CI pipeline with GitHub Actions (2026-11-03, César Sánchez)

- **Task:** Set up a CI pipeline for the repository and explain how to configure it on GitHub.
- **Tool:** Claude Code, `claude-opus-5-5`, with a second Claude Code agent as an independent reviewer.
- **Prompt:** "Now please help with the installation of the CI/CD pipeline for github and how to properly setup"
- **Result:** `.github/workflows/ci.yml` with two jobs. `analyze-and-test` runs `dart pub get`, `dart format`, `dart analyze --fatal-infos` and `dart test` for every package under `packages/`, on Dart 3.11.0 and stable. `commitlint` checks every commit message of a pull request, set up in `package.json`, `package-lock.json` and `commitlint.config.mjs`. Before writing it, Claude found that `dart test` fails on a package with no tests, so the workflow skips it until the first test exists. It also ran the checks on a downloaded Dart 3.11.0 SDK to confirm the minimum version works.
- **Team changes:** The member chose the file name (`ci.yml`), the job name (`analyze-and-test`), the SDK matrix (3.11.0 and stable) and adding commitlint on pull requests, from options Claude offered.
- **Lessons or limitations:** The pipeline was only tested locally; its first real run happens after the push. (draft) An independent review caught a setting a single pass missed (see the table below).

## Critical evaluation

### AI-assisted share of the code

As of 2026-11-03 the repository holds no Dart source code: `packages/domain` contains only its package files and empty folders. The share will be computed from git once code is committed, by counting the lines added by commits that carry a `Co-Authored-By: Claude` trailer against all lines added under `lib/` and `test/`. On the documentation side, `README.md`, `AGENTS.md` and this file were written by Claude and reviewed by the member who ran each session.

### Incorrect or suboptimal results

| Entry | What the AI produced | How the team detected it | Correction |
|---|---|---|---|
| 2 | A README with two TODOs written as HTML comments, which GitHub doesn't display | Claude's own review in entry 3 | Rewritten as visible TODO lines |
| 5 | A workflow where a new push to `main` cancelled the previous push's run, leaving that commit without a result | The independent reviewer agent | Cancellation limited to pull-request runs |

### Team reflection

_To be written by the team before delivery: the effect of AI on productivity and code quality (§7.2)._
