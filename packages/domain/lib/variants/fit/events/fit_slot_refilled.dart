import 'i_fit_event.dart';
import 'i_fit_event_visitor.dart';

/// A played tray slot was given the level's next piece (FIT-04).
///
/// Observer pattern: an event the session publishes to its observers.
/// Visitor pattern: a concrete element of the Fit family.
final class FitSlotRefilled implements IFitEvent {
  /// Creates the event for the tray [slot] that was refilled.
  const FitSlotRefilled(this.slot);

  /// The tray slot that holds a new piece.
  final int slot;

  @override
  String get name => 'FitSlotRefilled';

  @override
  void accept(IFitEventVisitor visitor) => visitor.visitSlotRefilled(this);
}
