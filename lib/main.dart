import 'package:flutter/material.dart';
import 'routes/app_routes.dart'; // Import file quản lý route riêng biệt
import 'data/theme_manager.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ryugami',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: ThemeManager.getGradientColors().first,
        scaffoldBackgroundColor: ThemeManager.getGradientColors().first,
      ),
      // Cấu hình màn hình đầu tiên bằng hằng số tĩnh từ AppRoutes
      initialRoute: AppRoutes.splash, 
      // Gọi toàn bộ danh sách màn hình đã tách riêng
      routes: AppRoutes.getRoutes(),
    );
  }
}