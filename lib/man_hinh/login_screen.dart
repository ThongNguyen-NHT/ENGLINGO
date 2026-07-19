import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../quan_ly/user_progress.dart';
import '../mo_hinh/app_models.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isNotEmpty && password.isNotEmpty) {
      setState(() => _isLoading = true);
      final userProgress = Provider.of<UserProgress>(context, listen: false);
      
      String? errorMessage = await userProgress.login(email, password);

      if (mounted) {
        setState(() => _isLoading = false);
        if (errorMessage == null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ thông tin!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade300, Colors.blue.shade700],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.school, size: 80, color: Colors.white),
                const SizedBox(height: 10),
                const Text(
                  'EngLingo',
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const Text('Học tập & Quản lý', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 40),
                _buildTextField(controller: _emailController, hint: 'Email', icon: Icons.email),
                const SizedBox(height: 15),
                _buildTextField(controller: _passwordController, hint: 'Mật khẩu', icon: Icons.lock, isPassword: true),
                const SizedBox(height: 30),
                
                if (_isLoading)
                  const CircularProgressIndicator(color: Colors.white)
                else ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: const Text('ĐĂNG NHẬP', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
                
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                  },
                  child: const Text('Chưa có tài khoản? Đăng ký ngay', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 20),
                const Divider(color: Colors.white24),
                TextButton.icon(
                  onPressed: () async {
                    setState(() => _isLoading = true);
                    await Provider.of<UserProgress>(context, listen: false).seedDatabase();
                    if (mounted) {
                      setState(() => _isLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã đồng bộ toàn bộ dữ liệu mẫu lên Firebase thành công!')),
                      );
                    }
                  },
                  icon: const Icon(Icons.cloud_upload, color: Colors.white70),
                  label: const Text('Khởi tạo dữ liệu hệ thống', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hint, required IconData icon, bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.blue),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
      ),
    );
  }
}

