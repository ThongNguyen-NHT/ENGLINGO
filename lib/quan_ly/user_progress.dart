import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import '../mo_hinh/app_models.dart';
import '../du_lieu/mock_data.dart';
import 'firebase_service.dart';

enum LessonStep { flashcards, wordMatching, sentenceMatching, listeningQuiz, reviewQuiz }

class SessionState {
  final String topicName;
  final LessonStep step;
  final List<String> matchedIds;

  SessionState({
    required this.topicName,
    required this.step,
    this.matchedIds = const [],
  });

  Map<String, dynamic> toJson() => {
    'topicName': topicName,
    'step': step.index,
    'matchedIds': matchedIds,
  };

  factory SessionState.fromJson(Map<String, dynamic> json) => SessionState(
    topicName: json['topicName'],
    step: LessonStep.values[json['step']],
    matchedIds: List<String>.from(json['matchedIds']),
  );
}

class _UserProgressData {
  Map<String, List<String>> vocabLearned = {};
  Map<String, List<String>> listeningLearned = {};
  
  SessionState? vocabSession;
  SessionState? listeningSession;
  SessionState? reviewSession;

  int correctQuizAnswers = 0;
  int completedReviews = 0;
  List<String> attendanceDates = [];

  Map<String, dynamic> toJson() => {
    'vocabLearned': vocabLearned,
    'listeningLearned': listeningLearned,
    'vocabSession': vocabSession?.toJson(),
    'listeningSession': listeningSession?.toJson(),
    'reviewSession': reviewSession?.toJson(),
    'correctQuizAnswers': correctQuizAnswers,
    'completedReviews': completedReviews,
    'attendanceDates': attendanceDates,
  };

  void fromJson(Map<String, dynamic> json) {
    vocabLearned = (json['vocabLearned'] as Map? ?? {}).map((k, v) => MapEntry(k.toString(), List<String>.from(v)));
    listeningLearned = (json['listeningLearned'] as Map? ?? {}).map((k, v) => MapEntry(k.toString(), List<String>.from(v)));
    if (json['vocabSession'] != null) vocabSession = SessionState.fromJson(json['vocabSession']);
    if (json['listeningSession'] != null) listeningSession = SessionState.fromJson(json['listeningSession']);
    if (json['reviewSession'] != null) reviewSession = SessionState.fromJson(json['reviewSession']);
    correctQuizAnswers = json['correctQuizAnswers'] ?? 0;
    completedReviews = json['completedReviews'] ?? 0;
    attendanceDates = List<String>.from(json['attendanceDates'] ?? []);
  }
}

class UserProgress extends ChangeNotifier {
  UserAccount? _currentUser;
  List<Topic> _allTopics = [];
  List<GrammarLesson> _allGrammarLessons = [];
  final FirebaseService _firebaseService = FirebaseService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  _UserProgressData _currentData = _UserProgressData();

  UserProgress() {
    loadDataFromFirestore();
  }

  UserAccount? get currentUser => _currentUser;
  List<Topic> get allTopics => _allTopics;
  List<GrammarLesson> get allGrammarLessons => _allGrammarLessons;

  // Tải dữ liệu bài học từ Firestore
  Future<void> loadDataFromFirestore() async {
    try {
      // Tải Topics
      QuerySnapshot topicSnap = await _db.collection('topics').get();
      if (topicSnap.docs.isNotEmpty) {
        _allTopics = topicSnap.docs.map((doc) => Topic.fromJson(doc.data() as Map<String, dynamic>)).toList();
      } else {
        // Nếu Firestore trống, sử dụng dữ liệu mẫu
        _allTopics = List.from(MockData.topics);
      }

      // Tải Grammar Lessons
      QuerySnapshot grammarSnap = await _db.collection('grammar_lessons').get();
      if (grammarSnap.docs.isNotEmpty) {
        _allGrammarLessons = grammarSnap.docs.map((doc) => GrammarLesson.fromJson(doc.data() as Map<String, dynamic>)).toList();
      } else {
        _allGrammarLessons = List.from(MockData.grammarLessons);
      }
      
      notifyListeners();
    } catch (e) {
      print('Lỗi tải dữ liệu từ Firestore: $e');
      // Fallback về MockData
      _allTopics = List.from(MockData.topics);
      _allGrammarLessons = List.from(MockData.grammarLessons);
      notifyListeners();
    }
  }

  // Đẩy dữ liệu mẫu lên Firestore (chỉ chạy một lần)
  Future<void> seedDatabase() async {
    try {
      for (var topic in MockData.topics) {
        await _db.collection('topics').doc(topic.name).set(topic.toJson());
      }
      for (var lesson in MockData.grammarLessons) {
        await _db.collection('grammar_lessons').doc(lesson.title).set(lesson.toJson());
      }
      print('Đã seed dữ liệu thành công!');
      loadDataFromFirestore();
    } catch (e) {
      print('Lỗi seed dữ liệu: $e');
    }
  }

