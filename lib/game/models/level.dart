import 'board.dart';

final class Level {
  Level({
    required this.id,
    required this.difficulty,
    required this.board,
    required this.threeStarMoves,
    required this.twoStarMoves,
  }) {
    if (id < 1 || threeStarMoves < 1 || twoStarMoves < threeStarMoves) {
      throw ArgumentError('Invalid level thresholds or ID.');
    }
    final counts = <String, int>{};
    for (final container in board.containers) {
      for (final color in container) {
        counts.update(color, (value) => value + 1, ifAbsent: () => 1);
      }
    }
    if (counts.isEmpty ||
        counts.values.any((count) => count != board.capacity) ||
        board.isSolved) {
      throw ArgumentError(
        'Level must have one full set per color and be unsorted.',
      );
    }
  }

  final int id;
  final String difficulty;
  final Board board;
  final int threeStarMoves;
  final int twoStarMoves;

  int starsFor(int moves) => moves <= threeStarMoves
      ? 3
      : moves <= twoStarMoves
          ? 2
          : 1;
}
