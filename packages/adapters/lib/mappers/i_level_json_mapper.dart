import 'package:domain/engine/level_id.dart';

/// Turns the `content` of one level record into the game's own level.
///
/// The per-game part of reading levels: every level record shares the same
/// envelope (`levelId`, `order`, `published`, agreed with the backend, Q-4),
/// which `JsonLevelCatalog` reads, and only the `content` differs per game.
/// Strategy pattern: the strategy; `FitLevelJsonMapper` is Fit's.
///
/// [TLevel] is the game's level type: `FitLevel` today, Sort's level type
/// later (APP-05 asks for Sort's levels from configuration files too). It
/// ties a mapper to the catalog that uses it: a `JsonLevelCatalog<FitLevel>`
/// accepts only an `ILevelJsonMapper<FitLevel>`, checked when compiling. It
/// is bounded by `Object` because a level is never null, as in
/// `StartLevelUseCase`.
abstract interface class ILevelJsonMapper<TLevel extends Object> {
  /// The level [id] whose decoded `content` is [content].
  ///
  /// Throws [FormatException] when [content] is not a valid level of this
  /// game: a field is missing or of the wrong kind, or the level breaks one
  /// of the game's level rules.
  TLevel fromJson(LevelId id, Map<String, Object?> content);
}
