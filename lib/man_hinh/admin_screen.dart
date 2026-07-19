import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../quan_ly/user_progress.dart';
import '../mo_hinh/app_models.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

enum AdminMode { createTopic, editTopic, manageUsers }

class _AdminScreenState extends State<AdminScreen> {
  // Logic lựa chọn chế độ
  AdminMode _currentMode = AdminMode.createTopic;
  Topic? _selectedTopic;

  final _topicNameController = TextEditingController();
  final _iconController = TextEditingController();
  final List<Word> _newWords = [];

  final _englishController = TextEditingController();
  final _vietnameseController = TextEditingController();
  final _exampleController = TextEditingController();
  final _searchController = TextEditingController();
  final _userSearchController = TextEditingController();
  
  String _searchQuery = '';
  String _topicSearchQuery = '';
  String _userSearchQuery = '';

  void _addWordToList() {
    // ... (rest of _addWordToList)
    String english = _englishController.text.trim();
    String vietnamese = _vietnameseController.text.trim();
    String example = _exampleController.text.trim();

    if (english.isEmpty || vietnamese.isEmpty) {
      _showError('Vui lòng nhập ít nhất Tiếng Anh và Tiếng Việt!');
      return;
    }

    // Chuẩn hóa: Viết thường để so sánh
    String normalizedEnglish = english.toLowerCase();

    // 1. Kiểm tra trùng trong danh sách sắp thêm
    bool isDuplicateInNew = _newWords.any((w) => w.english.toLowerCase() == normalizedEnglish);
    if (isDuplicateInNew) {
      _showError('Từ "$english" đã có trong danh sách chuẩn bị thêm!');
      return;
    }

    // 2. Kiểm tra trùng trong bộ từ vựng hiện có (nếu đang ở chế độ thêm vào bộ cũ)
    if (_currentMode == AdminMode.editTopic && _selectedTopic != null) {
      bool isDuplicateInExisting = _selectedTopic!.words.any((w) => w.english.toLowerCase() == normalizedEnglish);
      if (isDuplicateInExisting) {
        _showError('Từ "$english" đã tồn tại trong bộ bài học này!');
        return;
      }
    }

    setState(() {
      _newWords.add(Word(
        english: english, // Giữ nguyên định dạng gốc hoặc bạn có thể dùng normalizedEnglish nếu muốn đồng nhất hoàn toàn
        vietnamese: vietnamese,
        example: example,
      ));
      _englishController.clear();
      _vietnameseController.clear();
      _exampleController.clear();
    });
  }

