import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_fill.dart';
import 'package:adapters/presenters/cell_transfer.dart';
import 'package:adapters/presenters/i_motion_player.dart';

/// Writes each motion it is asked to play as a line of text, so a test
/// reads a beat's motion without asking its class.
final class FakeMotionPlayer implements IMotionPlayer {
  final List<String> log = [];

  @override
  Future<void> appear(List<CellFill> cells) async => log.add(
    ['appear', for (final c in cells) '${c.cell}:${c.fill}'].join(' '),
  );

  @override
  Future<void> vanish(List<CellKey> cells, int lines) async =>
      log.add(['vanish', ...cells, if (lines > 1) 'lines:$lines'].join(' '));

  @override
  Future<void> move(List<CellTransfer> transfers) async => log.add(
    ['move', for (final t in transfers) '${t.from}>${t.to}'].join(' '),
  );

  @override
  Future<void> pulse(List<CellKey> cells) async =>
      log.add(['pulse', ...cells].join(' '));

  @override
  Future<void> celebrate(CellKey cell, String word) async =>
      log.add('celebrate $cell $word');
}
