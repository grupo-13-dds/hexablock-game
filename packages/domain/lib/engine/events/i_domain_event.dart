/// Something that happened in a match, named for what it means to the game.
///
/// Observer pattern: the message. Rules and the sessions create events;
/// listeners read them.
abstract interface class IDomainEvent {
  /// A short semantic name, such as the event type in words.
  String get name;
}
