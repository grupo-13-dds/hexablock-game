// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/board/board.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/fit/fit_piece_placed.dart';
import 'package:domain/variants/lines/lines_cleared.dart';
import 'package:domain/variants/lines/piece_placed.dart';
import 'package:domain/variants/lines/tray_refilled.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/tile_spawned.dart';
import 'package:domain/variants/merge/tiles_merged.dart';

/// Collects the events of a turn as printable lines.
final class TurnLog implements IDomainEventListener {
  final List<IDomainEvent> _events = [];

  /// The lines for the events collected since the last [take], each written
  /// by [describe]. The events are described here, after the move, so a
  /// description can read the state the move left.
  List<String> take([
    String? Function(IDomainEvent event) describe = describeEvent,
  ]) {
    final lines = [for (final event in _events) ?describe(event)];
    _events.clear();
    return lines;
  }

  @override
  void onEvent(IDomainEvent event) => _events.add(event);
}

/// A one-line description of [event], or null when it is not worth printing.
String? describeEvent(IDomainEvent event) => switch (event) {
  PiecePlaced(:final slot, :final cells) =>
    'placed tray piece $slot on ${_coords(cells)}',
  LinesCleared(:final lineCount, :final cells) =>
    'cleared $lineCount line(s), ${cells.length} cell(s)',
  TrayRefilled() => 'tray refilled',
  FitPiecePlaced(:final slot, :final cells) =>
    'placed tray piece $slot on ${_coords(cells)}',
  TileSpawned<MergeTile>(:final at, :final tile) =>
    'spawned ${tile.value} at ${_coord(at)}',
  StateRestored(:final wasUndo) => wasUndo ? 'move undone' : 'move redone',
  MoveRejected(:final reason) => 'REJECTED: $reason',
  MatchWon(:final score) => 'VICTORY with $score points',
  MatchLost(:final score) => 'GAME OVER with $score points',
  _ => null,
};

/// A one-line description of a Merge [event]. A merge names only where tiles
/// merged, so the merged values are read from [board], the board after the
/// move.
String? describeMergeEvent(
  IDomainEvent event,
  Board<MergeTile> board,
) => switch (event) {
  TilesMerged(:final cells) =>
    'merged: ${cells.map((c) => '${board.at(c).value} at ${_coord(c)}').join(', ')}',
  _ => describeEvent(event),
};

String _coords(List<ICoord> cells) => cells.map(_coord).join(' ');

String _coord(ICoord cell) {
  final c = HexCoord.from(cell);
  return '(${c.q}, ${c.r})';
}
