import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trail.dart';
import 'auth_service.dart';
import 'current_trails.dart';

class TrailProgressStore extends ChangeNotifier {
  TrailProgressStore._();

  static final TrailProgressStore instance = TrailProgressStore._();

  @visibleForTesting
  String? uidOverride;

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  Set<String> _started = {};
  Set<String> _done = {};
  Map<String, int> _lastActivity = {};
  String? _loadedUid;
  Future<void>? _loading;

  String get _uid => uidOverride ?? AuthService.currentUser?.uid ?? 'guest';

  static String _keyFor(String uid) => 'trails_progress_$uid';

  int get startedCount => _started.length;

  bool isStarted(String trailId) => _started.contains(trailId);

  bool isLessonDone(String lessonId) => _done.contains(lessonId);

  int lastActivityOf(String trailId) => _lastActivity[trailId] ?? 0;

  int doneCount(Trail trail) {
    return trail.lessons.where((lesson) => _done.contains(lesson.id)).length;
  }

  double progress(Trail trail) {
    if (trail.lessons.isEmpty) return 0;
    return doneCount(trail) / trail.lessons.length;
  }

  bool isCompleted(Trail trail) {
    return trail.lessons.isNotEmpty && doneCount(trail) == trail.lessons.length;
  }

  List<Trail> inProgress(Iterable<Trail> all) {
    return currentTrails(
      all,
      isActive: (trail) => _started.contains(trail.id) && !isCompleted(trail),
      lastActivity: lastActivityOf,
    );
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

    final raw = prefs.getString(_keyFor(uid));

    _started = {};
    _done = {};
    _lastActivity = {};

    if (raw != null) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        final activity = json['activity'];

        _started = (json['started'] as List<dynamic>).cast<String>().toSet();
        _done = (json['done'] as List<dynamic>).cast<String>().toSet();
        _lastActivity = activity is Map<String, dynamic>
            ? activity.map((key, value) => MapEntry(key, (value as num).toInt()))
            : {};
      } catch (_) {
        _started = {};
        _done = {};
        _lastActivity = {};
      }
    }

    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode({
      'started': _started.toList(),
      'done': _done.toList(),
      'activity': _lastActivity,
    });

    await prefs.setString(_keyFor(_uid), encoded);
  }

  int get _stamp => clock().millisecondsSinceEpoch;

  Future<void> start(String trailId) async {
    await ensureLoaded();

    _started = {..._started, trailId};
    _lastActivity = {..._lastActivity, trailId: _stamp};
    notifyListeners();

    await _persist();
  }

  Future<void> setLessonDone(Trail trail, Lesson lesson, bool done) async {
    await ensureLoaded();

    _started = {..._started, trail.id};
    _lastActivity = {..._lastActivity, trail.id: _stamp};
    _done = done
        ? {..._done, lesson.id}
        : (Set<String>.of(_done)..remove(lesson.id));
    notifyListeners();

    await _persist();
  }

  /// Marca como concluídas as primeiras [count] aulas da trilha, de uma vez.
  /// Usado quando o perfil mostra que a pessoa já domina esse começo.
  Future<void> skipFirstLessons(Trail trail, int count) async {
    await ensureLoaded();

    final skipped = trail.lessons.take(count).map((lesson) => lesson.id);

    _started = {..._started, trail.id};
    _lastActivity = {..._lastActivity, trail.id: _stamp};
    _done = {..._done, ...skipped};
    notifyListeners();

    await _persist();
  }

  Future<void> deleteLocalData(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(uid));

    if (_loadedUid == uid) reset();
  }

  void reset() {
    _started = {};
    _done = {};
    _lastActivity = {};
    _loadedUid = null;
    _loading = null;
    notifyListeners();
  }
}
