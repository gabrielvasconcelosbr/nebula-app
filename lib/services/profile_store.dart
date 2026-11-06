import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class ProfileStore extends ChangeNotifier {
  ProfileStore._();

  static final ProfileStore instance = ProfileStore._();

  File? _photo;
  String? _loadedUid;

  File? get photo => _photo;

  String get name => AuthService.firstName;

  String get firstName => AuthService.firstName;

  String get _uid => AuthService.currentUser?.uid ?? 'guest';

  static String _photoKeyFor(String uid) => 'profile_photo_$uid';

  static String _setupKeyFor(String uid) => 'profile_setup_done_$uid';

  String get _photoKey => _photoKeyFor(_uid);

  String get _setupKey => _setupKeyFor(_uid);

  Future<File?> _readPhoto(SharedPreferences prefs) async {
    final fileName = prefs.getString(_photoKey);
    if (fileName == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');

    return await file.exists() ? file : null;
  }

  Future<void> _deleteCurrentPhoto(SharedPreferences prefs) async {
    final current = await _readPhoto(prefs);
    if (current != null) {
      await current.delete();
    }
  }

  Future<void> ensureLoaded() async {
    final uid = _uid;
    if (uid == _loadedUid) return;

    _loadedUid = uid;

    final prefs = await SharedPreferences.getInstance();
    _photo = await _readPhoto(prefs);
    notifyListeners();
  }

  Future<bool> isSetupDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_setupKey) ?? false;
  }

  Future<void> _applyPhoto(
    SharedPreferences prefs, {
    XFile? newPhoto,
    required bool remove,
  }) async {
    if (remove) {
      await _deleteCurrentPhoto(prefs);
      await prefs.remove(_photoKey);
      _photo = null;
    } else if (newPhoto != null) {
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'profile_${_uid}_${DateTime.now().millisecondsSinceEpoch}.png';

      await newPhoto.saveTo('${dir.path}/$fileName');
      await _deleteCurrentPhoto(prefs);
      await prefs.setString(_photoKey, fileName);

      _photo = File('${dir.path}/$fileName');
    }
  }

  Future<void> updatePhoto({XFile? newPhoto, bool remove = false}) async {
    final prefs = await SharedPreferences.getInstance();

    await _applyPhoto(prefs, newPhoto: newPhoto, remove: remove);

    _loadedUid = _uid;
    notifyListeners();
  }

  Future<void> save({
    required String name,
    XFile? newPhoto,
    bool removePhoto = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await AuthService.updateDisplayName(name);

    await _applyPhoto(prefs, newPhoto: newPhoto, remove: removePhoto);

    await prefs.setBool(_setupKey, true);

    _loadedUid = _uid;
    notifyListeners();
  }

  Future<void> deleteLocalData(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final fileName = prefs.getString(_photoKeyFor(uid));

    if (fileName != null) {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      if (await file.exists()) {
        await file.delete();
      }
    }

    await prefs.remove(_photoKeyFor(uid));
    await prefs.remove(_setupKeyFor(uid));

    if (_loadedUid == uid) reset();
  }

  void reset() {
    _photo = null;
    _loadedUid = null;
    notifyListeners();
  }
}