import 'package:smart_sort/smart_sort.dart';

void check(bool condition, String description) {
  if (!condition) throw StateError(description);
}

void main() {
  final board = Board([
    ['red', 'blue'],
    ['blue', 'red'],
    <String>[],
  ], capacity: 2);
  check(board.canMove(0, 2), 'top ball can move to empty container');
  check(!board.canMove(0, 1), 'cannot stack mismatched colors');
  check(!board.canMove(2, 0), 'cannot move from empty source');
  check(!board.canMove(0, 0), 'cannot move into same container');
  check(!board.canMove(-1, 0), 'reject invalid index');
  final moved = board.move(const Move(0, 2));
  check(
    moved.containers[0].single == 'red' && moved.containers[2].single == 'blue',
    'move updates only source and target',
  );
  check(board.containers[0].length == 2, 'board remains immutable');
  check(!moved.canMove(1, 2), 'cannot stack red onto blue');

  final full = Board([
    ['red'],
    ['red', 'red'],
  ], capacity: 2);
  check(!full.canMove(0, 1), 'cannot move into full container');
  final complete = Board([
    ['red', 'red'],
    ['blue', 'blue'],
    [],
  ], capacity: 2);
  check(complete.isSolved, 'complete matching containers win');
  check(!Board([[], []], capacity: 2).isSolved, 'empty board does not win');
  check(
    !Board([
      ['red'],
      [],
    ], capacity: 2)
        .isSolved,
    'partial container does not win',
  );
  check(
    Board([
      ['red', 'blue'],
      ['blue', 'red'],
    ], capacity: 2)
        .isDeadlocked,
    'full mixed containers without a spare are deadlocked',
  );

  final session = GameSession.start(board);
  check(
    session.tryMove(const Move(0, 1)) == null,
    'invalid move leaves session unchanged',
  );
  final afterMove = session.tryMove(const Move(0, 2))!;
  check(
    afterMove.moveCount == 1 && afterMove.history.length == 1,
    'valid move records history and count',
  );
  final withExtra = afterMove.addExtraContainer()!;
  check(
    withExtra.board.length == 4 && withExtra.addExtraContainer() == null,
    'extra container can be used once',
  );
  final undone = withExtra.undo()!;
  check(
    undone.moveCount == 0 && undone.board.length == 4 && undone.freeUndoUsed,
    'undo restores board and retains extra container',
  );
  check(undone.restart().board.length == 3, 'restart resets attempt');

  final solver = PuzzleSolver(maxStates: 10000);
  final result = solver.solve(board);
  check(
    result.isSolved && !result.limitReached && result.moves!.isNotEmpty,
    'solver finds a solution',
  );
  var replay = board;
  for (final move in result.moves!) {
    check(
      replay.canMove(move.source, move.destination),
      'solution path contains legal moves',
    );
    replay = replay.move(move);
  }
  check(replay.isSolved, 'solution path wins');
  final hint = solver.hint(moved);
  check(
    hint != null && moved.canMove(hint.source, hint.destination),
    'hint is valid from current state',
  );
  final limited = const PuzzleSolver(maxStates: 1).solve(board);
  check(
    limited.limitReached && !limited.isSolved,
    'search budget reports unknown rather than unsolvable',
  );
  check(
    !solver
        .solve(
          Board([
            ['red', 'blue'],
            ['blue', 'red'],
          ], capacity: 2),
        )
        .isSolved,
    'solver rejects actual deadlock',
  );

  final level = Level(
    id: 1,
    difficulty: 'tutorial',
    board: board,
    threeStarMoves: result.moves!.length,
    twoStarMoves: result.moves!.length + 3,
  );
  check(
    level.starsFor(result.moves!.length) == 3 &&
        level.starsFor(result.moves!.length + 1) == 2 &&
        level.starsFor(result.moves!.length + 4) == 1,
    'star thresholds apply',
  );
  print('Engine tests passed.');
}
