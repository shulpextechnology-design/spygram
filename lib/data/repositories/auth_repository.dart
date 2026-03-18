import '../models/instagram_user.dart';
import '../services/instagram_api_service.dart';
import '../services/storage_service.dart';

class AuthRepository {
  final InstagramApiService _apiService;
  final StorageService _storageService;

  AuthRepository(this._apiService, this._storageService);

  String getOAuthUrl() {
    return _apiService.getOAuthUrl();
  }

  Future<bool> loginWithCode(String code) async {
    try {
      final token = await _apiService.exchangeCodeForToken(code);
      if (token != null) {
        await _storageService.saveAccessToken(token);
        _apiService.setAccessToken(token);

        // Get and save user data
        final user = await _apiService.getUserProfile();
        await _storageService.saveUserId(user.id);
        await _storageService.saveUserData(user);

        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> autoLogin() async {
    final token = _storageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      _apiService.setAccessToken(token);

      // Verify token is valid by fetching user profile
      try {
        final user = await _apiService.getUserProfile();
        await _storageService.saveUserData(user);
        return true;
      } catch (e) {
        // Token might be expired, clear storage
        await logout();
        return false;
      }
    }
    return false;
  }

  Future<void> logout() async {
    await _storageService.clearAccessToken();
    await _storageService.clearUserData();
    _apiService.clearAccessToken();
  }

  bool isLoggedIn() {
    return _storageService.isLoggedIn();
  }

  InstagramUser? getCachedUser() {
    return _storageService.getUserData();
  }
}
