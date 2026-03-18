import '../models/instagram_user.dart';
import '../models/instagram_media.dart';
import '../models/instagram_insights.dart';
import '../services/instagram_api_service.dart';

class ProfileRepository {
  final InstagramApiService _apiService;

  ProfileRepository(this._apiService);

  Future<InstagramUser> getProfile() async {
    return await _apiService.getUserProfile();
  }

  Future<List<InstagramMedia>> getMedia({int limit = 20}) async {
    return await _apiService.getUserMedia(limit: limit);
  }

  Future<InstagramInsights> getInsights(String mediaId) async {
    return await _apiService.getMediaInsights(mediaId);
  }
}
