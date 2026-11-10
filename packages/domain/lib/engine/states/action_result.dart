/// Whether the match accepted an action and, when it did not, why.
final class ActionResult {
  /// An action the match accepted.
  const ActionResult.accepted() : accepted = true, reason = null;

  /// An action the match refused, for [reason].
  const ActionResult.rejected(String this.reason) : accepted = false;

  /// Whether the action was accepted.
  final bool accepted;

  /// Why the action was refused; null when it was accepted.
  final String? reason;
}
