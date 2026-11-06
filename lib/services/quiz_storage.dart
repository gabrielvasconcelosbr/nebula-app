import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quiz_models.dart';
import 'auth_service.dart';

class QuizStorage {
  static String _keyFor(String uid) => 'quiz_result_$uid';

  static String get _key => _keyFor(AuthService.currentUser?.uid ?? 'guest');

  static Future<void> save(QuizResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(_key, jsonEncode(result.toJson()));
    if (!saved) throw Exception('Falha ao salvar o resultado do quiz');
  }

  static Future<QuizResult?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;

    try {
      return QuizResult.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<bool> hasResult() async {
    final result = await load();
    return result != null;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<void> clearFor(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(uid));
  }
}