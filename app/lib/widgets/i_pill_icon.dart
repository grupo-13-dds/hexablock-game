import 'package:flutter/material.dart';

/// Where a `PillButton`'s icon stands: before its label, after it, or
/// nowhere.
///
/// Strategy pattern: the button hands its label to the icon, which lays
/// itself beside it. Null Object pattern: [none] lays the label alone, so
/// the button never asks whether it has an icon.
abstract interface class IPillIcon {
  /// No icon: the label alone.
  static const IPillIcon none = _NoIcon();

  /// [icon] before the label, such as Resume's play sign.
  const factory IPillIcon.before(IconData icon) = _IconBefore;

  /// [icon] after the label, such as Next level's chevron.
  const factory IPillIcon.after(IconData icon) = _IconAfter;

  /// The button's row: [label] with the icon, if any, in [color].
  List<Widget> around(Widget label, Color color);
}

/// No icon beside the label.
final class _NoIcon implements IPillIcon {
  const _NoIcon();

  @override
  List<Widget> around(Widget label, Color color) => [label];
}

/// The icon before the label.
final class _IconBefore implements IPillIcon {
  const _IconBefore(this._icon);

  final IconData _icon;

  @override
  List<Widget> around(Widget label, Color color) => [
    Icon(_icon, size: 22, color: color),
    const SizedBox(width: 8),
    label,
  ];
}

/// The icon after the label.
final class _IconAfter implements IPillIcon {
  const _IconAfter(this._icon);

  final IconData _icon;

  @override
  List<Widget> around(Widget label, Color color) => [
    label,
    const SizedBox(width: 8),
    Icon(_icon, size: 22, color: color),
  ];
}
