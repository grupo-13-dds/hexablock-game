import 'package:adapters/presenters/account/account_presenter.dart';
import 'package:adapters/presenters/account/account_view_model.dart';
import 'package:adapters/presenters/account/i_account_view.dart';
import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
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
  /// that opens what [open] builds, drawn in [look].
  const AccountButton({
    super.key,
    required this.presenterFor,
    required this.open,
    this.look = GameTheme.neonArcade,
  });

  /// Creates the presenter that shows the account on the view it is given;
  /// `main` builds it.
  final AccountPresenter Function(IAccountView view) presenterFor;

  /// Builds the account screen.
  final WidgetBuilder open;

  /// The colors it is drawn in.
  final GameTheme look;

  @override
  State<AccountButton> createState() => _AccountButtonState();
}

final class _AccountButtonState extends State<AccountButton>
    implements IAccountView {
  late final AccountPresenter _presenter = widget.presenterFor(this);

  /// What the button says; "Sign in" until the session is read.
  String _label = 'Sign in';

  @override
  void initState() {
    super.initState();
    _presenter.refresh();
  }

  @override
  void show(AccountViewModel viewModel) {
    if (!mounted) return;
    setState(() => _label = viewModel.label);
  }

  @override
  Widget build(BuildContext context) => HomeNavBar.item(
    key: const Key('account'),
    icon: const Icon(Icons.account_circle),
    label: _label,
    color: widget.look.mutedText,
    onTap: _openAccount,
  );

  Future<void> _openAccount() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: widget.open));
    await _presenter.refresh();
  }
}
