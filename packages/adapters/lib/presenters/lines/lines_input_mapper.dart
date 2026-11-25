import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';

import '../../mappers/i_input_mapper.dart';
import 'lines_input.dart';

/// Turns a [LinesInput] into the [PlacePiece] it stands for.
///
/// Strategy pattern: the concrete [IInputMapper] for Lines. It reads the
/// cell index in the board outline's order, the order
/// `LinesViewModelMapper` lists the cells in, and anchors the piece so that
/// its first footprint cell lands on that cell (LIN-04).
final class LinesInputMapper
    implements IInputMapper<LinesState, LinesInput, PlacePiece> {
  /// Creates the mapper.
  const LinesInputMapper();

  @override
  PlacePiece toMove(LinesInput input, LinesState state) {
    final cell = state.board.outline.cells.elementAt(input.cell);
    final first = state.tray.pieces[input.slot].footprint.cells.first;
    return PlacePiece(input.slot, cell - first);
  }
}
