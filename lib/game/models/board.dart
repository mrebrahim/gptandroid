/// A container lists balls from bottom to top.
final class Board {
  Board(Iterable<Iterable<String>> containers, {this.capacity = 4})
      : containers = List.unmodifiable(
          containers.map((container) => List<String>.unmodifiable(container)),
        ) {
    if (capacity < 1 || this.containers.isEmpty) {
      throw ArgumentError('A board needs containers and positive capacity.');
    }
    for (final container in this.containers) {
      if (container.length > capacity ||
          container.any((color) => color.isEmpty)) {
        throw ArgumentError('Invalid container contents.');
      }
    }
  }

  final List<List<String>> containers;
  final int capacity;

  int get length => containers.length;

  bool get isSolved {
    var occupied = 0;
    for (final container in containers) {
      if (container.isEmpty) continue;
      occupied++;
      if (container.length != capacity ||
          container.any((ball) => ball != container.first)) {
        return false;
      }
    }
    return occupied > 0;
  }

  bool canMove(int source, int destination) {
    if (source < 0 ||
        destination < 0 ||
        source >= length ||
        destination >= length ||
        source == destination) return false;
    final from = containers[source];
    final to = containers[destination];
    return from.isNotEmpty &&
        to.length < capacity &&
        (to.isEmpty || to.last == from.last);
  }

  Iterable<Move> get legalMoves sync* {
    for (var source = 0; source < length; source++) {
      for (var destination = 0; destination < length; destination++) {
        if (canMove(source, destination)) yield Move(source, destination);
      }
    }
  }

  bool get isDeadlocked => !isSolved && legalMoves.isEmpty;

  Board move(Move move) {
    if (!canMove(move.source, move.destination)) {
      throw ArgumentError('Illegal move: $move');
    }
    final next = containers.map((container) => [...container]).toList();
    next[move.destination].add(next[move.source].removeLast());
    return Board(next, capacity: capacity);
  }

  Board addEmptyContainer() =>
      Board([...containers, <String>[]], capacity: capacity);

  /// Container order does not affect whether two layouts are equivalent.
  String get canonicalKey {
    final parts = containers.map((container) => container.join(',')).toList()
      ..sort();
    return '$capacity:${parts.map((part) => '[$part]').join()}';
  }
}

final class Move {
  const Move(this.source, this.destination);
  final int source;
  final int destination;

  @override
  String toString() => '$source -> $destination';

  @override
  bool operator ==(Object other) =>
      other is Move &&
      source == other.source &&
      destination == other.destination;

  @override
  int get hashCode => Object.hash(source, destination);
}
