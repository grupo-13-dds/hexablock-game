import 'package:adapters/presenters/settings/i_settings_view.dart';
import 'package:adapters/presenters/settings/settings_presenter.dart';
import 'package:adapters/presenters/settings/settings_view_model.dart';
import 'package:flutter/material.dart';

/// The settings pop-up behind the home screen's cogwheel.
///
/// The [ISettingsView] of [SettingsPresenter]: it shows the sound toggle
/// (APP-10), and the language toggle (APP-11) will join it. A change is
/// kept and heard at once; the pop-up only closes. Under the toggle, the
/// credits say where every asset from outside the code comes from, and
/// "Licenses" opens the license of every package the app is built with.
/// An asset taken from elsewhere gets its line here before it ships.
final class SettingsDialog extends StatefulWidget {
  /// Creates the pop-up; [presenterFor] gives the presenter that shows on
  /// the view it is given, which `main` builds.
  const SettingsDialog({super.key, required this.presenterFor});

  /// The presenter of the pop-up, showing on the view it is given.
  final SettingsPresenter Function(ISettingsView view) presenterFor;

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

final class _SettingsDialogState extends State<SettingsDialog>
    implements ISettingsView {
  late final SettingsPresenter _presenter = widget.presenterFor(this);
  SettingsViewModel _shown = const SettingsViewModel(muted: false);

  /// Whether the kept settings were read: until then the toggle is off
  /// limits, so it never shows or sends a guess.
  bool _read = false;

  @override
  void initState() {
    super.initState();
    _presenter.refresh().ignore();
  }

  @override
  void show(SettingsViewModel viewModel) {
    if (!mounted) return;
    setState(() {
      _shown = viewModel;
      _read = true;
    });
  }

  /// Where each asset from outside the code comes from, one line each.
  static const List<String> _credits = [
    'Look: our own, inspired by casual block-puzzle games such as Block '
        'Blast; nothing copied.',
    'Sounds and music: our own, made with tools/generate_audio.py.',
    'Font: Fredoka, SIL Open Font License.',
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('Settings'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              key: const Key('sound'),
              title: const Text('Sound and music'),
              value: !_shown.muted,
              onChanged: _read
                  ? (on) => _presenter.setMuted(muted: !on).ignore()
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Credits', key: const Key('credits'), style: text.titleSmall),
            for (final credit in _credits)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(credit, style: text.bodySmall),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('licenses'),
          onPressed: () => showLicensePage(
            context: context,
            applicationName: 'HexaBlock Suite',
          ),
          child: const Text('Licenses'),
        ),
        TextButton(
          key: const Key('close-settings'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
