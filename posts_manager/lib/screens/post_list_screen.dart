import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/post.dart';
import 'post_detail_screen.dart';
import 'post_form_screen.dart';

class PostListScreen extends StatefulWidget {
  @override
  _PostListScreenState createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  List<Post> _posts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final posts = await ApiService.fetchPosts();
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _refreshPosts() {
    _loadPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Posts Manager'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _refreshPosts),
        ],
      ),
      body: RefreshIndicator(onRefresh: _loadPosts, child: _buildBody()),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: _addPost,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red),
            SizedBox(height: 16),
            Text('Error: $_error'),
            SizedBox(height: 16),
            ElevatedButton(onPressed: _loadPosts, child: Text('Try Again')),
          ],
        ),
      );
    }

    if (_posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text('No posts found'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _addPost,
              child: Text('Create First Post'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(8),
      itemCount: _posts.length,
      itemBuilder: (context, index) {
        Post post = _posts[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          elevation: 2,
          child: ListTile(
            contentPadding: EdgeInsets.all(12),
            leading: CircleAvatar(
              backgroundColor: Colors.blue,
              child: Text(
                '${post.id}',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            title: Text(
              post.title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                post.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.visibility, color: Colors.blue),
                  onPressed: () => _viewPost(post.id!),
                ),
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => _editPost(post),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deletePost(post.id!),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _deletePost(int postId) async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Post'),
          content: Text('Are you sure you want to delete this post?'),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.pop(context, false),
            ),
            TextButton(
              child: Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    // Show loading indicator
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleting post...'),
        duration: Duration(seconds: 1),
      ),
    );

    // Delete the post
    await ApiService.deletePost(postId);

    if (!mounted) return;

    // remove post locally so user sees immediate result
    setState(() {
      _posts.removeWhere((post) => post.id == postId);
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Post deleted successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _viewPost(int postId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PostDetailScreen(postId: postId)),
    );
  }

  void _editPost(Post post) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PostFormScreen(post: post)),
    );

    if (result is Post) {
      if (!mounted) return;
      setState(() {
        final index = _posts.indexWhere((p) => p.id == result.id);
        if (index != -1) {
          _posts[index] = result;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Post updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _addPost() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PostFormScreen()),
    );

    if (result is Post) {
      if (!mounted) return;
      setState(() {
        _posts.insert(0, result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Post added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
