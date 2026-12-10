import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

/// The app's texts in the language of the screen asking (APP-11).
///
/// Every screen reads its texts here, so none holds a text of its own. A
/// widget built outside the app's translations, as in a test or on the
/// cold-start splash, reads them in English, the template language.
abstract final class Texts {
  /// The texts in the language of [context].
  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ?? _english;

  static final AppLocalizations _english = lookupAppLocalizations(
    const Locale('en'),
  );
}
