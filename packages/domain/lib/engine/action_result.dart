/// Whether the match accepted a request and, when it did not, why.
///
/// Both cases carry a [reason], so it is never null: `'accepted'` for an
/// accepted request, the refusal's reason otherwise. Callers branch on
/// [accepted], never on the text.
final class ActionResult {
  /// A request the match accepted.
  const ActionResult.accepted() : accepted = true, reason = 'accepted';

  /// A request the match refused, for [reason].
  const ActionResult.rejected(this.reason) : accepted = false;

  /// Whether the request was accepted.
  final bool accepted;

  /// Why the request was refused, or `'accepted'` when it was accepted.
  final String reason;
}
