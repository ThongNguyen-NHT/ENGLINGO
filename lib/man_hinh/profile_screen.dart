import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../quan_ly/user_progress.dart';
import '../mo_hinh/app_models.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _addressController = TextEditingController();
  final _avatarUrlController = TextEditingController();

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProgress>().currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _ageController.text = user.age?.toString() ?? '';
      _addressController.text = user.address ?? '';
      _avatarUrlController.text = user.avatarUrl ?? '';
    }
  }

  void _updateProfile() {
    final age = int.tryParse(_ageController.text);
    context.read<UserProgress>().updateProfile(
      name: _nameController.text.trim(),
      age: age,
      address: _addressController.text.trim(),
      avatarUrl: _avatarUrlController.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cập nhật thông tin thành công!')),
    );
  }

  void _changePassword() async {
    final oldPass = _oldPasswordController.text;
    final newPass = _newPasswordController.text;
    final confirmPass = _confirmPasswordController.text;

    if (newPass.isEmpty) {
      _showError('Mật khẩu mới không được để trống!');
      return;
    }

    if (newPass != confirmPass) {
      _showError('Mật khẩu xác nhận không khớp!');
      return;
    }

    final success = await context.read<UserProgress>().changePassword(oldPass, newPass);
    if (success) {
      _oldPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đổi mật khẩu thành công!')),
      );
    } else {
      _showError('Mật khẩu cũ không chính xác hoặc có lỗi xảy ra!');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProgress>().currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Chưa đăng nhập')));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin cá nhân'),
        backgroundColor: user.role == UserRole.admin ? Colors.red : Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Phần Avatar và Thông tin cơ bản
            CircleAvatar(
              radius: 50,
              backgroundImage: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                  ? NetworkImage(user.avatarUrl!)
                  : null,
              child: user.avatarUrl == null || user.avatarUrl!.isEmpty
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),
            const SizedBox(height: 10),
            Text(
              user.role == UserRole.admin ? 'Quản trị viên' : 'Học viên',
              style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Form Cập nhật thông tin
            _buildSectionTitle('Chỉnh sửa thông tin'),
            _buildTextField(_nameController, 'Họ và tên', Icons.person),
            _buildTextField(_ageController, 'Tuổi', Icons.cake, keyboardType: TextInputType.number),
            _buildTextField(_addressController, 'Địa chỉ', Icons.location_on),
            _buildTextField(_avatarUrlController, 'Link ảnh đại diện (URL)', Icons.image),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _updateProfile,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
                backgroundColor: Colors.green,
              ),
              child: const Text('LƯU THÔNG TIN', style: TextStyle(color: Colors.white)),
            ),

            const SizedBox(height: 30),
            const Divider(),

            // Form Đổi mật khẩu
            _buildSectionTitle('Đổi mật khẩu'),
            _buildTextField(_oldPasswordController, 'Mật khẩu cũ', Icons.lock_outline, isPassword: true),
            _buildTextField(_newPasswordController, 'Mật khẩu mới', Icons.lock, isPassword: true),
            _buildTextField(_confirmPasswordController, 'Xác nhận mật khẩu mới', Icons.lock_reset, isPassword: true),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _changePassword,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
                backgroundColor: Colors.orange,
              ),
              child: const Text('ĐỔI MẬT KHẨU', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, 
      {bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}
