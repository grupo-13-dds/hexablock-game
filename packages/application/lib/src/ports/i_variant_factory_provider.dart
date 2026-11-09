import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/shared/i_game_variant_factory.dart';

/// Gives `StartGameUseCase` the factory of one variant for one play.
///
/// A port: `main` implements it once per variant. With today's domain a
/// factory may keep the data of one play (`FitFactory` keeps its history and
/// timer), so the provider hands out a factory per play and receives the
/// play's [ITimed]. Making factories stateless is pending (UC-4 in
/// `docs/odd/application-use-cases.md`).
abstract interface class IVariantFactoryProvider<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The factory for a play of [levelId] (null for variants without levels),
  /// measured by [timer].
  Future<IGameVariantFactory<TCell, TMove, TPiece, TState>> forPlay(
    String? levelId,
    ITimed timer,
  );
}
