import '../../../engine/events/i_domain_event.dart';
import 'i_lines_event_visitor.dart';

/// Something a Lines move did: the family of events Lines' rules report.
///
/// Visitor pattern: the element. Each event calls the visit method for its
/// own kind, so an observer reacts per kind without asking an event its
/// class (AGENTS.md rule 7). The family is closed: a new Lines event adds a
/// method to [ILinesEventVisitor], and the compiler lists every visitor to
/// update. It fills the engine's `TEvent` for Lines, the extension point
/// through which each game names its own events.
abstract interface class ILinesEvent implements IDomainEvent {
  /// Calls [visitor]'s method for this kind of event.
  void accept(ILinesEventVisitor visitor);
}
