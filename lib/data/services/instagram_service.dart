import 'dart:convert';
import 'package:http/http.dart' as http;

class InstagramUser {
  final String username;
  final String? fullName;
  final String? biography;
  final String? profilePicUrl;
  final int followers;
  final int following;
  final int posts;
  final bool isPrivate;
  final bool isVerified;
  final String? externalUrl;
  final String? category;
  final String? errorMessage;

  InstagramUser({
    required this.username,
    this.fullName,
    this.biography,
    this.profilePicUrl,
    required this.followers,
    required this.following,
    required this.posts,
    required this.isPrivate,
    required this.isVerified,
    this.externalUrl,
    this.category,
    this.errorMessage,
  });

  bool get hasError => errorMessage != null;

  factory InstagramUser.fromJson(Map<String, dynamic> json) {
    return InstagramUser(
      username: json['username'] ?? '',
      fullName: json['fullName'],
      biography: json['biography'],
      profilePicUrl: json['profilePicUrl'],
      followers: json['followers'] ?? 0,
      following: json['following'] ?? 0,
      posts: json['posts'] ?? 0,
      isPrivate: json['isPrivate'] ?? false,
      isVerified: json['isVerified'] ?? false,
      externalUrl: json['externalUrl'],
      category: json['category'],
    );
  }

  factory InstagramUser.withError(String username, String error) {
    return InstagramUser(
      username: username,
      fullName: null,
      biography: null,
      profilePicUrl: null,
      followers: 0,
      following: 0,
      posts: 0,
      isPrivate: false,
      isVerified: false,
      externalUrl: null,
      category: null,
      errorMessage: error,
    );
  }
}

class InstagramService {
  // Apify Configuration - Replace with your own token
  // Get your token from: https://console.apify.com/account#/integrations
  static const String _apifyToken = 'YOUR_APIFY_TOKEN_HERE';

  // Task ID
  static const String _apifyTaskId = 'khaki_object~instagram-profile-scraper-task';

  static Future<InstagramUser> getUserProfile(String username) async {
    print('API: Starting for $username');

    try {
      final uri = Uri.parse('https://api.apify.com/v2/actor-tasks/$_apifyTaskId/run-sync-get-dataset-items?token=$_apifyToken');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'usernames': [username],
        }),
      ).timeout(const Duration(seconds: 90));

      print('API: Status=${response.statusCode}');

      // Handle both 200 and 201 - check if we got data or a run ID
      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = response.body;
        print('API: Response length=${body.length}');

        if (body.isEmpty) {
          // Empty body with 201 means run was started, need to get results from last run
          return await _getFromLastRun(username);
        }

        try {
          final data = json.decode(body);

          // Check if it's a list of items (actual data)
          if (data is List && data.isNotEmpty) {
            print('API: Got ${data.length} items directly');
            return _extractUserData(data[0], username);
          }

          // Check if it's a run object with datasetId
          if (data is Map) {
            // If it has items, parse them
            if (data['data'] != null) {
              final runData = data['data'];
              if (runData['items'] != null) {
                final items = runData['items'];
                if (items is List && items.isNotEmpty) {
                  return _extractUserData(items[0], username);
                }
              }
              // If has defaultDatasetId, get data from there
              if (runData['defaultDatasetId'] != null) {
                return await _getFromDataset(runData['defaultDatasetId'], username);
              }
            }

            // Check for error
            if (data['error'] != null) {
              return InstagramUser.withError(username, data['error'].toString());
            }
          }

          // If we get here, need to get from last run
          return await _getFromLastRun(username);

        } catch (e) {
          print('API: Parse error: $e');
          return await _getFromLastRun(username);
        }
      }

      return InstagramUser.withError(username, 'Server error: ${response.statusCode}');

    } catch (e) {
      print('API: Exception: $e');
      return InstagramUser.withError(username, 'Network error');
    }
  }

  static Future<InstagramUser> _getFromLastRun(String username) async {
    print('API: Getting from last run');

    try {
      // Get last run
      final runResponse = await http.get(
        Uri.parse('https://api.apify.com/v2/actor-tasks/$_apifyTaskId/runs/last?token=$_apifyToken&status=SUCCEEDED'),
      ).timeout(const Duration(seconds: 15));

      if (runResponse.statusCode == 200) {
        final runData = json.decode(runResponse.body);
        if (runData['data'] != null && runData['data']['defaultDatasetId'] != null) {
          final datasetId = runData['data']['defaultDatasetId'];
          return await _getFromDataset(datasetId, username);
        }
      }

      return InstagramUser.withError(username, 'Could not get data');
    } catch (e) {
      return InstagramUser.withError(username, 'Error getting data');
    }
  }

  static Future<InstagramUser> _getFromDataset(String datasetId, String username) async {
    print('API: Getting from dataset $datasetId');

    try {
      final dataResponse = await http.get(
        Uri.parse('https://api.apify.com/v2/datasets/$datasetId/items?token=$_apifyToken'),
      ).timeout(const Duration(seconds: 30));

      if (dataResponse.statusCode == 200) {
        final items = json.decode(dataResponse.body);
        if (items is List && items.isNotEmpty) {
          print('API: Got ${items.length} items from dataset');
          return _extractUserData(items[0], username);
        }
      }

      return InstagramUser.withError(username, 'No data found');
    } catch (e) {
      return InstagramUser.withError(username, 'Error fetching data');
    }
  }

  static InstagramUser _extractUserData(dynamic userData, String username) {
    return InstagramUser(
      username: userData['username'] ?? username,
      fullName: userData['fullName'] ?? userData['full_name'] ?? userData['name'],
      biography: userData['biography'] ?? userData['bio'],
      profilePicUrl: userData['profilePicUrl'] ??
                     userData['profile_pic_url'] ??
                     userData['profilePicUrlHD'] ??
                     userData['profile_pic_url_hd'],
      followers: _extractNumber(userData['followersCount'] ??
                               userData['followers_count'] ??
                               userData['followers']),
      following: _extractNumber(userData['followsCount'] ??
                                userData['follows_count'] ??
                                userData['follows']),
      posts: _extractNumber(userData['postsCount'] ??
                           userData['posts_count'] ??
                           userData['posts']),
      isPrivate: userData['isPrivate'] ?? userData['private'] ?? false,
      isVerified: userData['verified'] ?? false,
      externalUrl: userData['externalUrl'] ?? userData['external_url'],
      category: userData['category'] ?? (userData['isBusinessAccount'] == true ? 'Business' : null),
    );
  }

  static int _extractNumber(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value.replaceAll(',', '')) ?? 0;
    }
    return 0;
  }
}
