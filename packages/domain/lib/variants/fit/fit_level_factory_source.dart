import 'events/i_fit_event.dart';
import '../../engine/undoable_game_session.dart';
import '../../geometry/i_grid_geometry.dart';
import '../../shared/i_level_factory_source.dart';
import '../../shared/piece.dart';
import 'fit_factory.dart';
import 'fit_level.dart';
import 'fit_placement.dart';
import 'fit_state.dart';
import 'piece_id.dart';

/// Makes the `FitFactory` of whichever Hexa Fit level the player picks.
///
/// `main` builds it once, with the grid the levels are read on, and the
/// start code asks it for a level's factory after the level is chosen. It is
/// the only place a Fit factory is built for a level, so no generic code
/// ever names `FitFactory`.
final class FitLevelFactorySource
    implements
        ILevelFactorySource<
          FitLevel,
          PieceId,
          FitPlacement,
          Piece<PieceId>,
          FitState,
          IFitEvent,
          UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
        > {
  /// Creates the source of factories on the grid [geometry] describes.
  const FitLevelFactorySource(this.geometry);

  /// The grid every level's figure is read on.
  final IGridGeometry geometry;

  /// A new factory for [level], on [geometry].
  @override
  FitFactory forLevel(FitLevel level) => FitFactory(level, geometry);
}
