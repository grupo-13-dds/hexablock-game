/// Where the settings turn the app's decorative visual effects on or off.
///
/// An output port of the settings presenter, as `IAudioFacade` is for the
/// sound: the presenter says what the player chose and the app's look
/// applies it at once, so the screens change while the pop-up is open.
abstract interface class IEffectsSwitch {
  /// Turns the visual effects on when [on], off otherwise.
  void apply({required bool on});
}
