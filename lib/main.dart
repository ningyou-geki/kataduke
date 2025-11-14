import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'app.dart';
import 'package:provider/provider.dart';
import 'pages/timer_service.dart';

// 通知プラグインのインスタンス
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // タイムゾーン初期化
  tz.initializeTimeZones();

  // 🔔 Android 初期設定
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  // 🔔 iOS 初期設定（これがないと iOS でエラー）
  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  // 🔔 両OSまとめた設定
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  // 🔔 初期化（クリック時の挙動もここで設定可能）
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // アプリ起動
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TimerService()),
      ],
      child: const CleanHabitApp(),
    ),
  );
}