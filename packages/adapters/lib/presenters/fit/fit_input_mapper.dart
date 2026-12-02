import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';

import '../../mappers/i_input_mapper.dart';
import 'fit_input.dart';

/// Turns a [FitInput] into the [FitPlacement] it stands for.
///
/// Strategy pattern: the concrete [IInputMapper] for Fit. It reads the
/// cell's coordinate from the key `FitViewModelMapper` named it with, turns the piece with the same rotation the view model
/// showed it with, and anchors it so that the turned piece's first
/// footprint cell lands on that cell (FIT-05, FIT-06).
final class FitInputMapper
    implements IInputMapper<FitState, FitInput, FitPlacement> {
  /// Creates the mapper.
  const FitInputMapper();

  @override
  FitPlacement toMove(FitInput input, FitState state) {
    final turned = state.tray.pieces[input.slot].rotated(input.turns);
    return FitPlacement(
      input.slot,
      input.cell.coord - turned.footprint.cells.first,
      rotation: input.turns,
    );
  }
}
