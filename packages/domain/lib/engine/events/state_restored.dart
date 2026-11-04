import 'i_domain_event.dart';

/// The game state was put back by an undo or a redo.
final class StateRestored implements IDomainEvent {
  /// Creates the event; [wasUndo] tells an undo from a redo.
  const StateRestored({required this.wasUndo});

  /// True after an undo, false after a redo.
  final bool wasUndo;

  @override
  String get name => 'StateRestored';
}
