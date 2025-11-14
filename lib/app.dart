import 'package:flutter/material.dart';
import 'pages/main_page.dart';

class CleanHabitApp extends StatelessWidget {
  const CleanHabitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '片付け習慣化アプリ',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MainPage(),
    );
  }
}