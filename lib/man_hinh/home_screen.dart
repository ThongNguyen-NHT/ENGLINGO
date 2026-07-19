import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../quan_ly/user_progress.dart';
import '../mo_hinh/app_models.dart';
import 'topic_selection_screen.dart';
import 'grammar_screen.dart';
import 'login_screen.dart';
import 'admin_screen.dart';
import 'word_matching_screen.dart';
import 'sentence_image_matching_screen.dart';
import 'flashcard_screen.dart';
import 'listening_quiz_screen.dart';
import 'review_quiz_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _resumeVocab(BuildContext context, SessionState session, List<Topic> allTopics) {
    final topic = allTopics.firstWhere((t) => t.name == session.topicName);
    Widget destination;
    if (session.step == LessonStep.flashcards) {
      destination = FlashcardScreen(words: topic.words, topicName: topic.name);
    } else if (session.step == LessonStep.wordMatching) {
      destination = WordMatchingScreen(words: topic.words, topicName: topic.name, initialMatchedEnglish: session.matchedIds);
    } else {
      destination = SentenceImageMatchingScreen(words: topic.words, topicName: topic.name, initialMatchedSentences: session.matchedIds);
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => destination));
  }

  void _resumeListening(BuildContext context, SessionState session, List<Topic> allTopics) {
    final topic = allTopics.firstWhere((t) => t.name == session.topicName);
    Navigator.push(context, MaterialPageRoute(builder: (_) => ListeningQuizScreen(
      words: topic.words,
      topicName: topic.name,
      initialIndex: session.matchedIds.isNotEmpty ? int.parse(session.matchedIds[0]) : 0,
      initialScore: session.matchedIds.length > 1 ? int.parse(session.matchedIds[1]) : 0,
    )));
  }

  void _resumeReview(BuildContext context, SessionState session, List<Topic> allTopics) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewQuizScreen(
      allTopics: allTopics,
      initialIndex: session.matchedIds.isNotEmpty ? int.parse(session.matchedIds[0]) : 0,
      initialScore: session.matchedIds.length > 1 ? int.parse(session.matchedIds[1]) : 0,
    )));
  }

  @override
  Widget build(BuildContext context) {
    final userProgress = Provider.of<UserProgress>(context);
    final user = userProgress.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EngLingo 🌟'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              userProgress.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Chào mừng, ${user?.name ?? 'Bạn'}! 👋', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text('Vai trò: ${user?.role == UserRole.admin ? 'Quản trị viên' : 'Học sinh'}', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 20),
            
            // 3 Thanh tiến độ độc lập
            _ProgressCard(
              vocabSession: userProgress.vocabSession,
              listeningSession: userProgress.listeningSession,
              reviewSession: userProgress.reviewSession,
              onVocabResume: () => _resumeVocab(context, userProgress.vocabSession!, userProgress.allTopics),
              onListeningResume: () => _resumeListening(context, userProgress.listeningSession!, userProgress.allTopics),
              onReviewResume: () => _resumeReview(context, userProgress.reviewSession!, userProgress.allTopics),
            ),
            
            const SizedBox(height: 30),
            const Text('Chọn chức năng chính:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 20),

            _MenuButton(
              title: 'Ôn Tập Tổng Hợp',
              subtitle: '25 câu hỏi ngẫu nhiên Từ & Nghe',
              icon: Icons.workspace_premium,
              color: Colors.indigo,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewQuizScreen(allTopics: userProgress.allTopics))),
            ),

            _MenuButton(
              title: 'Học Từ Vựng (Flashcards)',
              subtitle: 'Lộ trình 3 bước & Bài tập',
              icon: Icons.style,
              color: Colors.orange,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TopicSelectionScreen(mode: 'flashcard'))),
            ),

            _MenuButton(
              title: 'Luyện Nghe (Listening)',
              subtitle: 'Phát âm & Bài tập nghe',
              icon: Icons.headset,
              color: Colors.pink,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TopicSelectionScreen(mode: 'listening'))),
            ),

            _MenuButton(
              title: 'Ngữ Pháp (Grammar)',
              subtitle: 'Công thức & Ví dụ',
              icon: Icons.menu_book,
              color: Colors.green,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GrammarScreen())),
            ),

            if (user?.role == UserRole.admin)
              _MenuButton(
                title: 'Quản lý (Admin Only)',
                subtitle: 'Thêm từ vựng & Tạo bộ mới',
                icon: Icons.admin_panel_settings,
                color: Colors.red,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen())),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final SessionState? vocabSession;
  final SessionState? listeningSession;
  final SessionState? reviewSession;
  final VoidCallback onVocabResume;
  final VoidCallback onListeningResume;
  final VoidCallback onReviewResume;

  const _ProgressCard({
    this.vocabSession, this.listeningSession, this.reviewSession,
    required this.onVocabResume, required this.onListeningResume, required this.onReviewResume,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProgress>(
      builder: (context, progress, child) {
        return Card(
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blue.shade700, Colors.blue.shade900]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _buildProgressItem('Từ vựng', progress.vocabProgressPercentage, Colors.orange, vocabSession, onVocabResume),
                const SizedBox(height: 20),
                _buildProgressItem('Luyện âm', progress.listeningProgressPercentage, Colors.pinkAccent, listeningSession, onListeningResume),
                const SizedBox(height: 20),
                _buildProgressItem('Ôn tập', progress.reviewProgressPercentage, Colors.indigoAccent, reviewSession, onReviewResume),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressItem(String label, double value, Color color, SessionState? session, VoidCallback onResume) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            if (session != null)
              GestureDetector(
                onTap: onResume,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
                  child: const Text('TIẾP TỤC ➔', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
        if (session != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Đang làm: ${session.topicName}', style: const TextStyle(color: Colors.white60, fontSize: 10)),
          ),
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({required this.title, required this.subtitle, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 2),
          ),
          child: Row(
            children: [
              Icon(icon, size: 35, color: color),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                    Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 14, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