  void _saveData() async {
    final userProgress = Provider.of<UserProgress>(context, listen: false);
    String topicName = _topicNameController.text.trim();

    setState(() => _isLoading = true);

    try {
      if (_currentMode == AdminMode.createTopic) {
        if (topicName.isNotEmpty && _newWords.isNotEmpty) {
          bool topicExists = userProgress.allTopics.any((t) => t.name.toLowerCase() == topicName.toLowerCase());
          if (topicExists) {
            _showError('Chủ đề "$topicName" đã tồn tại! Vui lòng chọn tên khác.');
            setState(() => _isLoading = false);
            return;
          }

          final newTopic = Topic(
            name: topicName,
            icon: _iconController.text.isEmpty ? '📚' : _iconController.text.trim(),
            words: List.from(_newWords),
          );
          
          await FirebaseFirestore.instance.collection('topics').doc(newTopic.name).set(newTopic.toJson());
          await userProgress.loadDataFromFirestore();
          _resetAndPop('Đã tạo bộ từ vựng mới trên Cloud!');
        } else {
          _showError('Vui lòng nhập tên bộ và ít nhất 1 từ!');
        }
      } else if (_currentMode == AdminMode.editTopic) {
        if (_selectedTopic != null && _newWords.isNotEmpty) {
          final updatedWords = [..._selectedTopic!.words, ..._newWords];
          final updatedTopic = Topic(name: _selectedTopic!.name, icon: _selectedTopic!.icon, words: updatedWords);
          
          await FirebaseFirestore.instance.collection('topics').doc(updatedTopic.name).set(updatedTopic.toJson());
          await userProgress.loadDataFromFirestore();
          _resetAndPop('Đã cập nhật bộ ${_selectedTopic!.name} lên Cloud!');
        } else {
          _showError('Vui lòng chọn bộ và nhập ít nhất 1 từ!');
        }
      }
    } catch (e) {
      _showError('Lỗi lưu dữ liệu: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _isLoading = false;

  void _seedData() async {
    setState(() => _isLoading = true);
    await Provider.of<UserProgress>(context, listen: false).seedDatabase();
    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã đồng bộ MockData lên Firebase!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProgress = Provider.of<UserProgress>(context);
    final allTopics = userProgress.allTopics;
    final registeredUsers = []; // Sẽ cần cập nhật UserProgress để lấy danh sách user từ Firestore nếu cần

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý hệ thống 🛠️'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            tooltip: 'Seed MockData to Firebase',
            onPressed: _isLoading ? null : _seedData,
          )
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Lựa chọn chế độ
                const Text('Bạn muốn làm gì?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<AdminMode>(
                    segments: const [
                      ButtonSegment(value: AdminMode.createTopic, label: Text('Tạo bộ'), icon: Icon(Icons.add_box)),
                      ButtonSegment(value: AdminMode.editTopic, label: Text('Thêm từ'), icon: Icon(Icons.edit_note)),
                      ButtonSegment(value: AdminMode.manageUsers, label: Text('Tài khoản'), icon: Icon(Icons.people)),
                    ],
                    selected: {_currentMode},
                    onSelectionChanged: (val) {
                      setState(() {
                        _currentMode = val.first;
                        _newWords.clear();
                        _selectedTopic = null;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 25),

                // 2. Nội dung theo chế độ
                if (_currentMode == AdminMode.createTopic) ...[
                  _buildTopicConfig(allTopics),
                  _buildWordListSection(),
                ] else if (_currentMode == AdminMode.editTopic) ...[
                  _buildEditTopicSection(allTopics),
                  _buildWordListSection(),
                ] else ...[
                  _buildUserManagementSection(userProgress),
                ],

                if (_currentMode != AdminMode.manageUsers) ...[
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      _isLoading ? 'ĐANG LƯU...' : (_currentMode == AdminMode.createTopic ? 'TẠO BỘ TỪ VỰNG' : 'CẬP NHẬT BỘ TỪ VỰNG'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  void _resetAndPop(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    Navigator.pop(context);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  Widget _buildTopicConfig(List<Topic> allTopics) {
    return Column(
      children: [
        TextField(
          controller: _topicNameController,
          onChanged: (val) => setState(() => _topicSearchQuery = val.toLowerCase()),
          decoration: const InputDecoration(
            labelText: 'Tên chủ đề mới', 
            border: OutlineInputBorder(),
            hintText: 'Ví dụ: Động vật, Trường học...',
          ),
        ),
        if (_topicSearchQuery.isNotEmpty) ...[
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Các chủ đề đã có (Tránh đặt trùng):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange)),
                const SizedBox(height: 5),
                ...allTopics
                    .where((t) => t.name.toLowerCase().contains(_topicSearchQuery))
                    .map((t) => Text('• ${t.name}', style: const TextStyle(fontSize: 12, color: Colors.black87))),
                if (allTopics.any((t) => t.name.toLowerCase() == _topicSearchQuery))
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Text('⚠️ Tên này đã tồn tại!', style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        TextField(
          controller: _iconController,
          decoration: const InputDecoration(labelText: 'Icon (Emoji)', border: OutlineInputBorder()),
        ),
      ],
    );
  }

  Widget _buildEditTopicSection(List<Topic> allTopics) {
    return Column(
      children: [
        DropdownButtonFormField<Topic>(
          decoration: const InputDecoration(labelText: 'Chọn bộ từ vựng', border: OutlineInputBorder()),
          value: _selectedTopic,
          items: allTopics.map((t) => DropdownMenuItem(value: t, child: Text('${t.icon} ${t.name}'))).toList(),
          onChanged: (val) => setState(() {
            _selectedTopic = val;
            _searchQuery = '';
            _searchController.clear();
          }),
        ),
        if (_selectedTopic != null) ...[
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Kiểm tra từ hiện có (${_selectedTopic!.words.length} từ)', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Icon(Icons.search, size: 18, color: Colors.blue),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                  decoration: const InputDecoration(
                    hintText: 'Nhập từ tiếng Anh để tìm...',
                    isDense: true,
                    prefixIcon: Icon(Icons.find_in_page),
                  ),
                ),
                const SizedBox(height: 5),
                if (_searchQuery.isNotEmpty)
                  SizedBox(
                    height: 100,
                    child: ListView(
                      children: _selectedTopic!.words
                          .where((w) => w.english.toLowerCase().contains(_searchQuery))
                          .map((w) => Text('• ${w.english}: ${w.vietnamese}', style: const TextStyle(fontSize: 13)))
                          .toList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWordListSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        const Divider(thickness: 2),
        const Text('Danh sách từ sắp thêm:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (_newWords.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('Chưa có từ nào được thêm vào danh sách.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ),
        ..._newWords.map((w) => ListTile(
              title: Text(w.english),
              subtitle: Text(w.vietnamese),
              trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _newWords.remove(w))),
            )),
        
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
          child: Column(
            children: [
              const Text('Thêm từ mới vào danh sách trên:', style: TextStyle(fontWeight: FontWeight.bold)),
              TextField(controller: _englishController, decoration: const InputDecoration(labelText: 'Tiếng Anh')),
              TextField(controller: _vietnameseController, decoration: const InputDecoration(labelText: 'Tiếng Việt')),
              TextField(controller: _exampleController, decoration: const InputDecoration(labelText: 'Ví dụ')),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: _addWordToList,
                icon: const Icon(Icons.add),
                label: const Text('Thêm từ này'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserManagementSection(UserProgress progress) {
    return FutureBuilder<List<UserAccount>>(
      future: progress.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Không có người dùng nào.'));
        }

        final users = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Danh sách tài khoản:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () => _showAddUserDialog(progress),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Thêm mới'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final isMe = user.uid == progress.currentUser?.uid;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: user.role == UserRole.admin ? Colors.red : Colors.blue,
                      child: Icon(user.role == UserRole.admin ? Icons.admin_panel_settings : Icons.person, color: Colors.white),
                    ),
                    title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.email),
                        Text('Vai trò: ${user.role == UserRole.admin ? 'Quản trị' : 'Người dùng'}', 
                             style: TextStyle(color: user.role == UserRole.admin ? Colors.red : Colors.blue, fontSize: 12)),
                      ],
                    ),
                    trailing: isMe ? const Chip(label: Text('Tôi')) : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(user.isLocked ? Icons.lock : Icons.lock_open, color: user.isLocked ? Colors.red : Colors.green),
                          onPressed: () => _toggleLock(progress, user),
                          tooltip: user.isLocked ? 'Mở khóa' : 'Khóa tài khoản',
                        ),
                        PopupMenuButton<String>(
                          onSelected: (val) {
                            if (val == 'delete') {
                              _confirmDelete(progress, user);
                            } else {
                              _changeRole(progress, user, val);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'admin', child: Text('Gán quyền Admin')),
                            const PopupMenuItem(value: 'user', child: Text('Gán quyền User')),
                            const PopupMenuDivider(),
                            const PopupMenuItem(value: 'delete', child: Text('Xóa tài khoản', style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showAddUserDialog(UserProgress progress) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm học viên mới'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Họ tên')),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passCtrl, decoration: const InputDecoration(labelText: 'Mật khẩu'), obscureText: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty || emailCtrl.text.isEmpty || passCtrl.text.length < 6) {
                _showError('Vui lòng nhập đầy đủ và mật khẩu ít nhất 6 ký tự!');
                return;
              }
              Navigator.pop(context);
              setState(() => _isLoading = true);
              String? err = await progress.createStudentAccount(emailCtrl.text.trim(), passCtrl.text, nameCtrl.text.trim());
              setState(() => _isLoading = false);
              if (err == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã tạo tài khoản học viên thành công!')));
              } else {
                _showError('Lỗi: $err');
              }
            },
            child: const Text('Tạo tài khoản'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(UserProgress progress, UserAccount user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa tài khoản "${user.name}"? Dữ liệu tiến độ cũng sẽ bị xóa.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              try {
                await progress.deleteUser(user.uid!);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa người dùng thành công!')));
              } catch (e) {
                _showError('Lỗi khi xóa: $e');
              } finally {
                setState(() => _isLoading = false);
              }
            },
            child: const Text('Xóa ngay'),
          ),
        ],
      ),
    );
  }

  void _toggleLock(UserProgress progress, UserAccount user) async {
    setState(() => _isLoading = true);
    await progress.updateUserStatus(user.uid!, isLocked: !user.isLocked);
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${user.isLocked ? 'Đã mở khóa' : 'Đã khóa'} tài khoản ${user.name}')));
  }

  void _changeRole(UserProgress progress, UserAccount user, String role) async {
    setState(() => _isLoading = true);
    await progress.updateUserStatus(user.uid!, role: role == 'admin' ? UserRole.admin : UserRole.user);
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã cập nhật quyền của ${user.name} thành $role')));
  }
}