  // Getters cho Sessions
  SessionState? get vocabSession => _currentData.vocabSession;
  SessionState? get listeningSession => _currentData.listeningSession;
  SessionState? get reviewSession => _currentData.reviewSession;

  List<String> get attendanceDates => _currentData.attendanceDates;

  int get vocabLearnedCount {
    int count = 0;
    _currentData.vocabLearned.forEach((topic, words) => count += words.length);
    return count;
  }

  int get listeningLearnedCount {
    int count = 0;
    _currentData.listeningLearned.forEach((topic, words) => count += words.length);
    return count;
  }

  int get totalWordsInApp {
    int total = 0;
    for (var t in _allTopics) {
      total += t.words.length;
    }
    return total;
  }

  double get vocabProgressPercentage => totalWordsInApp == 0 ? 0.0 : vocabLearnedCount / totalWordsInApp;
  double get listeningProgressPercentage => totalWordsInApp == 0 ? 0.0 : listeningLearnedCount / totalWordsInApp;
  
  double get reviewProgressPercentage {
    if (_currentData.completedReviews >= 10) return 1.0;
    return _currentData.completedReviews / 10;
  }

  int get completedReviews => _currentData.completedReviews;

  // Đồng bộ hóa với Firebase
  Future<void> syncWithFirebase() async {
    if (_currentUser == null) return;
    try {
      await _db.collection('user_progress').doc(_currentUser!.uid).set(_currentData.toJson());
    } catch (e) {
      print('Lỗi đồng bộ Firebase: $e');
    }
  }

  Future<void> loadFromFirebase() async {
    if (_currentUser == null) return;
    try {
      DocumentSnapshot doc = await _db.collection('user_progress').doc(_currentUser!.uid).get();
      if (doc.exists) {
        _currentData.fromJson(doc.data() as Map<String, dynamic>);
        notifyListeners();
      }
    } catch (e) {
      print('Lỗi tải từ Firebase: $e');
    }
  }

