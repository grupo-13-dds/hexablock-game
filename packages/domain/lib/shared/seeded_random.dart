import '../contracts/i_clonable.dart';
import '../engine/i_restorable_random.dart';

/// A deterministic random generator: the same seed gives the same sequence.
///
/// The engine holds it as an [IRestorableRandom]: a snapshot keeps its
/// [position], and undo and redo put it back, so they replay the same pieces.
/// Everyone else draws from it as an `IRandomSource`.
///
/// Prototype pattern: implements [IClonable]; a clone continues from the same
/// point without moving this one, so a test can look at the next draw.
///
/// mulberry32 pseudo-random generator.
/// Algorithm by Tommy Ettinger (public domain, https://github.com/bryc/code/blob/master/jshash/PRNGs.md).
/// This Dart implementation was written with AI assistance (Claude) and must be
/// reviewed and tested by the team (AI-02).
final class SeededRandom implements IRestorableRandom, IClonable<SeededRandom> {
  /// Creates a generator from [seed], reduced to 32 bits.
  SeededRandom(int seed) : this._(seed & _mask, seed & _mask);

  SeededRandom._(this.seed, this._state);

  static const int _mask = 0xFFFFFFFF;

  @override
  final int seed;

  int _state;

  /// The next 32-bit unsigned number of the sequence.
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _state;
    t = _imul(t ^ (t >> 15), t | 1);
    t = ((t + _imul(t ^ (t >> 7), t | 61)) & _mask) ^ t;
    return (t ^ (t >> 14)) & _mask;
  }

  /// Takes the modulo of a 32-bit number; the bias is negligible for the small
  /// ranges a game uses.
  @override
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max', 'must be positive');
    return nextUint32() % max;
  }

  @override
  SeededRandom clone() => SeededRandom._(seed, _state);

  /// The generator's whole state, a 32-bit number.
  @override
  int get position => _state;

  /// Moves this generator, in place, to [position]. It changes this object
  /// instead of replacing it, so every rule and piece source that holds this
  /// generator keeps drawing from the restored sequence; undo and redo then
  /// spawn the same tiles (MRG-10).
  ///
  /// Throws [ArgumentError] when [position] does not fit in 32 bits.
  @override
  void moveTo(int position) {
    if (position < 0 || position > _mask) {
      throw ArgumentError.value(position, 'position', 'must fit in 32 bits');
    }
    _state = position;
  }

  /// 32-bit integer multiplication (JavaScript Math.imul) on unsigned values,
  /// split into 16-bit halves so no product overflows.
  static int _imul(int a, int b) {
    final ah = (a >> 16) & 0xFFFF;
    final al = a & 0xFFFF;
    return ((al * b) + (((ah * b) & 0xFFFF) << 16)) & _mask;
  }
}
