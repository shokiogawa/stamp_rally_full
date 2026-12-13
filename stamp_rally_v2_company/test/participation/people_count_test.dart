import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/model/stamp_rally_event_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/participation/participation.dart';
import 'package:stamp_rally_v2_fvm/core/provider/stamp_rally_event/fetch_stamp_rally_event_list_provider.dart';
import 'package:stamp_rally_v2_fvm/feature/login/pages/login_signin_page.dart';
import 'package:stamp_rally_v2_fvm/feature/stamp_rally_event_list/stamp_rally_event_list.dart';

void main() {
  testWidgets('全イベントの参加状況と人数を同一一覧に表示する', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          travelProgressProvider('joined').overrideWith((ref) async => (2, 5)),
          fetchStampRallyEventList2Provider.overrideWith((ref) async => const [
                StampRallyEventModel(code: 'new-event', title: '未参加イベント'),
                StampRallyEventModel(
                  code: 'joined',
                  title: '参加中イベント',
                  status: StampRallyEventStatus.inProgress,
                ),
                StampRallyEventModel(
                  code: 'completed',
                  title: '完了イベント',
                  status: StampRallyEventStatus.completed,
                ),
              ]),
          eventCountsProvider.overrideWith(
            (ref) async => {'joined': 12, 'completed': 5},
          ),
        ],
        child: const MaterialApp(home: StampRallyEventListPage()),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('探す'));
    await tester.pumpAndSettle();
    expect(find.text('未参加イベント'), findsOneWidget);
    expect(find.text('参加者 0人'), findsOneWidget);

    expect(find.byType(TabBar), findsNothing);
    expect(find.descendant(of: find.byType(Card), matching: find.text('未参加')), findsOneWidget);
    expect(find.descendant(of: find.byType(Card), matching: find.text('参加中')), findsOneWidget);
    expect(find.text('参加中イベント'), findsOneWidget);
    expect(find.text('参加者 12人'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('完了イベント'), 150, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(Card), matching: find.text('完了済み')), findsOneWidget);
    expect(find.text('完了イベント'), findsOneWidget);
    expect(find.text('参加者 5人'), findsOneWidget);
  });

  testWidgets('イベントとスポットごとの人数を表示する', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventCountsProvider.overrideWith((ref) async => {'event': 12}),
          stampCountsProvider('event').overrideWith((ref) async => {'spot': 3}),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                PeopleCount(eventCode: 'event'),
                PeopleCount(eventCode: 'empty'),
                PeopleCount(eventCode: ''),
                PeopleCount(eventCode: 'event', spotCode: 'spot'),
                PeopleCount(eventCode: 'event', spotCode: 'empty'),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('参加者：取得中…'), findsNWidgets(2));
    await tester.pumpAndSettle();
    expect(find.text('参加者 0人'), findsOneWidget);
    expect(find.text('参加者：取得できません'), findsOneWidget);
    expect(find.text('参加者 12人'), findsOneWidget);
    expect(find.text('取得者 3人'), findsOneWidget);
    expect(find.text('取得者 0人'), findsOneWidget);
  });

  testWidgets('人数取得失敗時は取得できないことを表示する', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventCountsProvider.overrideWith(
            (ref) async => throw Exception('offline'),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: PeopleCount(eventCode: 'event')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('参加者：取得できません'), findsOneWidget);
    expect(find.text('参加者 0人'), findsNothing);
  });

  testWidgets('ログインから登録フォームへ切り替え入力必須を確認', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginSignInPage())),
    );
    expect(find.text('ログイン'), findsNWidgets(2));
    await tester.tap(find.text('新しくユーザー登録する'));
    await tester.pumpAndSettle();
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
