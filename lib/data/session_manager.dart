import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String keyToken = 'jwt_token';
  static const String keyUserId = 'user_id';
  static const String keyEmail = 'user_email';
  static const String keyUsername = 'user_username';
  static const String keyRole = 'user_role';
  static const String keyProgressId = 'origami_progress_id';
  static const String keyProgressTitle = 'origami_progress_title';
  static const String keyProgressStep = 'origami_progress_step';

  // Save full session
  static Future<void> saveSession({
    required String token,
    required String userId,
    required String email,
    required String username,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyToken, token);
    await prefs.setString(keyUserId, userId);
    await prefs.setString(keyEmail, email);
    await prefs.setString(keyUsername, username);
    await prefs.setString(keyRole, role);
  }

  // Save folding progress
  static Future<void> saveProgress(String id, String title, int step) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyProgressId, id);
    await prefs.setString(keyProgressTitle, title);
    await prefs.setInt(keyProgressStep, step);
  }

  // Load folding progress
  static Future<Map<String, dynamic>?> getProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(keyProgressId);
    final title = prefs.getString(keyProgressTitle);
    final step = prefs.getInt(keyProgressStep);

    if (id != null && title != null && step != null) {
      return {
        'id': id,
        'title': title,
        'step': step,
      };
    }
    return null;
  }

  // Clear progress
  static Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyProgressId);
    await prefs.remove(keyProgressTitle);
    await prefs.remove(keyProgressStep);
  }

  // Getters
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyToken);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUserId);
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyEmail);
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUsername);
  }

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyRole);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Edit profile caching helper
  static Future<void> updateCachedProfile(String username, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyUsername, username);
    await prefs.setString(keyEmail, email);
  }

  // Logout
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyToken);
    await prefs.remove(keyUserId);
    await prefs.remove(keyEmail);
    await prefs.remove(keyUsername);
    await prefs.remove(keyRole);
    await clearProgress();
  }
}
