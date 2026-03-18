class AppConstants {
  // Instagram API Configuration
  // Note: These should be replaced with your actual Instagram Graph API credentials
  static const String instagramClientId = 'YOUR_INSTAGRAM_CLIENT_ID';
  static const String instagramRedirectUri = 'spygram://oauth/callback';
  static const String instagramScope = 'user_profile,user_media';

  // API Endpoints
  static const String instagramBaseUrl = 'https://graph.instagram.com';
  static const String instagramOAuthUrl = 'https://api.instagram.com/oauth/authorize';

  // Storage Keys
  static const String accessTokenKey = 'instagram_access_token';
  static const String userIdKey = 'instagram_user_id';
  static const String userDataKey = 'instagram_user_data';

  // App Info
  static const String appName = 'Spygram';
  static const String appVersion = '1.0.0';
}
