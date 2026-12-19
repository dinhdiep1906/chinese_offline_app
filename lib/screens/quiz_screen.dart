import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../services/tts_service.dart';

class QuizScreen extends StatefulWidget {
  final int lessonId;
  final String lessonTitle;

  const QuizScreen({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Map<String, dynamic>> _questions = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final data = await DbService.getQuizzesByLesson(widget.lessonId);
    setState(() {
      _questions = data;
      _loading = false;
    });
    if (_questions.isNotEmpty && _questions[0]['audio_text'] != null) {
      TtsService.speak(_questions[0]['audio_text']);
    }
  }

  void _submitAnswer(int index) {
    if (_answered) return;
    final correct = _questions[_currentIndex]['correct_index'] as int;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == correct) _correctCount++;
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
      final audio = _questions[_currentIndex]['audio_text'];
      if (audio != null) TtsService.speak(audio);
    } else {
      final scorePercent = ((_correctCount / _questions.length) * 100).round();
      final unlocked = await DbService.completeLessonAndUnlockNext(
        lessonId: widget.lessonId,
        scorePercent: scorePercent,
      );
      if (!mounted) return;
      _showResultDialog(scorePercent, unlocked);
    }
  }

  void _showResultDialog(int scorePercent, bool unlocked) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(unlocked ? 'Chúc mừng! Đã đạt bài học' : 'Chưa đạt yêu cầu'),
        content: Text(
          'Bạn trả lời đúng $_correctCount/${_questions.length} câu ($scorePercent%).\n\n'
          '${unlocked ? "Bài học tiếp theo đã được mở khóa!" : "Cần đạt tối thiểu 80% để mở khóa bài tiếp theo. Hãy ôn lại và thử lại nhé!"}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop(unlocked);
            },
            child: const Text('Quay lại lộ trình'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kiểm tra')),
        body: const Center(child: Text('Chưa có câu hỏi cho bài này.')),
      );
    }

    final q = _questions[_currentIndex];
    final options = [q['option_a'], q['option_b'], q['option_c'], q['option_d']];
    final correctIndex = q['correct_index'] as int;

    return Scaffold(
      appBar: AppBar(
        title: Text('Kiểm tra (${_currentIndex + 1}/${_questions.length})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: (_currentIndex + 1) / _questions.length),
            const SizedBox(height: 20),
            Text(
              q['prompt'],
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            if (q['audio_text'] != null) ...[
              const SizedBox(height: 12),
              Center(
                child: ElevatedButton.icon(
                  onPressed: () => TtsService.speak(q['audio_text']),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Nghe lại âm thanh'),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ...List.generate(4, (i) {
              Color? tileColor;
              if (_answered) {
                if (i == correctIndex) {
                  tileColor = Colors.green.shade100;
                } else if (i == _selectedOption) {
                  tileColor = Colors.red.shade100;
                }
              }
              return Card(
                color: tileColor,
                child: ListTile(
                  title: Text(options[i], style: const TextStyle(fontSize: 18)),
                  onTap: () => _submitAnswer(i),
                ),
              );
            }),
            const Spacer(),
            if (_answered)
              ElevatedButton(
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: _nextQuestion,
                child: Text(
                  _currentIndex == _questions.length - 1 ? 'Xem kết quả' : 'Câu tiếp theo',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
