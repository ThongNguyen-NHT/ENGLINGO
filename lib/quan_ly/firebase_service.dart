import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Theo dõi trạng thái đăng nhập
  Stream<User?> get userStream => _auth.authStateChanges();

  // Đăng ký bằng email và mật khẩu
  Future<User?> registerWithEmail(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      // Lưu thông tin người dùng vào Firestore
      if (user != null) {
        // Kiểm tra xem đây có phải là người dùng đầu tiên hoặc email đặc biệt không
        QuerySnapshot users = await _db.collection('users').limit(1).get();
        String role = (users.docs.isEmpty || email == 'admin@gmail.com') ? 'admin' : 'user';

        print('Đang đăng ký user: $email với vai trò: $role');

        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': email,
          'displayName': name,
          'role': role,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return user;
    } catch (e) {
      print('Lỗi đăng ký: ${e.toString()}');
      return null;
    }
  }

  // Đăng nhập bằng email và mật khẩu
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print('Lỗi đăng nhập: ${e.toString()}');
      return null;
    }
  }

  // Đăng xuất
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Lấy dữ liệu người dùng từ Firestore
  Future<DocumentSnapshot> getUserData(String uid) {
    return _db.collection('users').doc(uid).get();
  }
}
