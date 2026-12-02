# Integration handoff (historical)

> The backend integration this file was written for is merged: the application and adapter layers hold the network ports, the HTTP gateways, the sync and the account and leaderboard use cases, and the app has an account screen and a leaderboard screen (README, Architecture; `docs/requirements.md`, API-01 to API-03).
>
> Only section 3 is still cited: the code, the tests and `docs/requirements.md` (Q-4) name it for Fit's agreed level format. Every other section describes the project as of 2026-11-24, branch `feat/application-use-cases-cesar-sanchez` (for example, 531 domain tests, a missing sign-in and sync, and the work listed as ahead), and the code and `docs/` win over it. Delete this file once Fit's level format has moved to `docs/specs/fit.md` and the citations point there.

Read [`AGENTS.md`](AGENTS.md) first. Its hard rules bind everything below, and it asks for the team's approval before any new name (class, file, folder, branch, type parameter). Every name marked *working name* here is a proposal to agree on, not a decision.

## 1. What exists

**Domain** (`packages/domain`, pure Dart, 531 tests). It holds the generic engine and three variants: Lines, Merge and Fit. Sort is not specified yet.

- Each game is an `IGameVariantFactory`: `LinesFactory`, `MergeFactory`, `FitFactory(level, geometry)`. A factory makes its match's generator from a seed: Lines and Merge a `SeededRandom(seed)`, Fit a `NoRandom` (it ignores the seed).
- `LevelUnlockRule` holds FIT-16: level 1 is always unlocked, and completing a level unlocks the next.
- A match is a **session**:
  - `GameSession` for Lines, with no undo;
  - `UndoableGameSession` for Fit and Merge, which is also `IUndoable`.
- The README's "Who owns what in a match" explains the split.

**Application** (`packages/application`, 30 tests). Every use case implements `IUseCase<TInput, TOutput>`, whose method is `Future<TOutput> execute(TInput input)`.

| Use case | Input | Output | Notes |
|---|---|---|---|
| `StartGameUseCase(factory, clock)` | `StartGameRequest(seed)` | the factory's session type | Builds the whole match from the factory's parts and starts it. |
| `ApplyMoveUseCase<TCell, TMove, TState>` | `ApplyMoveRequest(session, move)` | `ActionResult` | `accepted`, or refused with a `reason`. |
| `UndoMoveUseCase`, `RedoMoveUseCase` | `IUndoable` | `ActionResult` | A Lines session can't be passed in: it does not compile. |
| `PauseGameUseCase`, `ResumeGameUseCase` | `IPausable` | `ActionResult` | Every session is `IPausable`. Paused time is not counted. |
| `SaveProgressUseCase(repository, gameId, model)` | `GameResult` | `Progress` | Keeps the result as the best of its stage when the game's model ranks it higher. `main` builds one per game from its factory (`gameId`, `createProgressModel()`). |
| `LoadProgressUseCase(repository)` | `GameId` | `Progress` | An empty progress when the game was never saved. |
| `ListLevelsUseCase(catalog, repository)` | `GameId` | `List<LevelEntry>` | One grid tile per level: number, best stars, unlocked (FIT-16). |
| `StartLevelUseCase(catalog, source, clock)` | `LevelId` | the level's session type | `main` gives it the game's catalog and `ILevelFactorySource` (Fit: `FitLevelFactorySource(HexGeometry())`). |

**Ports** (in `lib/ports/`): `IProgressRepository` (`load`, `save` per `GameId`), `ILevelCatalog<TLevel>` (`levelIds()` in order, `level(id)`), `ILogger` (`log`). Their adapters: `JsonFileProgressRepository`, `JsonLevelCatalog` (reads the agreed level records from the bundled file) and `ConsoleLogger`.

**Aspect** (in `lib/aspects/`): `LoggedUseCase<TInput, TOutput>` wraps any use case and logs when it starts, finishes or fails (AOP-01).

