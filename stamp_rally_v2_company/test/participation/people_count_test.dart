import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/participation/participation.dart';
import 'package:stamp_rally_v2_fvm/feature/login/pages/login_signin_page.dart';

void main() {
  testWidgets('イベントとスポットごとの人数を表示する', (tester) async {
    await tester.pumpWidget(ProviderScope(
        overrides: [
          eventCountsProvider.overrideWith((ref) async => {'event': 12}),
          stampCountsProvider('event').overrideWith((ref) async => {'spot': 3}),
        ],
        child: const MaterialApp(
            home: Scaffold(
                body: Column(children: [
          PeopleCount(eventCode: 'event'),
          PeopleCount(eventCode: 'event', spotCode: 'spot'),
          PeopleCount(eventCode: 'event', spotCode: 'empty'),
        ])))));
    await tester.pumpAndSettle();
    expect(find.text('参加者 12人'), findsOneWidget);
    expect(find.text('取得者 3人'), findsOneWidget);
    expect(find.text('取得者 0人'), findsOneWidget);
  });

  testWidgets('人数取得失敗時も0人を表示し再読み込み操作は表示しない', (tester) async {
    await tester.pumpWidget(ProviderScope(
        overrides: [
          eventCountsProvider
              .overrideWith((ref) async => throw Exception('offline')),
        ],
        child: const MaterialApp(
            home: Scaffold(body: PeopleCount(eventCode: 'event')))));
    await tester.pumpAndSettle();
    expect(find.text('参加者 0人'), findsOneWidget);
    expect(find.text('参加者を再読み込み'), findsNothing);
  });

  testWidgets('初期表示は登録フォームで入力必須', (tester) async {
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginSignInPage())));
    expect(find.text('ユーザー登録'), findsOneWidget);
    await tester.tap(find.text('登録してはじめる'));
    await tester.pumpAndSettle();
    expect(find.text('お名前を入力してください'), findsOneWidget);
    expect(find.text('メールアドレスを確認してください'), findsOneWidget);
    expect(find.text('パスワードを確認してください'), findsOneWidget);
    await tester.tap(find.text('登録済みの方はこちら'));
    await tester.pumpAndSettle();
    expect(find.text('お名前'), findsNothing);
    expect(find.text('ログイン'), findsNWidgets(2));
  });
}
