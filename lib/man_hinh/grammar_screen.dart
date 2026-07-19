import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../quan_ly/user_progress.dart';
import '../mo_hinh/app_models.dart';

class GrammarScreen extends StatelessWidget {
  const GrammarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ngữ pháp 📚'),
        backgroundColor: Colors.green,
      ),
      body: Consumer<UserProgress>(
        builder: (context, userProgress, child) {
          final lessons = userProgress.allGrammarLessons;
          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              GrammarLesson lesson = lessons[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ExpansionTile(
                  title: Text(
                    lesson.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  subtitle: Text(lesson.description),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSection('📐 Công thức:', lesson.content),
                          const SizedBox(height: 15),
                          _buildSection('💡 Ví dụ:', 'Xem kỹ các câu ví dụ trong phần công thức để áp dụng thực tế.'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
          ),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 15, height: 1.5)),
        ],
      ),
    );
  }
}

