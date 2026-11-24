# Integration handoff (temporary)

> Temporary file. It lays out what the Flutter side needs to talk to the backend and what is left to build in the application and adapter layers. Delete it once the app is wired end to end.
>
> State as of 2026-11-23, branch `feat/application-use-cases-cesar-sanchez`. The code and `docs/` win over this file wherever they disagree.

Read [`AGENTS.md`](AGENTS.md) first. Its hard rules bind everything below, and it asks for the team's approval before any new name (class, file, folder, branch, type parameter). Every name marked *working name* here is a proposal to agree on, not a decision.

## 1. What exists

**Domain** (`packages/domain`, pure Dart, 524 tests). It holds the generic engine and three variants: Lines, Merge and Fit. Sort is not specified yet.

- Each game is an `IGameVariantFactory`: `LinesFactory`, `MergeFactory`, `FitFactory(level, geometry)`.
- A match is a **session**:
  - `GameSession` for Lines, with no undo;
  - `UndoableGameSession` for Fit and Merge, which is also `IUndoable`.
- The README's "Who owns what in a match" explains the split.

**Application** (`packages/application`, 18 tests). Every use case implements `IUseCase<TInput, TOutput>`, whose method is `Future<TOutput> execute(TInput input)`.

| Use case | Input | Output | Notes |
|---|---|---|---|
| `StartGameUseCase(factory, clock)` | `StartGameRequest(seed)` | the factory's session type | Builds the whole match from the factory's parts and starts it. |
| `ApplyMoveUseCase<TCell, TMove, TState>` | `ApplyMoveRequest(session, move)` | `ActionResult` | `accepted`, or refused with a `reason`. |
| `UndoMoveUseCase`, `RedoMoveUseCase` | `IUndoable` | `ActionResult` | A Lines session can't be passed in: it does not compile. |
| `PauseGameUseCase`, `ResumeGameUseCase` | `IPausable` | `ActionResult` | Every session is `IPausable`. Paused time is not counted. |

No ports exist yet. There is no adapters package and no Flutter app.

## 2. Driving a match

Copied from [`whole_game_test.dart`](packages/application/test/use_cases/whole_game_test.dart):

```dart
final session = await StartGameUseCase(
  FitFactory(testLevel(), const HexGeometry()),
  _FakeClock(),
).execute(const StartGameRequest(seed: 1));
final applyMove = ApplyMoveUseCase<PieceId, FitPlacement, FitState>();

for (final move in testSolution) {
  await applyMove.execute(ApplyMoveRequest(session, move));
}

expect(session.phase, MatchPhase.victory);
```

- **Reading the match.** A screen reads `session.phase`, `session.copyState()` (a copy, safe to render), `session.moves` and `session.elapsed`. On an `UndoableGameSession` it also reads `canUndo` and `canRedo`.
- **Listening.** A screen subscribes with `session.subscribe(listener)`. The session announces each move's events and the match's end:
  - `MatchWon` or `MatchLost`, which carry a `GameResult`;
  - `ListenerFailed`, when a listener threw.

The end-of-match events are the hook for saving progress (section 4).

- **Telling the sessions apart.** `main` knows each factory's session type, so it hands the undo buttons only to Fit and Merge screens. Never check `is IUndoable` (AGENTS rule 7).

## 3. The backend, as the client sees it

The HTTP API exists only on the backend's **`feat/infrastructure`** branch. Its `main` and `develop` expose just `GET /health`. Swagger is served at `/api/docs`, and request examples are in its `docs/api-examples/`.

All routes are under `/api/v1`. The game ids are `lines`, `merge`, `fit` and `sort`, which match `GameId` in the domain. Every error body is `{code, message}`.

| Method | Path | Auth | Use |
|---|---|---|---|
| POST | `/auth/register` | none | `{email, username, password}` → `{accessToken, expiresAt, player:{id, username, role}}` (201) |
| POST | `/auth/login` | none | `{email, password}` → same session shape |
| GET | `/games/:gameId/progress` | player | The saved best marks: `{gameId, bests:[{levelId \| null, metrics, achievedAt}], improved}` |
| POST | `/games/:gameId/progress/sync` | player | `{marks:[{levelId?, metrics}]}` (at most 100) → progress, with `improved` |
| GET | `/games/:gameId/leaderboard?limit=` | none | Overall ranking (limit 1–100, default 20) |
| GET | `/games/:gameId/levels/:levelId/leaderboard?limit=` | none | Per-level ranking (fit, sort only) |
| GET | `/games/:gameId/levels?sinceRevision=` | none | Levels changed since a revision, plus `latestRevision` (fit, sort only) |
| PUT | `/games/:gameId/levels/:levelId` | admin | Create or update one level |

**Auth.**
- The token is a JWT valid for 7 days, sent as `Authorization: Bearer <token>`. There is no refresh token: after expiry the player logs in again.
- A bad or expired header gives 401 even on public routes, so drop the header rather than send a stale one.

**Progress is sync-only.** There is no "submit score" call: the leaderboard is built from the saved bests. The server keeps a mark only if it is strictly better, so re-sending is safe, which allows offline-first syncing. One invalid mark rejects the whole sync. The marks per game:

