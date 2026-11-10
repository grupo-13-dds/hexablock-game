/// A request sent to a match: start, pause, resume, play a move, undo or
/// redo.
///
/// State pattern: the requests the context hands to its current state. Each
/// action is an immutable value with no behaviour; the state decides what it
/// means, and refuses every action it does not accept. The set is open: a new
/// action is a new class implementing this interface, plus edits only to the
/// states that accept it. [TMove] is the variant's move type: every action
/// except `PlayMove` implements `IMatchAction<Never>`, which fits any match,
/// while a `PlayMove` of the wrong move type does not compile. Each action's
/// `toString()` is its name, which a refusal's technical reason quotes.
abstract interface class IMatchAction<TMove> {}
