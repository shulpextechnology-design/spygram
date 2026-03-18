import 'package:equatable/equatable.dart';

enum MediaType { image, video, carousel, unknown }

class InstagramMedia extends Equatable {
  final String id;
  final MediaType mediaType;
  final String? mediaUrl;
  final String? thumbnailUrl;
  final String? permalink;
  final String? caption;
  final int likeCount;
  final int commentsCount;
  final DateTime? timestamp;
  final String? username;
  final int? width;
  final int? height;

  const InstagramMedia({
    required this.id,
    required this.mediaType,
    this.mediaUrl,
    this.thumbnailUrl,
    this.permalink,
    this.caption,
    this.likeCount = 0,
    this.commentsCount = 0,
    this.timestamp,
    this.username,
    this.width,
    this.height,
  });

  factory InstagramMedia.fromJson(Map<String, dynamic> json) {
    MediaType type = MediaType.unknown;
    final mediaTypeStr = json['media_type']?.toString().toUpperCase() ?? '';
    if (mediaTypeStr == 'IMAGE') {
      type = MediaType.image;
    } else if (mediaTypeStr == 'VIDEO') {
      type = MediaType.video;
    } else if (mediaTypeStr == 'CAROUSEL_ALBUM') {
      type = MediaType.carousel;
    }

    return InstagramMedia(
      id: json['id']?.toString() ?? '',
      mediaType: type,
      mediaUrl: json['media_url']?.toString(),
      thumbnailUrl: json['thumbnail_url']?.toString(),
      permalink: json['permalink']?.toString(),
      caption: json['caption']?.toString(),
      likeCount: int.tryParse(json['like_count']?.toString() ?? '0') ?? 0,
      commentsCount: int.tryParse(json['comments_count']?.toString() ?? '0') ?? 0,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : null,
      username: json['username']?.toString(),
      width: int.tryParse(json['width']?.toString() ?? ''),
      height: int.tryParse(json['height']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'media_type': mediaType.name,
      'media_url': mediaUrl,
      'thumbnail_url': thumbnailUrl,
      'permalink': permalink,
      'caption': caption,
      'like_count': likeCount,
      'comments_count': commentsCount,
      'timestamp': timestamp?.toIso8601String(),
      'username': username,
      'width': width,
      'height': height,
    };
  }

  @override
  List<Object?> get props => [
        id,
        mediaType,
        mediaUrl,
        thumbnailUrl,
        permalink,
        caption,
        likeCount,
        commentsCount,
        timestamp,
        username,
      ];
}
