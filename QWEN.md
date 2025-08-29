# Project Context for Qwen Code

## Project Overview

This is a Flutter project named "sudoku_solver". Based on the files analyzed, it's a basic multi-platform Flutter application that currently demonstrates platform detection (web vs. mobile) and simple state management. The project structure suggests it's intended to be expanded, with dedicated folders for models, screens, utils, and widgets.

The main application entry point is `lib/main.dart`, which initializes the `MyApp` widget defined in `lib/app.dart`. `MyApp` sets up the MaterialApp with a blue theme and uses `HomeScreen` as the initial screen.

The `HomeScreen` (`lib/screens/home_screen.dart`) features a counter that increments on button press and displays whether the app is running on Web or Mobile. It utilizes a custom AppBar widget (`lib/widgets/custom_app_bar.dart`) and navigates to a `DetailScreen` (`lib/screens/detail_screen.dart`), although the navigation logic isn't present in the current `home_screen.dart`.

Key technologies used are:
*   **Flutter:** The core framework for building natively compiled applications for mobile, web, and desktop from a single codebase.
*   **Dart:** The programming language used by Flutter.

## Building and Running

As this is a standard Flutter project, the typical Flutter commands are used:

*   **Get dependencies:** `flutter pub get`
*   **Run on a connected device/emulator:** `flutter run`
*   **Run for web:** `flutter run -d chrome` (requires Chrome)
*   **Build for deployment:** `flutter build`
*   **Run tests:** `flutter test` (No test files were analyzed yet, but this is the standard command)

Ensure you have the Flutter SDK installed and set up correctly.

## Development Conventions

Based on the files:
*   The project uses **Material Design** (`uses-material-design: true` in `pubspec.yaml`).
*   Code is organized under the `lib` directory with subdirectories for `models`, `screens`, `utils`, and `widgets`.
*   Widgets are built using standard Flutter practices (Stateless and Stateful widgets).
*   Custom widgets like `CustomAppBar` implement `PreferredSizeWidget` for use in `Scaffold.appBar`.
*   Platform-specific checks are done using `kIsWeb` from the `foundation` library.
*   The project uses `flutter_lints` for code analysis, suggesting a focus on code quality and consistency.