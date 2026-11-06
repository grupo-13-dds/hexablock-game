/// The verdict of the rules on a move: accepted, or rejected with a reason.
final class Validation {
  /// A move the rules accept.
  const Validation.accepted() : reason = null;

  /// A move the rules refuse, for [reason].
  const Validation.rejected(String this.reason);

  /// Why the move was refused; null when it was accepted.
  final String? reason;

  /// Whether the move was accepted.
  bool get isAccepted => reason == null;
}
