// lib/pages/main_page.dart
import 'package:flutter/material.dart';
import 'timer_page.dart';
import 'result_page.dart';
import 'settings_page.dart';
import '../services/notification_service.dart'; // ✅ 通知関連

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;
  late final TimerPage _timerPage;

  @override
  void initState() {
    super.initState();
    _initializeApp();

    // ✅ タイマー完了時に結果を保存
    _timerPage = TimerPage(
      onPointAdd: (praise) async {
        final now = DateTime.now();
        final achievedDays = await ResultPage.getAchievedDays();
        achievedDays.add(now);
        await ResultPage.saveAchievedDays(achievedDays);
        setState(() {}); // カレンダー再描画
      },
    );
  }

  /// アプリ起動時に通知など初期化
  Future<void> _initializeApp() async {
    await initNotification();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _timerPage,
      const ResultPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: Colors.blue,      // 選択中のアイコン・ラベルの色
  unselectedItemColor: Colors.grey,    // 選択されていないものの色
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'タイマー'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: '結果'),
         BottomNavigationBarItem(icon: Icon(Icons.notifications),label: '通知',
),
        ],
      ),
    );
  }
}