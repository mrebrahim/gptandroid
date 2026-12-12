import 'package:smart_sort/smart_sort.dart';

/// Small offline set for the first installable build.
final levels = <Board>[
  Board([
    ['red', 'blue', 'red', 'blue'],
    ['blue', 'red', 'blue', 'red'],
    [],
    [],
  ]),
  Board([
    ['red', 'blue', 'blue', 'red'],
    ['blue', 'red', 'red', 'blue'],
    [],
    [],
  ]),
  Board([
    ['red', 'blue', 'yellow', 'red'],
    ['yellow', 'red', 'blue', 'yellow'],
    ['blue', 'yellow', 'red', 'blue'],
    [],
    [],
  ]),
  Board([
    ['red', 'yellow', 'blue', 'yellow'],
    ['blue', 'red', 'yellow', 'blue'],
    ['yellow', 'blue', 'red', 'red'],
    [],
    [],
  ]),
  Board([
    ['red', 'blue', 'green', 'yellow'],
    ['green', 'yellow', 'red', 'blue'],
    ['yellow', 'red', 'blue', 'green'],
    ['blue', 'green', 'yellow', 'red'],
    [],
    [],
  ]),
];
