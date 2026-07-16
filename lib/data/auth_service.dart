import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class AuthService {
  final String baseUrl = "http://10.0.2.2:5000/api";

  // 1. Hàm gọi API Đăng ký (Đã thêm username)
  Future<Map<String, dynamic>> register(String email, String password, String username) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email, 
          "password": password,
          "username": username
        }),
      ).timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        return {"success": true, "message": data['message']};
      } else {
        return {"success": false, "message": data['message'] ?? "Đăng ký thất bại!"};
      }
    } on TimeoutException catch (_) {
      return {"success": false, "message": "Kết nối quá hạn (Timeout)! Kiểm tra mạng máy ảo."};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối đến server backend!"};
    }
  }

  // 2. Hàm gọi API Đăng nhập + Lưu Session
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        // Lưu thông tin phiên đăng nhập
        await SessionManager.saveSession(
          token: data['token'],
          userId: data['user']['id'],
          email: data['user']['email'],
          username: data['user']['username'] ?? '',
          role: data['role'],
        );

        return {
          "success": true,
          "role": data['role'],
          "token": data['token'],
          "message": data['message']
        };
      } else {
        return {"success": false, "message": data['message'] ?? "Sai tài khoản hoặc mật khẩu!"};
      }
    } on TimeoutException catch (_) {
      return {"success": false, "message": "Kết nối tới Server bị quá hạn (Timeout)!"};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối đến server backend!"};
    }
  }

  // 3. Hàm gọi API Quên mật khẩu
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/forgot-password'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      ).timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body);
      return {
        "success": response.statusCode == 200,
        "message": data['message'] ?? "Yêu cầu khôi phục mật khẩu thất bại!",
        "devPassword": data['devPassword'] // Chỉ dùng trong dev mode để test nếu không có email SMTP
      };
    } on TimeoutException catch (_) {
      return {"success": false, "message": "Kết nối bị quá hạn (Timeout)!"};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối đến server backend!"};
    }
  }
}