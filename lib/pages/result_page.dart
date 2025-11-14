// lib/pages/result_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({super.key});

  @override
  State<ResultPage> createState() => _ResultPageState();

  /// 🔹 達成日を保存
  static Future<void> saveAchievedDays(List<DateTime> dates) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> stored = dates.map((d) => d.toIso8601String()).toList();
    await prefs.setStringList('achieved_days', stored);
  }

  /// 🔹 保存された達成日を取得
  static Future<List<DateTime>> getAchievedDays() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> stored = prefs.getStringList('achieved_days') ?? [];
    return stored.map((s) => DateTime.parse(s)).toList();
  }
}

class _ResultPageState extends State<ResultPage> {
  List<DateTime> allAchievedDays = [];
  DateTime currentMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadAchievedDays();
  }

  Future<void> _loadAchievedDays() async {
    allAchievedDays = await ResultPage.getAchievedDays();
    setState(() {});
  }

  /// 🔹 今表示している月のデータを取得
  List<DateTime> get currentMonthDays {
    return allAchievedDays.where((d) =>
        d.year == currentMonth.year && d.month == currentMonth.month).toList();
  }

  /// 🔹 日付をタップしたときの処理（達成 ⇄ 解除）
  Future<void> _toggleAchieved(DateTime date) async {
    final exists = allAchievedDays.any((d) =>
        d.year == date.year && d.month == date.month && d.day == date.day);

    setState(() {
      if (exists) {
        allAchievedDays.removeWhere((d) =>
            d.year == date.year && d.month == date.month && d.day == date.day);
      } else {
        allAchievedDays.add(date);
      }
    });

    await ResultPage.saveAchievedDays(allAchievedDays);
  }

  /// 🔹 前の月へ
  void _goToPreviousMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    });
  }

  /// 🔹 次の月へ
  void _goToNextMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(currentMonth.year, currentMonth.month, 1);
    final lastDayOfMonth =
        DateTime(currentMonth.year, currentMonth.month + 1, 0);

    const weekDays = ['日', '月', '火', '水', '木', '金', '土'];

    List<Widget> dayWidgets = [];

    // 🔹 月初の空白を追加
    for (int i = 0; i < firstDayOfMonth.weekday % 7; i++) {
      dayWidgets.add(Container());
    }

    // 🔹 各日を描画
    for (int day = 1; day <= lastDayOfMonth.day; day++) {
      final date = DateTime(currentMonth.year, currentMonth.month, day);
      final achieved = allAchievedDays.any((d) =>
          d.year == date.year && d.month == date.month && d.day == date.day);

      dayWidgets.add(
        GestureDetector(
          onTap: () => _toggleAchieved(date),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: achieved ? Colors.orange : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: achieved ? Colors.orange : Colors.grey,
                width: 1.2,
              ),
              boxShadow: achieved
                  ? [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ]
                  : [],
            ),
            alignment: Alignment.center,
            child: Text(
              day.toString(),
              style: TextStyle(
                fontSize: 18,
                color: achieved ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
         title: const Text(
    '結果',
    style: TextStyle(
      color: Color.fromARGB(255, 0, 0, 0),   // 文字色
      fontSize: 28,           // フォントサイズ
      fontWeight: FontWeight.bold, // 太字にする場合
    ),
  ), backgroundColor: const Color.fromARGB(255, 255, 255, 255), // AppBarの背景色
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAchievedDays,
            tooltip: '再読み込み',
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.blue[50]),
        child: Column(
          children: [
            // 🔹 月切り替え部分
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _goToPreviousMonth,
                  icon: const Icon(Icons.arrow_left, size: 32),
                ),
                Text(
                  '${currentMonth.year}年${currentMonth.month}月',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _goToNextMonth,
                  icon: const Icon(Icons.arrow_right, size: 32),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // 🔹 曜日ヘッダー
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: weekDays
                  .map(
                    (d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 8),

            // 🔹 カレンダー本体（日付）
            Expanded(
              child: GridView.count(
                crossAxisCount: 7,
                children: dayWidgets,
              ),
            ),
          ],
        ),
      ),
    );
  }
}