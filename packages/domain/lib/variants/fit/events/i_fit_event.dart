import '../../../engine/events/i_domain_event.dart';
import 'i_fit_event_visitor.dart';

/// Something a Fit move did: the family of events Fit's rules report.
///
/// Visitor pattern: the element. Each event calls the visit method for its
/// own kind, so an observer reacts per kind without asking an event its
/// class (AGENTS.md rule 7). The family is closed: a new Fit event adds a
/// method to [IFitEventVisitor], and the compiler lists every visitor to
/// update. It fills the engine's `TEvent` for Fit.
abstract interface class IFitEvent implements IDomainEvent {
  /// Calls [visitor]'s method for this kind of event.
  void accept(IFitEventVisitor visitor);
}
