import 'package:domain/geometry/i_direction.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/slide_move.dart';

import '../../mappers/i_input_mapper.dart';
import 'merge_input.dart';

/// Turns a [MergeInput] into the [SlideMove] it stands for.
///
/// Strategy pattern: the concrete [IInputMapper] for Merge. It reads the
/// direction index in the list of directions it is given, which `main`
/// gives `MergeViewModelMapper` too, so an index names the same direction
/// in both (MRG-03). A slide needs nothing from the state.
final class MergeInputMapper
    implements IInputMapper<MergeState, MergeInput, SlideMove> {
  /// Creates the mapper that slides along [directions] (copied), in the
  /// order the view model lists them.
  MergeInputMapper(List<IDirection> directions)
    : _directions = List.unmodifiable(directions);

  final List<IDirection> _directions;

  @override
  SlideMove toMove(MergeInput input, MergeState state) =>
      SlideMove(_directions[input.direction]);
}
