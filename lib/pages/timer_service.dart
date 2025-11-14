import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
import 'dart:async';

class TimerService extends ChangeNotifier {
  int timeLeft = 300; // 5分
  Timer? _timer;
  String praise = '';
  final List<String> praiseList = [
    'よくやった！たった1分でも動けたね！',
    'すごい集中力だ！',
    '部屋が少しスッキリ！その調子！',
    '毎日続けてる！君の習慣力、尊敬する！',
    'まだやれる！その気持ちがかっこいい！'
  ];

  bool get isRunning => _timer != null;

  void start() {
    if (_timer != null) return; // すでに動いている

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (timeLeft > 0) {
        timeLeft--;
        notifyListeners();
      } else {
        _finish();
      }
    });
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void reset() {
    stop();
    timeLeft = 300;
    praise = '';
    notifyListeners();
  }

  void _finish() {
    praise = (praiseList..shuffle()).first;
    stop();
    timeLeft = 300;
    notifyListeners();
    // ここで必要なら保存処理や onPointAdd コールバックを呼ぶ
  }

  String formatTime() {
    final m = (timeLeft ~/ 60).toString().padLeft(1, '0');
    final s = (timeLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
