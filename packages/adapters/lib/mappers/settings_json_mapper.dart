import 'dart:convert';

import 'package:application/use_cases/app_language.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:domain/shared/game_id.dart';

/// Turns the app's settings into JSON and back, for the settings file.
///
/// A field that is missing or of another type reads as its default, so a
/// settings file from an older or a broken write never stops the app. A
/// file from before 2026-12-08 kept one `muted` switch for the music and
/// the sounds together; it mutes both until the player changes one.
final class SettingsJsonMapper {
  /// Creates the mapper.
  const SettingsJsonMapper();

  /// The JSON text of [settings].
  String toJson(AppSettings settings) => jsonEncode({
    'musicMuted': settings.musicMuted,
    'soundsMuted': settings.soundsMuted,
    'featured': settings.featured.value,
    'effects': settings.effects,
    'gestureHelp': settings.gestureHelp,
    'language': settings.language.name,
  });

  /// The settings [json] holds; the defaults for what it does not.
  AppSettings fromJson(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, Object?>) return const AppSettings();
    final mutedBefore = decoded['muted'] == true;
    return AppSettings(
      musicMuted: switch (decoded['musicMuted']) {
        final bool muted => muted,
        _ => mutedBefore,
      },
      soundsMuted: switch (decoded['soundsMuted']) {
        final bool muted => muted,
        _ => mutedBefore,
      },
      featured: switch (decoded['featured']) {
        final String game => GameId(game),
        _ => const AppSettings().featured,
      },
      effects: decoded['effects'] != false,
      gestureHelp: decoded['gestureHelp'] != false,
      language: switch (decoded['language']) {
        'english' => AppLanguage.english,
        'spanish' => AppLanguage.spanish,
        _ => AppLanguage.phone,
      },
    );
  }
}