Since then, on `feat/playable-lines-cesar-sanchez`: `packages/adapters` (pure Dart) holds `StopwatchClock`, `ConsoleLogger`, the progress stores (`JsonFileProgressRepository`, one JSON file per game; `InMemoryProgressRepository`) and `MatchPresenter`, and the Flutter app in `app/` plays Lines.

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
- **Listening.** `main` gives the observers to `StartGameUseCase` and `OpenGameUseCase`, which subscribe them to each new match on three channels (`IObservable`): what each move did (`subscribeTurns`), the match's events (`subscribeMatch`) and the observers' errors (`subscribeFailures`). The match channel carries the match's end:
  - `MatchWon` or `MatchLost`, which carry a `GameResult`;
  - on the failure channel, `ListenerFailed`, when an observer threw.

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
- `content` is **any JSON object** on the server. For Fit, its shape is the one the team agreed below (Q-4).

**Fit's level format (Q-4), agreed by the team on 2026-11-24.** Both sides follow it from now on. An example level, written exactly as the server stores it and as the app bundles it:

```json
{
  "gameId": "fit",
  "levelId": "fit-01",
  "order": 1,
  "title": "First steps",
  "difficulty": 1,
  "published": true,
  "revision": 1,
  "updatedAt": "2026-11-24T00:00:00Z",
  "content": {
    "figure": [
      [0, 0], [1, 0], [2, 0], [3, 0],
      [0, 1], [1, 1], [2, 1], [3, 1],
              [1, 2], [2, 2]
    ],
    "pieces": [
      [[0, 0], [1, 0], [2, 0], [3, 0]],
      [[0, 0], [1, 0], [2, 0], [1, 1], [2, 1]],
      [[0, 0]]
    ],
    "brackets": {
      "minimumMoves": 3,
      "secondMoveLimit": 5,
      "firstTimeLimitSeconds": 30,
      "secondTimeLimitSeconds": 60
    }
  }
}
```

| Field | Meaning | Checked by the client |
|---|---|---|
| `figure` | Every cell to fill, as explicit axial coordinates `[q, r]` of the hex grid. A level is tied to its grid, so its cells are written in that grid's coordinates. | At least one cell; no cell twice |
| `pieces` | The pieces in the order they are offered (FIT-03). Each piece is its cells as `[q, r]` around its own origin `[0, 0]`. A piece's id is its position in the list, from 0. | At least one piece; every piece has a cell; no cell twice |
| `brackets` | The star limits (FIT-13): `minimumMoves` and `secondMoveLimit` count moves; the two time limits are whole seconds. | `minimumMoves` ≥ the number of pieces (FIT-02); `secondMoveLimit` ≥ `minimumMoves`; `secondTimeLimitSeconds` ≥ `firstTimeLimitSeconds` |

What both sides agreed:

1. **One envelope everywhere.** The app bundles its 15 levels as a list of these envelopes, so one reader serves the bundled file and `GET /games/fit/levels`. The bundled copy is a snapshot of the server's list.
2. **Order and hiding.** The client plays levels by `order` and hides `published: false`; `difficulty` is shown, never used by the rules.
3. **The server stores `content` as is.** It needs no Fit rules of its own; the client refuses a level that breaks the checks above and leaves it out of the list.
4. **Sort later.** Sort's `content` gets its own section of this table once its spec (Q-2) is written; the envelope stays the same.

## 4. Work ahead in the application layer

Every use case ARC-03 names is built: **SyncLeaderboard** is `SyncProgressUseCase` (since 2026-11-26, with `LogInUseCase`, `RegisterPlayerUseCase`, `ReadLeaderboardUseCase` and `SyncProgressAfterSaveUseCase`, the decorator that follows every save with a sync). Each new use case is generic (one class for every variant), implements `IUseCase`, and depends only on ports declared in `packages/application` (ARC-03, ARC-04).

**Ports** (application interfaces; adapters implement them). The names are *working names*. Every port can be declared now, since the backend's contract is known (section 3). The last column says whether its adapter needs the backend.

| Role | Why | Adapter that implements it | Needs the backend |
|---|---|---|---|
| Local progress store: **`IProgressRepository` exists** | APP-09: completed levels, stars and scores per variant, offline | Local storage, plus an in-memory one for tests (TST-05) | No |
| Level catalog: **`ILevelCatalog<TLevel>` exists** | Fit (and later Sort) levels by id, in order | Bundled JSON assets now; `/levels` delta sync later | Only for the remote sync |
| Clock | `StartGameUseCase` already takes the domain's `IClock` | A `Stopwatch`-based adapter | No |
| Logger: **`ILogger` exists** | The logging aspect (AOP-01) writes through it | Console or file | No |
| Token store: **`ITokenStore` exists** | Keep the 7-day token between launches | Local storage | No |
| Auth gateway: **`IAuthGateway` exists** | Login, register | HTTP client for `/auth` | Yes |
| Progress sync gateway: **`IProgressSyncGateway` exists** | Sends the bests and reads the server's | HTTP client for `/progress/sync` | Yes |
| Leaderboard reader: **`ILeaderboardReader` exists** | Leaderboard screens | HTTP client for `/leaderboard` | Yes |

