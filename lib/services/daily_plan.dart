import 'dart:math';
import '../data/exercises_data.dart';
import '../models/exercise.dart';
import '../models/trail.dart';
import '../utils/stable_seed.dart';

const int maxDailyBlocks = 3;
const int minBlockSize = 3;
const int minDailyExercises = 3;
const int maxDailyExercises = 12;
const int secondsPerExercise = 100;
const int xpPerCorrect = 10;
const int defaultDailyMinutes = 60;
const double practiceShare = 0.25;
const int minPracticeMinutes = 5;
const int maxPracticeMinutes = 20;

String dayKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');

  return '$year-$month-$day';
}

int exercisesBudget(int dailyMinutes) {
  final practiceMinutes = min(
    maxPracticeMinutes,
    max(minPracticeMinutes, (dailyMinutes * practiceShare).round()),
  );

  return min(
    maxDailyExercises,
    max(minDailyExercises, (practiceMinutes * 60 / secondsPerExercise).round()),
  );
}

int minutesFor(int exerciseCount) {
  if (exerciseCount <= 0) return 0;
  return max(1, (exerciseCount * secondsPerExercise / 60).ceil());
}

String streakLabel(int streak) {
  if (streak <= 0) return 'Estude hoje para começar';
  if (streak == 1) return '1 dia seguido';
  return '$streak dias seguidos';
}

int longestStreak(Set<String> activeDays) {
  final days = activeDays.map(DateTime.tryParse).whereType<DateTime>().toList()
    ..sort();

  var longest = 0;
  var current = 0;
  DateTime? previous;

  for (final day in days) {
    final isNextDay = previous != null &&
        dayKey(DateTime(previous.year, previous.month, previous.day + 1)) == dayKey(day);

    current = isNextDay ? current + 1 : 1;
    longest = max(longest, current);
    previous = day;
  }

  return longest;
}

int computeStreak(Set<String> activeDays, DateTime today) {
  var cursor = DateTime(today.year, today.month, today.day);

  if (!activeDays.contains(dayKey(cursor))) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }

  var streak = 0;

  while (activeDays.contains(dayKey(cursor))) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }

  return streak;
}

List<DateTime> weekDays(DateTime today) {
  final start = DateTime(today.year, today.month, today.day - (today.weekday % 7));

  return List.generate(
    7,
    (i) => DateTime(start.year, start.month, start.day + i),
  );
}

class DailyBlock {
  final Trail trail;
  final List<Exercise> exercises;
  final Map<String, bool> answers;

  DailyBlock({
    required this.trail,
    required this.exercises,
    required this.answers,
  });

  int get total => exercises.length;

  int get answered => exercises.where(isAnswered).length;

  int get correct => exercises.where((e) => answers[e.id] == true).length;

  int get remaining => total - answered;

  int get xp => correct * xpPerCorrect;

  bool get isStarted => answered > 0;

  bool get isCompleted => total > 0 && answered == total;

  int get remainingMinutes => minutesFor(remaining);

  bool isAnswered(Exercise exercise) => answers.containsKey(exercise.id);
}

class DailyPlan {
  final List<DailyBlock> blocks;

  const DailyPlan(this.blocks);

  bool get isEmpty => blocks.isEmpty;

  int get totalExercises => blocks.fold(0, (sum, block) => sum + block.total);

  int get answeredExercises => blocks.fold(0, (sum, block) => sum + block.answered);

  int get totalMinutes => minutesFor(totalExercises);

  bool get isCompleted => blocks.isNotEmpty && blocks.every((block) => block.isCompleted);

  DailyBlock? get current {
    for (final block in blocks) {
      if (block.isStarted && !block.isCompleted) return block;
    }

    for (final block in blocks) {
      if (!block.isCompleted) return block;
    }

    return null;
  }

  List<DailyBlock> get others {
    final selected = current;
    return blocks.where((block) => block != selected).toList();
  }
}

DailyPlan buildDailyPlan({
  required DateTime date,
  required Iterable<Trail> activeTrails,
  required int dailyMinutes,
  required Map<String, bool> answers,
}) {
  final selected = activeTrails.take(maxDailyBlocks).toList();

  if (selected.isEmpty) return const DailyPlan([]);

  final total = exercisesBudget(dailyMinutes);
  final base = total ~/ selected.length;
  final remainder = total % selected.length;
  final today = dayKey(date);
  final blocks = <DailyBlock>[];

  for (int i = 0; i < selected.length; i++) {
    final trail = selected[i];
    final pool = exercisesForTrail(trail.id);

    if (pool.isEmpty) continue;

    final target = max(minBlockSize, base + (i < remainder ? 1 : 0));

    pool.shuffle(Random(stableSeed('$today:${trail.id}')));

    blocks.add(
      DailyBlock(
        trail: trail,
        exercises: pool.take(min(target, pool.length)).toList(),
        answers: answers,
      ),
    );
  }

  return DailyPlan(blocks);
}
