# Flutter: what gets hand-rolled

Check Flutter and package versions in `pubspec.lock` first. Source: the Flutter
documentation on state management and performance.

- `FutureBuilder` or `StreamBuilder`, or the app's own state library, instead of loading and error flags set with `setState`
- `ValueNotifier` with `ValueListenableBuilder` instead of a `StatefulWidget` that holds one value
- The app's one state-management approach, not a second one beside it
- `ListView.builder` for long lists instead of building every child
- `Theme.of(context)` and theme extensions instead of hard-coded colors and text styles
- `package:collection` and Dart 3 records and patterns instead of hand-written helpers
- `const` constructors wherever the widget allows
- Dead code: `dart analyze` warnings for unused code, then grep for callers
