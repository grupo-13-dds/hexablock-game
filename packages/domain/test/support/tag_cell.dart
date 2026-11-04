import 'package:domain/contracts/i_clonable.dart';

/// An immutable fake cell identified by a label, for tests that need a
/// `TCell` but belong to no variant. Like `Color`, it returns itself from
/// `clone()` because sharing an immutable value is safe.
final class TagCell implements IClonable<TagCell> {
  const TagCell(this.label);

  final String label;

  @override
  TagCell clone() => this;

  @override
  bool operator ==(Object other) => other is TagCell && other.label == label;

  @override
  int get hashCode => label.hashCode;

  @override
  String toString() => 'TagCell($label)';
}
