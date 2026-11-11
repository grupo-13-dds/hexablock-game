// TEMPORARY(cli): see docs/TEMPORARY.md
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
  final List<String> _lines = [];

  /// The lines collected since the last [take].
  List<String> take() {
    final lines = List<String>.of(_lines);
    _lines.clear();
    return lines;
  }

  @override
  void onEvent(IDomainEvent event) {
    final text = describeEvent(event);
    if (text != null) _lines.add(text);
  }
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
  TilesMerged<MergeTile>(:final produced) =>
    'merged: ${produced.map((p) => '${p.$2.value} at ${_coord(p.$1)}').join(', ')}',
  TileSpawned<MergeTile>(:final at, :final tile) =>
    'spawned ${tile.value} at ${_coord(at)}',
  StateRestored(:final wasUndo) => wasUndo ? 'move undone' : 'move redone',
  MoveRejected(:final reason) => 'REJECTED: $reason',
  MatchWon(:final score) => 'VICTORY with $score points',
  MatchLost(:final score) => 'GAME OVER with $score points',
  _ => null,
};

String _coords(List<ICoord> cells) => cells.map(_coord).join(' ');

String _coord(ICoord cell) {
  final c = HexCoord.from(cell);
  return '(${c.q}, ${c.r})';
}
