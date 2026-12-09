import 'package:adapters/presenters/account/account_presenter.dart';
import 'package:adapters/presenters/account/account_view_model.dart';
import 'package:adapters/presenters/account/i_account_view.dart';
import 'package:domain/shared/optional.dart';
import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import 'home_nav_bar.dart';

/// The home screen's account entry, in its bottom bar: the signed-in
/// player's username, or "Sign in", which opens the account screen
/// (API-01).
///
/// It only draws what its presenter shows (it is the presenter's
/// [IAccountView]), and reads the session again when the player comes back
/// from the account screen, so a sign-in or a sign-out shows at once.
final class AccountButton extends StatefulWidget {
  /// Creates the button whose label [presenterFor]'s presenter shows and
  /// that opens what [open] builds, its label in [color].
  const AccountButton({
    super.key,
    required this.presenterFor,
    required this.open,
    required this.color,
  });

  /// Creates the presenter that shows the account on the view it is given;
  /// `main` builds it.
  final AccountPresenter Function(IAccountView view) presenterFor;

  /// Builds the account screen.
  final WidgetBuilder open;

  /// The label's color: the look's muted text.
  final Color color;

  @override
  State<AccountButton> createState() => _AccountButtonState();
}

final class _AccountButtonState extends State<AccountButton>
    implements IAccountView {
  late final AccountPresenter _presenter = widget.presenterFor(this);

  /// What the button says once the session is read; "Sign in" until then.
  Optional<String> _label = const Optional.none();

  /// The language the label was last read in; empty before the first.
  String _language = '';

  /// Reads the session when the button appears, and again when the app's
  /// language changes, so the label follows it (APP-11).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Texts.of(context).localeName;
    if (language == _language) return;
    _language = language;
    _presenter.refresh();
  }

  @override
  void show(AccountViewModel viewModel) {
    if (!mounted) return;
    setState(() => _label = Optional.of(viewModel.label));
  }

  @override
  Widget build(BuildContext context) => HomeNavBar.item(
    key: const Key('account'),
    icon: const Icon(Icons.account_circle),
    label: _label.fold(
      some: (label) => label,
      none: () => Texts.of(context).signIn,
    ),
    color: widget.color,
    onTap: _openAccount,
  );

  Future<void> _openAccount() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: widget.open));
    await _presenter.refresh();
  }
}
