import 'package:flutter/material.dart';
import '../intro_screens.dart';
import '../homepage.dart';
import '../community.dart';
import '../gallery.dart';
import '../admin_dashboard.dart'; 
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String homepage = '/homepage';
  static const String community = '/community';
  static const String gallery = '/gallery';
  static const String adminDashboard = '/admin_dashboard';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      homepage: (context) => const HomepageScreen(),
      community: (context) => const CommunityScreen(),
      gallery: (context) => const GalleryScreen(),
      adminDashboard: (context) => const AdminDashboardScreen(), // Kích hoạt chạy mượt mà
    };
  }
}