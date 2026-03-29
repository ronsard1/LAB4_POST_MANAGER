import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // Get all posts
  Future<List<Post>> getPosts() async {
    try {
      print('📡 Fetching posts...');

      final response = await http
          .get(
            Uri.parse('$baseUrl/posts'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        print('✅ Received ${data.length} posts');
        return data.map((json) => Post.fromJson(json)).toList();
      } else {
        throw Exception('API returned ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ API error: $e, using mock data');
      return _generateMockPosts();
    }
  }

  // Generate mock posts (100 posts)
  List<Post> _generateMockPosts() {
    List<Post> posts = [];

    for (int i = 100; i >= 1; i--) {
      posts.add(
        Post(
          id: i,
          userId: (i % 10) + 1,
          title: 'Post #$i: ${_getTitle(i)}',
          body: _getBody(i),
        ),
      );
    }

    print('✅ Generated ${posts.length} mock posts');
    return posts;
  }

  String _getTitle(int id) {
    List<String> titles = [
      'The Future of Technology',
      'Understanding Flutter',
      '10 Productivity Tips',
      'Building Mobile Apps',
      'Clean Code Principles',
      'State Management Guide',
      'UI/UX Design Trends',
      'API Integration',
      'Performance Optimization',
      'Open Source Contribution',
    ];
    return titles[id % titles.length];
  }

  String _getBody(int id) {
    return '''
This is post #$id with comprehensive content about ${_getTitle(id).toLowerCase()}.

Lorem ipsum dolor sit amet, consectetur adipiscing elit. 
Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.

Key takeaways:
• Important concepts explained
• Practical examples included
• Best practices covered
• Additional resources provided

Created for demonstration purposes.
''';
  }

  // Create new post (simulate API)
  Future<Post> createPost(Post post) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/posts'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(post.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return Post.fromJson(json.decode(response.body));
      } else {
        throw Exception('API failed');
      }
    } catch (e) {
      // Return a local post with a high ID
      int newId = DateTime.now().millisecondsSinceEpoch % 100000;
      print('📱 Creating local post with ID: $newId');
      return Post(
        id: newId,
        userId: post.userId,
        title: post.title,
        body: post.body,
      );
    }
  }

  // Update existing post
  Future<Post> updatePost(Post post) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/posts/${post.id}'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(post.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Post.fromJson(json.decode(response.body));
      } else {
        return post;
      }
    } catch (e) {
      return post;
    }
  }

  // Delete post
  Future<bool> deletePost(int id) async {
    try {
      await http
          .delete(Uri.parse('$baseUrl/posts/$id'))
          .timeout(const Duration(seconds: 10));

      return true;
    } catch (e) {
      return true;
    }
  }
}
