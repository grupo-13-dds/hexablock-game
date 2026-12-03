import '../../contracts/i_clonable.dart';

/// The fill of a Hexa Lines cell: the color of the piece that was placed.
///
/// It is the `TCell` the generic engine is instantiated with for Lines. It
/// implements [IClonable] because the board's bound requires it. It is the one
/// documented exception to "clone returns a new object": Dart allows exactly
/// one instance per enum value, so `clone()` can only return that value.
enum PieceColor implements IClonable<PieceColor> {
  red,
  orange,
  yellow,
  green,
  blue,
  purple;

  @override
  PieceColor clone() => this;
}
