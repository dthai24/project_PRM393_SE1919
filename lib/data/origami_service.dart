import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class OrigamiService {
  final String baseUrl = "http://10.0.2.2:5000/api/origami";

  // Get auth headers
  Future<Map<String, String>> _getHeaders() async {
    final token = await SessionManager.getToken();
    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token"
    };
  }

  // Get all origami
  Future<List<dynamic>> getAll() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Admin: Create
  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: headers,
        body: jsonEncode(data),
      );
      final resData = jsonDecode(response.body);
      return {"success": response.statusCode == 201, "message": resData['message'], "data": resData['data']};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối đến server!"};
    }
  }

  // Admin: Update
  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: headers,
        body: jsonEncode(data),
      );
      final resData = jsonDecode(response.body);
      return {"success": response.statusCode == 200, "message": resData['message'], "data": resData['data']};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối đến server!"};
    }
  }

  // Admin: Delete
  Future<Map<String, dynamic>> delete(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: headers,
      );
      final resData = jsonDecode(response.body);
      return {"success": response.statusCode == 200, "message": resData['message']};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối đến server!"};
    }
  }
}
