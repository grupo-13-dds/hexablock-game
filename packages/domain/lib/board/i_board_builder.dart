import '../contracts/i_clonable.dart';
import '../contracts/i_random_source.dart';
import '../geometry/hex_coord.dart';
import 'hex_board.dart';

/// Assembles a [HexBoard] step by step.
///
/// Builder pattern: the builder. It is the one interface every board of every
/// variant is built through, so the engine and the factories never know how a
/// board was made.
abstract interface class IBoardBuilder<TCell extends IClonable<TCell>> {
  /// Puts [cell] at [coord] on the board.
  IBoardBuilder<TCell> place(HexCoord coord, TCell cell);

  /// Places [count] cells, each taken from [nextCell], on empty coordinates of
  /// the outline chosen with [random].
  ///
  /// Throws [ArgumentError] when [count] is negative or exceeds the number of
  /// empty coordinates.
  IBoardBuilder<TCell> scatter(
    int count,
    TCell Function() nextCell,
    IRandomSource random,
  );

  /// Builds the board.
  ///
  /// Throws [StateError] when the builder has no outline yet and
  /// [ArgumentError] when a placed cell lies outside it.
  HexBoard<TCell> build();
}
