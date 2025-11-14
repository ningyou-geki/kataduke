import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// 通知プラグイン（全体で使う共通インスタンス）
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
    

/// 🔧 通知の初期化（アプリ起動時に1回だけ呼ぶ）
Future<void> initNotification() async {
  // Android 設定
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

  // iOS 設定（DarwinInitializationSettings）
  const iosInit = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  // 共通設定
  const initSettings = InitializationSettings(
    android: androidInit,
    iOS: iosInit,
  );

  // 初期化
  await flutterLocalNotificationsPlugin.initialize(initSettings);

  // タイムゾーンを初期化（重要）
  tz.initializeTimeZones();
tz.setLocalLocation(tz.getLocation('Asia/Tokyo'));
}

/// 🕐 指定時刻の「5分前」に通知をスケジュール
Future<void> scheduleFiveMinutesBefore(TimeOfDay targetTime) async {
  final now = tz.TZDateTime.now(tz.local);

  // ユーザーが指定した時刻を今日の日付で作成
  tz.TZDateTime targetDate = tz.TZDateTime(
    tz.local,
    now.year,
    now.month,
    now.day,
    targetTime.hour,
    targetTime.minute,
  );

  // 5分前の時刻を計算
  tz.TZDateTime notifyTime =
      targetDate.subtract(const Duration(minutes: 5));

  // すでに過ぎていたら翌日に設定
  if (notifyTime.isBefore(now)) {
    targetDate = targetDate.add(const Duration(days: 1));
    notifyTime = targetDate.subtract(const Duration(minutes: 5));
  }

  // 表示用に「08:30」形式に整形
  final formattedTime =
      '${targetTime.hour.toString().padLeft(2, '0')}:${targetTime.minute.toString().padLeft(2, '0')}';

  await flutterLocalNotificationsPlugin.zonedSchedule(
    1,
    'もうすぐ片付けタイム！',
    '$formattedTime の5分前です！準備しましょう！',
    notifyTime,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'reminder_channel_id',
        'リマインダー通知',
        channelDescription: '設定時刻の5分前に通知',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    androidAllowWhileIdle: true,
    matchDateTimeComponents: DateTimeComponents.time, // 毎日同じ時刻に通知
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );
}

/// 🔔 テスト用（5秒後に通知）
Future<void> showTestNotification() async {
  await flutterLocalNotificationsPlugin.zonedSchedule(
    0,
    'テスト通知',
    '5秒後に届きました！',
    tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5)),
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'test_channel_id',
        'テスト通知',
        channelDescription: 'テスト用の通知',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    androidAllowWhileIdle: true,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );
}