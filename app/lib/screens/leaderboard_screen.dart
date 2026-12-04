import 'package:adapters/presenters/leaderboard/i_leaderboard_view.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_presenter.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_row_view.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_view_model.dart';
import 'package:flutter/material.dart';
import '../theme/game_theme.dart';

/// The leaderboard screen: pick a game, and a level for a level-based
/// game, and see each player's position, username and best play, with the
/// signed-in player's row highlighted (API-03).
///
/// It only draws what its presenter shows (it is the presenter's
/// [ILeaderboardView]), the presenter's messages included. Provisional
/// layout, plain Material, until the visual redesign.
final class LeaderboardScreen extends StatefulWidget {
  /// Creates the screen whose rankings the presenter [presenterFor] builds
  /// reads.
  const LeaderboardScreen({
    super.key,
    required this.presenterFor,
    this.look = GameTheme.neonArcade,
  });

  /// The colors the screen is drawn in.
  final GameTheme look;

  /// Creates the presenter that shows the rankings on the view it is given;
  /// `main` builds it.
  final LeaderboardPresenter Function(ILeaderboardView view) presenterFor;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

final class _LeaderboardScreenState extends State<LeaderboardScreen>
    implements ILeaderboardView {
  late final LeaderboardPresenter _presenter = widget.presenterFor(this);

  /// The last view model the presenter showed; nothing until the first.
  LeaderboardViewModel _shown = LeaderboardViewModel(
    games: const [],
    game: 0,
    boards: const [],
    board: 0,
    rows: const [],
    busy: true,
    message: '',
  );

  @override
  void initState() {
    super.initState();
    _presenter.open();
  }

  @override
  void show(LeaderboardViewModel viewModel) {
    if (!mounted) return;
    setState(() => _shown = viewModel);
  }

  @override
  Widget build(BuildContext context) => widget.look.onGround(
    Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Leaderboard'),
        actions: [
          IconButton(
            key: const Key('reload'),
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _shown.busy
                ? null
                : () => _presenter.chooseBoard(_shown.board),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_shown.games.isNotEmpty)
                  DropdownButton<int>(
                    key: const Key('game'),
                    value: _shown.game,
                    items: [
                      for (var index = 0; index < _shown.games.length; index++)
                        DropdownMenuItem(
                          value: index,
                          child: Text(_shown.games[index]),
                        ),
                    ],
                    onChanged: _shown.busy ? null : _chooseGame,
                  ),
                if (_shown.boards.length > 1)
                  DropdownButton<int>(
                    key: const Key('board'),
                    value: _shown.board,
                    items: [
                      for (var index = 0; index < _shown.boards.length; index++)
                        DropdownMenuItem(
                          value: index,
                          child: Text(_shown.boards[index]),
                        ),
                    ],
                    onChanged: _shown.busy ? null : _chooseBoard,
                  ),
              ],
            ),
          ),
          if (_shown.busy) const LinearProgressIndicator(),
          if (_shown.message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _shown.message,
                key: const Key('leaderboard-message'),
              ),
            ),
          Expanded(
            child: ListView(
              children: [for (final row in _shown.rows) _row(row)],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _row(LeaderboardRowView row) => ListTile(
    key: Key('row-${row.position}'),
    selected: row.isPlayer,
    leading: Text(
      '#${row.position}',
      style: Theme.of(context).textTheme.titleMedium,
    ),
    title: Text(row.isPlayer ? '${row.username} (you)' : row.username),
    trailing: Text(row.mark),
  );

  void _chooseGame(int? index) {
    if (index != null) _presenter.chooseGame(index);
  }

  void _chooseBoard(int? index) {
    if (index != null) _presenter.chooseBoard(index);
  }
}
