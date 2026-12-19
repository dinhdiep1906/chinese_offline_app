import 'package:flutter/material.dart';
import 'screens/lesson_detail_screen.dart';
import 'services/db_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChineseOfflineApp());
}

class ChineseOfflineApp extends StatelessWidget {
  const ChineseOfflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tự Học Tiếng Trung Offline',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const RoadmapScreen(),
    );
  }
}

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key});

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  List<Map<String, dynamic>> _lessons = [];

  @override
  void initState() {
    super.initState();
    _refreshLessons();
  }

  Future<void> _refreshLessons() async {
    final data = await DbService.getLessons();
    setState(() => _lessons = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lộ Trình Tự Học Tiếng Trung'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _lessons.length,
        itemBuilder: (ctx, i) {
          final lesson = _lessons[i];
          final unlocked = (lesson['is_unlocked'] as int) == 1;
          final bestScore = lesson['best_score'] as int;

          return Card(
            elevation: unlocked ? 2 : 0,
            color: unlocked ? Colors.white : Colors.grey.shade200,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: unlocked ? Colors.red.shade700 : Colors.grey,
                foregroundColor: Colors.white,
                child: Icon(unlocked ? Icons.lock_open : Icons.lock),
              ),
              title: Text(
                lesson['title'],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: unlocked ? Colors.black : Colors.grey.shade600,
                ),
              ),
              subtitle: Text(
                unlocked
                    ? '${lesson['subtitle']}\nĐiểm cao nhất: $bestScore%'
                    : 'Hoàn thành bài trước (>= 80%) để mở khóa',
              ),
              isThreeLine: true,
              trailing: unlocked ? const Icon(Icons.arrow_forward_ios) : null,
              onTap: () async {
                if (!unlocked) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bạn cần thi đạt bài trước để mở khóa bài này!')),
                  );
                  return;
                }
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LessonDetailScreen(lesson: lesson)),
                );
                _refreshLessons();
              },
            ),
          );
        },
      ),
    );
  }
}
