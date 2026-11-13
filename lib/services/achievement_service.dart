import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement.dart';
import 'auth_service.dart';
import 'daily_blocks_store.dart';
import 'quiz_storage.dart';
import 'resume_profile_storage.dart';
import 'trail_progress_store.dart';

class AchievementService {
  static const List<Achievement> all = [
    Achievement(
      id: 'foco',
      title: 'Foco 100%',
      description: '3 dias seguidos estudando',
      imagePath: 'assets/img/achievement-foco.png',
      imageScale: 0.88,
    ),
    Achievement(
      id: 'explorador',
      title: 'Explorador',
      description: 'Iniciou 3 trilhas diferentes',
      imagePath: 'assets/img/achievement-explorador.png',
      imageScale: 1.25,
    ),
    Achievement(
      id: 'metas',
      title: 'Metas',
      description: 'Personalizou o plano de estudos',
      imagePath: 'assets/img/achievement-metas.png',
    ),
  ];

  static const int focusStreakDays = 3;
  static const int explorerTrails = 3;

  static String _seenKeyFor(String uid) => 'achievements_seen_$uid';

  static String get _uid => AuthService.currentUser?.uid ?? 'guest';

  static Set<String> idsFor({
    required bool hasProfile,
    required int startedTrails,
    required int bestStreak,
  }) {
    return {
      if (hasProfile) 'metas',
      if (startedTrails >= explorerTrails) 'explorador',
      if (bestStreak >= focusStreakDays) 'foco',
    };
  }

  static Future<Set<String>> unlockedIds() async {
    final hasProfile =
        await QuizStorage.hasResult() || await ResumeProfileStorage.hasProfile();

    await TrailProgressStore.instance.ensureLoaded();
    await DailyBlocksStore.instance.ensureLoaded();

    return idsFor(
      hasProfile: hasProfile,
      startedTrails: TrailProgressStore.instance.startedCount,
      bestStreak: DailyBlocksStore.instance.bestStreak,
    );
  }

  static Future<Set<String>> _seenIds(SharedPreferences prefs) async {
    final stored = prefs.getStringList(_seenKeyFor(_uid)) ?? const <String>[];
    return stored.toSet();
  }

  static Future<List<Achievement>> unseenUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = await _seenIds(prefs);
    final unlocked = await unlockedIds();

    return all
        .where((item) => unlocked.contains(item.id) && !seen.contains(item.id))
        .toList();
  }

  static Future<void> markSeen(Iterable<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final seen = await _seenIds(prefs);
    seen.addAll(ids);

    await prefs.setStringList(_seenKeyFor(_uid), seen.toList());
  }

  static Future<void> clearFor(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_seenKeyFor(uid));
  }
}
