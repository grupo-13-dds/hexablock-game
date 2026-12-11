---
name: hexa-ai-usage-log
description: Maintains HexaBlock Suite's AI_USAGE.md (assignment §7.2) and the README's AI Usage section, which cover the tools table, one log entry per significant AI use, and the critical evaluation. It builds them from evidence in Claude Code transcripts, Engram and ODD task documents. Use it whenever AI work on HexaBlock should be recorded or reviewed, for example after a design session, after Claude writes code, tests or docs, or at the end of a working session. Also use it when someone says "log this", "add it to AI_USAGE", "document the AI use" or "backfill the AI log", asks what share of the code was AI-assisted, prepares the delivery or the defense, or touches the README's AI Usage section, even if they don't name the file.
---

# hexa-ai-usage-log

This skill is the only editor of `AI_USAGE.md` (repository root) and of the README's **AI Usage Documentation** section. Other `hexa-*` skills link here and never edit them.

## Why this file matters

The assignment allows AI on two conditions. First, the team answers for every line, whatever wrote it (§7.1). Second, undocumented AI use counts as plagiarism (§7.4). So the log must be:

- **Honest.** Never invent an entry, a percentage, a lesson or a team opinion. When evidence is missing, say so.
- **Traceable.** Each entry has a date and the member who ran the session, so the per-member participation check (§9) can rely on it.
- **Specific about failures.** §7.2 asks where the AI was wrong or suboptimal and how the team caught it. Those cases show that the team reviewed the work critically, so record them plainly.

## What §7.2 requires

The assignment is in Spanish. The required minimum, in English:

| Part | Content |
|---|---|
| Tools | Name of each AI tool; its version or model when known; its role in the team's workflow |
| Usage log, per significant use | Task or problem; tool; prompt (literal transcription or faithful paraphrase); result (code, design, explanation); changes the team made to it; lessons or limitations |
| Critical evaluation | Approximate share of the code that had AI assistance; cases where the AI was wrong or suboptimal, how they were detected and corrected; the team's reflection on AI's effect on productivity and quality |

The team also agreed (2026-11-02) that each log entry carries its **date** and the **member** who ran the session.

§7.3 also bears on the log. Document the prompts that worked best; never put credentials or personal data in prompts or in the log; and cite AI-provided algorithms or non-trivial explanations in code comments or docs (requirement AI-02 in `docs/requirements.md`).

## Workflow

### 1. Gather evidence

Use every source that applies, and note which ones you used:

