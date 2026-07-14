class WorldInfo {
  const WorldInfo({
    required this.title,
    required this.subtitle,
    required this.startLevel,
    required this.endLevel,
  });

  final String title;
  final String subtitle;
  final int startLevel;
  final int endLevel;

  int get levelCount => endLevel - startLevel + 1;
}

const List<WorldInfo> kWorlds = [
  WorldInfo(
    title: 'Basics',
    subtitle: 'Growing grids, first obstacles',
    startLevel: 1,
    endLevel: 10,
  ),
  WorldInfo(
    title: 'Obstacles',
    subtitle: '5×5 path puzzles',
    startLevel: 11,
    endLevel: 20,
  ),
  WorldInfo(
    title: 'Wide Grids',
    subtitle: '6×6 challenges',
    startLevel: 21,
    endLevel: 30,
  ),
  WorldInfo(
    title: 'Master',
    subtitle: '7×7 finales',
    startLevel: 31,
    endLevel: 40,
  ),
];

WorldInfo? worldForLevel(int levelId) {
  for (final world in kWorlds) {
    if (levelId >= world.startLevel && levelId <= world.endLevel) {
      return world;
    }
  }
  return null;
}