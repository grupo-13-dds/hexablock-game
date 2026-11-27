import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/game_id.dart';

import 'access_token.dart';
import 'remote_result.dart';

/// The remote service that keeps each player's best plays of each game,
/// across devices.
///
/// Port: the application layer declares it, and an adapter implements it
/// (the backend's `/games/:gameId/progress/sync` route over HTTP). The use
/// case speaks `GameResult`, the shape the game keeps in its own progress;
/// how a result is written for the service (the backend's marks and metric
/// names) is the adapter's business, one mapping per game, chosen in
/// `main`.
abstract interface class IProgressSyncGateway {
  /// Sends [bests], the best play of each stage of [gameId], for the player
  /// [token] signs in, and gives back the service's best of each stage
  /// after it kept them.
  ///
  /// The service keeps a play only when it beats the one it has, so sending
  /// every best each time is safe: a retry changes nothing.
  Future<RemoteResult<List<GameResult>>> sync(
    GameId gameId,
    List<GameResult> bests,
    AccessToken token,
  );
}
