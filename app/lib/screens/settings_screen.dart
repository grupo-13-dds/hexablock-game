import 'package:adapters/presenters/settings/i_settings_view.dart';
import 'package:adapters/presenters/settings/language_view.dart';
import 'package:adapters/presenters/settings/settings_presenter.dart';
import 'package:adapters/presenters/settings/settings_view_model.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import '../widgets/neon_panel.dart';
import '../widgets/neon_switch.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/pill_button.dart';

/// The settings screen behind the home screen's Settings entry, drawn as
/// the approved design's `Ajustes` board on a [PageScaffold].
///
/// The [ISettingsView] of [SettingsPresenter]. Its first panel holds the
/// switches: the sound (APP-10), the visual effects (the blurred glow and
/// the moving floor) and the gesture help (the pointing hand a match shows
/// after a while without input). The second picks the language: the
/// phone's, English or Spanish (APP-11). The third holds the
/// credits, which say where every asset from outside the code comes from,
/// and "Licenses", which opens the license of every package the app is
/// built with. A change is kept and applied at once. The panels rise in
/// one after another as the screen opens. An asset taken from elsewhere
/// gets its credit line here before it ships.
final class SettingsScreen extends StatefulWidget {
  /// Creates the screen in [look]; [presenterFor] gives the presenter that
  /// shows on the view it is given, which `main` builds.
  const SettingsScreen({
    super.key,
    this.look = GameTheme.neonArcade,
    required this.presenterFor,
  });

  /// The colors the screen draws with, given by `main`.
  final GameTheme look;

  /// The presenter of the screen, showing on the view it is given.
  final SettingsPresenter Function(ISettingsView view) presenterFor;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

final class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin
    implements ISettingsView {
  late final SettingsPresenter _presenter = widget.presenterFor(this);
  SettingsViewModel _shown = const SettingsViewModel(
    musicMuted: false,
    soundsMuted: false,
    effects: true,
    gestureHelp: true,
    language: LanguageView.phone,
  );

  /// Whether the kept settings were read: until then the switches are off
  /// limits, so they never show or send a guess.
  bool _read = false;

  /// The panels' entrance: each rises 14 pixels and fades in, 400 ms long,
  /// the next starting a little later, as the design's `in` animation.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _entranceLength),
  );

  /// How long the entrance takes, in milliseconds: the last panel's
  /// delay and its 400 ms rise.
  static const int _entranceLength = 560;

  /// When each panel starts rising, in milliseconds from the opening.
  static const List<int> _panelDelays = [40, 100, 160];

  /// The design's curve for the panels' entrance.
  static const Curve _rise = Cubic(0.2, 0.8, 0.2, 1);

  /// Each panel's share of the entrance, from 0 (hidden, 14 pixels low)
  /// to 1 (in place).
  late final List<Animation<double>> _panels = [
    for (final delay in _panelDelays)
      CurvedAnimation(
        parent: _entrance,
        curve: Interval(
          delay / _entranceLength,
          (delay + 400) / _entranceLength,
          curve: _rise,
        ),
      ),
  ];

