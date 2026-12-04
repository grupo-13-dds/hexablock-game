import 'package:application/use_cases/session_observers.dart';
import 'package:domain/capabilities/i_observable.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/engine/events/listener_failed.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:test/test.dart';

import '../support/fake_observer.dart';

void main() {
  group('SessionObservers', () {
    test('should_subscribe_each_list_to_its_channel_when_connected', () {
      // Rule: PAT-10.
      // Arrange
      final turns = FakeObserver<ILinesEvent>();
      final match = FakeObserver<IMatchEvent>();
      final failures = FakeObserver<ListenerFailed>();
      final observers = SessionObservers<ILinesEvent>(
        turns: [turns],
        match: [match],
        failures: [failures],
      );
      final session = _FakeObservable();

      // Act
      observers.connect(session);

      // Assert
      expect(session.turns, [turns]);
      expect(session.match, [match]);
      expect(session.failures, [failures]);
    });
  });
}

/// Records which observer each channel was asked to keep.
final class _FakeObservable implements IObservable<ILinesEvent> {
  final List<IObserver<ILinesEvent>> turns = [];
  final List<IObserver<IMatchEvent>> match = [];
  final List<IObserver<ListenerFailed>> failures = [];

  @override
  void subscribeTurns(IObserver<ILinesEvent> observer) => turns.add(observer);

  @override
  void unsubscribeTurns(IObserver<ILinesEvent> observer) =>
      turns.remove(observer);

  @override
  void subscribeMatch(IObserver<IMatchEvent> observer) => match.add(observer);

  @override
  void unsubscribeMatch(IObserver<IMatchEvent> observer) =>
      match.remove(observer);

  @override
  void subscribeFailures(IObserver<ListenerFailed> observer) =>
      failures.add(observer);

  @override
  void unsubscribeFailures(IObserver<ListenerFailed> observer) =>
      failures.remove(observer);
}
