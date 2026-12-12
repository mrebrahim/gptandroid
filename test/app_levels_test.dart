import '../app/lib/levels.dart';
import 'package:smart_sort/smart_sort.dart';

void main() {
  final solver = PuzzleSolver(maxStates: 200000);
  for (var index = 0; index < levels.length; index++) {
    final board = levels[index];
    if (board.isSolved ||
        board.containers.where((tube) => tube.isEmpty).length != 2) {
      throw StateError('Puzzle ${index + 1} has an invalid starting layout.');
    }
    final result = solver.solve(board);
    if (!result.isSolved) {
      throw StateError(
          'Puzzle ${index + 1} could not be solved within the search limit.');
    }
  }
  print('All ${levels.length} app puzzles are solvable.');
}
