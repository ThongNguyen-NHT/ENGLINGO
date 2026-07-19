import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../mo_hinh/app_models.dart';
import '../quan_ly/user_progress.dart';
import 'flashcard_screen.dart';
import 'listening_screen.dart';

class TopicSelectionScreen extends StatelessWidget {
  final String mode; // 'flashcard' hoặc 'listening'

  const TopicSelectionScreen({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    bool isListening = mode == 'listening';

    return Scaffold(
      appBar: AppBar(
        title: Text(isListening ? 'Chọn chủ đề Luyện nghe' : 'Chọn chủ đề Flashcards'),
      ),
      body: Consumer<UserProgress>(
        builder: (context, userProgress, child) {
          final topics = userProgress.allTopics;
          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 0.85,
            ),
            itemCount: topics.length,
            itemBuilder: (context, index) {
              Topic topic = topics[index];
              int learnedCount = userProgress.getLearnedCountByTopic(topic.name, isListening);
              double progress = topic.words.isNotEmpty ? learnedCount / topic.words.length : 0.0;
              
              return InkWell(
                onTap: () {
                  if (mode == 'flashcard') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FlashcardScreen(words: topic.words, topicName: topic.name),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ListeningScreen(words: topic.words, topicName: topic.name),
                      ),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(20),
                child: Card(
                  color: Colors.white,
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          topic.icon,
                          style: const TextStyle(fontSize: 40),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          topic.name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$learnedCount/${topic.words.length} từ',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress == 1.0 ? Colors.green : (isListening ? Colors.pink : Colors.orange),
                            ),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

