import 'signed_in_player.dart';

/// Who uses the app on this device: the player who signed in, kept between
/// launches.
///
/// Port: the application layer declares it, and an adapter implements it.
/// `LogInUseCase` and `RegisterPlayerUseCase` share it, so a sign-in is kept
/// one way whatever signed the player in.
abstract interface class IUserContext {
  /// Keeps [player] as the one signed in on this device, replacing the one
  /// kept before. When keeping fails, the player kept before stays signed in
  /// and the failure goes on, for the `LoggedUseCase` around the sign-in.
  Future<void> keep(SignedInPlayer player);
}
