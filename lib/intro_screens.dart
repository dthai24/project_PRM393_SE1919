import 'dart:async';
import 'package:flutter/material.dart';
import 'data/auth_service.dart'; 
import 'data/session_manager.dart';
import 'routes/app_routes.dart';
import 'data/theme_manager.dart'; // ĐÃ THÊM: Import hệ thống định tuyến mới

// Định nghĩa Background Gradient dùng chung cho toàn hệ thống
BoxDecoration get kSuwashBackground {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: ThemeManager.getGradientColors(),
    ),
  );
}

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
    _checkAuth();
  }

  void _checkAuth() {
    Timer(const Duration(milliseconds: 2500), () async {
      final isLoggedIn = await SessionManager.isLoggedIn();
      if (!mounted) return;
      if (isLoggedIn) {
        final role = await SessionManager.getRole();
        if (!mounted) return;
        if (role == 'admin') {
          Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
        } else {
          Navigator.pushReplacementNamed(context, AppRoutes.homepage);
        }
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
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

  void _showForgotPasswordDialog() {
    final TextEditingController emailResetController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ThemeManager.getGradientColors().first,
        title: const Text('Khôi phục mật khẩu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Nhập email tài khoản của bạn để khôi phục. Mật khẩu mới ngẫu nhiên sẽ được gửi về email đó.',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailResetController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Email',
                hintStyle: const TextStyle(color: Colors.white30),
                prefixIcon: const Icon(Icons.email_outlined, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ThemeManager.getGradientColors().last,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              String email = emailResetController.text.trim();
              if (email.isEmpty) return;
              Navigator.pop(context); // Close dialog
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đang xử lý yêu cầu...')),
              );
              
              final res = await _authService.forgotPassword(email);
              
              if (!context.mounted) return;
              if (res['success']) {
                // If in dev mode with no SMTP configured, show the dev password
                if (res['devPassword'] != null) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: ThemeManager.getGradientColors().first,
                      title: const Text('🔑 Dev Mode Info', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                      content: Text(
                        'Do chưa cấu hình SMTP Email trên server, mật khẩu mới của bạn là:\n\n${res['devPassword']}\n\n(Bạn có thể sao chép mật khẩu này để đăng nhập).',
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK', style: TextStyle(color: Colors.amber)),
                        ),
                      ],
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['message'])),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message'])),
                );
              }
            },
            child: const Text('Gửi yêu cầu', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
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
                      onPressed: _showForgotPasswordDialog,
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
    String username = _usernameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    if (username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng điền đầy đủ các thông tin bắt buộc!')),
      );
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Định dạng email không hợp lệ!')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mật khẩu phải chứa ít nhất 6 ký tự!')),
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

    var result = await _authService.register(email, password, username);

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
  final themeColors = ThemeManager.getGradientColors();
  final primaryColor = themeColors.length > 2 ? themeColors[2] : themeColors.last;
  final secondaryColor = themeColors.last;

  return Container(
    width: double.infinity,
    height: 54,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          primaryColor,
          secondaryColor,
        ],
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: primaryColor.withOpacity(0.3),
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