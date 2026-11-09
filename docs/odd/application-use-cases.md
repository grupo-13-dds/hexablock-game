# Application layer: the use cases

> ODD task document: a large task (a new package, many files). Specs, Tasks, Log.

## Specs

**Request (verbatim, César Reyes, 2026-11-09):**
> "quiero que pueda subir el codigo del ultimo diseño que tenemos con esos detalles y problemas que dejamos abiertos en el thread [...] y lo haces en una rama aparte siguiendo todas las indicaciones para el repo que mencionamos y subiendo esas nuevas implementaciones"
>
> (English: upload the code of our latest design, with the details and open problems we left in the thread, on a separate branch, following every repository rule, and push the new implementation.)
>
> Follow-up: "no vayas a hacer el pr" (don't open the pull request).

**Design:** the team's use case design of 2026-11-09 (claude.ai page "HexaBlock casos de uso", decisions UC-1 to UC-8). The domain is used exactly as it is today.

**Acceptance criteria:**
- [x] `packages/application` exists, depends only on `domain`, and passes `dart format`, `dart analyze --fatal-infos` and `dart test`.
- [x] Every use case implements `IUseCase<TInput, TOutput>` (AGENTS.md, hard rule 3) and is one generic class, never one per variant (§3.4).
- [x] The use cases depend only on the domain and on ports declared in this layer (`check_imports.dart` passes).
- [x] `GameSession` exposes no way to play, undo or pause; the outer layers import only `application.dart` (UC-3).
- [x] One aspect, `LoggingUseCaseDecorator`, wraps any `IUseCase` (§3.5, AOP-01).
- [x] Tests named `should_[expected]_when_[condition]`, in Arrange-Act-Assert, with hand-written fakes.
- [ ] UC-4 and the other pending items below, decided by the team.

**Design decisions taken by the team:**

| ID | Decision |
|---|---|
| UC-1 | One interface, `IUseCase<TInput, TOutput>`, with an async `execute` that returns the output (no output boundary), so one decorator wraps any use case. The design page writes the type parameters as `TRequest, TResponse`; the code keeps `TInput, TOutput`, the names in `AGENTS.md`. |
| UC-2 | One generic class per use case; `main` creates one typed instance per variant. |
| UC-3 | `GameSession` holds the match in progress. Its engine, rules, timer and progress model live in `SessionParts`, which `application.dart` does not export. |
| UC-4 | **Pending**, see below. Today `StartGameUseCase` creates the timer and asks the provider for a factory per play with `forPlay(levelId, timer)`. |
| UC-5 | Undo and redo are separate use cases; a game without undo answers `accepted: false`. |
| UC-6 | `MoveResponse` is a snapshot for repainting; animations come from the domain events (Observer). |
| UC-7 | Ports declared here: `IVariantFactoryProvider`, `IProgressRepository`, `ILeaderboardGateway`, `ILogger`. |
| UC-8 | The first aspect is `LoggingUseCaseDecorator`. |
| GameResult | Option C: `SaveProgressUseCase` builds a `GameResult` from generic data only; each variant's `IProgressModel` interprets it. |

## What was built

```
packages/application/lib/
  application.dart                 the public library (exports)
  src/i_use_case.dart
  src/ports/                       IVariantFactoryProvider, IProgressRepository, ILeaderboardGateway, ILogger
  src/session/                     GameSession (+ SessionParts), StartGameRequest, ApplyMoveRequest, SessionRequest, MoveResponse
  src/progress/                    ProgressResponse
  src/leaderboard/                 SyncLeaderboardRequest, SyncResponse
  src/use_cases/                   StartGame, ApplyMove, UndoMove, RedoMove, PauseGame, ResumeGame, SaveProgress, GetProgress, SyncLeaderboard
  src/aspects/                     LoggingUseCaseDecorator
```

## Pending (open problems)

1. **UC-4, the factory keeps the data of one play.** `IGameVariantFactory` says each factory is "created once in `main`", but `FitFactory(level, timer)` keeps the timer and the history of one play: two plays sharing one factory would share the history, and the factory both creates and keeps state (SRP). The use cases work with the domain as it is: `IVariantFactoryProvider.forPlay(levelId, timer)` returns a factory per play. Proposed, not decided: a stateless `const FitFactory(level)` that receives the play's timer and move counter in a `MatchContext(ITimed timer, IMoveCounted moves)` through `createRules(match)` and `createScoringPolicy(match)`, with a `NoMoveCount` Null Object for variants without history; the port would become `forLevel(levelId)`. It changes an engine interface and the three factories, so it needs the team and César Sánchez first (AGENTS.md, "Ask before"). Only `StartGameUseCase` and the provider would change.
2. **`stars` in `GameResult` (option C).** `SaveProgressUseCase` never sets `stars`, so `LevelStarsProgress`, which reads `result.stars`, records 0 stars for Fit until `stars` is removed and `LevelStarsProgress` reads `result.score` (FIT-14). That is a domain change waiting for the team's confirmation.
3. **`ListLevelsUseCase`** was left out: the "locked level" rule (§5.1) does not exist in the domain, and the team has not chosen between this use case and calling `GetProgress` plus a level repository from the level screen.
4. **Wiring.** No `main` exists yet, so nothing creates the use cases per variant or wraps them in the logging aspect. No adapter implements the ports yet.
5. **Per-variant integration tests (TST-05)** with each real factory.

## Deviations from the design page, for the team to confirm

- `GameSession` exposes `canUndo` and `canRedo` instead of `undoable`: an `IUndoable` would let a view model call `undo()` and skip the use case and its aspects, which UC-3 forbids.
- `GameSession` also has `unsubscribe`, so a view model can stop listening when its screen closes.
- `LoggingUseCaseDecorator` also takes an `IClock` and a `name`: it measures the duration with the clock port, never with the system clock, and the name labels each log line.
- `PauseGameUseCase` and `ResumeGameUseCase` report `accepted` by whether the phase changed, because `GameEngine.pause()` and `resume()` return nothing.
- `SaveProgressUseCase` throws `StateError` for a match that has not ended, and saves only when the progress changed.
- New names not on the page: `SessionParts`, `openSession`, `partsOf`, `snapshotOf` (package-internal), the folders under `lib/src/`, and the branch `feat/application-use-cases`.

## Tasks

| # | Task | Who | Status | Evidence |
|---|---|---|---|---|
| 1 | Package, `IUseCase`, ports | César Reyes with Claude Code | done | `packages/application/lib` |
| 2 | Match use cases and `GameSession` | César Reyes with Claude Code | done | `test/use_cases/*` |
| 3 | Progress and leaderboard use cases | César Reyes with Claude Code | done | `test/use_cases/*` |
| 4 | Logging aspect | César Reyes with Claude Code | done | `test/aspects/*` |
| 5 | UC-4, `stars`, `ListLevels` | team | pending | |

## Log

- 2026-11-09: the team decided to keep the domain as it is and leave the factory problem (UC-4) for later, documented as pending.
- 2026-11-09: built on branch `feat/application-use-cases`, pushed without a pull request at César Reyes' request.