  // Đăng nhập Firebase
  Future<String?> login(String email, String password) async {
    firebase_auth.User? user = await _firebaseService.signInWithEmail(email, password);
    if (user != null) {
      DocumentSnapshot userDoc = await _firebaseService.getUserData(user.uid);
      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        _currentUser = UserAccount(
          uid: user.uid,
          username: data['email'], // Firebase không dùng username riêng theo mặc định
          name: data['displayName'] ?? 'Người dùng',
          email: data['email'],
          password: '', // Không lưu password trong model local
          role: data['role'] == 'admin' ? UserRole.admin : UserRole.user,
          isLocked: data['isLocked'] ?? false,
          age: data['age'],
          address: data['address'],
          avatarUrl: data['avatarUrl'],
        );

        if (_currentUser!.isLocked) {
          _currentUser = null;
          return 'Tài khoản của bạn đã bị khóa!';
        }

        await loadFromFirebase();
        notifyListeners();
        return null;
      }
      return 'Không tìm thấy thông tin người dùng!';
    }
    return 'Email hoặc mật khẩu không đúng!';
  }

  // Đăng ký Firebase
  Future<String?> register(String email, String password, String name) async {
    try {
      firebase_auth.User? user = await _firebaseService.registerWithEmail(email, password, name);
      if (user != null) {
        return null; // Thành công
      }
      return 'Đăng ký thất bại. Vui lòng kiểm tra lại thông tin hoặc kết nối mạng.';
    } catch (e) {
      return e.toString();
    }
  }

  void logout() {
    _firebaseService.signOut();
    _currentUser = null;
    _currentData = _UserProgressData();
    notifyListeners();
  }

  // Cập nhật thông tin cá nhân lên Firestore
  Future<void> updateProfile({String? name, int? age, String? address, String? avatarUrl}) async {
    if (_currentUser == null) return;
    
    Map<String, dynamic> updates = {};
    if (name != null) updates['displayName'] = name;
    if (age != null) updates['age'] = age;
    if (address != null) updates['address'] = address;
    if (avatarUrl != null) updates['avatarUrl'] = avatarUrl;

    await _db.collection('users').doc(_currentUser!.uid).update(updates);
    
    _currentUser = _currentUser!.copyWith(
      name: name,
      age: age,
      address: address,
      avatarUrl: avatarUrl,
    );
    notifyListeners();
  }

  // Đổi mật khẩu Firebase Auth
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    try {
      firebase_auth.User? user = firebase_auth.FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) return false;

      // Re-authenticate user
      firebase_auth.AuthCredential credential = firebase_auth.EmailAuthProvider.credential(
        email: user.email!,
        password: oldPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      return true;
    } catch (e) {
      print('Lỗi đổi mật khẩu: $e');
      return false;
    }
  }

  // Quản lý người dùng (Dành cho Admin)
  Future<List<UserAccount>> getAllUsers() async {
    try {
      QuerySnapshot snap = await _db.collection('users').get();
      return snap.docs.map((doc) => UserAccount.fromJson(doc.data() as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Lỗi lấy danh sách user: $e');
      return [];
    }
  }

  Future<void> updateUserStatus(String uid, {bool? isLocked, UserRole? role}) async {
    Map<String, dynamic> updates = {};
    if (isLocked != null) updates['isLocked'] = isLocked;
    if (role != null) updates['role'] = role == UserRole.admin ? 'admin' : 'user';

    try {
      await _db.collection('users').doc(uid).update(updates);
      notifyListeners();
    } catch (e) {
      print('Lỗi cập nhật trạng thái user: $e');
    }
  }

  Future<void> deleteUser(String uid) async {
    try {
      await _db.collection('users').doc(uid).delete();
      await _db.collection('user_progress').doc(uid).delete();
      notifyListeners();
    } catch (e) {
      print('Lỗi xóa user: $e');
      throw e;
    }
  }

  Future<String?> createStudentAccount(String email, String password, String name) async {
    try {
      // Tạo một Firebase App phụ để đăng ký user mới mà không làm logout Admin hiện tại
      firebase_auth.FirebaseAuth secondaryAuth = firebase_auth.FirebaseAuth.instanceFor(
        app: await Firebase.initializeApp(
          name: 'SecondaryApp',
          options: DefaultFirebaseOptions.currentPlatform,
        ),
      );

      firebase_auth.UserCredential result = await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user != null) {
        await _db.collection('users').doc(result.user!.uid).set({
          'uid': result.user!.uid,
          'email': email,
          'displayName': name,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        await secondaryAuth.signOut();
        // Xóa app phụ sau khi xong
        await firebase_auth.FirebaseAuth.instanceFor(app: Firebase.app('SecondaryApp')).app.delete();
        
        notifyListeners();
        return null; // Thành công
      }
      return 'Không thể tạo tài khoản.';
    } catch (e) {
      return e.toString();
    }
  }

  void saveVocabSession(String topicName, LessonStep step, {List<String> matchedIds = const []}) {
    _currentData.vocabSession = SessionState(topicName: topicName, step: step, matchedIds: matchedIds);
    syncWithFirebase();
    notifyListeners();
  }

  void saveListeningSession(String topicName, LessonStep step, {List<String> matchedIds = const []}) {
    _currentData.listeningSession = SessionState(topicName: topicName, step: step, matchedIds: matchedIds);
    syncWithFirebase();
    notifyListeners();
  }

  void saveReviewSession(String topicName, LessonStep step, {List<String> matchedIds = const []}) {
    _currentData.reviewSession = SessionState(topicName: topicName, step: step, matchedIds: matchedIds);
    syncWithFirebase();
    notifyListeners();
  }

  void clearVocabSession() { _currentData.vocabSession = null; syncWithFirebase(); notifyListeners(); }
  void clearListeningSession() { _currentData.listeningSession = null; syncWithFirebase(); notifyListeners(); }
  void clearReviewSession() { _currentData.reviewSession = null; syncWithFirebase(); notifyListeners(); }

  void completeReview() {
    _currentData.completedReviews++;
    _currentData.reviewSession = null;
    syncWithFirebase();
    notifyListeners();
  }

  void checkIn() {
    final today = DateTime.now().toString().split(' ')[0];
    if (!attendanceDates.contains(today)) {
      _currentData.attendanceDates.add(today);
      syncWithFirebase();
      notifyListeners();
    }
  }

  void markVocabAsLearned(String topicName, String wordEnglish) {
    if (!_currentData.vocabLearned.containsKey(topicName)) _currentData.vocabLearned[topicName] = [];
    if (!_currentData.vocabLearned[topicName]!.contains(wordEnglish)) {
      _currentData.vocabLearned[topicName]!.add(wordEnglish);
      syncWithFirebase();
      notifyListeners();
    }
  }

  void markListeningAsLearned(String topicName, String wordEnglish) {
    if (!_currentData.listeningLearned.containsKey(topicName)) _currentData.listeningLearned[topicName] = [];
    if (!_currentData.listeningLearned[topicName]!.contains(wordEnglish)) {
      _currentData.listeningLearned[topicName]!.add(wordEnglish);
      syncWithFirebase();
      notifyListeners();
    }
  }

  int getLearnedCountByTopic(String topicName, bool isListening) {
    final map = isListening ? _currentData.listeningLearned : _currentData.vocabLearned;
    return map[topicName]?.length ?? 0;
  }

  void addCorrectAnswers(int count) {
    _currentData.correctQuizAnswers += count;
    syncWithFirebase();
    notifyListeners();
  }
}

