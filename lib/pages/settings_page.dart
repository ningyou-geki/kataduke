import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../services/notification_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    initNotification(); // 通知の初期化
  }

  /// Cupertinoスタイルのホイールピッカーを表示
  Future<void> _pickTimeAndSchedule() async {
    DateTime now = DateTime.now();
    DateTime selectedDateTime = now;

    await showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return Container(
          height: 280,
          color: Colors.white,
          child: Column(
            children: [
              // Doneボタン行
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    '完了',
                    style: TextStyle(fontSize: 16, color: Colors.blue),
                  ),
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: true,
                  initialDateTime: now,
                  onDateTimeChanged: (DateTime newTime) {
                    selectedDateTime = newTime;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    final pickedTime =
        TimeOfDay(hour: selectedDateTime.hour, minute: selectedDateTime.minute);

    setState(() => _selectedTime = pickedTime);
    await scheduleFiveMinutesBefore(pickedTime);

    // 登録確認
    final pending =
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    debugPrint('登録済み通知数: ${pending.length}');

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            '通知を ${pickedTime.format(context)} の5分前に設定しました',
          ),
          backgroundColor: Colors.green.shade600,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
    appBar: AppBar(
  title: const Text(
    '通知設定',
    style: TextStyle(
      fontSize: 28, // ここでサイズ変更
      fontWeight: FontWeight.bold,
      color: Color.fromARGB(255, 0, 0, 0), // 必要に応じて色変更
    ),
  ),
  backgroundColor: const Color.fromARGB(255, 255, 255, 255),
  elevation: 2,
),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 通知設定カード
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.bell, size: 40, color: theme.primaryColor),
                      const SizedBox(height: 12),
                      Text(
                        '通知時刻の設定',
                        style: theme.textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '指定した時刻の5分前に通知します。',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _pickTimeAndSchedule,
                        icon: const Icon(LucideIcons.clock),
                        label: const Text('通知時間を選ぶ'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      if (_selectedTime != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          '現在の設定: ${_selectedTime!.format(context)} の5分前',
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // テスト通知カード
      
            ],
          ),
        ),
      ),
    );
  }
}