# Smart Sort

Smart Sort is an offline-first ball sorting game. This repository contains a
pure Dart puzzle engine and an **early playable Android build** with five
solver-validated puzzles. It is not yet the full product described in the PRD.

## Requirements

- Dart SDK 3.6 or newer (below Dart 4)
- Flutter stable for the `app/` project and an Android SDK for local APK builds

## Run checks

```sh
dart pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze --fatal-infos
dart run test/engine_test.dart
```

GitHub Actions runs the same checks on pushes and pull requests. There are no
external package dependencies in the engine foundation.

`codemagic.yaml` exposes **engine-checks** and **Smart Sort Android APK** in
Codemagic. Select the Android APK workflow to build an installable debug APK.
Download `app-debug.apk` from the build artifacts. The GitHub Actions **Android
APK** workflow also uploads the same artifact on pushes to `main`.

The Android platform scaffold is generated during CI with `flutter create`
until the native project is committed. To build locally:

```sh
cd app
flutter create --platforms=android --project-name=smart_sort_app .
flutter pub get
flutter test
flutter build apk --debug
```

The output is `app/build/app/outputs/flutter-apk/app-debug.apk` from the
repository root. This debug APK is for installing and trying the game; it is
not a signed release for a store.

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
2. Add Flame rendering, polished animations, and navigation.
3. Add local persistence, progression, economy, localization, and accessibility.
4. Add privacy-gated advertising and purchases after the offline game works.

The attached product requirements document is the product specification. The
current early build has no save data, boosters, monetization, or iOS build.
