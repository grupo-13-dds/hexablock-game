import '../contracts/i_clonable.dart';
import '../engine/i_game_session.dart';
import '../engine/i_game_state.dart';
import 'i_game_variant_factory.dart';
import '../engine/events/i_domain_event.dart';

/// Makes the factory of one level of a level-based game, once the level is
/// known.
///
/// A level-based variant (Fit) builds its factory for one level: the
/// level's figure, pieces and limits shape five of the factory's products.
/// The player picks the level long after `main` has run, and only `main`
/// may choose a concrete factory, so `main` hands the start code this
/// interface instead of a factory: the start code asks it for a new factory
/// when the level is known. Each factory it makes is new and immutable; no
/// factory's level ever changes. A variant without levels (Lines, Merge)
/// has no source: `main` builds its one factory directly.
///
/// The alternative, a level parameter on the factory's methods, was
/// rejected: Lines and Merge would take a level they do not have in five
/// methods each.
abstract interface class ILevelFactorySource<
  TLevel extends Object,
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
> {
  /// A new factory for [level].
  IGameVariantFactory<TCell, TMove, TPiece, TState, TEvent, TSession> forLevel(
    TLevel level,
  );
}
