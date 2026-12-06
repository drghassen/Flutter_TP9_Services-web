/// Represents a blog post returned by the REST API.
class Post {
  final int? userId;
  final int? id;
  final String? title;
  final String? body;

  const Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  /// Creates a [Post] instance from a decoded JSON map.
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: int.tryParse(json['userId']?.toString() ?? ''),
      id: int.tryParse(json['id']?.toString() ?? ''),
      title: json['title']?.toString(),
      body: json['body']?.toString(),
    );
  }

  /// Serializes this [Post] into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'id': id,
      'title': title,
      'body': body,
    };
  }
}
