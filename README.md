# Trace

A minimalistic Android puzzle game built with Flutter. Draw one continuous path through every cell on the grid — no revisits, no diagonals.

## Run

```bash
flutter pub get
flutter run
```

Target a connected Android device or emulator.

## Play

- **Campaign:** 40 levels in four worlds. Complete a level to unlock the next one.
- **Daily puzzle:** a seeded 5×5 or 6×6 board for the local calendar date.
- **Stars:** 3 for a clean solve, 2 for up to 4 undos or backtracks, otherwise 1.
- Progress, settings, and daily history stay on the device.

Tap or drag from the start cell. Dragging back onto the previous cell backtracks one step.

## How levels are defined

Levels live in `lib/data/levels.dart`. Each `Level` specifies:

- `rows` / `cols` — grid size
- `start` — `GridPos(row, col)` where the path must begin
- `blocked` — optional list of impassable cells

```dart
Level(
  id: 11,
  rows: 5,
  cols: 5,
  start: GridPos(4, 4),
  blocked: [GridPos(1, 3)],
)
```

Add a new entry to `kLevels`, extend the matching world in `lib/data/worlds.dart`, and keep `tool/verify_levels.py` in sync with the campaign length.

Verify every campaign board is solvable:

```bash
python3 tool/verify_levels.py
```

## Win detection

A level is won when:

1. The path length equals the number of playable cells (`rows × cols − blocked`).
2. Every playable cell appears exactly once in the path.

Moves are rejected if they leave the grid, enter a blocked cell, step non-adjacently, or revisit a cell.

## Project structure

- `lib/models/` — `Level`, `GridPos`, `GameState`
- `lib/providers/` — Riverpod game, progress, settings, and daily state
- `lib/data/` — campaign levels, worlds, daily generator
- `lib/widgets/trace_painter.dart` — grid and path rendering
- `lib/screens/` — home, game, levels, settings, stats, about
- `tool/verify_levels.py` — Hamiltonian-path check for campaign boards

## Tests

```bash
flutter test
flutter analyze
```
