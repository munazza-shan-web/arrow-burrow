# Arrow Burrow

A Flutter puzzle game with 12 levels. Tap arrows to launch them through clear paths. Rocks and other arrows block a launch. Each remaining arrow that shares an edge with a square crossed by the launch rotates 90° clockwise once per launch. Your goal is to clear the board.

Use **Undo** to go back one move, **Restart** to reset the board, and **Hint** to show a move that can still lead to a solution. The **Levels** menu lets you try any puzzle. Completion marks last for the current session.

## Run on Windows

1. Extract the ZIP and open PowerShell in the `arrow_burrow` folder containing `pubspec.yaml`.
2. With Flutter on your PATH, run:

   ```powershell
   flutter doctor
   flutter pub get
   flutter run -d chrome
   ```

   To run on an Android emulator or a USB-connected phone with debugging enabled, start the emulator or connect the phone, then run `flutter devices` and `flutter run -d DEVICE_ID` with its listed ID.

3. For a signed Android release, follow [the release guide](release/README.md) for publisher details, signing, and build commands.

The project includes Android, iOS, web, and Windows runners. An iOS build requires macOS and Xcode. A Windows desktop build requires the Visual Studio C++ desktop workload.

## Project files

| File | Purpose |
| --- | --- |
| `lib/main.dart` | Game screen, controls, and animation |
| `lib/puzzle.dart` | Move rules and hint solver |
| `lib/levels.dart` | Level layouts |
| `assets/logo.png` | Transparent title logo |
| `assets/app_icon.png` | 1024 × 1024 app icon source |
| `test/` | Puzzle and game interaction tests |

To run the tests, use `flutter test`.
