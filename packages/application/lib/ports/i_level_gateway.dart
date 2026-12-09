import 'level_file.dart';
import 'remote_result.dart';

/// The remote service that publishes one level-based game's levels.
///
/// Port: the application layer declares it, and an adapter implements it
/// (the backend's public `GET /games/:gameId/levels` over HTTP). `main`
/// builds one per game, with the game's id and the way its levels are read,
/// so the use case never names a game (AGENTS.md, hard rule 2).
abstract interface class ILevelGateway {
  /// The levels the service publishes now, checked: an answer in which any
  /// published level would not load is a failure, never a [LevelFile]
  /// (FIT-18). No player needs to be signed in.
  Future<RemoteResult<LevelFile>> latest();
}
