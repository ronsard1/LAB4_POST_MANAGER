import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../services/api_service.dart';
import '../models/post.dart';
import '../widgets/post_card.dart';
import 'add_edit_post_screen.dart';
import 'landing_screen.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final ApiService _apiService = ApiService();
  List<Post> _posts = [];
  bool _isLoading = true;
  String _errorMessage = '';
  int _nextId = 101; // Start from 101 for new posts

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final posts = await _apiService.getPosts();
      print('🎯 Posts received: ${posts.length}');

      // Sort posts by ID in descending order (newest first)
      posts.sort((a, b) => b.id!.compareTo(a.id!));

      // Update nextId based on highest ID
      if (posts.isNotEmpty) {
        int maxId = posts.map((p) => p.id!).reduce((a, b) => a > b ? a : b);
        _nextId = maxId + 1;
      }

      setState(() {
        _posts = posts;
        _isLoading = false;
      });

      if (posts.isNotEmpty) {
        print('✅ Newest post ID: ${posts[0].id}');
      }
    } catch (e) {
      print('❌ Error: $e');
      setState(() {
        _errorMessage = 'Failed to load posts. Using offline data.';
        _isLoading = false;
      });
      // Load mock data if API fails
      _loadMockData();
    }
  }

  void _loadMockData() {
    List<Post> mockPosts = [];
    for (int i = 100; i >= 1; i--) {
      mockPosts.add(
        Post(
          id: i,
          userId: (i % 10) + 1,
          title: 'Post #$i: ${_getMockTitle(i)}',
          body: _getMockBody(i),
        ),
      );
    }
    setState(() {
      _posts = mockPosts;
      _nextId = 101;
      _isLoading = false;
    });
  }

  String _getMockTitle(int id) {
    List<String> titles = [
      'The Future of Technology',
      'Understanding Flutter Development',
      '10 Tips for Better Productivity',
      'How to Build Great Mobile Apps',
      'The Art of Writing Clean Code',
      'Mastering State Management',
      'UI/UX Design Principles',
      'Getting Started with API Integration',
      'Best Practices for Mobile Development',
      'The Power of Open Source',
    ];
    return titles[id % titles.length];
  }

  String _getMockBody(int id) {
    return '''
This is post number $id with detailed content. 
Lorem ipsum dolor sit amet, consectetur adipiscing elit.
Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.

Key points:
• Important information about the topic
• Detailed explanations and examples
• Practical tips and tricks
• Resources for further learning
''';
  }

  // Add new post to the top of the list
  void _addNewPost(Post newPost) {
    setState(() {
      // Create a new post with next ID
      final postToAdd = Post(
        id: _nextId,
        userId: newPost.userId,
        title: newPost.title,
        body: newPost.body,
      );

      // Add at the beginning (index 0) to show newest first
      _posts.insert(0, postToAdd);
      _nextId++;
    });

    print('✅ New post added at top with ID: ${_nextId - 1}');
    print('📊 Total posts now: ${_posts.length}');

    Fluttertoast.showToast(
      msg: 'New post added at the top!',
      backgroundColor: Colors.green,
      textColor: Colors.white,
      gravity: ToastGravity.BOTTOM,
    );
  }

  // Update existing post
  void _updatePost(Post updatedPost) {
    setState(() {
      int index = _posts.indexWhere((p) => p.id == updatedPost.id);
      if (index != -1) {
        _posts[index] = updatedPost;
      }
    });

    Fluttertoast.showToast(
      msg: 'Post updated successfully!',
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  Future<void> _deletePost(Post post) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Delete Post'),
        content: Text('Are you sure you want to delete "${post.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final success = await _apiService.deletePost(post.id!);
                if (success) {
                  setState(() {
                    _posts.removeWhere((p) => p.id == post.id);
                  });
                  if (mounted) {
                    Fluttertoast.showToast(
                      msg: 'Post deleted successfully',
                      backgroundColor: Colors.green,
                      textColor: Colors.white,
                    );
                  }
                }
              } catch (e) {
                // Even if API fails, remove locally
                setState(() {
                  _posts.removeWhere((p) => p.id == post.id);
                });
                if (mounted) {
                  Fluttertoast.showToast(
                    msg: 'Post deleted locally',
                    backgroundColor: Colors.green,
                    textColor: Colors.white,
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LandingScreen()),
                (route) => false,
              );
              Fluttertoast.showToast(
                msg: 'Logged out successfully',
                backgroundColor: Colors.green,
                textColor: Colors.white,
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          'Posts Manager',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF667eea).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_posts.length}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF667eea),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchPosts,
            tooltip: 'Refresh',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              }
            },
            icon: const Icon(Icons.account_circle),
            tooltip: 'Account',
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'account',
                child: Row(
                  children: [
                    Icon(Icons.admin_panel_settings, size: 20),
                    SizedBox(width: 12),
                    Text('Admin Account'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF667eea),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text('Loading posts...'),
                ],
              ),
            )
          : _errorMessage.isNotEmpty && _posts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 20),
                  Text(
                    _errorMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _fetchPosts,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667eea),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : _posts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.article_outlined,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No posts available',
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tap + button to create your first post',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _fetchPosts,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667eea),
                    ),
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchPosts,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _posts.length,
                itemBuilder: (context, index) {
                  final post = _posts[index];
                  return PostCard(
                    post: post,
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AddEditPostScreen(post: post, isEditing: true),
                        ),
                      );
                      if (result != null && result is Post) {
                        _updatePost(result);
                      }
                    },
                    onDelete: () => _deletePost(post),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditPostScreen(isEditing: false),
            ),
          );

          // Handle new post creation
          if (result != null && result is Post) {
            // Add the new post at the top
            _addNewPost(result);
          }
        },
        backgroundColor: const Color(0xFF667eea),
        icon: const Icon(Icons.add),
        label: const Text('New Post'),
      ),
    );
  }
}
