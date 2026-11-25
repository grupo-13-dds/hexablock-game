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
/// result reports nothing, through a Null Object, so no caller tests which
/// kind of result it holds.
final class ActionResult {
  /// A request the match accepted.
  const ActionResult.accepted()
    : accepted = true,
      reason = 'accepted',
      _ending = const _NoEnding();

  /// A request the match refused, for [reason].
  const ActionResult.rejected(this.reason)
    : accepted = false,
      _ending = const _NoEnding();

  /// A request the match accepted that ended it with [result].
  ActionResult.ended(GameResult result)
    : accepted = true,
      reason = 'accepted',
      _ending = _EndedWith(result);

  /// Whether the request was accepted.
  final bool accepted;

  /// Why the request was refused, or `'accepted'` when it was accepted.
  final String reason;

  final _Ending _ending;

  /// Tells [listener] the result the match ended with, when this request
  /// ended it; tells it nothing otherwise.
  void reportEndingTo(IMatchEndListener listener) => _ending.reportTo(listener);
}

/// What a request did to the end of the match.
abstract interface class _Ending {
  /// Tells [listener] about the ending, if there is one.
  void reportTo(IMatchEndListener listener);
}

/// The request did not end the match.
///
/// Null Object pattern: every result that did not end the match holds one,
/// so reporting the ending needs no check for its absence.
final class _NoEnding implements _Ending {
  const _NoEnding();

  @override
  void reportTo(IMatchEndListener listener) {}
}

/// The request ended the match with [_result].
final class _EndedWith implements _Ending {
  const _EndedWith(this._result);

  final GameResult _result;

  @override
  void reportTo(IMatchEndListener listener) => listener.onMatchEnded(_result);
}
