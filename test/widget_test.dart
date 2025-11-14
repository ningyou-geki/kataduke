import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// CleanHabitApp を定義したファイルを import
import 'package:flutter_application_kataduke/app.dart';  

void main() {
  testWidgets('App starts and shows main page', (WidgetTester tester) async {
    // CleanHabitApp をビルド
    await tester.pumpWidget(const CleanHabitApp());

    // MainPage の AppBar が表示されるか確認
    expect(find.text('習慣化'), findsOneWidget);

    // BottomNavigationBar のアイコン確認
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);

    // 初期ポイントと褒め言葉の表示（ResultPage はまだタップしていないので 0）
    await tester.tap(find.byIcon(Icons.star)); // 結果ページに移動
    await tester.pumpAndSettle();

    expect(find.textContaining('獲得ポイント'), findsOneWidget);
    expect(find.textContaining('よくやった'), findsNothing);
  });

  testWidgets('TimerPage can start and reset timer', (WidgetTester tester) async {
    await tester.pumpWidget(const CleanHabitApp());

    // TimerPage を表示している前提
    expect(find.text('タップで開始'), findsOneWidget);

    // タイマーをタップして開始
    await tester.tap(find.text('タップで開始'));
    await tester.pump();

    // タイマー中の表示確認
    expect(find.textContaining('タップで停止'), findsOneWidget);

    // リセットボタンをタップ
    await tester.tap(find.text('リセット（5分）'));
    await tester.pump();

    // タイマーが5分に戻ったことを確認
    expect(find.textContaining('タップで再開'), findsOneWidget);
  });

  testWidgets('SettingsPage can show notification button', (WidgetTester tester) async {
    await tester.pumpWidget(const CleanHabitApp());

    // 設定ページに移動
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    // 通知テストボタンがあるか確認
    expect(find.text('5秒後に通知をテスト'), findsOneWidget);

    // ボタンをタップ（実際の通知は出ない）
    await tester.tap(find.text('5秒後に通知をテスト'));
    await tester.pump();
  });
}