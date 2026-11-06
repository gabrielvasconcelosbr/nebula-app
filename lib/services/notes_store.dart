import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';
import 'auth_service.dart';

class NotesStore extends ChangeNotifier {
  NotesStore._();

  static final NotesStore instance = NotesStore._();

  List<Note> _notes = [];
  String? _loadedUid;

  List<Note> get notes => List.unmodifiable(_notes);

  String get _uid => AuthService.currentUser?.uid ?? 'guest';

  static String _keyFor(String uid) => 'notes_$uid';

  static Note create(String text) {
    final now = DateTime.now();

    return Note(
      id: now.microsecondsSinceEpoch.toString(),
      text: text,
      createdAt: now,
      updatedAt: now,
    );
  }

  List<Note> _decode(String? raw) {
    if (raw == null) return [];

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => Note.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  void _sort() {
    _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_notes.map((note) => note.toJson()).toList());
    await prefs.setString(_keyFor(_uid), encoded);
  }

  Future<void> ensureLoaded() async {
    final uid = _uid;
    if (uid == _loadedUid) return;

    _loadedUid = uid;

    final prefs = await SharedPreferences.getInstance();
    _notes = _decode(prefs.getString(_keyFor(uid)));
    _sort();
    notifyListeners();
  }

  Future<void> save(Note note) async {
    final updated = List<Note>.of(_notes);
    final index = updated.indexWhere((item) => item.id == note.id);

    if (index >= 0) {
      updated[index] = note;
    } else {
      updated.add(note);
    }

    _notes = updated;
    _sort();
    notifyListeners();

    await _persist();
  }

  Future<void> delete(String id) async {
    _notes = _notes.where((note) => note.id != id).toList();
    notifyListeners();

    await _persist();
  }

  Future<void> deleteLocalData(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(uid));

    if (_loadedUid == uid) reset();
  }

  void reset() {
    _notes = [];
    _loadedUid = null;
    notifyListeners();
  }
}