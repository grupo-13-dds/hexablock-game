import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// The top of a match screen: its buttons as rounded squares on the left,
/// a [corner] on the right (the crown and the best score), and the
/// [headline] large in the middle (the score).
///
/// Shared by the Lines, Merge and Fit screens; each passes its own buttons
/// and numbers, so the header knows no game.
final class MatchHeader extends StatelessWidget {
  /// Creates the header with [buttons], [corner] and [headline], in [look].
  const MatchHeader({
    super.key,
    required this.look,
    required this.buttons,
    required this.headline,
    this.corner = const SizedBox.shrink(),
  });

  /// The colors it is drawn in.
  final GameTheme look;

  /// The buttons at the top left, such as pause, undo and redo.
  final List<Widget> buttons;

  /// What shows large in the middle: the score.
  final Widget headline;

  /// What shows at the top right: the best score, or nothing.
  final Widget corner;

  /// A rounded square button showing [icon], keyed [key], that runs
  /// [onPressed].
  static Widget squareButton({
    required Key key,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    required GameTheme look,
  }) => Material(
    color: look.card,
    borderRadius: BorderRadius.circular(16),
    child: IconButton(
      key: key,
      icon: Icon(icon, color: look.text),
      iconSize: 28,
      tooltip: tooltip,
      padding: const EdgeInsets.all(12),
      onPressed: onPressed,
    ),
  );

  /// The best score at the top right: a crown and [score], in [accent].
  static Widget best(int score, Color accent) => Builder(
    builder: (context) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.workspace_premium, color: accent, size: 22),
        const SizedBox(width: 4),
        Text(
          grouped(score),
          key: const Key('best'),
          style: const TextStyle()
              .merge(Theme.of(context).textTheme.titleMedium)
              .copyWith(color: accent),
        ),
      ],
    ),
  );

  /// The best score, as [best] draws it, and the playing [time] beside it,
  /// shrunk together on a narrow screen.
  static Widget bestAndTime(int score, Color accent, Widget time) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [best(score, accent), const SizedBox(width: 14), time],
    ),
  );

  /// [score] large, as the headline; when it goes up, the points gained
  /// rise from it as "+N" and fade.
  static Widget score(int score, GameTheme look) =>
      _Score(score: score, look: look);

  /// [value] with a comma between each group of three digits: "1,240".
  static String grouped(int value) {
    final digits = value.abs().toString();
    final groups = <String>[];
    for (var end = digits.length; end > 0; end -= 3) {
      groups.insert(0, digits.substring(end - 3 < 0 ? 0 : end - 3, end));
    }
    return '${value < 0 ? '-' : ''}${groups.join(',')}';
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final button in buttons)
              Padding(padding: const EdgeInsets.only(right: 8), child: button),
            // The corner takes the room the buttons leave and keeps to its
            // right edge, so it stays put whatever buttons show.
            Expanded(
              child: Align(alignment: Alignment.centerRight, child: corner),
            ),
          ],
        ),
        headline,
      ],
    ),
  );
}

/// The score, with the points just gained rising from it.
final class _Score extends StatefulWidget {
  const _Score({required this.score, required this.look});

  final int score;
  final GameTheme look;

  @override
  State<_Score> createState() => _ScoreState();
}

final class _ScoreState extends State<_Score>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// The points the last rise shows.
  int _gain = 0;

  @override
  void didUpdateWidget(_Score oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.score > oldWidget.score &&
        !MediaQuery.disableAnimationsOf(context)) {
      _gain = widget.score - oldWidget.score;
      _rise.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final look = widget.look;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Text(
          MatchHeader.grouped(widget.score),
          key: const Key('score'),
          style: const TextStyle()
              .merge(text.displayMedium)
              .copyWith(
                color: look.text,
                fontVariations: const [FontVariation.weight(700)],
                shadows: [
                  Shadow(
                    color: look.accent.withValues(alpha: 0.35),
                    blurRadius: 16,
                  ),
                ],
              ),
        ),
        // A Positioned must be the Stack's own child, so the rise animates
        // inside it.
        Positioned(
          right: -56,
          top: 4,
          child: AnimatedBuilder(
            animation: _rise,
            builder: (context, _) => _rise.isAnimating
                ? Transform.translate(
                    offset: Offset(0, -28 * _rise.value),
                    child: Opacity(
                      opacity: 1 - _rise.value,
                      child: Text(
                        '+${MatchHeader.grouped(_gain)}',
                        style: const TextStyle()
                            .merge(text.titleLarge)
                            .copyWith(color: look.accent),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
