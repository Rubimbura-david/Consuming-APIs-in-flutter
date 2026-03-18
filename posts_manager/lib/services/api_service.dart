import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String postsEndpoint = '/posts';

  // 1. GET ALL POSTS - Fetch all posts
  static Future<List<Post>> fetchPosts() async {
    try {
      final url = Uri.parse('$baseUrl$postsEndpoint');
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Connection timeout. Please try again.');
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Post.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load posts: ${response.statusCode}');
      }
    } on TimeoutException catch (e) {
      throw Exception('Timeout: ${e.message}');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 2. GET SINGLE POST - Fetch one post by ID
  static Future<Post> fetchPostById(int id) async {
    try {
      final url = Uri.parse('$baseUrl$postsEndpoint/$id');
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Connection timeout. Please try again.');
        },
      );

      if (response.statusCode == 200) {
        return Post.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Post not found');
      } else {
        throw Exception('Failed to load post: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // 3. CREATE POST - Send new post to server
  static Future<Post> createPost(Post post) async {
    try {
      final url = Uri.parse('$baseUrl$postsEndpoint');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': post.title,
          'body': post.body,
          'userId': post.userId,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return Post.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create post: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating post: $e');
    }
  }

  // 4. UPDATE POST - Edit existing post
  static Future<Post> updatePost(Post post) async {
    try {
      final url = Uri.parse('$baseUrl$postsEndpoint/${post.id}');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': post.id,
          'title': post.title,
          'body': post.body,
          'userId': post.userId,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Post.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update post: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating post: $e');
    }
  }

  // 5. DELETE POST - Remove post
  static Future<void> deletePost(int id) async {
    try {
      final url = Uri.parse('$baseUrl$postsEndpoint/$id');
      final response = await http.delete(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete post: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting post: $e');
    }
  }
}