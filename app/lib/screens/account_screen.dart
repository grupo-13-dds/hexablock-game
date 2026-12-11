import 'package:adapters/presenters/account/account_presenter.dart';
import 'package:adapters/presenters/account/account_view_model.dart';
import 'package:adapters/presenters/account/i_account_view.dart';
import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import '../widgets/neon_hex.dart';
import '../widgets/neon_panel.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/pill_button.dart';
import '../widgets/player_avatar.dart';
import '../widgets/skeleton.dart';

/// The account screen: sign in, register or sign out (API-01).
///
/// With nobody signed in it shows the email and password fields, and the
/// username field too when the player chooses to create an account; with a
/// player signed in it names them and offers to sign out. While the
/// session is read or a sign-in is on its way to the server, a pulsing
/// [Skeleton] shaped like the signed-in card stands in. It only draws what
/// its presenter shows (it is the presenter's [IAccountView]), the
/// presenter's messages included. Drawn as the approved design's `Cuenta`
/// board.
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

  GameTheme get _look => widget.look;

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
  Widget build(BuildContext context) => PageScaffold(
    look: _look,
    title: Texts.of(context).account,
    body: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Skeleton(
                effects: _look.effects,
                loading: _shown.busy,
                shape: _skeletonShape(),
                child: _shown.signedIn ? _signedIn() : _form(),
              ),
              if (_shown.message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _shown.message,
                    key: const Key('account-message'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _look.text,
                    ),
                  ),
                ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    ),
  );

  /// The blocks that stand in for the signed-in card while the account is
  /// on its way.
  Widget _skeletonShape() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NeonPanel(
        look: _look,
        rim: _look.boardRim,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          children: [
            Skeleton.hex(_look.skeleton, width: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FractionallySizedBox(
                    widthFactor: 0.6,
                    child: Skeleton.block(_look.skeleton, height: 20),
                  ),
                  const SizedBox(height: 10),
                  FractionallySizedBox(
                    widthFactor: 0.85,
                    child: Skeleton.block(_look.skeleton, height: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),
      Center(child: Skeleton.block(_look.skeleton, width: 220, height: 12)),
    ],
  );

  Widget _signedIn() => Column(
    key: const Key('signed-in'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NeonPanel(
        look: _look,
        rim: _look.accent.withValues(alpha: 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          children: [
            PlayerAvatar(
              username: _shown.label,
              width: 56,
              color: _look.accent,
              look: _look,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _shown.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _display(22),
                  ),
                  Text(
                    Texts.of(context).signedIn,
                    style: TextStyle(fontSize: 14, color: _look.mutedText),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Text(
        Texts.of(context).syncNote,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: _look.mutedText),
      ),
      const SizedBox(height: 24),
      PillButton(
        key: const Key('sign-out'),
        label: Texts.of(context).signOut,
        look: _look,
        primary: false,
        height: 52,
        enabled: !_shown.busy,
        onPressed: _presenter.signOut,
      ),
    ],
  );

  Widget _form() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(child: _logo()),
      const SizedBox(height: 12),
      Text(
        _registering
            ? Texts.of(context).createYourAccount
            : Texts.of(context).signIn,
        textAlign: TextAlign.center,
        style: _display(24),
      ),
      const SizedBox(height: 4),
      Text(
        Texts.of(context).signInPitch,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14, color: _look.mutedText),
      ),
      const SizedBox(height: 18),
      NeonPanel(
        look: _look,
        rim: _look.boardRim,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(
              key: const Key('email'),
              label: Texts.of(context).email,
              hint: Texts.of(context).emailHint,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),
            if (_registering) ...[
              const SizedBox(height: 14),
              _field(
                key: const Key('username'),
                label: Texts.of(context).username,
                hint: Texts.of(context).usernameHint,
                controller: _username,
              ),
            ],
            const SizedBox(height: 14),
            _field(
              key: const Key('password'),
              label: Texts.of(context).password,
              hint: Texts.of(context).passwordHint,
              controller: _password,
              secret: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      PillButton(
        key: const Key('submit'),
        label: _registering
            ? Texts.of(context).createAccount
            : Texts.of(context).signIn,
        look: _look,
        height: 52,
        enabled: !_shown.busy,
        onPressed: _submit,
      ),
      const SizedBox(height: 6),
      TextButton(
        key: const Key('switch-form'),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: _look.accent,
        ),
        onPressed: _shown.busy
            ? null
            : () => setState(() => _registering = !_registering),
        child: Text(
          _registering
              ? Texts.of(context).haveAccount
              : Texts.of(context).createAnAccount,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
    ],
  );

  /// The suite's three hexagons over the form, as the board draws them.
  Widget _logo() => SizedBox(
    width: 66,
    height: 66,
    child: Stack(
      children: [
        Positioned(left: 16.5, top: 0, child: _logoHex(_look.accent)),
        Positioned(left: 0, top: 28, child: _logoHex(_look.brandColors[5])),
        Positioned(left: 33, top: 28, child: _logoHex(_look.brandColors[0])),
      ],
    ),
  );

  Widget _logoHex(Color color) => NeonHex(width: 33, color: color, look: _look);

  /// One labelled field of the form, its label above it.
  Widget _field({
    required Key key,
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool secret = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: _look.mutedText,
        ),
      ),
      const SizedBox(height: 6),
      TextField(
        key: key,
        controller: controller,
        keyboardType: keyboardType,
        obscureText: secret,
        autocorrect: false,
        enableSuggestions: !secret,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: _look.text,
        ),
        cursorColor: _look.accent,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: _look.mutedText.withValues(alpha: 0.55),
            fontWeight: FontWeight.w600,
          ),
          filled: true,
          fillColor: _look.board,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          enabledBorder: _border(_look.cellEdge),
          focusedBorder: _border(_look.accent),
        ),
      ),
    ],
  );

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: 1.5),
  );

  /// The display font at [size], white.
  TextStyle _display(double size) => TextStyle(
    fontFamily: GameTheme.displayFont,
    fontVariations: const [FontVariation.weight(700)],
    fontSize: size,
    color: _look.text,
  );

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
