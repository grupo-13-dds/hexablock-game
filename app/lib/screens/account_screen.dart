import 'package:adapters/presenters/account/account_presenter.dart';
import 'package:adapters/presenters/account/account_view_model.dart';
import 'package:adapters/presenters/account/i_account_view.dart';
import 'package:flutter/material.dart';
import '../theme/game_theme.dart';

/// The account screen: sign in, register or sign out (API-01).
///
/// With nobody signed in it shows the email and password fields, and the
/// username field too when the player chooses to create an account; with a
/// player signed in it names them and offers to sign out. It only draws
/// what its presenter shows (it is the presenter's [IAccountView]), the
/// presenter's messages included. Provisional layout, plain Material, until
/// the visual redesign.
final class AccountScreen extends StatefulWidget {
  /// Creates the screen whose actions run on the presenter [presenterFor]
  /// builds.
  const AccountScreen({
    super.key,
    required this.presenterFor,
    this.look = GameTheme.neonArcade,
  });

  /// The colors the screen is drawn in.
  final GameTheme look;

  /// Creates the presenter that shows the account on the view it is given;
  /// `main` builds it.
  final AccountPresenter Function(IAccountView view) presenterFor;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

final class _AccountScreenState extends State<AccountScreen>
    implements IAccountView {
  late final AccountPresenter _presenter = widget.presenterFor(this);
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  /// Whether the form registers a new player instead of signing one in.
  bool _registering = false;

  /// The last view model the presenter showed; busy until the first.
  AccountViewModel _shown = const AccountViewModel(
    signedIn: false,
    label: '',
    busy: true,
    message: '',
  );

  @override
  void initState() {
    super.initState();
    _presenter.refresh();
  }

  @override
  void dispose() {
    _email.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  void show(AccountViewModel viewModel) {
    if (!mounted) return;
    if (viewModel.signedIn) _password.clear();
    setState(() => _shown = viewModel);
  }

  @override
  Widget build(BuildContext context) => widget.look.onGround(
    Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...(_shown.signedIn ? _signedIn() : _form()),
          if (_shown.busy) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_shown.message.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              _shown.message,
              key: const Key('account-message'),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    ),
  );

  List<Widget> _signedIn() => [
    Text(
      'Signed in as ${_shown.label}',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge,
    ),
    const SizedBox(height: 16),
    FilledButton(
      key: const Key('sign-out'),
      onPressed: _shown.busy ? null : _presenter.signOut,
      child: const Text('Sign out'),
    ),
  ];

  List<Widget> _form() => [
    TextField(
      key: const Key('email'),
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      autocorrect: false,
      decoration: const InputDecoration(labelText: 'Email'),
    ),
    if (_registering)
      TextField(
        key: const Key('username'),
        controller: _username,
        autocorrect: false,
        decoration: const InputDecoration(labelText: 'Username'),
      ),
    TextField(
      key: const Key('password'),
      controller: _password,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      decoration: const InputDecoration(labelText: 'Password'),
    ),
    const SizedBox(height: 16),
    FilledButton(
      key: const Key('submit'),
      onPressed: _shown.busy ? null : _submit,
      child: Text(_registering ? 'Register' : 'Sign in'),
    ),
    TextButton(
      key: const Key('switch-form'),
      onPressed: _shown.busy
          ? null
          : () => setState(() => _registering = !_registering),
      child: Text(
        _registering ? 'I already have an account' : 'Create an account',
      ),
    ),
  ];

  void _submit() {
    if (_registering) {
      _presenter.register(
        email: _email.text,
        username: _username.text,
        password: _password.text,
      );
    } else {
      _presenter.signIn(email: _email.text, password: _password.text);
    }
  }
}
