import 'package:flutter/material.dart';
import '../intro_screens.dart';
import '../homepage.dart';
import '../community.dart';
import '../admin_dashboard.dart'; 
import '../leaderboard_screen.dart';
import '../shop_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String homepage = '/homepage';
  static const String community = '/community';
  static const String adminDashboard = '/admin_dashboard';
  static const String leaderboard = '/leaderboard';
  static const String shop = '/shop';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      homepage: (context) => const HomepageScreen(),
      community: (context) => const CommunityScreen(),
      adminDashboard: (context) => const AdminDashboardScreen(),
      leaderboard: (context) => const LeaderboardScreen(),
      shop: (context) => const ShopScreen(),
    };
  }
}