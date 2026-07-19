import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../mo_hinh/app_models.dart';
import '../quan_ly/user_progress.dart';
import 'listening_quiz_screen.dart';

class ListeningScreen extends StatefulWidget {
  final List<Word> words;
  final String topicName;

  const ListeningScreen({super.key, required this.words, required this.topicName});

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  final FlutterTts _flutterTts = FlutterTts();

  Future<void> _speak(String text, String wordEnglish) async {
    try {
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.speak(text);
      
      if (mounted) {
        context.read<UserProgress>().markListeningAsLearned(widget.topicName, wordEnglish);
      }
    } catch (e) {
      debugPrint("TTS Error: $e");
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Luyện nghe: ${widget.topicName}'),
        backgroundColor: Colors.pink,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: widget.words.length,
        itemBuilder: (context, index) {
          Word word = widget.words[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 15),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.volume_up, color: Colors.pink),
              ),
              title: Text(
                word.english,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(word.vietnamese),
              trailing: const Icon(Icons.play_circle_fill, color: Colors.pink),
              onTap: () => _speak(word.english, word.english),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton.icon(
          onPressed: () {
            // Khi bắt đầu bài tập nghe, lưu session step listeningQuiz
            context.read<UserProgress>().saveListeningSession(widget.topicName, LessonStep.listeningQuiz);

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ListeningQuizScreen(words: widget.words, topicName: widget.topicName),
              ),
            );
          },
          icon: const Icon(Icons.quiz),
          label: const Text('BẮT ĐẦU BÀI TẬP NGHE'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }
}

