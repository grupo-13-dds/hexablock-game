import 'package:adapters/presenters/levels/i_level_grid_view.dart';
import 'package:adapters/presenters/levels/level_grid_presenter.dart';
import 'package:adapters/presenters/levels/level_grid_view_model.dart';
import 'package:adapters/presenters/levels/level_view.dart';
import 'package:flutter/material.dart';
import '../theme/game_theme.dart';

/// The level grid of a level-based game: every level with its number, its
/// best stars and a lock until it is unlocked (APP-02, FIT-16).
///
/// It only draws what its presenter shows (it is the presenter's
/// [ILevelGridView]). Tapping an unlocked level opens the screen
/// [levelScreen] builds; when the player comes back, the grid reads the
/// levels again, so a level just won shows its stars and unlocks the next.
final class LevelGridScreen extends StatefulWidget {
  /// Creates the grid titled [title], whose levels [presenterFor] reads and
  /// whose levels open as [levelScreen] builds them.
  const LevelGridScreen({
    super.key,
    this.look = GameTheme.neonArcade,
    required this.title,
    required this.presenterFor,
    required this.levelScreen,
  });

  /// The colors the screen is drawn in.
  final GameTheme look;

  /// The game's name, shown on top.
  final String title;

  /// Creates the presenter that shows the levels on the view it is given;
  /// `main` builds it.
  final LevelGridPresenter Function(ILevelGridView view) presenterFor;

  /// Builds the screen of [level], as the grid shows it. Its victory offers
  /// [nextLabel], which runs [onNext]: the next level, or back to this grid
  /// after the last.
  final Widget Function(LevelView level, String nextLabel, VoidCallback onNext)
  levelScreen;

  @override
  State<LevelGridScreen> createState() => _LevelGridScreenState();
}

final class _LevelGridScreenState extends State<LevelGridScreen>
    implements ILevelGridView {
  late final LevelGridPresenter _presenter = widget.presenterFor(this);

  /// The last view model the presenter showed; no levels until the first.
  LevelGridViewModel _shown = LevelGridViewModel(const []);

  @override
  void initState() {
    super.initState();
    _presenter.refresh();
  }

  @override
  void show(LevelGridViewModel viewModel) {
    if (!mounted) return;
    setState(() => _shown = viewModel);
  }

  @override
  Widget build(BuildContext context) => widget.look.onGround(
    Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(widget.title)),
      body: GridView.count(
        crossAxisCount: 4,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          for (var index = 0; index < _shown.levels.length; index++)
            _tile(index),
        ],
      ),
    ),
  );

  Widget _tile(int index) {
    final level = _shown.levels[index];
    return Card(
      key: Key('level-${level.number}'),
      child: InkWell(
        onTap: level.unlocked ? () => _open(index) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${level.number}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            level.unlocked
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var star = 1; star <= 3; star++)
                        Icon(
                          star <= level.stars ? Icons.star : Icons.star_border,
                          size: 16,
                        ),
                    ],
                  )
                : const Icon(Icons.lock, size: 16),
          ],
        ),
      ),
    );
  }

  /// Opens the level at [index]; its victory opens the next one, or comes
  /// back here after the last. The grid is read again on the way back.
  Future<void> _open(int index) async {
    final levels = _shown.levels;
    final hasNext = index + 1 < levels.length;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => widget.levelScreen(
          levels[index],
          hasNext ? 'Next level' : 'Levels',
          () {
            Navigator.of(context).pop();
            if (hasNext) _open(index + 1);
          },
        ),
      ),
    );
    await _presenter.refresh();
  }
}
