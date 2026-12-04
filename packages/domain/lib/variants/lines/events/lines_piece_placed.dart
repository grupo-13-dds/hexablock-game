import '../../../geometry/i_coord.dart';
import '../piece_color.dart';
import 'i_lines_event.dart';
import 'i_lines_event_visitor.dart';

/// A tray piece was placed on the board.
///
/// Observer pattern: an event the session publishes to its observers.
/// Visitor pattern: a concrete element of the Lines family. It carries the
/// piece's [fill] because the board may no longer hold it: the same move can
/// clear the cells it filled.
final class LinesPiecePlaced implements ILinesEvent {
  /// Creates the event for the piece from tray [slot], which filled [cells]
  /// with [fill].
  const LinesPiecePlaced(this.slot, this.cells, this.fill);

  /// The tray slot the piece came from.
  final int slot;

  /// The cells the piece filled.
  final List<ICoord> cells;

  /// The piece's color.
  final PieceColor fill;

  @override
  String get name => 'LinesPiecePlaced';

  @override
  void accept(ILinesEventVisitor visitor) => visitor.visitPiecePlaced(this);
}
