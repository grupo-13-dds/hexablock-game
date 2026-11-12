import '../contracts/i_clonable.dart';
import '../geometry/i_coord.dart';
import 'board.dart';

/// Assembles a [Board] step by step.
///
/// Builder pattern: the builder. It is the one interface every board of every
/// variant is built through, so the engine and the factories never know how a
/// board was made.
abstract interface class IBoardBuilder<TCell extends IClonable<TCell>> {
  /// Puts [cell] at [coord] on the board.
  IBoardBuilder<TCell> place(ICoord coord, TCell cell);

  /// Builds the board.
  ///
  /// Throws [StateError] when the builder has no outline yet and
  /// [ArgumentError] when a placed cell lies outside it.
  Board<TCell> build();
}
