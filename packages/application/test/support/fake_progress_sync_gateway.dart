import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_progress_sync_gateway.dart';
import 'package:application/ports/remote_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/game_id.dart';

/// A sync service that answers every call with the result it was given, and
/// keeps what each call sent.
final class FakeProgressSyncGateway implements IProgressSyncGateway {
  /// Creates the service, answering [answer].
  FakeProgressSyncGateway(this.answer);

  /// What every call answers.
  RemoteResult<List<GameResult>> answer;

  /// What runs while a call is out, before it answers: a test uses it to
  /// change the world the way a second action would meanwhile.
  Future<void> Function() onSync = () async {};

  /// The bests each call sent, in order.
  final List<List<GameResult>> sent = [];

  /// The tokens each call sent, in order.
  final List<AccessToken> tokens = [];

  @override
  Future<RemoteResult<List<GameResult>>> sync(
    GameId gameId,
    List<GameResult> bests,
    AccessToken token,
  ) async {
    sent.add(bests);
    tokens.add(token);
    await onSync();
    return answer;
  }
}
