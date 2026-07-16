import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class PostService {
  final String baseUrl = "http://10.0.2.2:5000/api/posts";

  // Get auth headers
  Future<Map<String, String>> _getHeaders() async {
    final token = await SessionManager.getToken();
    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token"
    };
  }

  // Get all posts
  Future<List<dynamic>> getAll() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse(baseUrl), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Create post
  Future<Map<String, dynamic>> create(String content, String? base64Image) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: headers,
        body: jsonEncode({
          "content": content,
          "postImage": base64Image
        }),
      );
      final data = jsonDecode(response.body);
      return {"success": response.statusCode == 201, "message": data['message']};
    } catch (e) {
      return {"success": false, "message": "Không thể đăng bài viết!"};
    }
  }

  // Toggle Like
  Future<Map<String, dynamic>> toggleLike(String postId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/$postId/like'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {"success": true, "likesCount": data['likesCount'], "isLiked": data['isLiked']};
      }
      return {"success": false};
    } catch (e) {
      return {"success": false};
    }
  }

  // Add Comment
  Future<Map<String, dynamic>> addComment(String postId, String text) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/$postId/comment'),
        headers: headers,
        body: jsonEncode({"text": text}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {"success": true, "comments": data['comments']};
      }
      return {"success": false, "message": "Bình luận thất bại!"};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối đến server!"};
    }
  }
}
