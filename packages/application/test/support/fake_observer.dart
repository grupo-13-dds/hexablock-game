import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_observer.dart';

/// An observer of any channel that keeps the name of every event it hears,
/// in order, and then runs [onEachEvent], which a test may set to throw.
final class FakeObserver<TEvent extends IDomainEvent>
    implements IObserver<TEvent> {
  final List<String> names = [];
  void Function(TEvent event) onEachEvent = _ignore;

  @override
  void onEvent(TEvent event) {
    names.add(event.name);
    onEachEvent(event);
  }

  static void _ignore(IDomainEvent event) {}
}
