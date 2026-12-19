import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../services/db_service.dart';
import '../services/tts_service.dart';
import '../widgets/hanzi_canvas.dart';
import 'quiz_screen.dart';

class LessonDetailScreen extends StatefulWidget {
  final Map<String, dynamic> lesson;
  const LessonDetailScreen({super.key, required this.lesson});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  List<Map<String, dynamic>> _vocab = [];
  List<Map<String, dynamic>> _dialogues = [];
  int _selectedWriteIndex = 0;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  bool _isRecording = false;
  String? _recordedFilePath;

  @override
  void initState() {
    super.initState();
    _loadLessonContent();
  }

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadLessonContent() async {
    final v = await DbService.getVocabByLesson(widget.lesson['id']);
    final d = await DbService.getDialoguesByLesson(widget.lesson['id']);
    setState(() {
      _vocab = v;
      _dialogues = d;
    });
  }

  Future<void> _toggleRecord() async {
    if (_isRecording) {
      final path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _recordedFilePath = path;
      });
    } else {
      if (await _recorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/shadowing_practice.m4a';
        await _recorder.start(const RecordConfig(), path: filePath);
        setState(() => _isRecording = true);
      }
    }
  }

  Future<void> _playRecorded() async {
    if (_recordedFilePath != null && File(_recordedFilePath!).existsSync()) {
      await _player.play(DeviceFileSource(_recordedFilePath!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.lesson['title']),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.menu_book), text: '1. Từ vựng'),
              Tab(icon: Icon(Icons.record_voice_over), text: '2. Nghe & Nói'),
              Tab(icon: Icon(Icons.draw), text: '3. Tập viết'),
              Tab(icon: Icon(Icons.quiz), text: '4. Kiểm tra'),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildVocabTab(),
            _buildSpeakingTab(),
            _buildWritingTab(),
            _buildQuizIntroTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildVocabTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _vocab.length,
      itemBuilder: (ctx, i) {
        final item = _vocab[i];
        return Card(
          child: ListTile(
            title: Row(
              children: [
                Text(item['hanzi'], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Text(item['pinyin'], style: TextStyle(fontSize: 17, color: Colors.red.shade700)),
              ],
            ),
            subtitle: Text('${item['meaning_vi']} (Hán-Việt: ${item['han_viet']})'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Đọc chậm',
                  icon: const Icon(Icons.slow_motion_video),
                  onPressed: () => TtsService.speak(item['hanzi'], rate: 0.25),
                ),
                IconButton(
                  tooltip: 'Đọc chuẩn',
                  icon: const Icon(Icons.volume_up),
                  onPressed: () => TtsService.speak(item['hanzi'], rate: 0.45),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpeakingTab() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _dialogues.length,
            itemBuilder: (ctx, i) {
              final d = _dialogues[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(d['speaker'])),
                  title: Text(d['hanzi'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  subtitle: Text('${d['pinyin']}\n${d['meaning_vi']}'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.volume_up, color: Colors.blue),
                    onPressed: () => TtsService.speak(d['hanzi']),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey.shade100,
          child: Column(
            children: [
              const Text('Luyện nói nhại theo (Ghi âm & tự nghe lại):', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isRecording ? Colors.red : Colors.teal,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _toggleRecord,
                    icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                    label: Text(_isRecording ? 'Dừng ghi âm' : 'Ghi âm giọng bạn'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _recordedFilePath != null && !_isRecording ? _playRecorded : null,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Nghe lại'),
                  ),
                ],
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildWritingTab() {
    if (_vocab.isEmpty) return const SizedBox.shrink();
    final chars = _vocab.expand((v) => (v['hanzi'] as String).split('')).toSet().toList();
    final currentChar = chars[_selectedWriteIndex % chars.length];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            children: List.generate(chars.length, (i) {
              return ChoiceChip(
                label: Text(chars[i], style: const TextStyle(fontSize: 20)),
                selected: _selectedWriteIndex == i,
                onSelected: (_) => setState(() => _selectedWriteIndex = i),
              );
            }),
          ),
          const SizedBox(height: 16),
          HanziCanvas(character: currentChar),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => TtsService.speak(currentChar),
            icon: const Icon(Icons.volume_up),
            label: Text('Nghe phát âm chữ "$currentChar"'),
          )
        ],
      ),
    );
  }

  Widget _buildQuizIntroTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_outlined, size: 72, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Kiểm tra tổng hợp cuối bài',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bài kiểm tra gồm phần Nghe hiểu và Đọc hiểu từ vựng đã học.\nĐạt tối thiểu 80% để mở khóa bài tiếp theo.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
              onPressed: () async {
                final unlocked = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(
                      lessonId: widget.lesson['id'],
                      lessonTitle: widget.lesson['title'],
                    ),
                  ),
                );
                if (unlocked == true && mounted) {
                  Navigator.pop(context, true);
                }
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Bắt đầu làm bài kiểm tra', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
