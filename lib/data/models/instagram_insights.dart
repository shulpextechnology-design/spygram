import 'package:equatable/equatable.dart';

class InstagramInsights extends Equatable {
  final int impressions;
  final int reach;
  final int followerCount;
  final int followingCount;
  final int totalPosts;
  final int websiteClicks;
  final int emailClicks;
  final int phoneCallClicks;
  final int textClicks;
  final int profileViews;

  const InstagramInsights({
    this.impressions = 0,
    this.reach = 0,
    this.followerCount = 0,
    this.followingCount = 0,
    this.totalPosts = 0,
    this.websiteClicks = 0,
    this.emailClicks = 0,
    this.phoneCallClicks = 0,
    this.textClicks = 0,
    this.profileViews = 0,
  });

  factory InstagramInsights.fromJson(Map<String, dynamic> json) {
    return InstagramInsights(
      impressions: _extractValue(json, 'impressions'),
      reach: _extractValue(json, 'reach'),
      followerCount: _extractValue(json, 'follower_count'),
      followingCount: _extractValue(json, 'following_count'),
      totalPosts: _extractValue(json, 'total_posts'),
      websiteClicks: _extractValue(json, 'website_clicks'),
      emailClicks: _extractValue(json, 'email_clicks'),
      phoneCallClicks: _extractValue(json, 'phone_call_clicks'),
      textClicks: _extractValue(json, 'text_message_clicks'),
      profileViews: _extractValue(json, 'profile_views'),
    );
  }

  static int _extractValue(Map<String, dynamic> json, String key) {
    if (json[key] is int) {
      return json[key] as int;
    }
    return int.tryParse(json[key]?.toString() ?? '0') ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'impressions': impressions,
      'reach': reach,
      'follower_count': followerCount,
      'following_count': followingCount,
      'total_posts': totalPosts,
      'website_clicks': websiteClicks,
      'email_clicks': emailClicks,
      'phone_call_clicks': phoneCallClicks,
      'text_message_clicks': textClicks,
      'profile_views': profileViews,
    };
  }

  @override
  List<Object?> get props => [
        impressions,
        reach,
        followerCount,
        followingCount,
        totalPosts,
        websiteClicks,
        emailClicks,
        phoneCallClicks,
        textClicks,
        profileViews,
      ];
}
