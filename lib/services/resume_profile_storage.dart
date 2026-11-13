import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/resume_profile.dart';
import 'auth_service.dart';

class ResumeProfileStorage {
  @visibleForTesting
  static String? uidOverride;

  static String get _uid => uidOverride ?? AuthService.currentUser?.uid ?? 'guest';

  static String _keyFor(String uid) => 'resume_profile_$uid';

  static Future<void> save(ResumeProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(_keyFor(_uid), jsonEncode(profile.toJson()));

    if (!saved) throw Exception('Falha ao salvar o perfil do currículo');
  }

  static Future<ResumeProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFor(_uid));

    if (raw == null) return null;

    try {
      return ResumeProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<bool> hasProfile() async => await load() != null;

  static Future<void> clearFor(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(uid));
  }
}
