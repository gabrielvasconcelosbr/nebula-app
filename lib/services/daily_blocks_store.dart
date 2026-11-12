import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/trails_data.dart';
import '../models/trail.dart';
import 'auth_service.dart';
import 'daily_plan.dart';
import 'trail_progress_store.dart';
import 'xp_level.dart';

class DailyBlocksStore extends ChangeNotifier {
  DailyBlocksStore._();

  static final DailyBlocksStore instance = DailyBlocksStore._();

  static const int _maxActiveDays = 90;

  @visibleForTesting
  String? uidOverride;

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  Map<String, bool> _answers = {};
  String _answersDay = '';
  Set<String> _activeDays = {};
  int _totalXp = 0;
  int _bestStreak = 0;
  String? _loadedUid;
  Future<void>? _loading;

  String get _uid => uidOverride ?? AuthService.currentUser?.uid ?? 'guest';

  static String _keyFor(String uid) => 'daily_blocks_$uid';

  DateTime get now => clock();

  Map<String, bool> get todayAnswers {
    if (_answersDay != dayKey(now)) return const <String, bool>{};
    return Map<String, bool>.unmodifiable(_answers);
  }

  int get streak => computeStreak(_activeDays, now);

  int get bestStreak => max(_bestStreak, streak);

  int get totalXp => _totalXp;

  LevelProgress get level => levelFor(_totalXp);

  bool isActiveDay(DateTime day) => _activeDays.contains(dayKey(day));

  DailyPlan planFor({
    required Iterable<Trail> activeTrails,
    required int dailyMinutes,
  }) {
    return buildDailyPlan(
      date: now,
      activeTrails: activeTrails,
      dailyMinutes: dailyMinutes,
      answers: todayAnswers,
    );
  }

  DailyPlan currentPlan(int dailyMinutes) {
    final progress = TrailProgressStore.instance;
    final active = trails.where(
      (trail) => progress.isStarted(trail.id) && !progress.isCompleted(trail),
    );

    return planFor(activeTrails: active, dailyMinutes: dailyMinutes);
  }

  Future<void> ensureLoaded() {
    final uid = _uid;

    if (uid == _loadedUid) return _loading ?? Future<void>.value();

    _loadedUid = uid;
    return _loading = _load(uid);
  }

  Future<void> _load(String uid) async {
    final prefs = await SharedPreferences.getInstance();

    if (_loadedUid != uid) return;

    _answers = {};
    _answersDay = '';
    _activeDays = {};
    _totalXp = 0;
    _bestStreak = 0;

    final raw = prefs.getString(_keyFor(uid));

    if (raw != null) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        final answers = json['answers'] as Map<String, dynamic>;

        _answersDay = json['day'] as String;
        _answers = answers.map((key, value) => MapEntry(key, value as bool));
        _activeDays = (json['active'] as List<dynamic>).cast<String>().toSet();

        final xp = json['xp'];
        final best = json['best'];
        final correct = _answers.values.where((value) => value).length;

        _totalXp = xp is num ? xp.toInt() : correct * xpPerCorrect;
        _bestStreak = max(best is num ? best.toInt() : 0, longestStreak(_activeDays));
      } catch (_) {
        _answers = {};
        _answersDay = '';
        _activeDays = {};
        _totalXp = 0;
        _bestStreak = 0;
      }
    }

    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final days = _activeDays.toList()..sort();
    final kept = days.length > _maxActiveDays
        ? days.sublist(days.length - _maxActiveDays)
        : days;

    final encoded = jsonEncode({
      'day': _answersDay,
      'answers': _answers,
      'active': kept,
      'xp': _totalXp,
      'best': _bestStreak,
    });

    await prefs.setString(_keyFor(_uid), encoded);
  }

  Future<void> recordAnswer(
    String exerciseId,
    bool correct, {
    bool completesBlock = false,
  }) async {
    await ensureLoaded();

    final today = dayKey(now);

    if (_answersDay != today) {
      _answersDay = today;
      _answers = {};
    }

    if (_answers.containsKey(exerciseId)) return;

    _answers = {..._answers, exerciseId: correct};

    if (correct) _totalXp += xpPerCorrect;

    if (completesBlock) {
      _activeDays = {..._activeDays, today};
      _bestStreak = max(_bestStreak, computeStreak(_activeDays, now));
    }

    notifyListeners();

    await _persist();
  }

  Future<void> deleteLocalData(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(uid));

    if (_loadedUid == uid) reset();
  }

  void reset() {
    _answers = {};
    _answersDay = '';
    _activeDays = {};
    _totalXp = 0;
    _bestStreak = 0;
    _loadedUid = null;
    _loading = null;
    notifyListeners();
  }
}