  @override
  void initState() {
    super.initState();
    _presenter.refresh().ignore();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else if (_entrance.isDismissed) {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  void show(SettingsViewModel viewModel) {
    if (!mounted) return;
    setState(() {
      _shown = viewModel;
      _read = true;
    });
  }

  /// Where each asset from outside the code comes from, one line each, in
  /// the shown language.
  List<String> _credits(AppLocalizations texts) => [
    texts.creditLook,
    texts.creditSounds,
    texts.creditFonts,
    texts.creditTranslation,
    texts.creditLibraries,
  ];

  GameTheme get _look => widget.look;

  @override
  Widget build(BuildContext context) => PageScaffold(
    look: _look,
    title: Texts.of(context).settings,
    body: CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _entering(0, _switches()),
              const SizedBox(height: 16),
              _entering(1, _language()),
              const SizedBox(height: 16),
              _entering(2, _creditsPanel(context)),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  'HexaBlock Suite',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: _look.mutedText.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// The panel at [index] rising into place with the entrance.
  Widget _entering(int index, Widget panel) => AnimatedBuilder(
    animation: _panels[index],
    builder: (context, child) => Opacity(
      opacity: _panels[index].value.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, 14 * (1 - _panels[index].value)),
        child: child,
      ),
    ),
    child: panel,
  );

  /// The music, the sound effects, the visual effects and the gesture
  /// help, one row each.
  Widget _switches() => NeonPanel(
    look: _look,
    rim: _look.boardRim,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        _switchRow(
          key: const Key('music'),
          title: Texts.of(context).music,
          value: !_shown.musicMuted,
          onChanged: (on) => _presenter.setMusicMuted(muted: !on).ignore(),
        ),
        _rule(),
        _switchRow(
          key: const Key('sounds'),
          title: Texts.of(context).soundEffects,
          value: !_shown.soundsMuted,
          onChanged: (on) => _presenter.setSoundsMuted(muted: !on).ignore(),
        ),
        _rule(),
        _switchRow(
          key: const Key('effects'),
          title: Texts.of(context).visualEffects,
          subtitle: Texts.of(context).visualEffectsDetail,
          value: _shown.effects,
          onChanged: (on) => _presenter.setEffects(effects: on).ignore(),
        ),
        _rule(),
        _switchRow(
          key: const Key('gesture-help'),
          title: Texts.of(context).gestureHelp,
          subtitle: Texts.of(context).gestureHelpDetail,
          value: _shown.gestureHelp,
          onChanged: (on) =>
              _presenter.setGestureHelp(gestureHelp: on).ignore(),
        ),
      ],
    ),
  );

  /// The line between two rows of a panel.
  Widget _rule() => Divider(
    height: 1,
    thickness: 1,
    color: _look.cellEdge.withValues(alpha: 0.6),
  );

  /// A row titled [title], with [subtitle] under it when there is one, and
  /// its switch at the far right; tapping anywhere on the row turns it
  /// over.
  Widget _switchRow({
    required Key key,
    required String title,
    String subtitle = '',
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => MergeSemantics(
    child: GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: _read ? () => onChanged(!value) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _look.text,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle,
                        style: TextStyle(fontSize: 13, color: _look.mutedText),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            NeonSwitch(
              value: value,
              look: _look,
              enabled: _read,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    ),
  );

  /// The language choice (APP-11): the phone's language, English or
  /// Spanish, the picked one rimmed in mint. A pick is kept and the app
  /// redraws in it at once.
  Widget _language() => NeonPanel(
    key: const Key('language'),
    look: _look,
    rim: _look.boardRim,
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(Texts.of(context).language),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _look.board,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _look.cellEdge),
          ),
          child: Row(
            children: [
              _languageOption(
                LanguageView.phone,
                Texts.of(context).phoneLanguage,
              ),
              // Each language is named in its own words, as phones do.
              _languageOption(LanguageView.english, 'English'),
              _languageOption(LanguageView.spanish, 'Español'),
            ],
          ),
        ),
      ],
    ),
  );

  /// One language of the choice, named [name], rimmed in mint when it is
  /// the picked one; a tap picks it once the settings are read.
  Widget _languageOption(LanguageView language, String name) {
    final picked = _shown.language == language;
    return Expanded(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: picked,
        button: true,
        child: GestureDetector(
          key: Key('language-${language.name}'),
          behavior: HitTestBehavior.opaque,
          onTap: _read ? () => _presenter.setLanguage(language).ignore() : null,
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: picked
                ? BoxDecoration(
                    color: _look.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _look.accent.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                  )
                : null,
            child: Text(
              name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: picked ? Colors.white : _look.mutedText,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The credits and the button to the licenses.
  Widget _creditsPanel(BuildContext context) => NeonPanel(
    look: _look,
    rim: _look.boardRim,
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: const Key('credits'),
          child: _heading(Texts.of(context).credits),
        ),
        const SizedBox(height: 8),
        for (final credit in _credits(Texts.of(context)))
          Text(
            credit,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: _look.text.withValues(alpha: 0.82),
            ),
          ),
        const SizedBox(height: 14),
        PillButton(
          key: const Key('licenses'),
          label: Texts.of(context).licenses,
          look: _look,
          primary: false,
          height: 48,
          onPressed: () => showLicensePage(
            context: context,
            applicationName: 'HexaBlock Suite',
          ),
        ),
      ],
    ),
  );

  /// A panel's title.
  Widget _heading(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: _look.text,
    ),
  );
}
