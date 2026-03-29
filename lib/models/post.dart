class Post {
  final int? id;
  final int userId;
  final String title;
  final String body;

  Post({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  // Convert Post object to JSON
  Map<String, dynamic> toJson() {
    return {'userId': userId, 'title': title, 'body': body};
  }

  // Create Post object from JSON with better type handling
  factory Post.fromJson(Map<String, dynamic> json) {
    print('🔨 Creating Post from JSON: $json');

    final post = Post(
      id: json['id'] as int?,
      userId: json['userId'] is int
          ? json['userId'] as int
          : int.tryParse(json['userId'].toString()) ?? 1,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
    );

    print('✅ Created Post: ID=${post.id}, Title=${post.title}');
    return post;
  }
}
