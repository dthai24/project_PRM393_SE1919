import 'dart:async'; // Cần import thêm thư viện này để dùng TimeoutException
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl = "http://10.0.2.2:5000/api";

  // 1. Hàm gọi API Đăng ký
  Future<Map<String, dynamic>> register(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 5)); // Đợi tối đa 5 giây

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

  // 2. Hàm gọi API Đăng nhập + Lấy quyền (Role)
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 5)); // Đợi tối đa 5 giây

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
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
}