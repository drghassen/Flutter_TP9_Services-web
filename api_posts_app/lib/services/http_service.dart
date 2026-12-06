import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/post.dart';

/// Service responsible for REST API communication for [Post] resources.
class HttpService {
  static const String defaultPostsUrl =
      'https://jsonplaceholder.typicode.com/posts';

  final String postsURL;
  final http.Client _client;

  HttpService({
    this.postsURL = defaultPostsUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// Fetches all posts from [postsURL].
  Future<List<Post>> getPosts() async {
    final http.Response res = await _client.get(Uri.parse(postsURL));

    if (res.statusCode == 200) {
      final List<dynamic> body =
          jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      return body
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Unable to retrieve posts (HTTP ${res.statusCode})');
  }

  /// Creates a new post on [postsURL] with the provided [data] payload.
  Future<Post> storePost(Map<String, dynamic> data) async {
    final http.Response res = await _client.post(
      Uri.parse(postsURL),
      headers: const {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(data),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      final Map<String, dynamic> body =
          jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      return Post.fromJson(body);
    }

    throw Exception('Unable to create post (HTTP ${res.statusCode})');
  }
}
