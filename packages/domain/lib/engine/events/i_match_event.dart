import 'i_domain_event.dart';
import 'i_match_event_visitor.dart';

/// Something that happened to a match, the same in every game: it started,
/// paused or resumed, a request was refused, a move was undone or redone,
/// or the match was won or lost.
///
/// Visitor pattern: the element. Each event calls the visit method for its
/// own kind, so an observer reacts per kind without asking an event its
/// class (AGENTS.md rule 7). The family is closed: a new match event adds a
/// method to [IMatchEventVisitor], and the compiler lists every visitor to
/// update. The session announces these on its match channel
/// (`IObservable.subscribeMatch`).
abstract interface class IMatchEvent implements IDomainEvent {
  /// Calls [visitor]'s method for this kind of event.
  void accept(IMatchEventVisitor visitor);
}
