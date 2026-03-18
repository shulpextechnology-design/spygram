import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/instagram_user.dart';
import '../../core/constants/app_constants.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // Access Token
  Future<void> saveAccessToken(String token) async {
    await _prefs.setString(AppConstants.accessTokenKey, token);
  }

  String? getAccessToken() {
    return _prefs.getString(AppConstants.accessTokenKey);
  }

  Future<void> clearAccessToken() async {
    await _prefs.remove(AppConstants.accessTokenKey);
  }

  // User ID
  Future<void> saveUserId(String userId) async {
    await _prefs.setString(AppConstants.userIdKey, userId);
  }

  String? getUserId() {
    return _prefs.getString(AppConstants.userIdKey);
  }

  // User Data
  Future<void> saveUserData(InstagramUser user) async {
    await _prefs.setString(AppConstants.userDataKey, jsonEncode(user.toJson()));
  }

  InstagramUser? getUserData() {
    final data = _prefs.getString(AppConstants.userDataKey);
    if (data != null) {
      return InstagramUser.fromJson(jsonDecode(data));
    }
    return null;
  }

  Future<void> clearUserData() async {
    await _prefs.remove(AppConstants.userIdKey);
    await _prefs.remove(AppConstants.userDataKey);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _prefs.clear();
  }

  // Check if logged in
  bool isLoggedIn() {
    return getAccessToken() != null && getAccessToken()!.isNotEmpty;
  }
}
