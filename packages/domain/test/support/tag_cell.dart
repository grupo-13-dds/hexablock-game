import 'package:domain/contracts/i_clonable.dart';

/// An immutable fake cell identified by a label, for tests that need a
/// `TCell` but belong to no variant.
final class FakeTagCell implements IClonable<FakeTagCell> {
  const FakeTagCell(this.label);

  final String label;

  @override
  FakeTagCell clone() => FakeTagCell(label);

  @override
  bool operator ==(Object other) =>
      other is FakeTagCell && other.label == label;

  @override
  int get hashCode => label.hashCode;

  @override
  String toString() => 'FakeTagCell($label)';
}
