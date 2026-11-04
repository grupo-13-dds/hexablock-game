/// The typed identifier of a game, such as the one of a variant.
///
/// Value Object pattern: an extension type, so it costs nothing at runtime but
/// cannot be mixed up with any other string.
extension type const GameId(String value) {}
