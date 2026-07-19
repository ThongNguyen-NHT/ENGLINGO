import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../mo_hinh/app_models.dart';
import '../quan_ly/user_progress.dart';

enum ReviewType { vocab, listening }

class ReviewQuestion {
  final Word word;
  final ReviewType type;
  final List<String> options;

  ReviewQuestion({required this.word, required this.type, required this.options});
}

class ReviewQuizScreen extends StatefulWidget {
  final List<Topic> allTopics;
  final int initialIndex;
  final int initialScore;

  const ReviewQuizScreen({
    super.key,
    required this.allTopics,
    this.initialIndex = 0,
    this.initialScore = 0,
  });

  @override
  State<ReviewQuizScreen> createState() => _ReviewQuizScreenState();
}

class _ReviewQuizScreenState extends State<ReviewQuizScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  late List<ReviewQuestion> _questions;
  late int _currentIndex;
  late int _score;
  bool _answered = false;
  String? _selectedOption;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _score = widget.initialScore;
    _generateQuestions();
    if (_questions[_currentIndex].type == ReviewType.listening) {
      _speakCurrent();
    }
  }

  void _generateQuestions() {
    final allWords = widget.allTopics.expand((t) => t.words).toList();
    final random = Random();
    _questions = [];

    // Tạo 25 câu hỏi ngẫu nhiên
    for (int i = 0; i < 25; i++) {
      Word word = allWords[random.nextInt(allWords.length)];
      ReviewType type = random.nextBool() ? ReviewType.vocab : ReviewType.listening;
      
      List<String> options = [word.vietnamese];
      List<Word> others = List.from(allWords)..removeWhere((w) => w.vietnamese == word.vietnamese);
      others.shuffle();
      for (int j = 0; j < 3; j++) {
        options.add(others[j].vietnamese);
      }
      options.shuffle();

      _questions.add(ReviewQuestion(word: word, type: type, options: options));
    }
  }

  Future<void> _speakCurrent() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.speak(_questions[_currentIndex].word.english);
  }

  void _checkAnswer(String option) {
    if (_answered) return;
    setState(() {
      _answered = true;
      _selectedOption = option;
      if (option == _questions[_currentIndex].word.vietnamese) {
        _score++;
      }
    });

    // Lưu trạng thái ngay khi trả lời xong
    context.read<UserProgress>().saveReviewSession(
      'Ôn tập tổng hợp',
      LessonStep.reviewQuiz,
      matchedIds: [(_currentIndex).toString(), _score.toString()],
    );
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _answered = false;
        _selectedOption = null;
      });
      
      // Cập nhật session cho câu tiếp theo
      context.read<UserProgress>().saveReviewSession(
        'Ôn tập tổng hợp',
        LessonStep.reviewQuiz,
        matchedIds: [_currentIndex.toString(), _score.toString()],
      );

      if (_questions[_currentIndex].type == ReviewType.listening) {
        _speakCurrent();
      }
    } else {
      _showResult();
    }
  }

  void _showResult() {
    context.read<UserProgress>().completeReview();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Hoàn thành Ôn tập! 🏆'),
        content: Text('Bạn đã đạt được $_score/25 điểm.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('TUYỆT VỜI'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bài tập Tổng hợp'),
        backgroundColor: Colors.indigo,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentIndex + 1) / 25,
              backgroundColor: Colors.indigo.shade50,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.indigo),
              minHeight: 10,
            ),
            const SizedBox(height: 20),
            Text('Câu hỏi ${_currentIndex + 1}/25', style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            
            if (q.type == ReviewType.listening) ...[
              IconButton(
                icon: const Icon(Icons.volume_up, size: 80, color: Colors.indigo),
                onPressed: _speakCurrent,
              ),
              const Text('Nghe và chọn nghĩa đúng'),
            ] else ...[
              Text(
                q.word.english,
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.indigo),
                textAlign: TextAlign.center,
              ),
              const Text('Từ này có nghĩa là gì?'),
            ],

            const Spacer(),
            ...q.options.map((opt) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _checkAnswer(opt),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _answered
                            ? (opt == q.word.vietnamese
                                ? Colors.green
                                : (opt == _selectedOption ? Colors.red : Colors.white))
                            : Colors.white,
                        foregroundColor: _answered && (opt == q.word.vietnamese || opt == _selectedOption)
                            ? Colors.white
                            : Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: const BorderSide(color: Colors.indigo),
                      ),
                      child: Text(opt, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                )),
            
            const SizedBox(height: 20),
            if (_answered)
              ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15)),
                child: Text(_currentIndex == 24 ? 'XEM KẾT QUẢ' : 'CÂU TIẾP THEO'),
              ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

