/// Whether the match accepted an action and, when it did not, why.
///
/// Both cases carry a [reason], so it is never null: `'accepted'` for an
/// accepted action, the refusal's reason otherwise. Callers branch on
/// [accepted], never on the text.
final class ActionResult {
  /// An action the match accepted.
  const ActionResult.accepted() : accepted = true, reason = 'accepted';

  /// An action the match refused, for [reason].
  const ActionResult.rejected(this.reason) : accepted = false;

  /// Whether the action was accepted.
  final bool accepted;

  /// Why the action was refused, or `'accepted'` when it was accepted.
  final String reason;
}
