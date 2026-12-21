import 'models.dart';

class DramaComment {
  const DramaComment({
    required this.id,
    required this.user,
    required this.content,
    this.likes = '',
    this.rating = 0,
    this.time = 0,
  });

  final String id;
  final String user;
  final String content;
  final String likes;
  final int rating;
  final int time;

  factory DramaComment.fromJson(Map<String, dynamic> json) => DramaComment(
    id: json['id']?.toString() ?? '',
    user: json['user'] as String? ?? '',
    content: json['content'] as String? ?? '',
    likes: json['likes']?.toString() ?? '',
    rating: intValue(json['rating']),
    time: intValue(json['time']),
  );
}

class DramaComments {
  const DramaComments({this.items = const [], this.total = 0});

  final List<DramaComment> items;
  final int total;

  factory DramaComments.fromJson(Map<String, dynamic> json) => DramaComments(
    items: [
      for (final row in (json['items'] as List? ?? const []).whereType<Map>())
        DramaComment.fromJson(Map<String, dynamic>.from(row)),
    ],
    total: intValue(json['total']),
  );
}