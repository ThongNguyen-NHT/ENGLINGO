import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';
import 'package:provider/provider.dart';
import '../quan_ly/user_progress.dart';
import '../mo_hinh/app_models.dart';
import 'word_matching_screen.dart';

class FlashcardScreen extends StatefulWidget {
  final List<Word> words;
  final String topicName;

  const FlashcardScreen({super.key, required this.words, required this.topicName});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  int _currentIndex = 0;
  final Set<int> _viewedIndices = {};

  @override
  void initState() {
    super.initState();
    _markAsLearned(0);
    // Lưu session bắt đầu từ flashcards
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProgress>().saveVocabSession(widget.topicName, LessonStep.flashcards);
    });
  }

  void _markAsLearned(int index) {
    if (!_viewedIndices.contains(index)) {
      _viewedIndices.add(index);
      context.read<UserProgress>().markVocabAsLearned(
        widget.topicName,
        widget.words[index].english,
      );
    }
  }

  void _nextCard() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % widget.words.length;
      _markAsLearned(_currentIndex);
    });
  }

  void _prevCard() {
    setState(() {
      _currentIndex = (_currentIndex - 1 + widget.words.length) % widget.words.length;
      _markAsLearned(_currentIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    Word currentWord = widget.words[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Bài 1: Flashcards - ${widget.topicName}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Thẻ ${_currentIndex + 1} / ${widget.words.length}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FlipCard(
                front: _FlashcardSide(
                  text: currentWord.english,
                  color: Colors.orange.shade100,
                  textColor: Colors.orange.shade900,
                ),
                back: _FlashcardSide(
                  text: currentWord.vietnamese,
                  subtext: currentWord.example,
                  color: Colors.blue.shade100,
                  textColor: Colors.blue.shade900,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _prevCard,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                  child: const Icon(Icons.arrow_back),
                ),
                ElevatedButton(
                  onPressed: _nextCard,
                  child: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_currentIndex == widget.words.length - 1)
              ElevatedButton.icon(
                onPressed: () {
                  // Lưu trạng thái bước tiếp theo trước khi chuyển
                  context.read<UserProgress>().saveVocabSession(widget.topicName, LessonStep.wordMatching);

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WordMatchingScreen(
                        words: widget.words,
                        topicName: widget.topicName,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Tiếp theo: Bài tập nối từ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            const SizedBox(height: 10),
            const Text(
              'Chạm vào thẻ để xem nghĩa!',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashcardSide extends StatelessWidget {
  final String text;
  final String? subtext;
  final Color color;
  final Color textColor;

  const _FlashcardSide({
    required this.text,
    this.subtext,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtext != null) ...[
              const SizedBox(height: 20),
              Text(
                'Ví dụ:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor.withOpacity(0.7),
                ),
              ),
              Text(
                subtext!,
                style: TextStyle(
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                  color: textColor.withOpacity(0.9),
                ),
                textAlign: TextAlign.center,
              ),
            ]
          ],
        ),
      ),
    );
  }
}

