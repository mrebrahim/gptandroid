import 'dart:collection';

import '../models/board.dart';

final class SolveResult {
  const SolveResult(this.moves, this.exploredStates, this.limitReached);
  final List<Move>? moves;
  final int exploredStates;
  final bool limitReached;

  bool get isSolved => moves != null;
}

/// Bounded breadth-first search. A null solution with limitReached means unknown.
final class PuzzleSolver {
  const PuzzleSolver({this.maxStates = 200000});
  final int maxStates;

  SolveResult solve(Board start) {
    if (maxStates < 1) throw ArgumentError.value(maxStates, 'maxStates');
    if (start.isSolved) return const SolveResult([], 1, false);
    final queue = Queue<_Node>()..add(_Node(start, const []));
    final seen = <String>{start.canonicalKey};
    while (queue.isNotEmpty) {
      final node = queue.removeFirst();
      for (final move in node.board.legalMoves) {
        final next = node.board.move(move);
        if (!seen.add(next.canonicalKey)) continue;
        final path = [...node.path, move];
        if (next.isSolved)
          return SolveResult(List.unmodifiable(path), seen.length, false);
        if (seen.length >= maxStates)
          return SolveResult(null, seen.length, true);
        queue.add(_Node(next, path));
      }
    }
    return SolveResult(null, seen.length, false);
  }

  /// Recompute from the current layout so a hint never assumes the initial path.
  Move? hint(Board current) {
    final path = solve(current).moves;
    return path == null || path.isEmpty ? null : path.first;
  }
}

final class _Node {
  const _Node(this.board, this.path);
  final Board board;
  final List<Move> path;
}