| Game | `levelId` | `metrics` | From `GameResult` |
|---|---|---|---|
| lines, merge | omitted | `{score}` | `score` |
| fit | the level's id | `{stars: 1..3, elapsedMs}` | `score` (Fit's score is its stars, FIT-14), `elapsed.inMilliseconds`, `levelId.value` |
| sort | the level's id | `{completed: 1}` | Sort is not specified yet |

The backend made `elapsedMs` optional because "the client does not keep it yet". The domain does keep it (`GameResult.elapsed`, paused time excluded), so send it.

**Levels.**
- The level envelope is `{gameId, levelId, order, title, difficulty 1..5, published, revision, updatedAt, content}`.
- The list **includes unpublished levels**, which the client must hide.
- There is no request for a single level, and no level is seeded.
- `content` is **any JSON object** for now: the format is open question Q-4. The obvious fit is `FitLevel`'s own fields (`layout` string, `pieces`, star `brackets`), and it has to be agreed on both sides.

## 4. Work ahead in the application layer

The use cases ARC-03 names but that are not built yet are **SaveProgress** and **SyncLeaderboard**. Each new use case is generic (one class for every variant), implements `IUseCase`, and depends only on ports declared in `packages/application` (ARC-03, ARC-04).

**Ports** (application interfaces; adapters implement them). The names are *working names*:

| Role | Why | Adapter that implements it |
|---|---|---|
| Local progress store (`IProgressRepository` is already named by the assignment and the README) | APP-09: completed levels, stars and scores per variant, offline | Local storage, plus an in-memory one for tests (TST-05) |
| Progress sync gateway | Sends marks and reads the saved bests | HTTP client for `/progress` and `/progress/sync` |
| Leaderboard reader | Leaderboard screens | HTTP client for `/leaderboard` |
| Auth gateway and token store | Login, register, keep the 7-day token | HTTP client, plus secure local storage |
| Level catalog | Fit (and later Sort) levels by id, in order | Bundled JSON assets, plus `/levels` delta sync |
| Seed source | AGENTS rule 4: `StartGameRequest.seed` must come from a port, not from `Random()` in a screen | Uses `Random.secure()` in adapters |
| Clock | `StartGameUseCase` already takes the domain's `IClock` | A `Stopwatch`-based adapter |

**Use cases** (*working names*):

- **Save progress.** Input: the `GameResult` from `MatchWon` or `MatchLost`. It reads the saved `Progress`, applies the factory's `IProgressModel.record(saved, result)`, stores the result and queues a sync. The factory already makes the progress model (`createProgressModel()`), so the use case needs the variant's factory or just its progress model, and its `gameId`.
- **Sync progress and leaderboard.** Turns the local bests into marks (table above) and posts them. A retry is harmless.
- **Read the leaderboard**, overall and per level.
- **Log in and register.**
- **List levels** (APP-02: progress indicator, locked levels) and **start a level** (section 5).

**Also pending in this layer:**

- **AOP-01.** At least one aspect, written as a decorator over `IUseCase<TInput, TOutput>` and applied in `main` (logging, timing, or error handling for the HTTP use cases). The README's AOP section describes the plan. Put it on the generic use case so it covers every variant.
- **Failures of I/O ports.** The domain answers match requests with `ActionResult`. The network and storage ports need their own way to report failure. Agree on one result type with the team. Don't return null for "failed" (AGENTS rule 7).
- **Rule 9.** Screens and view models call only use cases. They never build a `GameEngine` or call one.

## 5. Choosing a level

Today a `FitFactory` is built for one `FitLevel`, and `StartGameUseCase` is built for one factory. So picking a level means getting a factory for that level. The options:

1. **Recommended: a level catalog port and a "start a level" use case.**
   - The catalog loads a `FitLevel` by its `LevelId`.
   - `main` hands the use case a function that turns a level into its factory: `(level) => FitFactory(level, const HexGeometry())`.
   - The use case then assembles and starts the match the way `StartGameUseCase` does. That assembly should be shared, not copied.
   - It works for Sort with no change. Lines and Merge keep using `StartGameUseCase`, since they have no levels.
2. **The factory takes the level per call.** Adding a level parameter to `IGameVariantFactory` would force Lines and Merge to accept a level they ignore, and it changes an engine interface. Not recommended.
3. **`main` builds a new factory and use case per level chosen.** This is the simplest option, but a screen would need a construction hook from `main`, and the level list, locks and stars would have nowhere to live.

Whichever is chosen, the level list joins three sources: the catalog (order, title, difficulty, published), the local progress (stars per level), and an unlock rule. **No spec defines the unlock rule yet.** The backend has none either. Something like "a level opens when the previous one has at least one star" needs the team's decision and a rule ID in `docs/specs/fit.md` before any code (AGENTS rules 5 and 6).

## 6. Open questions to settle with the team

- **Q-4:** the JSON shape of `content` for Fit and Sort levels, shared by the bundled assets and the backend.
- The level unlock rule (APP-02), and whether unpublished levels stay hidden.
- Whether the client needs the backend's `feat/infrastructure` merged before integration starts, and the base URL per environment.
- Offline behavior: when a sync runs (end of a match, app start, both), and what the player sees on a 401 or 409 `CONCURRENT_UPDATE`.
- Sort's spec (Q-2), before any Sort level or mark can be sent.
