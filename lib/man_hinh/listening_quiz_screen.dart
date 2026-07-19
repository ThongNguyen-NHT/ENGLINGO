import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../mo_hinh/app_models.dart';
import '../quan_ly/user_progress.dart';

class ListeningQuizScreen extends StatefulWidget {
  final List<Word> words;
  final String topicName;
  final int initialIndex;
  final int initialScore;

  const ListeningQuizScreen({
    super.key,
    required this.words,
    required this.topicName,
    this.initialIndex = 0,
    this.initialScore = 0,
  });

  @override
  State<ListeningQuizScreen> createState() => _ListeningQuizScreenState();
}

class _ListeningQuizScreenState extends State<ListeningQuizScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  late int _currentIndex;
  late int _score;
  late List<String> _options;
  bool _answered = false;
  String? _selectedOption;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _score = widget.initialScore;
    _prepareQuestion();
    _speakCurrentWord();
  }

  void _prepareQuestion() {
    _answered = false;
    _selectedOption = null;
    Word correctWord = widget.words[_currentIndex];
    
    List<String> options = [correctWord.vietnamese];
    List<Word> others = List.from(widget.words)..removeWhere((w) => w.vietnamese == correctWord.vietnamese);
    others.shuffle();
    for (var i = 0; i < min(3, others.length); i++) {
      options.add(others[i].vietnamese);
    }
    options.shuffle();
    _options = options;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProgress>().saveListeningSession(
        widget.topicName,
        LessonStep.listeningQuiz,
        matchedIds: [_currentIndex.toString(), _score.toString()],
      );
    });
  }

  Future<void> _speakCurrentWord() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.speak(widget.words[_currentIndex].english);
  }

  void _checkAnswer(String option) {
    if (_answered) return;
    setState(() {
      _answered = true;
      _selectedOption = option;
      if (option == widget.words[_currentIndex].vietnamese) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < widget.words.length - 1) {
      setState(() {
        _currentIndex++;
        _prepareQuestion();
      });
      _speakCurrentWord();
    } else {
      _showResult();
    }
  }

  void _showResult() {
    context.read<UserProgress>().clearListeningSession();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Kết quả nghe 🎧'),
        content: Text('Bạn đã nghe đúng $_score/${widget.words.length} từ!'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('HOÀN THÀNH'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Word currentWord = widget.words[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Nghe & Chọn Nghĩa: ${widget.topicName}'),
        backgroundColor: Colors.pink,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentIndex + 1) / widget.words.length,
              backgroundColor: Colors.pink.shade50,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.pink),
            ),
            const SizedBox(height: 30),
            Text('Câu hỏi ${_currentIndex + 1}/${widget.words.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            GestureDetector(
              onTap: _speakCurrentWord,
              child: Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(color: Colors.pink.shade100, shape: BoxShape.circle),
                child: const Icon(Icons.volume_up, size: 80, color: Colors.pink),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Chạm vào loa để nghe lại'),
            const Spacer(),
            ..._options.map((option) => Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _checkAnswer(option),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _answered
                            ? (option == currentWord.vietnamese ? Colors.green : (option == _selectedOption ? Colors.red : Colors.white))
                            : Colors.white,
                        foregroundColor: _answered && (option == currentWord.vietnamese || option == _selectedOption) ? Colors.white : Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: BorderSide(color: Colors.pink.shade200),
                      ),
                      child: Text(option, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                )),
            if (_answered)
              ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                child: Text(_currentIndex == widget.words.length - 1 ? 'XEM KẾT QUẢ' : 'CÂU TIẾP THEO'),
              ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

