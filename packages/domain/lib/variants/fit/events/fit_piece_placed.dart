import '../../../geometry/i_coord.dart';
import 'i_fit_event.dart';
import 'i_fit_event_visitor.dart';

/// A tray piece was placed inside the figure.
///
/// Observer pattern: an event the session publishes to its observers.
/// Visitor pattern: a concrete element of the Fit family.
final class FitPiecePlaced implements IFitEvent {
  /// Creates the event for the piece from tray [slot], which now fills
  /// [cells].
  const FitPiecePlaced(this.slot, this.cells);

  /// The tray slot the piece came from.
  final int slot;

  /// The cells the piece now fills.
  final List<ICoord> cells;

  @override
  String get name => 'FitPiecePlaced';

  @override
  void accept(IFitEventVisitor visitor) => visitor.visitPiecePlaced(this);
}