1. **Claude Code transcripts.** One JSONL file per session lives in `~/.claude/projects/<encoded workspace>/`, where the encoded name is the workspace path with every character that isn't a letter or digit replaced by `-`. For example, `C:\Users\ana\GitHub\hexablock` becomes `C--Users-ana-GitHub-hexablock`. HexaBlock design work may also have run in other workspaces, so ask the member which folders hold HexaBlock sessions. Each member mines their own machine.
2. **The digest script.** Run it on the transcripts for the dates you're logging:

   ```bash
   dart .claude/skills/hexa-ai-usage-log/scripts/session_digest.dart --date 2026-11-02 <transcript.jsonl or folder>...
   ```

   For each session it prints the local time range, the models that replied, the tools called (MCP servers and subagents included), the user's prompts (those typed while Claude was still working start with "(queued)"), the answers given to Claude's questions (which usually record the team's decisions), and the files Claude wrote. It skips subagent records and compaction summaries, and exits with code 1 when no session has records on that date. It does not show Claude's replies.
3. **Claude's replies**, for the result, the errors and the lessons. Read the transcript around each prompt's timestamp with bounded excerpts. When a transcript is too large to read this way (several MB), delegate one read-only subagent per transcript. Give it the digest, the date window in UTC and the fields below, and have it return evidence with local times. It must not write the log.
4. **Engram.** Search the current project (`mem_search`) for decisions and session summaries from those dates.
5. **ODD task documents** (`odd/tasks/*.md`). Their Log section quotes the member's requests and decisions verbatim.
6. **Git history**, once the repository exists. Commits after a session show what the team changed. Commits made by Claude carry a `Co-Authored-By: Claude …` trailer.

### 2. Group the evidence into entries

Write one entry per task or problem, not per prompt. A good entry covers one outcome the team could name, such as "geometry design review", "first domain code and tests" or "stack choice". Several sessions can feed one entry, and one long session can yield several. A question-and-answer session counts when it shaped a decision.

### 3. Write the entries

Append each entry to the usage log in the format below. Entries are numbered in order and never renumbered, because other documents cite them. To correct an earlier entry, add a dated note under it and keep the original text.

- **Prompt.** Quote the member's words literally, typos included; a literal quote isn't edited, except that cuts are marked with "[…]". For a long prompt, quote its key sentences with the cuts marked, or write a faithful paraphrase labeled "(paraphrase)". For a prompt in Spanish, quote it and add an English translation.
- **Result.** Name the concrete output: files and folders, diagrams, the decision reached, the test results.
- **Team changes.** Record what the member rejected, corrected or redirected, in their own words where possible. If the team changed nothing, say "None".
- **Branch / PR.** The branch or pull request that holds the change, so the entry can be traced to its commits. Write "None" for a session that changed no file.
- **Verification.** The checks that were run on disk and their result (for example `dart analyze`, `dart test` with its count), never only an agent's report. For documentation-only changes, say what was checked instead.
- **Lessons or limitations.** Every entry has one, since §7.2 asks for it. Prefer what the member said. Otherwise draft one short sentence (about 30 words) from what happened, often a mistake that was caught, and mark it "(draft)" so the team confirms or rewrites it; never leave the field empty or "None".

### 4. Update the summaries, the tools table and the critical evaluation

- **At a glance.** Keep its numbers current and dated: the entry count and date range, the entries per member, the AI-assisted share, the number of logged mistakes and the most common kinds.
- **Index of the log by phase.** Add each new entry to the last phase, or start a new phase when the work turns to a new part of the project. Name the other members' entries in the row.
- **Prompts that worked best (§7.3).** When a prompt clearly produced a better result than the usual request (it found a problem, ruled out a shortcut, or set a rule the team kept), add a row with the literal prompt, its entry and what it produced, marked "(draft)" until the team confirms it. Check what the row says it produced against the entry before adding it.

- **Tools.** Add a row only for a tool the evidence shows was actually used, such as the models in the digest or the MCP servers in its "Tools called" line. Name versions exactly as recorded, for example `claude-opus-5-5`.
- **AI-assisted share.** Compute it from evidence and give its date and method. With git, sum the lines added by commits that carry the Claude trailer and compare them with all added lines in `lib/` and `test/`. Before git exists, state facts instead, such as "every file in `packages/domain` as of 2026-11-02 was written by Claude and reviewed by the team". Never estimate without a basis.
- **Incorrect or suboptimal results.** Add one row per case, linked to its log entry, and count it in the mistakes-by-kind summary above the table: bugs in code or in a plan; claims not checked against the code or the files; over-design; misreading the assignment, the team's decisions or the code; breaking a project rule; process and tooling slips. Who caught it comes from the row's own wording.
- **Team reflection.** Only the team writes it. Leave the placeholder until they do. You may suggest points drawn from the evidence, but put them in the conversation, never in the file.

### 5. Check before finishing

- [ ] The header's **Last updated** date is today's, and so is the date of **At a glance**, whose numbers match the file.
- [ ] No credentials, tokens, emails or absolute personal paths (`C:\Users\…`) anywhere in the file.
- [ ] No other projects or courses named. When a HexaBlock session ran in a workspace named after something else, write "an earlier Claude Code session".
- [ ] Each new entry has all ten fields (the date and member in its heading, plus the eight bullets), and its date falls inside the sessions it cites.
- [ ] Entry numbers continue the sequence, and earlier entries are unchanged except for dated notes.
- [ ] Show the member the new entries and say which fields are drafts.

## AI_USAGE.md format

When the file doesn't exist, create it from this skeleton. Keep its headings: the README and the defense refer to them.

```markdown
# AI Usage

**Repository:** <repository> — <one-line description>
**Course:** Desarrollo de Software, UCAB, NRC 15671
**Last updated:** <YYYY-MM-DD>

How the team used AI tools on HexaBlock Suite, as the assignment's section 7.2 requires. The team is responsible for all delivered code, whatever wrote it (§7.1).

## At a glance

As of <YYYY-MM-DD>:

| | |
|---|---|
| Log | <entries, date range, entries per member> |
| Main tool | <tool and model> |
| AI-assisted share | <share, from the critical evaluation> |
| AI mistakes logged | <count, the most common kinds, who caught them> |
| Prompts that worked best | <count, link> |
| Team reflection | <link> |

## Tools

| Tool | Version or model | Role in our workflow | Used by |
|---|---|---|---|

## How we work with AI

| Role | Who | What it does |
|---|---|---|

Rules: <the team's rules for working with AI, short, pointing to AGENTS.md for the full list>

## Prompts that worked best

| Kind of prompt | Prompt (entry) | What it produced |
|---|---|---|

## Index of the log by phase

| Phase | Dates | Entries | What happened |
|---|---|---|---|

## Usage log

Entries are numbered in order and never renumbered. Corrections are added as dated notes under the entry.

### 1. <Task> (<YYYY-MM-DD>, <member>)

- **Task:** <the problem in one or two sentences>
- **Branch / PR:** <branch or pull request, or "None">
- **Tool:** <tool, model>
- **Prompt:** "<literal quote>" (or a faithful paraphrase marked "(paraphrase)")
- **Result:** <what the AI produced>
- **Verification:** <checks run on disk and their result>
- **Team changes:** <what the team rejected, corrected or redirected, or "None">
- **Lessons or limitations:** <…>

## Critical evaluation

### AI-assisted share of the code

<a dated statement, and how it was computed>

### Incorrect or suboptimal results

| Kind | Rows | Examples (entry) | Caught by |
|---|---|---|---|

| Entry | What the AI produced | How the team detected it | Correction |
|---|---|---|---|

### Team reflection

_To be written by the team before delivery: the effect of AI on productivity and code quality (§7.2)._
```

## README section

`hexa-readme-structure` owns the README's skeleton; this skill owns the content of its **AI Usage Documentation** section. Keep that section short: two to four sentences naming the tools and their roles, the current AI-assisted share with its date, and a link to `AI_USAGE.md`. All the detail stays in `AI_USAGE.md`. If the README doesn't exist yet, leave it alone.

## Scope

- Both repositories need an `AI_USAGE.md` (§8, deliverable 7). This skill serves the app repository; the backend repository keeps its own file with the same structure.
- Citing an algorithm in code (AI-02) is `hexa-code-conventions`' job. When a log entry's result reached the code, check that the citation exists and mention it in the entry.
- When a logged change moves a requirement, update its row in `docs/requirements.md` in the same commit.
