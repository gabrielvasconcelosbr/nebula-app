import 'dart:math';

const int baseLevelCost = 100;
const int levelCostStep = 50;

int xpCostOfLevel(int level) => baseLevelCost + levelCostStep * (level - 1);

class LevelProgress {
  final int level;
  final int xpIntoLevel;
  final int levelCost;

  const LevelProgress({
    required this.level,
    required this.xpIntoLevel,
    required this.levelCost,
  });

  int get xpRemaining => levelCost - xpIntoLevel;

  double get fraction => levelCost == 0 ? 0 : xpIntoLevel / levelCost;
}

LevelProgress levelFor(int totalXp) {
  var level = 1;
  var remaining = max(0, totalXp);

  while (remaining >= xpCostOfLevel(level)) {
    remaining -= xpCostOfLevel(level);
    level++;
  }

  return LevelProgress(
    level: level,
    xpIntoLevel: remaining,
    levelCost: xpCostOfLevel(level),
  );
}
