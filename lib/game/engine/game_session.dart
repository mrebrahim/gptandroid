import '../models/board.dart';

/// Immutable state for one level attempt. Persistence can serialize each update.
final class GameSession {
  GameSession._(
    this.initial,
    this.board,
    this.history,
    this.moveCount,
    this.freeUndoUsed,
    this.extraContainerUsed,
  );

  factory GameSession.start(Board board) =>
      GameSession._(board, board, const [], 0, false, false);

  final Board initial;
  final Board board;
  final List<Board> history;
  final int moveCount;
  final bool freeUndoUsed;
  final bool extraContainerUsed;

  GameSession? tryMove(Move move) {
    if (!board.canMove(move.source, move.destination)) return null;
    return GameSession._(
      initial,
      board.move(move),
      List.unmodifiable([...history, board]),
      moveCount + 1,
      freeUndoUsed,
      extraContainerUsed,
    );
  }

  GameSession? undo() {
    if (history.isEmpty) return null;
    return GameSession._(
      initial,
      history.last,
      List.unmodifiable(history.sublist(0, history.length - 1)),
      moveCount - 1,
      true,
      extraContainerUsed,
    );
  }

  GameSession? addExtraContainer() {
    if (extraContainerUsed || board.isSolved) return null;
    // Keep every undo snapshot in the same container space for this attempt.
    final expandedHistory = history.map(
      (snapshot) => snapshot.addEmptyContainer(),
    );
    return GameSession._(
      initial,
      board.addEmptyContainer(),
      List.unmodifiable(expandedHistory),
      moveCount,
      freeUndoUsed,
      true,
    );
  }

  GameSession restart() => GameSession.start(initial);
}
