enum Direction {
  up(-1, 0, 'up'),
  right(0, 1, 'right'),
  down(1, 0, 'down'),
  left(0, -1, 'left');

  const Direction(this.dr, this.dc, this.label);
  final int dr;
  final int dc;
  final String label;
}

typedef Board = Map<int, int>;

class Puzzle {
  Puzzle(this.name, this.rows)
    : assert(rows.every((row) => row.length == rows.length));

  final String name;
  final List<String> rows;
  int get size => rows.length;

  Board get initial => {
    for (var cell = 0; cell < size * size; cell++)
      if ('^>v<'.contains(symbol(cell))) cell: '^>v<'.indexOf(symbol(cell)),
  };

  String symbol(int cell) => rows[cell ~/ size][cell % size];

  int? neighbor(int cell, Direction direction) {
    final row = cell ~/ size + direction.dr;
    final column = cell % size + direction.dc;
    if (row < 0 || row >= size || column < 0 || column >= size) return null;
    return row * size + column;
  }

  List<int>? route(Board board, int cell) {
    final turns = board[cell];
    if (turns == null) return null;
    final direction = Direction.values[turns % 4];
    final path = <int>[];
    for (
      var next = neighbor(cell, direction);
      next != null;
      next = neighbor(next, direction)
    ) {
      if (board.containsKey(next) || symbol(next) == '#') return null;
      path.add(next);
    }
    return path;
  }

  Board? launch(Board board, int cell) {
    final path = route(board, cell);
    if (path == null) return null;
    final rotated = <int>{};
    for (final tile in path) {
      for (final direction in Direction.values) {
        final adjacent = neighbor(tile, direction);
        if (adjacent != null && board.containsKey(adjacent)) {
          rotated.add(adjacent);
        }
      }
    }
    return Map.of(board)
      ..remove(cell)
      ..updateAll((tile, turns) => rotated.contains(tile) ? turns + 1 : turns);
  }

  int? hint(Board board) {
    final deadEnds = <String>{};

    bool canClear(Board state) {
      if (state.isEmpty) return true;
      final cells = state.keys.toList()..sort();
      final key = cells.map((cell) => '$cell:${state[cell]! % 4}').join(',');
      if (!deadEnds.add(key)) return false;
      for (final cell in cells) {
        final next = launch(state, cell);
        if (next != null && canClear(next)) return true;
      }
      return false;
    }

    for (final cell in board.keys) {
      final next = launch(board, cell);
      if (next != null && canClear(next)) return cell;
    }
    return null;
  }
}