No seed port is needed: the seed is data in `StartGameRequest`, and the screen's adapter draws it with `Random.secure()`; the domain never draws one (rule 4).

The HTTP adapters can be written against the documented API and tested with a fake HTTP client, but checking them for real needs the backend's `feat/infrastructure` running.

**Use cases** (*working names*):

- **Save progress: built** (`SaveProgressUseCase`). A screen hears `MatchWon` or `MatchLost` on the session and passes its `GameResult`.
- **Sync progress and leaderboard: built** (`SyncProgressUseCase`, the integration point). Sends the local bests (an adapter turns them into marks, table above) and keeps the server's better ones. A retry is harmless. `SyncProgressAfterSaveUseCase` runs it after Save progress, never inside it, so a match still saves offline.
- **Read the leaderboard: built** (`ReadLeaderboardUseCase`), overall and per level.
- **Log in and register: built** (`LogInUseCase`, `RegisterPlayerUseCase`; both keep the token through `ITokenStore`).
- **List levels and start a level: built** (`ListLevelsUseCase`, `StartLevelUseCase`).

**Also pending in this layer:**

- **AOP-01.** The logging aspect exists (`LoggedUseCase`); `main` must wrap the use cases with it.
  - **"Logged in" check:** not an aspect for now. `SyncProgressUseCase`, the only use case that needs a player, reads the token store itself and fails with `NOT_SIGNED_IN` without calling the gateway. It passes the token to the gateway, and the HTTP adapter puts it in the request's header.
- **Failures of I/O ports.** The domain answers match requests with `ActionResult`. Since 2026-11-26 the network ports answer `RemoteResult<TValue>`: the value, or a `RemoteFailure` whose kind is offline, unauthenticated, rejected or server error. No null stands for "failed" (AGENTS rule 7). The storage ports still throw on a broken file.
- **Rule 9.** Screens and view models call only use cases. They never build a `GameEngine` or call one.

## 5. Choosing a level

Today a `FitFactory` is built for one `FitLevel`, and `StartGameUseCase` is built for one factory. So picking a level means getting a factory for that level. The options:

