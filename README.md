# Smart Sort

Smart Sort is an offline-first ball sorting game. This repository currently
contains **Phase 1 foundation work**, beginning with a pure Dart puzzle engine.
It is not yet a playable Android or iOS app.

## Requirements

- Dart SDK 3.6 or newer (below Dart 4)

## Run checks

```sh
dart pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze --fatal-infos
dart run test/engine_test.dart
```

GitHub Actions runs the same checks on pushes and pull requests. There are no
external package dependencies in the engine foundation.

`codemagic.yaml` also exposes an **engine-checks** workflow in Codemagic. Select
that workflow after Codemagic detects the configuration file. It checks the
current Dart package; it does not produce an Android or iOS build yet.

## Engine conventions

- Container arrays store balls from bottom to top.
- `Board` is immutable. Invalid moves do not produce a new state.
- `PuzzleSolver` uses bounded breadth-first search and canonicalizes container
  order to reduce equivalent states. A reached search limit is reported as
  **unknown**, not as proof that a puzzle is unsolvable.
- `GameSession` records valid moves and supports undo, restart, and one extra
  container per attempt. Coin charging and persistence are future modules.

## Next implementation phases

1. Build a deterministic level generator and validate all 200 bundled levels.
2. Add Flutter and Flame rendering, responsive controls, and navigation.
3. Add local persistence, progression, economy, localization, and accessibility.
4. Add privacy-gated advertising and purchases after the offline game works.

The attached product requirements document is the product specification. No
Android or iOS build is available from this foundation commit.
