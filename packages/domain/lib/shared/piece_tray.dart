import '../contracts/i_clonable.dart';
import '../contracts/i_random_source.dart';
import 'i_piece_source.dart';

/// The pieces offered to the player, by slot, and which slots were played.
///
/// Shared by the games with a tray (Lines, Fit). A slot keeps its number, so
/// the other pieces never move, and a played slot keeps its piece until it
/// is refilled. When and how a slot is refilled is each game's rule.
///
/// Prototype pattern: [clone] copies the pieces and the played slots, so a
/// copy of a game state never shares its tray.
final class PieceTray<TPiece extends IClonable<TPiece>>
    implements IClonable<PieceTray<TPiece>> {
  /// Creates a tray offering [pieces], with the slots in [used] already
  /// played; both are copied.
  PieceTray(List<TPiece> pieces, {Set<int> used = const {}})
    : _pieces = List<TPiece>.of(pieces),
      _used = Set<int>.of(used);

  /// Deals a tray of up to [size] pieces from [source], drawing with
  /// [random]; it stops early when the source runs out (FIT-04).
  factory PieceTray.dealt(
    int size,
    IPieceSource<TPiece> source,
    IRandomSource random,
  ) => PieceTray<TPiece>([
    for (var i = 0; i < size && !source.isExhausted; i++) source.next(random),
  ]);

  final List<TPiece> _pieces;
  final Set<int> _used;

  /// How many slots the tray has.
  int get length => _pieces.length;

  /// The pieces, by slot, played or not; a read-only view.
  List<TPiece> get pieces => List<TPiece>.unmodifiable(_pieces);

  /// The slots already played; a read-only view.
  Set<int> get usedSlots => Set<int>.unmodifiable(_used);

  /// The piece in [slot].
  TPiece operator [](int slot) => _pieces[slot];

  /// Whether [slot] is one of the tray's slots.
  bool holds(int slot) => slot >= 0 && slot < _pieces.length;

  /// Whether [slot] was played and not refilled since.
  bool isUsed(int slot) => _used.contains(slot);

  /// Whether every slot was played.
  bool get isSpent => _used.length == _pieces.length;

  /// Marks [slot] as played.
  void use(int slot) => _used.add(slot);

  /// Puts [piece] in [slot], which is then offered again.
  void refill(int slot, TPiece piece) {
    _pieces[slot] = piece;
    _used.remove(slot);
  }

  @override
  PieceTray<TPiece> clone() => PieceTray<TPiece>([
    for (final piece in _pieces) piece.clone(),
  ], used: _used);
}
