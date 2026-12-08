/// One stat box of the home screen's featured card, such as "Best 3 980".
///
/// A presentation value, ready to draw: its [label], its [value] already
/// written out, and whether it is a [record], drawn in the record's color.
final class FeaturedStatView {
  /// Creates the stat [label] showing [value], a [record] or not.
  const FeaturedStatView({
    required this.label,
    required this.value,
    this.record = false,
  });

  /// What the box counts, such as "Best".
  final String label;

  /// The count, written out, such as "3980" or "6 of 15".
  final String value;

  /// Whether it is a best result, drawn in the record's color.
  final bool record;
}
