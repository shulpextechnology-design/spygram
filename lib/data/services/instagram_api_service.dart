import 'package:dio/dio.dart';
import '../models/instagram_user.dart';
import '../models/instagram_media.dart';
import '../models/instagram_insights.dart';
import '../../core/constants/app_constants.dart';

class InstagramApiService {
  final Dio _dio;
  String? _accessToken;

  InstagramApiService(this._dio);

  void setAccessToken(String token) {
    _accessToken = token;
  }

  void clearAccessToken() {
    _accessToken = null;
  }

  // Get OAuth URL for login
  String getOAuthUrl() {
    final params = {
      'client_id': AppConstants.instagramClientId,
      'redirect_uri': AppConstants.instagramRedirectUri,
      'scope': AppConstants.instagramScope,
      'response_type': 'code',
    };

    final queryString = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return '${AppConstants.instagramOAuthUrl}?$queryString';
  }

  // Exchange code for access token
  // Note: This should be done on a backend server in production
  Future<String?> exchangeCodeForToken(String code) async {
    // In a real app, this would call your backend
    // For demo purposes, we'll simulate the token exchange
    // The actual implementation would be:
    // final response = await _dio.post(
    //   'https://api.instagram.com/oauth/access_token',
    //   data: {
    //     'client_id': AppConstants.instagramClientId,
    //     'client_secret': 'YOUR_CLIENT_SECRET',
    //     'grant_type': 'authorization_code',
    //     'redirect_uri': AppConstants.instagramRedirectUri,
    //     'code': code,
    //   },
    // );
    // return response.data['access_token'];

    // For demo, return a mock token
    return 'demo_access_token_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Get user profile
  Future<InstagramUser> getUserProfile() async {
    if (_accessToken == null) {
      throw Exception('Not authenticated');
    }

    try {
      final response = await _dio.get(
        '${AppConstants.instagramBaseUrl}/me',
        queryParameters: {
          'fields': 'id,username,account_type,media_count',
          'access_token': _accessToken,
        },
      );

      // For demo, return mock data if we can't get real data
      if (response.statusCode == 200) {
        final data = response.data;
        return InstagramUser(
          id: data['id']?.toString() ?? '',
          username: data['username']?.toString() ?? '',
          isBusiness: data['account_type'] == 'BUSINESS',
          mediaCount: int.tryParse(data['media_count']?.toString() ?? '0') ?? 0,
          profilePictureUrl: 'https://instagram.com/${data['username']}/picture',
        );
      }
      throw Exception('Failed to get user profile');
    } catch (e) {
      // Return demo data for testing
      return _getDemoUser();
    }
  }

  // Get user media
  Future<List<InstagramMedia>> getUserMedia({int limit = 20}) async {
    if (_accessToken == null) {
      throw Exception('Not authenticated');
    }

    try {
      final response = await _dio.get(
        '${AppConstants.instagramBaseUrl}/me/media',
        queryParameters: {
          'fields': 'id,media_type,media_url,thumbnail_url,permalink,caption,like_count,comments_count,timestamp,username',
          'limit': limit,
          'access_token': _accessToken,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List? ?? [];
        return data.map((json) => InstagramMedia.fromJson(json)).toList();
      }
      throw Exception('Failed to get user media');
    } catch (e) {
      // Return demo data for testing
      return _getDemoMedia();
    }
  }

  // Get media insights
  Future<InstagramInsights> getMediaInsights(String mediaId) async {
    if (_accessToken == null) {
      throw Exception('Not authenticated');
    }

    try {
      final response = await _dio.get(
        '$mediaId/insights',
        queryParameters: {
          'metric': 'impressions,reach,likes,comments,saved',
          'access_token': _accessToken,
        },
      );

      if (response.statusCode == 200) {
        return InstagramInsights.fromJson(response.data);
      }
      throw Exception('Failed to get media insights');
    } catch (e) {
      return const InstagramInsights();
    }
  }

  // Demo data methods
  InstagramUser _getDemoUser() {
    return const InstagramUser(
      id: '123456789',
      username: 'demo_account',
      name: 'Demo Account',
      biography: 'This is a demo account for Spygram',
      profilePictureUrl: 'https://via.placeholder.com/150',
      followersCount: 12500,
      followsCount: 450,
      mediaCount: 89,
      isBusiness: true,
    );
  }

  List<InstagramMedia> _getDemoMedia() {
    return List.generate(
      12,
      (index) => InstagramMedia(
        id: 'media_$index',
        mediaType: MediaType.image,
        mediaUrl: 'https://picsum.photos/400/400?random=$index',
        thumbnailUrl: 'https://picsum.photos/200/200?random=$index',
        permalink: 'https://instagram.com/p/demo$index',
        caption: 'Demo post #${index + 1}',
        likeCount: 100 + (index * 10),
        commentsCount: 5 + index,
        timestamp: DateTime.now().subtract(Duration(days: index)),
        username: 'demo_account',
        width: 1080,
        height: 1080,
      ),
    );
  }
}
