import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../quan_ly/user_progress.dart';
import '../du_lieu/mock_data.dart';
import '../mo_hinh/app_models.dart';
import 'quiz_screen.dart';

class QuizSelectionScreen extends StatelessWidget {
  const QuizSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProgress = Provider.of<UserProgress>(context);
    final topics = userProgress.allTopics;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn chế độ Quiz'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nút Random Tất cả
            _buildRandomAllButton(context, topics),
            const SizedBox(height: 30),
            const Text(
              'Luyện tập theo chủ đề',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // Danh sách các chủ đề
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.1,
              ),
              itemCount: topics.length,
              itemBuilder: (context, index) {
                Topic topic = topics[index];
                return _buildTopicItem(context, topic);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRandomAllButton(BuildContext context, List<Topic> topics) {
    return InkWell(
      onTap: () {
        final allWords = topics.expand((t) => t.words).toList();
        final questions = MockData.generateQuiz(allWords, count: 15);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QuizScreen(questions: questions, title: 'Quiz Ngẫu Nhiên 🎲'),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.blue, Colors.purple],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shuffle, color: Colors.white, size: 40),
            SizedBox(width: 20),
            Text(
              'Trộn ngẫu nhiên',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicItem(BuildContext context, Topic topic) {
    return InkWell(
      onTap: () {
        final questions = MockData.generateQuiz(topic.words, count: 10);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QuizScreen(questions: questions, title: 'Quiz: ${topic.name}'),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(topic.icon, style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 10),
            Text(
              topic.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

