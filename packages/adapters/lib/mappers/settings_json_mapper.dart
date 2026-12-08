import 'dart:convert';

import 'package:application/use_cases/app_settings.dart';
import 'package:domain/shared/game_id.dart';

/// Turns the app's settings into JSON and back, for the settings file.
///
/// A field that is missing or of another type reads as its default, so a
/// settings file from an older or a broken write never stops the app.
final class SettingsJsonMapper {
  /// Creates the mapper.
  const SettingsJsonMapper();

  /// The JSON text of [settings].
  String toJson(AppSettings settings) => jsonEncode({
    'muted': settings.muted,
    'featured': settings.featured.value,
    'effects': settings.effects,
    'gestureHelp': settings.gestureHelp,
  });

  /// The settings [json] holds; the defaults for what it does not.
  AppSettings fromJson(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, Object?>) return const AppSettings();
    return AppSettings(
      muted: decoded['muted'] == true,
      featured: switch (decoded['featured']) {
        final String game => GameId(game),
        _ => const AppSettings().featured,
      },
      effects: decoded['effects'] != false,
      gestureHelp: decoded['gestureHelp'] != false,
    );
  }
}
