import '../contracts/i_clonable.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape_component.dart';
import 'hex_board.dart';

/// Assembles a [HexBoard] step by step.
///
/// Builder pattern: the builder. Each variant picks how its board is made
/// (from a shape, from a text layout, later from a file) without the engine
/// knowing.
abstract interface class IBoardBuilder<TCell extends IClonable<TCell>> {
  /// Sets the outline of the board.
  IBoardBuilder<TCell> withShape(IHexShapeComponent outline);

  /// Puts [cell] at [coord] on the board.
  IBoardBuilder<TCell> place(HexCoord coord, TCell cell);

  /// Builds the board.
  ///
  /// Throws [StateError] when no outline was set and [ArgumentError] when a
  /// placed cell lies outside it.
  HexBoard<TCell> build();
}
