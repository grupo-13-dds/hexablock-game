import 'i_lines_event.dart';
import 'i_lines_event_visitor.dart';

/// The last tray piece was placed and a new tray was dealt.
///
/// Observer pattern: an event the session publishes to its observers.
/// Visitor pattern: a concrete element of the Lines family.
final class TrayRefilled implements ILinesEvent {
  /// Creates the event.
  const TrayRefilled();

  @override
  String get name => 'TrayRefilled';

  @override
  void accept(ILinesEventVisitor visitor) => visitor.visitTrayRefilled(this);
}
