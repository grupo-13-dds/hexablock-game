import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_piece_source.dart';
import 'package:test/test.dart';

import '../../geometry/fake_square_grid.dart';

/// Returns 0, 1, 2, … in turn for each `max` it is asked for, so drawing
/// `max` times visits every outcome exactly once and the odds can be read
/// off exactly; the shape draws and the turn draws count apart. Its seed is
/// fixed.
final class _FakeEveryValue implements IRandomSource {
  final List<int> asked = [];
  final Map<int, int> _next = {};

  @override
  int get seed => 0;

  @override
  int get step => 0;

  @override
  IRandomSource at({required int seed, required int step}) => this;

  @override
  int nextInt(int max) {
    asked.add(max);
    final value = _next[max] ?? 0;
    _next[max] = value + 1;
    return value % max;
  }

  /// A scripted source is shared, not copied: a copy would restart the
  /// script the test is reading.
  @override
  IRandomSource clone() => this;
}

void main() {
  group('LinesPieceSource', () {
    test('should_deal_only_catalog_pieces_when_drawing_many_times', () {
      // Rule: LIN-03.
      // Arrange
      final source = LinesPieceSource(const HexGeometry());
      final random = SeededRandom(3);

      // Act
      final pieces = [for (var i = 0; i < 200; i++) source.next(random)];

      // Assert: six pieces, one per color, sizes 1 to 5
      expect(pieces.map((p) => p.fill).toSet(), {
        PieceColor.red,
        PieceColor.orange,
        PieceColor.yellow,
        PieceColor.green,
        PieceColor.blue,
        PieceColor.purple,
      });
      expect(
        pieces.map((p) => p.footprint.size),
        everyElement(inInclusiveRange(1, 5)),
      );
    });

    test('should_deal_the_same_pieces_when_the_seed_is_the_same', () {
      // Rule: LIN-11.
      // Arrange
      final first = LinesPieceSource(const HexGeometry());
      final second = LinesPieceSource(const HexGeometry());
      final randomA = SeededRandom(8);
      final randomB = SeededRandom(8);

      // Act
      final a = [
        for (var i = 0; i < 20; i++) first.next(randomA).footprint.cells,
      ];
      final b = [
        for (var i = 0; i < 20; i++) second.next(randomB).footprint.cells,
      ];

      // Assert: the same shapes in the same turns.
      expect(a, b);
    });

    test(
      'should_give_each_of_the_ten_shapes_one_chance_in_ten_when_each_outcome_is_drawn_once',
      () {
        // Rule: LIN-03.
        // Arrange
        final source = LinesPieceSource(const HexGeometry());
        final random = _FakeEveryValue();

        // Act: one draw for each of the ten possible shapes.
        final pieces = [for (var i = 0; i < 10; i++) source.next(random)];

        // Assert: each piece is a 1-in-10 shape pick and a 1-in-6 turn
        // pick, and the ten pieces have ten different shapes.
        expect(random.asked, [
          for (var i = 0; i < 10; i++) ...[10, 6],
        ]);
        expect(
          [for (final p in pieces) p.footprint.size],
          [1, 2, 3, 4, 5, 3, 3, 4, 4, 4],
        );
      },
    );

    test('should_lay_a_line_along_every_direction_when_drawing_many', () {
      // Rule: LIN-03.
      // Arrange
      final source = LinesPieceSource(const HexGeometry());
      final random = SeededRandom(5);

      // Act: the two cells of every line of 2, as a difference.
      final steps = {
        for (var i = 0; i < 600; i++)
          ...[source.next(random)].where((p) => p.footprint.size == 2).map((p) {
            final cells = p.footprint.cells.toList();
            return cells[1] - cells[0];
          }),
      };

      // Assert: the six turns of a line of 2 point six different ways.
      expect(steps, hasLength(6));
    });

    test('should_never_be_exhausted_when_it_has_dealt_many_pieces', () {
      // Rule: LIN-02.
      // Arrange
      final source = LinesPieceSource(const HexGeometry());
      final random = SeededRandom(4);

      // Act
      for (var i = 0; i < 50; i++) {
        source.next(random);
      }

      // Assert
      expect(source.isExhausted, isFalse);
    });

    test('should_deal_the_same_pieces_when_a_copy_draws_the_same_numbers', () {
      // Rule: LIN-11.
      // Arrange
      final source = LinesPieceSource(const HexGeometry());
      final copy = source.clone();
      final copyRandom = _FakeEveryValue();
      final sourceRandom = _FakeEveryValue();

      // Act: each side visits all ten shapes, in the same order.
      final fromCopy = [for (var i = 0; i < 10; i++) copy.next(copyRandom)];
      final fromSource = [
        for (var i = 0; i < 10; i++) source.next(sourceRandom),
      ];

      // Assert: a new object that walks the same catalog.
      expect(identical(copy, source), isFalse);
      expect(fromCopy, fromSource);
    });
  });

  group('LinesPieceSource on a square grid', () {
    test('should_build_its_pieces_from_the_square_grid_when_given_one', () {
      // Rule: LIN-03.
      // Arrange: the scripted generator visits every piece once.
      final source = LinesPieceSource(const FakeSquareGeometry());
      final random = _FakeEveryValue();

      // Act
      final pieces = [for (var i = 0; i < 10; i++) source.next(random)];

      // Assert: the same ten sizes, every cell a square coordinate.
      expect(
        [for (final p in pieces) p.footprint.size],
        [1, 2, 3, 4, 5, 3, 3, 4, 4, 4],
      );
      expect(
        pieces.expand((p) => p.footprint.cells),
        everyElement(isA<FakeSquareCoord>()),
      );
    });
  });
}
