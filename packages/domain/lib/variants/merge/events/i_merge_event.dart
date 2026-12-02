import '../../../engine/events/i_domain_event.dart';
import 'i_merge_event_visitor.dart';

/// Something a Merge move did: the family of events Merge's rules report.
///
/// Visitor pattern: the element. Each event calls the visit method for its
/// own kind, so an observer reacts per kind without asking an event its
/// class (AGENTS.md rule 7). The family is closed: a new Merge event adds a
/// method to [IMergeEventVisitor], and the compiler lists every visitor to
/// update. It fills the engine's `TEvent` for Merge.
abstract interface class IMergeEvent implements IDomainEvent {
  /// Calls [visitor]'s method for this kind of event.
  void accept(IMergeEventVisitor visitor);
}
