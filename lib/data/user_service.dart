import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class UserService {
  final String baseUrl = "http://10.0.2.2:5000/api";

  // Get auth headers
  Future<Map<String, String>> _getHeaders() async {
    final token = await SessionManager.getToken();
    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token"
    };
  }

  // Get profile
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/user/profile'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update profile
  Future<Map<String, dynamic>> updateProfile(String username, String email) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/user/profile'),
        headers: headers,
        body: jsonEncode({
          "username": username,
          "email": email
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        // Cache new info in SharedPreferences
        await SessionManager.updateCachedProfile(username, email);
        return {"success": true, "message": data['message']};
      }
      return {"success": false, "message": data['message'] ?? "Cập nhật thất bại!"};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối đến server!"};
    }
  }

  // Complete origami
  Future<Map<String, dynamic>> completeOrigami(String origamiId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/user/complete/$origamiId'),
        headers: headers,
      );
      final data = jsonDecode(response.body);
      return {"success": response.statusCode == 200, "message": data['message'], "awarded": data['awarded'] ?? false};
    } catch (e) {
      return {"success": false, "message": "Không thể lưu tiến độ!"};
    }
  }

  // Kiểm tra mẫu Origami có bước mới so với lần user hoàn thành cuối
  Future<Map<String, dynamic>> checkNewSteps(String origamiId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/user/check-new-steps/$origamiId'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "isCompleted": data['isCompleted'] ?? false,
          "hasNewStep": data['hasNewStep'] ?? false,
          "currentStepCount": data['currentStepCount'] ?? 0,
          "completedStepCount": data['completedStepCount'] ?? 0,
        };
      }
      return {"isCompleted": false, "hasNewStep": false};
    } catch (e) {
      return {"isCompleted": false, "hasNewStep": false};
    }
  }

  // Upload photo to user gallery
  Future<Map<String, dynamic>> uploadToGallery(String base64Image) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/user/gallery'),
        headers: headers,
        body: jsonEncode({"photo": base64Image}),
      );
      final data = jsonDecode(response.body);
      return {"success": response.statusCode == 200, "message": data['message']};
    } catch (e) {
      return {"success": false, "message": "Không thể lưu ảnh vào thư viện!"};
    }
  }

  // Get Leaderboard (points and streak)
  Future<List<dynamic>> getLeaderboard() async {
    try {
      final headers = await _getHeaders();
      print("GET LEADERBOARD HEADER: $headers");
      final response = await http.get(Uri.parse('$baseUrl/users/leaderboard'), headers: headers);
      print("GET LEADERBOARD RESPONSE STATUS: ${response.statusCode}");
      print("GET LEADERBOARD RESPONSE BODY: ${response.body}");
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print("GET LEADERBOARD ERROR: $e");
      return [];
    }
  }

  // Update Avatar (base64 string)
  Future<Map<String, dynamic>> updateAvatar(String base64Image) async {
    try {
      final headers = await _getHeaders();
      print("UPDATE AVATAR URL: $baseUrl/user/avatar");
      final response = await http.put(
        Uri.parse('$baseUrl/user/avatar'),
        headers: headers,
        body: jsonEncode({"avatar": base64Image}),
      );
      print("UPDATE AVATAR RESPONSE STATUS: ${response.statusCode}");
      print("UPDATE AVATAR RESPONSE BODY: ${response.body}");
      final data = jsonDecode(response.body);
      return {"success": response.statusCode == 200, "message": data['message'], "avatar": data['avatar']};
    } catch (e) {
      print("UPDATE AVATAR ERROR: $e");
      return {"success": false, "message": "Không thể cập nhật ảnh đại diện! Chi tiết: $e"};
    }
  }

  // Admin: Get all users
  Future<List<dynamic>> getUsers() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/users'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Admin: Toggle Lock user
  Future<Map<String, dynamic>> toggleLock(String userId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/users/$userId/toggle-lock'),
        headers: headers,
      );
      final data = jsonDecode(response.body);
      return {"success": response.statusCode == 200, "message": data['message']};
    } catch (e) {
      return {"success": false, "message": "Không thể khoá/mở khoá người dùng!"};
    }
  }

  // Get notifications
  Future<List<dynamic>> getNotifications() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/notifications'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get unread notification count
  Future<int> getUnreadNotificationsCount() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/notifications/unread-count'), headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['unreadCount'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  // Mark all notifications as read
  Future<void> markNotificationsRead() async {
    try {
      final headers = await _getHeaders();
      await http.put(Uri.parse('$baseUrl/notifications/read-all'), headers: headers);
    } catch (e) {
      // Ignore error
    }
  }

  // Submit report for a post
  Future<Map<String, dynamic>> submitReport(String postId, List<String> reasons, String description) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/reports'),
        headers: headers,
        body: jsonEncode({
          "postId": postId,
          "reasons": reasons,
          "description": description
        }),
      );
      final data = jsonDecode(response.body);
      return {"success": response.statusCode == 201, "message": data['message']};
    } catch (e) {
      return {"success": false, "message": "Không thể gửi tố cáo lúc này!"};
    }
  }

  // Admin: Get all reports
  Future<List<dynamic>> getAdminReports() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/admin/reports'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Admin: Delete/dismiss a report
  Future<Map<String, dynamic>> deleteReport(String reportId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(Uri.parse('$baseUrl/admin/reports/$reportId'), headers: headers);
      final data = jsonDecode(response.body);
      return {"success": response.statusCode == 200, "message": data['message']};
    } catch (e) {
      return {"success": false, "message": "Không thể giải quyết tố cáo!"};
    }
  }

  // Get shop items list and user ownership data
  Future<Map<String, dynamic>> getShopData() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/shop/items'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  // Buy a shop item using points
  Future<Map<String, dynamic>> buyShopItem(String itemId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/shop/buy'),
        headers: headers,
        body: jsonEncode({"itemId": itemId}),
      );
      final data = jsonDecode(response.body);
      return {
        "success": response.statusCode == 200,
        "message": data['message'],
        "data": data
      };
    } catch (e) {
      return {"success": false, "message": "Giao dịch thất bại!"};
    }
  }

  // Activate owned shop item
  Future<Map<String, dynamic>> activateShopItem(String category, String itemId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/shop/activate'),
        headers: headers,
        body: jsonEncode({
          "category": category,
          "itemId": itemId
        }),
      );
      final data = jsonDecode(response.body);
      return {
        "success": response.statusCode == 200,
        "message": data['message'],
        "data": data
      };
    } catch (e) {
      return {"success": false, "message": "Kích hoạt thất bại!"};
    }
  }
}
