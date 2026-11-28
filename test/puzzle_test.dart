import 'package:arrow_burrow/levels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final puzzle in levels) {
    test('${puzzle.name} can be solved by legal launches', () {
      var board = puzzle.initial;
      final moveCount = board.length;
      for (var i = 0; i < moveCount; i++) {
        final move = puzzle.hint(board);
        expect(move, isNotNull);
        final next = puzzle.launch(board, move!);
        expect(next, isNotNull);
        board = next!;
      }
      expect(board, isEmpty);
    });
  }

  test('launching beside an arrow rotates it into a rock', () {
    final puzzle = levels[1];
    final original = puzzle.initial;
    final after = puzzle.launch(original, 5)!;
    expect(after[2], 1);
    expect(puzzle.launch(after, 2), isNull);
    expect(puzzle.hint(after), isNull);
    expect(original[2], 0);
    expect(puzzle.hint(original), 2);
  });
}
