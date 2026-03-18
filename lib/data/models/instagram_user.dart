import 'package:equatable/equatable.dart';

class InstagramUser extends Equatable {
  final String id;
  final String username;
  final String? name;
  final String? profilePictureUrl;
  final String? biography;
  final int followersCount;
  final int followsCount;
  final int mediaCount;
  final bool isBusiness;

  const InstagramUser({
    required this.id,
    required this.username,
    this.name,
    this.profilePictureUrl,
    this.biography,
    this.followersCount = 0,
    this.followsCount = 0,
    this.mediaCount = 0,
    this.isBusiness = false,
  });

  factory InstagramUser.fromJson(Map<String, dynamic> json) {
    return InstagramUser(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      name: json['name']?.toString(),
      profilePictureUrl: json['profile_picture_url']?.toString(),
      biography: json['biography']?.toString(),
      followersCount: int.tryParse(json['followers_count']?.toString() ?? '0') ?? 0,
      followsCount: int.tryParse(json['follows_count']?.toString() ?? '0') ?? 0,
      mediaCount: int.tryParse(json['media_count']?.toString() ?? '0') ?? 0,
      isBusiness: json['is_business'] == true || json['account_type'] == 'BUSINESS',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'profile_picture_url': profilePictureUrl,
      'biography': biography,
      'followers_count': followersCount,
      'follows_count': followsCount,
      'media_count': mediaCount,
      'is_business': isBusiness,
    };
  }

  @override
  List<Object?> get props => [
        id,
        username,
        name,
        profilePictureUrl,
        biography,
        followersCount,
        followsCount,
        mediaCount,
        isBusiness,
      ];
}
