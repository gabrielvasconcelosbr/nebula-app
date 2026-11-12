import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/soft_skill.dart';
import 'auth_service.dart';

class SoftSkillStore extends ChangeNotifier {
  SoftSkillStore._();

  static final SoftSkillStore instance = SoftSkillStore._();

  @visibleForTesting
  String? uidOverride;

  Set<String> _favorites = {};
  Set<String> _started = {};
  Set<String> _done = {};
  String? _loadedUid;
  Future<void>? _loading;

  String get _uid => uidOverride ?? AuthService.currentUser?.uid ?? 'guest';

  static String _favoritesKey(String uid) => 'softskills_favorites_$uid';

  static String _progressKey(String uid) => 'softskills_progress_$uid';

  bool isFavorite(String id) => _favorites.contains(id);

  bool isStarted(String skillId) => _started.contains(skillId);

  bool isModuleDone(String moduleId) => _done.contains(moduleId);

  int doneCount(SoftSkill skill) {
    return skill.modules.where((module) => _done.contains(module.id)).length;
  }

  double progress(SoftSkill skill) {
    if (skill.modules.isEmpty) return 0;
    return doneCount(skill) / skill.modules.length;
  }

  bool isCompleted(SoftSkill skill) {
    return skill.modules.isNotEmpty && doneCount(skill) == skill.modules.length;
  }

  List<SoftSkill> inProgress(Iterable<SoftSkill> all) {
    return all
        .where((skill) => _started.contains(skill.id) && !isCompleted(skill))
        .toList();
  }

  List<SoftSkill> completed(Iterable<SoftSkill> all) {
    return all.where(isCompleted).toList();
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

    _favorites = (prefs.getStringList(_favoritesKey(uid)) ?? const <String>[]).toSet();
    _started = {};
    _done = {};

    final raw = prefs.getString(_progressKey(uid));

    if (raw != null) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        _started = (json['started'] as List<dynamic>).cast<String>().toSet();
        _done = (json['done'] as List<dynamic>).cast<String>().toSet();
      } catch (_) {
        _started = {};
        _done = {};
      }
    }

    notifyListeners();
  }

  Future<void> _persistFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey(_uid), _favorites.toList());
  }

  Future<void> _persistProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode({
      'started': _started.toList(),
      'done': _done.toList(),
    });

    await prefs.setString(_progressKey(_uid), encoded);
  }

  Future<void> toggleFavorite(String id) async {
    await ensureLoaded();

    _favorites = _favorites.contains(id)
        ? (Set<String>.of(_favorites)..remove(id))
        : {..._favorites, id};
    notifyListeners();

    await _persistFavorites();
  }

  Future<void> start(String skillId) async {
    await ensureLoaded();

    if (_started.contains(skillId)) return;

    _started = {..._started, skillId};
    notifyListeners();

    await _persistProgress();
  }

  Future<void> setModuleDone(
    SoftSkill skill,
    SoftSkillModule module,
    bool done,
  ) async {
    await ensureLoaded();

    _started = {..._started, skill.id};
    _done = done
        ? {..._done, module.id}
        : (Set<String>.of(_done)..remove(module.id));
    notifyListeners();

    await _persistProgress();
  }

  Future<void> deleteLocalData(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favoritesKey(uid));
    await prefs.remove(_progressKey(uid));

    if (_loadedUid == uid) reset();
  }

  void reset() {
    _favorites = {};
    _started = {};
    _done = {};
    _loadedUid = null;
    _loading = null;
    notifyListeners();
  }
}