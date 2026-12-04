import 'i_domain_event.dart';

/// Someone who wants to hear one kind of a match's events: a move's own
/// events, the match's events, or the failures of other observers.
///
/// Observer pattern: the observer. It subscribes to one channel of an
/// `IObservable` and hears that channel's events, typed: an observer of
/// Lines' moves hears `ILinesEvent`s, so it reacts per kind through their
/// Visitor and never asks an event its class (AGENTS.md rule 7).
abstract interface class IObserver<TEvent extends IDomainEvent> {
  /// Called once for each event, in the order the events happened, after
  /// the change it reports is committed.
  void onEvent(TEvent event);
}
