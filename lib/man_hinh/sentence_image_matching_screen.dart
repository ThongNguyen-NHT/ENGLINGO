import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../mo_hinh/app_models.dart';
import '../quan_ly/user_progress.dart';

class SentenceImageMatchingScreen extends StatefulWidget {
  final List<Word> words;
  final String topicName;
  final List<String> initialMatchedSentences;

  const SentenceImageMatchingScreen({
    super.key,
    required this.words,
    required this.topicName,
    this.initialMatchedSentences = const [],
  });

  @override
  State<SentenceImageMatchingScreen> createState() => _SentenceImageMatchingScreenState();
}

class _SentenceImageMatchingScreenState extends State<SentenceImageMatchingScreen> {
  late List<Word> _selectedWords;
  late List<String> _sentences;
  late List<String> _vietnameseMeanings;

  String? _selectedSentence;
  String? _selectedVietnamese;

  final Set<String> _matchedSentences = {};
  final Set<String> _matchedVietnamese = {};

  @override
  void initState() {
    super.initState();
    _selectedWords = List.from(widget.words)..sort((a, b) => a.english.compareTo(b.english));
    _selectedWords = _selectedWords.take(min(8, _selectedWords.length)).toList();

    _sentences = _selectedWords.map((w) => w.example).toList()..shuffle();
    _vietnameseMeanings = _selectedWords.map((w) => w.vietnamese).toList()..shuffle();

    if (widget.initialMatchedSentences.isNotEmpty) {
      for (var sent in widget.initialMatchedSentences) {
        final word = _selectedWords.firstWhere((w) => w.example == sent);
        _matchedSentences.add(sent);
        _matchedVietnamese.add(word.vietnamese);
      }
    }
  }

  void _checkMatch() {
    if (_selectedSentence != null && _selectedVietnamese != null) {
      final word = _selectedWords.firstWhere((w) => w.example == _selectedSentence);
      if (word.vietnamese == _selectedVietnamese) {
        setState(() {
          _matchedSentences.add(_selectedSentence!);
          _matchedVietnamese.add(_selectedVietnamese!);
          _selectedSentence = null;
          _selectedVietnamese = null;
        });

        context.read<UserProgress>().saveVocabSession(
          widget.topicName,
          LessonStep.sentenceMatching,
          matchedIds: _matchedSentences.toList(),
        );

        if (_matchedSentences.length == _selectedWords.length) {
          _showCompletion();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không khớp rồi!'), duration: Duration(milliseconds: 500)),
        );
        setState(() {
          _selectedSentence = null;
          _selectedVietnamese = null;
        });
      }
    }
  }

  void _showCompletion() {
    context.read<UserProgress>().clearVocabSession();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Chúc mừng! 🏆'),
        content: const Text('Bạn đã hoàn thành trọn vẹn lộ trình học chủ đề này.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              context.read<UserProgress>().checkIn();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('HOÀN THÀNH & ĐIỂM DANH'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bài 3: Câu & Ý nghĩa - ${widget.topicName}'),
        backgroundColor: Colors.purple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(15.0),
            child: Text(
              'Nối câu ví dụ với ý nghĩa tiếng Việt',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: ListView(
                    padding: const EdgeInsets.all(10),
                    children: _sentences.map((s) => _buildSentenceItem(s)).toList(),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: ListView(
                    padding: const EdgeInsets.all(10),
                    children: _vietnameseMeanings.map((v) => _buildVietnameseItem(v)).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSentenceItem(String sentence) {
    bool isMatched = _matchedSentences.contains(sentence);
    bool isSelected = _selectedSentence == sentence;

    return GestureDetector(
      onTap: () {
        if (isMatched) return;
        setState(() {
          _selectedSentence = sentence;
          _checkMatch();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMatched ? Colors.green.shade50 : (isSelected ? Colors.purple.shade50 : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isMatched ? Colors.green : (isSelected ? Colors.purple : Colors.grey.shade300),
            width: 2,
          ),
        ),
        child: Text(
          sentence,
          style: TextStyle(fontSize: 13, color: isMatched ? Colors.green.shade800 : Colors.black87),
        ),
      ),
    );
  }

  Widget _buildVietnameseItem(String vietnamese) {
    bool isMatched = _matchedVietnamese.contains(vietnamese);
    bool isSelected = _selectedVietnamese == vietnamese;

    return GestureDetector(
      onTap: () {
        if (isMatched) return;
        setState(() {
          _selectedVietnamese = vietnamese;
          _checkMatch();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMatched ? Colors.green.shade50 : (isSelected ? Colors.purple.shade50 : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isMatched ? Colors.green : (isSelected ? Colors.purple : Colors.grey.shade300),
            width: 2,
          ),
        ),
        child: Text(
          vietnamese,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isMatched ? Colors.green.shade800 : Colors.black87),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

