import '../shared/optional.dart';
import 'game_result.dart';
import 'i_match_end_listener.dart';

/// Whether the match accepted a request and, when it did not, why; and, when
/// the request ended the match, the result it ended with.
///
/// Both cases carry a [reason], so it is never null: `'accepted'` for an
/// accepted request, the refusal's reason otherwise. Callers branch on
/// [accepted], never on the text.
///
/// A request that ended the match ([ActionResult.ended]) is accepted and
/// reports its `GameResult` to whoever asks ([reportEndingTo]); every other
/// result reports nothing, through an empty `Optional`, so no caller tests
/// which kind of result it holds.
final class ActionResult {
  /// A request the match accepted.
  const ActionResult.accepted()
    : accepted = true,
      reason = 'accepted',
      _ending = const Optional.none();

  /// A request the match refused, for [reason].
  const ActionResult.rejected(this.reason)
    : accepted = false,
      _ending = const Optional.none();

  /// A request the match accepted that ended it with [result].
  ActionResult.ended(GameResult result)
    : accepted = true,
      reason = 'accepted',
      _ending = Optional.of(result);

  /// Whether the request was accepted.
  final bool accepted;

  /// Why the request was refused, or `'accepted'` when it was accepted.
  final String reason;

  final Optional<GameResult> _ending;

  /// Tells [listener] the result the match ended with, when this request
  /// ended it; tells it nothing otherwise.
  void reportEndingTo(IMatchEndListener listener) =>
      _ending.fold(some: listener.onMatchEnded, none: () {});

  /// A short line for the log: `accepted`, `accepted, match ended` or
  /// `refused: ` and the reason.
  @override
  String toString() => accepted
      ? _ending.fold(
          some: (_) => 'accepted, match ended',
          none: () => 'accepted',
        )
      : 'refused: $reason';
}
