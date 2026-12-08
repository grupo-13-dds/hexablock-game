/// Where the settings turn the gesture help on or off.
///
/// An output port of the settings presenter, as `IEffectsSwitch` is for the
/// visual effects: the presenter says what the player chose and the app
/// applies it at once, so the next match opened follows it without a
/// restart.
abstract interface class IGestureHelpSwitch {
  /// Turns the gesture help on when [on], off otherwise.
  void apply({required bool on});
}
