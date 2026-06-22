import 'dart:async';
import 'package:flutter/material.dart';
import 'data/auth_service.dart'; 
import 'routes/app_routes.dart'; // ĐÃ THÊM: Import hệ thống định tuyến mới

// Định nghĩa Background Gradient dùng chung cho toàn hệ thống
const BoxDecoration kSuwashBackground = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF3D2658), // Tím đậm
      Color(0xFF6B2F68), // Tím trung tính
      Color(0xFF9E3F7C), // Hồng tím
      Color(0xFFC1498C), // Hồng neon
    ],
    stops: [0.1, 0.4, 0.7, 1.0],
  ),
);

// ==========================================
// 1. SPLASH SCREEN (MÀN HÌNH CHÀO)
// ==========================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2500), () {
      // ĐÃ SỬA: Dùng AppRoutes thay vì viết chuỗi thô
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: kSuwashBackground,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'images/logo.png', 
                width: 200,        
                height: 200,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.insert_photo, size: 100, color: Colors.white30);
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'R Y U G A M I',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w300, 
                  fontStyle: FontStyle.italic,  
                  color: Colors.white,
                  letterSpacing: 10.0,          
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. LOG IN SCREEN (MÀN HÌNH ĐĂNG NHẬP)
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  final AuthService _authService = AuthService();
  bool _isLoading = false; 

  void _handleLogin() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ Email và Password!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    var result = await _authService.login(email, password);

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      // ĐVỢC CẬP NHẬT: Đọc role chính xác từ MongoDB trả về (Mặc định là user nếu rỗng)
      String role = result['role'] ?? 'user'; 
      
      // XỬ LÝ PHÂN QUYỀN ĐIỀU HƯỚNG SỬ DỤNG APPROUTES RIÊNG
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.homepage);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Đăng nhập thất bại!')),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: kSuwashBackground,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  Image.asset(
                    'images/logo.png',
                    width: 240, 
                    height: 240,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const SizedBox(),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'R Y U G A M I',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w300,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      letterSpacing: 8.0,
                    ),
                  ),
                  const SizedBox(height: 35), 

                  _buildGlassTextField(
                    controller: _emailController,
                    hintText: 'Email',
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 16),

                  _buildGlassTextField(
                    controller: _passwordController,
                    hintText: 'Password',
                    icon: Icons.lock_outline_rounded,
                    isObscure: true,
                  ),
                  
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: Text(
                        'Forgot password?',
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : _buildGradientButton(
                        text: 'Log In',
                        onPressed: _handleLogin,
                      ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account? ", style: TextStyle(color: Colors.white.withOpacity(0.7))),
                      GestureDetector(
                        // ĐVỢC CẬP NHẬT: Chuyển trang dùng AppRoutes.register
                        onTap: () => Navigator.pushNamed(context, AppRoutes.register),
                        child: const Text(
                          'SIGN UP',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. SIGN UP SCREEN (MÀN HÌNH ĐĂNG KÝ)
// ==========================================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _handleRegister() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng điền đầy đủ các thông tin bắt buộc!')),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mật khẩu nhập lại không trùng khớp!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    var result = await _authService.register(email, password);

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: kSuwashBackground,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  
                  Image.asset(
                    'images/logo.png',
                    width: 190, 
                    height: 190,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const SizedBox(),
                  ),
                  const SizedBox(height: 10),
                  
                  const Text(
                    'R Y U G A M I',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w300,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      letterSpacing: 8.0,
                    ),
                  ),
                  const SizedBox(height: 25),

                  _buildGlassTextField(controller: _usernameController, hintText: 'User name', icon: Icons.person_outline),
                  const SizedBox(height: 16),
                  _buildGlassTextField(controller: _emailController, hintText: 'Email', icon: Icons.email_outlined),
                  const SizedBox(height: 16),
                  _buildGlassTextField(controller: _passwordController, hintText: 'Password', icon: Icons.lock_outline_rounded, isObscure: true),
                  const SizedBox(height: 16),
                  _buildGlassTextField(controller: _confirmPasswordController, hintText: 'Confirm password', icon: Icons.shield_outlined, isObscure: true),
                  const SizedBox(height: 28),

                  _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : _buildGradientButton(
                        text: 'Sign Up',
                        onPressed: _handleRegister,
                      ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('I have an account already. ', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'LOG IN',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// UI HELPERS 
// ==========================================
Widget _buildGlassTextField({
  required TextEditingController controller, 
  required String hintText, 
  required IconData icon, 
  bool isObscure = false,
}) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.2),
    ),
    child: TextField(
      controller: controller, 
      obscureText: isObscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: InputBorder.none,
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 15),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.7), size: 22),
      ),
    ),
  );
}

Widget _buildGradientButton({required String text, required VoidCallback onPressed}) {
  return Container(
    width: double.infinity,
    height: 54,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          Color(0xFFC84583),
          Color(0xFFDF528A),
        ],
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFC84583).withOpacity(0.3),
          blurRadius: 10,
          offset: const Offset(0, 5),
        )
      ],
    ),
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    ),
  );
}