1. **Chosen by the team on 2026-11-23: a level catalog port and a "start a level" use case.**
   - The catalog loads a `FitLevel` by its `LevelId`.
   - A `FitFactory` is built for one level, so `main` gives the use case an `ILevelFactorySource` (Fit's is `FitLevelFactorySource`), which makes a new factory for the level after the tap. Chosen on 2026-11-24; built.
   - The use case then runs `StartGameUseCase` with that factory (the team chose to reuse it, not copy its assembly), with a fixed seed: Fit's factory ignores it and gives the match a `NoRandom`.
   - It works for Sort with no change. Lines and Merge keep using `StartGameUseCase`, since they have no levels.
2. **The factory takes the level per call.** Adding a level parameter to `IGameVariantFactory` would force Lines and Merge to accept a level they ignore, and it changes an engine interface. Not recommended.
3. **`main` builds a new factory and use case per level chosen.** This is the simplest option, but a screen would need a construction hook from `main`, and the level list, locks and stars would have nowhere to live.

**The level grid.** A "list levels" use case joins three sources into one entry per level, in the level order, ready for a grid of locked and unlocked tiles (APP-02):

- the catalog: the playable levels' ids, in order (the adapter hides unpublished ones);
- the local progress: the best play of each level (`Progress.scoreFor(level)` gives its stars; 0 means not completed);
- the unlock rule, **FIT-16** in [`docs/specs/fit.md`](docs/specs/fit.md), as the domain's `LevelUnlockRule`: level 1 is always unlocked, and completing (winning) a level unlocks the next one in the level order.

This is built: `ListLevelsUseCase` gives one `LevelEntry` per level (id, number, best stars, unlocked). A title is not in it yet, because the catalog port carries no title; adding one means adding it to `ILevelCatalog` first. The backend has no unlock rule, so the client decides.

## 6. How scores reach the backend's leaderboards

Built since 2026-11-27 (`SyncProgressUseCase`, `HttpProgressSyncGateway`, one mark mapper per game), but not yet run against a live backend; this is how the parts above meet the backend (section 3). The domain decides every score; the backend only keeps the best marks it is sent and ranks them.

**What the client keeps.** `Progress` holds the best `GameResult` of each stage of a game: `LevelId.none` for Lines and Merge (the high score, LIN-12, MRG-12), one entry per level for Fit (stars and time, FIT-14). The ranking that picks the best is the game's `IProgressModel`, and it is the same ranking the backend uses (Lines and Merge: a higher score; Fit: more stars, then less time), so the client's best and the server's best agree.

**The flow when a match ends:**

1. The session announces `MatchWon` or `MatchLost` with the `GameResult`; the match screen's presenter hears it.
2. It calls `SaveProgressUseCase`: local, works offline, and the result becomes the stage's best only if it beats it.
3. Then, when a player is logged in, it calls the sync use case (Tier 3, *working name* SyncLeaderboard). That use case loads the game's `Progress`, turns each stage's best into a mark, and sends them all (at most 100 per call) to `POST /games/:gameId/progress/sync` with the token. The server keeps each mark only if it is strictly better, so sending everything every time is safe; a sync that fails is simply retried later (at the next match end or app start).
4. The response holds the server's bests. Recording each of them back into `Progress` with the same model (`Progress.record`) gives this device the best of every device.

**From a best `GameResult` to a mark:**

| Game | Stage in `Progress` | Mark sent |
|---|---|---|
| lines, merge | `LevelId.none` | no `levelId`; `metrics: {score}` only (the backend rejects extra metrics, so no time) |
| fit | each level's id | `levelId: id.value`; `metrics: {stars: score, elapsedMs: elapsed.inMilliseconds}` |

A Fit best always has 1 to 3 stars: `Progress` never records a play that scored 0, so no mark breaks the backend's `stars: 1..3` rule. Turning a result into a mark is JSON work, so it belongs in the adapters, as one mapper per game that `main` picks (no `switch` on the game anywhere else, AGENTS rule 2).

**Reading the leaderboards** needs no local logic: a use case asks a leaderboard port, whose HTTP adapter calls `GET /games/:gameId/leaderboard` (overall) or `/games/:gameId/levels/:levelId/leaderboard` (per Fit level), and the screen shows the entries as they come.

**Trust.** The server checks only the shape of a mark, so the scores are as honest as the client. That is the backend's design, not something the client can fix.

## 7. Resuming a match after the app closes

No requirement names it, but ARC-04 expects "mappers, including per-variant state serialization" in the adapters, and the design already allows it. Most of the work is outside the domain:

| Layer | Part |
|---|---|
| Frameworks (Flutter) | When the app goes to the background, ask the presenter to pause and save; on the next launch, offer to continue. |
| Adapters | One serializer per variant for its state (board, tray, score, piece source, generator position), plus a store for one saved match per game. |
| Application | A port for that store, a "save match" use case (pause, then store the snapshot) and a "resume match" use case that assembles a session from the stored snapshot instead of a fresh start state. |
| Domain | Already there: the state is a full copy of the game (`copyState()`, and the generator and piece source travel inside it, so what comes next is preserved). Missing: a way to start the counter and the timer from saved values, and to start a session already paused. Small additions, to agree first. |

What would not survive: the undo and redo history (its commands hold live snapshots, not data). A resumed Fit or Merge match starts with an empty history; that is a decision to confirm.

## 8. Open questions to settle with the team

- **Q-4:** settled for Fit on 2026-11-24 (section 3, "Fit's level format"), unpublished levels included: they stay hidden. Sort's `content` waits for Q-2.
- Whether the client needs the backend's `feat/infrastructure` merged before integration starts, and the base URL per environment.
- Offline behavior: when a sync runs (end of a match, app start, both), and what the player sees on a 401 or 409 `CONCURRENT_UPDATE`.
- Sort's spec (Q-2), before any Sort level or mark can be sent.
- Resuming a closed match (section 7): wanted at all, and whether a resumed match keeps no undo history.
