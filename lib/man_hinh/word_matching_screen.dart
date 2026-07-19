import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../mo_hinh/app_models.dart';
import '../quan_ly/user_progress.dart';
import 'sentence_image_matching_screen.dart';

class WordMatchingScreen extends StatefulWidget {
  final List<Word> words;
  final String topicName;
  final List<String> initialMatchedEnglish;

  const WordMatchingScreen({
    super.key,
    required this.words,
    required this.topicName,
    this.initialMatchedEnglish = const [],
  });

  @override
  State<WordMatchingScreen> createState() => _WordMatchingScreenState();
}

class _WordMatchingScreenState extends State<WordMatchingScreen> {
  late List<String> _englishWords;
  late List<String> _vietnameseWords;
  
  String? _selectedEnglish;
  String? _selectedVietnamese;
  
  final Set<String> _matchedEnglish = {};
  final Set<String> _matchedVietnamese = {};

  @override
  void initState() {
    super.initState();
    _englishWords = widget.words.map((w) => w.english).toList()..shuffle();
    _vietnameseWords = widget.words.map((w) => w.vietnamese).toList()..shuffle();
    
    if (widget.initialMatchedEnglish.isNotEmpty) {
      for (var eng in widget.initialMatchedEnglish) {
        final word = widget.words.firstWhere((w) => w.english == eng);
        _matchedEnglish.add(eng);
        _matchedVietnamese.add(word.vietnamese);
      }
    }
  }

  void _onEnglishSelected(String word) {
    if (_matchedEnglish.contains(word)) return;
    setState(() {
      _selectedEnglish = word;
      _checkMatch();
    });
  }

  void _onVietnameseSelected(String word) {
    if (_matchedVietnamese.contains(word)) return;
    setState(() {
      _selectedVietnamese = word;
      _checkMatch();
    });
  }

  void _checkMatch() {
    if (_selectedEnglish != null && _selectedVietnamese != null) {
      final word = widget.words.firstWhere((w) => w.english == _selectedEnglish);
      if (word.vietnamese == _selectedVietnamese) {
        setState(() {
          _matchedEnglish.add(_selectedEnglish!);
          _matchedVietnamese.add(_selectedVietnamese!);
          _selectedEnglish = null;
          _selectedVietnamese = null;
        });
        
        context.read<UserProgress>().saveVocabSession(
          widget.topicName,
          LessonStep.wordMatching,
          matchedIds: _matchedEnglish.toList(),
        );

        if (_matchedEnglish.length == widget.words.length) {
          _showSuccess();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sai rồi, thử lại nhé!'), duration: Duration(milliseconds: 500)),
        );
        setState(() {
          _selectedEnglish = null;
          _selectedVietnamese = null;
        });
      }
    }
  }

  void _showSuccess() {
    context.read<UserProgress>().saveVocabSession(widget.topicName, LessonStep.sentenceMatching);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Tuyệt vời! 🎉'),
        content: const Text('Bạn đã nối đúng tất cả các từ. Sẵn sàng cho thử thách tiếp theo chưa?'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => SentenceImageMatchingScreen(
                    words: widget.words,
                    topicName: widget.topicName,
                  ),
                ),
              );
            },
            child: const Text('BÀI TIẾP THEO'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bài 2: Nối từ - ${widget.topicName}'),
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: Row(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(10),
              children: _englishWords.map((word) => _buildItem(word, true)).toList(),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(10),
              children: _vietnameseWords.map((word) => _buildItem(word, false)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(String word, bool isEnglish) {
    bool isMatched = isEnglish ? _matchedEnglish.contains(word) : _matchedVietnamese.contains(word);
    bool isSelected = isEnglish ? _selectedEnglish == word : _selectedVietnamese == word;

    return GestureDetector(
      onTap: () => isEnglish ? _onEnglishSelected(word) : _onVietnameseSelected(word),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isMatched 
              ? Colors.green.withOpacity(0.3) 
              : (isSelected ? Colors.blue.withOpacity(0.2) : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isMatched ? Colors.green : (isSelected ? Colors.blue : Colors.grey.shade300),
            width: 2,
          ),
        ),
        child: Text(
          word,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isMatched ? Colors.green.shade700 : Colors.black87,
            decoration: isMatched ? TextDecoration.lineThrough : null,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

