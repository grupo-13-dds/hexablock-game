import '../capabilities/i_random_seeded.dart';
import '../contracts/i_clonable.dart';
import '../contracts/i_random_source.dart';

/// A deterministic random generator: the same seed gives the same sequence.
///
/// Prototype pattern: implements [IClonable], so a game state can hold it and a
/// clone continues from the same point; undo and redo then replay the same
/// pieces (D-11).
///
/// mulberry32 pseudo-random generator.
/// Algorithm by Tommy Ettinger (public domain, https://github.com/bryc/code/blob/master/jshash/PRNGs.md).
/// This Dart implementation was written with AI assistance (Claude) and must be
/// reviewed and tested by the team (AI-02).
final class SeededRandom
    implements IRandomSource, IRandomSeeded, IClonable<SeededRandom> {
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

  /// 32-bit integer multiplication (JavaScript Math.imul) on unsigned values,
  /// split into 16-bit halves so no product overflows.
  static int _imul(int a, int b) {
    final ah = (a >> 16) & 0xFFFF;
    final al = a & 0xFFFF;
    return ((al * b) + (((ah * b) & 0xFFFF) << 16)) & _mask;
  }
}
