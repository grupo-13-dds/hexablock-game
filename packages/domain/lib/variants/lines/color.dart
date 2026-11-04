import '../../contracts/i_clonable.dart';

/// The fill of a Hexa Lines cell: the color of the piece that was placed.
///
/// It is the `TCell` the generic engine is instantiated with for Lines. It
/// implements [IClonable] because the board's bound requires it; an enum value
/// is immutable, so `clone()` returns the same value, which is safe to share.
enum Color implements IClonable<Color> {
  red,
  orange,
  yellow,
  green,
  blue,
  purple;

  @override
  Color clone() => this;
}
