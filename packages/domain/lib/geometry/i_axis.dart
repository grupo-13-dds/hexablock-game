import 'i_coord.dart';

/// A family of parallel lines on a grid, given by one unit step.
///
/// An axis has no "which way": a step and its opposite are the same axis.
/// The line iterators walk a board along axes.
abstract interface class IAxis {
  /// The unit step along this axis.
  ICoord get step;
}
