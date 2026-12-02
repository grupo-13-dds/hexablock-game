import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';

import '../../mappers/i_input_mapper.dart';
import 'lines_input.dart';

/// Turns a [LinesInput] into the [PlacePiece] it stands for.
///
/// Strategy pattern: the concrete [IInputMapper] for Lines. It reads the
/// cell's coordinate from the key `LinesViewModelMapper` named it with, and
/// anchors the piece so that
/// its first footprint cell lands on that cell (LIN-04).
final class LinesInputMapper
    implements IInputMapper<LinesState, LinesInput, PlacePiece> {
  /// Creates the mapper.
  const LinesInputMapper();

  @override
  PlacePiece toMove(LinesInput input, LinesState state) {
    final first = state.tray.pieces[input.slot].footprint.cells.first;
    return PlacePiece(input.slot, input.cell.coord - first);
  }
}
