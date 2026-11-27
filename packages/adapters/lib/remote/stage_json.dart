import 'package:domain/engine/level_id.dart';

/// The stage the backend writes as [levelId]: `null` is the whole game
/// (`LevelId.none`, Lines and Merge), a text is that level.
///
/// Throws [FormatException] when [levelId] is neither.
LevelId stageFrom(Object? levelId) => switch (levelId) {
  null => LevelId.none,
  final String value when value.trim().isNotEmpty => LevelId(value),
  _ => throw FormatException('Not a level id', levelId),
};
