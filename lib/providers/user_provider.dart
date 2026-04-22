import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/core/services/sqflite_service.dart';

class UserProvider extends ChangeNotifier {
  String _userName = '';
  String _motivationQuote = '';
  File? _profileImage;

  // ── Public getters ────────────────────────────────────────────────────────
  String get userName => _userName;
  String get motivationQuote => _motivationQuote;
  File? get profileImage => _profileImage;

  // ── Load ──────────────────────────────────────────────────────────────────
  Future<void> loadUser() async {
    _userName = PrefsService().getString(StorageKey.userName) ?? '';
    _motivationQuote =
        PrefsService().getString(StorageKey.motivationQuote) ?? '';

    final imagePath = PrefsService().getString(StorageKey.profileImagePath);
    if (imagePath != null && File(imagePath).existsSync()) {
      _profileImage = File(imagePath);
    } else {
      _profileImage = null;
    }
    notifyListeners();
  }

  // ── Save user details ─────────────────────────────────────────────────────
  Future<void> saveUser({required String name, required String quote}) async {
    _userName = name;
    _motivationQuote = quote;
    await PrefsService().setString(StorageKey.userName, name);
    await PrefsService().setString(StorageKey.motivationQuote, quote);
    notifyListeners();
  }

  // ── Update profile image ──────────────────────────────────────────────────
  Future<void> updateProfileImage(File image) async {
    // Delete old image file if it exists to save space
    if (_profileImage != null && await _profileImage!.exists()) {
      try {
        await _profileImage!.delete();
      } catch (e) {
        debugPrint('Error deleting old profile image: $e');
      }
    }

    _profileImage = image;
    await PrefsService().setString(StorageKey.profileImagePath, image.path);
    notifyListeners();
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await PrefsService().remove(StorageKey.userName);
    await PrefsService().remove(StorageKey.motivationQuote);
    await PrefsService().remove(StorageKey.profileImagePath);
    // Clear tasks first, then close the connection
    await SqfliteService().clearTasks();
    await SqfliteService().close();
    _userName = '';
    _motivationQuote = '';
    _profileImage = null;
    notifyListeners();
  }
}
