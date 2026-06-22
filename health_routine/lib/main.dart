import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '건강 루틴 체크',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: HealthRoutinePage(
        isDarkMode: isDarkMode,
        onToggleDarkMode: () => setState(() => isDarkMode = !isDarkMode),
      ),
    );
  }
}

class Habit {
  String emoji;
  String title;
  String subtitle;
  bool isDone;

  Habit({
    required this.emoji,
    required this.title,
    required this.subtitle,
    this.isDone = false,
  });
}

class HealthRoutinePage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleDarkMode;

  const HealthRoutinePage({
    super.key,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  });

  @override
  State<HealthRoutinePage> createState() => _HealthRoutinePageState();
}

class _HealthRoutinePageState extends State<HealthRoutinePage>
    with TickerProviderStateMixin {
  List<Habit> habits = [
    Habit(emoji: '💧', title: '물 8잔 마시기', subtitle: '하루 2L 목표'),
    Habit(emoji: '🏃', title: '30분 운동하기', subtitle: '걷기, 달리기, 스트레칭'),
    Habit(emoji: '🥗', title: '채소 먹기', subtitle: '한 끼 이상 채소 포함'),
    Habit(emoji: '😴', title: '7시간 수면', subtitle: '밤 11시 이전 취침'),
    Habit(emoji: '📵', title: '스마트폰 줄이기', subtitle: '취침 1시간 전 금지'),
    Habit(emoji: '🧘', title: '명상 or 스트레칭', subtitle: '하루 10분'),
  ];

  // 날짜별 기록
  final Map<String, int> history = {};
  late AnimationController _celebrationController;
  late Animation<double> _celebrationAnimation;
  bool _showCelebration = false;
  bool _wasCompleted = false;

  String get todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  int get completedCount => habits.where((h) => h.isDone).length;
  double get progress => habits.isEmpty ? 0 : completedCount / habits.length;

  String get motivationMessage {
    if (progress == 1.0) return '🎉 오늘 모든 루틴 완료! 최고예요!';
    if (progress >= 0.5) return '💪 절반 이상 완료! 잘 하고 있어요!';
    if (progress > 0) return '🌱 좋은 시작이에요! 계속해봐요!';
    return '👋 오늘의 건강 루틴을 시작해봐요!';
  }

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _celebrationAnimation = CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  void _toggleHabit(int index) {
    setState(() {
      habits[index].isDone = !habits[index].isDone;
      final nowCompleted = progress == 1.0;
      if (nowCompleted && !_wasCompleted) {
        _showCelebration = true;
        _celebrationController.forward(from: 0);
        history[todayKey] = completedCount;
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _showCelebration = false);
        });
      }
      _wasCompleted = nowCompleted;
      history[todayKey] = completedCount;
    });
  }

  void _addHabitDialog() {
    String emoji = '⭐';
    String title = '';
    String subtitle = '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('새 습관 추가'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: '이모지 (예: 🏋️)'),
              onChanged: (v) => emoji = v,
              controller: TextEditingController(text: emoji),
            ),
            TextField(
              decoration: const InputDecoration(labelText: '습관 이름'),
              onChanged: (v) => title = v,
            ),
            TextField(
              decoration: const InputDecoration(labelText: '설명'),
              onChanged: (v) => subtitle = v,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              if (title.isNotEmpty) {
                setState(() {
                  habits.add(
                    Habit(emoji: emoji, title: title, subtitle: subtitle),
                  );
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }

  void _showHistoryDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('📅 날짜별 기록'),
        content: SizedBox(
          width: 300,
          child: history.isEmpty
              ? const Text('아직 기록이 없어요!\n습관을 완료해보세요 😊')
              : ListView(
                  shrinkWrap: true,
                  children: history.entries
                      .toList()
                      .reversed
                      .map(
                        (e) => ListTile(
                          leading: const Icon(
                            Icons.calendar_today,
                            color: Colors.green,
                          ),
                          title: Text(e.key),
                          trailing: Text(
                            '${e.value}/${habits.length} 완료',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF1A1A2E)
          : const Color(0xFFF5FFF5),
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text(
          '🌿 오늘의 건강 루틴',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
            ),
            onPressed: widget.onToggleDarkMode,
            tooltip: '다크모드',
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.white),
            onPressed: _showHistoryDialog,
            tooltip: '기록 보기',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                for (var h in habits) {
                  h.isDone = false;
                }
                _wasCompleted = false;
              });
            },
            tooltip: '초기화',
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // 진행률 카드
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF16213E) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      motivationMessage,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: Colors.green.shade100,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.green.shade400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$completedCount / ${habits.length} 완료',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              // 습관 목록
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: habits.length,
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    return Dismissible(
                      key: Key(habit.title + index.toString()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        setState(() => habits.removeAt(index));
                      },
                      child: GestureDetector(
                        onTap: () => _toggleHabit(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: habit.isDone
                                ? Colors.green.shade50
                                : (isDark
                                      ? const Color(0xFF16213E)
                                      : Colors.white),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: habit.isDone
                                  ? Colors.green.shade300
                                  : Colors.grey.shade400,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                habit.emoji,
                                style: const TextStyle(fontSize: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      habit.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        decoration: habit.isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: habit.isDone
                                            ? Colors.grey
                                            : (isDark
                                                  ? Colors.white
                                                  : Colors.black87),
                                      ),
                                    ),
                                    Text(
                                      habit.subtitle,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                habit.isDone
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: habit.isDone
                                    ? Colors.green
                                    : Colors.grey.shade400,
                                size: 26,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          // 축하 애니메이션
          if (_showCelebration)
            Center(
              child: ScaleTransition(
                scale: _celebrationAnimation,
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.5),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🎊', style: TextStyle(fontSize: 60)),
                      SizedBox(height: 12),
                      Text(
                        '모든 루틴 완료!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '오늘도 최고예요!',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addHabitDialog,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
