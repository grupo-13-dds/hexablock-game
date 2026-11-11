/// The verdict of the rules on a move: accepted, or rejected with a reason.
///
/// Both cases carry a [reason], so it is never null: `'accepted'` for an
/// accepted move, the refusal's reason otherwise. Callers branch on
/// [isAccepted], never on the text.
final class Validation {
  /// A move the rules accept.
  const Validation.accepted() : isAccepted = true, reason = 'accepted';

  /// A move the rules refuse, for [reason].
  const Validation.rejected(this.reason) : isAccepted = false;

  /// Whether the move was accepted.
  final bool isAccepted;

  /// Why the move was refused, or `'accepted'` when it was accepted.
  final String reason;
}
